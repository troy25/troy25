// Usage: node make-profiles-js.js <profiles.json> <Reporters.json> <map-names.json> <out.js>
const fs=require("fs");
const [,, profFile, repFile, namesFile, out]=process.argv;
const prof=JSON.parse(fs.readFileSync(profFile,"utf8"));
const reps=JSON.parse(fs.readFileSync(repFile,"utf8")).results.filter(r=>!r.isGroup);
const mapNames=new Set(JSON.parse(fs.readFileSync(namesFile,"utf8")));
const ALIAS={"USA":"United States","Türkiye":"Turkey","Rep. of Korea":"South Korea","China, Hong Kong SAR":"Hong Kong","China, Macao SAR":"Macao","Viet Nam":"Vietnam","Russian Federation":"Russia","United Rep. of Tanzania":"Tanzania","Czechia":"Czech Republic","Dominican Rep.":"Dominican Republic","Dem. Rep. of the Congo":"DR Congo","Rep. of Moldova":"Moldova","Lao People's Dem. Rep.":"Laos","State of Palestine":"Palestine","Bolivia (Plurinational State of)":"Bolivia","Venezuela (Bolivarian Republic of)":"Venezuela","Brunei Darussalam":"Brunei","Cabo Verde":"Cape Verde","Congo":"Republic of the Congo","Bosnia Herzegovina":"Bosnia and Herzegovina","Iran (Islamic Republic of)":"Iran","Syrian Arab Republic":"Syria","Dem. People's Rep. of Korea":"North Korea","Cote d'Ivoire":"Côte d'Ivoire"};
const iso2={};
reps.forEach(r=>{const d=r.reporterDesc||r.text;const n=ALIAS[d]||d;if(mapNames.has(n)&&r.reporterCodeIsoAlpha2)iso2[r.reporterCodeIsoAlpha2]=n});
const c={};
Object.entries(prof.c).forEach(([k,v])=>{if(!v.x||!v.m||!v.x.top.length||!v.m.top.length)return;c[k]={n:v.name,xt:v.x.total,mt:v.m.total,x:v.x.top,m:v.m.top}});
const usedCh=new Set();Object.values(c).forEach(v=>v.x.concat(v.m).forEach(e=>usedCh.add(e[0])));
const ch={};usedCh.forEach(k=>{ch[k]=prof.ch[k]});
fs.writeFileSync(out,"const ISO2="+JSON.stringify(iso2)+";\nconst PROFILES="+JSON.stringify({year:prof.year,ch,c})+";\n");
console.log("iso2",Object.keys(iso2).length,"profiles",Object.keys(c).length,"KB",Math.round(fs.statSync(out).size/1024));
