// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./02_QF_DiamondStorage.sol";
import "./03_QF_AppStorage_A.sol";
import "./L0_Modifiers_A.sol";

contract P0_QF_HandshakingWrite_A is LibModifiersA {
    
    event MechaLoadoutUpdated(uint256 indexed targetUID, MechaLoadoutInput data);
    event WorldMapTileBought(uint256 indexed targetUID, uint256 mapX, uint256 mapY, uint256 seed);
    event WorldMapBuildingsUpdated(uint256 mapX, uint256 mapY, BuildingUpdateInput data);
    event LocalMapBuildingsUpdated(uint256 indexed targetUID, BuildingUpdateInput data);
    event CraftingQueueUpdated(uint256 indexed targetUID, uint256 mapX, uint256 mapY, CraftingQueueInput data);
    event QuestQueueEdited(uint256 indexed targetUID, uint256 questIndex, uint256 questProgress);
    event PlayerInventoryItemsUpdated(uint256 indexed targetUID, uint256[200] ids, uint256[200] amounts);
    event PlayerInventoryMechasUpdated(uint256 indexed targetUID, uint256[200] ids, uint256[200] amounts);
    event PlayerInventoryWeaponsUpdated(uint256 indexed targetUID, uint256[200] ids, uint256[200] amounts);
    event PlayerInventoryAmmoUpdated(uint256 indexed targetUID, uint256[200] ids, uint256[200] amounts);
    event PlayerInventoryPilotsUpdated(uint256 indexed targetUID, uint256[200] ids, uint256[200] amounts);
    event PassiveResourceUpdated(uint256 indexed targetUID, uint256 mapX, uint256 mapY, PassiveResourceInput data);


    function updateMechaLoadout(uint256 targetUID, MechaLoadoutInput calldata input) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        s.playerLoadouts[uid].mechaIDs = input.mechaIDs;
        s.playerLoadouts[uid].weaponIDs = input.weaponIDs;
        s.playerLoadouts[uid].weaponLayouts = input.weaponLayouts;
        s.playerLoadouts[uid].accessories = input.accessories;
        s.playerLoadouts[uid].pilotIDs = input.pilotIDs;
        
        emit MechaLoadoutUpdated(uid, input);
    }

    function buyWorldMapTile_NewTile(uint256 targetUID, uint256 mapX, uint256 mapY, uint256 seed) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        WorldMapTileHistory memory newHistory = WorldMapTileHistory({
            seed: seed,
            mapX: mapX,
            mapY: mapY,
            ownerUID: uid
        });
        
        s.worldMapHistory.push(newHistory);
        
        // Define exact Tile Owner mapping for O(1) fetch lookup later
        uint256 mapHash = uint256(keccak256(abi.encodePacked(mapX, mapY)));
        s.worldMapTileOwner[mapHash] = uid;
        
        emit WorldMapTileBought(uid, mapX, mapY, seed);
    }

    function updateBuildingData_WorldMap(uint256 mapX, uint256 mapY, BuildingUpdateInput calldata input) external nonReentrant gasRefund {
        // Anyone can theoretically update World Map buildings if logic allows, 
        // relying on internal validation logic you add later.
        
        AppStorage storage s = LibAppStorage.appStorage();
        
        uint256 mapHash = uint256(keccak256(abi.encodePacked(mapX, mapY)));
        delete s.mapBuildings[0][mapHash]; // Clear old layout for this map hash
        
        for (uint256 i = 0; i < 150; i++) {
            if (input.buildingIDs[i] == 0 && input.buildingIndexes[i] == 0) continue; // Skip unpopulated trailing padding
            
            Building memory b = Building({
                coordinates: input.coordinates[i],
                buildingTypeID: input.buildingIDs[i],
                buildingUID: input.buildingIndexes[i]
            });
            s.mapBuildings[0][mapHash].push(b);
        }
        
        emit WorldMapBuildingsUpdated(mapX, mapY, input);
    }

    function updateBuildingData_LocalMap(uint256 targetUID, BuildingUpdateInput calldata input) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        
        AppStorage storage s = LibAppStorage.appStorage();
        
        delete s.localMapBuildings[uid]; // Clear old layout
        
        for (uint256 i = 0; i < 150; i++) {
            if (input.buildingIDs[i] == 0 && input.buildingIndexes[i] == 0) continue; // Skip unpopulated trailing padding
            
            Building memory b = Building({
                coordinates: input.coordinates[i],
                buildingTypeID: input.buildingIDs[i],
                buildingUID: input.buildingIndexes[i]
            });
            s.localMapBuildings[uid].push(b);
        }
        
        emit LocalMapBuildingsUpdated(uid, input);
    }

    function updateCraftingQueue(uint256 targetUID, uint256 mapX, uint256 mapY, CraftingQueueInput calldata input) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        
        AppStorage storage s = LibAppStorage.appStorage();
        
        // Use a hash to uniquely identify the specific Map or Player's Base Crafting Queue
        uint256 queueHash = (uid == 0) ? uint256(keccak256(abi.encodePacked(mapX, mapY))) : uid;
        
        delete s.craftingQueues[queueHash];
        
        for (uint256 i = 0; i < 100; i++) {
            if (input.craftingIDs[i] == 0 && input.amounts[i] == 0) continue; // Skip unpopulated trailing padding
            
            CraftingTask memory task = CraftingTask({
                itemID: input.craftingIDs[i],
                craftType: input.craftingTypes[i],
                buildingIndex: input.buildingIndexes[i],
                amount: input.amounts[i],
                finishTimestamp: input.finishTimes[i]
            });
            s.craftingQueues[queueHash].push(task);
        }
        
        emit CraftingQueueUpdated(uid, mapX, mapY, input);
    }

    function editQuestQueue(uint256 targetUID, uint256 questIndex, uint256 questProgress) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        require(questIndex < 10, "Quest index out of bounds");
        s.questProgress[uid][questIndex] = questProgress;
        
        emit QuestQueueEdited(uid, questIndex, questProgress);
    }

    function updatePlayerInventory_Items(uint256 targetUID, uint256[200] calldata ids, uint256[200] calldata amounts) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        for (uint256 i = 0; i < 200; i++) {
            if (ids[i] == 0 && amounts[i] == 0) continue;
            s.playerInventories[uid].itemAmounts[ids[i]] = amounts[i];
            if (s.playerInventories[uid].activeItemIDs[i] != ids[i]) {
                s.playerInventories[uid].activeItemIDs[i] = ids[i];
            }
        }
        
        emit PlayerInventoryItemsUpdated(uid, ids, amounts);
    }

    function updatePlayerInventory_Mechas(uint256 targetUID, uint256[200] calldata ids, uint256[200] calldata amounts) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        for (uint256 i = 0; i < 200; i++) {
            if (ids[i] == 0 && amounts[i] == 0) continue;
            s.playerInventories[uid].mechaAmounts[ids[i]] = amounts[i];
            if (s.playerInventories[uid].activeMechaIDs[i] != ids[i]) {
                s.playerInventories[uid].activeMechaIDs[i] = ids[i];
            }
        }
        
        emit PlayerInventoryMechasUpdated(uid, ids, amounts);
    }

    function updatePlayerInventory_Weapons(uint256 targetUID, uint256[200] calldata ids, uint256[200] calldata amounts) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        for (uint256 i = 0; i < 200; i++) {
            if (ids[i] == 0 && amounts[i] == 0) continue;
            s.playerInventories[uid].weaponAmounts[ids[i]] = amounts[i];
            if (s.playerInventories[uid].activeWeaponIDs[i] != ids[i]) {
                s.playerInventories[uid].activeWeaponIDs[i] = ids[i];
            }
        }
        
        emit PlayerInventoryWeaponsUpdated(uid, ids, amounts);
    }

    function updatePlayerInventory_Ammo(uint256 targetUID, uint256[200] calldata ids, uint256[200] calldata amounts) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        for (uint256 i = 0; i < 200; i++) {
            if (ids[i] == 0 && amounts[i] == 0) continue;
            s.playerInventories[uid].ammoAmounts[ids[i]] = amounts[i];
            if (s.playerInventories[uid].activeAmmoIDs[i] != ids[i]) {
                s.playerInventories[uid].activeAmmoIDs[i] = ids[i];
            }
        }
        
        emit PlayerInventoryAmmoUpdated(uid, ids, amounts);
    }

    function updatePlayerInventory_Pilots(uint256 targetUID, uint256[200] calldata ids, uint256[200] calldata amounts) external nonReentrant gasRefund {
        uint256 uid = targetUID;
        AppStorage storage s = LibAppStorage.appStorage();
        
        for (uint256 i = 0; i < 200; i++) {
            if (ids[i] == 0 && amounts[i] == 0) continue;
            s.playerInventories[uid].pilotAmounts[ids[i]] = amounts[i];
            if (s.playerInventories[uid].activePilotIDs[i] != ids[i]) {
                s.playerInventories[uid].activePilotIDs[i] = ids[i];
            }
        }
        
        emit PlayerInventoryPilotsUpdated(uid, ids, amounts);
    }

    function UpdatePassiveResource(uint256 targetUID, uint256 mapX, uint256 mapY, PassiveResourceInput calldata input) external nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        
        if (targetUID == 0) {
            for (uint256 i = 0; i < 150; i++) {
                if (input.buildingUIDs[i] == 0 && input.resourceIDs[i] == 0) continue;
                
                s.worldMapPassiveResources[mapX][mapY].buildingUIDs[i] = input.buildingUIDs[i];
                s.worldMapPassiveResources[mapX][mapY].resourceIDs[i] = input.resourceIDs[i];
                s.worldMapPassiveResources[mapX][mapY].lastClaimedTimes[i] = input.lastClaimedTimes[i];
            }
            emit PassiveResourceUpdated(0, mapX, mapY, input);
        } else {
            uint256 uid = targetUID;
            for (uint256 i = 0; i < 150; i++) {
                if (input.buildingUIDs[i] == 0 && input.resourceIDs[i] == 0) continue;
                
                s.localMapPassiveResources[uid].buildingUIDs[i] = input.buildingUIDs[i];
                s.localMapPassiveResources[uid].resourceIDs[i] = input.resourceIDs[i];
                s.localMapPassiveResources[uid].lastClaimedTimes[i] = input.lastClaimedTimes[i];
            }
            emit PassiveResourceUpdated(uid, mapX, mapY, input);
        }
    }
}
