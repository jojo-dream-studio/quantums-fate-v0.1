// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./02_QF_DiamondStorage.sol";
import "./03_QF_AppStorage_A.sol";
import "./L0_Modifiers_A.sol";

contract A0_QF_RegistrationAccount_A is LibModifiersA {
    event PlayerRegistered(address indexed wallet, uint256 indexed uid);
    event UIDSwapped(address indexed relayerWallet, address indexed personalWallet, uint256 relayerUID, uint256 personalUID);
    event UIDTransferred(address indexed oldAddress, address indexed newAddress, uint256 indexed uid);
    event PermissionGivenToAA(address indexed personalWallet, address indexed aaWallet);
    event PersonalWalletControlled(address indexed aaWallet, address indexed personalWallet);
    event PersonalWalletControlDeleted(address indexed aaWallet);
    event PermissionForControllingDeleted(address indexed personalWallet);

    function registerPlayer() external nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        
        address targetWallet = msg.sender;
        address personalWallet = s.AAwalletControlPersonalWallet[msg.sender];
        if (personalWallet != address(0)) {
            targetWallet = personalWallet;
        }

        require(s.addressToUID[targetWallet] == 0, "Wallet already registered");
        
        // Counter begins at 1
        s.nextUID++;
        uint256 newUID = s.nextUID;
        
        s.addressToUID[targetWallet] = newUID;
        s.uidToWallet[newUID] = targetWallet;
        s.uid_ownedby[newUID] = targetWallet;

        emit PlayerRegistered(targetWallet, newUID);
    }

    function TransferUID_ACCOUNT(address to_new_address) public nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        require(s.addressToUID[to_new_address] == 0, "New Address has already linked to an UID.");

        address oldAddress = msg.sender;
        uint256 transferingUID = s.addressToUID[oldAddress];
        require(transferingUID != 0, "Existing address has no UID...");
        
        s.addressToUID[oldAddress] = 0;
        s.uidToWallet[transferingUID] = to_new_address;
        s.addressToUID[to_new_address] = transferingUID;
        s.uid_ownedby[transferingUID] = to_new_address;
        
        emit UIDTransferred(oldAddress, to_new_address, transferingUID);
    }

    function givePermissionToAA(address aaWallet) public nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        s.PersonalWalletGivingPermissionToAAwallet[msg.sender] = aaWallet;
        emit PermissionGivenToAA(msg.sender, aaWallet);
    }

    function controlPersonalWallet(address personalWallet) public nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        require(s.PersonalWalletGivingPermissionToAAwallet[personalWallet] == msg.sender, "You are not permitted to control this personal wallet.");
        
        s.AAwalletControlPersonalWallet[msg.sender] = personalWallet;
        emit PersonalWalletControlled(msg.sender, personalWallet);
    }

    function swapUID_RelayeredtoPersonal() external nonReentrant {
        AppStorage storage s = LibAppStorage.appStorage();
        
        address personalWallet = s.AAwalletControlPersonalWallet[msg.sender];
        require(personalWallet != address(0), "You do not have a personal wallet authenticated.");
        
        address relayeredwallet = s.PersonalWalletGivingPermissionToAAwallet[personalWallet];
        require(relayeredwallet == msg.sender, "You do not have control over this personal wallet.");

        uint256 relayerUID = s.addressToUID[msg.sender];
        uint256 personalUID = s.addressToUID[personalWallet];

        // Assign the UIDs to the opposite wallets
        s.addressToUID[relayeredwallet] = personalUID;
        s.uid_ownedby[personalUID] = relayeredwallet;

        s.addressToUID[personalWallet] = relayerUID;
        s.uid_ownedby[relayerUID] = personalWallet;

        emit UIDSwapped(relayeredwallet, personalWallet, relayerUID, personalUID);
    }

    function deletePersonalWalletControl() public nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        s.AAwalletControlPersonalWallet[msg.sender] = address(0);
        emit PersonalWalletControlDeleted(msg.sender);
    }

    function deletePermissionForControlling() public nonReentrant gasRefund {
        AppStorage storage s = LibAppStorage.appStorage();
        s.PersonalWalletGivingPermissionToAAwallet[msg.sender] = address(0);
        emit PermissionForControllingDeleted(msg.sender);
    }

    function readPermissionGivenTo(address personalWallet) public view returns(address aaWallet) {
        AppStorage storage s = LibAppStorage.appStorage();
        aaWallet = s.PersonalWalletGivingPermissionToAAwallet[personalWallet];
    }

    function myControllingWallet(address aaWallet) public view returns(address personalWallet) {
        AppStorage storage s = LibAppStorage.appStorage();
        personalWallet = s.AAwalletControlPersonalWallet[aaWallet];
    }

    function getUID(address wallet) public view returns (uint256) {
        AppStorage storage s = LibAppStorage.appStorage();
        address personalWallet = s.AAwalletControlPersonalWallet[wallet];
        
        if (personalWallet != address(0)) {
            return s.addressToUID[personalWallet];
        }
        return s.addressToUID[wallet];
    }
}
