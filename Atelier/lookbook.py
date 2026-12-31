"""Pack unmodified Godot screenshots into an offline review album.
Use from the parent of Orchard following README.md. No network or third party assets.
"""
from pathlib import Path
import base64, json, re, sys
def jpeg(p):
    data=Path(p).read_bytes()
    assert data.startswith(b'\xff\xd8') and data.endswith(b'\xff\xd9'),p
    return base64.b64encode(data).decode('ascii')
cast=[]
places=[]
names=json.loads(re.search('const CAST=(.*)',Path('Orchard/main.gd').read_text()).group(1))
for id in ['poppy','clara','hattie','ruby','finn','shopkeeper','rook','mayor','crane']:
    cast.append([names[id],jpeg('poses/'+id+'.jpg')])
keys='barnyard henhouse bigbarn fieldgate berryrows orchard meadow stables windmill leafpiles compostbins mushrooms muddyshore lilypond boatdock gardengate rosearch greenhouse town market'.split()
labels='Barnyard|Hen House|Barn Storeroom|Field Gate|Strawberry Rows|Orchard|Meadow|Stables|Windmill|Leaf Piles|Compost Bins|Mushroom Corner|Muddy Shore|Lily Pond|Boat Dock|Garden Gate|Rose Arch|Greenhouse|Town Square|Market'.split('|')
for key,label in zip(keys,labels):
    def stage(part):return jpeg(f'reviewed/{key}-{part}.jpg')
    places.append([label,stage('arrival'),stage('mid'),jpeg(f'book/{key}-wide.jpg'),stage('rain')])
page="""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sunnyvale • Merge Keeper Bloom</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;background:#fff9ed;color:#153e37;max-width:1450px;padding:22px 4vw 32px;font:16px/1.5 system-ui,sans-serif}
header,nav,.top,.tools,.paging{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
header,.top{justify-content:space-between}header{padding-bottom:18px;border-bottom:1px solid #d5c9b0}
.brand{font-family:Georgia,serif;font-size:23px;font-weight:bold;letter-spacing:-.6px}
small{font-size:11px;font-weight:750;letter-spacing:1.75px;text-transform:uppercase;color:#885029}
button,select{cursor:pointer;padding:9px 16px;min-height:44px;background:transparent;color:inherit;font:inherit;font-weight:650;font-size:14px;border:1px solid #bcbca7;border-radius:22px}
select{max-width:100%;background:#fffcf4}
button[aria-pressed=true]{color:white;background:#16564b;border-color:#16564b}button:hover,select:hover{border-color:#16564b}
button:focus-visible,select:focus-visible{outline:3px solid #bb631c;outline-offset:2px}
h1{font:normal clamp(32px,4vw,52px)/1.1 Georgia,serif;margin:4px 0 0;letter-spacing:-1px}
.top{margin:17px auto 16px}#picture{display:block;width:100%;height:auto;border-radius:14px;cursor:zoom-in}
#stage{overflow:auto;max-height:76vh;border-radius:14px;background:#f5e9d3}
#stage.large #picture{width:auto;min-width:100%;max-height:none;cursor:zoom-out}
#stage.farm:not(.large){background:none}#stage.farm:not(.large) #picture{width:auto;max-width:100%;max-height:61vh;margin:auto}
#states{justify-content:center;margin:0 auto 15px}
[hidden]{display:none!important}.paging{justify-content:center;margin:16px 0 0}.paging button{min-width:110px}
p{margin:14px 0;text-align:center;font-size:14px;color:#516356}
#pos{width:62px;text-align:center;font-variant-numeric:tabular-nums;font-weight:bold}
@media(max-width:680px){body{padding:14px 4vw}button,select{padding:9px 12px;font-size:13px}.top{align-items:flex-start}#stage:not(.farm) #picture{width:max(100%,800px)}#stage.large #picture{width:1640px}#states button{flex:1;padding:6px;min-width:40%}header nav{width:100%}header nav button{flex:1}.paging button{min-width:94px}}
</style>
<header><div class="brand">Merge Keeper Bloom</div><nav aria-label="Album"><button id="cast">Characters</button><button id="places">Locations</button></nav></header>
<main><div class="top"><div><small id="strap"></small><h1 id="title"></h1></div><div class="tools"><select id="choose" aria-label="Jump to"></select><button id="zoom">Enlarge</button></div></div>
<nav id="states" aria-label="Restoration progress"></nav><div id="stage"><img id="picture" alt=""></div>
<div class="paging"><button id="prev">← Previous</button><span id="pos" aria-live="polite"></span><button id="next">Next →</button></div>
<p id="note"></p>
</main><script>
const albums=DATA, $=x=>document.getElementById(x), captions=['Arrival','In progress','Restored','Night'];
let group=0, selected=[0,0], phase=2;
function zoom(flag){$('stage').classList.toggle('large',flag);$('zoom').textContent=flag?'Fit':'Enlarge';$('stage').scrollTo(0,0)}
function turn(){
 const items=albums[group],i=selected[group],item=items[i];
 $('strap').textContent=group?(i===19?'Sunnyvale   /   Linked shop':'Sunnyvale   /   Restoration area'):'Sunnyvale   /   Cast studies';
 $('title').textContent=item[0];$('pos').textContent=(i+1)+' / '+items.length;$('choose').value=String(i);
 $('picture').alt=item[0]+' • '+(group?captions[phase]:'Five poses of the live model');
 $('picture').src='data:image/jpeg;base64,'+item[group?1+phase:1]; $('stage').classList.toggle('farm',!!group);zoom(false);
 Array.from($('states').children).forEach((el,k)=>el.setAttribute('aria-pressed',String(k===phase)));
 $('note').textContent=group?'Godot gameplay captures. Pick a stage above to compare repairs. Night shows rain outdoors.':'Five poses rendered in Godot. Enlarge and scroll to see the details. In the game, choose Garden Tour → Cast → My story.';
}
function openGroup(g){group=g;$('cast').setAttribute('aria-pressed',String(!g));$('places').setAttribute('aria-pressed',String(!!g));$('states').hidden=!g;
 $('choose').replaceChildren(...albums[g].map((r,i)=>new Option(r[0],String(i))));turn()}
function move(by){let len=albums[group].length;selected[group]=(selected[group]+by+len)%len;turn()}
captions.forEach((v,k)=>{let b=document.createElement('button');b.textContent=v;b.onclick=()=>{phase=k;turn()};$('states').append(b)});
$('cast').onclick=()=>openGroup(0);$('places').onclick=()=>openGroup(1);$('prev').onclick=()=>move(-1);$('next').onclick=()=>move(1);
$('choose').onchange=e=>{selected[group]=Number(e.target.value);turn()};$('zoom').onclick=$('picture').onclick=()=>zoom(!$('stage').classList.contains('large'));
document.addEventListener('keydown',e=>{if(e.target.tagName==='SELECT'||e.altKey||e.ctrlKey||e.metaKey)return;
if(e.key==='Escape')zoom(false);
if(!$('stage').classList.contains('large')&&['ArrowLeft','ArrowRight'].includes(e.key)){e.preventDefault();move(e.key==='ArrowRight'?1:-1)}});
openGroup(0);
</script></html>"""
Path(sys.argv[1]).write_text(page.replace('DATA',json.dumps([cast,places],separators=(',',':'))))
