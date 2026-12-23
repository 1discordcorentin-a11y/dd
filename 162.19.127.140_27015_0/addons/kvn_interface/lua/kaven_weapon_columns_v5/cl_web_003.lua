-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_weapon_columns_v5/cl_web_003.lua
KAVEN=KAVEN or {}
KAVEN.ColumnsWeb=KAVEN.ColumnsWeb or {}
KAVEN.ColumnsWeb[3]=[====[
order-radius:14px;backdrop-filter:blur(16px);background:rgba(11,26,32,.92);border:2px solid rgba(127,232,220,.13);box-shadow:0 8px 22px rgba(4,10,12,.3)\">\n                <span data-if=\"c.active\" style=\"display:contents\">\n                  <span style=\"position:absolute;left:4px;right:4px;height:32px;box-sizing:border-box;border-radius:10px;transition:top .07s cubic-bezier(.2,.9,.2,1),background .07s,border-color .07s,box-shadow .07s;top:{{ c.hlTop }};background:{{ c.hlBg }};border:{{ c.hlBd }};box-shadow:{{ c.hlSh }}\"></span>\n                </span>\n                <span data-items style=\"display:contents\"></span>\n              </div>\n            </span>\n          </div>\n        ","item":"\n                  <div style=\"position:relative;height:32px;box-sizing:border-box;border-radius:10px;padding:0 9px;display:flex;align-items:center;gap:8px;cursor:pointer;transition:background .06s\">\n                    <span style=\"display:block;width:6px;height:6px;border-radius:50%;flex:none;background:{{ w.accent }}\"></span>\n                    <span style=\"flex:1;min-width:0;font-size:15px;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;transition:color .07s;color:{{ w.ink }}\">{{ w.name }}</span>\n                    <span data-if=\"w.showAmmo\" style=\"display:contents\">\n                      <span style=\"font-family:'Titan One';font-size:14px;line-height:1;white-space:nowrap;color:{{ w.ammoInk }}\">{{ w.ammo }}<span style=\"font-size:11px;color:#7FE8DC\">{{ w.res }}</span></span>\n                    </span>\n                  </div>\n                "},"categories":{"melee":{"c":"#22C9BE","rgb":"34,201,190"},"pistol":{"c":"#4EA8F0","rgb":"78,168,240"},"heavy":{"c":"#F06A5A","rgb":"240,106,90"},"explo":{"c":"#FFD166","rgb":"255,209,102"},"util":{"c":"#B78CF2","rgb":"183,140,242"},"tool":{"c":"#7FE8DC","rgb":"127,232,220"}},"slots":[1,2,3,4,5,6],"preview":[{"slot":1,"name":"Mains nues","cat":"melee"},{"slot":1,"name":"Clés","cat":"melee"},{"slot":2,"name":"Pistolet 9 mm","cat":"pistol","clip":18,"max":18,"res":84},{"slot":2,"name":".357 Magnum","cat":"pistol","clip":4,"max":6,"res":24},{"slot":3,"name":"Fusil à pompe","cat":"heavy","clip":6,"max":8,"res":32},{"slot":3,"name":"M4A1","cat":"heavy","clip":23,"max":30,"res":120},{"slot":3,"name":"AK-47","cat":"heavy","clip":5,"max":30,"res":60},{"slot":4,"name":"Grenade","cat":"explo","count":3},{"slot":5,"name":"Crochet","cat":"util"},{"slot":5,"name":"Kit de soin","cat":"util","count":4},{"slot":5,"name":"Menottes","cat":"util"},{"slot":6,"name":"Physgun","cat":"tool"},{"slot":6,"name":"Tool Gun","cat":"tool"},{"slot":6,"name":"Caméra","cat":"tool"}],"version":"20260923-5"};
const CATS=config.categories,SLOTS=config.slots,ROW=32,GAP=2,PAD=4;

const SLOT_CATEGORIES={1:'melee',2:'pistol',3:'heavy',4:'explo',5:'util',6:'tool'};
const palette=n=>CATS[SLOT_CATEGORIES[n]];
const mix=(color,amount)=>'rgb('+color.rgb.split(',').map(v=>Math.round(Number(v)+(255-Number(v))*amount)).join(',')+')';
function presentation(weapons){return weapons.filter(w=>w&&typeof w.cls==='string'&&SLOTS.includes(w.slot)).map(w=>Object.assign({},w,{cat:SLOT_CATEGORIES[w.slot]}));}
let W=[],selected='',visible=false,scale=1;
const inSlot=n=>W.filter(w=>w.slot===n);
function compute() {
    const { slot, pos } = this.state;
    const showNames = this.props.showNames !== false;
    const cols = SLOTS.map(n => {
      const list = inSlot(n);
      const active = n === slot;
      const sel = active ? list[pos - 1] : null;
      const S = sel ? CATS[sel.cat] : null;
      return {
        n, active,
        w: active ? "204px" : "140px",
        op: list.length ? "1" : ".4",
        hbg: active ? "linear-gradient(135deg,#7FE8DC,#22C9BE)" : "rgba(11,26,32,.64)",
        hbd: active ? "2px solid #0F2A33" : "2px solid rgba(127,232,220,.16)",
        hsh: active ? "0 3px 0 #0F2A33,0 8px 20px rgba(34,201,190,.3)" : "0 6px 16px rgba(4,10,12,.28)",
        ink: active ? "#0F2A33" : "#F4F7F3",
        onHead: () => this.jump(n),
        hasItems: list.length > 0 && (active || showNames),
        hlTop: (PAD + (pos - 1) * (ROW + GAP)) + "px",
        hlBg: S ? "rgba(" + S.rgb + ",.22)" : "transparent",
        hlBd: S ? "2px solid " + S.c : "none",
        hlSh: S ? "0 0 0 3px rgba(" + S.rgb + ",.12)" : "none",
        items: list.map((w, k) => {
          const isSel = w === sel;
          const low = w.clip !== undefined && w.clip / w.max < .25;
          return {
            name: w.name, accent: CATS[w.cat].c,
            showAmmo: isSel && (w.clip !== undefined || !!w.count),
            ammo: w.clip !== undefined ? String(w.clip) : (w.count ? "×" + w.count : ""),
            res: w.clip !== undefined ? " / " + w.res : "",
            ammoInk: low ? "#F06A5A" : "#F4F7F3",
            ink: isSel ? "#F4F7F3" : (active ? "rgba(244,247,243,.84)" : "rgba(244,247,243,.66)"),
            onClick: () => this.setState({ slot: n, pos: k + 1 })
          };
        })
      };
    });
    return {
      cols,
      hovOn: () => this.setState({ hover: true }),
      hovOff: () => this.setState({ hover: false })
    };
  }
const stage=document.getElementById('stage'),root=document.getElementById('columns'),aideEl=document.getElementById('aide');
function resolve(value,context){const keys=value.trim().split('.');let result=context;keys.forEach(k=>result=result&&result[k]);return result;}
function create(template){
 const host=document.createElement('template');host.innerHTML=template.trim();const node=host.content.firstElementChild,bindings=[];
 const walk=document.createTreeWalker(node,NodeFilter.SHOW_ELEMENT|NodeFilter.SHOW_TEXT);
 function collect(n){
  if(n.nodeType===3&&n.textContent.includes('{{'))bindings.push({n,text:n.textContent});
  if(n.nodeType===1){for(const a of Array.from(n.attributes))if(a.value.includes('{{'))bindings.push({n,attr:a.name,text:a.value});if(n.hasAttribute('data-if'))bindings.push({n,condition:n.getAttribute('data-if')});}
 }
 collect(node);while(walk.nextNode())collect(walk.currentNode);
 return{node,update(context){bindings.forEach(b=>{if(b.condition){b.n.style.display=resolve(b.condition,context)?'contents':'none';return;}const value=b.text.replace(/\{\{\s*([^{}]+)\s*\}\}/g,(_,key)=>{const v=resolve(key,context);return v==null?'':String(v);});if(b.attr){if(b.n.getAttribute(b.attr)!==value)b.n.setAttribute(b.attr,value);}else if(b.n.textContent!==value)b.n.textContent=value;});}};
}
const columns=SLOTS.map(n=>{const c=create(config.templates.column),color=palette(n);c.rows=new Map();c.items=c.node.querySelector('[data-items]');c.node.setAttribute('data-column',n);c.items.style.setProperty('--accent',color.c);c.items.style.setProperty('--accent-rgb',color.rgb);c.items.style.setProperty('--accent-light',mix(color,.38));c.items.style.setProperty('--accent-border',mix(color,.65));root.appendChild(c.node);return c;});
function render(){
 const chosen=W.find(w=>w.cls===selected)||W[0];
 const state={slot:chosen?chosen.slot:0,pos:chosen?inSlot(chosen.slot).indexOf(chosen)+1:1};
 const values=compute.call({state,props:{showNames:true},jump(){},setState(){}});
 values.cols.forEach((value,i)=>{
  const c=columns[i],list=inSlot(value.n),color=palette(value.n);
  if(value.active){value.hbg='linear-gradient(135deg,'+mix(color,.38)+','+color.c+')';value.hsh='0 3px 0 #0F2A33,0 8px 20px rgba('+color.rgb+',.3)';}
  else value.hbd='2px solid rgba('+color.rgb+',.16)';
  c.update({c:value});
  const keep=new Set(list.map(w=>w.cls));for(const [key,row]of c.rows)if(!keep.has(key)){row.node.remove();c.rows.delete(key);}
  list.forEach((weapon,j)=>{let row=c.rows.get(weapon.cls);if(!row){row=create(config.templates.item);row.node.setAttribute('data-row',weapon.cls);c.rows.set(weapon.cls,row);}row.update({w:value.items[j]});row.node.classList.toggle("selected",weapon.cls===selected);row.node.classList.toggle("low-ammo",weapon.clip!==undefined && weapon.max>0 && weapon.clip/weapon.max<.25);const at=c.items.children[j];if(at!==row.node)c.items.insertBefore(row.node,at||null);});
 });
 const maxRows=Math.max(1,...SLOTS.map(n=>inSlot(n).length));
 aideEl.style.top=(86+maxRows*34)+'px';
 if(window.kavencolumns&&kavencolumns.size)kavencolumns.size(Math.ceil(1000*scale),Math.ceil((22+40+6+12+maxRows*34+44)*scale));
}
window.KavenColumns={
 receive(payload){W=presentation(payload.weapons||[]);selected=payload.selected||'';render();},
 resize(value){scale=value;stage.style.transform='translateX(-50%) scale('+scale+')';render();},
 setVisible(value){visible=!!value;root.classList.toggle('visible',visible);},
 aide(etat){aideEl.classList.toggle('on',etat>0);aideEl.classList.toggle('fort',etat>1);},
 ready(){Promise.resolve(document.fonts.ready).then(()=>{if(window.kavencolumns)kavencolumns.ready(config.version);});},
 snapshot(){return{version:config.version,selected,visible,count:W.length,columns:columns.length,fonts:document.fonts.status};}
};
if(new URLSearchParams(location.search).get('preview')==='1'){
 W=presentation(config.preview.map((w,i)=>Object.assign({cls:'preview_'+i},w)));selected='preview_6';render();KavenColumns.setVisible(true);KavenColumns.aide(new URLSearchParams(location.search).get('aide')==='2'?2:1);KavenColumns.resize(Math.min(innerWidth/1000,1));
 root.addEventListener('click',e=>{const row=e.target.closest('[data-row]');if(row){selected=row.getAttribute('data-row');render();}});
}
})();
</script></body></html>]====]

