// SPDX-License-Identifier: MIT

///|
test "250 Hz: mixed anomalies" {
  assert_true(
    audit([0L, 4L, 12L, 12L, 2L, 8L], 4L, 0L) ==
    Some([Gap(2, 1L), Duplicate(3), Backward(4), OffGrid(5, 6L)]),
  )
}

///|
test "jitter on both sides of a period" {
  assert_true(
    audit([0L, 9L, 20L, 39L, 60L, 72L], 10L, 1L) ==
    Some([Gap(3, 1L), Gap(4, 1L), OffGrid(5, 12L)]),
  )
}

///|
test "no intervals" {
  assert_true(audit([], 1L, 0L) == Some([]))
  assert_true(audit([45L], 1L, 0L) == Some([]))
}

///|
test "invalid inputs" {
  assert_true(audit([], 0L, 0L) == None)
  assert_true(audit([], 4L, 2L) == None)
  assert_true(audit([-1L], 1L, 0L) == None)
  assert_true(audit([], 4L, -1L) == None)
}

///|
test "large tick delta" {
  assert_true(
    audit([0L, 9223372036854775807L], 2L, 0L) ==
    Some([OffGrid(1, 9223372036854775807L)]),
  )
}
