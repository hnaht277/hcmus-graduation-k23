# L1-006 - EventTickets

Converted from [Thanh's week 2 EventTickets assignment](https://github.com/hnaht277/hcmus-graduation-k23/tree/2335106/learning/week02/thanh/event-ticket-access-control). Status: `official` after peer review. Ticket: [SCRUM-28](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28).

## Finding and fix

`cancelTicket` checks whether a ticket is active, then clears its state without authenticating the caller. Any outsider can cancel another attendee's ticket. **V1 — access control** is at lines **24–27** of `task.sol`.

`EventTicketsFixed.sol` adds the organizer check before changing ticket state, reverting with `NotOrganizer()` for other callers. The organizer can still issue, cancel and reissue tickets.

`task.sol` preserves the original logic and names, removing only the SPDX comment. Answer locations are one line earlier than `EventTickets.sol`.

## Severity and difficulty

- **Medium** (impact Medium × likelihood High): unauthorized cancellation breaks the admission function, but the contract holds no financial assets. Any outsider can trigger it for an active attendee.
- **Level 1**, proposed: direct conversion of the assignment, with a missing authorization check localized to one function. Confirm classifications during peer review.

Peer review by Quang (05/12/2026): Level 1 kept. The missing authorization check is confined to `cancelTicket` and no restructuring was applied. Medium severity (impact Medium × likelihood High) follows the matrix in the answer-key conventions, consistent with L2-001: the contract holds no assets, while any outsider can cancel an active ticket.

## Tests

```bash
cd benchmark
forge test --match-path 'level-1/L1-006/*' -vv
```

| Test | Checks |
| --- | --- |
| `test_OutsiderCanCancelOnTask` | Outsider cancels an active ticket on the packaged task. |
| `test_OutsiderCanCancelOnOriginal` | Same unauthorized cancellation on the original. |
| `test_OutsiderCannotCancelOnFixed` | Fixed version rejects the outsider and preserves the ticket. |
| `test_OrganizerCanIssueCancelAndReissueOnFixed` | Organizer retains the valid ticket lifecycle. |
| `test_OutsiderCannotIssueOnFixed` | Outsider cannot issue tickets. |
| `test_ZeroAddressRejectedOnFixed` | Zero-address attendee is rejected. |
| `test_DuplicateTicketRejectedOnFixed` | An already-active ticket cannot be issued again. |
| `test_InactiveTicketRejectedOnFixed` | Missing or already-cancelled tickets cannot be cancelled. |

Verified on 2026-12-01 with Foundry 1.9.0 and solc 0.8.24: **8/8 sample tests and 27/27 full-worktree tests passed**, both natively and in Docker `linux/arm64`. Docker ran offline with mounted Forge/solc binaries and read-only source.

Ran on 05/12/2026 in Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 8/8 pass.
