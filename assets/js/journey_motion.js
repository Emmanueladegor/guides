import {gsap} from "gsap"
import {Flip} from "gsap/Flip"
gsap.registerPlugin(Flip)

export default {
  mounted() {
    this.direction = 1
    this.stage = this.el.dataset.stage
    this.version = this.el.dataset.version
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.reduced = () => { try { return this.preference.matches || localStorage.getItem("guides-reduced-motion") === "true" } catch (_) { return this.preference.matches } }
    this.onInput = e => { if (e.target.closest("#journey-form")) { clearTimeout(this.saveTimer); this.el.classList.add("journey-saving") } }
    this.el.addEventListener("input", this.onInput)
    this.onAdvance = e => {
      const action = e.type === "submit" ? e.target.id === "journey-form" : e.target.closest('[phx-click="choose"], [phx-click="back"], #confirm-skills, [phx-click="edit_skill_input"]')
      if (!action || this.reduced()) return
      this.direction = e.target.closest('[phx-click="back"], [phx-click="edit_skill_input"]') ? -1 : 1
      this.departure?.revert()
      this.departure = gsap.to(this.el.querySelector("#journey-question"), {y: -8, opacity: .65, duration: .16, ease: "power2.inOut"})
    }
    this.el.addEventListener("click", this.onAdvance)
    this.el.addEventListener("submit", this.onAdvance)
    this.onMotion = () => { this.animation?.revert(); this.mapAnimation?.revert(); this.nodeAnimation?.revert(); this.thinking?.revert(); this.chipAnimation?.revert(); this.departure?.revert(); this.startPrompts() }
    this.preference.addEventListener("change", this.onMotion)
    window.addEventListener("guides-motion-change", this.onMotion)
    this.reveal(false)
    this.startPrompts()
  },
  beforeUpdate() {
    this.chipAnimation?.progress(1)
    this.chipAnimation?.kill()
    const chips = this.el.querySelectorAll(".skill-chip")
    if (chips.length) this.animation?.progress(1)
    this.chipState = !this.reduced() && chips.length ? Flip.getState(chips) : null
  },
  updated() {
    this.departure?.revert()
    this.departure = null
    if (this.version !== this.el.dataset.version) {
      this.version = this.el.dataset.version
      clearTimeout(this.saveTimer)
      this.saveTimer = setTimeout(() => this.el.classList.remove("journey-saving"), 900)
    }
    if (this.stage !== this.el.dataset.stage) {
      this.stage = this.el.dataset.stage
      this.reveal(true)
      this.startPrompts()
    } else if (this.chipState && !this.reduced()) {
      this.chipAnimation = Flip.from(this.chipState, {targets: this.el.querySelectorAll(".skill-chip"), duration: .32, ease: "power3.out", onEnter: elements => gsap.fromTo(elements, {scale: .9, opacity: 0}, {scale: 1, opacity: 1, duration: .25, clearProps: "transform,opacity"})})
    }
    this.chipState = null
  },
  startPrompts() {
    clearTimeout(this.promptTimer)
    this.el.classList.toggle("journey-reduced", this.reduced())
    const input = this.el.querySelector("[data-typing-prompts]")
    if (!input) return
    const examples = input.dataset.typingPrompts.split("|")
    if (this.reduced()) { input.placeholder = examples[0]; return }
    let index = 0, count = 0, deleting = false
    const tick = () => {
      if (!input.isConnected) return
      if (input.value || document.activeElement === input) {
        input.placeholder = examples[index]
        this.promptTimer = setTimeout(tick, 500)
        return
      }
      count += deleting ? -1 : 1
      input.placeholder = examples[index].slice(0, count)
      let delay = deleting ? 20 : 45
      if (count >= examples[index].length) { deleting = true; delay = 2200 }
      if (count <= 0) { deleting = false; index = (index + 1) % examples.length; delay = 400 }
      this.promptTimer = setTimeout(tick, delay)
    }
    tick()
  },
  reveal(focus) {
    this.animation?.revert()
    this.thinking?.revert()
    const panel = focus ? this.el.querySelector("#journey-question") : this.el
    if (focus) {
      panel?.querySelector("h1")?.focus({preventScroll: true})
      let handled = false
      if (!this.reduced()) {
        const navigation = new CustomEvent("guides-journey-navigation", {detail: {target: this.el}, cancelable: true})
        window.dispatchEvent(navigation)
        handled = navigation.defaultPrevented
      }
      if (!handled) {
        const top = this.el.getBoundingClientRect().top + window.scrollY - 20
        window.scrollTo({top: Math.max(0, top), behavior: "instant"})
      }
    }
    if (this.reduced() || !panel) return
    this.animation = gsap.timeline({defaults: {ease: "expo.out"}})
      .fromTo(panel, {x: focus ? 26 * (this.direction || 1) : 0, y: focus ? 0 : 42, opacity: .3}, {x: 0, y: 0, opacity: 1, duration: focus ? .5 : .75, clearProps: "transform,opacity"})
    const items = panel.querySelectorAll(".journey-choices button, .skill-chip, .journey-path li")
    if (items.length) this.animation.fromTo(items, {y: 14, opacity: 0}, {y: 0, opacity: 1, duration: .4, stagger: {amount: .22}, clearProps: "transform,opacity"}, .12)
    const chapter = Number(this.el.dataset.chapter || 0)
    if (this.chapter !== chapter) {
      this.mapAnimation?.revert()
      this.nodeAnimation?.revert()
      const routes = this.el.querySelectorAll(".map-route")
      if (routes.length) this.mapAnimation = gsap.fromTo(routes, {strokeDashoffset: this.chapter == null ? 1 : 1 - this.chapter / 2}, {strokeDashoffset: 1 - chapter / 2, duration: .85, ease: "power2.inOut"})
      const nodes = this.el.querySelectorAll(".map-active circle")
      if (nodes.length) this.nodeAnimation = gsap.fromTo(nodes, {scale: .65, transformOrigin: "50% 50%"}, {scale: 1, duration: .65, ease: "back.out(1.7)", clearProps: "transform"})
      this.chapter = chapter
    }
    const dots = this.el.querySelectorAll(".thinking-dots i")
    if (dots.length) this.thinking = gsap.to(dots, {y: -4, opacity: .35, duration: .4, stagger: .12, repeat: -1, yoyo: true, ease: "sine.inOut"})
  },
  destroyed() {
    clearTimeout(this.saveTimer)
    clearTimeout(this.promptTimer)
    this.animation?.revert()
    this.mapAnimation?.revert()
    this.nodeAnimation?.revert()
    this.thinking?.revert()
    this.chipAnimation?.revert()
    this.departure?.revert()
    this.el.removeEventListener("click", this.onAdvance)
    this.el.removeEventListener("submit", this.onAdvance)
    this.el.removeEventListener("input", this.onInput)
    this.preference.removeEventListener("change", this.onMotion)
    window.removeEventListener("guides-motion-change", this.onMotion)
  }
}
