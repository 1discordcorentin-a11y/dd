-- oink.industries
-- lua source: addons/lbdh_gred_patch/lua/autorun/client/lbdh_feu_char_hud.lua
-- Alerte "char en feu" pour l'equipage : flammes a l'ecran, decompte, sirene, puis brulure.
--
-- Le serveur (../server/lbdh_feu_char.lua) pose sur le vehicule l'heure de depart du feu
-- (NW2Float "lbdh_feu_t0", 0 = pas de feu) et brule les occupants apres DELAI secondes.
-- Ici, 100 % local : chaque occupant voit et entend l'alerte, personne d'autre.
--
-- Visuel C et sons 3 choisis sur les ebauches du 21/09 (CHARS-INCENDIE-EBAUCHES.html) :
--   0-10 s : flammes HL2 (sprites/flamelet1-5, additives) en bas de l'ecran, qui montent,
--            "LE CHAR BRULE / EVACUEZ" + gros chiffre ; sirene ambient/alarms/siren.wav
--            (boucle native), plus aigue dans les 3 dernieres secondes.
--   10 s + : "VOUS BRULEZ", ecran rougi (DrawColorModify), flash + secousse a chaque PV perdu,
--            vision qui se resserre avec la vie ; cris, toux, coeur qui accelere.
--   Sortie : l'alerte s'efface en 0,6 s et tout se tait ; feu eteint a bord : "FEU ETEINT".
--
-- Tout le contenu (sons, sprites, degrades) vient de HL2 / GMod : rien a telecharger.
-- Le moteur melange l'alpha en espace lineaire : sur une scene claire, un voile colore rend
-- comme sur les ebauches (alpha direct) ; un voile NOIR assombrit moins -> VoileSombre.

if SERVER then return end

LBDH_FeuCharHUD = LBDH_FeuCharHUD or {}
local H = LBDH_FeuCharHUD

local DELAI = 10 -- meme valeur que LBDH_FeuChar.Delai cote serveur

local SetDrawColor, SetMaterial, DrawRect, DrawTexturedRect =
	surface.SetDrawColor, surface.SetMaterial, surface.DrawRect, surface.DrawTexturedRect
local SimpleText = draw.SimpleText
local sin, floor, abs, min, max = math.sin, math.floor, math.abs, math.min, math.max
local function clamp(x, a, b) return max(a, min(b, x)) end
local function lerp(a, b, k) return a + (b - a) * k end

local FLAMMES = {}
for i = 1, 5 do FLAMMES[i] = Material("sprites/flamelet" .. i) end
local GRAD_HAUT = Material("gui/gradient_down") -- opaque en haut
local GRAD_BAS  = Material("gui/gradient_up")   -- opaque en bas
local GRAD_G    = Material("vgui/gradient-l")   -- opaque a gauche
local GRAD_D    = Material("vgui/gradient-r")   -- opaque a droite

-- Bruit deterministe, identique aux ebauches (images reproductibles).
local function flick(t, s)
	return 0.5 + 0.25 * sin(t * 11.3 + s * 1.7) + 0.15 * sin(t * 23.1 + s * 4.3) + 0.1 * sin(t * 37.7 + s * 2.1)
end
local function hash(n)
	local x = sin(n * 127.1) * 43758.5453
	return x - floor(x)
end

-- Opacite (0-1 voulue a l'oeil) -> alpha moteur.
local function VoileSombre(v) return 255 * (1 - (1 - clamp(v, 0, 1)) ^ 2.2) end
local function Voile(v) return 255 * clamp(v, 0, 1) end

-- ---------------------------------------------------------------- polices
-- size = hauteur de ligne : maquette (px) x 1,207 pour Tahoma.
local POLICES = {
	titre   = 92,  sous  = 44, chiffre = 150, brule = 104,
	sortez  = 46,  aide  = 22, touche  = 30,  eteint = 60,
}
local function CreerPolices()
	local k = ScrH() / 1080
	for nom, px in pairs(POLICES) do
		surface.CreateFont("lbdh_feu_" .. nom, {
			font = "Tahoma", size = math.Round(px * 1.207 * k), weight = 700, antialias = true, extended = true,
		})
	end
end
CreerPolices()
hook.Add("OnScreenSizeChanged", "lbdh_feu_char", CreerPolices)

-- ---------------------------------------------------------------- sons
local SONS = {
	allumage = "ambient/fire/gascan_ignite1.wav",
	sirene   = "ambient/alarms/siren.wav",
	feu      = "ambient/fire/fire_med_loop1.wav",
	grosFeu  = "ambient/fire/fire_big_loop1.wav",
	coeur    = "player/heartbeat1.wav",
	souffle  = "player/breathe1.wav",
}
local CRIS = {
	"player/pl_burnpain1.wav", "player/pl_burnpain2.wav", "player/pl_burnpain3.wav",
	"ambient/voices/cough1.wav", "ambient/voices/cough3.wav",
}

H.boucles = H.boucles or {}

local function Boucle(nom, fichier, vol, pitch)
	local ply = LocalPlayer()
	if H.boucles[nom] then H.boucles[nom]:Stop() end
	local s = CreateSound(ply, fichier)
	s:SetSoundLevel(0) -- non spatialise
	s:PlayEx(vol, pitch or 100)
	H.boucles[nom] = s
	return s
end

local function CouperBoucle(nom, fondu)
	local s = H.boucles[nom]
	if not s then return end
	if fondu and fondu > 0 then s:FadeOut(fondu) else s:Stop() end
	H.boucles[nom] = nil
end

local function ToutCouper(fondu)
	for nom in pairs(H.boucles) do CouperBoucle(nom, fondu) end
end

local function Jouer(fichier, vol)
	LocalPlayer():EmitSound(fichier, 0, 100, vol or 1)
end

-- ---------------------------------------------------------------- etat
-- H.t0      : depart du feu vu par ce client (0 = pas d'alerte en cours)
-- H.veh     : vehicule en feu
-- H.finR    : RealTime() de l'arret (fondu), H.tFin : t fige a l'arret
-- H.eteintR : RealTime() ou le feu s'est eteint a bord (message)
H.t0 = H.t0 or 0

local function Demarrer(v, t0)
	local t = CurTime() - t0
	H.t0, H.veh, H.finR, H.eteintR = t0, v, nil, nil
	H.char = v:GetNW2Bool("lbdh_feu_char", true)
	H.brule, H.aigu = false, false
	H.flash, H.dernierPV, H.prochCri = -1, LocalPlayer():Health(), 0
	ToutCouper(0.1)
	if t < 1 then Jouer(SONS.allumage, 0.9) end
	Boucle("feu", SONS.feu, 0.35)
	timer.Simple(t < 1 and 0.3 or 0, function()
		if H.t0 == t0 and not H.finR then Boucle("sirene", SONS.sirene, 0.5) end
	end)
end

local function Arreter(raison)
	H.tFin = CurTime() - H.t0
	H.finR = RealTime()
	H.t0 = 0
	if raison == "mort" then
		ToutCouper(0)
		H.finR = RealTime() - 1 -- pas de fondu
		return
	end
	ToutCouper(0.4)
	if raison == "eteint" then
		H.eteintR = RealTime()
	elseif H.brule then
		local s = Boucle("souffle", SONS.souffle, 0.35)
		timer.Simple(2.5, function() if H.boucles.souffle == s then CouperBoucle("souffle", 1) end end)
	end
end

local function Etat()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local v = NULL
	if ply:Alive() and ply:InVehicle() and ply.GetSimfphys then v = ply:GetSimfphys() end
	local t0 = IsValid(v) and v:GetNW2Float("lbdh_feu_t0", 0) or 0

	if t0 <= 0 then
		if H.t0 ~= 0 then
			Arreter((not ply:Alive() and "mort") or (IsValid(v) and v == H.veh and "eteint") or "sorti")
		end
		return
	end

	if H.t0 ~= t0 or H.veh ~= v then Demarrer(v, t0) end
	local t = CurTime() - t0

	if t >= DELAI - 3 and not H.aigu and H.boucles.sirene then
		H.boucles.sirene:ChangePitch(112, 0.3)
		H.aigu = true
	end

	if t >= DELAI and not H.brule then
		H.brule = true
		CouperBoucle("feu", 0.3)
		Boucle("grosFeu", SONS.grosFeu, 0.55)
		Boucle("coeur", SONS.coeur, 0.7)
		if H.boucles.sirene then H.boucles.sirene:ChangeVolume(0.35, 0.5) end
	end

	local pv = ply:Health()
	if H.brule then
		if pv < (H.dernierPV or pv) then
			H.flash = CurTime()
			util.ScreenShake(ply:GetPos(), 3, 25, 0.2, 64)
		end
		if CurTime() >= H.prochCri then
			Jouer(CRIS[math.random(pv > 60 and 5 or 3)], 0.8) -- toux seulement au debut
			H.prochCri = CurTime() + 0.9 + math.random() * 0.7
		end
		local frac = clamp(pv / max(ply:GetMaxHealth(), 1), 0, 1)
		if H.boucles.coeur then H.boucles.coeur:ChangePitch(lerp(145, 100, frac), 0.2) end
	end
	H.dernierPV = pv
end
timer.Create("lbdh_feu_char_hud", 0.1, 0, Etat)

-- ---------------------------------------------------------------- dessin
local function Bords(r, g, b, a, prof, W, Hh)
	if a <= 0 then return end
	SetDrawColor(r, g, b, a)
	SetMaterial(GRAD_HAUT) DrawTexturedRect(0, 0, W, prof)
	SetMaterial(GRAD_BAS)  DrawTexturedRect(0, Hh - prof, W, prof)
	SetMaterial(GRAD_G)    DrawTexturedRect(0, 0, prof, Hh)
	SetMaterial(GRAD_D)    DrawTexturedRect(W - prof, 0, prof, Hh)
end

local function Bas(r, g, b, a, prof, W, Hh)
	if a <= 0 then return end
	SetDrawColor(r, g, b, a)
	SetMaterial(GRAD_BAS) DrawTexturedRect(0, Hh - prof, W, prof)
end

local NOIR, C_TOUCHE = Color(0, 0, 0), Color(255, 255, 255)
local function Texte(s, police, x, y, col, ombre, a)
	if ombre and ombre > 0 then
		NOIR.a = 190 * a
		SimpleText(s, police, x + ombre, y + ombre, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	col.a = 255 * a
	SimpleText(s, police, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function Touche(x, y, taille, lettre, a)
	SetDrawColor(0, 0, 0, 140 * a) DrawRect(x, y, taille, taille)
	SetDrawColor(255, 255, 255, 255 * a) surface.DrawOutlinedRect(x, y, taille, taille, 2)
	Texte(lettre, "lbdh_feu_touche", x + taille / 2, y + taille / 2, C_TOUCHE, 0, a)
end

local function AvecEchelle(cx, cy, e, fn)
	if e == 1 then return fn() end
	local m = Matrix()
	m:Translate(Vector(cx, cy, 0))
	m:Scale(Vector(e, e, 1))
	m:Translate(Vector(-cx, -cy, 0))
	render.PushFilterMag(TEXFILTER.ANISOTROPIC)
	render.PushFilterMin(TEXFILTER.ANISOTROPIC)
	cam.PushModelMatrix(m, true)
	fn()
	cam.PopModelMatrix()
	render.PopFilterMin()
	render.PopFilterMag()
end

local C_BLANC, C_ORANGE, C_ROUGE = Color(255, 255, 255), Color(255, 154, 60), Color(255, 90, 58)
local C_EVAC, C_AIDE, C_BRULE, C_VERT = Color(255, 255, 255), Color(255, 225, 190), Color(255, 100, 40), Color(150, 225, 140)

-- Lettre de la touche "utiliser" (sortie du vehicule), E par defaut.
local function ToucheSortie()
	local b = input.LookupBinding("+use")
	return b and string.upper(b) or "E"
end

function H.Dessiner(t, f, pvFrac)
	local W, Hh = ScrW(), ScrH()
	local k = Hh / 1080
	local cx = W / 2
	local phase2 = t >= DELAI
	local reste = max(0, DELAI - t)

	-- eclair d'allumage, flash rouge a chaque PV perdu, vision qui se resserre
	if t < 0.45 then SetDrawColor(255, 170, 70, Voile(0.38 * (1 - t / 0.45) * f)) DrawRect(0, 0, W, Hh) end
	local age = CurTime() - (H.flash or -1)
	if phase2 and age < 0.3 then SetDrawColor(200, 30, 10, Voile(0.26 * (1 - age / 0.3) * f)) DrawRect(0, 0, W, Hh) end
	if phase2 then Bords(0, 0, 0, VoileSombre((1 - pvFrac) * 0.85 * f), 420 * k, W, Hh) end

	local monte = clamp(t / DELAI, 0, 1)
	local force = phase2 and 1 or (0.45 + 0.4 * monte)
	Bords(255, 90, 15, Voile((0.18 + 0.2 * force) * (0.8 + 0.2 * flick(t, 9)) * f), 260 * k, W, Hh)
	Bas(255, 120, 30, Voile((0.25 + 0.25 * force) * f), 360 * k, W, Hh)

	-- flammes additives : dosees par la couleur (le materiau ignore l'alpha)
	local n = 34
	for i = 0, n - 1 do
		local u = (i + 0.5) / n
		local cote = abs(u - 0.5) * 2
		local base = (150 + 190 * force) * (0.75 + 0.5 * hash(i)) * (0.8 + 0.5 * cote)
		local s = base * (0.85 + 0.3 * flick(t * 1.3, i)) * k
		local x = u * W + sin(t * 1.7 + i) * 18 * k - s / 2
		local y = Hh - s * (0.62 + 0.18 * flick(t, i + 40))
		local v = clamp((0.55 + 0.45 * flick(t * 1.1, i + 11)) * f * (0.6 + 0.4 * force), 0, 1) * 255
		-- coin bas gauche (nom, vie) : flammes plus basses pour garder la vie lisible
		v = v * lerp(0.3, 1, clamp(((x + s / 2) / k - 380) / 180, 0, 1))
		SetMaterial(FLAMMES[i % 5 + 1])
		SetDrawColor(v, v, v, 255)
		DrawTexturedRect(x, y, s, s)
	end
	if phase2 then
		for i = 0, 11 do
			local gauche, j = i % 2 == 0, floor(i / 2)
			local s = 230 * (0.8 + 0.4 * flick(t * 1.2, i + 70)) * k
			local y = Hh - (260 + j * 150 + (t * 90 + j * 40) % 120) * k
			local x = gauche and (-60 * k + sin(t * 2 + i) * 20 * k) or (W - s + 60 * k + sin(t * 2 + i) * 20 * k)
			local v = clamp(0.5 * f * (0.6 + 0.4 * flick(t, i + 90)), 0, 1) * 255
			SetMaterial(FLAMMES[(i + 2) % 5 + 1])
			SetDrawColor(v, v, v, 255)
			DrawTexturedRect(x, y, s, s)
		end
	end

	-- textes
	local entree = clamp(t / 0.25, 0, 1)
	local a = entree * f
	local echelle = lerp(1.22, 1, 1 - (1 - entree) ^ 3)
	AvecEchelle(cx, 330 * k, echelle, function()
		if not phase2 then
			Texte(H.char and "LE CHAR BRÛLE" or "LE VÉHICULE BRÛLE", "lbdh_feu_titre", cx, 262 * k, C_BLANC, 5 * k, a)
			Texte("ÉVACUEZ", "lbdh_feu_sous", cx, 360 * k, C_EVAC, 4 * k, a)
			local frac = reste - floor(reste)
			local pop = 1 + 0.22 * clamp((frac - 0.75) / 0.25, 0, 1) ^ 2
			AvecEchelle(cx, 470 * k, pop, function()
				Texte(tostring(math.ceil(reste)), "lbdh_feu_chiffre", cx, 470 * k, reste < 3 and C_ROUGE or C_ORANGE, 6 * k, a)
			end)
			if H.char then
				Texte("Sortez, puis réparez-le à la clé pour éteindre le feu", "lbdh_feu_aide", cx, 574 * k, C_AIDE, 2 * k, a)
			end
		else
			local cl = 0.7 + 0.3 * flick(t * 2, 5)
			C_BRULE.g = lerp(70, 130, cl)
			Texte("VOUS BRÛLEZ", "lbdh_feu_brule", cx, 290 * k, C_BRULE, 6 * k, a)
			surface.SetFont("lbdh_feu_sortez")
			local lw = surface.GetTextSize("SORTEZ !")
			local tt = 48 * k
			local x0 = cx - (lw + 16 * k + tt) / 2
			Texte("SORTEZ !", "lbdh_feu_sortez", x0 + lw / 2, 400 * k, C_BLANC, 3 * k, a)
			Touche(x0 + lw + 16 * k, 400 * k - tt / 2, tt, ToucheSortie(), a)
		end
	end)
end

-- Sous le HUD normal (HUDPaintBackground) : la vie et la boussole restent lisibles par-dessus.
hook.Add("HUDPaintBackground", "lbdh_feu_char", function()
	local ply = LocalPlayer()
	-- feu eteint a bord
	if H.eteintR then
		local age = RealTime() - H.eteintR
		if age > 2.5 then H.eteintR = nil else
			local a = clamp(math.min(age / 0.2, (2.5 - age) / 0.5), 0, 1)
			local k = ScrH() / 1080
			Texte("FEU ÉTEINT", "lbdh_feu_eteint", ScrW() / 2, 300 * k, C_VERT, 4 * k, a)
		end
	end

	local t, f
	if H.t0 > 0 then
		t, f = CurTime() - H.t0, 1
	elseif H.finR then -- fondu de sortie
		f = 1 - (RealTime() - H.finR) / 0.6
		if f <= 0 then H.finR = nil return end
		t = H.tFin
	else
		return
	end
	local pvFrac = IsValid(ply) and clamp(ply:Health() / max(ply:GetMaxHealth(), 1), 0, 1) or 1
	H.Dessiner(t, f, pvFrac)
end)

-- ecran rougi pendant la brulure
local CM = {
	["$pp_colour_addr"] = 0.07, ["$pp_colour_addg"] = 0.01, ["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1.05, ["$pp_colour_colour"] = 0.8,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
hook.Add("RenderScreenspaceEffects", "lbdh_feu_char", function()
	if H.t0 <= 0 or CurTime() - H.t0 < DELAI then return end
	DrawColorModify(CM)
end)

