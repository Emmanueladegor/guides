import gsap from "gsap"
import {ScrollTrigger} from "gsap/ScrollTrigger"
gsap.registerPlugin(ScrollTrigger)
export default {
  mounted() {
    this.media = gsap.matchMedia()
    let reduced = false
    try { reduced = localStorage.getItem("guides-reduced-motion") === "true" } catch (_) {}
    if (reduced) return
    this.media.add("(prefers-reduced-motion: no-preference)", () => {
      this.context = gsap.context(() => {
        gsap.from(this.el.querySelectorAll("[data-path-step]"), {y: 12, duration: .65, stagger: .09, ease: "expo.out"})
        this.el.querySelectorAll("[data-path-step]").forEach(step => {
          gsap.from(step.querySelector(".step-marker"), {scale: .85, duration: .45, ease: "expo.out", scrollTrigger: {trigger: step, start: "top 85%", once: true}})
        })
      }, this.el)
      return () => this.context?.revert()
    })
  },
  destroyed() { this.media?.revert() }
}
