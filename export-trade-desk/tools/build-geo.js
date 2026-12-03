// Usage: node build-geo.js <countries-110m.json> <out.js>
// Decodes the TopoJSON, projects with Natural Earth 1, and writes compact SVG paths + centroids.
const fs=require("fs");
const [,, inp, out]=process.argv;
const topo=JSON.parse(fs.readFileSync(inp,"utf8"));
const {scale,translate}=topo.transform;
// decode arcs
const arcs=topo.arcs.map(a=>{let x=0,y=0;return a.map(([dx,dy])=>{x+=dx;y+=dy;return [x*scale[0]+translate[0],y*scale[1]+translate[1]]})});
const arcPts=i=>i>=0?arcs[i]:arcs[~i].slice().reverse();
const ring=idx=>{const pts=[];idx.forEach((i,k)=>{const a=arcPts(i);pts.push(...(k?a.slice(1):a))});return pts};
// Natural Earth 1
const D=Math.PI/180;
function proj(lon,lat){const l=lon*D,p=lat*D,p2=p*p,p4=p2*p2;
  return [l*(0.8707-0.131979*p2+p4*(-0.013791+p4*(0.003971*p2-0.001529*p4))),p*(1.007226+p2*(0.015085+p4*(-0.044475+0.028874*p2-0.005916*p4)))]}
const ALIAS={"United States of America":"United States","Dem. Rep. Congo":"DR Congo","Czechia":"Czech Republic","Dominican Rep.":"Dominican Republic","Central African Rep.":"Central African Republic","S. Sudan":"South Sudan","Eq. Guinea":"Equatorial Guinea","eSwatini":"Eswatini","Bosnia and Herz.":"Bosnia and Herzegovina","Solomon Is.":"Solomon Islands","N. Cyprus":"Cyprus","W. Sahara":"Western Sahara","Falkland Is.":"Falkland Islands","Macedonia":"North Macedonia","Congo":"Republic of the Congo"};
const SKIP=new Set(["Antarctica","Fr. S. Antarctic Lands"]);
const geoms=topo.objects.countries.geometries.filter(g=>!SKIP.has(g.properties.name));
// projected rings per country
const countries=geoms.map(g=>{const polys=g.type==="Polygon"?[g.arcs]:g.arcs;
  return {name:ALIAS[g.properties.name]||g.properties.name,polys:polys.map(p=>p.map(r=>ring(r).map(([lo,la])=>proj(lo,la))))}});
let minx=1e9,maxx=-1e9,miny=1e9,maxy=-1e9;
countries.forEach(c=>c.polys.forEach(p=>p.forEach(r=>r.forEach(([x,y])=>{minx=Math.min(minx,x);maxx=Math.max(maxx,x);miny=Math.min(miny,y);maxy=Math.max(maxy,y)}))));
const W=1000,s=W/(maxx-minx),H=Math.round((maxy-miny)*s);
const T=([x,y])=>[(x-minx)*s,(maxy-y)*s];
const f=n=>Math.round(n*10)/10;
function area(r){let a=0;for(let i=0;i<r.length-1;i++)a+=r[i][0]*r[i+1][1]-r[i+1][0]*r[i][1];return a/2}
function centroid(r){let a=0,cx=0,cy=0;for(let i=0;i<r.length-1;i++){const c=r[i][0]*r[i+1][1]-r[i+1][0]*r[i][1];a+=c;cx+=(r[i][0]+r[i+1][0])*c;cy+=(r[i][1]+r[i+1][1])*c}a/=2;return a?[cx/(6*a),cy/(6*a)]:r[0]}
const result=[];
countries.forEach(c=>{let d="",best=null,bestA=0;
  c.polys.forEach(p=>p.forEach((r0,ri)=>{const r=r0.map(T);const A=Math.abs(area(r));if(A<0.6&&ri===0&&c.polys.length>1)return; // tiny islands
    if(ri===0&&A>bestA){bestA=A;best=r}
    let px=0,py=0;r.forEach(([x,y],k)=>{if(k===0){d+="M"+f(x)+" "+f(y);px=f(x);py=f(y)}else{const nx=f(x),ny=f(y),dx=f(nx-px),dy=f(ny-py);if(dx||dy)d+="l"+dx+" "+dy;px=nx;py=ny}});d+="z"}));
  if(!d)return;const ce=best?centroid(best):[0,0];
  result.push({n:c.name,d,x:f(ce[0]),y:f(ce[1])})});
// small places that have no polygon at this resolution: project their lat/lon
const SMALL={"Singapore":[103.8,1.35],"Hong Kong":[114.2,22.3],"Bahrain":[50.55,26.07],"Maldives":[73.5,3.2],"Mauritius":[57.55,-20.3],"Comoros":[43.3,-11.7],"Malta":[14.4,35.9],"Seychelles":[55.5,-4.6],"Barbados":[-59.55,13.2],"Cape Verde":[-23.6,15.1],"Macao":[113.55,22.2],"Bermuda":[-64.75,32.3]};
const pts={};Object.entries(SMALL).forEach(([n,[lo,la]])=>{const [x,y]=T(proj(lo,la));pts[n]=[f(x),f(y)]});
const names=new Set(result.map(r=>r.n));
fs.writeFileSync(out,"const GEO="+JSON.stringify({w:W,h:H,c:result,p:pts})+";\n");
console.log("countries",result.length,"size KB",Math.round(fs.statSync(out).size/1024),"H",H);
console.log("names:",[...names].sort().join("|"));
