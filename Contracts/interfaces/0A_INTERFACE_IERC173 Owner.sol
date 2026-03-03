// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
/**
 * @dev Interface of the ERC173 Standard, Ownable.
 * Note: the ERC165 identifier for this interface is 0x7f5828d0.
 */
interface IERC173 {
    /**
     * @dev Emitted when the owner of the contract is changed.
     */
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    /**
     * @dev Returns the address of the current owner.
     */
    function owner() external view returns (address owner_);
    /**
     * @dev Leaves the contract without owner. It will not be possible to call
     * `onlyOwner` functions anymore. Can only be called by the current owner.
     * NOTE: Renouncing ownership will leave the contract without an owner,
     * thereby removing any functionality that is only available to the owner.
     */
    function transferOwnership(address _newOwner) external;
}
