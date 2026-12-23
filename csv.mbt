// SPDX-License-Identifier: MIT

///|
/// Simple unquoted CSV with a required header and zero-based column.
pub fn read_ticks(csv : String, column : Int32) -> Array[Int64]? {
  if column < 0 || csv.contains("\"") {
    return None
  }
  let lines = csv.trim_end(chars="\r\n").to_owned().split("\n").to_array()
  let out = []
  let mut width = 0
  for i, line in lines {
    let fields = line.to_owned().split(",").to_array()
    if i == 0 {
      width = fields.length()
    }
    if column >= width || fields.length() != width {
      return None
    }
    let field = fields[column].trim().to_owned()
    if field.length() == 0 {
      return None
    }
    if i == 0 {
      continue
    }
    let mut n = 0L
    for j in 0..<field.length() {
      let digit = field[j].to_int() - 48
      if digit < 0 || digit > 9 {
        return None
      }
      let d = digit.to_int64()
      if n > (9223372036854775807L - d) / 10L {
        return None
      }
      n = n * 10L + d
    }
    out.push(n)
  }
  Some(out)
}

///|
test "parse strict decimal ticks without silently skipping corrupt rows" {
  assert_true(read_ticks("id,t\r\na, 4\r\nb,12\r\n", 1) == Some([4L, 12L]))
  for
    bad in [
      "t\n9223372036854775808", "t\n-1", "t\n4,5", "t\n\"2\"", "t\n4\n\n8",
    ] {
    assert_true(read_ticks(bad, 0) == None)
  }
}
