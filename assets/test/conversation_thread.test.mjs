import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = await readFile(new URL('../js/conversation_thread.js', import.meta.url), 'utf8')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('follows saved messages but does not pull a reader away from earlier messages', () => {
  let scroll, saved, callback, removed = false
  globalThis.requestAnimationFrame = cb => {callback = cb; return 1}
  globalThis.cancelAnimationFrame = () => {callback = null}
  const instance = {...hook, el: {scrollHeight: 1000, scrollTop: 0, clientHeight: 400, addEventListener: (_, fn) => scroll = fn, removeEventListener: () => removed = true}, handleEvent: (_, fn) => saved = fn}
  instance.mounted(); callback(); assert.equal(instance.el.scrollTop, 1000)
  instance.el.scrollTop = 100; scroll(); callback = null; instance.updated(); assert.equal(callback, null)
  saved(); callback(); assert.equal(instance.el.scrollTop, 1000)
  instance.destroyed(); assert.equal(removed, true); assert.equal(callback, null)
})
