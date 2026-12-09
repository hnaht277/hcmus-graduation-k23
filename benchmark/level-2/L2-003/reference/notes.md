# L2-003 — CredentialRegistry

Status: **official**. Ticket: [SCRUM-30](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-30). Author: Thanh. Peer reviewer: My, through [SCRUM-34](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-34); requested corrections in the [PR review](https://github.com/hnaht277/hcmus-graduation-k23/pull/20#issuecomment-7545503361) were addressed, and the sample was accepted on 09/12/2026.

## Provenance and authorship

This new training-credential scenario adapts the access-control finding in [L1-006 / EventTickets](https://github.com/hnaht277/hcmus-graduation-k23/tree/030d1bc3dfbe95d6bf87b23b93f53675f69193c1/benchmark/level-1/L1-006), converted in [SCRUM-28](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-28). That commit is the initial `dev` base used to develop this package; the branch was subsequently rebased onto `e0468c2` after L2-004 was added. `source: "final_lab"` is inherited from L1-006 because this is a Level 2 variant of that final-lab sample. The new business context does not make it an original `new_task`; `origin_task_id: "L1-006"` preserves the relationship to the original vulnerability.

Thanh selected the EventTickets basis and training-credential context, and approved the implementation plan. Codex assisted with the Solidity implementation, tests, packaging and verification. The intended finding is inherited from the author-provided EventTickets sample, rather than newly discovered by an evaluation model; `found_by` remains `author`. This assistance record does not establish team approval or replace the ticket's authorship review.

## Business rules and interface

- The deployment caller is the immutable `issuer`, representing the training institution.
- `award(bytes32,address)` creates an active credential for a nonzero recipient under a nonzero, previously unused code. Only the issuer may award credentials.
- `revoke(bytes32)` is intended to let the issuer revoke an active credential. The vulnerable version omits that authorization check.
- `credentials(bytes32)` publicly returns the recipient and state. States are `Unset = 0`, `Active = 1`, `Revoked = 2`.
- A revoked record retains its recipient, and its code cannot be reused. A recipient can receive a new credential under a different code. No promise of private records, issuer rotation or recipient-initiated revocation is made.
- The contract does not manage ETH or tokens.

## Level 2 transformations

| Aspect     | L1-006                                                                                                      | L2-003                                                                                              | Transformation   |
| ---------- | ----------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------- | ---------------- |
| Context    | Event admission tickets                                                                                     | Training credentials issued by an institution                                                       | `change_context` |
| Names      | `EventTickets`, `organizer`, `issueTicket`, `cancelTicket`, `attendee`, `hasActiveTicket` and ticket errors | `CredentialRegistry`, `issuer`, `award`, `revoke`, `recipient`, `credentials` and credential errors | `rename`         |
| Structure  | Existence check directly in cancellation                                                                    | Active-record lookup and validation extracted into `_requireActive`, returning a storage reference  | `other`          |
| Data model | Address-keyed boolean                                                                                       | Code-keyed `Credential` struct with explicit `Unset`, `Active`, `Revoked` enum states               | `other`          |
| Lifecycle  | Tickets can be cancelled and reissued for an address                                                        | Credential codes are single-use and revoked records remain readable                                 | `other`          |

`extract_internal` is not used: section 3.4 reserves it for extracting the vulnerable code into an internal/private function. Here `_requireActive` correctly validates state; this structural refactoring is recorded as `other`, while the missing authorization remains in `revoke`.

The vulnerability remains localized to `CredentialRegistry.revoke` in one contract. Issuance provides a legitimate starting state; the exploit itself needs only one unauthorized revocation call. It does not rely on a chain of vulnerable public functions or multiple contracts. Proposed difficulty is **Level 2**, subject to peer review.

## V1 — Unauthorized credential revocation

`revoke` uses `_requireActive` to validate state, but never checks the caller. Any outsider can transition another recipient's active credential to `Revoked`. The helper correctly checks the lifecycle; the missing caller check belongs in the public `revoke` operation.

The answer points to **task.sol lines 38–39**, containing the lookup and state transition in `revoke`. Locations count blank lines from 1 on the final, comment-free task. Reporting only `_requireActive` does not match the answer's function under the existing scoring rules.

### Reproduction

1. Deploy each version as the issuer.
2. The issuer awards the same nonzero credential code to the recipient; verify the record is active.
3. As an unrelated outsider, call `revoke` once with that code.
4. Task and original accept the call and mark the credential revoked while retaining its recipient.
5. Fixed rejects the same caller with `NotIssuer()` and preserves the entire record.

The test suite uses the same actors, credential ID and issuance precondition for all three versions. It imports `../task.sol` directly, so evidence covers the actual AI-visible source as well as the commented reference original.

### Fix

`CredentialRegistryFixed.revoke` checks `msg.sender == issuer` before looking up or mutating a credential. The remaining contract logic is identical apart from the reference contract name. A recipient alone cannot revoke a credential. Authorized issuance and revocation still work, including after an unauthorized attempt is rejected.

### Severity

| Finding | Impact | Likelihood | Severity | Rationale                                                                                                                                                                                                               |
| ------- | ------ | ---------- | -------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| V1      | Medium | High       | Medium   | Any outsider can invalidate an existing training credential without a trusted role or special execution conditions. This breaks registry integrity and credential validity, but the contract holds no financial assets. |

`task_severity` is **Medium** under the existing matrix, consistent with the non-financial unauthorized cancellation in L1-006. Code secrecy is not a security assumption: credential records and transaction data are public.

## Tests and reproduction commands

Initialize `benchmark/lib/forge-std` at the repository's pinned commit, then run from `benchmark/`:

```bash
forge test --match-path 'level-2/L2-003/*' -vv
forge test -vv
```

For the standard Docker environment, prepare the `foundry-svm` volume as described in `benchmark/README.md`, then run from `benchmark/`:

```bash
docker run --rm -v "${PWD}:/work" -v foundry-svm:/home/foundry/.svm -w /work ghcr.io/foundry-rs/foundry:v1.9.0 "forge test --force --match-path 'level-2/L2-003/*' -vv"
docker run --rm -v "${PWD}:/work" -v foundry-svm:/home/foundry/.svm -w /work ghcr.io/foundry-rs/foundry:v1.9.0 "forge test --force -vv"
```

| Coverage                                                         | Evidence                                                                                                                        |
| ---------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------- |
| Exploit on AI task and original                                  | `test_OutsiderCanRevokeOnTask`, `test_OutsiderCanRevokeOnOriginal`                                                              |
| Identical exploit blocked on Fixed                               | `test_OutsiderCannotRevokeOnFixed`                                                                                              |
| Recipient lacks issuer privileges; issuer remains able to revoke | `test_RecipientCannotRevokeOnFixed`                                                                                             |
| Deployment role, valid lifecycle and record isolation            | Lifecycle and record-isolation tests on all three versions                                                                      |
| Issuance authorization                                           | Outsider and recipient cannot award credentials on any version                                                                  |
| Input and lifecycle guards                                       | Zero code, zero recipient, duplicate active code, reused revoked code, unset revocation and repeated revocation on all versions |
| Authorization across arbitrary callers and credential codes      | `testFuzz_NonIssuerCannotChangeCredentialOnFixed`, 256 runs                                                                     |

## Verification and review

Initial author-side verification completed on 08/12/2026 with Forge 1.9.0 and solc 0.8.24, before the rebase onto `e0468c2` (the full-benchmark totals below describe that earlier base):

| Environment                                                 | Sample     | Full benchmark |
| ----------------------------------------------------------- | ---------- | -------------- |
| Native, `SVM_HOME=/private/tmp/datn-scrum30-svm`            | 15/15 pass | 87/87 pass     |
| Docker, `ghcr.io/foundry-rs/foundry:v1.9.0`, forced rebuild | 15/15 pass | 87/87 pass     |

The sample includes 256 fuzz runs for non-issuer revocation rejection. Docker tests used an isolated copy of the benchmark; all 46 Solidity sources and `foundry.toml` were compared with the working tree and matched. Local execution logs are retained at `/private/tmp/datn-scrum30-82d21q5l/evidence/` (`native-full.log`, `docker-sample.log`, `docker-full.log`); this temporary path is author-side evidence, not a repository dependency.

JSON Schema validation, metadata/provenance, severity, answer lines 38–39, test paths, task/original equivalence, the minimal reference fix, neutral AI input and registry entry passed verification. Solidity formatting and `git diff --check` also passed. Author-side test evidence does not change the sample's `draft` status or replace peer review.

### Review follow-up — 09/12/2026

Rebased onto `e0468c2` and resolved the registry conflict by preserving L2-003 between L2-002 and L2-004. Corrected `source` to `final_lab` and classified active-state helper extraction as `other`. Solidity sources, tests, the AI-visible description, severity and answer locations are unchanged. JSON Schema, metadata consistency, registry ordering/upstream preservation and `git diff --check` passed. Native integration on the rebased tree (`SVM_HOME=/private/tmp/datn-scrum30-svm forge test -vv`, Forge 1.9.0, solc 0.8.24) passed 91/91 tests across 13 suites, including 15/15 L2-003 tests and 256 fuzz runs. Log: `/private/tmp/scrum30-post-review-native.log`. Docker was not rerun for this metadata-only revision; the earlier Docker results above remain historical evidence. The sample remains `draft`; reviewer assignment and final acceptance are left to My.

### Peer review — 09/12/2026

Run on 09/12/2026 with Forge 1.9.0, solc 0.8.24: 15/15 pass.

Run on 09/12/2026 in Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, solc 0.8.24): 15/15 pass.

### AI input and secondary observations

- The AI-visible input consists only of `task.sol` and the three English functional sentences in `description.md`. It contains no comments, source links, finding metadata, test output or reference material.
- Removing comments from the original preserves the task's Solidity tokens. Fixed differs only by its contract name and the added revocation authorization check.
- The task has no external calls, asset accounting or iteration over attacker-controlled collections. Manual source inspection identified no additional intended High/Medium finding.
- Missing events or issuer rotation do not change the stated business rules. If an evaluator reports an unexpected genuine vulnerability, follow the existing manual-review and reclassification rules rather than assuming a false positive. Low/Informational observations stay in the secondary-warning workflow.

Peer review must confirm originality, the Level 2 boundary, severity, answer locations, the neutral description and the completeness of the tests. Only the peer reviewer may record review acceptance and the subsequent transition to `official` under the current conventions. No Gemini/model evaluation is included in this task.
