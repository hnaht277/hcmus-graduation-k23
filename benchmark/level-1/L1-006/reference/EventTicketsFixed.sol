// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract EventTicketsFixed {
    error NotOrganizer();
    error InvalidAttendee();
    error TicketAlreadyActive();
    error TicketNotActive();

    address public immutable organizer;
    mapping(address => bool) public hasActiveTicket;

    constructor() {
        organizer = msg.sender;
    }

    function issueTicket(address attendee) external {
        if (msg.sender != organizer) revert NotOrganizer();
        if (attendee == address(0)) revert InvalidAttendee();
        if (hasActiveTicket[attendee]) revert TicketAlreadyActive();

        hasActiveTicket[attendee] = true;
    }

    function cancelTicket(address attendee) external {
        if (msg.sender != organizer) revert NotOrganizer();
        if (!hasActiveTicket[attendee]) revert TicketNotActive();

        hasActiveTicket[attendee] = false;
    }
}
