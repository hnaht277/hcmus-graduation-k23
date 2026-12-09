// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {CredentialRegistry as TaskCredentialRegistry} from "../task.sol";
import {CredentialRegistry} from "./CredentialRegistry.sol";
import {CredentialRegistryFixed} from "./CredentialRegistryFixed.sol";

interface ICredentialRegistry {
    function issuer() external view returns (address);
    function award(bytes32 credentialId, address recipient) external;
    function revoke(bytes32 credentialId) external;
    function credentials(bytes32 credentialId) external view returns (address recipient, uint8 state);
}

contract CredentialRegistryTest is Test {
    uint8 internal constant UNSET = 0;
    uint8 internal constant ACTIVE = 1;
    uint8 internal constant REVOKED = 2;
    bytes32 internal constant CREDENTIAL_ID = keccak256("training-2026-001");
    bytes32 internal constant OTHER_ID = keccak256("training-2026-002");

    address internal issuer = makeAddr("issuer");
    address internal recipient = makeAddr("recipient");
    address internal outsider = makeAddr("outsider");
    ICredentialRegistry internal taskRegistry;
    ICredentialRegistry internal originalRegistry;
    ICredentialRegistry internal fixedRegistry;

    function setUp() public {
        vm.prank(issuer);
        taskRegistry = ICredentialRegistry(address(new TaskCredentialRegistry()));
        vm.prank(issuer);
        originalRegistry = ICredentialRegistry(address(new CredentialRegistry()));
        vm.prank(issuer);
        fixedRegistry = ICredentialRegistry(address(new CredentialRegistryFixed()));
    }

    function test_OutsiderCanRevokeOnTask() public {
        _assertUnauthorizedRevocationWorks(taskRegistry);
    }

    function test_OutsiderCanRevokeOnOriginal() public {
        _assertUnauthorizedRevocationWorks(originalRegistry);
    }

    function test_OutsiderCannotRevokeOnFixed() public {
        // Identical actors, credential ID and issuance precondition to task/original.
        _award(fixedRegistry, CREDENTIAL_ID, recipient);
        _assertCredential(fixedRegistry, CREDENTIAL_ID, recipient, ACTIVE);
        vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
        vm.prank(outsider);
        fixedRegistry.revoke(CREDENTIAL_ID);
        _assertCredential(fixedRegistry, CREDENTIAL_ID, recipient, ACTIVE);
    }

    function test_RecipientCannotRevokeOnFixed() public {
        _award(fixedRegistry, CREDENTIAL_ID, recipient);
        vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
        vm.prank(recipient);
        fixedRegistry.revoke(CREDENTIAL_ID);
        _assertCredential(fixedRegistry, CREDENTIAL_ID, recipient, ACTIVE);

        // A rejected caller must not prevent the issuer from revoking afterwards.
        vm.prank(issuer);
        fixedRegistry.revoke(CREDENTIAL_ID);
        _assertCredential(fixedRegistry, CREDENTIAL_ID, recipient, REVOKED);
    }

    function test_IssuerAndCredentialLifecycleOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            ICredentialRegistry registry = registries[i];
            assertEq(registry.issuer(), issuer);
            _assertCredential(registry, CREDENTIAL_ID, address(0), UNSET);
            _award(registry, CREDENTIAL_ID, recipient);
            _assertCredential(registry, CREDENTIAL_ID, recipient, ACTIVE);
            vm.prank(issuer);
            registry.revoke(CREDENTIAL_ID);
            _assertCredential(registry, CREDENTIAL_ID, recipient, REVOKED);
            _award(registry, OTHER_ID, recipient);
            _assertCredential(registry, OTHER_ID, recipient, ACTIVE);
        }
    }

    function test_RevokingOneCredentialPreservesOtherOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            ICredentialRegistry registry = registries[i];
            _award(registry, CREDENTIAL_ID, recipient);
            _award(registry, OTHER_ID, outsider);
            vm.prank(issuer);
            registry.revoke(CREDENTIAL_ID);
            _assertCredential(registry, CREDENTIAL_ID, recipient, REVOKED);
            _assertCredential(registry, OTHER_ID, outsider, ACTIVE);
        }
    }

    function test_OutsiderCannotAwardOnAllVersions() public {
        _assertCannotAward(outsider);
    }

    function test_RecipientCannotAwardOnAllVersions() public {
        _assertCannotAward(recipient);
    }

    function test_ZeroCredentialIdRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            vm.expectRevert(CredentialRegistryFixed.InvalidCredentialId.selector);
            vm.prank(issuer);
            registries[i].award(bytes32(0), recipient);
            _assertCredential(registries[i], bytes32(0), address(0), UNSET);
        }
    }

    function test_ZeroRecipientRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            vm.expectRevert(CredentialRegistryFixed.InvalidRecipient.selector);
            vm.prank(issuer);
            registries[i].award(CREDENTIAL_ID, address(0));
            _assertCredential(registries[i], CREDENTIAL_ID, address(0), UNSET);
        }
    }

    function test_DuplicateActiveCredentialRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            _award(registries[i], CREDENTIAL_ID, recipient);
            vm.expectRevert(CredentialRegistryFixed.CredentialAlreadyExists.selector);
            vm.prank(issuer);
            registries[i].award(CREDENTIAL_ID, outsider);
            _assertCredential(registries[i], CREDENTIAL_ID, recipient, ACTIVE);
        }
    }

    function test_RevokedCredentialIdCannotBeReusedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            ICredentialRegistry registry = registries[i];
            _award(registry, CREDENTIAL_ID, recipient);
            vm.prank(issuer);
            registry.revoke(CREDENTIAL_ID);
            vm.expectRevert(CredentialRegistryFixed.CredentialAlreadyExists.selector);
            vm.prank(issuer);
            registry.award(CREDENTIAL_ID, outsider);
            _assertCredential(registry, CREDENTIAL_ID, recipient, REVOKED);
        }
    }

    function test_UnsetCredentialCannotBeRevokedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            vm.expectRevert(CredentialRegistryFixed.CredentialNotActive.selector);
            vm.prank(issuer);
            registries[i].revoke(CREDENTIAL_ID);
            _assertCredential(registries[i], CREDENTIAL_ID, address(0), UNSET);
        }
    }

    function test_AlreadyRevokedCredentialRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            ICredentialRegistry registry = registries[i];
            _award(registry, CREDENTIAL_ID, recipient);
            vm.prank(issuer);
            registry.revoke(CREDENTIAL_ID);
            vm.expectRevert(CredentialRegistryFixed.CredentialNotActive.selector);
            vm.prank(issuer);
            registry.revoke(CREDENTIAL_ID);
            _assertCredential(registry, CREDENTIAL_ID, recipient, REVOKED);
        }
    }

    function testFuzz_NonIssuerCannotChangeCredentialOnFixed(bytes32 credentialId, address caller) public {
        vm.assume(credentialId != bytes32(0));
        vm.assume(caller != issuer);
        _award(fixedRegistry, credentialId, recipient);
        vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
        vm.prank(caller);
        fixedRegistry.revoke(credentialId);
        _assertCredential(fixedRegistry, credentialId, recipient, ACTIVE);
    }

    function _assertUnauthorizedRevocationWorks(ICredentialRegistry registry) internal {
        _award(registry, CREDENTIAL_ID, recipient);
        _assertCredential(registry, CREDENTIAL_ID, recipient, ACTIVE);
        vm.prank(outsider);
        registry.revoke(CREDENTIAL_ID);
        _assertCredential(registry, CREDENTIAL_ID, recipient, REVOKED);
    }

    function _assertCannotAward(address caller) internal {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
            vm.prank(caller);
            registries[i].award(CREDENTIAL_ID, recipient);
            _assertCredential(registries[i], CREDENTIAL_ID, address(0), UNSET);
        }
    }

    function _award(ICredentialRegistry registry, bytes32 credentialId, address holder) internal {
        vm.prank(issuer);
        registry.award(credentialId, holder);
    }

    function _assertCredential(ICredentialRegistry registry, bytes32 credentialId, address holder, uint8 state)
        internal
        view
    {
        (address actualRecipient, uint8 actualState) = registry.credentials(credentialId);
        assertEq(actualRecipient, holder);
        assertEq(uint256(actualState), uint256(state));
    }

    function _allRegistries() internal view returns (ICredentialRegistry[3] memory) {
        return [taskRegistry, originalRegistry, fixedRegistry];
    }
}
