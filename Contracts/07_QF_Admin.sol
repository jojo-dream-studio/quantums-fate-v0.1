// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import { AppStorage, LibAppStorage } from "./03_QF_AppStorage_A.sol";
import { LibModifiersA } from "./L0_Modifiers_A.sol";
/**
 * @title AdminFacet
 * @notice Handles core game configuration, access control, and external contract linking.
 */
contract AdminFacet is LibModifiersA {
    
    // --- Events ---
    event AdminStatusChanged(address indexed account, bool isAdmin);
    event ReloadPriceUpdated(uint256 newPrice);
    event ContractLinkUpdated(string contractName, address newAddress);
    event ConfigUpdated(string configName, uint256 newValue);
    event ConfigUpdatedBool(string configName, bool newValue);
    event TreasuryUpdated(address newTreasury);
    //============================================================================
    // FINANCIAL & TREASURY
    //============================================================================
    function withdraw() external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        require(address(this).balance > 0, "No balance");
        
        // Use call to prevent gas boundary limits
        (bool success, ) = payable(s.treasury).call{value: address(this).balance}("");
        require(success, "Transfer failed");
    }
    function updateTreasury(address _newTreasury) external onlyOwner {
        require(_newTreasury != address(0), "Invalid treasury");
        LibAppStorage.appStorage().treasury = _newTreasury;
        emit TreasuryUpdated(_newTreasury);
    }
    //============================================================================
    // GAME SETTINGS
    //============================================================================
    /**
     * @notice Sets the price for reloading (game mechanic).
     */
    function setReloadPrice(uint256 _price) external onlyAdmin {
        AppStorage storage s = LibAppStorage.appStorage();
        s.reloadPrice = _price;
        emit ReloadPriceUpdated(_price);
    }
    //============================================================================
    // ACCESS CONTROL
    //============================================================================
    /**
     * @notice Grants or revokes Admin privileges.
     * @dev Only the Contract Owner can promote/demote admins.
     */
    function setAdmin(address _admin, bool _status) external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        s.isAdmin[_admin] = _status;
        emit AdminStatusChanged(_admin, _status);
    }
    //============================================================================
    // GETTERS (Read Only)
    //============================================================================
    // --- Core Links ---
    function getTreasury() external view returns (address) { return LibAppStorage.appStorage().treasury; }
    function getReloadPrice() external view returns (uint256) { return LibAppStorage.appStorage().reloadPrice; }
    function checkIsAdmin(address _account) external view returns (bool) { return LibAppStorage.appStorage().isAdmin[_account]; }
}
