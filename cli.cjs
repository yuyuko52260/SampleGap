#!/usr/bin/env node
// SPDX-License-Identifier: MIT
const fs = require('node:fs')
require('./web/core.js')
require('./web/run.js')
const [file,period,column='0',tolerance='0',flag] = process.argv.slice(2)
if (!period || (flag && flag!=='--strict') || process.argv.length>7) {
  console.error('Usage: node cli.cjs FILE|- PERIOD [COLUMN [TOLERANCE [--strict]]]')
  process.exitCode=file==='--help'?0:2
} else {
  try {
    const result=auditCSV(fs.readFileSync(file==='-'?0:file,'utf8'),column,period,tolerance)
    process.stdout.write(result.csv)
    const anomalies=result.csv.split('\n').length-2
    console.error('samples=%d anomalies=%d missing=%s',result.count,anomalies,result.missing)
    if (flag && anomalies) process.exitCode=1
  } catch(e) {
    console.error(e.message)
    process.exitCode=2
  }
}
