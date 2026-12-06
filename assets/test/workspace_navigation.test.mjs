import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source=(await readFile(new URL('../js/workspace_navigation.js',import.meta.url),'utf8')).replace('import {ScrollTrigger} from "gsap/ScrollTrigger"','const ScrollTrigger={refresh(){}}')
const {default:hook}=await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('sidebar restores its preference and toggles accessible state without losing labels',()=>{
  const store=new Map([['guides-sidebar-collapsed','true']]); globalThis.localStorage={getItem:k=>store.get(k),setItem:(k,v)=>store.set(k,v)}
  const attributes={};const toggle={setAttribute:(k,v)=>attributes[k]=v}
  const instance={...hook,el:{dataset:{},querySelector:()=>toggle,querySelectorAll:()=>[],addEventListener(){},removeEventListener(){}}}
  instance.mounted();assert.equal(attributes['aria-expanded'],'false');assert.equal(attributes['aria-label'],'Expand sidebar')
  instance.onClick({target:{closest:()=>toggle}})
  assert.equal(attributes['aria-expanded'],'true');assert.equal(store.get('guides-sidebar-collapsed'),'false')
  instance.updated();assert.equal(instance.el.dataset.collapsed,'false');instance.destroyed()
})

test('narrow screens start with a compact left rail without changing the desktop preference',()=>{
  globalThis.window={matchMedia:()=>({matches:true})}
  globalThis.localStorage={getItem:()=> 'false',setItem:()=>assert.fail('mount must not overwrite preference')}
  const instance={...hook,el:{dataset:{},querySelector:()=>({setAttribute(){}}),querySelectorAll:()=>[],addEventListener(){},removeEventListener(){}}}
  instance.mounted();assert.equal(instance.el.dataset.collapsed,'true');instance.destroyed()
  delete globalThis.window
})
