// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contract LibModifiersA {
    modifier onlyOwner() {
        _;
    }
    modifier onlyAdmin() {
        _;
    }
}
