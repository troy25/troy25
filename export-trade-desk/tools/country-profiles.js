// Usage: node country-profiles.js <Reporters.json> <map-names.json> <out.json>
// For every country on the map, pull its 2023 export and import totals by HS chapter from the free UN Comtrade preview service.
const fs=require("fs");
const [,, repFile, namesFile, out, prio]=process.argv;
const reps=JSON.parse(fs.readFileSync(repFile,"utf8")).results.filter(r=>!r.isGroup);
const mapNames=new Set(JSON.parse(fs.readFileSync(namesFile,"utf8")));
const ALIAS={"USA":"United States","Türkiye":"Turkey","Rep. of Korea":"South Korea","China, Hong Kong SAR":"Hong Kong","China, Macao SAR":"Macao","Viet Nam":"Vietnam","Russian Federation":"Russia",
 "United Rep. of Tanzania":"Tanzania","Czechia":"Czech Republic","Dominican Rep.":"Dominican Republic","Dem. Rep. of the Congo":"DR Congo","Rep. of Moldova":"Moldova","Lao People's Dem. Rep.":"Laos",
 "State of Palestine":"Palestine","Bolivia (Plurinational State of)":"Bolivia","Venezuela (Bolivarian Republic of)":"Venezuela","Brunei Darussalam":"Brunei","Cabo Verde":"Cape Verde","Congo":"Republic of the Congo",
 "Bosnia Herzegovina":"Bosnia and Herzegovina","Iran (Islamic Republic of)":"Iran","Syrian Arab Republic":"Syria","Dem. People's Rep. of Korea":"North Korea","Cote d'Ivoire":"Côte d'Ivoire"};
const list=[];
reps.forEach(r=>{const d=r.reporterDesc||r.text;const n=ALIAS[d]||d;if(mapNames.has(n)&&r.reporterCodeIsoAlpha2)list.push({code:r.reporterCode,iso2:r.reporterCodeIsoAlpha2,name:n})});
// India first so the most important profile is ready early
const order=(prio||"").split(",").filter(Boolean);let todo=list;if(order.length){todo=order.map(i=>list.find(c=>c.iso2===i)).filter(Boolean)}
const U="https://comtradeapi.un.org/public/v1/preview/C/A/HS";
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function get(code,flow){
  for(let a=0;a<8;a++){
    const url=`${U}?reporterCode=${code}&period=2023&cmdCode=AG2&flowCode=${flow}&partnerCode=0&maxRecords=500&format=JSON&breakdownMode=classic&includeDesc=true`;
    try{const r=await fetch(url,{headers:{"user-agent":"Mozilla/5.0"}});const txt=await r.text();
      if(r.status===429||/Rate limit/i.test(txt)){await sleep(2500);continue}
      const j=JSON.parse(txt);if(!j.data){await sleep(2500);continue}return j.data}catch(e){await sleep(2500)}
  }
  return null}
const short=d=>{let s=String(d||"").split(";")[0].trim();if(s.length>50){const c=s.split(",")[0].trim();if(c.length>=12)s=c}if(s.length>56)s=s.slice(0,54).replace(/\s+\S*$/,"")+"…";return s};
const CH={};
function top(rows){if(!rows)return null;const m=new Map();
  rows.forEach(r=>{const c=String(r.cmdCode);if(!/^\d\d$/.test(c))return;const v=Number(r.primaryValue)||0;if(v>0){m.set(c,(m.get(c)||0)+v);if(!CH[c])CH[c]=short(r.cmdDesc)}});
  const all=[...m.entries()].sort((a,b)=>b[1]-a[1]);return {total:Math.round(all.reduce((s,x)=>s+x[1],0)),top:all.slice(0,8).map(([c,v])=>[c,Math.round(v)])}}
(async()=>{
  let prev={ch:{},c:{}};try{prev=JSON.parse(fs.readFileSync(out,"utf8"))}catch(e){}
  const res=prev.c||{};Object.assign(CH,prev.ch||{});
  for(const c of todo){if(res[c.iso2]&&res[c.iso2].x&&res[c.iso2].m)continue;
    await sleep(1300);const x=await get(c.code,"X");await sleep(1300);const m=await get(c.code,"M");
    res[c.iso2]={name:c.name,x:top(x),m:top(m)};
    console.log(c.iso2,c.name,"X",res[c.iso2].x&&res[c.iso2].x.top.length,"M",res[c.iso2].m&&res[c.iso2].m.top.length);
    fs.writeFileSync(out,JSON.stringify({year:2023,ch:CH,c:res}));
  }
  console.log("done",Object.keys(res).length);
})();
