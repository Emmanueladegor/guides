import {gsap} from "gsap"

export default {
  mounted() {
    this.stage = this.el.dataset.stage
    this.version = this.el.dataset.version
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.reduced = () => { try { return this.preference.matches || localStorage.getItem("guides-reduced-motion") === "true" } catch (_) { return this.preference.matches } }
    this.onInput = e => { if (e.target.closest("#journey-form")) this.el.classList.add("journey-saving") }
    this.el.addEventListener("input", this.onInput)
    this.onAdvance = e => {
      const action = e.type === "submit" ? e.target.id === "journey-form" : e.target.closest('[phx-click="choose"], [phx-click="back"], #confirm-skills, [phx-click="edit_skill_input"]')
      if (!action || this.reduced()) return
      this.departure?.revert()
      this.departure = gsap.to(this.el.querySelector("#journey-question"), {y: -8, opacity: .65, duration: .16, ease: "power2.inOut"})
    }
    this.el.addEventListener("click", this.onAdvance)
    this.el.addEventListener("submit", this.onAdvance)
    this.onMotion = () => { this.animation?.revert(); this.mapAnimation?.revert(); this.departure?.revert(); this.startPrompts() }
    this.preference.addEventListener("change", this.onMotion)
    window.addEventListener("guides-motion-change", this.onMotion)
    this.reveal(false)
    this.startPrompts()
  },
  updated() {
    this.departure?.revert()
    this.departure = null
    if (this.version !== this.el.dataset.version) {
      this.version = this.el.dataset.version
      this.el.classList.remove("journey-saving")
    }
    if (this.stage !== this.el.dataset.stage) {
      this.stage = this.el.dataset.stage
      this.reveal(true)
      this.startPrompts()
    }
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
    this.mapAnimation?.revert()
    const panel = focus ? this.el.querySelector("#journey-question") : this.el
    if (focus) {
      panel?.querySelector("h1")?.focus({preventScroll: true})
      const top = this.el.getBoundingClientRect().top + window.scrollY - 20
      window.scrollTo({top: Math.max(0, top), behavior: "instant"})
    }
    if (!this.reduced() && panel) {
      this.animation = gsap.fromTo(panel, {y: focus ? 36 : 48, opacity: .2, clipPath: "inset(0 0 6% 0)"}, {y: 0, opacity: 1, clipPath: "inset(0 0 0% 0)", duration: .65, ease: "expo.out", clearProps: "transform,opacity,clipPath"})
      const route = this.el.querySelectorAll(".map-route")
      if (route.length) this.mapAnimation = gsap.fromTo(route, {strokeDashoffset: 1}, {strokeDashoffset: 0, duration: 1.1, ease: "power2.inOut"})
    }
  },
  destroyed() {
    clearTimeout(this.promptTimer)
    this.animation?.revert()
    this.mapAnimation?.revert()
    this.departure?.revert()
    this.el.removeEventListener("click", this.onAdvance)
    this.el.removeEventListener("submit", this.onAdvance)
    this.el.removeEventListener("input", this.onInput)
    this.preference.removeEventListener("change", this.onMotion)
    window.removeEventListener("guides-motion-change", this.onMotion)
  }
}
