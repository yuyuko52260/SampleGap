// SPDX-License-Identifier: MIT
const assert=require('node:assert/strict')
const {spawnSync}=require('node:child_process')
const test=require('node:test')
const file='examples/mixed.csv'
function run(args, input=''){
  return spawnSync(process.execPath,['cli.cjs',...args],{input,encoding:'utf8'})
}
test('complete report and diagnostics',()=>{
  const r=run([file,'4'])
  assert.equal(r.status,0)
  assert.equal(r.stdout,'index,event,value\n2,gap,1\n3,duplicate,\n4,backward,\n5,off_grid,6\n')
  assert.match(r.stderr,/samples=6 anomalies=4 missing=1/)
})
test('strict mode flags anomalies',()=>assert.equal(run([file,'4','0','0','--strict']).status,1))
test('strict mode accepts precise 64-bit ticks',()=>assert.equal(run(['examples/large.csv','4','0','0','--strict']).status,0))
test('nonzero column and jitter',()=>assert.equal(run(['examples/jitter.csv','10','1','1']).stdout,'index,event,value\n3,gap,1\n4,gap,1\n5,off_grid,12\n'))
test('UTF-8 BOM and CRLF via stdin',()=>assert.equal(run(['-','1'],'\uFEFFt\r\n0\r\n1\r\n').stdout,'index,event,value\n'))
for(const [name,p,c,t,input] of [
  ['negative period','-1','0','0','t\n0\n4'],
  ['ambiguous tolerance','4','0','2','t\n0\n4'],
  ['bad column','1','1','0','t\n0\n1'],
  ['oversized period','9223372036854775808','0','0','t\n0\n4'],
  ['header only','1','0','0','t'],
  ['one row','1','0','0','t\n1'],
  ['overflow total','1','0','0','t\n0\n9223372036854775807\n0\n9223372036854775807'],
  ['quoted field','1','0','0','t\n"1"\n2'],
  ['decimal timestamp','1','0','0','t\n1.0\n2'],
  ['inconsistent width','1','0','0','t\n1,2\n3']
])test(name,()=>{
  const r=run(['-',p,c,t],input)
  assert.equal(r.status,2)
  assert.equal(r.stdout,'')
  assert.ok(r.stderr.length)
})
