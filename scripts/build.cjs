// SPDX-License-Identifier: MIT
const fs=require('node:fs')
require('node:child_process').execFileSync('moon',['build','bridge','--target','js','--release'],{stdio:'inherit'})
const js=fs.readFileSync('_build/js/release/build/bridge/bridge.js','utf8')
fs.writeFileSync('web/core.js','// Generated from MoonBit by scripts/build.cjs. Do not edit.\n'+js.replace(/\r\n/g,'\n'))
