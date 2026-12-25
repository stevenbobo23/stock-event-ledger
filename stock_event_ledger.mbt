///|
/// Distinguishes numerical movement failures so callers can provide
/// meaningful diagnostics instead of silently discarding invalid records.
#derive(Eq, Debug)
pub(all) enum BalanceError {
  InvalidOpeningBalance
  InsufficientStock
  QuantityOverflow
}

///|
/// Checks signed 64-bit inventory arithmetic, preserving the failure reason.
pub fn check_movement(
  current : Int64,
  delta : Int64,
) -> Result[Int64, BalanceError] {
  if current < 0L {
    return Err(InvalidOpeningBalance)
  }
  if delta >= 0L {
    if current > 9223372036854775807L - delta {
      return Err(QuantityOverflow)
    }
  } else if delta < -current {
    return Err(InsufficientStock)
  }
  Ok(current + delta)
}

///|
/// Compatibility helper for callers that only need a valid resulting balance.
pub fn checked_balance(current : Int64, delta : Int64) -> Int64? {
  match check_movement(current, delta) {
    Ok(balance) => Some(balance)
    Err(_) => None
  }
}
