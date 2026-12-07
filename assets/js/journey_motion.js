import {gsap} from "gsap"

export default {
  mounted() {
    this.stage = this.el.dataset.stage
    this.version = this.el.dataset.version
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.reduced = () => { try { return this.preference.matches || localStorage.getItem("guides-reduced-motion") === "true" } catch (_) { return this.preference.matches } }
    this.onInput = e => { if (e.target.closest("#journey-form")) this.el.classList.add("journey-saving") }
    this.el.addEventListener("input", this.onInput)
    this.onMotion = () => { this.animation?.revert(); this.startPrompts() }
    this.preference.addEventListener("change", this.onMotion)
    window.addEventListener("guides-motion-change", this.onMotion)
    this.reveal(false)
    this.startPrompts()
  },
  updated() {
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
    const panel = focus ? this.el.querySelector("#journey-question") : this.el
    if (focus) {
      panel?.querySelector("h1")?.focus({preventScroll: true})
      const top = this.el.getBoundingClientRect().top + window.scrollY - 20
      window.scrollTo({top: Math.max(0, top), behavior: "instant"})
    }
    if (!this.reduced() && panel) {
      this.animation = gsap.fromTo(panel, {y: focus ? 28 : 48, opacity: 0}, {y: 0, opacity: 1, duration: focus ? .36 : .55, ease: "power3.out", clearProps: "transform,opacity"})
    }
  },
  destroyed() {
    clearTimeout(this.promptTimer)
    this.animation?.revert()
    this.el.removeEventListener("input", this.onInput)
    this.preference.removeEventListener("change", this.onMotion)
    window.removeEventListener("guides-motion-change", this.onMotion)
  }
}
