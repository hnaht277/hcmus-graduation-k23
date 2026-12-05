# L1-005 - RewardPool

Converted from [Thanh's week 2 Lab 4](https://github.com/hnaht277/hcmus-graduation-k23/tree/2335106/learning/week02/thanh/lab4). Changes requested in peer review by Quang, reasons in [SCRUM-23](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-23).

## Findings and fixes

- **V1 — arithmetic precision**, `distribute`, task line 25: division truncates each fractional stake before multiplication. With 6 ETH and 4 ETH stakes, a 1 ETH distribution credits neither participant; claims leave the reward ETH stuck. The fixed version multiplies before dividing, crediting 0.6/0.4 ETH.
- **V2 — denial of service**, `distribute`, task lines 23–26: anyone can grow the staker list through deposits, increasing the cost of the distribution loop. With 2,000 stakers and cold storage, the call exhausts 5,000,000 forwarded gas; the same caller and value succeed with 30,000,000 gas. The failure threshold depends on the transaction gas budget.

The reference fix caps distinct stakers at **100** and still allows existing stakers to top up. Distribution at the cap succeeds within the same 5,000,000-gas budget. This capacity restriction needs reviewer agreement. The large-list fixture models stakers accumulated through many deposits.

`task.sol` preserves the original logic and names, removing only the SPDX comment. Answer locations use this final source, one line earlier than `RewardPool.sol`.

## Severity and difficulty

| Finding | Impact | Likelihood | Severity | Rationale |
| --- | --- | --- | --- | --- |
| V1 | High | High | High | Rewards become permanently uncredited during normal use. |
| V2 | Medium | Medium | Medium | Distribution becomes unavailable under a constrained gas budget after enough stakers join. |

Task severity is **High**. Proposed difficulty is **Level 1**: direct conversion of the original lab, with both findings localized to `distribute`. Confirm classifications during peer review.

## Tests

```bash
cd benchmark
forge test --match-path 'level-1/L1-005/*' -vv
```

| Test | Checks |
| --- | --- |
| `test_PrecisionLossOnTask` | Packaged task credits zero and retains the reward ETH after claims. |
| `test_PrecisionLossOnOriginal` | Same precision failure on the original. |
| `test_PrecisionLossPreventedOnFixed` | Fixed version credits and pays 0.6/0.4 ETH. |
| `test_DistributionExceedsGasBudgetOnTask` | Packaged task exhausts the gas budget; higher-gas control succeeds. |
| `test_DistributionExceedsGasBudgetOnOriginal` | Same gas failure and control on the original. |
| `test_StakerGrowthBlockedAndDistributionWorksOnFixed` | Rejects staker 101, distributes to all 100, and permits top-ups. |
| `test_SingleStakerAndRepeatedDistributionsOnFixed` | Repeated distributions and claims work for one staker. |
| `test_MultipleStakersAndRepeatedDistributionsOnFixed` | Repeated distributions preserve proportional payouts. |

Verified on 2026-12-01 with Foundry 1.9.0 and solc 0.8.24: **8/8 sample tests and 27/27 full-worktree tests passed**, both natively and in Docker `linux/arm64`. Docker ran offline with mounted Forge/solc binaries and read-only source.
