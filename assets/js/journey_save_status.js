// Own this ignored status node so LiveView patches cannot flash its CSS state.
export default {
  mounted() {
    this.panel = this.el.closest('#journey-panel')
    this.pending = new Map()
    this.saved = this.el.dataset.saved === 'true'
    this.online = true
    this.failed = false
    this.lastInput = 0
    this.onInput = event => {
      if (!event.target.closest('#journey-form')) return
      const field = event.target.name?.match(/^journey\[(.+)\]$/)?.[1]
      if (!field) return
      clearTimeout(this.timer)
      this.failed = false
      this.pending.set(field, event.target.value)
      this.lastInput = Date.now()
      this.show(this.online ? 'saving' : 'offline')
    }
    this.panel.addEventListener('input', this.onInput)
    this.handleEvent('journey-saved', ({values}) => {
      this.failed = false
      this.saved = true
      for (const [field, value] of this.pending) {
        if (values[field] === value) this.pending.delete(field)
      }
      if (this.pending.size || !this.online) return
      clearTimeout(this.timer)
      // Keep one steady saving state through short typing pauses and fast replies.
      this.timer = setTimeout(() => {
        if (!this.pending.size && this.online) this.show('saved')
      }, Math.max(0, 1000 - (Date.now() - this.lastInput)))
    })
    this.handleEvent('journey-save-failed', () => {
      clearTimeout(this.timer)
      this.failed = true
      this.show('error')
    })
    this.show(this.saved ? 'saved' : 'ready')
  },
  show(state) {
    this.state = state
    for (const name of ['saving', 'saved', 'error', 'offline']) this.el.classList.toggle(`is-${name}`, name === state)
    this.el.setAttribute('aria-busy', String(state === 'saving'))
    this.el.querySelector('.journey-save-label').textContent = {
      ready: 'Your answers save as you go.',
      saving: 'Saving changes…',
      saved: 'Saved to your account.',
      error: 'Not saved. Keep this page open and review the error above.',
      offline: 'Connection lost. Keep this page open until it reconnects.'
    }[state]
  },
  disconnected() {
    this.online = false
    clearTimeout(this.timer)
    this.show('offline')
  },
  reconnected() {
    this.online = true
    // LiveView form recovery must confirm dirty values before showing success.
    this.show(this.failed ? 'error' : this.pending.size ? 'saving' : this.saved ? 'saved' : 'ready')
  },
  destroyed() {
    clearTimeout(this.timer)
    this.panel.removeEventListener('input', this.onInput)
  }
}
