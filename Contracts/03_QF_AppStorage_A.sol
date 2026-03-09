// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title GaslessInfo
 * @notice A struct to track a player's dynamic gas refund status.
 */
struct GaslessInfo {
    // The current amount of refund credit the player has, in Wei.
    uint256 availableRefundWei;
    // The last timestamp when the player's refund credit was updated.
    uint256 lastRefundUpdateTimestamp;
}

// ============================================================================
// --- NEW: UNITY PROTOTYPE STRUCTS ---
// ============================================================================
struct Vector2 {
    uint256 x;
    uint256 y;
}

struct PlayerInventory {
    mapping(uint256 => uint256) itemAmounts;   // ID -> Amount
    uint256[200] activeItemIDs;
    mapping(uint256 => uint256) mechaAmounts;
    uint256[200] activeMechaIDs;
    mapping(uint256 => uint256) weaponAmounts;
    uint256[200] activeWeaponIDs;
    mapping(uint256 => uint256) ammoAmounts;
    uint256[200] activeAmmoIDs;
    mapping(uint256 => uint256) pilotAmounts;
    uint256[200] activePilotIDs;
}

struct MechaLoadout {
    uint256[5] mechaIDs;
    uint256[5][16] weaponIDs;        
    uint256[5][16] weaponLayouts; 
    uint256[5][2] accessories;       
    uint256[5] pilotIDs;
}

struct WorldMapTileHistory {
    uint256 seed;
    uint256 mapX;
    uint256 mapY;
    uint256 ownerUID;
}

struct Building {
    Vector2 coordinates;
    uint256 buildingTypeID;
    uint256 buildingUID; // Unique tracking index
}

struct CraftingTask {
    uint256 itemID;
    uint256 craftType; // 1=Item, 2=Mecha, 3=Weapon, 4=Ammo, 5=Pilot
    uint256 buildingIndex;
    uint256 amount;
    uint256 finishTimestamp;
}

// --- NEW: FETCH & WRITE PAYLOAD STRUCTS (Fixed Static Array Sizes to prevent EVM Gas Outs) ---
struct Inventories {
    uint256[200] itemIDs;
    uint256[200] itemAmounts;
    uint256[200] mechaIDs;
    uint256[200] mechaAmounts;
    uint256[200] weaponIDs;
    uint256[200] weaponAmounts;
    uint256[200] ammoIDs;
    uint256[200] ammoAmounts;
    uint256[200] pilotIDs;
    uint256[200] pilotAmounts;
}

struct MechaLoadoutInput {
    uint256[5] mechaIDs;
    uint256[5][16] weaponIDs;        
    uint256[5][16] weaponLayouts; 
    uint256[5][2] accessories;       
    uint256[5] pilotIDs;
}

struct BuildingUpdateInput {
    uint256[150] buildingIDs;
    uint256[150] buildingIndexes;
    Vector2[150] coordinates;
    bool[150] isRotated;
}

struct CraftingQueueInput {
    uint256[100] craftingIDs;
    uint256[100] craftingTypes;
    uint256[100] buildingIndexes;
    uint256[100] amounts;
    uint256[100] finishTimes;
}

struct PassiveResourceInput {
    uint256[150] buildingUIDs;
    uint256[150] resourceIDs;
    uint256[150] lastClaimedTimes;
}

struct PassiveResourceData {
    uint256[150] buildingUIDs;
    uint256[150] resourceIDs;
    uint256[150] lastClaimedTimes;
}


struct AppStorage {
    // --- Reentrancy Lock ---
    uint256 reentrancyStatus;

    // --- Access Control ---
    mapping(address => bool) isMasterContract;
    mapping(address => bool) isAdmin;

    // --- Core Identifiers ---
    uint256 nextUID;

    // --- Core Systems State ---
    // Maps a UID to their gas refund information.
    mapping(uint256 => GaslessInfo) uidToGaslessInfo; 

    // --- Global Game Settings ---
    uint256 reloadPrice; 
    
    // Gas refund settings, in Wei.
    uint256 gasRefundPerDay; 
    uint256 gasRefundMaxCap; 

    // --- Advanced Refund Controls ---
    // The extra gas overhead to charge for the refund transfer itself (default ~30k)
    uint256 gasRefundBuffer;     
    // The maximum gas price (in wei) the contract is willing to refund per tx
    uint256 maxRefundGasPrice; 

    // -- Treasury Configuration --
    address treasury;
    
    // -- Mappings --
    mapping(address => uint256) reentrantTime;
    //====================================================================
    // --- V2 Gas Stamina System ---
    //====================================================================
    // The timestamp until which the user has "paid" for gas.
    // If meterTime < block.timestamp: User has surplus (Stamina).
    // If meterTime > block.timestamp: User is in debt (Cooling down).
    mapping(uint256 => uint256) gasV2meterTime;
    // Overrides global gain rate for specific UIDs (VIPs). 0 = use global.
    mapping(uint256 => uint256) gasV2CustomGain;
    // Blacklist. True = No refund.
    mapping(uint256 => bool) gasV2ban;
    // --- Configuration Settings ---
    // How many seconds of "stamina" a new user starts with.
    // e.g., 86400 = starts with 1 day of credit.
    uint256 gasV2newUIDbaseBudgetTime; 
    // The Rate (m). How much Wei 1 second of time is worth.
    // e.g., 1000000000 (1 gwei/sec).
    uint256 gasV2TimeToWeiGain;       
    // The Offset (c). Fixed Wei added to calculation (optional bonus).
    uint256 gasV2TimeToWeiOffset;     
    // The Cap. Maximum seconds a user can accumulate in the past.
    // e.g., 259200 (3 days). Prevents zombie accounts from hoarding infinity.
    uint256 gasV2maxMeterTime;        
    // Safety Cap. Max Wei refunded in a single TX to prevent drainage.
    // e.g., 0.1 ether.
    uint256 gasV2safeMaxRefund;       
    // Multiplier for refund calculation. 10000 = 100%.
    uint256 gasV2_GasUsedOverheadGain; 
    // Flat Wei added to refund amount to cover internal transfer costs.
    uint256 gasV2_GasUsedOverheadOffset;
    // --- V3 Membership Tiers (Appended) ---
    // Mapping UID -> Expiry Timestamp for Membership
    mapping(uint256 => uint256) GasRefundGoldenTime;
    mapping(uint256 => uint256) GasRefundDiamondTime;
    // Config: Enhanced Rate (Wei per Second) for members
    uint256 GasRefundGoldenTimeToWeiGain;
    uint256 GasRefundDiamondTimeToWeiGain;
    
    //====================================================================
    // --- NEW: UNITY PROTOTYPE STATE ---
    //====================================================================
    
    // --- AA & UID REGISTRATION State ---
    mapping(uint256 => address) uidToWallet;
    mapping(address => uint256) addressToUID;
    mapping(address => address) AAwalletControlPersonalWallet;
    mapping(address => address) PersonalWalletGivingPermissionToAAwallet;
    mapping(uint256 => address) uid_ownedby;

    // --- PROTOTYPE DATA STATE ---
    mapping(uint256 => uint256) worldMapTileOwner; // mapHash -> ownerUID
    
    mapping(uint256 => PlayerInventory) playerInventories;
    mapping(uint256 => MechaLoadout) playerLoadouts;
    WorldMapTileHistory[] worldMapHistory;
    mapping(uint256 => mapping(uint256 => Building[])) mapBuildings; // WorldMap hash -> Buildings
    mapping(uint256 => Building[]) localMapBuildings; // PlayerUID -> Buildings
    mapping(uint256 => uint256[10]) questProgress; 
    mapping(uint256 => CraftingTask[]) craftingQueues; // Map ID -> Queue
    
    mapping(uint256 => PassiveResourceData) passiveResources; // OLD: UID (or mapHash) -> PassiveResourceData
    
    mapping(uint256 => mapping(uint256 => PassiveResourceData)) worldMapPassiveResources; // NEW: X -> Y -> Data
    mapping(uint256 => PassiveResourceData) localMapPassiveResources; // NEW: UID -> Data
}

library LibAppStorage {
    bytes32 constant APP_STORAGE_POSITION = keccak256("diamond.standard.app.storage");

    function appStorage() internal pure returns (AppStorage storage ds) {
        bytes32 position = APP_STORAGE_POSITION;
        assembly {
            ds.slot := position
        }
    }
}

