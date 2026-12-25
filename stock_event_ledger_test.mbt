///|
test "receipt and shipment" {
  assert_eq(@stock_event_ledger.checked_balance(10L, 5L), Some(15L))
  assert_eq(@stock_event_ledger.checked_balance(10L, -10L), Some(0L))
}

///|
test "reject underflow and negative opening balance" {
  assert_eq(@stock_event_ledger.checked_balance(2L, -3L), None)
  assert_eq(@stock_event_ledger.checked_balance(-1L, 2L), None)
  assert_eq(
    @stock_event_ledger.checked_balance(0L, -9223372036854775807L - 1L),
    None,
  )
}

///|
test "reject overflow" {
  assert_eq(@stock_event_ledger.checked_balance(9223372036854775807L, 1L), None)
  assert_eq(
    @stock_event_ledger.checked_balance(9223372036854775806L, 1L),
    Some(9223372036854775807L),
  )
}
