import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = (await readFile(new URL('../js/route_timeline.js', import.meta.url), 'utf8')).replace('import {gsap} from "gsap"', 'const gsap = {timeline(){globalThis.created++;return {fromTo(){return this},revert(){globalThis.reverted++}}}}')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('unchanged saves do not replay routes; changed progress and reduced motion revert old animation', () => {
 globalThis.created=0;globalThis.reverted=0;globalThis.localStorage={getItem:()=>null}
 const h={...hook,preference:{matches:false},el:{textContent:'Upcoming',querySelectorAll:()=>[]}}
 h.draw();h.draw();assert.equal(globalThis.created,1)
 h.el.textContent='Done';h.draw();assert.equal(globalThis.created,2);assert.equal(globalThis.reverted,1)
 h.preference.matches=true;h.signature=null;h.draw();assert.equal(globalThis.created,2);assert.equal(globalThis.reverted,2)
})
