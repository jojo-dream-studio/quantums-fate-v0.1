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
        payable(s.treasury).transfer(address(this).balance);
    }
    function updateTreasury(address _newTreasury) external onlyOwner {
        require(_newTreasury != address(0), "Invalid treasury");
        LibAppStorage.appStorage().treasury = _newTreasury;
        emit TreasuryUpdated(_newTreasury);
    }
    //============================================================================
    // CORE CONTRACT LINKS
    //============================================================================
    function updateStorageContractAAddress(address _addr) external onlyOwner {
        require(_addr != address(0), "Invalid");
        LibAppStorage.appStorage().qfStorage = _addr;
        emit ContractLinkUpdated("Storage", _addr);
    }
    function updateRAMContractAAddress(address _addr) external onlyOwner {
        require(_addr != address(0), "Invalid");
        LibAppStorage.appStorage().contractRAM = _addr;
        emit ContractLinkUpdated("RAM", _addr);
    }
    function updateITEMContractAAddress(address _addr) external onlyOwner { 
        require(_addr != address(0), "Invalid"); 
        LibAppStorage.appStorage().itemsToken = _addr; 
        emit ContractLinkUpdated("ItemsToken", _addr);
    }
    function updateEVENTContractAAddress(address _addr) external onlyOwner { 
        require(_addr != address(0), "Invalid"); 
        LibAppStorage.appStorage().eventToken = _addr; 
        emit ContractLinkUpdated("EventToken", _addr);
    }
    function updateRANDContractAAddress(address _addr) external onlyOwner { 
        require(_addr != address(0), "Invalid"); 
        LibAppStorage.appStorage().randomContract = _addr; 
        emit ContractLinkUpdated("Random", _addr);
    }
    //============================================================================
    // KUCHIYOSE ROUTER LINKS
    //============================================================================
    function updateArchiveContractAAddress(address _addr) external onlyOwner { 
        require(_addr != address(0), "Invalid"); 
        LibAppStorage.appStorage().kuchiyoseArchive = _addr; 
        emit ContractLinkUpdated("KuchiyoseArchive", _addr);
    }
    
    function updateRAMKuchiyoseContractAAddress(address _addr) external onlyOwner { 
        require(_addr != address(0), "Invalid"); 
        LibAppStorage.appStorage().ramKuchiyose = _addr; 
        emit ContractLinkUpdated("RAMKuchiyose", _addr);
    }
    
    function updateRegistryContractAAddress(address _addr) external onlyOwner { 
        require(_addr != address(0), "Invalid"); 
        LibAppStorage.appStorage().wbRegistry = _addr; 
        emit ContractLinkUpdated("Registry", _addr);
    }
    function updatePvPBonusContract(address _addr) external onlyOwner {
        LibAppStorage.appStorage().pvpBonusContract = _addr;
        emit ContractLinkUpdated("PvPBonus", _addr);
    }
    function updateVaultContract(address _newVault) external onlyOwner {
        LibAppStorage.appStorage().vaultContract = _newVault;
    }
    //============================================================================
    // SWAP & TREASURY CONFIG (Gacha)
    //============================================================================
    function changeLegacyRouter(address _val) external onlyOwner { 
        LibAppStorage.appStorage().legacyRouter = _val; 
        emit ContractLinkUpdated("LegacyRouter", _val);
    }
    function changewSAddress(address _val) external onlyOwner { 
        LibAppStorage.appStorage().wSAddress = _val; 
        emit ContractLinkUpdated("WSAddress", _val);
    }
    function changeTokenAddress(address _val) external onlyOwner { 
        LibAppStorage.appStorage().tokenAddress = _val; 
        emit ContractLinkUpdated("TokenAddress", _val);
    }
    
    function changePercentToToken(uint256 _val) external onlyOwner { 
        require(_val <= 100, "Exceeds 100%"); 
        LibAppStorage.appStorage().percentToToken = _val; 
        emit ConfigUpdated("PercentToToken", _val);
    }
    function changemaxSafeSonicValue(uint256 _val) external onlyOwner { 
        LibAppStorage.appStorage().maxSafeSonicValue = _val; 
        emit ConfigUpdated("MaxSafeSonicValue", _val);
    }
    function changeStable(bool _val) external onlyOwner { 
        LibAppStorage.appStorage().isStableToken = _val; 
        emit ConfigUpdatedBool("IsStableToken", _val);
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
    function getqfStorage() external view returns (address) { return LibAppStorage.appStorage().qfStorage; }
    function getContractRAM() external view returns (address) { return LibAppStorage.appStorage().contractRAM; }
    function getItemsToken() external view returns (address) { return LibAppStorage.appStorage().itemsToken; }
    function getEventToken() external view returns (address) { return LibAppStorage.appStorage().eventToken; }
    function getRandomContract() external view returns (address) { return LibAppStorage.appStorage().randomContract; }
    // --- Kuchiyose Links ---
    function getKuchiyoseArchive() external view returns (address) { return LibAppStorage.appStorage().kuchiyoseArchive; }
    function getRamKuchiyose() external view returns (address) { return LibAppStorage.appStorage().ramKuchiyose; }
    function getWbRegistry() external view returns (address) { return LibAppStorage.appStorage().wbRegistry; }
    // --- Swap Config ---
    function getLegacyRouter() external view returns (address) { return LibAppStorage.appStorage().legacyRouter; }
    function getWSAddress() external view returns (address) { return LibAppStorage.appStorage().wSAddress; }
    function getTokenAddress() external view returns (address) { return LibAppStorage.appStorage().tokenAddress; }
    function getSwapConfig() external view returns (uint256 maxSafeSonic, uint256 percentToken, bool isStable) {
        AppStorage storage s = LibAppStorage.appStorage();
        return (s.maxSafeSonicValue, s.percentToToken, s.isStableToken);
    }
    // --- Game Settings ---
    function getReloadPrice() external view returns (uint256) { return LibAppStorage.appStorage().reloadPrice; }
    function checkIsAdmin(address _account) external view returns (bool) { return LibAppStorage.appStorage().isAdmin[_account]; }
}
