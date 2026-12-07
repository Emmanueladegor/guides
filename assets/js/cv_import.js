import {getDocument, GlobalWorkerOptions} from "pdfjs-dist"
GlobalWorkerOptions.workerSrc = "/assets/js/pdf.worker.js"

export async function extractCV(file) {
  if (file.size > 2 * 1024 * 1024) throw new Error("Choose a file smaller than 2 MB.")
  let text
  if (/\.txt$/i.test(file.name)) text = await file.text()
  else if (/\.pdf$/i.test(file.name)) {
    const task = getDocument({data: new Uint8Array(await file.arrayBuffer()), isEvalSupported: false})
    try {
      const pdf = await task.promise
      if (pdf.numPages > 10) throw new Error("Choose a CV with 10 pages or fewer.")
      const pages = []
      for (let n = 1; n <= pdf.numPages; n++) {
        const page = await pdf.getPage(n)
        const content = await page.getTextContent()
        pages.push(content.items.map(item => item.str || "").join(" "))
      }
      text = pages.join("\n")
    } finally { await task.destroy() }
  } else throw new Error("Please choose a PDF or TXT file.")
  if (!text?.trim() || text.includes("\u0000")) throw new Error("I couldn’t read text from this file. Paste your skills instead; scanned PDFs need OCR first.")
  return text.trim()
}

export default {
  mounted() {
    this.input = this.el.querySelector("input")
    this.status = this.el.querySelector("[data-cv-status]")
    this.review = this.el.querySelector("[data-cv-review]")
    this.preview = this.el.querySelector("textarea")
    this.onFile = async () => {
      const file = this.input.files[0]
      if (!file) return
      this.review.hidden = true
      this.status.textContent = "Reading your CV on this device…"
      this.input.disabled = true
      try {
        const text = await extractCV(file)
        if (!this.el.isConnected) return
        this.preview.value = text.slice(0, 2000)
        this.review.hidden = false
        this.status.textContent = text.length > 2000 ? "This CV is longer than the limit. Review the first 2,000 characters, or paste the most relevant experience." : "Text extracted. Nothing has been sent yet."
        this.preview.focus()
      } catch (_) {
        this.status.textContent = _.message?.startsWith("Choose") || _.message?.startsWith("Please") || _.message?.startsWith("I couldn’t") ? _.message : "This PDF couldn’t be read. Try an unlocked text PDF, or paste your experience."
      } finally { this.input.disabled = false; this.input.value = "" }
    }
    this.onClick = e => {
      if (e.target.closest("[data-cv-use]")) {
        const target = document.getElementById("journey_skills")
        target.value = this.preview.value
        target.dispatchEvent(new Event("input", {bubbles: true}))
        target.dispatchEvent(new Event("change", {bubbles: true}))
        this.review.hidden = true
        this.preview.value = ""
        this.status.textContent = "Added to your answer. Review it, then choose Find my skills."
        target.focus()
      }
      if (e.target.closest("[data-cv-cancel]")) { this.preview.value = ""; this.review.hidden = true; this.status.textContent = "Discarded. Nothing was sent." }
    }
    this.input.addEventListener("change", this.onFile)
    this.el.addEventListener("click", this.onClick)
  },
  destroyed() { this.input.removeEventListener("change", this.onFile); this.el.removeEventListener("click", this.onClick) }
}
