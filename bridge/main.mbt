// SPDX-License-Identifier: MIT

///|
extern "js" fn expose(f : (String, Int32, Int64, Int64) -> String) -> Unit =
  #| f => { globalThis.sampleGap = f }

///|
fn run(text : String, col : Int32, period : Int64, tolerance : Int64) -> String {
  guard @sg.read_ticks(text, col) is Some(xs) else { return "CSV" }
  guard xs.length() >= 2 else { return "SHORT" }
  guard @sg.audit(xs, period, tolerance) is Some(events) else {
    return "CONFIG"
  }
  guard @sg.summarize(events) is Some(summary) else { return "OVERFLOW" }
  "\{xs.length()},\{summary.missing}\n" + @sg.report_csv(events)
}

///|
fn main {
  expose(run)
}
