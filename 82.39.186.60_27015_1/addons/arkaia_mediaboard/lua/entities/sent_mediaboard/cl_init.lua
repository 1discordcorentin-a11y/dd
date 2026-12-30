-- oink.industries
-- lua source: addons/arkaia_mediaboard/lua/entities/sent_mediaboard/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

----------------------------------------------------------------------
-- Convars client
----------------------------------------------------------------------

local cvEnabled = CreateClientConVar("mediaboard_enabled", "1", true, false,
	"Active le rendu des Media Boards.")
local cvRange   = CreateClientConVar("mediaboard_range", "1600", true, false,
	"Distance max de rendu / audio des Media Boards.")
local cvMax     = CreateClientConVar("mediaboard_max_panels", "3", true, false,
	"Nombre max d'ecrans HTML rendus en meme temps (perf).")
local cvVolume  = CreateClientConVar("mediaboard_volume", "1", true, false,
	"Multiplicateur de volume global des Media Boards (0-1).")

----------------------------------------------------------------------
-- Gestion du panneau HTML
----------------------------------------------------------------------

-- Recupere les <video> du document ET des iframes de meme origine
-- (le repli YouTube ci-dessous met le lecteur dans une iframe).
local JS_ALLVIDEOS = [==[
function mbAllVideos() {
	var out = [];
	try {
		var v = document.getElementsByTagName('video');
		for (var i = 0; i < v.length; i++) { out.push(v[i]); }
	} catch(e) {}
	try {
		for (var f = 0; f < window.frames.length; f++) {
			try {
				var fv = window.frames[f].document.getElementsByTagName('video');
				for (var j = 0; j < fv.length; j++) { out.push(fv[j]); }
			} catch(e) {}
		}
	} catch(e) {}
	return out;
}
]==]

local function BuildJS(volume, muted, wantPlay)
	return string.format([==[
(function(){
	%s
	try {
		var vids = mbAllVideos();
		for (var i = 0; i < vids.length; i++) {
			var v = vids[i];
			v.volume = %0.3f;
			v.muted  = %s;
			if (%s) { if (v.paused) { v.play(); } }
			else    { if (!v.paused) { v.pause(); } }
		}
	} catch(e) {}
})();
]==], JS_ALLVIDEOS, volume, muted and "true" or "false", wantPlay and "true" or "false")
end

-- Le lecteur YouTube charge en page principale renvoie parfois
-- "Error 153 - video player configuration error" : il veut etre dans une
-- iframe. On est deja sur l'origine youtube.com, on reecrit donc le document
-- pour y remettre le lecteur dans une iframe -> origine parente valide.
local JS_YT_WATCHDOG = [==[
(function(){
	var SEL = '.ytp-error, .ytp-error-content-wrap, .ytp-error-content';

	function scan(fn) {
		try { var r = fn(document); if (r) return r; } catch(e) {}
		try {
			for (var f = 0; f < window.frames.length; f++) {
				try { var r2 = fn(window.frames[f].document); if (r2) return r2; } catch(e) {}
			}
		} catch(e) {}
		return null;
	}

	var tries = 0;
	var t = setInterval(function(){
		tries++;
		var err = scan(function(d){ return d.querySelector(SEL); });
		if (err) {
			clearInterval(t);
			try { mb.ytfail(); } catch(e) {}
			return;
		}
		// pas d'erreur mais pas de lecteur non plus au bout de ~7 s -> echec silencieux
		if (tries > 17) {
			clearInterval(t);
			var vid = scan(function(d){ return d.getElementsByTagName('video')[0]; });
			if (!vid) { try { mb.ytfail(); } catch(e) {} }
		}
	}, 400);
})();
]==]

-- La meta "referrer" + l'attribut referrerpolicy sont le coeur du correctif :
-- sans Referer, le lecteur YouTube renvoie l'erreur 153.
local function BuildYTFallbackJS(url)
	return string.format([==[
(function(){
	var u = "%s";
	document.open();
	document.write('<html><head>'
		+ '<meta name="referrer" content="strict-origin-when-cross-origin">'
		+ '<style>html,body{margin:0;padding:0;height:100%%;background:#000;overflow:hidden}'
		+ 'iframe{position:absolute;top:0;left:0;width:100%%;height:100%%;border:0}</style></head><body>'
		+ '<iframe src="' + u + '" referrerpolicy="strict-origin-when-cross-origin"'
		+ ' allow="autoplay; encrypted-media" allowfullscreen></iframe></body></html>');
	document.close();
})();
]==], string.JavascriptSafe(url))
end

-- Sonde de diagnostic : remonte ce que la page voit reellement.
local JS_YT_PROBE = [==[
(function(){
	function scan(fn) {
		try { var r = fn(document); if (r) return r; } catch(e) {}
		try {
			for (var f = 0; f < window.frames.length; f++) {
				try { var r2 = fn(window.frames[f].document); if (r2) return r2; } catch(e) {}
			}
		} catch(e) {}
		return null;
	}
	try {
		var e = scan(function(d){ return d.querySelector('.ytp-error, .ytp-error-content-wrap'); });
		var v = scan(function(d){ return d.getElementsByTagName('video')[0]; });
		mb.report(JSON.stringify({
			href:   String(location.href).substring(0, 110),
			ref:    String(document.referrer),
			frames: window.frames.length,
			err:    e ? String(e.innerText || "").replace(/\s+/g, " ").substring(0, 90) : null,
			video:  v ? true : false,
			paused: v ? v.paused : null
		}));
	} catch(x) { try { mb.report("probe failed: " + x); } catch(y) {} }
})();
]==]

function ENT:GetResolution()
	local r = MediaBoard.Resolutions[self:GetRes()] or MediaBoard.Resolutions[MediaBoard.DefaultRes]
	return r[1], r[2]
end

function ENT:RemovePanel()
	if IsValid(self.HTMLPanel) then
		self.HTMLPanel:Remove()
	end
	self.HTMLPanel = nil
	self.LoadedKey = nil
	self.LastJS    = nil
end

function ENT:EnsurePanel()
	local w, h = self:GetResolution()

	if IsValid(self.HTMLPanel) and (self.PanelW ~= w or self.PanelH ~= h) then
		self:RemovePanel()
	end

	if not IsValid(self.HTMLPanel) then
		local p = vgui.Create("DHTML")
		if not IsValid(p) then return end

		p:SetSize(w, h)
		p:SetPaintedManually(true)          -- jamais dessine par le VGUI normal
		p:SetKeyboardInputEnabled(false)
		p:SetMouseInputEnabled(false)
		p:SetAllowLua(false)

		-- appelee depuis le JS quand le lecteur YouTube part en erreur
		p:AddFunction("mb", "ytfail", function()
			if not IsValid(self) then return end
			-- plusieurs watchdogs peuvent tourner : on ignore les doublons
			if CurTime() - (self.YTStageTime or 0) < 2 then return end

			local s = self.YTStage or 1
			if s >= 4 then
				MsgN("[Media Board] YouTube : les 4 strategies ont echoue (", tostring(self.YTUrl), ")")
				return
			end
			MsgN("[Media Board] YouTube en erreur, passage a la strategie ", s + 1)
			self:LoadYouTube(s + 1)
		end)

		-- sonde de diagnostic
		p:AddFunction("mb", "report", function(json)
			MsgN("[Media Board][YT] etape ", tostring(self.YTStage), " : ", tostring(json))
		end)

		self.HTMLPanel = p
		self.PanelW, self.PanelH = w, h
		self.LoadedKey = nil
		self.LastJS    = nil
	end

	self:ApplyMedia()
end

-- Cause de l'erreur 153 : le lecteur YouTube exige un header Referer, or une
-- navigation principale dans le CEF de GMod n'en envoie aucun. Le seul montage
-- qui en produit un est : page sur une origine youtube -> iframe vers l'embed.
--   1. youtube-nocookie.com/embed en page principale (parfois suffisant)
--   2. idem, mais lecteur remis dans une iframe   <- le vrai correctif
--   3. youtube.com/embed en page principale
--   4. idem en iframe
local YT_NOCOOKIE = { [1] = true, [2] = true, [3] = false, [4] = false }
local YT_IFRAME   = { [1] = false, [2] = true, [3] = false, [4] = true }

function ENT:LoadYouTube(stage)
	local p = self.HTMLPanel
	if not IsValid(p) or not self.YTSource then return end

	stage = math.Clamp(stage or 1, 1, 4)
	self.YTStage     = stage
	self.YTStageTime = CurTime()

	local ytURL = MediaBoard.BuildYouTube(self.YTSource, self.YTElapsed,
		self:GetMediaLoop(), YT_NOCOOKIE[stage])
	self.YTUrl = ytURL

	local function arm()
		if not IsValid(self) or not IsValid(p) then return end
		if self.YTStage ~= stage then return end
		p:RunJavascript(JS_YT_WATCHDOG)
	end

	-- OnDocumentReady n'est pas garanti (surtout apres un document.write) :
	-- on arme aussi le watchdog depuis des timers Lua.
	p.OnDocumentReady = arm
	timer.Simple(1.5, arm)
	timer.Simple(4.0, arm)

	timer.Simple(3.0, function()
		if IsValid(self) and IsValid(p) and self.YTStage == stage then
			p:RunJavascript(JS_YT_PROBE)
		end
	end)

	if YT_IFRAME[stage] then
		-- on est deja sur une origine youtube : on reecrit le document
		p:RunJavascript(BuildYTFallbackJS(ytURL))
	else
		p:OpenURL(ytURL)
	end
end

function ENT:ApplyMedia(force)
	local p = self.HTMLPanel
	if not IsValid(p) then return end

	local url   = self.MediaURL or ""
	local mtype = MediaBoard.ResolveType(url, self:GetMediaType())
	local key   = string.format("%d|%.1f|%s", mtype, self:GetMediaStart(), url)

	if not force and key == self.LoadedKey then return end
	self.LoadedKey = key
	self.LastJS    = nil
	self.YTStage   = 1
	p.OnDocumentReady = nil

	if url == "" then
		p:SetHTML(MediaBoard.IdleHTML("MEDIA BOARD"))
		return
	end

	local elapsed = math.max(0, CurTime() - self:GetMediaStart())

	if mtype == MediaBoard.TYPE_YOUTUBE then
		self.YTSource  = url
		self.YTElapsed = elapsed
		self:LoadYouTube(1)

	elseif mtype == MediaBoard.TYPE_IMAGE then
		p:SetHTML(MediaBoard.ImageHTML(MediaBoard.ImgurDirect(url)))

	elseif mtype == MediaBoard.TYPE_VIDEO then
		p:SetHTML(MediaBoard.VideoHTML(url, elapsed, self:GetMediaLoop()))

	elseif mtype == MediaBoard.TYPE_CANVA then
		p:OpenURL(MediaBoard.CanvaEmbed(url))

	else -- TYPE_WEB : album imgur ou page quelconque
		if string.find(string.lower(url), "imgur%.com") then
			p:OpenURL(MediaBoard.ImgurDirect(url))
		else
			p:OpenURL(url)
		end
	end
end

-- Volume selon la distance + etat pause.
function ENT:UpdateAudio(dist, range)
	local p = self.HTMLPanel
	if not IsValid(p) then return end

	local mtype = MediaBoard.ResolveType(self.MediaURL or "", self:GetMediaType())
	if mtype ~= MediaBoard.TYPE_YOUTUBE and mtype ~= MediaBoard.TYPE_VIDEO
		and mtype ~= MediaBoard.TYPE_WEB then
		return
	end

	local near   = range * 0.35
	local fall   = 1
	if dist > near then
		fall = math.Clamp(1 - (dist - near) / math.max(1, range - near), 0, 1)
	end

	local vol = math.Clamp((self:GetMediaVolume() / 100) * cvVolume:GetFloat() * fall, 0, 1)
	local play = not self:GetMediaPaused()
	if not play then vol = 0 end

	local sig = string.format("%.2f|%s", vol, play and "1" or "0")
	if sig == self.LastJS and (self.NextForceJS or 0) > CurTime() then return end

	self.LastJS     = sig
	self.NextForceJS = CurTime() + 2

	p:RunJavascript(BuildJS(vol, vol <= 0.001, play))
end

function ENT:Initialize()
	self.LoadedKey = nil
	-- MediaURL reste nil tant que le serveur n'a pas repondu : sert de marqueur
	MediaBoard.RequestState(self)
end

function ENT:OnRemove()
	self:RemovePanel()
end

----------------------------------------------------------------------
-- Rendu
----------------------------------------------------------------------

-- Pour chaque axe "plat" possible du modele : angles locaux du plan 3D2D.
-- axe = normale de l'ecran ; l'axe "haut" de l'image est X (ou Z si la
-- normale est X). Verifie a la main via AngleVectors.
local FACE = {
	x = { front = Angle(  0,  90,  90), back = Angle( 0, -90,  90) },
	y = { front = Angle(-90,   0, -90), back = Angle(90,   0,  90) },
	z = { front = Angle(  0, -90,   0), back = Angle( 0,  90, 180) },
}

local EPS = 0.25

-- Renvoie : axe normal, largeur ecran, hauteur ecran, centre local front/back,
-- et la normale monde.
function ENT:GetScreenGeometry()
	local mins, maxs = self:OBBMins(), self:OBBMaxs()
	local sx, sy, sz = maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z
	local cx = (mins.x + maxs.x) * 0.5
	local cy = (mins.y + maxs.y) * 0.5
	local cz = (mins.z + maxs.z) * 0.5

	local axis
	if sz <= sx and sz <= sy then axis = "z"
	elseif sx <= sy then axis = "x"
	else axis = "y" end

	if axis == "z" then
		return axis, sy, sx,
			Vector(cx, cy, maxs.z + EPS), Vector(cx, cy, mins.z - EPS), self:GetUp()
	elseif axis == "x" then
		return axis, sy, sz,
			Vector(maxs.x + EPS, cy, cz), Vector(mins.x - EPS, cy, cz), self:GetForward()
	else
		return axis, sz, sx,
			Vector(cx, maxs.y + EPS, cz), Vector(cx, mins.y - EPS, cz), -self:GetRight()
	end
end

function ENT:DrawFace(mat, localPos, localAng, pw, ph, scale, faceW, faceH, u1, v1)
	cam.Start3D2D(self:LocalToWorld(localPos), self:LocalToWorldAngles(localAng), scale)
		-- fond noir : juste derriere l'image, pas toute la plaque
		-- (la plaque reste visible autour et fait cadre)
		local bw = math.min(pw * 1.04, faceW / scale)
		local bh = math.min(ph * 1.04, faceH / scale)
		surface.SetDrawColor(0, 0, 0, 255)
		surface.DrawRect(-bw * 0.5, -bh * 0.5, bw, bh)

		-- image / video
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(mat)
		surface.DrawTexturedRectUV(-pw * 0.5, -ph * 0.5, pw, ph, 0, 0, u1, v1)

		-- lisere
		surface.SetDrawColor(70, 130, 255, 80)
		surface.DrawOutlinedRect(-pw * 0.5 - 2, -ph * 0.5 - 2, pw + 4, ph + 4, 2)
	cam.End3D2D()
end

function ENT:Draw()
	self:DrawModel()

	if not cvEnabled:GetBool() then return end

	local p = self.HTMLPanel
	if not IsValid(p) then return end

	if self.LastTexFrame ~= FrameNumber() then
		self.LastTexFrame = FrameNumber()
		p:UpdateHTMLTexture()
	end

	local mat = p:GetHTMLMaterial()
	if not mat then return end

	local mw, mh = mat:Width(), mat:Height()
	if mw <= 0 or mh <= 0 then return end

	local pw, ph = self.PanelW or 1024, self.PanelH or 576
	local axis, faceW, faceH, posFront, posBack, normal = self:GetScreenGeometry()

	local scale = math.min(faceW / pw, faceH / ph) * 0.94
	if scale <= 0 then return end

	local u1, v1 = pw / mw, ph / mh
	local def    = FACE[axis]
	local double = self:GetDoubleSided()
	local eye    = EyePos()

	-- ne dessine que la face tournee vers le joueur
	local frontVisible = (eye - self:LocalToWorld(posFront)):Dot(normal) > 0

	render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	render.PushFilterMin(TEXFILTER.ANISOTROPIC)

	if frontVisible then
		self:DrawFace(mat, posFront, def.front, pw, ph, scale, faceW, faceH, u1, v1)
	elseif double then
		self:DrawFace(mat, posBack, def.back, pw, ph, scale, faceW, faceH, u1, v1)
	end

	render.PopFilterMag()
	render.PopFilterMin()
end

----------------------------------------------------------------------
-- Gestionnaire global : n'active que les N ecrans les plus proches
----------------------------------------------------------------------

local nextManage = 0

hook.Add("Think", "MediaBoard.PanelManager", function()
	if CurTime() < nextManage then return end
	nextManage = CurTime() + 0.25

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local boards = ents.FindByClass("sent_mediaboard")
	if #boards == 0 then return end

	local enabled = cvEnabled:GetBool()
	local range   = math.max(200, cvRange:GetFloat())
	local maxp    = math.Clamp(cvMax:GetInt(), 0, 8)
	local eye     = ply:EyePos()

	local list = {}
	for _, e in ipairs(boards) do
		if IsValid(e) then
			list[#list + 1] = { ent = e, dist = eye:Distance(e:GetPos()) }
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)

	local active = 0
	for _, v in ipairs(list) do
		local e = v.ent
		if e.MediaURL == nil then MediaBoard.RequestState(e) end   -- etat jamais recu
		if enabled and v.dist <= range and active < maxp then
			active = active + 1
			e:EnsurePanel()
			e:UpdateAudio(v.dist, range)
		else
			e:RemovePanel()
		end
	end
end)

