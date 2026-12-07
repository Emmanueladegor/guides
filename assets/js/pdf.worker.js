// Same-origin PDF.js worker: CV text extraction never uploads the source file.
import {WorkerMessageHandler} from "pdfjs-dist/build/pdf.worker.mjs"
globalThis.pdfjsWorker = {WorkerMessageHandler}
