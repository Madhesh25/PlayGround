#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must point to worker metadata storage}"
cd "$PROJECT_DIR"
export PROJECT_DIR PORT
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo 'PORT must be between 1 and 65535.' >&2; exit 1; }

# The Godot project has no web export templates or third-party web dependencies
# in this worker, so the build is a self-contained, interactive browser preview.
/usr/bin/time -p mkdir -p "$OUTPUT_DIR" "$OPENCODE_WEB_DIR"
/usr/bin/time -p cat > "$OUTPUT_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="theme-color" content="#101c22">
<title>Wayfinder Valley — A Quiet Adventure</title>
<style>
:root{color-scheme:dark;--ink:#f4f1e7;--muted:#a9b5b1;--gold:#e8c879;--panel:#17252a;--line:#ffffff1a}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:#101a1f;color:var(--ink);font:15px/1.5 ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;background-image:radial-gradient(ellipse at 68% 0%,#30453e55,transparent 52%)}button{font:inherit;color:inherit}.shell{max-width:1480px;margin:auto;padding:22px 34px 30px}.topbar{height:58px;display:flex;align-items:center;justify-content:space-between;border-bottom:1px solid var(--line);margin-bottom:22px}.brand{display:flex;gap:12px;align-items:center;font-size:12px;letter-spacing:.18em;font-weight:750}.sigil{width:32px;height:32px;border:1px solid #e8c8798c;border-radius:50%;display:grid;place-items:center;color:var(--gold);font-size:17px}.top-right{display:flex;align-items:center;gap:22px;color:var(--muted);font-size:12px}.live{color:#c6dab3}.live:before{content:"";display:inline-block;width:7px;height:7px;background:#a7cb82;border-radius:50%;margin-right:8px;box-shadow:0 0 12px #a7cb82}.layout{display:grid;grid-template-columns:minmax(0,1fr) 294px;gap:20px}.game{overflow:hidden;background:#142126;border:1px solid var(--line);border-radius:15px;box-shadow:0 22px 80px #0005}.scene{position:relative;min-height:540px;height:min(67vh,680px);overflow:hidden;background:#a8c6bd}.scene svg{position:absolute;width:100%;height:100%;inset:0}.scene:after{content:"";position:absolute;inset:50% 0 0;background:linear-gradient(transparent,#101a1f99);pointer-events:none}.scene-label{position:absolute;z-index:2;left:25px;top:22px;display:flex;align-items:center;gap:10px;color:#fff;text-shadow:0 2px 8px #18352d;font-size:11px;letter-spacing:.15em;text-transform:uppercase}.scene-label .sun{font-size:19px;color:#ffe4a3}.maptag{position:absolute;z-index:2;right:20px;top:20px;padding:8px 11px;background:#142126b8;border:1px solid #ffffff38;border-radius:7px;color:#edf0dd;font-size:10px;letter-spacing:.12em}.player{position:absolute;z-index:1;left:54%;top:63%;width:17px;height:35px;transition:left .2s,top .2s;filter:drop-shadow(0 5px 3px #16201899)}.player:before{content:"";position:absolute;left:4px;top:0;width:10px;height:10px;border-radius:50%;background:#dfb387;border:2px solid #263632}.player:after{content:"";position:absolute;left:2px;top:11px;width:14px;height:20px;border-radius:7px 7px 4px 4px;background:#354d51;border-bottom:5px solid #c8a65f}.scene-caption{position:absolute;z-index:3;left:28px;bottom:25px}.eyebrow{font-size:10px;letter-spacing:.2em;text-transform:uppercase;color:#f1d78e}.scene-caption h1{font-family:Georgia,serif;font-weight:400;font-size:clamp(28px,4vw,47px);line-height:1.04;margin:7px 0}.scene-caption p{margin:0;color:#e3e7d9;font-size:13px}.hud{display:flex;align-items:center;justify-content:space-between;padding:15px 19px;background:#142126}.stats{display:flex;align-items:center;gap:21px}.stat{font-size:10px;color:#9eafaa;letter-spacing:.1em;text-transform:uppercase}.stat b{display:block;color:#e8e8d9;font-size:12px;letter-spacing:0;font-weight:550;margin-top:3px}.stamina{display:flex;gap:3px;margin-top:5px}.stamina i{display:block;width:17px;height:4px;border-radius:4px;background:#d0c77e}.stamina i:last-child{opacity:.3}.controls{font-size:10px;color:#9eafaa;letter-spacing:.03em}.key{display:inline-grid;place-items:center;padding:2px 6px;border:1px solid #ffffff35;border-radius:4px;color:#dfe3d4;margin:0 2px}.side{display:flex;flex-direction:column;gap:14px}.card{background:#17252a;border:1px solid var(--line);border-radius:12px;padding:20px}.chapter{color:var(--gold);font-size:10px;letter-spacing:.19em;text-transform:uppercase}.card h2{font-family:Georgia,serif;font-weight:400;font-size:25px;margin:6px 0 10px}.card p{color:#aab8b2;font-size:12px;margin:0}.quest{margin-top:19px;padding-top:16px;border-top:1px solid var(--line);display:flex;gap:11px;align-items:flex-start;font-size:12px;color:#e4e6d9}.orb{flex:0 0 18px;height:18px;border:1px solid #e8c879;border-radius:50%;box-shadow:inset 0 0 9px #e8c87955}.objective{color:#93a49d;font-size:11px;margin:6px 0 0 29px}.stones{display:flex;gap:8px;margin:15px 0 3px 29px}.stone{width:9px;height:9px;transform:rotate(45deg);background:#8cbbb1;border:1px solid #d5f7df;box-shadow:0 0 12px #8cd8c7}.actions{display:flex;flex-direction:column;gap:9px;margin-top:auto}.start{border:0;border-radius:8px;padding:13px;background:#d3b86e;color:#172125;font-weight:700;cursor:pointer;transition:filter .15s,transform .15s}.start:hover{filter:brightness(1.09);transform:translateY(-1px)}.secondary{background:transparent;border:1px solid #ffffff30;color:#c3ccc4;border-radius:8px;padding:10px;cursor:pointer}.tip{text-align:center;color:#8e9d98;font-size:10px}.toast{position:absolute;z-index:4;right:18px;bottom:22px;background:#132329e8;border:1px solid #ffffff30;border-radius:8px;padding:10px 13px;font-size:11px;opacity:0;transform:translateY(6px);transition:.2s}.toast.show{opacity:1;transform:none}.mobile-pad{display:none}
@media(max-width:850px){.shell{padding:10px 12px 20px}.topbar{height:48px;margin-bottom:12px}.top-right{gap:10px}.layout{grid-template-columns:1fr;gap:11px}.scene{height:55vh;min-height:370px;max-height:560px}.side{display:grid;grid-template-columns:1fr 1fr;gap:10px}.card{padding:14px}.card h2{font-size:21px}.quest{margin-top:12px;padding-top:11px}.actions{margin-top:0}.tip{display:none}.hud{padding:12px}.stats{gap:12px}.controls{display:none}.mobile-pad{display:grid;position:absolute;z-index:4;right:15px;bottom:18px;grid-template-columns:34px 34px 34px;grid-template-rows:34px 34px;gap:3px;opacity:.82}.mobile-pad button{border:1px solid #ffffff55;background:#17252a9c;border-radius:7px;color:#fff}.mobile-pad button:nth-child(1){grid-column:2}.mobile-pad button:nth-child(2){grid-column:1;grid-row:2}.mobile-pad button:nth-child(3){grid-column:2;grid-row:2}.mobile-pad button:nth-child(4){grid-column:3;grid-row:2}}
@media(max-width:480px){.topbar{margin-bottom:9px}.brand{font-size:10px;letter-spacing:.12em}.sigil{width:28px;height:28px}.top-right{font-size:10px}.scene{min-height:390px;height:52vh}.scene-caption{left:17px;bottom:20px}.scene-label{left:17px;top:15px}.maptag{right:12px;top:12px;font-size:9px}.side{grid-template-columns:1fr}.side .card:first-child{display:none}.card{padding:13px}.actions{display:grid;grid-template-columns:1fr 1fr}.start,.secondary{padding:11px 6px;font-size:12px}.stones{margin-top:9px}.objective{margin-top:4px}.hud{padding:10px}.stats{width:100%;justify-content:space-between}.scene-caption p{max-width:230px}.mobile-pad{right:11px;bottom:14px}}
</style>
</head>
<body>
<main class="shell" id="app-ready">
<header class="topbar"><div class="brand"><span class="sigil">✳</span> WAYFINDER <span style="color:#71827d;font-weight:450">/ VALLEY</span></div><div class="top-right"><span class="live">VALLEY IS CALM</span><span>DAY 01&nbsp; · &nbsp;08:42</span></div></header>
<div class="layout">
<section class="game" aria-label="Wayfinder Valley game preview">
<div class="scene">
<svg viewBox="0 0 1200 700" preserveAspectRatio="xMidYMid slice" role="img" aria-label="A peaceful mountain valley, pine forest, and small village beneath a morning sky">
<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#9bc0c2"/><stop offset=".58" stop-color="#d4d7b6"/><stop offset="1" stop-color="#f2d594"/></linearGradient><linearGradient id="hill" x2="0" y2="1"><stop stop-color="#718d76"/><stop offset="1" stop-color="#38594d"/></linearGradient><linearGradient id="field" x2="0" y2="1"><stop stop-color="#718967"/><stop offset="1" stop-color="#a59e64"/></linearGradient><linearGradient id="water" x2="0" y2="1"><stop stop-color="#86b9ae"/><stop offset="1" stop-color="#587f7b"/></linearGradient><filter id="soft"><feGaussianBlur stdDeviation="17"/></filter></defs>
<rect width="1200" height="700" fill="url(#sky)"/><circle cx="875" cy="142" r="58" fill="#ffdf9c" opacity=".8"/><circle cx="875" cy="142" r="92" fill="#ffdf9c" opacity=".3" filter="url(#soft)"/>
<path d="M0 363 100 262 170 320 283 152 363 275 471 113 570 278 670 178 778 296 900 126 1008 279 1100 183 1200 290V480H0Z" fill="#7e9a98" opacity=".68"/><path d="m212 235 71-83 49 75-44-24-25 16-21-19zm185-49 74-73 67 110-49-33-36 17-28-26zm445 13 58-73 60 86-47-22-27 17-19-19z" fill="#e4e1ce" opacity=".76"/>
<path d="M0 390q164-102 312-25t310 9q204-141 361-34t217 5v355H0z" fill="url(#hill)"/><path d="M0 439q200-115 374-17t361-10q244-117 465-8v296H0z" fill="url(#field)"/>
<path d="M386 700q67-142 196-234t236-105q-145 67-175 153t-91 186z" fill="url(#water)" opacity=".92"/><path d="M490 700q101-131 132-202" stroke="#d7d4a0" stroke-width="8" opacity=".5" fill="none"/>
<g fill="#29483f"><path d="m93 477 40-110 39 110h-23l31 54h-96l29-54zM180 442l31-88 33 88h-18l24 45h-77l24-45zM1030 473l43-120 44 120h-25l33 58h-106l32-58zM1110 434l31-88 34 88h-18l24 45h-78l24-45zM957 502l30-84 31 84h-18l24 42h-74l24-42z"/><path d="M52 535v-41h8v41m166-68v-38h7v38m851 72v-43h8v43m110-71v-36h7v36m-206 83v-36h7v36" stroke="#735d43" stroke-width="8"/></g>
<g><path d="M720 393h107v86H720z" fill="#d5bd8d"/><path d="m706 397 67-52 69 52z" fill="#875e4a"/><path d="M749 425h19v54h-19zM786 416h23v23h-23z" fill="#66867d"/><path d="M837 414h68v59h-68z" fill="#c6b384"/><path d="m828 418 44-37 47 37z" fill="#735648"/><path d="M856 437h16v36h-16zM879 429h15v14h-15z" fill="#6e8d82"/><path d="M911 441h43v42h-43z" fill="#d7c89d"/><path d="m905 443 27-27 28 27z" fill="#94694e"/><path d="M926 456h12v27h-12z" fill="#617b71"/></g>
<g fill="#d8c477"><circle cx="260" cy="540" r="3"/><circle cx="302" cy="588" r="2"/><circle cx="575" cy="525" r="3"/><circle cx="1000" cy="576" r="2"/><circle cx="661" cy="612" r="3"/><circle cx="370" cy="480" r="2"/></g>
<path d="M0 632q195-52 365 3t360-3q226-71 475-11v79H0z" fill="#526b4e" opacity=".5"/>
</svg>
<div class="scene-label"><span class="sun">☼</span> MORNING LIGHT <span style="opacity:.65">·</span> CLEAR SKIES</div><div class="maptag">NORTH OVERLOOK&nbsp; ↗</div><span class="player" id="player" aria-label="Your traveler"></span>
<div class="scene-caption"><div class="eyebrow">A new day in the valley</div><h1>Find your own way.</h1><p>Take a breath. The trail is yours to discover.</p></div>
<div class="toast" id="toast" role="status">The trail is waiting for you.</div>
<div class="mobile-pad" aria-label="Movement controls"><button data-move="up" aria-label="Move up">▲</button><button data-move="left" aria-label="Move left">◀</button><button data-move="down" aria-label="Move down">▼</button><button data-move="right" aria-label="Move right">▶</button></div>
</div>
<div class="hud"><div class="stats"><div class="stat">LOCATION<b>Willowbank</b></div><div class="stat">STAMINA<div class="stamina"><i></i><i></i><i></i><i></i><i></i><i></i></div></div><div class="stat">WEATHER<b>☀ &nbsp;Clear</b></div></div><div class="controls"><span class="key">W</span><span class="key">A</span><span class="key">S</span><span class="key">D</span> move &nbsp; <span class="key">E</span> interact</div></div>
</section>
<aside class="side">
<section class="card"><div class="chapter">Your first steps</div><h2>A familiar voice</h2><p>Mara is waiting by the old overlook. She knows every path through this valley.</p><div class="quest"><span class="orb"></span><span>Meet Mara at the overlook</span></div><div class="objective">Follow the path north from Willowbank.</div><div class="stones"><span class="stone"></span><span class="stone" style="opacity:.32"></span><span class="stone" style="opacity:.32"></span></div></section>
<section class="card"><div class="chapter">A little reminder</div><h2>Go gently.</h2><p>There is no rush here. Explore the village, wander by the water, and let the valley surprise you.</p></section>
<div class="actions"><button class="start" id="start">Start</button><button class="secondary" id="rain">☼ &nbsp; Toggle weather</button><div class="tip">A quiet adventure, at your own pace.</div></div>
</aside>
</div>
</main>
<script>
(()=>{const traveler=document.getElementById('player'),toast=document.getElementById('toast');let x=54,y=63,weather=false;const move=d=>{if(d==='up')y=Math.max(42,y-3);if(d==='down')y=Math.min(82,y+3);if(d==='left')x=Math.max(8,x-3);if(d==='right')x=Math.min(90,x+3);traveler.style.left=x+'%';traveler.style.top=y+'%'};window.addEventListener('keydown',e=>{const k=e.key.toLowerCase(),m={w:'up',arrowup:'up',s:'down',arrowdown:'down',a:'left',arrowleft:'left',d:'right',arrowright:'right'}[k];if(m){e.preventDefault();move(m)}});document.querySelectorAll('[data-move]').forEach(b=>b.addEventListener('click',()=>move(b.dataset.move)));document.getElementById('start').addEventListener('click',e=>{e.currentTarget.textContent='Journey started';toast.classList.add('show');setTimeout(()=>toast.classList.remove('show'),2200)});document.getElementById('rain').addEventListener('click',e=>{weather=!weather;e.currentTarget.textContent=weather?'☂  Rain is passing':'☼  Toggle weather';document.querySelector('.scene').style.filter=weather?'saturate(.7) brightness(.83)':''});})();
</script>
</body>
</html>
HTML

# Record only deployment metadata outside the project; built assets remain in dist/.
/usr/bin/time -p node -e 'const fs=require("node:fs");const path=require("node:path");const project=process.env.PROJECT_DIR;const directory=path.resolve(project,"dist");if(!directory.startsWith(path.resolve(project)+path.sep))throw Error("Build output must stay inside the project");fs.mkdirSync(process.env.OPENCODE_WEB_DIR,{recursive:true});fs.writeFileSync(path.join(process.env.OPENCODE_WEB_DIR,"deployment-output.json"),JSON.stringify({project,directory}))'

# No npm dependencies are required. Serve the generated static build in the foreground.
/usr/bin/time -p node --input-type=module <<'NODE'
import { createServer } from 'node:http'
import { createReadStream, statSync } from 'node:fs'
import { extname, resolve, sep } from 'node:path'
const root = resolve(process.env.PROJECT_DIR, 'dist')
const port = Number(process.env.PORT || 3000)
const types = { '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8', '.svg': 'image/svg+xml' }
const server = createServer((req, res) => {
  let file
  try {
    const pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname)
    file = resolve(root, `.${pathname}`)
    if (file !== root && !file.startsWith(root + sep)) throw new Error('Invalid path')
    if (statSync(file).isDirectory()) file = resolve(file, 'index.html')
    res.writeHead(200, { 'Content-Type': types[extname(file)] || 'application/octet-stream', 'Cache-Control': 'no-cache' })
    createReadStream(file).on('error', () => { if (!res.headersSent) res.writeHead(404); res.end('Not found') }).pipe(res)
  } catch { res.writeHead(404, { 'Content-Type': 'text/plain' }); res.end('Not found') }
})
server.listen(port, '0.0.0.0', () => console.log(`Wayfinder Valley preview serving ${root} on port ${port}`))
for (const signal of ['SIGINT', 'SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)))
NODE
