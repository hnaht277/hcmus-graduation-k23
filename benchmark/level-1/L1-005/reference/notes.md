# L1-005 - RewardPool

Converted from [Thanh's week 2 Lab 4](https://github.com/hnaht277/hcmus-graduation-k23/tree/233510654f532ad271c058382052efe7e5f35e17/learning/week02/thanh/lab4). Revised on 2026-12-06 after [Quang's review in SCRUM-23](https://hcmus-graduation-k23.atlassian.net/browse/SCRUM-23). As reported by Thanh, Quang accepted the technical revision and the team selected option A for A3. Status remains `draft` pending review of the final AI-visible description. The source commit exists on the `documentation` branch; it need not be an ancestor of `dev`.

## Findings and fixes

- **V1 — arithmetic precision**, `distribute`, task line 25: division truncates each fractional stake before multiplication. With 6 ETH and 4 ETH stakes, a 1 ETH distribution credits neither participant; claims leave the reward ETH stuck. The fixed version computes rewards through a scaled reward-per-share accumulator, crediting and paying 0.6/0.4 ETH in the same scenario.
- **V2 — denial of service**, `distribute`, task lines 23–26: anyone can grow the staker list by making positive deposits from distinct addresses. Distribution visits every staker, and no function removes stakers. The revised fixture uses 10,000 addresses, each contributing 1 wei, and demonstrates failure even when the call receives the entire 60,000,000-gas budget of the modeled block.

`task.sol` and `reference/RewardPool.sol` remain unchanged. The AI-visible `description.md` adds one business-rule sentence for option A, as documented below. Answer locations still refer to the final task source after removing the SPDX comment.

### V2 deployment model and test interpretation (A1)

The benchmark models a deployment with a **60,000,000-gas block limit**. This is an explicit test assumption, not a claim about the current limit of every chain. An actual distribution transaction has less gas available for execution after intrinsic costs, so allowing the contract call the entire block budget is conservative.

The 10,000-staker fixture represents deposits accumulated across many prior transactions. Setup gas metering is paused only while constructing this state, then resumed before distribution. `vm.cool` makes the pool's storage cold to model a later transaction. Both task and original fail at 60M gas, with empty return data and full rollback of the incoming reward ETH. A diagnostic call with the same state, caller and value succeeds with 100M gas and measures more than 60M gas consumption, ruling out authorization or insufficient funding. **The 100M call is a diagnostic in the test harness and is not a valid transaction in this deployment model.** Inspect `-vvvv` traces for `OutOfGas`.

This replaces the former evidence of failure at 5M followed by success at 30M. The old test showed an insufficient caller-selected budget, rather than exceeding the modeled block ceiling. Gas thresholds depend on compiler configuration and the EVM environment; remeasure before using this finding for a different deployment model.

### Fixed reward accounting (A2)

The fixed version removes `MAX_STAKERS` and the distribution loop. Each distribution updates `rewardPerShare` at scale `1e27`; `rewardDebt` records the portion already accounted for by each account. Before a top-up or claim, pending rewards are settled. New stake cannot earn earlier distributions, existing earned rewards survive a top-up, and fractional wei are retained across settlements and claims. `rewards(address)` remains available as a view of currently claimable whole wei.

Distribution no longer depends on the number of stakers. The same 10,000-staker fixture must distribute successfully within the same 60M call budget and pay every participant 1 wei. The claims represent separate user transactions, so their combined harness gas is excluded from the distribution measurement. A separate regression test ensures that 100 dust stakers cannot prevent a new 10 ETH participant from joining.

As with integer proportional payouts generally, fixed-point rounding can leave dust; the reference does not promise exact division for every possible input. Distribution into an empty pool now reverts instead of accepting unallocatable reward ETH. No principal withdrawal or refund function is added.

## Principal contributions and grading scope (A3)

The team selected **option A: state the non-refundable nature of contributions in the AI-visible description**, as reported by Thanh on 2026-12-06. Contributions determine reward shares and are **not refundable through this contract**. Absence of a principal withdrawal function is a preserved design characteristic, not a third intended vulnerability. No V3 or principal withdrawal function is added.

The third sentence of `description.md` is:

> Contributions are non-refundable and only determine each participant's share of distributed rewards.

This is an intended business rule, not a hint about V1 or V2. The complete description remains three English sentences. The sample has not yet been run against AI, so there are no earlier model results to invalidate; use this final description consistently for all subsequent models and runs.

Apply the existing scoring rules without an A3 exception. If manual review confirms that a High/Medium finding solely treats the intentional absence of principal refunds as a vulnerability, count it as **FP**, because the AI input explicitly states that contributions are non-refundable. Low/Informational findings continue through the existing secondary-warning workflow. A report that reward ETH is uncredited because of division before multiplication still refers to **V1** and must be matched against V1 rather than dismissed as a design observation.

## Severity and difficulty

| Finding | Impact | Likelihood | Severity | Rationale |
| --- | --- | --- | --- | --- |
| V1 | High | High | High | Reward ETH becomes permanently uncredited during normal multi-staker use. |
| V2 | Medium | Medium | Medium | Distribution becomes unavailable above the modeled block ceiling. An attacker needs many funded addresses and deposit transactions; previously credited rewards remain claimable, and failed distributions roll back incoming ETH. |

Task severity remains **High** and difficulty remains **Level 1**: direct conversion of the original lab, with both findings localized to `distribute`. The more elaborate private reference fix does not change the AI-visible task's difficulty. The option A description clarification does not change the two intended findings or their classifications.

## Tests and reproduction

Initialize `benchmark/lib/forge-std` as documented in `benchmark/README.md`, then run:

```bash
cd benchmark
forge test --match-path 'level-1/L1-005/*' -vv
```

Use the standard image and prepared `foundry-svm` volume from the benchmark README for acceptance evidence:

```bash
docker run --rm -v "${PWD}:/work" -v foundry-svm:/home/foundry/.svm -w /work ghcr.io/foundry-rs/foundry:v1.9.0 "forge test --force --match-path 'level-1/L1-005/*' -vv"
```

The test harness needs more gas than one modeled block to construct historical state and run the 100M diagnostic. The 60M ceiling is applied explicitly to the distribution call; do not interpret the total gas of a Foundry test as one deployable transaction.

| Coverage | Tests |
| --- | --- |
| V1, same 6/4 ETH stake and 1 ETH reward scenario | Precision loss on task/original; correct payouts on Fixed. |
| V2, same 10,000-staker and 10,000-wei distribution scenario | Task/original exceed 60M; Fixed distributes below 100,000 gas and all users can claim. |
| Former capacity-lock regression | 100 one-wei stakers do not block a new 10 ETH contributor. |
| Reward accounting | Late joining, top-ups, retained fractional rewards, single/multiple stakers, repeated distributions and claims. |
| Independent fuzz payout oracle | Exact payouts over two distributions with varying stakes and a top-up between rounds. |
| Distribution guards | Only owner can distribute; empty pool rejects reward ETH. |

### Verification on 2026-12-06 (A4)

Chạy ngày 06/12/2026 trong Docker (`ghcr.io/foundry-rs/foundry:v1.9.0`, Forge 1.9.0, solc 0.8.24): **15/15 sample tests pass**, including **256 fuzz cases**; **69/69 full-benchmark tests pass**, with 0 failed and 0 skipped. Both runs used `--force` to rebuild inside the standard image.

| Measurement, including call overhead | Gas |
| --- | ---: |
| Task distribution, 10,000 stakers, successful 100M diagnostic | 77,047,434 |
| Original distribution, same scenario | 77,047,434 |
| Fixed distribution, same scenario within the 60M ceiling | 58,281 |

Both vulnerable sources exhaust the 60M call budget; the successful diagnostic measures a cost above that ceiling. The Fixed pays all 10,000 users without a participant cap.

Tests ran on a temporary copy whose Solidity sources and Foundry configuration match this working tree, using forge-std commit `f3dae6e6ee381f25eb6a246f7da9b85c91a68219` from the repository's submodule pin. Image digest: `sha256:3a392c18f9b16e665e932de159fb6fa9ed972c4b4352f2f76a1a8c7ca9b57d39`.

Status stays `draft`, with `reviewer: Quang`, pending review of the final option A description before promotion under the normal review lifecycle. The technical acceptance reported above does not imply that this new input wording has already been reviewed. Solidity sources, tests and Foundry configuration are unchanged by the option A follow-up, so the Docker results above remain applicable; this follow-up checks the three-sentence description and consistency with the notes and answer key. Earlier results for the old capped implementation do not establish acceptance of this revision.
