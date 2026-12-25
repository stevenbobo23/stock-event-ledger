///|
/// A preliminary arithmetic primitive for checking an inventory movement.
/// Negative quantities and overflow must be rejected rather than wrapped.
pub fn checked_balance(current : Int64, delta : Int64) -> Int64? {
  if current < 0L {
    return None
  }
  if delta >= 0L {
    if current > 9223372036854775807L - delta {
      return None
    }
  } else if delta < -current {
    return None
  }
  Some(current + delta)
}
