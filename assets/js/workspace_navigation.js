import {ScrollTrigger} from "gsap/ScrollTrigger"
export default {
  mounted() {
    try { this.collapsed = localStorage.getItem("guides-sidebar-collapsed") === "true" } catch (_) { this.collapsed = false }
    if (typeof window !== "undefined" && window.matchMedia?.("(max-width: 650px)").matches) this.collapsed = true
    this.onClick = event => {
      if (!event.target.closest("[data-sidebar-toggle]")) return
      this.collapsed = !this.collapsed
      try { localStorage.setItem("guides-sidebar-collapsed", String(this.collapsed)) } catch (_) {}
      this.apply()
      ScrollTrigger.refresh()
    }
    this.el.addEventListener("click",this.onClick)
    this.apply()
  },
  apply() {
    this.el.dataset.collapsed = String(this.collapsed)
    const toggle = this.el.querySelector("[data-sidebar-toggle]")
    toggle?.setAttribute("aria-expanded",String(!this.collapsed))
    toggle?.setAttribute("aria-label",this.collapsed ? "Expand sidebar" : "Collapse sidebar")
    toggle?.setAttribute("title",this.collapsed ? "Expand sidebar" : "Collapse sidebar")
    this.el.querySelectorAll("a, button:not([data-sidebar-toggle])").forEach(control=>{
      const label = control.textContent.trim()
      if (label) { control.setAttribute("title",label); if (!control.hasAttribute("aria-label")) control.setAttribute("aria-label",label) }
    })
  },
  updated() { this.apply() },
  destroyed() { this.el.removeEventListener("click",this.onClick) }
}
