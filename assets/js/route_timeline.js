import {gsap} from "gsap"

export default {
  mounted() {
    this.preference = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.onMotion = () => { this.signature = null; this.draw() }
    this.preference.addEventListener("change", this.onMotion)
    window.addEventListener("guides-motion-change", this.onMotion)
    this.draw()
  },
  updated() { this.draw() },
  draw() {
    const signature = this.el.textContent + Array.from(this.el.querySelectorAll("[aria-current]")).map(el => el.getAttribute("aria-current")).join()
    if (this.signature === signature) return
    this.signature = signature
    this.timeline?.revert()
    let reduced = this.preference.matches
    try { reduced ||= localStorage.getItem("guides-reduced-motion") === "true" } catch (_) { /* OS preference still applies. */ }
    if (reduced) return
    this.timeline = gsap.timeline({defaults: {duration: .45, ease: "power2.out"}})
    this.el.querySelectorAll(".route-stops > li").forEach((stop, index) => {
      const line = stop.querySelector(".route-line")
      if (line) this.timeline.fromTo(line, {scaleY: 0, transformOrigin: "top"}, {scaleY: 1, clearProps: "transform,transformOrigin"}, index * .16)
      this.timeline.fromTo(stop.querySelector(".route-dot"), {scale: .7, opacity: .3}, {scale: 1, opacity: 1, clearProps: "transform,opacity"}, index * .16 + .1)
    })
  },
  destroyed() {
    this.timeline?.revert()
    this.preference.removeEventListener("change", this.onMotion)
    window.removeEventListener("guides-motion-change", this.onMotion)
  }
}
