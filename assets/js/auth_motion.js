import {gsap} from "gsap"
import {ScrollTrigger} from "gsap/ScrollTrigger"
import {DrawSVGPlugin} from "gsap/DrawSVGPlugin"
import Lenis from "lenis"

gsap.registerPlugin(ScrollTrigger, DrawSVGPlugin)

export default {
  mounted() {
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
  destroyed() { this.media?.revert() }
}
