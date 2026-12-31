"""Bundle unedited Godot renders into a local review gallery. No network required.
Run from the parent of Orchard. Provide book/ and originals/ from fieldbook.gd."""
from pathlib import Path
import base64,json,sys
data=json.load(open('Orchard/gardens.json'))
locations=[line.strip(' |').split(' | ') for line in Path('Orchard/REBUILD.md').read_text().split('---\n\n# Historical notes')[0].splitlines() if line.startswith('| ')][1:21]
assert len(locations)==len(data)==20
for i,r in enumerate(locations):
    if i==19:r[0]='Market'
out=Path(sys.argv[1])
frames=['arrival','mid','done','rain','wide']
html="""<!doctype html>
<html lang="en"><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sunnyvale • Merge Keeper Bloom</title>
<style>
*{box-sizing:border-box}
body{margin:0;color:#173c36;background:#faf5e7;font:16px/1.45 system-ui,sans-serif}
main{width:min(1080px,96%);margin:0 auto;padding:18px 10px 24px}
header,nav,footer,.title,.tools,.pick{display:flex;gap:12px;align-items:center}
header,nav,footer,.title{justify-content:space-between}
header{border-bottom:1px solid #d6ccb4;padding-bottom:13px;font-size:12px;letter-spacing:1.75px;font-weight:700;text-transform:uppercase}
.brand{font-family:Georgia,serif;font-size:19px;letter-spacing:.3px;text-transform:none;font-style:italic}
.title{padding:9px 0 11px}
h1{font:normal clamp(27px,4.1vw,43px)/1.07 Georgia,serif;letter-spacing:-.6px;margin:0}
.pick{gap:7px;flex-shrink:0}
button,select{background:#fffcf3;color:inherit;border:1px solid #d3ccb5;font:600 14px/1.25 system-ui,sans-serif;padding:10px 13px;border-radius:22px;cursor:pointer;min-height:42px}
button:focus-visible,select:focus-visible{outline:3px solid #db9035;outline-offset:2px}
button:hover,select:hover{border-color:#336557}
button.active{background:#174d41;color:white;border-color:#174d41}
.ar{font:24px/1 system-ui;padding:4px 11px;height:42px;width:42px}
.frame{position:relative;overflow:hidden;border-radius:15px;box-shadow:0 6px 21px #462b0a1f;background:#15332e;max-height:68vh;aspect-ratio:8/5;margin:auto}
img{display:block;width:100%;height:100%;object-fit:contain}
#legend{position:absolute;bottom:12px;left:12px;pointer-events:none;color:white;background:#113d36e6;border:1px solid #ffffff50;padding:6px 13px;font-weight:600;font-size:13px;border-radius:20px}
nav{flex-wrap:wrap;margin:15px 0}
.tools{flex-wrap:wrap;gap:6px}
footer{align-items:flex-start;border-top:1px solid #d6ccb4;padding:12px 0 0;color:#49635b;font-size:14px}
#caption{max-width:760px}#count{font-variant-numeric:tabular-nums;white-space:nowrap}#old{border-color:#b08b50}
@media(max-width:720px){.title{flex-wrap:wrap}header{font-size:10px}.brand{font-size:16px}.pick{width:100%;justify-content:space-between}select{max-width:calc(100% - 104px);flex:1}
main{width:100%;padding:14px 10px}.frame{border-radius:8px}#legend{font-size:11px;bottom:6px;left:6px;padding:4px 9px}nav{gap:9px;margin-top:12px}button{font-size:13px;padding:8px 10px}.tools{gap:5px}footer{font-size:13px}}
</style>
<main>
<header><span class="brand">Merge Keeper Bloom</span><span>Vale &nbsp; / &nbsp; Godot gallery</span></header>
<div class="title"><h1 id="area" aria-live="polite"></h1>
<div class="pick"><button id="prev" class="ar" aria-label="Previous location">‹</button><select id="where" aria-label="Choose location"></select><button id="next" class="ar" aria-label="Next location">›</button></div></div>
<div class="frame"><img id="scene" alt=""><span id="legend"></span></div>
<nav aria-label="Views"><div class="tools" id="states"></div><button id="old">Compare previous build</button></nav>
<footer><span id="caption"></span><span id="count"></span></footer>
</main>
<script>
const places=PLACES_DATA;
const el=id=>document.getElementById(id);
let area=0,mode=2,past=false;
const labels=['Arrival','In progress','Restored','Night'];
places.forEach((v,i)=>el('where').add(new Option(String(i+1).padStart(2,'0')+'   '+v[0],i)));
labels.forEach((label,i)=>{const b=document.createElement('button');b.textContent=label;b.onclick=()=>{mode=i;past=false;update()};el('states').appendChild(b)});
function update(){
 const record=places[area], kind=past?4:mode, elimg=el('scene');
 const view=past?'Swallow Loft  ·  Previous build':mode===3&&area!==2?'Rainy night':labels[mode];
 el('area').textContent=record[0];
 el('where').value=area;
 elimg.alt=record[0]+' • '+view;
 elimg.src='data:image/jpeg;base64,'+el('pic'+area+'s'+kind).textContent;
 el('legend').textContent=view;
 el('caption').textContent=past?'Earlier restored view at 640 × 400. The new camera framing varies by location.':record[3]+'.';
 el('count').textContent=area===19?'5 deeds':record[1]+' jobs';
 el('old').classList.toggle('active',past);el('old').setAttribute('aria-pressed',String(past));el('old').textContent=past?'Return to Vale':'Compare previous build';
 Array.from(el('states').children).forEach((btn,i)=>{btn.classList.toggle('active',i===kind);btn.setAttribute('aria-pressed',String(i===kind))});
}
function move(direction){area=(area+direction+places.length)%places.length;update()}
el('prev').onclick=()=>move(-1);el('next').onclick=()=>move(1);el('where').onchange=e=>{area=+e.target.value;update()};
el('old').onclick=()=>{past=!past;update()};
document.addEventListener('keydown',e=>{if(e.target.tagName==='SELECT')return;if(e.key==='ArrowRight')move(1);if(e.key==='ArrowLeft')move(-1);if('1234'.includes(e.key)&&e.key.length===1){mode=+e.key-1;past=false;update()}});
</script>
""".replace("PLACES_DATA",json.dumps(locations,ensure_ascii=False))
with out.open('x') as f:
    f.write(html)
    for i,z in enumerate(data):
        for j,key in enumerate(frames):
            path=Path('originals' if j==4 else 'book')/(z+'-'+key+'.jpg')
            b=path.read_bytes()
            assert b.startswith(b'\xff\xd8') and b.endswith(b'\xff\xd9')
            f.write('<script type="application/octet-stream" id="pic%ds%d">'%(i,j)+base64.b64encode(b).decode()+'</script>\n')
    f.write('<script>update()</script></html>')
print(out,out.stat().st_size)
