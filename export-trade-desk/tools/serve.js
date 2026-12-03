// Static server for previewing the page locally.
// ?shim=1 adds a fake Clay result; ?shim=2 adds an in-memory database with sample buyers, sellers and deals.
const http=require("http"),fs=require("fs"),path=require("path");
const dir=process.argv[2],port=+process.argv[3]||8765;
const SHIM1=`<script>window.claude={use:async n=>n==="mcp"?{callTool:async()=>({payload:{companies:{
 a:{order:0,name:"ADCO PRIME",domain:"adcoprime.com",website:"http://www.adcoprime.com",url:"https://www.linkedin.com/company/adco-prime",size:"2-10",annual_revenue:"1M-5M",country:"United Arab Emirates",locality:"Dubai",industry:"Import and Export",description:"We specialise in dry fruits, spices, nuts, rice, sugar, pulses and fresh fruits."}}}})}:null};</script>`;
const SHIM2=`<script>(function(){
const now=Date.now(),D=864e5,day=n=>new Date(now-n*D).toISOString().slice(0,10);
const all=ok=>({checks:{web:1,reg:1,addr:1,call:1,refs:1,bank:1,terms:1,iec:1,visit:1,sample:1,certs:1},at:now});
const store={contacts:{
 c1:{type:"buyer",company:"Al Noor Foods LLC",country:"United Arab Emirates",products:"Basmati rice, Sugar",quantity:50,qtyUnit:"MT",qtyFreq:"month",createdAt:now-3*D,verify:all()},
 c2:{type:"buyer",company:"Gulf Grain Trading",country:"Saudi Arabia",products:"Basmati rice",quantity:120,qtyUnit:"MT",qtyFreq:"month",createdAt:now-10*D},
 c3:{type:"buyer",company:"Thames Spice Importers",country:"United Kingdom",products:"Turmeric, Black pepper",quantity:20,qtyUnit:"MT",qtyFreq:"month",createdAt:now-20*D,verify:all()},
 c4:{type:"buyer",company:"Hong Kong Tea Co",country:"Hong Kong",products:"Tea",createdAt:now-30*D},
 c5:{type:"seller",company:"Punjab Rice Mills",country:"India",products:"Basmati rice",quantity:300,qtyUnit:"MT",qtyFreq:"month",createdAt:now-2*D,verify:all()},
 c6:{type:"seller",company:"Kerala Spice Farms",country:"India",products:"Turmeric, Black pepper",quantity:60,qtyUnit:"MT",qtyFreq:"month",createdAt:now-9*D}},
 jobs:{
 j1:{client:"Al Noor Foods LLC",supplier:"Punjab Rice Mills",product:"Basmati rice",qty:25,revenue:1900000,cost:1700000,stage:"won",date:day(8),terms:"lc",createdAt:now-8*D},
 j2:{client:"Al Noor Foods LLC",supplier:"Punjab Rice Mills",product:"Basmati rice",qty:25,revenue:2100000,stage:"delivered",date:day(30),terms:"advance",paid:"paid",createdAt:now-30*D},
 j3:{client:"Thames Spice Importers",supplier:"Kerala Spice Farms",product:"Turmeric",qty:10,revenue:900000,stage:"won",date:day(5),terms:"advance",createdAt:now-5*D},
 j4:{client:"Gulf Grain Trading",supplier:"Punjab Rice Mills",product:"Basmati rice",qty:50,revenue:3600000,stage:"quoted",date:day(1),createdAt:now-1*D}}};
const snap=(col)=>({docs:Object.entries(store[col]||{}).map(([id,v])=>({id,data:()=>v,exists:true})),metadata:{fromCache:false}});
const coll=name=>({onSnapshot:cb=>{setTimeout(()=>cb(snap(name)),20);return ()=>{}},doc:id=>({update:async()=>{},delete:async()=>{},set:async()=>{}}),add:async()=>({id:"x"})});
const db={collection:coll,doc:p=>({onSnapshot:cb=>{setTimeout(()=>cb({exists:false,data:()=>undefined,metadata:{fromCache:false}}),20);return ()=>{}},set:async()=>{}})};
const user={id:async()=>"u1",can:async()=>true,canEdit:async()=>true,isOwner:async()=>true,profiles:async ids=>Object.fromEntries([].concat(ids).map(i=>[i,{id:i,name:"You"}])),search:async()=>[]};
window.claude={use:async n=>n==="db"?db:n==="user"?user:null};
})();</script>`;
http.createServer((req,res)=>{
  const name=decodeURIComponent(req.url.split("?")[0].split("#")[0]).replace(/^\/+/,"")||"trade-desk.html";
  fs.readFile(path.join(dir,path.basename(name)),"utf8",(err,body)=>{
    if(err){res.writeHead(404);res.end("not found");return}
    const shim=req.url.includes("shim=2")?SHIM2:req.url.includes("shim=1")?SHIM1:"";
    const page='<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><style>:root{color-scheme:light}body{margin:0;font:14px system-ui}img{max-width:100%}[hidden]{display:none!important}</style></head><body>'+shim+body+'</body></html>';
    res.writeHead(200,{"content-type":"text/html; charset=utf-8"});res.end(page);
  });
}).listen(port,()=>console.log("serving on "+port));
