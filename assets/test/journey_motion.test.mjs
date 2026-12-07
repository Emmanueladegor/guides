import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = (await readFile(new URL('../js/journey_motion.js', import.meta.url), 'utf8')).replace('import {gsap} from "gsap"', 'const gsap = {registerPlugin(){},timeline(){return {fromTo(){return this},revert(){}}}}')
const patched = source.replace('import {Flip} from "gsap/Flip"', 'const Flip = {}')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(patched).toString('base64')}`)
test('saving clears only when a persisted version arrives and stage changes reveal the next question',async()=>{
  let cleared=0, revealed=0
  const h={...hook,version:'1',stage:'0',el:{dataset:{version:'1',stage:'0'},classList:{remove:()=>cleared++}},reveal:()=>revealed++,startPrompts:()=>{}}
  h.updated(); assert.equal(cleared,0)
  h.el.dataset.version='2';h.updated();assert.equal(cleared,0);await new Promise(resolve=>setTimeout(resolve,1000));assert.equal(cleared,1);assert.equal(revealed,0)
  h.el.dataset.stage='1';h.updated();assert.equal(revealed,1)
})
test('reduced motion skips tween but still focuses the new question',()=>{
 let focused=0,reverted=0
 globalThis.window={scrollY:200,scrollTo:()=>{}}
 const h={...hook,reduced:()=>true,preference:{matches:true},animation:{revert:()=>reverted++},el:{getBoundingClientRect:()=>({top:20}),querySelector:()=>({querySelector:()=>({focus:()=>focused++})})}}
 h.reveal(true); assert.equal(focused,1);assert.equal(reverted,1)
})

test('typing suggestions never overwrite an answer, and reduced motion uses a static example',()=>{
 const input={dataset:{typingPrompts:'First example|Second example'},value:'My own answer',placeholder:'',isConnected:true}
 globalThis.document={activeElement:null}
 const h={...hook,reduced:()=>false,el:{querySelector:()=>input,classList:{toggle(){}}}}
 h.startPrompts();clearTimeout(h.promptTimer)
 assert.equal(input.value,'My own answer')
 assert.equal(input.placeholder,'First example')
 h.reduced=()=>true;h.startPrompts()
 assert.equal(input.placeholder,'First example')
 assert.equal(input.value,'My own answer')
})

test('question navigation does not race the shared Lenis owner with native scrolling',()=>{
 let nativeScroll=0,focused=0,target
 const panel={querySelector:()=>({focus:()=>focused++}),querySelectorAll:()=>[]}
 globalThis.CustomEvent=class{constructor(type,options){this.type=type;this.detail=options.detail;this.defaultPrevented=false}preventDefault(){this.defaultPrevented=true}}
 globalThis.window={dispatchEvent:event=>{target=event.detail.target;event.preventDefault()},scrollTo:()=>nativeScroll++}
 const h={...hook,reduced:()=>false,chapter:0,el:{dataset:{chapter:'0'},querySelector:()=>panel,querySelectorAll:()=>[]}}
 h.reveal(true)
 assert.equal(focused,1);assert.equal(nativeScroll,0);assert.equal(target,h.el)
})
