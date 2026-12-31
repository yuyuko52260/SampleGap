// SPDX-License-Identifier: MIT

///|
test "100, 250, 500 and 1000 Hz with microsecond jitter" {
  for p in [10000L, 4000L, 2000L, 1000L] {
    let xs = [0L, p + 1L, 3L * p, 4L * p + 2L]
    assert_true(audit(xs, p, 1L) == Some([Gap(2, 1L), OffGrid(3, p + 2L)]))
  }
}

///|
test "million ticks with a missing sample at a chunk boundary" {
  let s = Stream::new(4L, 0L).unwrap()
  let xs = Array::makei(1000000, i => {
    (if i < 500000 { i } else { i + 1 }).to_int64() * 4L
  })
  let expected = Some([Gap(500000, 1L)])
  assert_true(audit(xs, 4L, 0L) == expected)
  for k in 0..<100 {
    let result = s.feed(Array::makei(10000, i => xs[k * 10000 + i]))
    assert_true(result == (if k == 50 { expected } else { Some([]) }))
  }
}

///|
test "reject ambiguous clock and invalid columns" {
  assert_true(Stream::new(4L, 2L) is None)
  assert_true(read_ticks("a,b\n1,2", 2) is None)
  assert_true(read_ticks("a,b\n1,2", -1) is None)
  assert_true(
    read_ticks("t\n9223372036854775807", 0) == Some([9223372036854775807L]),
  )
  assert_true(report_csv([]) == "index,event,value\n")
}
