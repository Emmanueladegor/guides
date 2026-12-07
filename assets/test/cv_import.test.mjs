import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source=(await readFile(new URL('../js/cv_import.js',import.meta.url),'utf8')).replace('import {getDocument, GlobalWorkerOptions} from "pdfjs-dist"','const GlobalWorkerOptions = {}; const getDocument = () => { throw new Error("Unexpected PDF parse") }')
const {extractCV}=await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('text CV extraction preserves the submitted experience for review',async()=>{
 assert.equal(await extractCV({name:'cv.txt',size:30,text:async()=> '  SQL at work. Want to learn Elixir.  '}),'SQL at work. Want to learn Elixir.')
})
test('oversized and unsupported CVs are rejected before reading',async()=>{
 const text=async()=>{throw new Error('must not read')}
 await assert.rejects(extractCV({name:'cv.pdf',size:2097153,text}),/smaller than 2 MB/)
 await assert.rejects(extractCV({name:'cv.docx',size:100,text}),/PDF or TXT/)
 await assert.rejects(extractCV({name:'cv.txt',size:2,text:async()=>''}),/couldn’t read/)
})
