import {gsap} from "gsap"
import {ScrollTrigger} from "gsap/ScrollTrigger"
import {DrawSVGPlugin} from "gsap/DrawSVGPlugin"
import Lenis from "lenis"

gsap.registerPlugin(ScrollTrigger, DrawSVGPlugin)

export default {
  mounted() {
    this.toggle = this.el.querySelector("[data-motion-toggle]")
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.manualReduced = localStorage.getItem("guides-reduced-motion") === "true"
    this.refreshMotion = () => {
      this.media?.revert()
      const reduced = this.manualReduced || this.preference.matches
      if (this.toggle) { this.toggle.setAttribute("aria-pressed", String(reduced)); this.toggle.textContent = reduced ? "Reduced motion on" : "Reduce motion" }
      if (!reduced) this.startMotion()
    }
    this.onToggle = () => {
      this.manualReduced = !this.manualReduced
      localStorage.setItem("guides-reduced-motion", String(this.manualReduced))
      this.refreshMotion()
    }
    this.toggle?.addEventListener("click", this.onToggle)
    this.preference.addEventListener("change", this.refreshMotion)
    this.refreshMotion()
  },
  startMotion() {
    this.media = gsap.matchMedia()
    this.media.add("(prefers-reduced-motion: no-preference)", () => {
      const q = gsap.utils.selector(this.el)
      const lenis = new Lenis({autoRaf: false, anchors: true, duration: 0.85})
      const tick = seconds => lenis.raf(seconds * 1000)
      lenis.on("scroll", ScrollTrigger.update)
      gsap.ticker.add(tick)
      gsap.from(q(".route-ink"), {drawSVG: "0%", duration: 1.6, ease: "expo.out"})
      gsap.from(q(".auth-story h1"), {y: 24, duration: 0.9, ease: "expo.out"})
      gsap.to(q(".auth-route"), {
        y: -32, ease: "none",
        scrollTrigger: {trigger: this.el, start: "top top", end: "max", scrub: 0.4}
      })
      const refresh = () => ScrollTrigger.refresh()
      this.resizeObserver = new ResizeObserver(refresh)
      this.resizeObserver.observe(this.el)
      return () => {
        this.resizeObserver?.disconnect()
        gsap.ticker.remove(tick)
        lenis.off("scroll", ScrollTrigger.update)
        lenis.destroy()
      }
    }, this.el)
  },
  destroyed() {
    this.media?.revert()
    this.toggle?.removeEventListener("click", this.onToggle)
    this.preference.removeEventListener("change", this.refreshMotion)
  }
}
