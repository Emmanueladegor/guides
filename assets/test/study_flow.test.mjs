import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = (await readFile(new URL('../js/study_flow.js', import.meta.url), 'utf8')).replace('import gsap from "gsap"', 'const gsap = {set(){}, fromTo(){return {kill(){}}}}')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('study steps validate before advancing, retain inputs and focus the next field',()=>{
  let valid = false, focused = 0
  const input = {reportValidity:()=>valid, focus:()=>focused++}
  const panels = Array.from({length:3},()=>({hidden:false,querySelector:()=>input}))
  const h = {...hook, index:0, panels, reduced:()=>true, updateSummary(){}, el:{querySelectorAll:()=>[],querySelector:()=>null}}
  h.move(1)
  assert.equal(h.index,0)
  valid=true; h.move(1)
  assert.equal(h.index,1); assert.equal(panels[0].hidden,true); assert.equal(panels[1].hidden,false)
  h.move(-1); assert.equal(h.index,0); assert.equal(focused,2)
})
test('LiveView replacement panels are refreshed before restoring the active step',()=>{
  const oldPanels = [{hidden:true},{hidden:true},{hidden:false}]
  const freshPanels = Array.from({length:3},()=>({hidden:false}))
  const h = {...hook,index:2,panels:oldPanels,updateSummary(){},el:{querySelectorAll:selector=>selector === '[data-study-step]' ? freshPanels : []}}
  h.updated()
  assert.equal(freshPanels[0].hidden,true)
  assert.equal(freshPanels[1].hidden,true)
  assert.equal(freshPanels[2].hidden,false)
})
