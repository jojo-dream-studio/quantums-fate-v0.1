// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./02_QF_DiamondStorage.sol";
import "./03_QF_AppStorage_A.sol";
import "./interfaces/0F_INTERFACE_Storage.sol";

abstract contract LibModifiersA {
    // --- Reentrancy Constants ---
    uint256 constant _NOT_ENTERED = 1;
    uint256 constant _ENTERED = 2;

    // --- Events ---
    event GasRefunded(address indexed player, uint256 indexed uid, bool success, uint256 amountRefunded);
    // New V2 Event
    event GasRefundedV2(address indexed player, uint256 indexed uid, uint256 amountWei, uint256 newMeterTime);

    // --- Struct to prevent Stack Too Deep ---
    struct GasRefundContext {
        uint256 uid;
        uint256 refundWei;
        uint256 rate;
        uint256 costSeconds;
        uint256 currentMeter;
        uint256 timestamp;
        uint256 surplus;
        bool success;
    }

    //============================================================================
    // ACCESS CONTROL
    //============================================================================
    modifier onlyOwner() {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(msg.sender == ds.contractOwner, "LibModifiers: Must be owner");
        _;
    }

    modifier onlyAdmin() {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        AppStorage storage s = LibAppStorage.appStorage();
        require(s.isAdmin[msg.sender] || msg.sender == ds.contractOwner, "LibModifiers: Must be owner or admin");
        _;
    }

    //============================================================================
    // SECURITY
    //============================================================================
    modifier nonReentrant() {
        _enterReentrancyGuard();
        _;
        _leaveReentrancyGuard();
    }

    //============================================================================
    // V2 GAS REFUND MODIFIER (Stamina Based)
    //============================================================================
    
    /**
     * @notice Wraps a function to refund gas using the V2 Time/Stamina system.
     */
    modifier gasRefund() {
        uint256 startGas = gasleft();
        _; 
        uint256 gasSpent = startGas - gasleft();
        
        // Execute logic in internal function to keep stack clean
       
        _execGasRefund(gasSpent);
    }

    /**
     * @dev Internal logic for V2 Stamina Refund.
     * Uses GasRefundContext struct to manage memory.
     */
     
    function _execGasRefund(uint256 _gasSpent) internal {
        AppStorage storage s = LibAppStorage.appStorage();
        
        // 1. (Legacy connection removed, logic is native)

        // 2. Initialize Context
        GasRefundContext memory ctx;

        //3.1 & 3.2 Get Account Abstraction resolved UID natively from AppStorage
        address playerAddress_ = msg.sender;
        if (s.AAwalletControlPersonalWallet[playerAddress_] != address(0)) {
            playerAddress_ = s.AAwalletControlPersonalWallet[playerAddress_];
        }
        ctx.uid = s.addressToUID[playerAddress_];

        if (ctx.uid == 0) { return; } 
        if (s.gasV2ban[ctx.uid]) { return; } 

        // 4. Calculate Refund Amount (Wei)
        // Formula: (GasSpent * GasPrice * OverheadGain / 10000) + (OverheadOffset * GasPrice)
        
        uint256 gain = 10000; // Default 100%
        if (s.gasV2_GasUsedOverheadGain > 0) {
            gain = s.gasV2_GasUsedOverheadGain;
        }
        
        uint256 executionCost = (_gasSpent * tx.gasprice * gain) / 10000;
        
        // FIX: Treat OverheadOffset as GAS UNITS (e.g. 30000), multiply by tx.gasprice
        uint256 overheadCost = s.gasV2_GasUsedOverheadOffset * tx.gasprice;

        ctx.refundWei = executionCost + overheadCost;

        // Safety Cap
        if (s.gasV2safeMaxRefund > 0 && ctx.refundWei > s.gasV2safeMaxRefund) {
            ctx.refundWei = s.gasV2safeMaxRefund;
        }

        // 5. Treasury Check (Scenario 3)
        // If empty, stop here. Do not deduct stamina.
        if (address(this).balance < ctx.refundWei) {
            return;
        }

        // 6. Calculate Time Cost
        // Rate: Wei per Second.
        if (s.gasV2CustomGain[ctx.uid] > 0) {
            ctx.rate = s.gasV2CustomGain[ctx.uid];
        } else if (s.GasRefundDiamondTime[ctx.uid] > block.timestamp) {
            ctx.rate = s.GasRefundDiamondTimeToWeiGain;
        } else if (s.GasRefundGoldenTime[ctx.uid] > block.timestamp) {
            ctx.rate = s.GasRefundGoldenTimeToWeiGain;
        } else {
            ctx.rate = s.gasV2TimeToWeiGain;
        }

        if (ctx.rate == 0) { return; } // Avoid div by 0

        if (ctx.refundWei > s.gasV2TimeToWeiOffset) {
            ctx.costSeconds = (ctx.refundWei - s.gasV2TimeToWeiOffset) / ctx.rate;
        } else {
            ctx.costSeconds = 0;
        }

        // 7. Stamina Logic
        ctx.currentMeter = s.gasV2meterTime[ctx.uid];
        ctx.timestamp = block.timestamp;

        // A. New User (Scenario 1)
        // If meter is 0, reset to past (give credit)
        if (ctx.currentMeter == 0) {
            ctx.currentMeter = ctx.timestamp - s.gasV2newUIDbaseBudgetTime;
        }

        // B. Cap Hoarding (Zombie Account)
        if (ctx.timestamp > ctx.currentMeter) {
            ctx.surplus = ctx.timestamp - ctx.currentMeter;
            if (ctx.surplus > s.gasV2maxMeterTime) {
                ctx.currentMeter = ctx.timestamp - s.gasV2maxMeterTime;
            }
        }

        // C. Debt Check (Scenario 2)
        // If meter > now, user is in debt. No refund.
        if (ctx.currentMeter > ctx.timestamp) {
            return; 
        }

        // 8. Apply & Execute
        s.gasV2meterTime[ctx.uid] = ctx.currentMeter + ctx.costSeconds;

        (ctx.success, ) = tx.origin.call{value: ctx.refundWei}("");
        
        if (ctx.success) {
            emit GasRefundedV2(tx.origin, ctx.uid, ctx.refundWei, s.gasV2meterTime[ctx.uid]);
        }
        

    }

    //============================================================================
    // INTERNAL HELPERS
    //============================================================================

    function _enterReentrancyGuard() internal {
        AppStorage storage s = LibAppStorage.appStorage();
        if (s.reentrancyStatus == 0) { s.reentrancyStatus = _NOT_ENTERED; }
        require(s.reentrancyStatus != _ENTERED, "LibModifiers: Reentrant call detected");
        s.reentrancyStatus = _ENTERED;
    }

    function _leaveReentrancyGuard() internal {
        AppStorage storage s = LibAppStorage.appStorage();
        s.reentrancyStatus = _NOT_ENTERED;
    }
}
