///|
/// A strict decimal quantity parser for a future import boundary.
/// Only an optional ASCII minus sign and ASCII digits are accepted.
#derive(Eq, Debug)
pub(all) enum QuantityParseError {
  EmptyQuantity
  InvalidQuantitySyntax
  QuantityOutOfRange
}

///|
/// Parse signed 64-bit units exactly, without floating-point conversion.
/// Negative accumulation avoids overflowing when parsing Int64.MIN.
pub fn parse_quantity(text : String) -> Result[Int64, QuantityParseError] {
  let mut first = true
  let mut negative = false
  let mut seen_digit = false
  let mut value = 0L
  for ch in text {
    if first && ch == '-' {
      negative = true
      first = false
      continue
    }
    first = false
    if ch < '0' || ch > '9' {
      return Err(InvalidQuantitySyntax)
    }
    seen_digit = true
    let digit = (ch.to_int() - '0'.to_int()).to_int64()
    let limit = if negative {
      -9223372036854775807L - 1L
    } else {
      -9223372036854775807L
    }
    if value < limit / 10L {
      return Err(QuantityOutOfRange)
    }
    value = value * 10L
    if value < limit + digit {
      return Err(QuantityOutOfRange)
    }
    value -= digit
  }
  if !seen_digit {
    return if first { Err(EmptyQuantity) } else { Err(InvalidQuantitySyntax) }
  }
  Ok(if negative { value } else { -value })
}

///|
test "quantity parser preserves 64-bit precision" {
  assert_eq(parse_quantity("9007199254740993"), Ok(9007199254740993L))
  assert_eq(parse_quantity("9223372036854775807"), Ok(9223372036854775807L))
  assert_eq(
    parse_quantity("-9223372036854775808"),
    Ok(-9223372036854775807L - 1L),
  )
  assert_eq(parse_quantity("-0"), Ok(0L))
}

///|
test "quantity parser rejects invalid syntax and overflow" {
  assert_true(parse_quantity("") is Err(EmptyQuantity))
  for invalid in ["-", "+1", " 1", "1.0", "1e3", "１２", "12x"] {
    assert_true(parse_quantity(invalid) is Err(InvalidQuantitySyntax))
  }
  assert_true(parse_quantity("9223372036854775808") is Err(QuantityOutOfRange))
  assert_true(parse_quantity("-9223372036854775809") is Err(QuantityOutOfRange))
}
