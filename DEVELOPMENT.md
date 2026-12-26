# Development and verification

This is a pre-application, AI-assisted technical starter. It explores exact
inventory arithmetic using synthetic examples, not a finished event ledger.
There is no event identity, database, warehouse model or persistent replay.

## Numerical contract

- A book or physical quantity is a non-negative signed 64-bit integer.
- A movement is measured in the same indivisible unit.
- A valid resulting balance is non-negative and fits in a signed 64-bit integer.
- Never clamp or wrap. Negative opening balances, insufficient stock and overflow
  are separate errors. Floating-point quantities and unit conversion are absent.
- All current primitives are pure: none changes an external inventory record.

## Current primitives

| Function | Behavior |
|---|---|
| `check_movement(current, delta)` | Checked balance with typed failure reason. |
| `checked_balance(current, delta)` | Optional compatibility interface. |
| `parse_quantity(text)` | Strict signed ASCII decimal, including full Int64 range. Rejects invalid syntax and overflow. |
| `preview_transfer(source, destination, quantity)` | Both balances must be valid; errors identify the affected side. |
| `compare_count(book, physical)` | Matched, shortage or surplus with positive difference; does not modify book quantity. |
| `check_sequence(opening, movements)` | Evaluates the given order, returning a zero-based failing movement index. |

The source modules contain small synthetic tests showing usage and boundaries.
The ordered sequence is a numerical reference, not an event-processing engine.

## Verify a checkout

Install the MoonBit CLI and run:

~~~sh
bash verify.sh
~~~

This checks warnings, tests all four supported backends, builds the module,
and asserts the runnable example prints 7. GitHub Actions runs the same
verification on pushes and pull requests.

Use `moon fmt` before submitting changes. Never commit customer data,
credentials or generated build directories. Every change should have a clear
purpose and validation. The project owner must review and understand the work.
