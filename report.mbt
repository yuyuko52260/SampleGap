// SPDX-License-Identifier: MIT

///|
/// Export one row per event. Value is missing count or observed interval.
pub fn report_csv(events : Array[Event]) -> String {
  let b = StringBuilder()
  b.write_string("index,event,value\n")
  for e in events {
    b.write_string(
      match e {
        Duplicate(i) => "\{i},duplicate,\n"
        Backward(i) => "\{i},backward,\n"
        Gap(i, n) => "\{i},gap,\{n}\n"
        OffGrid(i, d) => "\{i},off_grid,\{d}\n"
      },
    )
  }
  b.to_string()
}

///|
test "CSV input to event report" {
  let ticks = read_ticks("t\n0\n4\n12\n12\n2\n8", 0).unwrap()
  let report = report_csv(audit(ticks, 4L, 0L).unwrap())
  assert_true(
    report ==
    "index,event,value\n2,gap,1\n3,duplicate,\n4,backward,\n5,off_grid,6\n",
  )
}
