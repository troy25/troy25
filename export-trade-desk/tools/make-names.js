// Usage: node make-names.js <geo.js> <out.json>
const fs=require("fs");
const src=fs.readFileSync(process.argv[2],"utf8").replace(/^const GEO=/,"").replace(/;\s*$/,"");
const g=JSON.parse(src);
const names=g.c.map(c=>c.n).concat(Object.keys(g.p));
fs.writeFileSync(process.argv[3],JSON.stringify(names));
console.log(names.length+" map names");
