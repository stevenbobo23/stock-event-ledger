///|
/// An arithmetic sequence failure includes the zero-based movement position.
/// Opening errors are distinguished even when there are no movements.
#derive(Eq, Debug)
pub(all) enum SequenceError {
  InvalidSequenceOpening
  MovementAt(Int32, BalanceError)
}

///|
/// Check an ordered list of movements against a starting quantity.
/// This is a pure arithmetic reference, not an event store or ledger.
pub fn check_sequence(
  opening : Int64,
  movements : Array[Int64],
) -> Result[Int64, SequenceError] {
  if opening < 0L {
    return Err(InvalidSequenceOpening)
  }
  let mut balance = opening
  for index, delta in movements {
    match check_movement(balance, delta) {
      Ok(next) => balance = next
      Err(error) => return Err(MovementAt(index, error))
    }
  }
  Ok(balance)
}

///|
test "sequence arithmetic respects the original order" {
  assert_eq(check_sequence(0L, [5L, -3L, 2L]), Ok(4L))
  assert_true(
    check_sequence(0L, [-3L, 5L, 2L]) is Err(MovementAt(0, InsufficientStock)),
  )
  assert_true(
    check_sequence(2L, [1L, -4L, 8L]) is Err(MovementAt(1, InsufficientStock)),
  )
}

///|
test "empty sequence and maximum quantity" {
  assert_eq(check_sequence(42L, []), Ok(42L))
  assert_true(check_sequence(-1L, []) is Err(InvalidSequenceOpening))
  assert_true(
    check_sequence(9223372036854775807L, [0L, 1L])
    is Err(MovementAt(1, QuantityOverflow)),
  )
}
