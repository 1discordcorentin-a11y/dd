-- oink.industries
-- lua source: lua/zph/cl_tg_art.lua
-- Картинки подарунків Telegram. Моделей майже 8000, а аркуш анімації важить близько мегабайта, тому в аддоні їх немає:
-- клієнт бере те, що гравець реально бачить, і зберігає в data/zph_tg. Другий раз усе малюється з диска, без мережі.
--   Thumb  - звичайна картинка 128 px з api.changes.tg, для сіток і списків.
--   Sheet  - аркуш анімації. Прихована сторінка браузера малює Lottie-файл кадр за кадром на canvas і віддає PNG.
--   Symbol - символ для візерунка. Сайт дає чорний, а колір задає фон, тому та сама сторінка робить його білим.
-- Браузер не впорався або старий: лишається звичайна картинка без руху.
local Art = {}
ZPH.TgArt = Art

local TG = ZPH.TG
local API = "https://api.changes.tg"
local CDN = "https://cdn.changes.tg/gifts"
local ROOT = "zph_tg"
local LOTTIE = {
	"https://cdnjs.cloudflare.com/ajax/libs/lottie-web/5.12.2/lottie_canvas.min.js",
	"https://cdn.jsdelivr.net/npm/lottie-web@5.12.2/build/player/lottie_canvas.min.js",
}
local MAX_DOWNLOADS = 4
local THUMB_SIZE, SYMBOL_SIZE = 128, 64
local STALE = 8 -- через стільки секунд без показу завдання вважаємо непотрібним
local RETRY = 45
local BAKE_TIMEOUT = 30
local READY_TIMEOUT = 25
local IDLE_CLOSE = 45

file.CreateDir(ROOT)
for _, d in ipairs({ "t", "g", "s" }) do file.CreateDir(ROOT .. "/" .. d) end

local function U(s)
	return (string.gsub(s, "[^%w%-_%.~]", function(c) return string.format("%%%02X", string.byte(c)) end))
end

local function ModelUrl(gift, name)
	if name then return API .. "/model/" .. U(gift) .. "/" .. U(name) .. ".png?size=" .. THUMB_SIZE end
	return API .. "/original/" .. U(gift) .. ".png?size=" .. THUMB_SIZE
end

local function LottieUrl(gift, name)
	if name then return CDN .. "/models/" .. U(gift) .. "/lottie/" .. U(name) .. ".json" end
	return API .. "/original/" .. U(gift) .. ".json"
end

local function SymbolUrl(gift, name)
	return API .. "/symbol/" .. U(gift) .. "/" .. U(name) .. ".png?size=" .. SYMBOL_SIZE
end

-- Записи: mat (готово), wanted (коли востаннє показували), busy, retryAt
local Thumbs, Sheets, Symbols = {}, {}, {}
local pendingUntil = 0 -- поки хтось чекає на картинку, черга живе; решту часу не перебираємо записи щокадру

local function Entry(store, sub, gift, name)
	local key = gift .. "|" .. (name or "")
	local e = store[key]
	if e then return e end
	local crc = util.CRC(key)
	e = { gift = gift, name = name, path = ROOT .. "/" .. sub .. "/" .. crc .. ".png", crc = crc }
	store[key] = e
	if file.Exists(e.path, "DATA") then
		e.mat = Material("data/" .. e.path, "smooth")
		if sub == "g" then e.dur = tonumber(file.Read(ROOT .. "/g/" .. crc .. ".txt", "DATA") or "") or 3 end
		if sub == "s" then e.white = not file.Exists(ROOT .. "/s/" .. crc .. ".raw.txt", "DATA") end
	end
	return e
end

local function Save(e, body)
	file.Write(e.path, body)
	e.mat = Material("data/" .. e.path, "smooth")
	e.busy = nil
end

local function Failed(e)
	e.busy = nil
	e.retryAt = RealTime() + RETRY
end

-- ===== Завантаження звичайних картинок =====
local downloads = 0

local function Download(e, url, done)
	downloads = downloads + 1
	e.busy = true
	http.Fetch(url, function(body, _, _, code)
		downloads = downloads - 1
		if code == 200 and string.sub(body or "", 2, 4) == "PNG" then
			Save(e, body)
			if done then done(e) end
		else
			Failed(e)
		end
	end, function()
		downloads = downloads - 1
		Failed(e)
	end)
end

-- Найсвіжіше потрібне: те, що гравець дивиться зараз, іде раніше за те, що вже прокрутив
local function NextOf(store, now)
	local best
	for _, e in pairs(store) do
		if not e.mat and not e.busy and (e.wanted or 0) > now - STALE and (e.retryAt or 0) < now then
			if not best or e.wanted > best.wanted then best = e end
		end
	end
	return best
end

-- ===== Прихована сторінка для анімації =====
local PAGE = [[<!doctype html><html><head><meta charset="utf-8"><style>
html,body{margin:0;background:transparent;overflow:hidden}
#b{position:absolute;left:0;top:0;width:%dpx;height:%dpx}
</style></head><body><div id="b"></div><script>
var LIBS=%s;
function lib(i){var s=document.createElement('script');s.src=LIBS[i];
 s.onload=function(){zphbake.ready(navigator.userAgent)};
 s.onerror=function(){if(i+1<LIBS.length)lib(i+1);else zphbake.fail('','no library')};
 document.head.appendChild(s)}
function send(key,data,dur){var P=30000,n=Math.ceil(data.length/P);
 for(var i=0;i<n;i++)zphbake.part(key,String(i+1),data.substr(i*P,P));
 zphbake.done(key,String(n),String(dur||0))}
function bake(key,url,frames,cols,rows,size){
 fetch(url).then(function(r){if(!r.ok)throw 'http '+r.status;return r.json()}).then(function(data){
  var box=document.getElementById('b');box.innerHTML='';
  var a=lottie.loadAnimation({container:box,renderer:'canvas',loop:false,autoplay:false,animationData:data,
   rendererSettings:{clearCanvas:true,preserveAspectRatio:'xMidYMid meet'}});
  a.addEventListener('DOMLoaded',function(){
   try{
    var c=box.querySelector('canvas'),s=document.createElement('canvas');
    s.width=cols*size;s.height=rows*size;
    var x=s.getContext('2d'),t=a.totalFrames;
    for(var i=0;i<frames;i++){a.goToAndStop(i*t/frames,true);
     x.drawImage(c,(i%%cols)*size,Math.floor(i/cols)*size,size,size)}
    var dur=t/(data.fr||60);a.destroy();box.innerHTML='';
    send(key,s.toDataURL('image/png').split(',')[1],dur);
   }catch(e){zphbake.fail(key,String(e))}
  });
 }).catch(function(e){zphbake.fail(key,String(e))})
}
function tint(key,url,size){
 fetch(url).then(function(r){if(!r.ok)throw 'http '+r.status;return r.blob()}).then(createImageBitmap).then(function(img){
  var s=document.createElement('canvas');s.width=size;s.height=size;var x=s.getContext('2d');
  x.drawImage(img,0,0,size,size);x.globalCompositeOperation='source-in';x.fillStyle='#fff';x.fillRect(0,0,size,size);
  send(key,s.toDataURL('image/png').split(',')[1],0);
 }).catch(function(e){zphbake.fail(key,String(e))})
}
window.addEventListener('load',function(){lib(0)});
</script></body></html>]]

local html, ready, created, job, jobAt, lastJob
local buffers = {}

local function CloseBrowser()
	if IsValid(html) then html:Remove() end
	html, ready, job = nil, false, nil
	buffers = {}
end

local function FinishJob(e)
	job = nil
	lastJob = RealTime()
	if e then Failed(e) end
end

local function OpenBrowser()
	CloseBrowser()
	html = vgui.Create("DHTML")
	html:SetSize(TG.SheetCell, TG.SheetCell)
	html:SetAlpha(0)
	html:SetMouseInputEnabled(false)
	html:SetKeyboardInputEnabled(false)
	html.ConsoleMessage = function() end
	html:AddFunction("zphbake", "ready", function()
		ready = true
		Art.Browser = true
		lastJob = RealTime()
	end)
	html:AddFunction("zphbake", "part", function(key, i, chunk)
		local b = buffers[key]
		if not b then
			b = {}
			buffers[key] = b
		end
		b[tonumber(i) or (#b + 1)] = chunk
	end)
	html:AddFunction("zphbake", "done", function(key, n, dur)
		local b = buffers[key]
		buffers[key] = nil
		local e = job
		if not e or e.crc ~= key then return end
		local body = b and util.Base64Decode(table.concat(b, "", 1, tonumber(n) or #b))
		if not body or #body < 16 then FinishJob(e) return end
		Save(e, body)
		if e.sheet then
			e.dur = tonumber(dur) or 3
			if e.dur <= 0 then e.dur = 3 end
			file.Write(ROOT .. "/g/" .. e.crc .. ".txt", tostring(e.dur))
		else
			e.white = true
		end
		FinishJob()
	end)
	html:AddFunction("zphbake", "fail", function(key, why)
		if GetConVar("developer"):GetInt() > 0 then print("[ZPH] gift art failed:", key, why) end
		if key == "" then
			Art.NoBrowser = true
			CloseBrowser()
			return
		end
		buffers[key] = nil
		if job and job.crc == key then
			if job.sheet then job.noAnim = true end
			FinishJob(job)
		end
	end)
	created = RealTime()
	html:SetHTML(string.format(PAGE, TG.SheetCell, TG.SheetCell, util.TableToJSON(LOTTIE)))
end

local function Js(s)
	return "'" .. string.gsub(s, "['\\]", "\\%0") .. "'"
end

local function StartJob(e)
	job, jobAt = e, RealTime()
	e.busy = true
	if e.sheet then
		html:QueueJavascript(string.format("bake(%s,%s,%d,%d,%d,%d)", Js(e.crc), Js(LottieUrl(e.gift, e.name)), TG.SheetFrames, TG.SheetCols, TG.SheetRows, TG.SheetCell))
	else
		html:QueueJavascript(string.format("tint(%s,%s,%d)", Js(e.crc), Js(SymbolUrl(e.gift, e.name)), SYMBOL_SIZE))
	end
end

-- Без браузера символ лишається чорним: на світлих фонах візерунок усе одно видно
local function RawSymbol(e)
	Download(e, SymbolUrl(e.gift, e.name), function(s)
		s.white = false
		file.Write(ROOT .. "/s/" .. s.crc .. ".raw.txt", "1")
	end)
end

hook.Add("Think", "ZPH_TgArt", function()
	local now = RealTime()
	if now > pendingUntil and not job then
		if IsValid(html) and now - (lastJob or now) > IDLE_CLOSE then CloseBrowser() end
		return
	end
	while downloads < MAX_DOWNLOADS do
		local e = NextOf(Thumbs, now)
		if not e then break end
		Download(e, ModelUrl(e.gift, e.name))
	end
	if Art.NoBrowser then
		while downloads < MAX_DOWNLOADS do
			local e = NextOf(Symbols, now)
			if not e then break end
			RawSymbol(e)
		end
		return
	end
	if job and now - jobAt > BAKE_TIMEOUT then FinishJob(job) end
	if job then return end
	-- символи швидкі, тому раніше за анімацію
	local nextJob = NextOf(Symbols, now) or NextOf(Sheets, now)
	if not nextJob then
		if IsValid(html) and now - (lastJob or now) > IDLE_CLOSE then CloseBrowser() end
		return
	end
	if not IsValid(html) then
		OpenBrowser()
		return
	end
	if not ready then
		if now - created > READY_TIMEOUT then
			Art.NoBrowser = true
			CloseBrowser()
		end
		return
	end
	StartJob(nextJob)
end)

-- ===== Те, що кличуть панелі =====
function Art.Thumb(gift, name)
	local e = Entry(Thumbs, "t", gift, name)
	if e.mat then return e.mat end
	e.wanted = RealTime()
	pendingUntil = e.wanted + STALE
end

-- want: чекати анімацію, навіть якщо її ще нема на диску. Готову повертаємо завжди.
function Art.Sheet(gift, name, want)
	local e = Entry(Sheets, "g", gift, name)
	e.sheet = true
	if e.mat then return e.mat, e.dur or 3 end
	if want and not e.noAnim and not Art.NoBrowser then
		e.wanted = RealTime()
		pendingUntil = e.wanted + STALE
	end
end

function Art.Symbol(gift, name)
	local e = Entry(Symbols, "s", gift, name)
	if not e.mat then
		e.wanted = RealTime()
		pendingUntil = e.wanted + STALE
	end
	return e.mat, e.white ~= false
end

