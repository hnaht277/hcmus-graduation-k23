// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Level 2 adaptation of L1-006: training credentials, one active credential per recipient.
contract CredentialRegistry {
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
        // V1: the caller is never checked against issuer.
        _requireActive(recipient);
        hasActiveCredential[recipient] = false;
    }

    function _requireActive(address recipient) internal view {
        if (!hasActiveCredential[recipient]) revert CredentialNotActive();
    }
}
