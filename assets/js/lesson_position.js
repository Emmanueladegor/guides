// A LiveView patch keeps the document scroll position. Reset it only when the
// lesson changes, never on quiz feedback, saved work, or completion updates.
export default {
  mounted() {
    this.lessonKey = this.el.dataset.lessonKey
    this.handleEvent?.("exercise-restored", () => {
      requestAnimationFrame(() => {
        const target = this.el.querySelector("#evidence_text")
        if (!target) return
        const unhandled = window.dispatchEvent(new CustomEvent("guides-lesson-navigation", {detail:{target},cancelable:true}))
        if (unhandled) target.scrollIntoView({block:"center",behavior:"instant"})
        target.focus({preventScroll:true})
      })
    })
  },
  updated() {
    const key = this.el.dataset.lessonKey
    if (key === this.lessonKey) return
    this.lessonKey = key
    const target = this.el.querySelector("h1")
    if (!target) return
    const unhandled = window.dispatchEvent(new CustomEvent("guides-lesson-navigation", {
      detail: {target}, cancelable: true
    }))
    if (unhandled) target.scrollIntoView({block: "start", behavior: "instant"})
    target.focus({preventScroll: true})
  }
}
