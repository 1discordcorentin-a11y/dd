-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_voix.lua












KvnBalance = KvnBalance or {}
local K = KvnBalance



local VOLUME_VOIX, VOLUME_SFX, VOLUME_SFX_SOUS_VOIX = 1.0, 0.5, 0.18
local canalEnCours = nil



local canalIci = nil
local sfxActifs = setmetatable({}, { __mode = "k" })

local function voixEnCours()
	return IsValid(canalEnCours) and canalEnCours:GetState() == GMOD_CHANNEL_PLAYING
end

local function joue(c) return IsValid(c) and c:GetState() == GMOD_CHANNEL_PLAYING end


local function taireIci()
	local c = canalIci
	canalIci = nil
	if not IsValid(c) then return end
	for i = 1, 4 do
		timer.Simple(i * 0.02, function() if IsValid(c) then c:SetVolume(VOLUME_VOIX * (1 - i / 4)) end end)
	end
	timer.Simple(0.1, function() if IsValid(c) then c:Stop() end end)
end

local function baisserSfx()
	for c in pairs(sfxActifs) do
		if IsValid(c) then c:SetVolume(VOLUME_SFX_SOUS_VOIX) else sfxActifs[c] = nil end
	end
end
local jeton = 0

local function chemin(canal, id) return "sound/kvn_balance/" .. (canal or "voix") .. "/" .. id .. ".mp3" end


local function dureeEstimee(texte) return math.max(1200, math.floor(#(texte or "") / 14 * 1000)) end

function K.Taire()
	jeton = jeton + 1
	if IsValid(canalEnCours) then
		local c = canalEnCours
		canalEnCours = nil

		for i = 1, 4 do
			timer.Simple(i * 0.02, function() if IsValid(c) then c:SetVolume(VOLUME_VOIX * (1 - i / 4)) end end)
		end
		timer.Simple(0.1, function() if IsValid(c) then c:Stop() end end)
	end
end

function K.Parle(r, auDebut)
	if not (r and r.id) then return end
	K.Taire()
	taireIci()
	local mon = jeton
	local canal = r.canal or "voix"
	local f = chemin(canal, r.id)
	if not file.Exists(f, "GAME") and canal ~= "voix" then f = chemin("voix", r.id) end
	if not file.Exists(f, "GAME") then
		if auDebut then auDebut(dureeEstimee(r.texte)) end
		return
	end
	sound.PlayFile(f, "noplay", function(c)
		if mon ~= jeton then if IsValid(c) then c:Stop() end return end
		if not IsValid(c) then
			if auDebut then auDebut(dureeEstimee(r.texte)) end
			return
		end
		canalEnCours = c
		c:SetVolume(VOLUME_VOIX)
		c:Play()
		baisserSfx()
		if auDebut then auDebut(math.floor(c:GetLength() * 1000)) end
	end)
end


function K.ParleIci(id, pos)
	local f = chemin("voix", id)
	if not file.Exists(f, "GAME") then return end
	if voixEnCours() or joue(canalIci) then return end
	sound.PlayFile(f, "3d noplay", function(c)
		if not IsValid(c) then return end

		if voixEnCours() or joue(canalIci) or (K.Page and K.Page.Ouvert and K.Page.Ouvert()) then c:Stop() return end
		canalIci = c
		c:SetPos(pos)
		c:Set3DFadeDistance(200, 900)
		c:SetVolume(VOLUME_VOIX)
		c:Play()
	end)
end




local REPLIS = {
	page = { fer = "cible", jeu = "garrysmod/ui_return.wav" },
	choix_clic = { fer = "clic", jeu = "garrysmod/ui_click.wav" },
	survol = { jeu = "garrysmod/ui_hover.wav" },
	dossier_glisse = { jeu = "physics/cardboard/cardboard_box_impact_soft2.wav" },
	dossier_repris = { jeu = "physics/cardboard/cardboard_box_impact_soft5.wav" },
	dossier_ferme = { jeu = "physics/cardboard/cardboard_box_impact_hard1.wav" },
	tampon = { jeu = "physics/wood/wood_box_impact_soft3.wav" },
	tampon_prime = { jeu = "physics/wood/wood_box_impact_soft2.wav" },
	gps_allume = { fer = "ping", jeu = "buttons/blip1.wav" },
	etape_ok = { fer = "ping", jeu = "buttons/blip1.wav" },
	flics_alerte = { pol = "braquage", jeu = "ambient/alarms/klaxon1.wav" },
	kaching = { fer = "caisse", jeu = "buttons/bell1.wav" },
	compteur = { jeu = "buttons/lightswitch2.wav" },
	pieces = { jeu = "ambient/levels/labs/coinslot1.wav" },
	echec = { fer = "echec", jeu = "buttons/button10.wav" },
	telephone_vibre = { jeu = "buttons/blip2.wav" },
	telephone_sonne = { jeu = "buttons/blip2.wav" },
	radio_bips = { pol = "info", jeu = "buttons/combine_button1.wav" },
	pote_rejoint = { pol = "info", jeu = "buttons/button17.wav" },
	equipe_complete = { jeu = "buttons/button14.wav" },
	transformation = { jeu = "buttons/button14.wav" },
	repere_pose = { jeu = "buttons/blip1.wav" },
	invite = { fer = "bip", jeu = "buttons/blip1.wav" },
	achat = { fer = "ouvert", jeu = "buttons/button14.wav" },
}

local ALIAS = { autre = "dossier_repris", choix = "choix_clic", depart = "dossier_ferme", etape = "etape_ok",
	alerte = "flics_alerte", reussite = "kaching", rejoint = "pote_rejoint" }

local existe = {}
local derniers = {}

function K.Sons(nom)
	nom = ALIAS[nom] or nom
	if type(nom) ~= "string" or nom == "" then return end

	if derniers[nom] == FrameNumber() then return end
	derniers[nom] = FrameNumber()
	local f = "kvn_balance/sfx/" .. nom .. ".wav"
	if existe[f] == nil then existe[f] = file.Exists("sound/" .. f, "GAME") end
	if existe[f] then
		sound.PlayFile("sound/" .. f, "noblock", function(c)
			if not IsValid(c) then return end
			c:SetVolume(voixEnCours() and VOLUME_SFX_SOUS_VOIX or VOLUME_SFX)
			c:Play()
			sfxActifs[c] = true
		end)
		return
	end
	local r = REPLIS[nom]
	if not r then return end
	local F, H = KvnFerrailleur, KvnPolice and KvnPolice.Hud
	if r.fer and F and F.Sons and isfunction(F.Sons.Jouer) and pcall(F.Sons.Jouer, r.fer) then return end
	if r.pol and H and isfunction(H.Son) and pcall(H.Son, r.pol) then return end
	if r.jeu then surface.PlaySound(r.jeu) end
end







local APPROCHE, PLANTE, MARGE = 320, 200, 60
local dernierAppel, dedans, pres, planteDit = 0, false, nil, false

timer.Create("KvnBalance_Ruelle", 1, 0, function()
	local moi = LocalPlayer()
	if not IsValid(moi) or not moi:Alive() or moi:InVehicle() or not system.HasFocus() then pres = nil return end
	local pnj
	for _, e in ipairs(ents.FindByClass("kvn_balance_pnj")) do pnj = e break end
	if not IsValid(pnj) then return end
	local d = moi:GetPos():Distance(pnj:GetPos())
	if (K.Page and K.Page.Ouvert and K.Page.Ouvert()) or not (K.Mission and K.Mission.aucune) then

		dedans, pres, planteDit = d < APPROCHE + MARGE, nil, d < PLANTE + MARGE
		return
	end
	local VX = K.Voix
	if not VX then return end
	local bouche = pnj:GetPos() + Vector(0, 0, 64)
	if d < APPROCHE then
		if not dedans and CurTime() - dernierAppel > 60 then
			dernierAppel = CurTime()
			local id = VX.Tirer("approche")
			if id then K.ParleIci(id, bouche) end
		end
		dedans = true
	elseif d > APPROCHE + MARGE then
		dedans = false
	end
	if d < PLANTE then
		pres = pres or CurTime()
		if not planteDit and CurTime() - pres > 30 then
			planteDit = true
			local id = VX.Tirer("plante")
			if id then K.ParleIci(id, bouche) end
		end
	elseif d > PLANTE + MARGE then
		pres, planteDit = nil, false
	end
end)

