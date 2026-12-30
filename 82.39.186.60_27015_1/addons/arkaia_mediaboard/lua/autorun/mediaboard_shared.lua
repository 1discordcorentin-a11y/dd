-- oink.industries
-- lua source: addons/arkaia_mediaboard/lua/autorun/mediaboard_shared.lua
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

--[[---------------------------------------------------------------------------
	Arkaia Media Board -- socle partage (shared)

	Types de media, detection / normalisation d'URL, whitelist de domaines,
	permissions et templates HTML.
-----------------------------------------------------------------------------]]

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("autorun/client/mediaboard_client.lua")
end

MediaBoard = MediaBoard or {}
MediaBoard.Version = "1.0.0"

----------------------------------------------------------------------
-- Constantes
----------------------------------------------------------------------

MediaBoard.TYPE_AUTO    = 0
MediaBoard.TYPE_IMAGE   = 1
MediaBoard.TYPE_YOUTUBE = 2
MediaBoard.TYPE_CANVA   = 3
MediaBoard.TYPE_VIDEO   = 4
MediaBoard.TYPE_WEB     = 5

MediaBoard.TypeName = {
	[MediaBoard.TYPE_AUTO]    = "Auto (detection)",
	[MediaBoard.TYPE_IMAGE]   = "Image",
	[MediaBoard.TYPE_YOUTUBE] = "YouTube",
	[MediaBoard.TYPE_CANVA]   = "Canva",
	[MediaBoard.TYPE_VIDEO]   = "Video (mp4 / webm)",
	[MediaBoard.TYPE_WEB]     = "Page web",
}

-- Les enums NOTIFY_* n'existent QUE cote client : on garde nos propres valeurs
-- (memes nombres) pour pouvoir les envoyer depuis le serveur.
MediaBoard.NOTE_GENERIC = 0
MediaBoard.NOTE_ERROR   = 1
MediaBoard.NOTE_HINT    = 3

MediaBoard.CMD_PLAY   = 0
MediaBoard.CMD_PAUSE  = 1
MediaBoard.CMD_STOP   = 2
MediaBoard.CMD_RESYNC = 3
MediaBoard.CMD_ROTATE = 4

-- [id] = { largeur, hauteur, libelle }
MediaBoard.Resolutions = {
	[0] = {  640,  360, "640 x 360 (perf)" },
	[1] = { 1024,  576, "1024 x 576 (defaut)" },
	[2] = { 1280,  720, "1280 x 720 (HD)" },
	[3] = { 1600,  900, "1600 x 900 (lourd)" },
}
MediaBoard.DefaultRes = 1

-- Modeles proposes (plaques hunter, livrees avec GMod).
MediaBoard.Models = {
	{ name = "Petit ecran (48 x 96)",   model = "models/hunter/plates/plate1x2.mdl"  },
	{ name = "Ecran moyen (96 x 154)",  model = "models/hunter/plates/plate2x32.mdl" },
	{ name = "Grand ecran (192 x 336)", model = "models/hunter/plates/plate4x7.mdl"  },
	{ name = "Ecran geant (240 x 384)", model = "models/hunter/plates/plate5x8.mdl"  },
}
MediaBoard.DefaultModel = "models/hunter/plates/plate2x32.mdl"

function MediaBoard.IsKnownModel(mdl)
	for _, v in ipairs(MediaBoard.Models) do
		if v.model == mdl then return true end
	end
	return false
end

-- Premier modele reellement present sur le disque (au cas ou).
function MediaBoard.ResolveModel(mdl)
	if mdl and mdl ~= "" and util.IsValidModel(mdl) then return mdl end
	for _, v in ipairs(MediaBoard.Models) do
		if util.IsValidModel(v.model) then return v.model end
	end
	return "models/hunter/plates/plate2x2.mdl"
end

----------------------------------------------------------------------
-- Whitelist de domaines
----------------------------------------------------------------------

MediaBoard.AllowedDomains = {
	"imgur.com",
	"youtube.com", "youtu.be", "youtube-nocookie.com", "ytimg.com",
	"ggpht.com", "googlevideo.com", "googleusercontent.com",
	"canva.com", "canva-apps.com", "canvausercontent.com",
	"discordapp.com", "discordapp.net", "discord.com",
	"redd.it", "redditmedia.com",
	"catbox.moe", "gyazo.com",
	"wikimedia.org", "githubusercontent.com",
	"ibb.co", "postimg.cc", "imgbb.com",
	"tenor.com", "giphy.com",
	"steamusercontent.com", "steamstatic.com", "akamaihd.net",
	"twimg.com", "files.facepunch.com",
	-- Nos propres domaines : les videos de cours deposees sur le hub sont servies par
	-- hub.arkaia-community.com. Sans cette entree, la liste blanche refusait nos URL.
	"arkaia-community.com",
}

-- Une PAGE s'execute chez les joueurs : seulement des sites ou personne d'autre ne peut en deposer une. Les
-- autres domaines ci-dessus ne servent que des images et des videos.
MediaBoard.PageDomains = {
	"imgur.com", "youtube.com", "youtu.be", "youtube-nocookie.com", "canva.com",
	"gyazo.com", "ibb.co", "postimg.cc", "tenor.com", "giphy.com", "arkaia-community.com",
}

function MediaBoard.HostOf(url)
	local host = string.match(tostring(url or ""), "^https?://([^/?#]+)")
	if not host then return nil end
	host = string.lower(host)
	host = string.gsub(host, "^[^@]*@", "")   -- vire un eventuel user:pass@
	host = string.gsub(host, ":%d+$", "")     -- vire le port
	return host
end

-- Liste additionnelle definie par le serveur (convar), remplie cote serveur.
MediaBoard.ExtraDomains = MediaBoard.ExtraDomains or {}

function MediaBoard.IsAllowedHost(url, pages)
	local host = MediaBoard.HostOf(url)
	if not host then return false end
	-- un hote legitime ne contient que lettres/chiffres/points/tirets ;
	-- tout le reste sent la tentative de contournement
	if not string.match(host, "^[%w%.%-]+$") then return false end

	local function match(list)
		for _, d in ipairs(list) do
			if d ~= "" and (host == d or string.sub(host, -(#d + 1)) == "." .. d) then
				return true
			end
		end
		return false
	end

	return match(pages and MediaBoard.PageDomains or MediaBoard.AllowedDomains) or match(MediaBoard.ExtraDomains)
end

----------------------------------------------------------------------
-- Nettoyage / validation d'URL
----------------------------------------------------------------------

function MediaBoard.Sanitize(url)
	url = string.Trim(tostring(url or ""))
	if url == "" then return "" end
	if #url > 900 then return nil, "URL trop longue (900 caracteres max)." end
	if string.find(url, "%c") then return nil, "URL invalide (caracteres de controle)." end
	if string.find(url, "\\", 1, true) or string.find(url, "%s") then
		return nil, "URL invalide (espace ou antislash)."
	end

	local scheme = string.lower(string.match(url, "^(%a[%w%+%-%.]*):") or "")
	if scheme == "" then
		url = "https://" .. url
		scheme = "https"
	end
	if scheme ~= "http" and scheme ~= "https" then
		return nil, "Seules les URL http:// et https:// sont acceptees."
	end
	if not string.match(url, "^https?://[^/?#]+") then
		return nil, "URL invalide."
	end
	return url
end

----------------------------------------------------------------------
-- Detection de type
----------------------------------------------------------------------

function MediaBoard.Detect(url)
	local l = string.lower(tostring(url or ""))
	if l == "" then return MediaBoard.TYPE_IMAGE end

	if string.find(l, "youtube%.com", 1) or string.find(l, "youtu%.be", 1)
		or string.find(l, "youtube%-nocookie%.com", 1) then
		return MediaBoard.TYPE_YOUTUBE
	end

	if string.find(l, "canva%.com", 1) then
		return MediaBoard.TYPE_CANVA
	end

	-- extension du chemin, sans query string
	local path = string.match(l, "^https?://[^/?#]+([^?#]*)") or ""
	local ext  = string.match(path, "%.(%a%a%a?%a?)$") or ""

	if ext == "mp4" or ext == "webm" or ext == "ogv" or ext == "ogg" or ext == "mov" then
		return MediaBoard.TYPE_VIDEO
	end
	if ext == "png" or ext == "jpg" or ext == "jpeg" or ext == "gif"
		or ext == "webp" or ext == "bmp" or ext == "avif" then
		return MediaBoard.TYPE_IMAGE
	end

	-- imgur : /a/xxx et /gallery/xxx sont des albums -> iframe ; sinon image directe
	if string.find(l, "imgur%.com", 1) then
		if string.find(l, "/a/", 1) or string.find(l, "/gallery/", 1) then
			return MediaBoard.TYPE_WEB
		end
		return MediaBoard.TYPE_IMAGE
	end

	-- hebergeurs d'images sans extension explicite
	if string.find(l, "prnt%.sc", 1) or string.find(l, "gyazo%.com", 1) then
		return MediaBoard.TYPE_IMAGE
	end

	return MediaBoard.TYPE_WEB
end

function MediaBoard.ResolveType(url, wanted)
	wanted = tonumber(wanted) or MediaBoard.TYPE_AUTO
	if wanted == MediaBoard.TYPE_AUTO then return MediaBoard.Detect(url) end
	if not MediaBoard.TypeName[wanted] then return MediaBoard.Detect(url) end
	return wanted
end

----------------------------------------------------------------------
-- Normalisation par plateforme
----------------------------------------------------------------------

function MediaBoard.YouTubeID(url)
	url = tostring(url or "")
	return string.match(url, "[?&]v=([%w_%-]+)")
		or string.match(url, "youtu%.be/([%w_%-]+)")
		or string.match(url, "youtube[^/]-%.com/shorts/([%w_%-]+)")
		or string.match(url, "youtube[^/]-%.com/embed/([%w_%-]+)")
		or string.match(url, "youtube[^/]-%.com/live/([%w_%-]+)")
		or string.match(url, "youtube[^/]-%.com/v/([%w_%-]+)")
end

function MediaBoard.YouTubeList(url)
	return string.match(tostring(url or ""), "[?&]list=([%w_%-]+)")
end

-- Construit l'URL /embed a jouer. `start` = secondes deja ecoulees.
function MediaBoard.BuildYouTube(url, start, loop, nocookie)
	local id   = MediaBoard.YouTubeID(url)
	local list = MediaBoard.YouTubeList(url)
	start = math.max(0, math.floor(tonumber(start) or 0))

	local host = nocookie and "https://www.youtube-nocookie.com" or "https://www.youtube.com"

	local base
	if id then
		base = host .. "/embed/" .. id
	elseif list then
		base = host .. "/embed/videoseries"
	else
		return url
	end

	-- ATTENTION : pas de enablejsapi=1 ici. Charge en page principale (pas dans
	-- une iframe), le lecteur exige alors un parametre origin= coherent et
	-- renvoie sinon "Error 153 - video player configuration error".
	-- On pilote le <video> directement en JS, l'API iframe est inutile.
	local args = {
		"autoplay=1",
		"mute=1",              -- demarre coupe puis on demute en JS (politique autoplay CEF)
		"controls=0",
		"modestbranding=1",
		"rel=0",
		"iv_load_policy=3",
		"playsinline=1",
	}
	if list then table.insert(args, "list=" .. list) end
	if start > 0 then table.insert(args, "start=" .. start) end
	if loop then
		table.insert(args, "loop=1")
		if id and not list then table.insert(args, "playlist=" .. id) end
	end

	return base .. "?" .. table.concat(args, "&")
end

function MediaBoard.ImgurDirect(url)
	url = tostring(url or "")
	if string.find(url, "i%.imgur%.com") then return url end

	local album = string.match(url, "imgur%.com/a/([%w]+)")
		or string.match(url, "imgur%.com/gallery/([%w]+)")
	if album then return "https://imgur.com/a/" .. album .. "/embed?pub=true" end

	local id = string.match(url, "imgur%.com/([%w]+)%.%w+")
		or string.match(url, "imgur%.com/([%w]+)/?$")
	if id then return "https://i.imgur.com/" .. id .. ".png" end

	return url
end

function MediaBoard.CanvaEmbed(url)
	url = tostring(url or "")
	local base = string.match(url, "(https?://[%w%.%-]*canva%.com/design/[%w%-_]+/[%w%-_]+)")
	if not base then
		if string.find(url, "[?&]embed") then return url end
		return url .. (string.find(url, "?") and "&" or "?") .. "embed"
	end
	return base .. "/view?embed"
end

----------------------------------------------------------------------
-- Templates HTML
----------------------------------------------------------------------

local CSS_BASE = [==[
html,body{margin:0;padding:0;height:100%;width:100%;background:#000;overflow:hidden;
font-family:'Segoe UI',Tahoma,sans-serif;color:#e6e6e6;}
*{box-sizing:border-box;}
]==]

-- Echappement pour insertion dans un attribut / du texte HTML.
function MediaBoard.HTMLSafe(str)
	str = tostring(str or "")
	str = string.gsub(str, "&", "&amp;")
	str = string.gsub(str, "<", "&lt;")
	str = string.gsub(str, ">", "&gt;")
	str = string.gsub(str, '"', "&quot;")
	str = string.gsub(str, "'", "&#39;")
	return str
end

function MediaBoard.IdleHTML(label)
	label = MediaBoard.HTMLSafe(label or "MEDIA BOARD")
	return [==[<html><head><meta charset="utf-8"><style>]==] .. CSS_BASE .. [==[
.wrap{height:100%;display:flex;flex-direction:column;align-items:center;justify-content:center;
background:radial-gradient(ellipse at center,#15181f 0%,#05070a 100%);}
h1{font-size:5vw;letter-spacing:.35em;margin:0 0 2vh 0;font-weight:300;
text-shadow:0 0 30px rgba(120,180,255,.45);}
p{font-size:2.2vw;color:#7d8798;margin:0;letter-spacing:.12em;}
.bar{margin-top:4vh;width:38%;height:2px;background:linear-gradient(90deg,transparent,#3d7fff,transparent);}
</style></head><body><div class="wrap">
<h1>]==] .. label .. [==[</h1><p>Regardez l'ecran et appuyez sur E pour configurer</p>
<div class="bar"></div></div></body></html>]==]
end

function MediaBoard.ImageHTML(url)
	url = MediaBoard.HTMLSafe(url)
	return [==[<html><head><meta charset="utf-8"><style>]==] .. CSS_BASE .. [==[
img{position:absolute;top:0;left:0;width:100%;height:100%;object-fit:contain;}
</style></head><body><img src="]==] .. url .. [==[" referrerpolicy="no-referrer"></body></html>]==]
end

function MediaBoard.VideoHTML(url, start, loop)
	url   = MediaBoard.HTMLSafe(url)
	start = math.max(0, tonumber(start) or 0)
	return [==[<html><head><meta charset="utf-8"><style>]==] .. CSS_BASE .. [==[
video{position:absolute;top:0;left:0;width:100%;height:100%;object-fit:contain;background:#000;}
</style></head><body>
<video id="v" src="]==] .. url .. [==[" autoplay muted playsinline ]==] .. (loop and "loop" or "") .. [==[></video>
<script>
var v = document.getElementById('v');
v.addEventListener('loadedmetadata', function(){
	try { if (]==] .. string.format("%.2f", start) .. [==[ > 1 && isFinite(v.duration)) v.currentTime = ]==] .. string.format("%.2f", start) .. [==[; } catch(e){}
	try { v.play(); } catch(e){}
});
</script></body></html>]==]
end

function MediaBoard.FrameHTML(url)
	url = MediaBoard.HTMLSafe(url)
	return [==[<html><head><meta charset="utf-8"><style>]==] .. CSS_BASE .. [==[
iframe{position:absolute;top:0;left:0;width:100%;height:100%;border:0;}
</style></head><body><iframe src="]==] .. url .. [==[" allow="autoplay; fullscreen"></iframe></body></html>]==]
end

----------------------------------------------------------------------
-- Permissions
----------------------------------------------------------------------

function MediaBoard.CanEdit(ply, ent)
	if not IsValid(ply) or not IsValid(ent) then return false end
	if ent:GetClass() ~= "sent_mediaboard" then return false end

	if ply:IsAdmin() then return true end
	if ent.GetPublicEdit and ent:GetPublicEdit() then return true end

	if ent.CPPIGetOwner then
		local owner = ent:CPPIGetOwner()
		if owner == ply then return true end
	end
	if ent.GetBoardOwner and ent:GetBoardOwner() == ply then return true end

	return false
end

