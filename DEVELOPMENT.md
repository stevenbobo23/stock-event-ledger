# Development and verification

This repository is a pre-application technical starter, not a completed
inventory event ledger. The current public surface consists of two pure
functions: `check_movement(current, delta)` returns a typed result and
`checked_balance(current, delta)` returns an optional balance.

## Numerical contract

- The opening balance is a non-negative signed 64-bit integer.
- The signed movement is measured in the same indivisible unit.
- A valid result is non-negative and fits in a signed 64-bit integer.
- The typed API reports `InvalidOpeningBalance`, `InsufficientStock` or
  `QuantityOverflow` distinctly; no result clamps or wraps. The optional
  compatibility API maps each error to `None`.
- The function does not mutate state, parse records or persist inventory.

Floating point quantities and unit conversions are intentionally absent.
A caller must choose a fixed unit before passing quantities.

## Verify a checkout

Install the MoonBit CLI and run:

```sh
bash verify.sh
```

This checks warnings, runs tests on all four supported backends, builds the
module and asserts the example's output. Tests use synthetic inputs only,
including a small exhaustive reference domain and 64-bit boundary cases.

Use `moon fmt` before submitting changes. Never include customer data,
credentials or generated build directories in commits. Each change should
have a clear purpose and its own validation.

## Status

This technical starter was prepared with AI assistance. Development of a
full ledger is not claimed here; the project owner must review, understand
and participate in the work.
