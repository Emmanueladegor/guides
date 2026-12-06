import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = await readFile(new URL('../js/lesson_position.js', import.meta.url), 'utf8')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)

test('lesson navigation moves focus and scroll once; saving within a lesson does not', () => {
  let focused = 0, scrolled = 0
  const target = {focus: options => { assert.equal(options.preventScroll, true); focused++ }, scrollIntoView: () => scrolled++}
  globalThis.window = {dispatchEvent: () => true}
  const instance = {...hook, el: {dataset: {lessonKey: 'first'}, querySelector: () => target}}
  instance.mounted()
  instance.updated()
  assert.equal(focused, 0)
  instance.el.dataset.lessonKey = 'second'
  instance.updated()
  assert.equal(focused, 1)
  assert.equal(scrolled, 1)
  instance.updated()
  assert.equal(focused, 1)
})

test('the existing smooth-scroll owner can handle navigation without a second native scroll', () => {
  let scrolled = 0, focused = 0
  globalThis.window = {dispatchEvent: event => { assert.equal(event.type, 'guides-lesson-navigation'); return false }}
  const instance = {...hook, el: {dataset: {lessonKey: 'first'}, querySelector: () => ({focus: () => focused++, scrollIntoView: () => scrolled++})}}
  instance.mounted()
  instance.el.dataset.lessonKey = 'second'
  instance.updated()
  assert.equal(focused, 1)
  assert.equal(scrolled, 0)
})

test('restoring saved work focuses the editor through the existing scroll owner', () => {
  let restore, focused = 0, scrolled = 0
  globalThis.requestAnimationFrame = callback => callback()
  globalThis.window = {dispatchEvent: () => false}
  const target = {focus: () => focused++, scrollIntoView: () => scrolled++}
  const instance = {...hook, handleEvent: (name, callback) => { assert.equal(name, 'exercise-restored'); restore = callback }, el: {dataset: {lessonKey: 'first'}, querySelector: selector => { assert.equal(selector, '#evidence_text'); return target }}}
  instance.mounted()
  restore()
  assert.equal(focused, 1)
  assert.equal(scrolled, 0)
})
