// SPDX-License-Identifier: MIT

///|
/// Deliberately avoid division and modulo: search for a matching ideal tick.
test "small-domain exhaustive comparison with a nearest-tick oracle" {
  for p in 1..<33 {
    for t in 0..<((p + 1) / 2) {
      for d in 1..<129 {
        let expected = []
        let mut found = false
        for k = 1; k * p <= d + t; k = k + 1 {
          if k * p >= d - t {
            assert_true(!found)
            found = true
            if k > 1 {
              expected.push(Gap(1, (k - 1).to_int64()))
            }
          }
        }
        if !found {
          expected.push(OffGrid(1, d.to_int64()))
        }
        assert_true(
          audit([13L, 13L + d.to_int64()], p.to_int64(), t.to_int64()) ==
          Some(expected),
        )
      }
    }
  }
}

///|
test "maximum period and adjacent timestamps near Int64 ceiling" {
  let m = 9223372036854775807L
  assert_true(audit([0L, m], m, 0L) == Some([]))
  assert_true(audit([m, m - 1L, m], 1L, 0L) == Some([Backward(1)]))
  assert_true(audit([0L, m], 1L, 0L) == Some([Gap(1, m - 1L)]))
}

///|
test "duplicate runs and consecutive resets survive every singleton feed" {
  let stream = Stream::new(1L, 0L).unwrap()
  let got = []
  for x in [5L, 5L, 5L, 3L, 1L, 2L] {
    for event in stream.feed([x]).unwrap() {
      got.push(event)
    }
  }
  assert_true(got == [Duplicate(1), Duplicate(2), Backward(3), Backward(4)])
}

///|
test "summary rejects forged gap sizes and handles empty data" {
  assert_true(summarize([Gap(1, 0L)]) == None)
  assert_true(summarize([Gap(2, -2L)]) == None)
  assert_true(summarize([]).unwrap().missing == 0L)
}
