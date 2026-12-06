import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = (await readFile(new URL('../js/journey_motion.js', import.meta.url), 'utf8')).replace('import {gsap} from "gsap"', 'const gsap = {}')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('saving clears only when a persisted version arrives and stage changes reveal the next question',()=>{
  let cleared=0, revealed=0
  const h={...hook,version:'1',stage:'0',el:{dataset:{version:'1',stage:'0'},classList:{remove:()=>cleared++}},reveal:()=>revealed++}
  h.updated(); assert.equal(cleared,0)
  h.el.dataset.version='2';h.updated();assert.equal(cleared,1);assert.equal(revealed,0)
  h.el.dataset.stage='1';h.updated();assert.equal(revealed,1)
})
test('reduced motion skips tween but still focuses the new question',()=>{
 let focused=0,reverted=0
 const h={...hook,preference:{matches:true},animation:{revert:()=>reverted++},el:{querySelector:()=>({querySelector:()=>({focus:()=>focused++})})}}
 h.reveal(true); assert.equal(focused,1);assert.equal(reverted,1)
})
