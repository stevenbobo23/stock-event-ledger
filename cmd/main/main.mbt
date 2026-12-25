///|
fn main {
  match @ledger.checked_balance(10L, -3L) {
    Some(balance) => println(balance)
    None => println("invalid inventory movement")
  }
}
