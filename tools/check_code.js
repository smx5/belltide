// Fast checks on src. Run: bun tools/check_code.js   Exit 1 when something must be fixed.
const fs=require('fs'),path=require('path');const bad=[],note=[],copies={};
(function walk(d){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);if(e.isDirectory()){walk(p);continue}if(!p.endsWith('.luau'))continue;
const src=fs.readFileSync(p,'utf8'),L=src.split('\n'),at=i=>p.replace(/\\/g,'/')+':'+(i+1);let locals=0;const named={};
if(Buffer.byteLength(src)>195000)bad.push(`${at(0)} script is ${src.length} characters, Roblox stops at 200000`);
L.forEach((l,i)=>{
const own=l.match(/^function ([\w]+[.:][\w.:]+)/);if(own){if(named[own[1]])bad.push(`${at(i)} ${own[1]} is already defined in line ${named[own[1]]}, this one replaces it`);named[own[1]]=i+1}
const loc=l.match(/^local (?:function )?([\w, ]+)/);if(loc)locals+=loc[1].split(',').length;
if(/--.*\b(hack|hotfix|quick ?fix|workaround|temporary fix|for now|todo|fixme)\b/i.test(l))bad.push(`${at(i)} comment excuses a quick fix`);
if(/\brequire\(\s*\d{6,}/.test(l)||/\bloadstring\s*\(/.test(l)||/\bgetfenv\s*\(/.test(l))bad.push(`${at(i)} loads or hides outside code`);
if(/^(?:\t| )*(wait|spawn|delay)\(/.test(l))note.push(`${at(i)} old ${l.trim().split('(')[0]}(), use task.${l.trim().split('(')[0]}()`);
const f=l.match(/^(\t*)(?:local )?function ([\w.:]+)/);if(f&&!/\bend\s*$/.test(l)){let j=i+1;while(j<L.length&&!L[j].startsWith(f[1]+'end'))j++;const b=L.slice(i+1,j).map(x=>x.replace(/--.*$/,'').trim()).filter(Boolean);if(b.length>3)(copies[b.join('\n')]??=[]).push(at(i)+' '+f[2])}});
if(locals>185)bad.push(`${at(0)} ${locals} top-level locals, Luau stops at 200`);else if(locals>160)note.push(`${at(0)} ${locals} top-level locals, split it soon`)}})('src');
for(const c of Object.values(copies))if(c.length>1)note.push('same function twice: '+c.join('  =  '));
const os=require('os'),{spawnSync}=require('child_process'),bin=path.join(os.homedir(),'.luau','0.751'),files=[];
(function all(d){for(const e of fs.readdirSync(d,{withFileTypes:true})){const p=path.join(d,e.name);e.isDirectory()?all(p):p.endsWith('.luau')&&files.push(p)}})('src');
if(!fs.existsSync(bin))note.push('Luau checker missing in ~/.luau/0.751 (luau-windows.zip, github.com/luau-lang/luau)');else{
const run=(x,...o)=>{const r=spawnSync(path.join(bin,x),[...o,...files],{encoding:'utf8',maxBuffer:1<<28,timeout:60000});if(r.error)bad.push(x+' did not run: '+r.error.message);return ((r.stdout||'')+(r.stderr||'')).split(/\r?\n/)};
const roblox=new Set('game workspace script Instance Vector3 Vector2 CFrame Color3 UDim2 UDim Enum task tick time wait warn delay spawn Random Ray Rect Region3 RaycastParams OverlapParams TweenInfo NumberRange NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint BrickColor Font PhysicalProperties DateTime SharedTable Content PathWaypoint CatalogSearchParams FloatCurveKey RotationCurveKey Path2DControlPoint settings UserSettings plugin shared _G typeof elapsedTime version Axes Faces Vector3int16 Vector2int16 Region3int16 DockWidgetPluginGuiInfo Secret'.split(' '));
for(const l of run('luau-compile.exe','--null'))if(/Error:/.test(l))bad.push(l);
for(const l of run('luau-analyze.exe')){const g=l.match(/Unknown global '([^']+)'/);if(g){if(!roblox.has(g[1]))bad.push(l)}else if(/: (UninitializedLocal|UnreachableCode|DuplicateLocal|DuplicateFunction|DuplicateCondition|ForRange|TableOperations|MisleadingAndOr):/.test(l))note.push(l)}}
note.forEach(x=>console.log('note  '+x));bad.forEach(x=>console.log('FIX   '+x));console.log(bad.length?`STOP: ${bad.length} to fix`:'OK');process.exit(bad.length?1:0);
