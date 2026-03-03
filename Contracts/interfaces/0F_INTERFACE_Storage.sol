// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
interface IQF_Storage {
    function personalwallet(address arg) external view returns (address);
    function UIDmain(address arg) external view returns (uint256);
}
