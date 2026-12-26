-- oink.industries
-- lua source: addons/lbdh_config/lua/lbdh_freeze/cl_freeze.lua
-- Enregistreur de freezes LBDH -- partie client.
--
-- Une image figee cote client vient le plus souvent du MOTEUR : premier
-- affichage d'un modele ou d'une texture (arme ARC9 et ses accessoires, char,
-- playermodel d'un job), chargement synchrone depuis le disque. Le Lua ne peut
-- pas chronometrer le moteur, mais il sait :
--   * chronometrer ClientsideModel / Material / CreateFont (chargements lances
--     par le Lua lui-meme) ;
--   * reperer les modeles vus pour la PREMIERE fois juste avant le freeze
--     (entites creees ou entrees dans le champ, playermodels) ;
--   * chronometrer hooks, timers et messages net comme cote serveur.
-- Chaque freeze est envoye au serveur (journal commun, compare a l'etat du
-- serveur au meme instant) et, pour le staff, ecrit dans data/lbdh_freeze/.

if not CLIENT then return end

local F = LBDHFreeze
local S = F.S

local ARM_DELAY    = 45    -- s apres l'arrivee en jeu : on ignore le chargement
local SEND_EVERY   = 10    -- s entre deux envois au serveur
local MAX_PENDING  = 6
local DIR          = "lbdh_freeze"

-- Chargement VOLONTAIRE pendant l'ecran de mort ou le TAB (lbdh_perf_prechargement
-- pose S.volontaireA a la fin de chaque chargement) : ce n'est pas un gel subi, on
-- ne l'envoie pas (il gonflerait le bilan et pourrait evincer un vrai gel de la file)
-- et on ne le compte pas dans le profil FPS.
local function Volontaire(dt, now)
	return S.volontaireA ~= nil and now - S.volontaireA <= dt + 0.05
end

S.maxGap     = 5       -- au-dela : fenetre reduite ou chargement, pas un freeze
S.pending    = S.pending or {}
S.seenModels = S.seenModels or {}
S.newEnts    = S.newEnts or {}
S.ema        = S.ema or 0.016
S.prof       = S.prof or { frames = 0, time = 0 }

local PROFILE_EVERY = 300   -- s entre deux profils de consommation envoyes au serveur
local PROFILE_MIN   = 600   -- images mesurees au minimum pour qu'un profil ait un sens

-- Evenements de rendu et d'entree detailles d'office (un abonne par ligne dans le
-- bilan). HUDShouldDraw n'y est pas : appele par element de HUD, des centaines
-- de fois par image, pour un cout toujours infime ; son total reste visible.
F.DRILL_ALWAYS_CL = {
	"HUDPaint", "HUDPaintBackground", "PreDrawHUD", "PostDrawHUD", "DrawOverlay",
	"Think", "Tick", "CalcView", "CreateMove", "InputMouseApply", "AdjustMouseSensitivity",
	"StartCommand", "SetupMove", "Move", "FinishMove",
	"PreRender", "PostRender", "RenderScene", "NeedsDepthPass", "RenderScreenspaceEffects",
	"PreDrawOpaqueRenderables", "PostDrawOpaqueRenderables",
	"PreDrawTranslucentRenderables", "PostDrawTranslucentRenderables", "PostDrawEffects",
	"PreDrawHalos", "PrePlayerDraw", "PostPlayerDraw", "PreDrawViewModel", "PostDrawViewModel",
	"CalcMainActivity", "UpdateAnimation", "EntityEmitSound",
}

--------------------------------------------------------------------------------
-- Armement : pas pendant le chargement, ni fenetre en arriere-plan, ni menu Echap
--------------------------------------------------------------------------------

local function arm()
	S.armAt = SysTime() + ARM_DELAY
end

-- Rechargement a chaud : InitPostEntity ne repassera pas.
if IsValid(LocalPlayer()) then arm() end
hook.Add("InitPostEntity", "lbdh_freeze.arm", arm)

-- Alt-tab et menu Echap figent ou ralentissent l'image sans que ce soit un bug.
-- S.focusAt est tenu a jour a CHAQUE frame (AfterFrame) : le mettre a jour ici
-- seulement, au moment d'un freeze, ferait passer le premier freeze pour un
-- retour d'alt-tab.
function F.Ready(now)
	return system.HasFocus() and S.focusAt ~= nil and now - S.focusAt >= 2
		and not gui.IsGameUIVisible()
end

--------------------------------------------------------------------------------
-- Premiers affichages de modeles
--------------------------------------------------------------------------------

-- Pendant le chargement on remplit seulement l'ensemble des modeles connus ;
-- une fois arme, un modele jamais vu est signale dans le contexte.
local function checkModel(mdl, ply)
	if not isstring(mdl) or mdl == "" or S.seenModels[mdl] then return end

	S.seenModels[mdl] = true

	if SysTime() >= S.armAt then
		local who = IsValid(ply) and ("(joueur " .. ply:Nick() .. ") ") or ""
		F.Mark("nouveau modele " .. who .. mdl)
	end
end

function F.OnCreated(ent)
	local q = S.newEnts
	if #q < 256 then q[#q + 1] = ent end
end

-- Une entite qui entre dans le champ (PVS) est souvent affichee pour la premiere
-- fois : c'est la que son modele et ses textures se chargent.
hook.Add("NotifyShouldTransmit", "lbdh_freeze.pvs", function(ent, should)
	if not should or not S.on then return end

	S.created["(entrees dans le champ)"] = (S.created["(entrees dans le champ)"] or 0) + 1
	S.createdN = S.createdN + 1

	local q = S.newEnts
	if #q < 256 then q[#q + 1] = ent end
end)

-- Le modele d'une entite n'est connu qu'apres sa creation : on regarde a la
-- frame suivante.
function F.AfterFrame(dt)
	if dt and dt < 0.1 then S.ema = S.ema * 0.95 + dt * 0.05 end
	S.threshold = math.max(0.1, S.ema * 4)

	if system.HasFocus() then
		S.focusAt = S.focusAt or SysTime()

		-- FPS du profil : seulement en jeu, fenetre au premier plan, hors Echap
		-- (alt-tab bride l'image a ~20 fps, ce ne serait pas une mesure du jeu).
		if dt and S.on and SysTime() >= S.armAt and not gui.IsGameUIVisible() and not Volontaire(dt, SysTime()) then
			local pf = S.prof
			pf.frames = pf.frames + 1
			pf.time = pf.time + dt
		end
	else
		S.focusAt = nil
	end

	local q = S.newEnts
	if not q[1] then return end
	S.newEnts = {}

	for i = 1, #q do
		local ent = q[i]
		if IsValid(ent) then checkModel(ent:GetModel()) end
	end
end

-- Changement de job = nouveau playermodel, charge au premier affichage.
timer.Create("lbdh_freeze.playermodels", 1, 0, function()
	if not S.on then return end

	local ok, err = pcall(function()
		for _, ply in player.Iterator() do
			checkModel(ply:GetModel(), ply)
		end
	end)

	if not ok then F.Fail("playermodels", err) end
end)

-- Chargements declenches par le Lua : chronometres directement.
F.WrapFunction(_G,      "ClientsideModel",   "asset", "ClientsideModel")
F.WrapFunction(_G,      "ClientsideRagdoll", "asset", "ClientsideRagdoll")
F.WrapFunction(_G,      "Material",          "asset", "Material")
F.WrapFunction(_G,      "CreateMaterial",    "asset", "CreateMaterial")
F.WrapFunction(surface, "CreateFont",        "asset", "surface.CreateFont")
F.WrapFunction(surface, "GetTextureID",      "asset", "surface.GetTextureID")
F.WrapFunction(util,    "PrecacheModel",     "asset", "util.PrecacheModel")
F.WrapFunction(util,    "PrecacheSound",     "asset", "util.PrecacheSound")

-- Effets Lua : le contexte ne disait que "class CLuaEffect x168". Le moteur
-- appelle effects.Create(nom) pour chaque effet Lua cree (ceux du client comme
-- ceux envoyes par le serveur) : on les compte par nom, dans le meme contexte.
-- Seuls les effets Lua reels sont comptes (effects.Create rend nil sinon).
-- Cout : un test, une lecture de table et deux additions par effet, sans
-- allocation (comme le comptage des entites creees, qui voit deja chaque
-- CLuaEffect). Les noms ne sont lus que pour le contexte d'un freeze.
if not S.installed.effectsCreate and istable(effects) and isfunction(effects.Create) then
	S.installed.effectsCreate = true

	local origCreate = effects.Create
	local keys = {}

	local function countEffect(name, ret, ...)
		if ret ~= nil and isstring(name) then
			local key = keys[name]
			if not key then
				key = "effet " .. string.lower(name)
				keys[name] = key
			end

			S.created[key] = (S.created[key] or 0) + 1
			S.createdN = S.createdN + 1
		end

		return ret, ...
	end

	effects.Create = function(name, ...)
		if not S.on then return origCreate(name, ...) end
		return countEffect(name, origCreate(name, ...))
	end
end

--------------------------------------------------------------------------------
-- Freeze client
--------------------------------------------------------------------------------

function F.OnHitch(dt, items, gc, now)
	if Volontaire(dt, now) then
		S.volontaires = (S.volontaires or 0) + 1
		return
	end

	local sorted = F.SortedItems(items)
	local parts = {}

	for i = 1, math.min(5, #sorted) do
		local it = sorted[i]
		parts[#parts + 1] = string.format("%s %s %.0f ms", it[1], it[2], it[3] * 1000)
	end

	if not sorted[1] then
		parts[#parts + 1] = "aucun Lua > 4 ms (moteur : chargement de modele, texture ou son probable)"
	end

	if gc < -4096 then
		parts[#parts + 1] = string.format("GC %d Mo", math.floor(-gc / 1024))
	end

	local marks = F.MarksSince(now - dt - 0.5)
	if marks ~= "" then parts[#parts + 1] = "contexte : " .. marks end

	local lp = LocalPlayer()
	local rec = {
		ct     = CurTime(),
		ms     = math.min(math.floor(dt * 1000), 16383),
		fps    = math.min(math.floor(1 / math.max(S.ema, 0.001)), 1023),
		ping   = IsValid(lp) and math.Clamp(lp:Ping(), 0, 2047) or 0,
		detail = table.concat(parts, " | "),
	}

	local pending = S.pending
	if #pending < MAX_PENDING then pending[#pending + 1] = rec end

	-- Copie locale pour le staff seulement : pas de fichier chez tous les joueurs.
	if IsValid(lp) and lp:IsAdmin() then
		if not file.IsDir(DIR, "DATA") then file.CreateDir(DIR) end
		file.Append(DIR .. "/cl_" .. os.date("%Y-%m-%d") .. ".txt", string.format("[%s] freeze %d ms | %d fps | ping %d | %s\n",
			os.date("%H:%M:%S"), rec.ms, rec.fps, rec.ping, rec.detail))
	end
end

function F.SendPending()
	local pending = S.pending
	if not pending[1] or not S.on then return end
	S.pending = {}

	net.Start("lbdh_freeze_report")
	net.WriteUInt(#pending, 3)

	for _, r in ipairs(pending) do
		net.WriteFloat(r.ct)
		net.WriteUInt(r.ms, 14)
		net.WriteUInt(r.fps, 10)
		net.WriteUInt(r.ping, 11)
		net.WriteString(string.sub(r.detail, 1, 380))
	end

	net.SendToServer()
end

--------------------------------------------------------------------------------
-- Profil de consommation (toutes les 5 min)
--------------------------------------------------------------------------------

-- `list` : { { libelle, total en s } } -> centiemes de ms par image.
local function writeTop(list, frames)
	net.WriteUInt(#list, 5)

	for _, it in ipairs(list) do
		net.WriteString(string.sub(it[1], 1, 90))
		net.WriteUInt(math.Clamp(math.floor(it[2] * 1000 / frames * 100 + 0.5), 0, 65535), 16)
	end
end

function F.SendProfile()
	local pf, acc = S.prof, S.acc

	-- Remis a zero dans tous les cas : un profil couvre les 5 dernieres minutes.
	S.prof = { frames = 0, time = 0 }
	F.ResetAcc()

	if not S.on or pf.frames < PROFILE_MIN or acc.frames < PROFILE_MIN then return end
	if util.NetworkStringToID("lbdh_freeze_profil") == 0 then return end

	local fps = math.Clamp(math.floor(pf.frames / math.max(pf.time, 0.001) + 0.5), 0, 1023)
	local events = F.TopAcc(acc.hook, 8)
	local sources = F.TopSources(16, acc)

	net.Start("lbdh_freeze_profil")
	net.WriteUInt(fps, 10)

	-- Nombre d'evenements sur 4 bits, de sources sur 5 (cf. ReadClientProfile).
	net.WriteUInt(#events, 4)
	for _, it in ipairs(events) do
		net.WriteString(string.sub(tostring(it[1]), 1, 90))
		net.WriteUInt(math.Clamp(math.floor(it[2] * 1000 / acc.frames * 100 + 0.5), 0, 65535), 16)
	end

	writeTop(sources, acc.frames)

	-- 23/12 : resolution et rendu multicoeur, pour relier les FPS d'un joueur a ses
	-- reglages. A la fin du message : un serveur plus ancien les ignore.
	local mc, mq = GetConVar("gmod_mcore_test"), GetConVar("mat_queue_mode")
	net.WriteUInt(math.Clamp(ScrW(), 0, 8191), 13)
	net.WriteUInt(math.Clamp(ScrH(), 0, 8191), 13)
	net.WriteBool(mc ~= nil and mc:GetBool())
	net.WriteInt(math.Clamp(mq and mq:GetInt() or -1, -3, 3), 3)
	net.SendToServer()
end

local function guarded(name, fn)
	return function()
		local ok, err = pcall(fn)
		if not ok then F.Fail(name, err) end
	end
end

local function drillRender()
	F.DrillAlways(F.DRILL_ALWAYS_CL)
end

timer.Create("lbdh_freeze.send", SEND_EVERY, 0, guarded("SendPending", F.SendPending))
timer.Create("lbdh_freeze.rescan", 30, 0, guarded("rescan", function()
	F.WrapNetReceivers()
	drillRender()
end))
timer.Simple(0, guarded("demarrage", function()
	F.WrapNetReceivers()
	drillRender()
end))

-- Decale d'un joueur a l'autre : 60 profils ne doivent pas arriver dans la meme seconde.
timer.Simple(math.random(30, 120), function()
	timer.Create("lbdh_freeze.profil", PROFILE_EVERY, 0, guarded("SendProfile", F.SendProfile))
end)

