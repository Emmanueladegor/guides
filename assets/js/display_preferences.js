import gsap from "gsap"
import {ScrollTrigger} from "gsap/ScrollTrigger"
import Lenis from "lenis"
gsap.registerPlugin(ScrollTrigger)
const read = (key, fallback) => { try { return localStorage.getItem(key) || fallback } catch (_) { return fallback } }
const write = (key, value) => { try { localStorage.setItem(key, value) } catch (_) {} }
export default {
  mounted() {
    this.theme = read("guides-display", "light")
    if (!["light", "dark"].includes(this.theme)) this.theme = matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light"
    this.reduced = read("guides-reduced-motion", "false") === "true"
    this.darkQuery = matchMedia("(prefers-color-scheme: dark)")
    this.motionQuery = matchMedia("(prefers-reduced-motion: reduce)")
    this.onClick = e => {
      const mode = e.target.closest("[data-display-mode]")?.dataset.displayMode
      if (["light", "dark", "system"].includes(mode)) { this.theme = mode; write("guides-display", mode); this.applyTheme() }
      if (e.target.closest("[data-app-motion]")) { this.reduced = !this.reduced; write("guides-reduced-motion", String(this.reduced)); this.applyMotion() }
    }
    this.onLessonNavigation = event => {
      const target = event.detail?.target
      if (!target || !this.el.contains(target) || !this.lenis) return
      this.lenis.scrollTo(target, {immediate: true, force: true, offset: -24})
      event.preventDefault()
    }
    window.addEventListener("guides-lesson-navigation", this.onLessonNavigation)
    this.onJourneyNavigation = event => this.navigateJourney(event)
    window.addEventListener("guides-journey-navigation", this.onJourneyNavigation)
    this.onSystemTheme = () => this.applyTheme()
    this.onSystemMotion = () => this.applyMotion()
    this.el.addEventListener("click", this.onClick)
    this.darkQuery.addEventListener("change", this.onSystemTheme)
    this.motionQuery.addEventListener("change", this.onSystemMotion)
    this.applyTheme(); this.applyMotion()
  },
  applyTheme() {
    const dark = this.theme === "dark" || (this.theme === "system" && this.darkQuery.matches)
    document.documentElement.dataset.guidesTheme = dark ? "dark" : "light"
    this.el.querySelectorAll("[data-display-mode]").forEach(button => button.setAttribute("aria-pressed", String(button.dataset.displayMode === this.theme)))
  },
  applyMotion() {
    this.stopScroll()
    const reduced = this.reduced || this.motionQuery.matches
    const button = this.el.querySelector("[data-app-motion]")
    if (button) { button.setAttribute("aria-pressed", String(reduced)); button.textContent = reduced ? "Motion reduced" : "Reduce motion" }
    window.dispatchEvent(new CustomEvent("guides-motion-change", {detail: {reduced}}))
    if (!reduced) {
      this.lenis = new Lenis({autoRaf: false, duration: .7, syncTouch: false, anchors: true, prevent: node => !!node.closest("textarea, pre, [data-lenis-prevent]")})
      this.tick = seconds => this.lenis?.raf(seconds * 1000)
      this.lenis.on("scroll", ScrollTrigger.update)
      gsap.ticker.add(this.tick)
    }
  },
  navigateJourney(event) {
    const target = event.detail?.target
    if (!target || !this.el.contains(target) || !this.lenis) return
    this.lenis.resize()
    this.lenis.scrollTo(target, {duration: .55, offset: -20, lock: false, force: true})
    event.preventDefault()
  },
  stopScroll() {
    if (this.tick) gsap.ticker.remove(this.tick)
    this.lenis?.off("scroll", ScrollTrigger.update)
    this.lenis?.destroy(); this.lenis = null
  },
  updated() { this.lenis?.resize(); this.applyTheme(); const b = this.el.querySelector("[data-app-motion]"); const r = this.reduced || this.motionQuery.matches; if (b) { b.setAttribute("aria-pressed", String(r)); b.textContent = r ? "Motion reduced" : "Reduce motion" } },
  destroyed() {
    this.stopScroll()
    window.removeEventListener("guides-lesson-navigation", this.onLessonNavigation)
    window.removeEventListener("guides-journey-navigation", this.onJourneyNavigation)
    this.el.removeEventListener("click", this.onClick)
    this.darkQuery.removeEventListener("change", this.onSystemTheme)
    this.motionQuery.removeEventListener("change", this.onSystemMotion)
    delete document.documentElement.dataset.guidesTheme
  }
}
