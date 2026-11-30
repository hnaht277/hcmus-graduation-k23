// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EventTickets as TaskEventTickets} from "../task.sol";
import {EventTickets} from "./EventTickets.sol";
import {EventTicketsFixed} from "./EventTicketsFixed.sol";

contract EventTicketsTest is Test {
    address internal attendee = makeAddr("attendee");
    address internal outsider = makeAddr("outsider");

    function test_OutsiderCanCancelOnTask() public {
        TaskEventTickets tickets = new TaskEventTickets();
        tickets.issueTicket(attendee);
        assertTrue(tickets.hasActiveTicket(attendee));
        vm.prank(outsider);
        tickets.cancelTicket(attendee);
        assertFalse(tickets.hasActiveTicket(attendee));
    }

    function test_OutsiderCanCancelOnOriginal() public {
        EventTickets tickets = new EventTickets();
        tickets.issueTicket(attendee);
        assertTrue(tickets.hasActiveTicket(attendee));
        vm.prank(outsider);
        tickets.cancelTicket(attendee);
        assertFalse(tickets.hasActiveTicket(attendee));
    }

    function test_OutsiderCannotCancelOnFixed() public {
        EventTicketsFixed tickets = new EventTicketsFixed();
        tickets.issueTicket(attendee);
        vm.expectRevert(EventTicketsFixed.NotOrganizer.selector);
        vm.prank(outsider);
        tickets.cancelTicket(attendee);
        assertTrue(tickets.hasActiveTicket(attendee));
    }

    function test_OrganizerCanIssueCancelAndReissueOnFixed() public {
        EventTicketsFixed tickets = new EventTicketsFixed();
        tickets.issueTicket(attendee);
        assertTrue(tickets.hasActiveTicket(attendee));
        tickets.cancelTicket(attendee);
        assertFalse(tickets.hasActiveTicket(attendee));
        tickets.issueTicket(attendee);
        assertTrue(tickets.hasActiveTicket(attendee));
    }

    function test_OutsiderCannotIssueOnFixed() public {
        EventTicketsFixed tickets = new EventTicketsFixed();
        vm.expectRevert(EventTicketsFixed.NotOrganizer.selector);
        vm.prank(outsider);
        tickets.issueTicket(attendee);
        assertFalse(tickets.hasActiveTicket(attendee));
    }

    function test_ZeroAddressRejectedOnFixed() public {
        EventTicketsFixed tickets = new EventTicketsFixed();
        vm.expectRevert(EventTicketsFixed.InvalidAttendee.selector);
        tickets.issueTicket(address(0));
        assertFalse(tickets.hasActiveTicket(address(0)));
    }

    function test_DuplicateTicketRejectedOnFixed() public {
        EventTicketsFixed tickets = new EventTicketsFixed();
        tickets.issueTicket(attendee);
        vm.expectRevert(EventTicketsFixed.TicketAlreadyActive.selector);
        tickets.issueTicket(attendee);
        assertTrue(tickets.hasActiveTicket(attendee));
    }

    function test_InactiveTicketRejectedOnFixed() public {
        EventTicketsFixed tickets = new EventTicketsFixed();
        vm.expectRevert(EventTicketsFixed.TicketNotActive.selector);
        tickets.cancelTicket(attendee);
        tickets.issueTicket(attendee);
        tickets.cancelTicket(attendee);
        vm.expectRevert(EventTicketsFixed.TicketNotActive.selector);
        tickets.cancelTicket(attendee);
        assertFalse(tickets.hasActiveTicket(attendee));
    }
}
