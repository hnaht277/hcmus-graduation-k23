// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {EventTickets} from "../src/EventTickets.sol";
import {EventTicketsFixed} from "../src/EventTicketsFixed.sol";

contract EventTicketsTest is Test {
    EventTickets internal original;
    EventTicketsFixed internal fixedTickets;
    address internal attendee;
    address internal outsider;

    function setUp() public {
        attendee = makeAddr("attendee");
        outsider = makeAddr("outsider");

        original = new EventTickets();
        fixedTickets = new EventTicketsFixed();
        original.issueTicket(attendee);
        fixedTickets.issueTicket(attendee);
    }

    function test_OutsiderCanCancelTicketOnOriginal() public {
        assertTrue(original.hasActiveTicket(attendee));

        vm.prank(outsider);
        original.cancelTicket(attendee);

        assertFalse(original.hasActiveTicket(attendee));
    }

    function test_OutsiderCannotCancelTicketOnFixed() public {
        vm.expectRevert(EventTicketsFixed.NotOrganizer.selector);
        vm.prank(outsider);
        fixedTickets.cancelTicket(attendee);

        assertTrue(fixedTickets.hasActiveTicket(attendee));
    }

    function test_OrganizerCanStillCancelTicketOnFixed() public {
        fixedTickets.cancelTicket(attendee);

        assertFalse(fixedTickets.hasActiveTicket(attendee));
    }
}
