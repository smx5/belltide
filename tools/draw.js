// bun draw.js <tag> <out.png> [cols] [yaw,pitch] : draws parts dumped by execute_luau as "DRAW <tag>\n#label\nk|x,y,z|r00..r22|sx,sy,sz|rrggbb|neon"
const fs=require("fs"),zlib=require("zlib");
const [,,tag,out,colsA,view]=process.argv;
const dir=process.env.DRAW_DIR||"./"; // folder with the saved Studio outputs
const id="bbe94869-ff7a-4a8d-a712-69289fe1129e";
let txt=null;
const look=t=>{const k=t.lastIndexOf("DRAW "+tag+"\n");if(k>=0)txt=t.slice(k)};
for(const l of fs.readFileSync(dir+id+".jsonl","utf8").split("\n")){if(!l.includes("DRAW "+tag))continue;let o;try{o=JSON.parse(l)}catch{continue}
 const c=o.message&&o.message.content;if(!Array.isArray(c))continue;
 for(const b of c)if(b.type=="tool_result"){const t=typeof b.content=="string"?b.content:(b.content||[]).map(x=>x.text||"").join("");
  const f=t.match(/saved to: (\S+\.(?:txt|json))/);if(f){let s=fs.readFileSync(f[1],"utf8");if(s[0]=="["){try{s=JSON.parse(s).map(x=>x.text||"").join("")}catch{}}look(s)}else look(t)}}
if(!txt){for(const f of fs.readdirSync(dir+id+"/tool-results")){if(!/\.(txt|json)$/.test(f))continue;let s=fs.readFileSync(dir+id+"/tool-results/"+f,"utf8");if(s[0]=="["){try{s=JSON.parse(s).map(x=>x.text||"").join("")}catch{}}if(s.includes("DRAW "+tag+"\n"))look(s)}}
if(!txt){console.log("no data");process.exit(1)}
const frames=[];let cur;
for(const l of txt.split("\n").slice(1)){if(l[0]=="#"){cur={name:l.slice(1),p:[]};frames.push(cur)}else{const q=l.trim().split("|");if(q.length<5)continue;cur.p.push({k:q[0],c:q[1].split(",").map(Number),r:q[2].split(",").map(Number),s:q[3].split(",").map(Number),col:[0,2,4].map(i=>parseInt(q[4].substr(i,2),16)),n:q[5]=="1"})}}
const cols=+(colsA||4),W=460,H=360,rows=Math.ceil(frames.length/cols);
const img=new Uint8Array(W*cols*H*rows*3);
const [yaw,pit]=(view||"60,12").split(",").map(v=>v*Math.PI/180);
const V={f:[-Math.sin(yaw)*Math.cos(pit),-Math.sin(pit),-Math.cos(yaw)*Math.cos(pit)]};
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],norm=a=>{const l=Math.hypot(...a);return a.map(v=>v/l)};
V.r=norm(cross(V.f,[0,1,0]));V.u=cross(V.r,V.f);
const sun=norm([0.4,0.9,0.5]);
const scale=+(process.argv[6]||34),cy=+(process.argv[7]||2.2);
frames.forEach((fr,fi)=>{const ox=(fi%cols)*W,oy=Math.floor(fi/cols)*H,z=new Float32Array(W*H).fill(1e9);
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){const i=((oy+y)*W*cols+ox+x)*3;const g=92+y*0.16;img[i]=g;img[i+1]=g+6;img[i+2]=g+14}
 const px=p=>{const d=[p[0],p[1]-cy,p[2]];return[W/2+dot(d,V.r)*scale,H/2-dot(d,V.u)*scale,dot(d,V.f)]};
 const tri=(a,b,c,col)=>{const A=px(a),B=px(b),C=px(c);const ar=(B[0]-A[0])*(C[1]-A[1])-(B[1]-A[1])*(C[0]-A[0]);if(Math.abs(ar)<1e-6)return;
  for(let y=Math.max(0,Math.floor(Math.min(A[1],B[1],C[1])));y<=Math.min(H-1,Math.max(A[1],B[1],C[1]));y++)for(let x=Math.max(0,Math.floor(Math.min(A[0],B[0],C[0])));x<=Math.min(W-1,Math.max(A[0],B[0],C[0]));x++){
   const w1=((x-A[0])*(C[1]-A[1])-(y-A[1])*(C[0]-A[0]))/ar,w2=((B[0]-A[0])*(y-A[1])-(B[1]-A[1])*(x-A[0]))/ar;if(w1<-1e-3||w2<-1e-3||w1+w2>1.001)continue;
   const d=A[2]+w1*(B[2]-A[2])+w2*(C[2]-A[2]);if(d<z[y*W+x]){z[y*W+x]=d;const i=((oy+y)*W*cols+ox+x)*3;img[i]=col[0];img[i+1]=col[1];img[i+2]=col[2]}}};
 const quad=(q,nrm,col,neon)=>{const s=neon?1.15:0.62+0.55*Math.max(0,dot(nrm,sun));const c=col.map(v=>Math.min(255,(v+14)*s));tri(q[0],q[1],q[2],c);if(q[3])tri(q[0],q[2],q[3],c)};
 quad([[-9,0,-9],[9,0,-9],[9,0,9],[-9,0,9]],[0,1,0],[70,74,70]);
 for(const p of fr.p){const R=p.r,T=(x,y,zz)=>{x*=p.s[0]/2;y*=p.s[1]/2;zz*=p.s[2]/2;return[p.c[0]+R[0]*x+R[1]*y+R[2]*zz,p.c[1]+R[3]*x+R[4]*y+R[5]*zz,p.c[2]+R[6]*x+R[7]*y+R[8]*zz]};
  const N=(x,y,zz)=>norm([R[0]*x+R[1]*y+R[2]*zz,R[3]*x+R[4]*y+R[5]*zz,R[6]*x+R[7]*y+R[8]*zz]);
  const f=(v,n)=>quad(v.map(a=>T(...a)),N(...n),p.col,p.n);
  if(p.k=="W"){ // Roblox wedge: full height at back (+z), slope faces up and front
   f([[-1,-1,-1],[1,-1,-1],[1,-1,1],[-1,-1,1]],[0,-1,0]);f([[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]],[0,0,1]);f([[-1,-1,-1],[1,-1,-1],[1,1,1],[-1,1,1]],[0,1/p.s[1],-1/p.s[2]]);f([[-1,-1,-1],[-1,-1,1],[-1,1,1]],[-1,0,0]);f([[1,-1,-1],[1,-1,1],[1,1,1]],[1,0,0]);
  }else{f([[-1,-1,-1],[1,-1,-1],[1,-1,1],[-1,-1,1]],[0,-1,0]);f([[-1,1,-1],[1,1,-1],[1,1,1],[-1,1,1]],[0,1,0]);f([[-1,-1,-1],[1,-1,-1],[1,1,-1],[-1,1,-1]],[0,0,-1]);f([[-1,-1,1],[1,-1,1],[1,1,1],[-1,1,1]],[0,0,1]);f([[-1,-1,-1],[-1,-1,1],[-1,1,1],[-1,1,-1]],[-1,0,0]);f([[1,-1,-1],[1,-1,1],[1,1,1],[1,1,-1]],[1,0,0])}}
 for(let y=0;y<H;y++){const i=((oy+y)*W*cols+ox)*3;img[i]=img[i+1]=img[i+2]=0}
});
const w=W*cols,h=H*rows,raw=Buffer.alloc((w*3+1)*h);for(let y=0;y<h;y++)Buffer.from(img.buffer,y*w*3,w*3).copy(raw,y*(w*3+1)+1);
const T=[];for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xedb88320^(c>>>1):c>>>1;T[n]=c>>>0}
const crc=b=>{let c=0xffffffff;for(const v of b)c=T[(c^v)&255]^(c>>>8);return(c^0xffffffff)>>>0};
const ch=(t,d)=>{const b=Buffer.concat([Buffer.from(t),d]),o=Buffer.alloc(b.length+8);o.writeUInt32BE(d.length,0);b.copy(o,4);o.writeUInt32BE(crc(b),b.length+4);return o};
const hd=Buffer.alloc(13);hd.writeUInt32BE(w,0);hd.writeUInt32BE(h,4);hd[8]=8;hd[9]=2;
fs.writeFileSync(out,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ch("IHDR",hd),ch("IDAT",zlib.deflateSync(raw)),ch("IEND",Buffer.alloc(0))]));
console.log(frames.map((f,i)=>i+1+":"+f.name).join("  "));
