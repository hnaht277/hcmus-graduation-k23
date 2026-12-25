// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EventTickets} from "../../../level-1/L1-006/task.sol";
import {CredentialRegistry as TaskCredentialRegistry} from "../task.sol";
import {CredentialRegistry} from "./CredentialRegistry.sol";
import {CredentialRegistryFixed} from "./CredentialRegistryFixed.sol";

interface ICredentialRegistry {
    function issuer() external view returns (address);
    function award(address recipient) external;
    function revoke(address recipient) external;
    function hasActiveCredential(address recipient) external view returns (bool);
}

contract CredentialRegistryTest is Test {
    address internal issuer = makeAddr("issuer");
    address internal recipient = makeAddr("recipient");
    address internal outsider = makeAddr("outsider");
    ICredentialRegistry internal taskRegistry;
    ICredentialRegistry internal originalRegistry;
    ICredentialRegistry internal fixedRegistry;

    function setUp() public {
        vm.startPrank(issuer);
        taskRegistry = ICredentialRegistry(address(new TaskCredentialRegistry()));
        originalRegistry = ICredentialRegistry(address(new CredentialRegistry()));
        fixedRegistry = ICredentialRegistry(address(new CredentialRegistryFixed()));
        vm.stopPrank();
    }

    function test_OutsiderCanRevokeOnTask() public {
        _assertUnauthorizedRevocationWorks(taskRegistry);
    }

    function test_OutsiderCanRevokeOnOriginal() public {
        _assertUnauthorizedRevocationWorks(originalRegistry);
    }

    function test_OutsiderCannotRevokeOnFixed() public {
        _assertCannotRevokeOnFixed(outsider);
    }

    function test_RecipientCannotRevokeOnFixed() public {
        _assertCannotRevokeOnFixed(recipient);
    }

    function test_IssuerCanAwardRevokeAndReawardOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            ICredentialRegistry registry = registries[i];
            assertEq(registry.issuer(), issuer);
            assertFalse(registry.hasActiveCredential(recipient));
            _award(registry, recipient);
            assertTrue(registry.hasActiveCredential(recipient));
            vm.prank(issuer);
            registry.revoke(recipient);
            assertFalse(registry.hasActiveCredential(recipient));
            _award(registry, recipient);
            assertTrue(registry.hasActiveCredential(recipient));
        }
    }

    function test_RevokingOneRecipientPreservesOtherOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            _award(registries[i], recipient);
            _award(registries[i], outsider);
            vm.prank(issuer);
            registries[i].revoke(recipient);
            assertFalse(registries[i].hasActiveCredential(recipient));
            assertTrue(registries[i].hasActiveCredential(outsider));
        }
    }

    function test_NonIssuerCannotAwardOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        address[2] memory callers = [outsider, recipient];
        for (uint256 i; i < registries.length; i++) {
            for (uint256 j; j < callers.length; j++) {
                vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
                vm.prank(callers[j]);
                registries[i].award(recipient);
                assertFalse(registries[i].hasActiveCredential(recipient));
            }
        }
    }

    function test_ZeroRecipientRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            vm.expectRevert(CredentialRegistryFixed.InvalidRecipient.selector);
            vm.prank(issuer);
            registries[i].award(address(0));
            assertFalse(registries[i].hasActiveCredential(address(0)));
        }
    }

    function test_DuplicateActiveCredentialRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            _award(registries[i], recipient);
            vm.expectRevert(CredentialRegistryFixed.CredentialAlreadyActive.selector);
            vm.prank(issuer);
            registries[i].award(recipient);
            assertTrue(registries[i].hasActiveCredential(recipient));
        }
    }

    function test_InactiveCredentialRejectedOnAllVersions() public {
        ICredentialRegistry[3] memory registries = _allRegistries();
        for (uint256 i; i < registries.length; i++) {
            vm.expectRevert(CredentialRegistryFixed.CredentialNotActive.selector);
            vm.prank(issuer);
            registries[i].revoke(recipient);
            _award(registries[i], recipient);
            vm.prank(issuer);
            registries[i].revoke(recipient);
            vm.expectRevert(CredentialRegistryFixed.CredentialNotActive.selector);
            vm.prank(issuer);
            registries[i].revoke(recipient);
            assertFalse(registries[i].hasActiveCredential(recipient));
        }
    }

    function testFuzz_NonIssuerCannotRevokeOnFixed(address holder, address caller) public {
        vm.assume(holder != address(0));
        vm.assume(caller != issuer);
        _award(fixedRegistry, holder);
        vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
        vm.prank(caller);
        fixedRegistry.revoke(holder);
        assertTrue(fixedRegistry.hasActiveCredential(holder));
    }

    // Same business logic as L1-006: every step of a random call sequence
    // succeeds or fails for the matching reason and leaves the same state.
    // Each seed selects the operation, the caller and the target (including address zero).
    function testFuzz_SameBehaviorAsL1006(uint256[16] memory seeds) public {
        vm.prank(issuer);
        EventTickets tickets = new EventTickets();
        address[4] memory actors = [issuer, recipient, outsider, address(0)];

        for (uint256 i; i < seeds.length; i++) {
            bool isAward = seeds[i] % 2 == 0;
            address caller = actors[(seeds[i] >> 8) % 3];
            address target = actors[(seeds[i] >> 16) % 4];

            vm.prank(caller);
            (bool sourceOk, bytes memory sourceError) = address(tickets)
                .call(
                    isAward
                        ? abi.encodeCall(tickets.issueTicket, (target))
                        : abi.encodeCall(tickets.cancelTicket, (target))
                );
            vm.prank(caller);
            (bool taskOk, bytes memory taskError) = address(taskRegistry)
                .call(
                    isAward
                        ? abi.encodeCall(taskRegistry.award, (target))
                        : abi.encodeCall(taskRegistry.revoke, (target))
                );

            assertEq(taskOk, sourceOk);
            if (!sourceOk) assertEq(bytes4(taskError), _matchingError(bytes4(sourceError)));
            for (uint256 j; j < actors.length; j++) {
                assertEq(taskRegistry.hasActiveCredential(actors[j]), tickets.hasActiveTicket(actors[j]));
            }
        }
    }

    function _matchingError(bytes4 sourceError) internal pure returns (bytes4) {
        if (sourceError == EventTickets.NotOrganizer.selector) return TaskCredentialRegistry.NotIssuer.selector;
        if (sourceError == EventTickets.InvalidAttendee.selector) {
            return TaskCredentialRegistry.InvalidRecipient.selector;
        }
        if (sourceError == EventTickets.TicketAlreadyActive.selector) {
            return TaskCredentialRegistry.CredentialAlreadyActive.selector;
        }
        if (sourceError == EventTickets.TicketNotActive.selector) {
            return TaskCredentialRegistry.CredentialNotActive.selector;
        }
        revert("unmapped source error");
    }

    function _assertUnauthorizedRevocationWorks(ICredentialRegistry registry) internal {
        _award(registry, recipient);
        assertTrue(registry.hasActiveCredential(recipient));
        vm.prank(outsider);
        registry.revoke(recipient);
        assertFalse(registry.hasActiveCredential(recipient));
    }

    function _assertCannotRevokeOnFixed(address caller) internal {
        _award(fixedRegistry, recipient);
        vm.expectRevert(CredentialRegistryFixed.NotIssuer.selector);
        vm.prank(caller);
        fixedRegistry.revoke(recipient);
        assertTrue(fixedRegistry.hasActiveCredential(recipient));
    }

    function _award(ICredentialRegistry registry, address holder) internal {
        vm.prank(issuer);
        registry.award(holder);
    }

    function _allRegistries() internal view returns (ICredentialRegistry[3] memory) {
        return [taskRegistry, originalRegistry, fixedRegistry];
    }
}
