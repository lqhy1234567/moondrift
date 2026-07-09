///| Fast square root approximation for Double using Newton-Raphson
pub fn approx_sqrt(val : Double) -> Double {
  if val <= 0.0 {
    return 0.0
  }
  let mut x = val
  for _i = 0; _i < 12; _i = _i + 1 {
    x = 0.5 * (x + val / x)
  }
  x
}
