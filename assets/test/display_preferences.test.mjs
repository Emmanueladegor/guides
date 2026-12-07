import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source=(await readFile(new URL('../js/display_preferences.js',import.meta.url),'utf8'))
  .replace('import gsap from "gsap"','const gsap={registerPlugin(){},ticker:{add(){},remove(){}}}')
  .replace('import {ScrollTrigger} from "gsap/ScrollTrigger"','const ScrollTrigger={update(){}}')
  .replace('import Lenis from "lenis"','class Lenis {on(){} off(){} destroy(){} resize(){}}')
const {default:hook}=await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('system reduced motion works without an on-screen motion button',()=>{
  let detail
  globalThis.window={dispatchEvent:e=>detail=e.detail}
  globalThis.CustomEvent=class {constructor(type,options){this.detail=options.detail}}
  const instance={...hook,motionQuery:{matches:true},reduced:false,el:{querySelector:()=>null}}
  instance.applyMotion()
  assert.deepEqual(detail,{reduced:true})
  assert.equal(instance.lenis,null)
  instance.motionQuery.matches=false
  instance.applyMotion()
  assert.ok(instance.lenis)
  instance.stopScroll()
  assert.equal(instance.lenis,null)
})

test('setup shares the root Lenis owner when motion is enabled',()=>{
 globalThis.window={dispatchEvent(){}}
 globalThis.CustomEvent=class {}
 const instance={...hook,motionQuery:{matches:false},reduced:false,el:{querySelector:s=>s==='#guided-journey'?{}:null}}
 instance.applyMotion()
 assert.ok(instance.lenis)
})

test('question navigation resizes and delegates once to the shared owner without locking gestures',()=>{
 const calls=[]
 const target={}
 const h={...hook,el:{contains:node=>node===target},lenis:{resize:()=>calls.push('resize'),scrollTo:(node,options)=>calls.push({node,options})}}
 let prevented=false
 h.navigateJourney({detail:{target},preventDefault:()=>prevented=true})
 assert.equal(calls[0],'resize');assert.equal(calls[1].node,target)
 assert.equal(calls[1].options.lock,false);assert.equal(calls[1].options.duration,.55);assert.equal(prevented,true)
})

test('LiveView patches retain one scroll owner instead of recreating it',()=>{
 globalThis.window={dispatchEvent(){}}
 globalThis.CustomEvent=class {}
 const h={...hook,motionQuery:{matches:false},reduced:false,el:{querySelector:()=>null},applyTheme(){}}
 h.applyMotion();const owner=h.lenis
 h.updated();h.updated()
 assert.equal(h.lenis,owner)
 h.stopScroll();assert.equal(h.lenis,null)
})
