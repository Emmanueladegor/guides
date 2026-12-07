import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source=(await readFile(new URL('../js/display_preferences.js',import.meta.url),'utf8'))
  .replace('import gsap from "gsap"','const gsap={registerPlugin(){},ticker:{add(){},remove(){}}}')
  .replace('import {ScrollTrigger} from "gsap/ScrollTrigger"','const ScrollTrigger={update(){}}')
  .replace('import Lenis from "lenis"','class Lenis {on(){} off(){} destroy(){}}')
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

test('setup keeps native document scrolling even when motion is enabled',()=>{
 globalThis.window={dispatchEvent(){}}
 globalThis.CustomEvent=class {}
 const instance={...hook,motionQuery:{matches:false},reduced:false,el:{querySelector:s=>s==='#guided-journey'?{}:null}}
 instance.applyMotion()
 assert.equal(instance.lenis,null)
})
