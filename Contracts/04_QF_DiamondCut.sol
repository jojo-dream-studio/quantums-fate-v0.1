// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import { LibDiamond, DiamondStorage } from "./02_QF_DiamondStorage.sol";
import { IDiamondCut } from "./interfaces/0B_INTERFACE_DiamondCut.sol";
contract DiamondCutFacet is IDiamondCut {
    function diamondCut(
        FacetCut[] calldata _diamondCut,
        address _init,
        bytes calldata _calldata
    ) external override {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(msg.sender == ds.contractOwner, "DiamondCut: Must be owner");
        for (uint256 i = 0; i < _diamondCut.length; i++) {
            FacetCutAction action = _diamondCut[i].action;
            if (action == FacetCutAction.Add) {
                addFunctions(_diamondCut[i].facetAddress, _diamondCut[i].functionSelectors);
            } else if (action == FacetCutAction.Replace) {
                replaceFunctions(_diamondCut[i].facetAddress, _diamondCut[i].functionSelectors);
            } else if (action == FacetCutAction.Remove) {
                removeFunctions(_diamondCut[i].functionSelectors);
            } else {
                revert("DiamondCut: Incorrect FacetCutAction");
            }
        }
        emit DiamondCut(_diamondCut, _init, _calldata);
        initializeDiamondCut(_init, _calldata);
    }
    function addFunctions(address _facetAddress, bytes4[] memory _selectors) internal {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(_selectors.length > 0, "DiamondCut: No selectors in facet to add");
        require(_facetAddress != address(0), "DiamondCut: Add facet has zero address");
        
        for (uint256 i = 0; i < _selectors.length; i++) {
            bytes4 selector = _selectors[i];
            require(ds.selectorToFacetAddress[selector] == address(0), "DiamondCut: Selector already exists");
            ds.selectorToFacetAddress[selector] = _facetAddress;
        }
    }
    function replaceFunctions(address _facetAddress, bytes4[] memory _selectors) internal {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(_selectors.length > 0, "DiamondCut: No selectors in facet to replace");
        require(_facetAddress != address(0), "DiamondCut: Replace facet has zero address");
        
        for (uint256 i = 0; i < _selectors.length; i++) {
            bytes4 selector = _selectors[i];
            address oldFacetAddress = ds.selectorToFacetAddress[selector];
            require(oldFacetAddress != address(0), "DiamondCut: Selector does not exist");
            require(oldFacetAddress != _facetAddress, "DiamondCut: New facet is same as old");
            ds.selectorToFacetAddress[selector] = _facetAddress;
        }
    }
    function removeFunctions(bytes4[] memory _selectors) internal {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(_selectors.length > 0, "DiamondCut: No selectors in facet to remove");
        for (uint256 i = 0; i < _selectors.length; i++) {
            bytes4 selector = _selectors[i];
            address oldFacetAddress = ds.selectorToFacetAddress[selector];
            require(oldFacetAddress != address(0), "DiamondCut: Selector does not exist");
            delete ds.selectorToFacetAddress[selector];
        }
    }
    
    function initializeDiamondCut(address _init, bytes memory _calldata) internal {
        if (_init != address(0)) {
            (bool success, ) = _init.delegatecall(_calldata);
            require(success, "DiamondCut: Initialization call failed");
        }
    }
}
