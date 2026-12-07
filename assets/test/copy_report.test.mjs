import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = await readFile(new URL('../js/copy_report.js', import.meta.url), 'utf8')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)

test('report copying reports success only after clipboard write and offers selection on failure', async () => {
  const status={textContent:''}, input={value:'Saved report',focus(){this.focused=true},select(){this.selected=true}}
  let removed=false, copied
  const button={addEventListener(){},removeEventListener(){removed=true}}
  const h={...hook,el:{querySelector:s=>s==='textarea'?input:s==='[data-copy-status]'?status:button}}
  Object.defineProperty(globalThis,'navigator',{configurable:true,value:{clipboard:{writeText:async text=>{copied=text}}}})
  h.mounted(); await h.copy();assert.equal(copied,'Saved report');assert.match(status.textContent,/copied/)
  navigator.clipboard.writeText=async()=>{throw new Error('denied')}
  await h.copy();assert.equal(input.selected,true);assert.equal(input.focused,true);assert.match(status.textContent,/unavailable/)
  h.destroyed();assert.equal(removed,true)
})
