///|
/// Physical counts are observations; they do not modify the book balance.
#derive(Eq, Debug)
pub(all) enum CountDiscrepancy {
  Matched
  Shortage(Int64)
  Surplus(Int64)
}

///|
#derive(Eq, Debug)
pub(all) enum CountError {
  InvalidBookBalance
  InvalidPhysicalCount
}

///|
/// Compare two nonnegative quantities without an overflow-prone signed sum.
/// A shortage or surplus carries a positive absolute quantity.
pub fn compare_count(
  book : Int64,
  physical : Int64,
) -> Result[CountDiscrepancy, CountError] {
  if book < 0L {
    return Err(InvalidBookBalance)
  }
  if physical < 0L {
    return Err(InvalidPhysicalCount)
  }
  if book == physical {
    Ok(Matched)
  } else if book > physical {
    Ok(Shortage(book - physical))
  } else {
    Ok(Surplus(physical - book))
  }
}

///|
test "count classification retains difference magnitude" {
  assert_eq(compare_count(8L, 8L), Ok(Matched))
  assert_eq(compare_count(8L, 3L), Ok(Shortage(5L)))
  assert_eq(compare_count(8L, 13L), Ok(Surplus(5L)))
  assert_eq(
    compare_count(0L, 9223372036854775807L),
    Ok(Surplus(9223372036854775807L)),
  )
  assert_eq(
    compare_count(9223372036854775807L, 0L),
    Ok(Shortage(9223372036854775807L)),
  )
}

///|
test "negative counts are never silently repaired" {
  assert_true(compare_count(-1L, 1L) is Err(InvalidBookBalance))
  assert_true(compare_count(1L, -1L) is Err(InvalidPhysicalCount))
}
