// SPDX-License-Identifier: MIT

///|
fn main {
  match @sg.audit([0L, 4L, 12L, 12L, 2L, 8L], 4L, 0L) {
    Some(events) =>
      for event in events {
        match event {
          Gap(i, n) => println("row \{i}: estimated missing = \{n}")
          Duplicate(i) => println("row \{i}: duplicate")
          Backward(i) => println("row \{i}: clock moved backward")
          OffGrid(i, d) => println("row \{i}: off-grid interval = \{d}")
        }
      }
    None => println("invalid configuration or timestamp")
  }
  let stream = @sg.Stream::new(4L, 0L).unwrap()
  let first = @sg.read_ticks("ms\n0\n4", 0).unwrap()
  let second = @sg.read_ticks("ms\n12\n12\n2\n8", 0).unwrap()
  let events = stream.feed(first).unwrap()
  for e in stream.feed(second).unwrap() {
    events.push(e)
  }
  println(@sg.report_csv(events))
  let summary = @sg.summarize(events).unwrap()
  println("gaps=\{summary.gaps}, missing=\{summary.missing}")
}
