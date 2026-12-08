// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract CredentialRegistryFixed {
    enum CredentialState {
        Unset,
        Active,
        Revoked
    }

    struct Credential {
        address recipient;
        CredentialState state;
    }

    error NotIssuer();
    error InvalidCredentialId();
    error InvalidRecipient();
    error CredentialAlreadyExists();
    error CredentialNotActive();

    address public immutable issuer;
    mapping(bytes32 => Credential) public credentials;

    constructor() {
        issuer = msg.sender;
    }

    function award(bytes32 credentialId, address recipient) external {
        if (msg.sender != issuer) revert NotIssuer();
        if (credentialId == bytes32(0)) revert InvalidCredentialId();
        if (recipient == address(0)) revert InvalidRecipient();
        if (credentials[credentialId].state != CredentialState.Unset) revert CredentialAlreadyExists();

        credentials[credentialId] = Credential(recipient, CredentialState.Active);
    }

    function revoke(bytes32 credentialId) external {
        if (msg.sender != issuer) revert NotIssuer();
        Credential storage credential = _requireActive(credentialId);
        credential.state = CredentialState.Revoked;
    }

    function _requireActive(bytes32 credentialId) internal view returns (Credential storage credential) {
        credential = credentials[credentialId];
        if (credential.state != CredentialState.Active) revert CredentialNotActive();
    }
}
