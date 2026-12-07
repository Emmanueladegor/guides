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
    this.onFile = async () => {
      const file = this.input.files[0]
      if (!file) return
      this.status.textContent = "Reading your CV…"
      this.input.disabled = true
      try {
        const text = (await extractCV(file))
          .replace(/[\w.+-]+@[\w.-]+\.[a-z]{2,}/giu, "")
          .replace(/(?<![\p{L}\d])\+?\d[\d\s().-]{7,}\d(?![\p{L}\d])/gu, "")
          .replace(/(?:https?:\/\/|www\.)\S+/giu, "")
          .trim()
        if (!this.el.isConnected) return
        if (new TextEncoder().encode(text).length > 100000) throw new Error("Choose a shorter CV with your recent experience and skills.")
        this.status.textContent = "Finding the skills in your experience…"
        this.pushEvent("import_cv", {text}, reply => {
          if (this.el.isConnected) this.status.textContent = reply?.error || "CV received. Your skills will appear when the analysis finishes."
        })
      } catch (error) {
        this.status.textContent = error.message?.startsWith("Choose") || error.message?.startsWith("Please") || error.message?.startsWith("I couldn’t") ? error.message : "This PDF couldn’t be read. Try an unlocked text PDF, or paste your experience."
      } finally { this.input.disabled = false; this.input.value = "" }
    }
    this.input.addEventListener("change", this.onFile)
  },
  destroyed() { this.input.removeEventListener("change", this.onFile) }
}
