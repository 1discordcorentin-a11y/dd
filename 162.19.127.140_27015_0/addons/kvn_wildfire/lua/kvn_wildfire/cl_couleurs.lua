-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_couleurs.lua









local W = KvnWildfire




W.Palette = {
	{ 15, 42, 51, 39, 27, 24 },
	{ 10, 31, 38, 28, 19, 17 },
	{ 6, 24, 30, 20, 14, 12 },
	{ 6, 19, 24, 16, 11, 10 },
	{ 8, 24, 32, 21, 15, 13 },
	{ 27, 61, 72, 58, 44, 39 },
	{ 20, 62, 73, 58, 41, 36 },
	{ 22, 58, 70, 55, 39, 35 },
	{ 45, 69, 76, 68, 57, 54 },
	{ 20, 56, 67, 53, 37, 33 },
	{ 34, 201, 190, 255, 90, 31 },
	{ 127, 232, 220, 255, 154, 77 },
	{ 28, 156, 147, 201, 58, 22 },
	{ 244, 247, 243, 255, 243, 228 },
	{ 240, 106, 90, 255, 68, 56 },
}
local CLE = {}
local function indexer()
	CLE = {}
	for _, p in ipairs(W.Palette) do CLE[p[1] * 65536 + p[2] * 256 + p[3]] = p end
end
indexer()



W.CouleursChangees = W.CouleursChangees or {}
W.CouleursCaches = W.CouleursCaches or {}
local changes, caches = W.CouleursChangees, W.CouleursCaches
local function estCouleur(t) return istable(t) and isnumber(t.r) and isnumber(t.g) and isnumber(t.b) end
local function recolorer(c)
	if changes[c] then return end
	local p = CLE[math.floor(c.r) * 65536 + math.floor(c.g) * 256 + math.floor(c.b)]
	if not p then return end
	changes[c] = { c.r, c.g, c.b }
	c.r, c.g, c.b = p[4], p[5], p[6]
end

local function parcourir(v, prof, vus)
	if v == nil or vus[v] or prof > 7 then return end
	vus[v] = true
	if isfunction(v) then
		local i = 1
		while true do
			local nom, val = debug.getupvalue(v, i)
			if not nom then break end
			if nom == "teintes" and istable(val) then caches[#caches + 1] = val end
			if estCouleur(val) then recolorer(val)
			elseif isfunction(val) or (istable(val) and val ~= _G and val ~= KAVEN) then parcourir(val, prof + 1, vus) end
			i = i + 1
		end
	elseif istable(v) then
		if estCouleur(v) then recolorer(v) return end
		local n = 0
		for _, x in pairs(v) do
			n = n + 1
			if n > 300 then break end
			if estCouleur(x) then recolorer(x)
			elseif (istable(x) or isfunction(x)) and x ~= _G and x ~= KAVEN then parcourir(x, prof + 1, vus) end
		end
	end
end

local function viderCaches()
	for _, t in ipairs(caches) do for k in pairs(t) do t[k] = nil end end
end




local PAS_TOUCHE = { Columns = true }
local JS = [==[(function(on,images){
var R=/#([0-9a-fA-F]{8}|[0-9a-fA-F]{6}|[0-9a-fA-F]{3})(?![0-9a-zA-Z_-])|rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*([\d.]+)\s*)?\)/g;
function braise(r,g,b){r/=255;g/=255;b/=255;var mx=Math.max(r,g,b),mn=Math.min(r,g,b),d=mx-mn,l=(mx+mn)/2;if(d<0.05)return null;
var h=mx==r?((g-b)/d)%6:mx==g?(b-r)/d+2:(r-g)/d+4;h*=60;if(h<0)h+=360;if(h<158||h>202)return null;
var s=Math.min(1,d/(1-Math.abs(2*l-1))*1.1),c=(1-Math.abs(2*l-1))*s,x=c*0.30,m=l-c/2;
return [Math.round((c+m)*255),Math.round((x+m)*255),Math.round(m*255)];}
function conv(t){if(!t||t.indexOf('url(')>=0&&t.indexOf('gradient')<0)return t;return t.replace(R,function(all,hx,r,g,b,a){var rr,gg,bb,aa=null;
if(hx){if(hx.length==3){rr=parseInt(hx.charAt(0)+hx.charAt(0),16);gg=parseInt(hx.charAt(1)+hx.charAt(1),16);bb=parseInt(hx.charAt(2)+hx.charAt(2),16);}
else{rr=parseInt(hx.substr(0,2),16);gg=parseInt(hx.substr(2,2),16);bb=parseInt(hx.substr(4,2),16);if(hx.length==8)aa=(parseInt(hx.substr(6,2),16)/255).toFixed(3);}}
else{rr=+r;gg=+g;bb=+b;if(a!==undefined&&a!=='')aa=a;}
var n=braise(rr,gg,bb);if(!n)return all;return aa===null?'rgb('+n.join(',')+')':'rgba('+n.join(',')+','+aa+')';});}
var K=window.kvnWildfire||(window.kvnWildfire={regles:[],el:[]});
K.img=K.img||{};
function imageBraise(u,fini){var c0=K.img[u];if(c0){if(c0!='-'&&c0!='~')fini(c0);return;}K.img[u]='~';var im=new Image();
im.onload=function(){try{var c=document.createElement('canvas');c.width=im.naturalWidth;c.height=im.naturalHeight;var x=c.getContext('2d');x.drawImage(im,0,0);
var d=x.getImageData(0,0,c.width,c.height),q=d.data,ch=0;for(var i=0;i<q.length;i+=4){if(q[i+3]<8)continue;var n=braise(q[i],q[i+1],q[i+2]);if(n){q[i]=n[0];q[i+1]=n[1];q[i+2]=n[2];ch++;}}
if(!ch){K.img[u]='-';return;}x.putImageData(d,0,0);K.img[u]=c.toDataURL('image/png');fini(K.img[u]);}catch(e){K.img[u]='-';}};im.src=u;}
function style(st,liste,el){for(var i=0;i<st.length;i++){var p=st[i],v=st.getPropertyValue(p);if(!v)continue;
if(images&&!el&&v.indexOf('data:image')>=0){var mu=v.match(/url\(\s*["']?(data:image[^"')]+)["']?\s*\)/);if(mu)(function(st,p,v,u){imageBraise(u,function(r){var pr=st.getPropertyPriority(p),n=v.replace(u,r);st.setProperty(p,n,pr);liste.push([st,p,v,n,pr,null]);});})(st,p,v,mu[1]);continue;}
var n=conv(v);
if(n!=v){var pr=st.getPropertyPriority(p);st.setProperty(p,n,pr);liste.push([st,p,v,n,pr,el]);}}}
function regles(rs){if(!rs)return;for(var i=0;i<rs.length;i++){var r=rs[i];if(r.style)style(r.style,K.regles,null);if(r.cssRules)regles(r.cssRules);}}
if(on){
if(!K.fait){K.fait=1;for(var i=0;i<document.styleSheets.length;i++){try{regles(document.styleSheets[i].cssRules);}catch(e){}}}
var t=document.querySelectorAll('[style]');for(var j=0;j<t.length;j++){if(t[j].kvnVu===t[j].getAttribute('style'))continue;style(t[j].style,K.el,t[j]);t[j].kvnVu=t[j].getAttribute('style');}
var f=document.querySelectorAll('[fill],[stroke],[stop-color]');for(var k=0;k<f.length;k++){['fill','stroke','stop-color'].forEach(function(at){var v=f[k].getAttribute(at);if(!v)return;var n=conv(v);if(n!=v){f[k].setAttribute(at,n);K.el.push([null,at,v,n,'',f[k]]);}});}
}else{
for(var a=K.regles.length-1;a>=0;a--){var x=K.regles[a];x[0].setProperty(x[1],x[2],x[4]);}
for(var b=K.el.length-1;b>=0;b--){var y=K.el[b];if(y[0]){if(y[0].getPropertyValue(y[1])==y[3])y[0].setProperty(y[1],y[2],y[4]);y[5].kvnVu=null;}else if(y[5].getAttribute(y[1])==y[3])y[5].setAttribute(y[1],y[2]);}
window.kvnWildfire=null;}
})(%s);]==]
local AVEC_IMAGES = { Forge = true, MenuC = true }
local function pages(on)
	local function page(p, prof, code)
		if not IsValid(p) or prof > 3 then return end
		if p.QueueJavascript then p:QueueJavascript(code) return end
		for _, e in ipairs(p:GetChildren()) do page(e, prof + 1, code) end
	end
	for nom, t in pairs(KAVEN or {}) do
		if istable(t) and not PAS_TOUCHE[nom] then
			local code = string.Replace(JS, "})(%s);", "})(" .. tostring(on) .. "," .. tostring(AVEC_IMAGES[nom] == true) .. ");")
			for _, champ in ipairs({ "Panel", "HTML", "Host", "CachedPanel", "Frame", "Html", "Web", "Page" }) do
				local p = rawget(t, champ)
				if ispanel(p) then page(p, 0, code) end
			end
		end
	end
end

function W.PaletteOn()
	if W.PaletteActive then return end
	W.PaletteActive = true
	indexer()
	local vus = {}
	parcourir(KAVEN and KAVEN.Charte, 0, vus)
	parcourir(KAVEN and KAVEN.Interface, 1, vus)
	if KAVEN and KAVEN.Annonces then parcourir(KAVEN.Annonces.Dessiner, 0, vus) end
	if KvnNotif then
		parcourir(KvnNotif.Dessiner, 0, vus)
		parcourir(KvnNotif.Config, 0, vus)
	end
	if KvnMort then parcourir(KvnMort, 0, vus) end
	for _, ev in ipairs({ "HUDPaint", "PostDrawHUD", "PostRenderVGUI", "HUDPaintBackground" }) do
		for nom, f in pairs(hook.GetTable()[ev] or {}) do
			local n = string.lower(tostring(nom))
			if (string.find(n, "kaven", 1, true) or string.find(n, "kvn", 1, true)) and not string.find(n, "wildfire", 1, true) then
				parcourir(f, 0, vus)
			end
		end
	end
	viderCaches()
	pages(true)
end

function W.PaletteOff()
	if not W.PaletteActive then return end
	W.PaletteActive = false
	for c, o in pairs(changes) do c.r, c.g, c.b = o[1], o[2], o[3] end
	for c in pairs(changes) do changes[c] = nil end
	viderCaches()
	for i = #caches, 1, -1 do caches[i] = nil end
	pages(false)
end



local dernierePage = 0
timer.Create("kvn_wildfire_palette", 1, 0, function()
	local on = W.Phase() >= W.PREPARATION
	if on then
		W.PaletteOn()
		if CurTime() - dernierePage > 5 then dernierePage = CurTime() pages(true) end
	else
		W.PaletteOff()
	end
end)

