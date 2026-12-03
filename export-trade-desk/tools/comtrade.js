// Usage: node comtrade.js <out.json>
// Pulls 2023 import and export values per product (all reporting countries) from the free UN Comtrade preview service.
const fs=require("fs");
const out=process.argv[2];
const PRODUCTS=[
 ["perfumes","330300","Perfumes and toilet waters"],["attar / essential oils","3301","Essential oils"],
 ["gold and silver jewellery","7113","Jewellery of precious metal"],["imitation jewellery","7117","Imitation jewellery"],
 ["basmati rice","100630","Milled rice (basmati not separable)"],["non-basmati rice","100630","Milled rice"],
 ["turmeric","091030","Turmeric"],["black pepper","090411","Pepper, whole"],["red chilli","090421","Dried chilli, whole"],["cumin seeds","090931","Cumin seeds"],
 ["tea","0902","Tea"],["coffee","0901","Coffee"],["sugar","1701","Cane or beet sugar"],["onions","070310","Onions and shallots"],
 ["groundnuts","1202","Groundnuts"],["sesame seeds","120740","Sesame seeds"],["cashew nuts","080132","Cashew nuts, shelled"],["frozen shrimp","030617","Frozen shrimps and prawns"],
 ["cotton yarn","5205","Cotton yarn"],["cotton fabric","5208","Woven cotton fabric (light)"],["cotton t-shirts","610910","Cotton T-shirts, knitted"],
 ["leather bags","4202","Bags, trunks and cases"],["wooden handicrafts","4420","Wooden ornaments"],["ceramic cups and tableware","6912","Ceramic tableware"],
 ["granite slabs","680293","Worked granite"],["pharmaceuticals","3004","Medicaments, retail doses"]];
const U="https://comtradeapi.un.org/public/v1/preview/C/A/HS";
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function get(cmd,flow){
  for(let a=0;a<8;a++){
    const url=`${U}?period=2023&cmdCode=${cmd}&flowCode=${flow}&partnerCode=0&maxRecords=500&format=JSON&breakdownMode=classic&includeDesc=true`;
    try{const r=await fetch(url,{headers:{"user-agent":"Mozilla/5.0"}});const txt=await r.text();
      if(r.status===429||/Rate limit/i.test(txt)){await sleep(2500);continue}
      const j=JSON.parse(txt);if(!j.data){console.log("odd response",cmd,flow,txt.slice(0,120));await sleep(2500);continue}
      return j.data}catch(e){console.log("retry",cmd,flow,e.message);await sleep(2500)}
  }
  return null}
const BAD=/^(W00|EUR|E19|X\d+|_X|S19|F19|A\d\d)$/;
function summarise(rows){
  const m=new Map();
  rows.forEach(r=>{if(!/^[A-Z]{3}$/.test(r.reporterISO||"")||BAD.test(r.reporterISO))return;if(/world|areas|european union|,\s*nes$/i.test(r.reporterDesc||""))return;
    const v=Number(r.primaryValue)||0;m.set(r.reporterISO,{iso:r.reporterISO,name:r.reporterDesc,value:(m.get(r.reporterISO)?m.get(r.reporterISO).value:0)+v,kg:(m.get(r.reporterISO)?m.get(r.reporterISO).kg:0)+(Number(r.netWgt)||0)})});
  const all=[...m.values()].filter(x=>x.value>0).sort((a,b)=>b.value-a.value);
  return {total:all.reduce((s,x)=>s+x.value,0),n:all.length,top:all.slice(0,16)}}
(async()=>{
  const res={};const cache={};
  for(const [key,cmd,label] of PRODUCTS){
    res[key]={hs:cmd,label};
    for(const flow of ["M","X"]){
      const ck=cmd+flow;if(!cache[ck]){await sleep(1300);cache[ck]=await get(cmd,flow)}
      res[key][flow==="M"?"imp":"exp"]=cache[ck]?summarise(cache[ck]):null}
    console.log(key,cmd,"imp",res[key].imp&&res[key].imp.n,"exp",res[key].exp&&res[key].exp.n);
    fs.writeFileSync(out,JSON.stringify({year:2023,source:"UN Comtrade",products:res}));
  }
  console.log("done");
})();
