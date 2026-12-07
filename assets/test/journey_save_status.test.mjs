import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source = await readFile(new URL('../js/journey_save_status.js', import.meta.url), 'utf8')
const {default: hook} = await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
const setup = t => {
  t.mock.timers.enable({apis: ['setTimeout', 'Date'], now: 10000})
  const handlers = {}, label = {}, classes = new Set()
  const panel = {addEventListener() {}, removeEventListener() {}}
  const instance = {...hook, el: {dataset: {saved: 'true'}, closest: () => panel, querySelector: () => label, setAttribute() {}, classList: {toggle: (name, on) => on ? classes.add(name) : classes.delete(name)}}, handleEvent: (name, fn) => handlers[name] = fn}
  instance.mounted()
  const input = value => instance.onInput({target: {name: 'journey[skills]', value, closest: () => panel}})
  return {instance, handlers, input, classes, label}
}
test('fast save replies and short typing pauses keep a steady spinner until idle', t => {
  const {instance, handlers, input, classes} = setup(t)
  input('React'); handlers['journey-saved']({values: {skills: 'React'}})
  t.mock.timers.tick(600)
  assert.equal(instance.state, 'saving')
  input('React, SQL'); handlers['journey-saved']({values: {skills: 'React, SQL'}})
  t.mock.timers.tick(999)
  assert(classes.has('is-saving'))
  t.mock.timers.tick(1)
  assert.equal(instance.state, 'saved')
  instance.destroyed()
})
test('a reply for older text cannot mark newer edits saved', t => {
  const {instance, handlers, input} = setup(t)
  input('React'); input('React, SQL')
  handlers['journey-saved']({values: {skills: 'React'}})
  t.mock.timers.tick(3000)
  assert.equal(instance.state, 'saving')
  handlers['journey-saved']({values: {skills: 'React, SQL'}})
  t.mock.timers.tick(1)
  assert.equal(instance.state, 'saved')
})
test('failure, disconnection and teardown cancel pending success updates', t => {
  const {instance, handlers, input} = setup(t)
  input('SQL'); handlers['journey-saved']({values: {skills: 'SQL'}})
  handlers['journey-save-failed']({})
  t.mock.timers.tick(1500)
  assert.equal(instance.state, 'error')
  instance.disconnected(); instance.reconnected()
  assert.equal(instance.state, 'error')
  input('Elixir'); instance.disconnected()
  t.mock.timers.tick(1500)
  assert.equal(instance.state, 'offline')
  instance.reconnected()
  assert.equal(instance.state, 'saving')
  handlers['journey-saved']({values: {skills: 'Elixir'}})
  instance.destroyed()
  t.mock.timers.tick(1500)
  assert.equal(instance.state, 'saving')
})
