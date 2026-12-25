# stock-event-ledger

Pre-application MoonBit starter. The only implemented feature is checked
signed-integer inventory arithmetic; there is no event ledger yet.
This technical initialization was prepared with AI assistance and synthetic
examples. It is not an application or a claim of completed participation.

## Try locally

Install MoonBit from <https://www.moonbitlang.com/download/>.

```sh
moon check --deny-warn
moon test
moon build
moon run cmd/main
```

The example starts with ten units and subtracts three, printing `7`.
Tests cover valid movement, insufficient stock, and integer overflow.

## License

Apache-2.0.
