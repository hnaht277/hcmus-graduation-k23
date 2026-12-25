# L2-003 — CredentialRegistry

Level 2 variant of `L1-006` (EventTickets). Status: `official`, revised in [SCRUM-61](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-61) and independently reviewed by My in [SCRUM-65](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-65). Author: Thanh. The first version was authored in [SCRUM-30](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-30) and reviewed in [SCRUM-34](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-34).

Level 1 source: [`benchmark/level-1/L1-006/task.sol`](../../../level-1/L1-006/task.sol), commit `974cc47` ([SCRUM-28](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28)). `source: "final_lab"` is inherited from it.

## Transformations from L1-006

Only the appearance changes (names, business context, code style). **The business logic is the same as L1-006**, following the agreed Level 2 boundary and the `L2-002` reference.

| Change         | L1-006                                                  | L2-003                                                         | `transformations` code |
| -------------- | ------------------------------------------------------- | -------------------------------------------------------------- | ---------------------- |
| Context        | An organizer manages admission tickets for an event     | A training institution manages credentials for recipients      | `change_context`       |
| Names          | See the mapping below                                   | See the mapping below                                          | `rename`               |
| Code structure | The active-state check is written inside `cancelTicket` | The same check is extracted into the internal `_requireActive` | `other`                |

`extract_internal` is not used: that code means extracting the vulnerable code. `_requireActive` only checks state and is correct; the missing authorization stays in `revoke`.

### One-to-one mapping

| L1-006 (`EventTickets`)               | L2-003 (`CredentialRegistry`)                     |
| ------------------------------------- | ------------------------------------------------- |
| `organizer`                           | `issuer`                                          |
| `hasActiveTicket` (`address => bool`) | `hasActiveCredential` (`address => bool`)         |
| `issueTicket(attendee)`               | `award(recipient)`                                |
| `cancelTicket(attendee)`              | `revoke(recipient)` + `_requireActive(recipient)` |
| `NotOrganizer`                        | `NotIssuer`                                       |
| `InvalidAttendee`                     | `InvalidRecipient`                                |
| `TicketAlreadyActive`                 | `CredentialAlreadyActive`                         |
| `TicketNotActive`                     | `CredentialNotActive`                             |

No public function, state variable or business rule is added or missing. Both contracts keep these rules, with checks in the same order:

- The deployer is the immutable organizer/issuer, and only that account can issue/award.
- The zero address is rejected.
- Each address holds at most one active ticket/credential.
- Only an active ticket/credential can be cancelled/revoked, and the same address can then receive one again.

`testFuzz_SameBehaviorAsL1006` runs the same random call sequence on both `task.sol` files and compares success, the matching error and the resulting state after every step.

### Changes in SCRUM-61

The previous version (commit `2831f65`) also changed the business logic, which is outside the Level 2 boundary:

| Previous version                                                       | Current version, same as L1-006                   |
| ---------------------------------------------------------------------- | ------------------------------------------------- |
| `bytes32 => Credential` with a struct and `Unset`/`Active`/`Revoked`   | `address => bool`                                 |
| `revoke` took a credential code                                        | `revoke` takes the recipient address              |
| A recipient could hold several credentials                             | One active credential per address                 |
| A revoked code could not be reused and the revoked record was retained | A recipient can be awarded again after revocation |
| Extra `InvalidCredentialId` rule                                       | Removed                                           |

The context, vulnerability type, affected function and severity are unchanged. The answer lines move from 38–39 to 25–26.

## V1 — Unauthorized credential revocation

`revoke` checks that the credential is active but never checks the caller, so any outsider can revoke another recipient's credential. The answer points to lines **25–26** of `task.sol`, the body of `revoke`. Reporting only `_requireActive` does not match the answer's function.

Scenario: the issuer awards a credential to the recipient, then an unrelated outsider calls `revoke(recipient)` once.

`CredentialRegistryFixed.sol` adds `if (msg.sender != issuer) revert NotIssuer();` at the start of `revoke`, as in the L1-006 fix.

`task.sol` is `CredentialRegistry.sol` without the SPDX line and comments.

## Severity

**Medium** (impact Medium × likelihood High), the same as L1-006: any outsider can invalidate a credential without a trusted role or special conditions, but the contract holds no financial assets.

## Difficulty

**Level 2**, confirmed in SCRUM-65: same vulnerability and business logic as L1-006 with `rename`, `change_context` and `other`; still one contract with the vulnerability in one function.

## Possible secondary findings

No events and no issuer rotation, as in L1-006. These are Low/Informational at most and are not in the answer key. Slither 0.11.6 reported 0 results on `task.sol` (25/12/2026).

## Tests

```bash
cd benchmark
forge test --match-path 'level-2/L2-003/*' -vv
```

| Test                                                   | Checks                                                              |
| ------------------------------------------------------ | ------------------------------------------------------------------- |
| `test_OutsiderCanRevokeOnTask`                         | The attack works on `task.sol`, the version sent to the AI          |
| `test_OutsiderCanRevokeOnOriginal`                     | The same attack works on the commented original                     |
| `test_OutsiderCannotRevokeOnFixed`                     | The same attack reverts with `NotIssuer` and the credential is kept |
| `test_RecipientCannotRevokeOnFixed`                    | The recipient has no issuer privileges                              |
| `test_IssuerCanAwardRevokeAndReawardOnAllVersions`     | The valid lifecycle works, including a new award after revocation   |
| `test_RevokingOneRecipientPreservesOtherOnAllVersions` | Revoking one recipient does not affect another                      |
| `test_NonIssuerCannotAwardOnAllVersions`               | Only the issuer can award                                           |
| `test_ZeroRecipientRejectedOnAllVersions`              | The zero address is rejected                                        |
| `test_DuplicateActiveCredentialRejectedOnAllVersions`  | An active credential cannot be awarded again                        |
| `test_InactiveCredentialRejectedOnAllVersions`         | A missing or already revoked credential cannot be revoked           |
| `testFuzz_NonIssuerCannotRevokeOnFixed`                | No caller other than the issuer can revoke on the fixed version     |
| `testFuzz_SameBehaviorAsL1006`                         | Same behavior as L1-006 for random call sequences                   |

The tests import `L1-006/task.sol`, so rerun them if L1-006 changes.

Author-side runs on 25/12/2026 with Forge 1.9.0 and solc 0.8.24:

| Environment                                             | L2-003     | Full benchmark |
| ------------------------------------------------------- | ---------- | -------------- |
| Native                                                  | 12/12 pass | 100/100 pass   |
| Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, `--force`) | 12/12 pass | 100/100 pass   |

The reviewer's run required for `official` is recorded below. The 15/15 results of the previous version (08–09/12/2026) no longer apply.

## Independent review (SCRUM-65)

Reviewer: My. Date: 25/12/2026. Reviewed revision: commit `b6e7ae5`. Decision: **accepted**, no corrections required.

- The one-to-one mapping matches `L1-006/task.sol`; extracting `_requireActive` only changes the code style.
- Level 2, Medium severity, function `revoke` and answer lines 25–26 are confirmed.
- `task.sol` and `description.md` do not disclose the vulnerability; `answer_key.json` passes the schema.
- No unintended secondary vulnerability was found; Slither 0.11.6 reported 0 results on `task.sol`.

| Environment (reviewer)                                    | L2-003     |
| --------------------------------------------------------- | ---------- |
| WSL (forge 1.9.0, solc 0.8.24)                            | 12/12 pass |
| Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24) | 12/12 pass |

## Authorship

Thanh selected the L1-006 basis and the training-credential context. Codex assisted with the first version. The finding is inherited from L1-006, so `found_by` remains `author`.
