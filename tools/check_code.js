// Fast checks on src. Run: bun tools/check_code.js   Exit 1 when something must be fixed.
const fs=require('fs'),path=require('path');const bad=[],note=[],copies={};
(function walk(d){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);if(e.isDirectory()){walk(p);continue}if(!p.endsWith('.luau'))continue;
const src=fs.readFileSync(p,'utf8'),L=src.split('\n'),at=i=>p.replace(/\\/g,'/')+':'+(i+1);let locals=0;
if(Buffer.byteLength(src)>195000)bad.push(`${at(0)} script is ${src.length} characters, Roblox stops at 200000`);
L.forEach((l,i)=>{
const loc=l.match(/^local (?:function )?([\w, ]+)/);if(loc)locals+=loc[1].split(',').length;
if(/--.*\b(hack|hotfix|quick ?fix|workaround|temporary fix|for now|todo|fixme)\b/i.test(l))bad.push(`${at(i)} comment excuses a quick fix`);
if(/\brequire\(\s*\d{6,}/.test(l)||/\bloadstring\s*\(/.test(l)||/\bgetfenv\s*\(/.test(l))bad.push(`${at(i)} loads or hides outside code`);
if(/^(?:\t| )*(wait|spawn|delay)\(/.test(l))note.push(`${at(i)} old ${l.trim().split('(')[0]}(), use task.${l.trim().split('(')[0]}()`);
const f=l.match(/^(\t*)(?:local )?function ([\w.:]+)/);if(f&&!/\bend\s*$/.test(l)){let j=i+1;while(j<L.length&&!L[j].startsWith(f[1]+'end'))j++;const b=L.slice(i+1,j).map(x=>x.replace(/--.*$/,'').trim()).filter(Boolean);if(b.length>3)(copies[b.join('\n')]??=[]).push(at(i)+' '+f[2])}});
if(locals>185)bad.push(`${at(0)} ${locals} top-level locals, Luau stops at 200`);else if(locals>160)note.push(`${at(0)} ${locals} top-level locals, split it soon`)}})('src');
for(const c of Object.values(copies))if(c.length>1)note.push('same function twice: '+c.join('  =  '));
note.forEach(x=>console.log('note  '+x));bad.forEach(x=>console.log('FIX   '+x));console.log(bad.length?`STOP: ${bad.length} to fix`:'OK');process.exit(bad.length?1:0);
