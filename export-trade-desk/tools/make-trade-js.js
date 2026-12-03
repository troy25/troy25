// Usage: node make-trade-js.js <comtrade.json> <map names.json> <out.js>
// Turns the UN Comtrade pull into the TRADE data block used by the page, mapping country names to the map's names.
const fs=require("fs");
const [,, inp, namesFile, out]=process.argv;
const raw=JSON.parse(fs.readFileSync(inp,"utf8"));
const mapNames=new Set(JSON.parse(fs.readFileSync(namesFile,"utf8")));
const ALIAS={"USA":"United States","Türkiye":"Turkey","Rep. of Korea":"South Korea","China, Hong Kong SAR":"Hong Kong","China, Macao SAR":"Macao","Viet Nam":"Vietnam","Russian Federation":"Russia",
 "United Rep. of Tanzania":"Tanzania","Czechia":"Czech Republic","Dominican Rep.":"Dominican Republic","Dem. Rep. of the Congo":"DR Congo","Rep. of Moldova":"Moldova","Lao People's Dem. Rep.":"Laos",
 "State of Palestine":"Palestine","Bolivia (Plurinational State of)":"Bolivia","Venezuela (Bolivarian Republic of)":"Venezuela","Brunei Darussalam":"Brunei","Cabo Verde":"Cape Verde","Congo":"Republic of the Congo",
 "Bosnia Herzegovina":"Bosnia and Herzegovina","Iran (Islamic Republic of)":"Iran","Syrian Arab Republic":"Syria","Côte d'Ivoire":"Côte d'Ivoire","Cote d'Ivoire":"Côte d'Ivoire","Eswatini":"Eswatini","Türkiye (Republic of)":"Turkey",
 "Dem. People's Rep. of Korea":"North Korea","Timor-Leste":"Timor-Leste","Gambia":"Gambia","Bahamas":"Bahamas","Micronesia (Federated States of)":"Micronesia","Saint Kitts and Nevis":"Saint Kitts and Nevis"};
const nm=n=>{const a=ALIAS[n]||n;return mapNames.has(a)?a:null};
const unmatched={};const P={};
Object.entries(raw.products).forEach(([k,v])=>{
  const conv=(side,limit)=>{if(!side)return null;const arr=[];side.top.forEach(x=>{const n=nm(x.name);if(!n){unmatched[x.name]=(unmatched[x.name]||0)+1;return}if(arr.length<limit)arr.push([n,Math.round(x.value)])});return {total:Math.round(side.total),n:side.n,list:arr}};
  const imp=conv(v.imp,15),exp=conv(v.exp,12);
  P[k]={hs:v.hs,label:v.label,imp:imp?imp.list:[],exp:exp?exp.list:[],impTotal:imp?imp.total:0,expTotal:exp?exp.total:0,impN:imp?imp.n:0,expN:exp?exp.n:0};
  if(k==="basmati rice")P[k].note="Covers all milled rice: the UN data cannot separate basmati."});
fs.writeFileSync(out,"const TRADE="+JSON.stringify({year:raw.year,source:raw.source,p:P})+";\n");
console.log("products",Object.keys(P).length,"KB",Math.round(fs.statSync(out).size/1024));
console.log("unmatched names:",JSON.stringify(unmatched));
Object.entries(P).forEach(([k,v])=>console.log(k.padEnd(28),"imp:",v.imp.slice(0,4).map(x=>x[0]+" "+(x[1]/1e6).toFixed(0)+"M").join(", "),"| exp:",v.exp.slice(0,3).map(x=>x[0]+" "+(x[1]/1e6).toFixed(0)+"M").join(", ")));
