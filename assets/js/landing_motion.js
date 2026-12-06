import gsap from "gsap"
import {ScrollTrigger} from "gsap/ScrollTrigger"
gsap.registerPlugin(ScrollTrigger)

export default {
  mounted() {
    this.query = matchMedia("(prefers-reduced-motion: reduce)")
    this.onPreference = () => this.setup()
    this.query.addEventListener("change", this.onPreference)
    window.addEventListener("guides-motion-change", this.onPreference)
    this.screen = this.el.querySelector("#tour-panel")?.dataset.screen
    this.setup()
  },
  reduced() {
    let saved = false
    try { saved = localStorage.getItem("guides-reduced-motion") === "true" } catch (_) {}
    return this.query.matches || saved
  },
  setup() {
    this.context?.revert()
    this.sceneTween?.kill()
    if (this.reduced()) return
    this.context = gsap.context(() => {
      const q = gsap.utils.selector(this.el)
      gsap.timeline({defaults: {ease: "expo.out"}})
        .from(q("[data-hero-reveal]"), {y: 30, duration: 1.1, stagger: .12})
        .from(q(".tour-switcher"), {y: 16, duration: .7}, "<.3")
      gsap.from(q(".tour-app"), {
        y: 65, scale: .965, rotationX: 3, transformPerspective: 1600,
        ease: "none", scrollTrigger: {trigger: q(".tour-stage")[0], start: "top 95%", end: "top 28%", scrub: .6}
      })
      q("[data-scroll-reveal]").forEach(section => gsap.from(section, {
        y: 32, duration: .9, ease: "expo.out",
        scrollTrigger: {trigger: section, start: "top 90%", once: true}
      }))
    }, this.el)
  },
  updated() {
    const screen = this.el.querySelector("#tour-panel")?.dataset.screen
    if (screen !== this.screen) {
      this.screen = screen
      this.sceneTween?.kill()
      if (!this.reduced()) this.sceneTween = gsap.fromTo(this.el.querySelector(".tour-scene"),
        {y: 14, opacity: .65}, {y: 0, opacity: 1, duration: .45, ease: "expo.out", clearProps: "transform,opacity"})
    }
    ScrollTrigger.refresh()
  },
  destroyed() {
    this.context?.revert()
    this.sceneTween?.kill()
    this.query.removeEventListener("change", this.onPreference)
    window.removeEventListener("guides-motion-change", this.onPreference)
  }
}
