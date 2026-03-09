// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./03_QF_AppStorage_A.sol";

contract P5_QF_HandshakingRead_A {
    
    function Fetch_PlayerInventory(uint256 uid) external view returns (Inventories memory viewData) {
        AppStorage storage s = LibAppStorage.appStorage();
        
        for (uint256 i = 0; i < 200; i++) {
            uint256 itemID = s.playerInventories[uid].activeItemIDs[i];
            viewData.itemIDs[i] = itemID;
            viewData.itemAmounts[i] = (itemID > 0) ? s.playerInventories[uid].itemAmounts[itemID] : 0;
            
            uint256 mechaID = s.playerInventories[uid].activeMechaIDs[i];
            viewData.mechaIDs[i] = mechaID;
            viewData.mechaAmounts[i] = (mechaID > 0) ? s.playerInventories[uid].mechaAmounts[mechaID] : 0;
            
            uint256 weaponID = s.playerInventories[uid].activeWeaponIDs[i];
            viewData.weaponIDs[i] = weaponID;
            viewData.weaponAmounts[i] = (weaponID > 0) ? s.playerInventories[uid].weaponAmounts[weaponID] : 0;
            
            uint256 ammoID = s.playerInventories[uid].activeAmmoIDs[i];
            viewData.ammoIDs[i] = ammoID;
            viewData.ammoAmounts[i] = (ammoID > 0) ? s.playerInventories[uid].ammoAmounts[ammoID] : 0;
            
            uint256 pilotID = s.playerInventories[uid].activePilotIDs[i];
            viewData.pilotIDs[i] = pilotID;
            viewData.pilotAmounts[i] = (pilotID > 0) ? s.playerInventories[uid].pilotAmounts[pilotID] : 0;
        }
    }

    function Fetch_MechaLoadout(uint256 uid) external view returns (uint256[5] memory mechaIDs, uint256[5][16] memory weaponIDs, uint256[5][16] memory weaponLayouts, uint256[5][2] memory accessories, uint256[5] memory pilotIDs) {
        AppStorage storage s = LibAppStorage.appStorage();
        MechaLoadout storage loadout = s.playerLoadouts[uid];
        return (loadout.mechaIDs, loadout.weaponIDs, loadout.weaponLayouts, loadout.accessories, loadout.pilotIDs);
    }

    function Fetch_WorldMapHistory(uint256 startIndex, uint256 endIndex) external view returns (uint256[] memory mapXs, uint256[] memory mapYs, uint256[] memory seeds, uint256[] memory ownerUIDs, bool isDataLeft) {
        AppStorage storage s = LibAppStorage.appStorage();
        uint256 totalHistory = s.worldMapHistory.length;
        
        if (startIndex >= totalHistory) {
            return (new uint256[](0), new uint256[](0), new uint256[](0), new uint256[](0), false);
        }
        
        uint256 actualEnd = (endIndex >= totalHistory) ? (totalHistory - 1) : endIndex;
        uint256 count = actualEnd - startIndex + 1;
        
        mapXs = new uint256[](count);
        mapYs = new uint256[](count);
        seeds = new uint256[](count);
        ownerUIDs = new uint256[](count);
        
        uint256 arrIdx = 0;
        for (uint256 i = startIndex; i <= actualEnd; i++) {
            mapXs[arrIdx] = s.worldMapHistory[i].mapX;
            mapYs[arrIdx] = s.worldMapHistory[i].mapY;
            seeds[arrIdx] = s.worldMapHistory[i].seed;
            ownerUIDs[arrIdx] = s.worldMapHistory[i].ownerUID;
            arrIdx++;
        }
        
        isDataLeft = (totalHistory > actualEnd + 1);
    }

    function FetchPlayerDefenceInfo(uint256 mapX, uint256 mapY) external view returns (uint256[] memory rewardItemIDs, uint256[] memory rewardAmounts, uint256[5] memory mechaIDs, uint256[5][16] memory weaponIDs, uint256[5][2] memory accessories, uint256[5] memory pilotIDs) {
        // Fetch explicit token owner of the map tile 
        AppStorage storage s = LibAppStorage.appStorage();
        uint256 mapHash = uint256(keccak256(abi.encodePacked(mapX, mapY)));
        uint256 ownerUID = s.worldMapTileOwner[mapHash];
        
        // Load the loadout of the specific player that owns the tile
        MechaLoadout storage loadout = s.playerLoadouts[ownerUID]; 
        
        uint256[] memory emptyArray = new uint256[](0);
        return (emptyArray, emptyArray, loadout.mechaIDs, loadout.weaponIDs, loadout.accessories, loadout.pilotIDs);
    }

    function FetchWorldMapInnerMapBuildings(uint256 mapX, uint256 mapY, uint256 startIndex, uint256 endIndex) external view returns (Vector2[150] memory coordinates, uint256[150] memory buildingTypeIDs, uint256[150] memory buildingUIDs, bool isDataLeft) {
        AppStorage storage s = LibAppStorage.appStorage();
        uint256 mapHash = uint256(keccak256(abi.encodePacked(mapX, mapY)));
        Building[] storage buildings = s.mapBuildings[0][mapHash];
        
        uint256 totalHistory = buildings.length;
        if (startIndex >= totalHistory) {
            return (coordinates, buildingTypeIDs, buildingUIDs, false);
        }
        
        uint256 actualEnd = (endIndex >= totalHistory) ? (totalHistory - 1) : endIndex;
        uint256 count = actualEnd - startIndex + 1;
        if (count > 150) { count = 150; actualEnd = startIndex + 149; }
        
        uint256 arrIdx = 0;
        for (uint256 i = startIndex; i <= actualEnd; i++) {
            coordinates[arrIdx] = buildings[i].coordinates;
            buildingTypeIDs[arrIdx] = buildings[i].buildingTypeID;
            buildingUIDs[arrIdx] = buildings[i].buildingUID;
            arrIdx++;
        }
        
        isDataLeft = (totalHistory > actualEnd + 1);
    }

    function FetchLocalMapBuildings(uint256 uid, uint256 startIndex, uint256 endIndex) external view returns (Vector2[150] memory coordinates, uint256[150] memory buildingTypeIDs, uint256[150] memory buildingUIDs, bool isDataLeft) {
        AppStorage storage s = LibAppStorage.appStorage();
        Building[] storage buildings = s.localMapBuildings[uid];
        
        uint256 totalHistory = buildings.length;
        if (startIndex >= totalHistory) {
            return (coordinates, buildingTypeIDs, buildingUIDs, false);
        }
        
        uint256 actualEnd = (endIndex >= totalHistory) ? (totalHistory - 1) : endIndex;
        uint256 count = actualEnd - startIndex + 1;
        if (count > 150) { count = 150; actualEnd = startIndex + 149; }
        
        uint256 arrIdx = 0;
        for (uint256 i = startIndex; i <= actualEnd; i++) {
            coordinates[arrIdx] = buildings[i].coordinates;
            buildingTypeIDs[arrIdx] = buildings[i].buildingTypeID;
            buildingUIDs[arrIdx] = buildings[i].buildingUID;
            arrIdx++;
        }
        
        isDataLeft = (totalHistory > actualEnd + 1);
    }

    function FetchMapPassiveResource(uint256 mapX, uint256 mapY, uint256 uid) external view returns (uint256[150] memory buildingUIDs, uint256[150] memory resourceIDs, uint256[150] memory lastClaimedTimes) {
        AppStorage storage s = LibAppStorage.appStorage();
        
        if (uid == 0) {
            for (uint256 i = 0; i < 150; i++) {
                buildingUIDs[i] = s.worldMapPassiveResources[mapX][mapY].buildingUIDs[i];
                resourceIDs[i] = s.worldMapPassiveResources[mapX][mapY].resourceIDs[i];
                lastClaimedTimes[i] = s.worldMapPassiveResources[mapX][mapY].lastClaimedTimes[i];
            }
        } else {
            for (uint256 i = 0; i < 150; i++) {
                buildingUIDs[i] = s.localMapPassiveResources[uid].buildingUIDs[i];
                resourceIDs[i] = s.localMapPassiveResources[uid].resourceIDs[i];
                lastClaimedTimes[i] = s.localMapPassiveResources[uid].lastClaimedTimes[i];
            }
        }
    }

    function FetchMapCraftingData(uint256 mapX, uint256 mapY, uint256 uid, uint256 startIndex, uint256 endIndex) external view returns (uint256[100] memory craftingIDs, uint256[100] memory craftingTypes, uint256[100] memory buildingIndexes, uint256[100] memory amounts, uint256[100] memory finishTimes, bool isDataLeft) {
        AppStorage storage s = LibAppStorage.appStorage();
        uint256 queueHash = (uid == 0) ? uint256(keccak256(abi.encodePacked(mapX, mapY))) : uid;
        
        CraftingTask[] storage tasks = s.craftingQueues[queueHash];
        
        uint256 totalHistory = tasks.length;
        if (startIndex >= totalHistory) {
            return (craftingIDs, craftingTypes, buildingIndexes, amounts, finishTimes, false);
        }
        
        uint256 actualEnd = (endIndex >= totalHistory) ? (totalHistory - 1) : endIndex;
        uint256 count = actualEnd - startIndex + 1;
        if (count > 100) { count = 100; actualEnd = startIndex + 99; }
        
        uint256 arrIdx = 0;
        for (uint256 i = startIndex; i <= actualEnd; i++) {
            craftingIDs[arrIdx] = tasks[i].itemID;
            craftingTypes[arrIdx] = tasks[i].craftType;
            buildingIndexes[arrIdx] = tasks[i].buildingIndex;
            amounts[arrIdx] = tasks[i].amount;
            finishTimes[arrIdx] = tasks[i].finishTimestamp;
            arrIdx++;
        }
        
        isDataLeft = (totalHistory > actualEnd + 1);
    }

    function FetchQuestQueue(uint256 uid) external view returns (uint256[10] memory questProgress) {
        AppStorage storage s = LibAppStorage.appStorage();
        return s.questProgress[uid];
    }
}
