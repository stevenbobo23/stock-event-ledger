///|
/// Errors are attributed to the affected side of the transfer.
#derive(Eq, Debug)
pub(all) enum TransferPreviewError {
  NonPositiveTransfer
  SourceBalanceError(BalanceError)
  DestinationBalanceError(BalanceError)
}

///|
/// Pure numerical preview of a transfer: both sides must succeed.
/// Returns the resulting source and destination balance as a pair.
/// No input is modified, and no warehouse identities are stored.
pub fn preview_transfer(
  source : Int64,
  destination : Int64,
  quantity : Int64,
) -> Result[(Int64, Int64), TransferPreviewError] {
  if quantity <= 0L {
    return Err(NonPositiveTransfer)
  }
  match check_movement(source, -quantity) {
    Err(error) => Err(SourceBalanceError(error))
    Ok(new_source) =>
      match check_movement(destination, quantity) {
        Err(error) => Err(DestinationBalanceError(error))
        Ok(new_destination) => Ok((new_source, new_destination))
      }
  }
}

///|
test "valid transfer preserves quantity across both balances" {
  assert_eq(preview_transfer(12L, 8L, 5L), Ok((7L, 13L)))
  assert_eq(preview_transfer(12L, 0L, 12L), Ok((0L, 12L)))
}

///|
test "atomic transfer preview rejects inadequate stock or destination overflow" {
  assert_true(
    preview_transfer(3L, 10L, 4L) is Err(SourceBalanceError(InsufficientStock)),
  )
  assert_true(
    preview_transfer(2L, 9223372036854775807L, 1L)
    is Err(DestinationBalanceError(QuantityOverflow)),
  )
  assert_true(
    preview_transfer(2L, -1L, 1L)
    is Err(DestinationBalanceError(InvalidOpeningBalance)),
  )
  assert_true(preview_transfer(2L, 0L, 0L) is Err(NonPositiveTransfer))
  assert_true(preview_transfer(2L, 0L, -1L) is Err(NonPositiveTransfer))
}
