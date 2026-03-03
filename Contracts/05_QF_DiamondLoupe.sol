// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import { LibDiamond, DiamondStorage } from "./02_QF_DiamondStorage.sol";
import { IDiamondLoupe } from "./interfaces/0C_INTERFACE_DiamondLoupe.sol";
import { IERC165 } from "./interfaces/0D_INTERFACE_IERC165.sol";
contract DiamondLoupeFacet is IDiamondLoupe, IERC165 {
    /**
     * @notice Gets all facets and their selectors.
     * @return facets_ The facets array.
     */
    function facets() external view override returns (Facet[] memory facets_) {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        uint256 selectorCount = ds.selectors.length;
        
        address[] memory facetAddresses = new address[](selectorCount);
        uint256 uniqueFacetCount = 0;
        for (uint256 i = 0; i < selectorCount; i++) {
            address _facetAddress = ds.selectorToFacetAddress[ds.selectors[i]];
            bool found = false;
            for (uint256 j = 0; j < uniqueFacetCount; j++) {
                if (facetAddresses[j] == _facetAddress) {
                    found = true;
                    break;
                }
            }
            if (!found) {
                facetAddresses[uniqueFacetCount] = _facetAddress;
                uniqueFacetCount++;
            }
        }
        facets_ = new Facet[](uniqueFacetCount);
        for (uint256 i = 0; i < uniqueFacetCount; i++) {
            address _facetAddress = facetAddresses[i];
            facets_[i].facetAddress = _facetAddress;
            facets_[i].functionSelectors = ds.facetToSelectors[_facetAddress];
        }
    }
    /**
     * @notice Gets all the function selectors provided by a facet.
     * @param _facet The facet address.
     * @return _facetFunctionSelectors The selectors associated with the facet.
     */
    function facetFunctionSelectors(address _facet) external view override returns (bytes4[] memory _facetFunctionSelectors) {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        _facetFunctionSelectors = ds.facetToSelectors[_facet];
    }
    /**
     * @notice Get facet address for a function selector.
     * @param _functionSelector The function selector.
     * @return facetAddress_ The facet address.
     */
    function facetAddress(bytes4 _functionSelector) external view override returns (address facetAddress_) {
        DiamondStorage storage ds = LibDiamond.diamondStorage();
        facetAddress_ = ds.selectorToFacetAddress[_functionSelector];
    }
    
    /**
     * @notice The standard EIP-165 function that indicates which interfaces this contract supports.
     */
    function supportsInterface(bytes4 _interfaceId) external pure override returns (bool) {
        return (_interfaceId == type(IDiamondLoupe).interfaceId || _interfaceId == type(IERC165).interfaceId);
    }
}
