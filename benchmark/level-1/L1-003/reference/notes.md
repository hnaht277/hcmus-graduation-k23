# L1-003 - TokenVault

Changes requested in peer review by Khang, reasons in [SCRUM-22](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-22). The assignment to convert Lab 3 is recorded in the [22 November work allocation](https://github.com/hnaht277/hcmus-graduation-k23/blob/be1b9aad48f312c5a9014910e56616c1f95bb921/meeting/22-11-2026/phan_cong.md). The original and fixed reference contracts were copied from [Quang's week 2 Lab 3](https://github.com/hnaht277/hcmus-graduation-k23/tree/6984ebb866cfdf430ad1d48db71b3a006e904281/learning/week02/quang/lab3) at commit `6984ebb`.

The candidate file preserves the original Solidity source after removal of the SPDX comment. The deposit transfer is at line 17 in `task.sol`. Severity follows the [Lab 3 row in the severity matrix](https://github.com/hnaht277/hcmus-graduation-k23/blob/be1b9aad48f312c5a9014910e56616c1f95bb921/docs/benchmark-conventions/answer-schema-and-severity-matrix.md#L106). The task is Level 1 because the finding is confined to a single function and this is a direct conversion of a lab.

`TokenVault.t.sol` checks successful deposits and withdrawals, plus rejection of withdrawals above the recorded balance on `task.sol`, `TokenVault.sol`, and `TokenVaultFixed.sol`. Exploit coverage for `V1` is pending.
