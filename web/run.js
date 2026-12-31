// SPDX-License-Identifier: MIT
globalThis.auditCSV = function(text, column, period, tolerance) {
  const max = 9223372036854775807n
  function parse(value, limit) {
    if (!/^\d{1,19}$/.test(value) || BigInt(value)>limit)
      throw Error("请输入范围内的非负整数 / unsigned decimal required")
    return BigInt(value)
  }
  const result = globalThis.sampleGap(text.replace(/^\uFEFF/,''), Number(parse(column,2147483647n)), parse(period,max),parse(tolerance,max))
  const errors = {
    CSV:"检查列号、行宽和时间戳。仅支持无引号 CSV / invalid CSV",
    CONFIG:"周期须大于零，容差须小于半周期 / invalid period or tolerance",
    SHORT:"至少需要两条记录 / need two samples",
    OVERFLOW:"缺失总数超出 Int64 范围 / overflow"
  }
  if (errors[result]) throw Error(errors[result])
  const split=result.indexOf('\n')
  const [count, missing]=result.slice(0,split).split(',')
  return {count:Number(count), missing, csv:result.slice(split+1)}
}
