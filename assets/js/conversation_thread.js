export default {
  mounted() {
    this.following = true
    this.onScroll = () => { this.following = this.el.scrollHeight - this.el.scrollTop - this.el.clientHeight < 80 }
    this.el.addEventListener("scroll", this.onScroll)
    this.handleEvent("conversation-saved", () => { this.following = true; this.scrollToLatest() })
    this.scrollToLatest()
  },
  scrollToLatest() {
    cancelAnimationFrame(this.frame)
    this.frame = requestAnimationFrame(() => { this.el.scrollTop = this.el.scrollHeight })
  },
  updated() { if (this.following) this.scrollToLatest() },
  destroyed() { cancelAnimationFrame(this.frame); this.el.removeEventListener("scroll", this.onScroll) }
}
