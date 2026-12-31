// SPDX-License-Identifier: MIT
// Measures CSV ingestion, classification, summary and CSV output together.
const assert = require('node:assert/strict')
const {performance} = require('node:perf_hooks')
require('../web/core.js')
require('../web/run.js')
console.log(process.version, process.platform, process.arch)
for (const n of [10000,100000,1000000]) {
  const csv='ms\n'+Array.from({length:n},(_,i)=>4*(i+(i>=n/2?1:0))).join('\n')
  const times=[]
  for(let trial=0;trial<6;trial++){
    const start=performance.now()
    const r=auditCSV(csv,'0','4','0')
    const elapsed=performance.now()-start
    assert.equal(r.count,n)
    assert.equal(r.csv,'index,event,value\n'+n/2+',gap,1\n')
    if(trial) times.push(elapsed)
  }
  times.sort((a,b)=>a-b)
  console.log(n,'rows, median',times[2].toFixed(1),'ms')
}
