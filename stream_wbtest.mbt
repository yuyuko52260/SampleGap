// SPDX-License-Identifier: MIT

///|
test "every partition of a mixed trace including empty feeds" {
  let xs = [0L, 4L, 12L, 12L, 2L, 8L, 11L]
  for mask in 0..<64 {
    let s = Stream::new(4L, 1L).unwrap()
    let got = []
    let chunk = []
    for i, x in xs {
      chunk.push(x)
      if i == 6 || (mask & (1 << i)) != 0 {
        for e in s.feed(chunk).unwrap() {
          got.push(e)
        }
        chunk.clear()
        assert_true(s.feed([]) == Some([]))
      }
    }
    assert_true(Some(got) == audit(xs, 4L, 1L))
  }
}

///|
test "rejected chunk rolls back both cursor and timestamp" {
  let s = Stream::new(4L, 0L).unwrap()
  assert_true(s.feed([0L]) == Some([]))
  assert_true(s.feed([4L, -1L]) == None)
  assert_true(s.feed([8L]) == Some([Gap(1, 1L)]))
}
