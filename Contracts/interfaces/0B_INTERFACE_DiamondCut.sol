// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
interface IDiamondCut {
    enum FacetCutAction { Add, Replace, Remove }
    // Add=0, Replace=1, Remove=2
    struct FacetCut {
        address facetAddress;
        FacetCutAction action;
        bytes4[] functionSelectors;
    }
    /// @notice Add/replace/remove any number of functions in any number of facets in a single transaction.
    /// @param _diamondCut The array of facet cuts to execute.
    /// @param _init The address of the contract to execute initialization logic on.
    /// @param _calldata A function call to execute on the _init contract.
    function diamondCut(
        FacetCut[] calldata _diamondCut,
        address _init,
        bytes calldata _calldata
    ) external;
    event DiamondCut(FacetCut[] _diamondCut, address _init, bytes _calldata);
}
