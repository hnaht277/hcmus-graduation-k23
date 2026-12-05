# L2-001 EquipmentRental

Draft converted from [Quang's week 2 final assignment](https://github.com/hnaht277/hcmus-graduation-k23/tree/09788617e6cb682946ab7007633392c54e1f5b94/learning/week02/quang/bai-tap-contract). The original and fixed reference contracts and their interface come from that revision. The task combines the original interface and contract in one file, strips comments, and uses the public name `EquipmentRental`. Answer locations refer to the packaged task.

## Review

- Level 2 is provisional. The rental setting includes both rental-credit accounting and locked deposits. Confirm whether any finding requires multiple public functions or contracts under the Level 3 rule.
- The discount setting and calculation affect quotes. Rental bookings use the constant rental fee. Confirm the proposed Low impact for V2 and V4, and the Medium impact of unpaid credits and reduced collateral coverage for V3 and V5.

Peer review by Khang (05/12/2026): Level 2 kept. Each finding sits in one function, and the extra calls in the V1 and V5 scenarios only set up state, the same reasoning used for L1-008. Impact, likelihood and severity of V1-V5 match the matrix. V2 and V4 stay Low because `quoteDiscount` is only an advisory view that no booking uses.

## Test coverage

`EquipmentRental.t.sol` defines 16 tests. Each finding has a test on `../task.sol`, a test on `EquipmentRentalVulnerable.sol`, and a test on `EquipmentRentalFixed.sol`. Task and original tests share scenario helpers. Each test starts with fresh contracts through `setUp`. The task's token interface is imported as `TaskRentalToken` and explicitly cast from the token address for deployment.

| Finding | Task and original assertions | Fixed assertions |
| --- | --- | --- |
| V1 | A recipient callback drains the 11 ETH pool, leaving Alice's deposit unbacked. | The same callback receives only its 1 ETH deposit, and Alice can recover her 10 ETH. |
| V2 | An outsider changes the discount to 100% and changes the quote. | The same outsider call reverts and preserves the original discount. |
| V3 | A false token payment creates credits that permit a booking with zero token revenue. | The same payment reverts, leaves credits unchanged, and prevents the booking. |
| V4 | A quote for fee 999 at 15% returns 0. | The same quote returns 149. |
| V5 | Withdrawing 3 ETH succeeds while 2 ETH remains marked as locked. | The same withdrawal reverts and preserves balances and locked collateral. |

The remaining test covers the fixed rental lifecycle, including payment, booking, withdrawal of the available deposit, equipment return, and final refund. The helper file supplies the shared rental interface, payment token double, and callback contract.

Status `official` after peer review.

Ran on 05/12/2026 in Docker (ghcr.io/foundry-rs/foundry:v1.9.0, solc 0.8.24): 16/16 pass.

Run the benchmark suite from the repository root after initializing the shared Foundry dependency.

```bash
git submodule update --init -- benchmark/lib/forge-std
cd benchmark
forge build
forge test --match-path "level-2/L2-001/reference/EquipmentRental.t.sol" -vv
```
