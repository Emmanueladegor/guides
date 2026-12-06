import gsap from "gsap"
export default {
  mounted() {
    this.index = 0
    this.query = matchMedia("(prefers-reduced-motion: reduce)")
    this.panels = [...this.el.querySelectorAll("[data-study-step]")]
    this.onClick = event => {
      const button = event.target.closest("[data-study-move]")
      if (button) this.move(Number(button.dataset.studyMove))
    }
    this.onSubmit = event => {
      if (this.index < 2) { event.preventDefault(); event.stopImmediatePropagation(); this.move(1) }
    }
    this.onMotion = () => { this.animation?.kill(); gsap.set(this.panels, {clearProps:"transform,opacity"}) }
    this.el.addEventListener("click", this.onClick)
    this.el.addEventListener("submit", this.onSubmit, true)
    window.addEventListener("guides-motion-change", this.onMotion)
    this.query.addEventListener("change", this.onMotion)
    this.show(false)
  },
  reduced() { let manual = false; try { manual = localStorage.getItem("guides-reduced-motion") === "true" } catch (_) {} return this.query.matches || manual },
  move(delta) {
    if (delta > 0 && this.panels[this.index].querySelector("input")?.reportValidity() === false) return
    this.index = Math.max(0, Math.min(2, this.index + delta))
    this.show(true)
  },
  updateSummary() {
    const summary = this.el.querySelector("[data-study-summary]")
    if (summary) summary.textContent = `${this.el.querySelector('[name="pace[session_minutes]"]').value} minutes per session · ${this.el.querySelector('[name="pace[days_per_week]"]').value} days per week`
  },
  show(animate) {
    this.animation?.kill()
    gsap.set(this.panels, {clearProps:"transform,opacity"})
    this.panels.forEach((panel,index)=>panel.hidden = index !== this.index)
    this.el.querySelectorAll("[data-study-move]").forEach(button=>button.hidden = false)
    this.el.querySelectorAll("[data-study-indicator]").forEach((item,index)=>item.setAttribute("aria-current",index === this.index ? "step" : "false"))
    this.updateSummary()
    const panel = this.panels[this.index]
    if (animate) {
      // Focus before the entrance, without scrolling a stationary form away.
      (panel.querySelector("input") || panel.querySelector("h3"))?.focus({preventScroll:true})
      if (!this.reduced()) this.animation = gsap.fromTo(panel,{y:26,opacity:.25},{y:0,opacity:1,duration:.48,ease:"expo.out",clearProps:"transform,opacity"})
    }
  },
  updated() { this.panels = [...this.el.querySelectorAll("[data-study-step]")]; this.show(false) },
  destroyed() {
    this.animation?.kill()
    this.el.removeEventListener("click",this.onClick)
    this.el.removeEventListener("submit",this.onSubmit,true)
    window.removeEventListener("guides-motion-change",this.onMotion)
    this.query.removeEventListener("change",this.onMotion)
  }
}
