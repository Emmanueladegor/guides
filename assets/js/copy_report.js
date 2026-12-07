export default {
  mounted() {
    this.copy = async () => {
      const input = this.el.querySelector("textarea")
      const status = this.el.querySelector("[data-copy-status]")
      try {
        await navigator.clipboard.writeText(input.value)
        status.textContent = "Progress report copied."
      } catch (_) {
        input.focus()
        input.select()
        status.textContent = "Automatic copying is unavailable. Your report is selected; use your device’s Copy command."
      }
    }
    this.button = this.el.querySelector("[data-copy-report]")
    this.button.addEventListener("click", this.copy)
  },
  destroyed() { this.button.removeEventListener("click", this.copy) }
}
