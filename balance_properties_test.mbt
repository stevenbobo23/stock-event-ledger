///|
/// Exhaustively compare the implementation to direct arithmetic over a small
/// domain where signed overflow is impossible.
test "all small balances and signed movements match the reference" {
  for current = -8L; current <= 64L; current = current + 1L {
    for delta = -80L; delta <= 80L; delta = delta + 1L {
      let expected = if current < 0L || current + delta < 0L {
        None
      } else {
        Some(current + delta)
      }
      assert_eq(@stock_event_ledger.checked_balance(current, delta), expected)
    }
  }
}

///|
test "zero movement is an identity for any valid boundary balance" {
  let balances = [0L, 1L, 127L, 2147483648L, 9223372036854775807L]
  for current in balances {
    assert_eq(@stock_event_ledger.checked_balance(current, 0L), Some(current))
  }
}

///|
test "accepted small movement can be reversed without changing balance" {
  for current = 0L; current <= 64L; current = current + 1L {
    for delta = -64L; delta <= 64L; delta = delta + 1L {
      match @stock_event_ledger.checked_balance(current, delta) {
        Some(next) =>
          assert_eq(
            @stock_event_ledger.checked_balance(next, -delta),
            Some(current),
          )
        None => assert_true(current + delta < 0L)
      }
    }
  }
}

///|
test "quantities beyond 32-bit range remain precise" {
  assert_eq(
    @stock_event_ledger.checked_balance(4294967296L, -1L),
    Some(4294967295L),
  )
  assert_eq(
    @stock_event_ledger.checked_balance(1L, 4294967296L),
    Some(4294967297L),
  )
}

///|
test "signed 64-bit boundary matrix" {
  let maximum = 9223372036854775807L
  let minimum = -maximum - 1L
  let cases : Array[(Int64, Int64, Int64?)] = [
    (maximum, 0L, Some(maximum)),
    (maximum, 1L, None),
    (maximum, -maximum, Some(0L)),
    (maximum, minimum, None),
    (0L, maximum, Some(maximum)),
    (0L, minimum, None),
    (0L, -1L, None),
    (minimum, maximum, None),
    (maximum - 1L, 2L, None),
    (1L, -1L, Some(0L)),
  ]
  for entry in cases {
    let (current, delta, expected) = entry
    assert_eq(@stock_event_ledger.checked_balance(current, delta), expected)
  }
}
