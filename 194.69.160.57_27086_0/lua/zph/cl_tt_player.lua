-- oink.industries
-- lua source: lua/zph/cl_tt_player.lua
-- Плеєр TikTok. Відео грає вбудований браузер гри (невидима панель DHTML), а картинку малюємо на екрані
-- телефона через GetHTMLMaterial, як у Photos. Монтаж не перекодовує файли: сторінка сама грає шматки підряд
-- з потрібною швидкістю, фільтром (CSS), текстом і наліпками. Дует - два відео поруч, звук з іншого відео -
-- окремі приховані відео з того поста.
local UI = ZPH.UI
local TT = ZPH.TT

local PAGE = [[<!doctype html><html><head><style>
html,body{margin:0;width:100%;height:100%;background:#000;overflow:hidden;font-family:Arial,Helvetica,sans-serif}
.half{position:absolute;top:0;height:100%;overflow:hidden}
.box{position:absolute;top:0;left:0;width:100%;height:100%;overflow:hidden}
video{position:absolute;top:0;left:0;width:100%;height:100%;object-fit:cover;display:none;background:#000}
video.on{display:block}
.ov{position:absolute;transform:translate(-50%,-50%);white-space:pre;font-weight:bold;pointer-events:none;text-align:center}
.st{position:absolute;transform:translate(-50%,-50%);pointer-events:none}
</style></head><body><div id="root"></div><script>
var Q=[],playing=true,muted=false,mainSeq=null,others=[];
function call(n,a,b,c){if(typeof zpht!=='undefined'&&zpht[n]){zpht[n](a,b,c)}}
function load(url,cb){var x=new XMLHttpRequest();x.open('GET',url,true);x.responseType='blob';
x.onload=function(){cb(x.response&&x.response.size>0?URL.createObjectURL(new Blob([x.response],{type:'video/webm'})):url)};
x.onerror=function(){cb(url)};x.send();}
// Seq: шматки одного рецепта грають підряд у контейнері, по колу
function Seq(box,rc,urls,mute,filter,report){
 var s=this;s.segs=rc.segs||[];s.v=[];s.i=0;s.mute=mute;s.ready=0;s.box=box;s.report=report;
 s.total=0;
 s.segs.forEach(function(sg,k){
  var v=document.createElement('video');v.preload='auto';v.playsInline=true;v.muted=mute||muted;
  if(filter)v.style.filter=filter;box.appendChild(v);s.v.push(v);
  v.addEventListener('loadedmetadata',function(){if(!(sg.b>0)&&isFinite(v.duration)){sg.b=v.duration;call('dur',k,v.duration)}});
  v.addEventListener('ended',function(){if(k===s.i)s.next()});
  load(urls[String(sg.m)],function(u){v.src=u;v.load();s.ready++;if(s.ready===s.segs.length)s.start()});
 });
}
Seq.prototype.start=function(){this.go(0)};
Seq.prototype.go=function(k){var s=this;s.v.forEach(function(v){v.classList.remove('on');v.pause()});
 s.i=k;var sg=s.segs[k],v=s.v[k];if(!v)return;v.classList.add('on');
 try{v.currentTime=sg.a||0}catch(e){}
 v.playbackRate=sg.r||1;v.muted=s.mute||muted;
 if(playing){var p=v.play();if(p&&p.catch)p.catch(function(){})}
 if(s.report)call('state','playing');};
Seq.prototype.next=function(){var k=this.i+1;if(k>=this.segs.length){k=0;if(this.report)call('loop')}this.go(k)};
Seq.prototype.tick=function(){var sg=this.segs[this.i],v=this.v[this.i];if(!v||!sg)return;
 if(sg.b>0&&v.currentTime>=sg.b-0.02)this.next();};
Seq.prototype.pos=function(){var t=0,tot=0;for(var k=0;k<this.segs.length;k++){var sg=this.segs[k],d=Math.max(0,((sg.b>0?sg.b:0)-(sg.a||0)))/(sg.r||1);
 if(k<this.i)t+=d;if(k===this.i&&this.v[k])t+=Math.max(0,this.v[k].currentTime-(sg.a||0))/(sg.r||1);tot+=d}return [t,tot]};
Seq.prototype.pause=function(on){var v=this.v[this.i];if(!v)return;if(on)v.pause();else{var p=v.play();if(p&&p.catch)p.catch(function(){})}};
Seq.prototype.setMute=function(m){var s=this;s.v.forEach(function(v){v.muted=s.mute||m})};
function overlays(box,rc,scale){
 (rc.texts||[]).forEach(function(t){var d=document.createElement('div');d.className='ov';d.textContent=t.t;
  d.style.left=(t.x*100)+'%';d.style.top=(t.y*100)+'%';d.style.fontSize=(22*(t.s||1)*scale)+'px';
  var c=TC[(t.c||1)-1]||'#fff';
  if(t.bg){d.style.background=c;d.style.color=(t.c===1?'#000':'#fff');d.style.padding='2px 8px';d.style.borderRadius='6px'}
  else{d.style.color=c;d.style.textShadow='0 0 3px rgba(0,0,0,.8)'}
  box.appendChild(d)});
 (rc.stickers||[]).forEach(function(st){var im=document.createElement('img');im.className='st';
  im.src='asset://garrysmod/materials/zph/tg/e/'+st.e+'.png';var z=56*(st.s||1)*scale;im.style.width=z+'px';im.style.height=z+'px';
  im.style.left=(st.x*100)+'%';im.style.top=(st.y*100)+'%';box.appendChild(im)});
}
var TC=[];
// cfg: {rc, urls, duet:{rc}, sound:{rc}, scale, filters:{id:css}, overlays:true}
function setup(cfg){
 TC=cfg.tc||[];var root=document.getElementById('root');root.innerHTML='';others=[];mainSeq=null;
 var css=cfg.filters||{};
 var mainBox;
 if(cfg.duet){
  var l=document.createElement('div');l.className='half';l.style.left='0';l.style.width='50%';root.appendChild(l);
  var lb=document.createElement('div');lb.className='box';l.appendChild(lb);
  var d=new Seq(lb,cfg.duet.rc,cfg.urls,!!cfg.duet.rc.muted,css[cfg.duet.rc.filter]||'',false);others.push(d);overlays(lb,cfg.duet.rc,(cfg.scale||1)*0.5);
  var r=document.createElement('div');r.className='half';r.style.left='50%';r.style.width='50%';root.appendChild(r);
  mainBox=document.createElement('div');mainBox.className='box';r.appendChild(mainBox);
 }else{mainBox=document.createElement('div');mainBox.className='box';root.appendChild(mainBox)}
 mainSeq=new Seq(mainBox,cfg.rc,cfg.urls,!!cfg.rc.muted,css[cfg.rc.filter]||'',true);
 if(cfg.overlays!==false)overlays(mainBox,cfg.rc,(cfg.scale||1)*(cfg.duet?0.5:1));
 if(cfg.sound&&cfg.rc.muted){var sb=document.createElement('div');sb.style.display='none';root.appendChild(sb);others.push(new Seq(sb,cfg.sound.rc,cfg.urls,false,'',false))}
}
function setPlaying(on){playing=on;if(mainSeq)mainSeq.pause(!on);others.forEach(function(o){o.pause(!on)})}
function setMuted(m){muted=m;if(mainSeq)mainSeq.setMute(m);others.forEach(function(o){o.setMute(m)})}
function restart(){if(mainSeq)mainSeq.go(0);others.forEach(function(o){o.go(0)})}
setInterval(function(){if(mainSeq){mainSeq.tick();var p=mainSeq.pos();call('tick',p[0],p[1],mainSeq.ready>=mainSeq.segs.length&&mainSeq.segs.length>0?1:0)}others.forEach(function(o){o.tick()})},50);
</script>]]

-- urls: { [ключ рецепта] = asset-адреса }. Ключ - id медіа (з сервера) або ім'я локального файлу.
local function UrlForKey(key)
	local id = tonumber(key)
	if id then
		local p = ZPH.Media.Cached(id)
		return p and ("asset://garrysmod/data/" .. p) or nil
	end
	return "asset://garrysmod/videos/" .. tostring(key) .. ".webm"
end

local function Keys(rc, out)
	for _, sg in ipairs(rc and rc.segs or {}) do out[tostring(sg.m)] = true end
	return out
end

-- усі файли, потрібні для поста (свої шматки, дует, чужий звук)
function ZPH.TTPostKeys(post)
	local keys = Keys(post.recipe, {})
	if post.duet then Keys(post.duet.recipe, keys) end
	if post.sound and post.sound.recipe and post.recipe and post.recipe.muted then Keys(post.sound.recipe, keys) end
	return keys
end

-- Панель-плеєр. pl:Load({ rc, duet = {rc}, sound = {rc} }) ; pl:SetPlaying(bool) ; pl:SetMuted(bool)
function ZPH.TTPlayer(parent)
	local pl = vgui.Create("DPanel", parent)
	pl.Cur, pl.Total, pl.Playing, pl.Muted = 0, 0, true, false
	pl.Paint = function(s, w, h)
		surface.SetDrawColor(0, 0, 0)
		surface.DrawRect(0, 0, w, h)
		if s.Thumb and not s.Thumb:IsError() and s.State ~= "playing" then
			surface.SetMaterial(s.Thumb)
			surface.SetDrawColor(255, 255, 255)
			ZPH.DrawCover(0, 0, w, h)
		end
		if IsValid(s.Html) and s.State == "playing" then
			s.Html:UpdateHTMLTexture()
			local mat = s.Html:GetHTMLMaterial()
			if mat and not mat:IsError() and mat:Width() > 0 then
				surface.SetMaterial(mat)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, math.min(s.HtmlW / mat:Width(), 1), math.min(s.HtmlH / mat:Height(), 1))
			end
		end
		if s.PaintOver2 then s:PaintOver2(w, h) end
	end

	local function JS(code)
		if IsValid(pl.Html) then pl.Html:RunJavascript(code) end
	end

	-- Справжній стан = бажання (Playing) і те, чи плеєр зараз видно. Схований екран, блокування,
	-- закриття застосунку, відкритий запис поверх стрічки - відео саме стає на паузу і саме продовжує.
	local function Sync()
		local html = pl.Html
		if not IsValid(html) or html.ZPH_Killed then return end
		local want = (pl.Playing and ZPH.MediaShown(pl)) and true or false
		if html.ZPH_Play ~= want then
			html.ZPH_Play = want
			html:RunJavascript("setPlaying(" .. tostring(want) .. ")")
		end
	end

	function pl:Stop()
		ZPH.KillHtml(self.Html)
		self.Html = nil
		self.State = nil
	end

	function pl:Load(cfg)
		self:Stop()
		self.Cfg = cfg
		self.State = "loading"
		local w, h = self:GetSize()
		if w < 10 then w, h = 432, 768 end
		local urls = {}
		local keys = Keys(cfg.rc, {})
		if cfg.duet then Keys(cfg.duet.rc, keys) end
		if cfg.sound then Keys(cfg.sound.rc, keys) end
		for k in pairs(keys) do urls[k] = UrlForKey(k) end
		local filters = {}
		for _, f in ipairs(TT.Filters) do if f.css then filters[f.id] = f.css end end
		local tc = {}
		for _, c in ipairs(TT.TextColors) do tc[#tc + 1] = string.format("rgb(%d,%d,%d)", c.r, c.g, c.b) end
		local html = vgui.Create("DHTML")
		html:SetSize(w, h)
		html:SetAlpha(0)
		html:SetMouseInputEnabled(false)
		html:SetKeyboardInputEnabled(false)
		html.ConsoleMessage = function() end
		html:AddFunction("zpht", "state", function(st) if IsValid(pl) then pl.State = st end end)
		html:AddFunction("zpht", "loop", function() if IsValid(pl) and pl.OnLoop then pl:OnLoop() end end)
		html:AddFunction("zpht", "tick", function(cur, tot, ready)
			if not IsValid(pl) then return end
			pl.Cur, pl.Total = tonumber(cur) or 0, tonumber(tot) or 0
			if tonumber(ready) == 1 and pl.State == "loading" then pl.State = "playing" end
			if pl.OnTick then pl:OnTick(pl.Cur, pl.Total) end
		end)
		-- тривалість шматка, що прийшов з Photos без кінця
		html:AddFunction("zpht", "dur", function(k, d)
			local sg = cfg.rc.segs[(tonumber(k) or 0) + 1]
			if sg and not ((tonumber(sg.b) or 0) > 0) then sg.b = tonumber(d) or 0 end
			if IsValid(pl) and pl.OnDuration then pl:OnDuration((tonumber(k) or 0) + 1, tonumber(d) or 0) end
		end)
		-- конфіг вшитий у сторінку: так немає гонки з моментом, коли сторінка готова
		local js = util.TableToJSON({
			rc = cfg.rc, urls = urls, duet = cfg.duet and { rc = cfg.duet.rc } or nil,
			sound = cfg.sound and { rc = cfg.sound.rc } or nil, scale = h / 768, filters = filters, tc = tc,
			overlays = cfg.overlays,
		})
		local play = (pl.Playing and ZPH.MediaShown(pl)) and true or false
		html.ZPH_Play = play
		html:SetHTML(PAGE .. "<script>muted=" .. tostring(pl.Muted) .. ";playing=" .. tostring(play) .. ";setup(" .. js .. ");</script></body></html>")
		-- браузер без власника прибирається сам; заодно щокадру звіряємо, чи відео має грати
		ZPH.WatchHtml(html, function(s)
			if not IsValid(pl) or pl.Html ~= s then return false end
			Sync()
			return true
		end)
		self.Html = html
		self.HtmlW, self.HtmlH = w, h
	end

	function pl:SetPlaying(on)
		self.Playing = on and true or false
		Sync()
	end
	function pl:SetMuted(on)
		self.Muted = on
		JS("setMuted(" .. tostring(on) .. ")")
	end
	function pl:Restart() JS("restart()") end
	function pl:Reload() if self.Cfg then self:Load(self.Cfg) end end
	pl.OnRemove = function(s) s:Stop() end
	return pl
end

-- ===== Скачування поста =====
-- ensure(post, cb): качає всі файли поста; cb() коли готово. Повертає частку готового (0..1).
function ZPH.TTFetch(post, cb)
	local keys = ZPH.TTPostKeys(post)
	local need, done = 0, 0
	for k in pairs(keys) do
		local id = tonumber(k)
		if id then
			need = need + 1
			if ZPH.Media.Cached(id) then done = done + 1 end
		end
	end
	if done >= need then if cb then cb(true) end return 1 end
	local left = need - done
	for k in pairs(keys) do
		local id = tonumber(k)
		if id and not ZPH.Media.Cached(id) then
			ZPH.Media.Get(id, function(path)
				left = left - 1
				if left <= 0 and cb then cb(path ~= nil) end
			end)
		end
	end
	return done / math.max(1, need)
end

function ZPH.TTProgress(post)
	local keys = ZPH.TTPostKeys(post)
	local sum, n = 0, 0
	for k in pairs(keys) do
		local id = tonumber(k)
		if id then
			n = n + 1
			sum = sum + (ZPH.Media.Progress(id) or 0)
		end
	end
	return n > 0 and sum / n or 1
end

-- числа як у TikTok: 1234 -> 1.2K
function ZPH.TTNum(n)
	n = tonumber(n) or 0
	if n >= 1e6 then return (string.format("%.1fM", n / 1e6):gsub("%.0M", "M")) end
	if n >= 1e4 then return (string.format("%.1fK", n / 1e3):gsub("%.0K", "K")) end
	return tostring(math.floor(n))
end

