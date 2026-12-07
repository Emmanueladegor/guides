import gsap from "gsap"
import {ScrollTrigger} from "gsap/ScrollTrigger"
gsap.registerPlugin(ScrollTrigger)
export default {
  mounted() {
    this.query = matchMedia("(prefers-reduced-motion: reduce)")
    this.onPreference = () => this.setupMotion()
    this.query.addEventListener("change", this.onPreference)
    window.addEventListener("guides-motion-change", this.onPreference)
    this.handleEvent("learning-completed", ({completed}) => {
      if (this.isReduced()) return
      requestAnimationFrame(() => {
        const target = this.el.querySelector(".completion-saved")
        if (target && completed) this.feedback = gsap.fromTo(target, {scale: .97}, {scale: 1, duration: .5, ease: "expo.out", clearProps: "transform"})
      })
    })
    this.handleEvent("quiz-checked", () => {
      if (this.isReduced()) return
      this.quizFrame = requestAnimationFrame(() => {
        this.quizMotion?.revert()
        this.quizMotion = gsap.context(() => {
          gsap.fromTo(this.el.querySelectorAll(".quiz-verdict"), {scale: .7, opacity: 0}, {scale: 1, opacity: 1, duration: .3, ease: "back.out(1.4)", clearProps: "transform,opacity"})
        }, this.el)
      })
    })
    this.setupMotion()
  },
  isReduced() { let manual = false; try { manual = localStorage.getItem("guides-reduced-motion") === "true" } catch (_) {} return manual || this.query.matches },
  setupMotion() {
    this.context?.revert(); this.feedback?.kill(); this.quizMotion?.revert(); cancelAnimationFrame(this.quizFrame)
    if (this.isReduced()) return
    this.context = gsap.context(() => {
      const q = gsap.utils.selector(this.el)
      const heading = q(".path-heading h1, .lesson-content h1")
      const steps = q("[data-path-step]")
      const timeline = gsap.timeline({defaults: {ease: "expo.out"}})
      if (heading.length) timeline.from(heading, {y: 10, duration: .55})
      if (steps.length) timeline.from(steps, {y: 16, duration: .6, stagger: .07}, "<.08")
      q(".step-marker").forEach(marker => gsap.from(marker, {scale: .8, duration: .5, ease: "expo.out", scrollTrigger: {trigger: marker, start: "top 88%", once: true}}))
      q(".study-photo img").forEach(photo => gsap.fromTo(photo, {yPercent: -4}, {yPercent: 4, ease: "none", scrollTrigger: {trigger: photo.parentElement, start: "top bottom", end: "bottom top", scrub: .4}}))
      const artifact = q(".workspace-artifact")
      if (artifact.length) gsap.from(artifact, {y: 14, scale: .98, duration: .65, ease: "expo.out"})
    }, this.el)
  },
  updated() { ScrollTrigger.refresh() },
  destroyed() {
    this.context?.revert(); this.feedback?.kill(); this.quizMotion?.revert(); cancelAnimationFrame(this.quizFrame)
    this.query.removeEventListener("change", this.onPreference)
    window.removeEventListener("guides-motion-change", this.onPreference)
  }
}
