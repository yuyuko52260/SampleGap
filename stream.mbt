// SPDX-License-Identifier: MIT

///|
/// Each call returns only new events. Invalid chunks leave state intact.
pub struct Stream {
  period : Int64
  tolerance : Int64
  mut last : Int64?
  mut count : Int32
}

///|
pub fn Stream::new(period : Int64, tolerance : Int64) -> Stream? {
  if audit([], period, tolerance) is None {
    return None
  }
  Some({ period, tolerance, last: None, count: 0, })
}

///|
pub fn Stream::feed(self : Stream, xs : Array[Int64]) -> Array[Event]? {
  if xs.length() > 2147483647 - self.count {
    return None
  }
  let events = []
  let mut last = self.last
  for i, x in xs {
    if x < 0L {
      return None
    }
    if last is Some(prev) {
      classify(events, self.count + i, x - prev, self.period, self.tolerance)
    }
    last = Some(x)
  }
  self.last = last
  self.count += xs.length()
  Some(events)
}
