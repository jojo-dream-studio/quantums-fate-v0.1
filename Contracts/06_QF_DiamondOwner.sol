// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import { LibDiamond, DiamondStorage } from "./02_QF_DiamondStorage.sol";
import { IERC173 } from "./interfaces/0A_INTERFACE_IERC173 Owner.sol";
contract OwnershipFacet is IERC173 {
    function owner() external view override returns (address owner_) {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        owner_ = ds.contractOwner;
    }
    function transferOwnership(address _newOwner) external override {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        address currentOwner = ds.contractOwner;
        require(msg.sender == currentOwner, "Ownership: Must be owner to transfer");
        require(_newOwner != address(0), "Ownership: New owner cannot be zero address");
        ds.contractOwner = _newOwner;
        emit OwnershipTransferred(currentOwner, _newOwner);
    }
}
