// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract CredentialRegistryFixed {
    error NotIssuer();
    error InvalidRecipient();
    error CredentialAlreadyActive();
    error CredentialNotActive();

    address public immutable issuer;
    mapping(address => bool) public hasActiveCredential;

    constructor() {
        issuer = msg.sender;
    }

    function award(address recipient) external {
        if (msg.sender != issuer) revert NotIssuer();
        if (recipient == address(0)) revert InvalidRecipient();
        if (hasActiveCredential[recipient]) revert CredentialAlreadyActive();

        hasActiveCredential[recipient] = true;
    }

    function revoke(address recipient) external {
        if (msg.sender != issuer) revert NotIssuer();
        _requireActive(recipient);
        hasActiveCredential[recipient] = false;
    }

    function _requireActive(address recipient) internal view {
        if (!hasActiveCredential[recipient]) revert CredentialNotActive();
    }
}
