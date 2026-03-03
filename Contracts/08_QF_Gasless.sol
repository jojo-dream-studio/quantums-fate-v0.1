// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import { AppStorage, LibAppStorage } from "./03_QF_AppStorage_A.sol";
import { LibModifiersA } from "./L0_Modifiers_A.sol";
import { IQF_Storage } from "./interfaces/0F_INTERFACE_Storage.sol";
/**
 * @title GaslessFacet (V3)
 * @notice Handles configuration for the V2/V3 Stamina-based Gas Refund system.
 */
contract GaslessFacet is LibModifiersA {
    
    // --- Events ---
    event GasV2ConfigUpdated(uint256 timeToWeiGain, uint256 timeToWeiOffset, uint256 baseBudgetTime, uint256 maxMeterTime, uint256 safeMaxRefund);
    event GasV3MembershipConfigUpdated(uint256 goldenGain, uint256 diamondGain);
    event GasV2OverheadUpdated(uint256 overheadGain, uint256 overheadOffset);
    event GasV2UserUpdated(uint256 indexed uid, bool isBanned, uint256 customGain);
    event GasV3UserMembershipUpdated(uint256 indexed uid, uint256 goldenExpiry, uint256 diamondExpiry);
    event GasFundsDeposited(address indexed sender, uint256 amount);
    event GasFundsWithdrawn(address indexed to, uint256 amount);
    // --- Structs for Unity View (Fixes Stack Too Deep) ---
    struct UnityGasInfo {
        uint256 currentMeterTime;
        uint256 blockTimestamp;
        uint256 weiGainPerSecond; // Effective rate
        uint256 weiOffset;
        uint256 baseTime;
        uint256 maxTime;
        bool isBanned;
        uint256 goldenExpiry;
        uint256 diamondExpiry;
        uint256 goldenGain;
        uint256 diamondGain;
        // Raw rates for Unity to calc switching
        uint256 defaultGain; 
        uint256 customGain;
    }
    //============================================================================
    // GLOBAL CONFIGURATION (V2 Core)
    //============================================================================
    function setGasV2CoreSettings(
        uint256 _timeToWeiGain,
        uint256 _timeToWeiOffset,
        uint256 _baseBudgetTime,
        uint256 _maxMeterTime,
        uint256 _safeMaxRefund
    ) external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        s.gasV2TimeToWeiGain = _timeToWeiGain;
        s.gasV2TimeToWeiOffset = _timeToWeiOffset;
        s.gasV2newUIDbaseBudgetTime = _baseBudgetTime;
        s.gasV2maxMeterTime = _maxMeterTime;
        s.gasV2safeMaxRefund = _safeMaxRefund;
        emit GasV2ConfigUpdated(_timeToWeiGain, _timeToWeiOffset, _baseBudgetTime, _maxMeterTime, _safeMaxRefund);
    }
    function setGasV3MembershipConfig(uint256 _goldenGain, uint256 _diamondGain) external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        s.GasRefundGoldenTimeToWeiGain = _goldenGain;
        s.GasRefundDiamondTimeToWeiGain = _diamondGain;
        emit GasV3MembershipConfigUpdated(_goldenGain, _diamondGain);
    }
    function setGasV2OverheadSettings(uint256 _overheadGain, uint256 _overheadOffset) external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        s.gasV2_GasUsedOverheadGain = _overheadGain;
        s.gasV2_GasUsedOverheadOffset = _overheadOffset;
        emit GasV2OverheadUpdated(_overheadGain, _overheadOffset);
    }
    //============================================================================
    // USER MANAGEMENT
    //============================================================================
    function setUserGasV2Status(uint256 _uid, bool _isBanned, uint256 _customGain) external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        s.gasV2ban[_uid] = _isBanned;
        s.gasV2CustomGain[_uid] = _customGain;
        emit GasV2UserUpdated(_uid, _isBanned, _customGain);
    }
    function grantGasV3Membership(uint256 _uid, uint256 _goldenExpiry, uint256 _diamondExpiry) external onlyOwner {
        AppStorage storage s = LibAppStorage.appStorage();
        s.GasRefundGoldenTime[_uid] = _goldenExpiry;
        s.GasRefundDiamondTime[_uid] = _diamondExpiry;
        emit GasV3UserMembershipUpdated(_uid, _goldenExpiry, _diamondExpiry);
    }
    //============================================================================
    // TREASURY MANAGEMENT
    //============================================================================
    function depositGasFunds() external payable onlyOwner {
        emit GasFundsDeposited(msg.sender, msg.value);
    }
    function withdrawGasFunds(uint256 _amount) external onlyOwner {
        require(address(this).balance >= _amount, "GaslessFacet: Insufficient balance");
        (bool success, ) = msg.sender.call{value: _amount}("");
        require(success, "GaslessFacet: Transfer failed");
        emit GasFundsWithdrawn(msg.sender, _amount);
    }
    //============================================================================
    // GETTERS (Read Only)
    //============================================================================
    function getGasV2CoreSettings() external view returns (
        uint256 timeToWeiGain,
        uint256 timeToWeiOffset,
        uint256 baseBudgetTime,
        uint256 maxMeterTime,
        uint256 safeMaxRefund,
        uint256 goldenGain,
        uint256 diamondGain
    ) {
        AppStorage storage s = LibAppStorage.appStorage();
        return (
            s.gasV2TimeToWeiGain,
            s.gasV2TimeToWeiOffset,
            s.gasV2newUIDbaseBudgetTime,
            s.gasV2maxMeterTime,
            s.gasV2safeMaxRefund,
            s.GasRefundGoldenTimeToWeiGain,
            s.GasRefundDiamondTimeToWeiGain
        );
    }
    function getGasV2OverheadSettings() external view returns (uint256 overheadGain, uint256 overheadOffset) {
        AppStorage storage s = LibAppStorage.appStorage();
        return (s.gasV2_GasUsedOverheadGain, s.gasV2_GasUsedOverheadOffset);
    }
    function getGasV2UserStatus(uint256 _uid) external view returns (
        bool isBanned, 
        uint256 customGain, 
        uint256 meterTime,
        uint256 goldenExpiry,
        uint256 diamondExpiry
    ) {
        AppStorage storage s = LibAppStorage.appStorage();
        return (
            s.gasV2ban[_uid],
            s.gasV2CustomGain[_uid],
            s.gasV2meterTime[_uid],
            s.GasRefundGoldenTime[_uid],
            s.GasRefundDiamondTime[_uid]
        );
    }
    function getDiamondBalance() external view returns (uint256) {
        return address(this).balance;
    }
    //============================================================================
    // UNITY HELPERS
    //============================================================================
    /**
     * @notice Returns RAW data for Unity to calculate effective rate locally.
     * @dev Returns a single Struct to avoid Stack Too Deep errors.
     * @param _player The user's wallet address.
     */
    function unity_08GasslessInfo(address _player) external view returns (UnityGasInfo memory info) {
        AppStorage storage s = LibAppStorage.appStorage();
        //3.1 Get Personal Address/ msg.sender could be controlling a Personal wallet for Account Abstraction
        address playerAddress_;
        try IQF_Storage(s.qfStorage).personalwallet(_player) returns (address resultAddress) {
            if (resultAddress == address(0)) {
                playerAddress_ = _player;
            } else {
                playerAddress_ = resultAddress;
            }
        } catch {
            playerAddress_ = _player;
        }
        
        uint256 uid = 0;
        if (s.qfStorage != address(0)) {
            try IQF_Storage(s.qfStorage).UIDmain(playerAddress_) returns (uint256 res) {
                uid = res;
            } catch { uid = 0; }
        }
        // 1. Core State
        info.currentMeterTime = s.gasV2meterTime[uid];
        info.blockTimestamp = block.timestamp;
        
        // 2. Constants
        info.weiOffset = s.gasV2TimeToWeiOffset;
        info.baseTime = s.gasV2newUIDbaseBudgetTime;
        info.maxTime = s.gasV2maxMeterTime;
        info.isBanned = s.gasV2ban[uid];
        // 3. Membership Data (Expirations)
        info.goldenExpiry = s.GasRefundGoldenTime[uid];
        info.diamondExpiry = s.GasRefundDiamondTime[uid];
        // 4. Raw Rates (Unity chooses priority based on Time.now)
        info.defaultGain = s.gasV2TimeToWeiGain;
        info.customGain = s.gasV2CustomGain[uid];
        info.goldenGain = s.GasRefundGoldenTimeToWeiGain;
        info.diamondGain = s.GasRefundDiamondTimeToWeiGain;
        // 5. Calculate Current Effective Rate (Server Side Snapshot)
        // This is useful for initial UI display before Unity takes over logic
        if (info.diamondExpiry > block.timestamp) {
            info.weiGainPerSecond = info.diamondGain;
        } else if (info.goldenExpiry > block.timestamp) {
            info.weiGainPerSecond = info.goldenGain;
        } else if (info.customGain > 0) {
            info.weiGainPerSecond = info.customGain;
        } else {
            info.weiGainPerSecond = info.defaultGain;
        }
    }
}
