///|
test "typed movement errors distinguish their causes" {
  let invalid = @stock_event_ledger.check_movement(-1L, 2L)
  assert_true(invalid is Err(InvalidOpeningBalance))
  let insufficient = @stock_event_ledger.check_movement(2L, -3L)
  assert_true(insufficient is Err(InsufficientStock))
  let overflow = @stock_event_ledger.check_movement(9223372036854775807L, 1L)
  assert_true(overflow is Err(QuantityOverflow))
}

///|
test "valid movement reports resulting balance" {
  assert_true(@stock_event_ledger.check_movement(4L, -4L) is Ok(0L))
  assert_true(@stock_event_ledger.check_movement(10L, 3L) is Ok(13L))
}

///|
test "option compatibility preserves typed results" {
  for current = -2L; current <= 20L; current = current + 1L {
    for delta = -20L; delta <= 20L; delta = delta + 1L {
      let expected = match @stock_event_ledger.check_movement(current, delta) {
        Ok(balance) => Some(balance)
        Err(_) => None
      }
      assert_eq(@stock_event_ledger.checked_balance(current, delta), expected)
    }
  }
}
