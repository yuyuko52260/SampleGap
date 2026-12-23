// SPDX-License-Identifier: MIT

///|
#derive(Eq, Debug)
pub(all) enum Event {
  Duplicate(Int32)
  Backward(Int32)
  Gap(Int32, Int64)
  OffGrid(Int32, Int64)
}

///|
/// Input: nonnegative ticks, nominal period and tolerance in the same units.
/// Return None for invalid parameters. The index points to the right endpoint.
pub fn audit(
  xs : Array[Int64],
  period : Int64,
  tolerance : Int64,
) -> Array[Event]? {
  if period <= 0L || tolerance < 0L || tolerance > (period - 1L) / 2L {
    return None
  }
  let events = []
  for i, x in xs {
    if x < 0L {
      return None
    }
    if i == 0 {
      continue
    }
    let d = x - xs[i - 1]
    classify(events, i, d, period, tolerance)
  }
  Some(events)
}

///|
fn classify(
  events : Array[Event],
  i : Int32,
  d : Int64,
  period : Int64,
  tolerance : Int64,
) -> Unit {
  if d == 0L {
    events.push(Duplicate(i))
  } else if d < 0L {
    events.push(Backward(i))
  } else {
    let q = d / period
    let r = d % period
    if q > 0L && r <= tolerance {
      if q > 1L {
        events.push(Gap(i, q - 1L))
      }
    } else if period - r <= tolerance {
      if q > 0L {
        events.push(Gap(i, q))
      }
    } else {
      events.push(OffGrid(i, d))
    }
  }
}
