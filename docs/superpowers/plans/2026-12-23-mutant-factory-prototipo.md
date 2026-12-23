# Phase 2 — playable local prototype

Approved implementation order: economy, plot allocation, catalog, public conveyor, secure inventory, assembly, production, food/mutation, contract, playtests. Spec: `docs/design/Mutant_Factory_GDD_v0.2.md`.

## Global constraints
- Work directly in `development`; promote only verified changes. No publishing, Robux, payment or third-party models.
- Use native Script Sync; runtime-created graybox is reproducible from source. Server owns state, offers, rates, distance checks and rewards. Client only requests actions and displays state.
- Six equivalent plots; one machine/creature each. Initial four units and 100 M, first assembly free, subsequent 25 M; production collected manually, 600-second cap, no offline income.
- Full 28 catalog definitions (8 starter/common-uncommon original prototype pieces; higher tiers are provisional primitives). Seven tier probabilities and independent guarantees from GDD; no paid or community luck yet.
- Local unpublished playtest uses in-memory profiles, reconnect recovery within the same server; cross-server saves require separate published test environment and permission. Never request publishing or weaken app security for this prototype.

## Tasks (ordered)
1. Economy: `GameState.new`, `spend`, `credit`; test new balance, invalid/negative expense, insufficient funds.
2. Plots: `Plots.new`, `assign`, `release`; test uniqueness/full/reuse.
3. Catalog: definitions + lookup, 28 strictly increasing rates; verify 4 slots/7 tiers and 100% base weights.
4. Conveyor: independent clocks and weighted selection, fixed visible offer IDs, expiration; atomic buy; two profiles competing for same stock, no debit on failure.
5. Inventory: unique units, capacity 40, protected pending purchase, deposit and recovery; test duplication prevention.
6. Assembly: four valid owned stored units in order, preview cost, no double-use and replace components while retaining creature. First free then 25 M.
7. Production: settle on assembly/swaps, 600-second cap, collect once, no offline accrual.
8. Garden/recipe: two food types, bounded stock, hit validation server, Inferno red/red/yellow, once-per-account 100 M, visual change. Test incorrect sequence and repeated discovery.
9. Contract: accept after discovery, 3 successful practice throws, +60 M once per accepted run. Test invalid claims.
10. Runtime UI and map: proximity prompts with distance/ownership, visible stock and countdowns, slot chooser, oriented food throws with server raycast and animation, HUD. Run domain tests in Studio, inspect solo client/server, save local place, document gaps.

Review focus: malformed remote data, stock race, pending capacity, duplicate units, stale assembly previews, negative credits, production cap, own-base restrictions, repeated rewards, rejoin without income, no real money. Multi-client and published persistence are distinct checks; do not claim they passed unless actually performed.
