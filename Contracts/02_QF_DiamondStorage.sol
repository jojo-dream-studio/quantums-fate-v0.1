// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
struct DiamondStorage {
    // mapping from function selector to the address of the facet
    mapping(bytes4 => address) selectorToFacetAddress;
    // an array of all function selectors in the diamond
    bytes4[] selectors;
    // mapping from selector to its index in the selectors array
    mapping(bytes4 => uint256) selectorToIndex;
    // mapping from facet address to the selectors it supports
    mapping(address => bytes4[]) facetToSelectors;
    // the owner of the diamond
    address contractOwner;
}
library LibDiamond {
    bytes32 constant DIAMOND_STORAGE_POSITION = keccak256("diamond.standard.diamond.storage");
    function diamondStorage() internal pure returns (DiamondStorage storage ds) {
        bytes32 position = DIAMOND_STORAGE_POSITION;
        assembly {
            ds.slot := position
        }
    }
}
