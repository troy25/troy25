// Static server for previewing the page locally.
// ?shim=1 adds a fake Clay result; ?shim=2 adds an in-memory database with sample buyers, sellers, deals and team members;
// add &role=team to open as a team member instead of an admin.
const http=require("http"),fs=require("fs"),path=require("path");
const dir=process.argv[2],port=+process.argv[3]||8765;
const SHIM1=`<script>window.claude={use:async n=>n==="mcp"?{callTool:async()=>({payload:{companies:{
 a:{order:0,name:"ADCO PRIME",domain:"adcoprime.com",website:"http://www.adcoprime.com",url:"https://www.linkedin.com/company/adco-prime",size:"2-10",annual_revenue:"1M-5M",country:"United Arab Emirates",locality:"Dubai",industry:"Import and Export",description:"We specialise in dry fruits, spices, nuts, rice, sugar, pulses and fresh fruits."}}}})}:null};</script>`;
const SHIM2=`<script>(function(){
const now=Date.now(),D=864e5,day=n=>new Date(now-n*D).toISOString().slice(0,10);
const all=ok=>({checks:{web:1,reg:1,addr:1,call:1,refs:1,bank:1,terms:1,iec:1,visit:1,sample:1,certs:1},at:now});
const NAMES={u1:"Asha Verma",u2:"Rohan Mehta",u3:"Priya Sharma",u4:"Imran Khan"};
const store={contacts:{
 c1:{type:"buyer",company:"Al Noor Foods LLC",country:"United Arab Emirates",products:"Basmati rice, Sugar",quantity:50,qtyUnit:"MT",qtyFreq:"month",createdAt:now-3*D,createdBy:"u1",updatedBy:"u1",updatedAt:now-1*D,assignedTo:"u1",verify:all()},
 c2:{type:"buyer",company:"Gulf Grain Trading",country:"Saudi Arabia",products:"Basmati rice",quantity:120,qtyUnit:"MT",qtyFreq:"month",createdAt:now-10*D,createdBy:"u2",updatedBy:"u2",updatedAt:now-2*D,assignedTo:"u2",nextFollowUp:day(1)},
 c3:{type:"buyer",company:"Thames Spice Importers",country:"United Kingdom",products:"Turmeric, Black pepper",quantity:20,qtyUnit:"MT",qtyFreq:"month",createdAt:now-20*D,createdBy:"u1",updatedBy:"u3",updatedAt:now-4*D,assignedTo:"u3",verify:all()},
 c4:{type:"buyer",company:"Hong Kong Tea Co",country:"Hong Kong",products:"Tea",createdAt:now-30*D,createdBy:"u3",updatedBy:"u3",updatedAt:now-9*D,assignedTo:"u2",nextFollowUp:day(2)},
 c5:{type:"seller",company:"Punjab Rice Mills",country:"India",products:"Basmati rice",quantity:300,qtyUnit:"MT",qtyFreq:"month",createdAt:now-2*D,createdBy:"u2",updatedBy:"u2",updatedAt:now-1*D,verify:all()},
 c6:{type:"seller",company:"Kerala Spice Farms",country:"India",products:"Turmeric, Black pepper",quantity:60,qtyUnit:"MT",qtyFreq:"month",createdAt:now-9*D,createdBy:"u3",updatedBy:"u3",updatedAt:now-3*D}},
 jobs:{
 j1:{client:"Al Noor Foods LLC",supplier:"Punjab Rice Mills",product:"Basmati rice",qty:25,revenue:1900000,cost:1700000,stage:"won",date:day(8),terms:"lc",createdAt:now-8*D,createdBy:"u1",updatedAt:now-1*D},
 j2:{client:"Al Noor Foods LLC",supplier:"Punjab Rice Mills",product:"Basmati rice",qty:25,revenue:2100000,stage:"delivered",date:day(30),terms:"advance",paid:"paid",createdAt:now-30*D,createdBy:"u1",updatedAt:now-12*D},
 j3:{client:"Thames Spice Importers",supplier:"Kerala Spice Farms",product:"Turmeric",qty:10,revenue:900000,stage:"won",date:day(5),terms:"advance",createdAt:now-5*D,createdBy:"u3",updatedAt:now-2*D},
 j4:{client:"Gulf Grain Trading",supplier:"Punjab Rice Mills",product:"Basmati rice",qty:50,revenue:3600000,stage:"quoted",date:day(1),createdAt:now-1*D,createdBy:"u2",updatedAt:now-1*D}},
 plan:{team:{targets:{u1:1500000,u2:1000000,u3:800000},roles:{u1:"Sales lead",u2:"Sales",u3:"Documentation"},members:["u4"]}}};
const snap=(col)=>({docs:Object.entries(store[col]||{}).map(([id,v])=>({id,data:()=>v,exists:true})),metadata:{fromCache:false}});
const subs={};const fire=k=>(subs[k]||[]).forEach(f=>setTimeout(f,0));
const merge=(a,b)=>{const o=Object.assign({},a);Object.keys(b).forEach(k=>{o[k]=b[k]&&typeof b[k]==='object'&&!Array.isArray(b[k])?merge(a[k]||{},b[k]):b[k]});return o};
const coll=name=>({onSnapshot:cb=>{const f=()=>cb(snap(name));(subs[name]=subs[name]||[]).push(f);setTimeout(f,20);return ()=>{}},doc:id=>({update:async p=>{store[name]=store[name]||{};store[name][id]=merge(store[name][id]||{},p);fire(name)},delete:async()=>{delete store[name][id];fire(name)},set:async v=>{store[name]=store[name]||{};store[name][id]=v;fire(name)}}),add:async v=>{store[name]=store[name]||{};const id='n'+Date.now()+Math.random().toString(36).slice(2,6);store[name][id]=v;fire(name);return {id}}});
const db={collection:coll,doc:p=>({onSnapshot:cb=>{const parts=p.split('/');const f=()=>{const v=(store[parts[0]]||{})[parts[1]];cb(v?{exists:true,data:()=>v,metadata:{fromCache:false}}:{exists:false,data:()=>undefined,metadata:{fromCache:false}})};(subs[p]=subs[p]||[]).push(f);setTimeout(f,20);return ()=>{}},set:async v=>{const parts=p.split('/');store[parts[0]]=store[parts[0]]||{};store[parts[0]][parts[1]]=v;fire(p)}})};
const TEAM=location.search.includes("role=team");
const prof=id=>({id,name:NAMES[id]||"Teammate"});
const user={id:async()=>"u1",can:async()=>true,canEdit:async()=>!TEAM,isOwner:async()=>!TEAM,profiles:async ids=>Object.fromEntries([].concat(ids).map(i=>[i,prof(i)])),
 search:async q=>Object.keys(NAMES).map(prof).filter(p=>!q||p.name.toLowerCase().includes(String(q).toLowerCase()))};
const downloads={save:async o=>{(window.__dl=window.__dl||[]).push({filename:o.filename,size:o.data.size||String(o.data).length,type:o.data.type||""});window.__dlBlob=o.data;(window.__blobs=window.__blobs||{})[o.filename]=o.data;await fetch("/__save/"+encodeURIComponent(o.filename),{method:"POST",body:o.data})}};let an=0;const assets={upload:async f=>({id:"a"+(++an)+"00000000000000000000000000".slice(0,8)})};
window.claude={use:async n=>n==="db"?db:n==="user"?user:n==="downloads"?downloads:n==="assets"?assets:null};
})();</script>`;
const PNG=(()=>{const z=require("zlib"),W=100,H=50;const crcT=[];for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xedb88320^(c>>>1):c>>>1;crcT[n]=c>>>0}const crc=b=>{let c=0xffffffff;for(const x of b)c=crcT[(c^x)&255]^(c>>>8);return (c^0xffffffff)>>>0};const ch=(t,d)=>{const l=Buffer.alloc(4);l.writeUInt32BE(d.length);const td=Buffer.concat([Buffer.from(t),d]);const c=Buffer.alloc(4);c.writeUInt32BE(crc(td));return Buffer.concat([l,td,c])};const ih=Buffer.alloc(13);ih.writeUInt32BE(W,0);ih.writeUInt32BE(H,4);ih[8]=8;ih[9]=2;const raw=Buffer.alloc((W*3+1)*H);for(let y=0;y<H;y++){for(let x=0;x<W;x++){const o=y*(W*3+1)+1+x*3;raw[o]=30+x;raw[o+1]=110;raw[o+2]=90+y}}return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch("IHDR",ih),ch("IDAT",z.deflateSync(raw)),ch("IEND",Buffer.alloc(0))])})();
http.createServer((req,res)=>{if(req.method==="POST"&&req.url.startsWith("/__save/")){const out=process.env.SAVE_DIR;const ch=[];req.on("data",c=>ch.push(c));req.on("end",()=>{if(out)fs.writeFileSync(path.join(out,path.basename(decodeURIComponent(req.url.slice(8)))),Buffer.concat(ch));res.writeHead(204);res.end()});return}if(req.url.startsWith("/_blob/")){res.writeHead(200,{"content-type":"image/png"});res.end(PNG);return}
  const name=decodeURIComponent(req.url.split("?")[0].split("#")[0]).replace(/^\/+/,"")||"trade-desk.html";
  fs.readFile(path.join(dir,path.basename(name)),"utf8",(err,body)=>{
    if(err){res.writeHead(404);res.end("not found");return}
    const shim=req.url.includes("shim=2")?SHIM2:req.url.includes("shim=1")?SHIM1:"";
    const page='<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><style>:root{color-scheme:light}body{margin:0;font:14px system-ui}img{max-width:100%}[hidden]{display:none!important}</style></head><body>'+shim+body+'</body></html>';
    res.writeHead(200,{"content-type":"text/html; charset=utf-8"});res.end(page);
  });
}).listen(port,()=>console.log("serving on "+port));
