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
}
