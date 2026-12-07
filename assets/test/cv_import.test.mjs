import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFile} from 'node:fs/promises'
const source=(await readFile(new URL('../js/cv_import.js',import.meta.url),'utf8')).replace('import {getDocument, GlobalWorkerOptions} from "pdfjs-dist"','const GlobalWorkerOptions = {}; const getDocument = () => { throw new Error("Unexpected PDF parse") }')
const {extractCV, default: hook}=await import(`data:text/javascript;base64,${Buffer.from(source).toString('base64')}`)
test('text CV extraction preserves the submitted experience for review',async()=>{
 assert.equal(await extractCV({name:'cv.txt',size:30,text:async()=> '  SQL at work. Want to learn Elixir.  '}),'SQL at work. Want to learn Elixir.')
})
test('oversized and unsupported CVs are rejected before reading',async()=>{
 const text=async()=>{throw new Error('must not read')}
 await assert.rejects(extractCV({name:'cv.pdf',size:2097153,text}),/smaller than 2 MB/)
 await assert.rejects(extractCV({name:'cv.docx',size:100,text}),/PDF or TXT/)
 await assert.rejects(extractCV({name:'cv.txt',size:2,text:async()=>''}),/couldn’t read/)
})

test('upload sends the complete extracted text once without copying it into a skills field',async()=>{
 const text='Professional experience. '.repeat(150)+' Power Automate, SQL'
 const raw='qa@example.test +2348012345678 https://example.test/cv '+text
 const input={files:[{name:'cv.txt',size:raw.length,text:async()=>raw}],addEventListener(){},removeEventListener(){}}
 const status={textContent:''}, calls=[]
 const h={...hook,el:{isConnected:true,querySelector:s=>s==='input'?input:status},pushEvent:(event,data)=>calls.push({event,data})}
 h.mounted();await h.onFile()
 assert.equal(calls.length,1);assert.equal(calls[0].event,'import_cv');assert.equal(calls[0].data.text,text)
 assert.equal(input.disabled,false);h.destroyed()
})

test('server rejection replaces the pending CV status',async()=>{
 const input={files:[{name:'cv.txt',size:10,text:async()=> 'SQL work'}],addEventListener(){},removeEventListener(){}}
 const status={textContent:''}
 const h={...hook,el:{isConnected:true,querySelector:s=>s==='input'?input:status},pushEvent:(event,data,reply)=>reply({error:'Choose a shorter CV.'})}
 h.mounted();await h.onFile()
 assert.equal(status.textContent,'Choose a shorter CV.')
})
