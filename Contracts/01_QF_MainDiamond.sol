// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import { LibDiamond, DiamondStorage } from "./02_QF_DiamondStorage.sol";
import { IDiamondCut } from "./interfaces/0B_INTERFACE_DiamondCut.sol";
/**
 * @title Diamond
 * @notice The main diamond proxy contract. It is the single address that users and
 * other contracts interact with. It delegates all function calls to facets.
 */
contract Diamond {
    /**
     * @notice The constructor sets the owner and bootstraps the diamond with the
     * essential diamondCut function.
     * @param _contractOwner The address of the owner.
     * @param _diamondCut The FacetCut struct for the initial diamond cut.
     * This should contain the DiamondCutFacet's address and its function selectors.
     */
    constructor(address _contractOwner, IDiamondCut.FacetCut[] memory _diamondCut) {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        ds.contractOwner = _contractOwner;
        // Bootstrap the diamond with the initial facet cuts (especially diamondCut)
        for (uint256 i = 0; i < _diamondCut.length; i++) {
            address facetAddress = _diamondCut[i].facetAddress;
            bytes4[] memory selectors = _diamondCut[i].functionSelectors;
            for (uint256 j = 0; j < selectors.length; j++) {
                bytes4 selector = selectors[j];
                ds.selectorToFacetAddress[selector] = facetAddress;
                ds.selectors.push(selector);
                ds.selectorToIndex[selector] = ds.selectors.length - 1;
                ds.facetToSelectors[facetAddress].push(selector);
            }
        }
    }
    /**
     * @notice This is the heart of the diamond. It is executed for any function call
     * that does not exist on this contract. It delegates the call to the correct facet.
     */
    fallback() external payable {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        address facet = ds.selectorToFacetAddress[msg.sig];
        require(facet != address(0), "Diamond: Function does not exist");
        assembly {
            calldatacopy(0, 0, calldatasize())
            let result := delegatecall(gas(), facet, 0, calldatasize(), 0, 0)
            returndatacopy(0, 0, returndatasize())
            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }
    
    receive() external payable {}
}
