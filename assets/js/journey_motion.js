import {gsap} from "gsap"

export default {
  mounted() {
    this.stage = this.el.dataset.stage
    this.version = this.el.dataset.version
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.onInput = () => {
      this.el.classList.add("journey-saving")
    }
    this.el.addEventListener("input", this.onInput)
    this.onMotion = () => { if (this.preference.matches) this.animation?.revert() }
    this.preference.addEventListener("change", this.onMotion)
    this.reveal(false)
  },
  updated() {
    if (this.version !== this.el.dataset.version) {
      this.version = this.el.dataset.version
      this.el.classList.remove("journey-saving")
    }
    if (this.stage !== this.el.dataset.stage) {
      this.stage = this.el.dataset.stage
      this.reveal(true)
    }
  },
  reveal(focus) {
    this.animation?.revert()
    const panel = this.el.querySelector("#journey-question")
    if (focus) panel?.querySelector("h1")?.focus({preventScroll: true})
    if (!this.preference.matches && panel) {
      this.animation = gsap.fromTo(panel, {y: 14, opacity: .65}, {y: 0, opacity: 1, duration: .24, ease: "expo.out", clearProps: "transform,opacity"})
    }
  },
  destroyed() {
    this.animation?.revert()
    this.el.removeEventListener("input", this.onInput)
    this.preference.removeEventListener("change", this.onMotion)
  }
}
