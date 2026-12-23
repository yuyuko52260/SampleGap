// SPDX-License-Identifier: MIT

///|
#derive(Eq, Debug)
pub(all) struct Summary {
  duplicates : Int32
  backwards : Int32
  irregular : Int32
  gaps : Int32
  missing : Int64
}

///|
pub fn summarize(events : Array[Event]) -> Summary? {
  let mut duplicates = 0
  let mut backwards = 0
  let mut irregular = 0
  let mut gaps = 0
  let mut missing = 0L
  for e in events {
    match e {
      Duplicate(_) => duplicates += 1
      Backward(_) => backwards += 1
      OffGrid(_, _) => irregular += 1
      Gap(_, n) => {
        if n <= 0L || n > 9223372036854775807L - missing {
          return None
        }
        gaps += 1
        missing += n
      }
    }
  }
  Some({ duplicates, backwards, irregular, gaps, missing, })
}

///|
test "sum missing samples separately from gap count" {
  let s = summarize(audit([0L, 12L, 12L, 2L, 8L], 4L, 0L).unwrap())
  assert_true(
    s ==
    Some({ duplicates: 1, backwards: 1, irregular: 1, gaps: 1, missing: 2, }),
  )
  assert_true(summarize([Gap(1, 9223372036854775807L), Gap(3, 1L)]) == None)
}
