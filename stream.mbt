/// Each call returns only new events. Invalid chunks leave state intact.
pub struct Stream {
  period : Int64
  tolerance : Int64
  mut last : Int64?
  mut count : Int
}

pub fn Stream::new(period : Int64, tolerance : Int64) -> Stream? {
  if audit([], period, tolerance) is None { return None }
  Some({ period, tolerance, last: None, count: 0 })
}

pub fn Stream::feed(self : Stream, xs : Array[Int64]) -> Array[Event]? {
  if xs.length() > 2147483647 - self.count { return None }
  let events = []
  let mut last = self.last
  for i, x in xs {
    if x < 0L { return None }
    if last is Some(prev) {
      let j = self.count + i
      guard audit([prev,x], self.period, self.tolerance) is Some(pair) else { return None }
      for event in pair {
        events.push(match event {
          Gap(_,n) => Gap(j,n)
          Duplicate(_) => Duplicate(j)
          Backward(_) => Backward(j)
          OffGrid(_,d) => OffGrid(j,d)
        })
      }
    }
    last = Some(x)
  }
  self.last = last
  self.count += xs.length()
  Some(events)
}
