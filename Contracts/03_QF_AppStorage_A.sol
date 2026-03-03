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

struct AppStorage {
    // --- Reentrancy Lock ---
    uint256 reentrancyStatus;
    // --- Access Control ---
    mapping(address => bool) isMasterContract;
    mapping(address => bool) isAdmin;
    // --- Player & Unit Data ---
    //mapping(address => uint256) addressToUID;
    address[] registeredPlayers; 
    mapping(uint256 => mapping(uint8 => UnitStats)) uidToUnitSlots; 
    uint256 nextUID;
   
    
    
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
