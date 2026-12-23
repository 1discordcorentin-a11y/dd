-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_sons.lua



















local TAUX = 22050
local PI = math.pi
local PI2 = PI * 2
local sin, cos, exp = math.sin, math.cos, math.exp


local cvBip = CreateClientConVar("kvn_pompiers_bip", "1", true, false, "Bip d'alerte des pompiers (1 = oui)", 0, 1)







local FICHIERS = {
	survol = { f = "garrysmod/ui_hover.wav", vol = 0.9, haut = 100, var = 3, ecart = 0.07 },
	clic = { f = "garrysmod/ui_click.wav", vol = 0.5, haut = 100, var = 2, ecart = 0.03 },
	ouvrir = { f = "garrysmod/ui_return.wav", vol = 0.9, haut = 106, var = 0, ecart = 0.15 },
	fermer = { f = "garrysmod/ui_return.wav", vol = 0.75, haut = 86, var = 0, ecart = 0.15 },
}




local RADIO = {
	[true] = { f = "npc/combine_soldier/vo/on2.wav", vol = 0.55, haut = 100, var = 4, ecart = 0.04 },
	[false] = { f = "npc/combine_soldier/vo/off1.wav", vol = 0.28, haut = 100, var = 4, ecart = 0.04 },
}


for _, def in pairs(FICHIERS) do util.PrecacheSound(def.f) end
util.PrecacheSound(RADIO[true].f)
util.PrecacheSound(RADIO[false].f)





local function enveloppe(t, duree, a, r)
	if t <= 0 or t >= duree then return 0 end
	local x, y = t / a, (duree - t) / r
	if y < x then x = y end
	if x >= 1 then return 1 end
	return 0.5 - 0.5 * cos(PI * x)
end





local BIP_F, BIP_DUREE, BIP_PAS, BIP_NB = 2500, 0.18, 0.36, 3
local function echantillonAlerte(i)
	local s = i / TAUX
	local n = math.floor(s / BIP_PAS)
	if n >= BIP_NB then return 0 end
	local t = s - n * BIP_PAS
	local e = enveloppe(t, BIP_DUREE, 0.004, 0.010)
	if e == 0 then return 0 end
	local x = PI2 * BIP_F * t
	return (sin(x) + 0.22 * sin(3 * x)) * 0.24 * e
end




local DECROIT = { 1, 1.6, 2.2, 2.6 }
local function note(s, debut, f, tau, harm, attaque)
	local t = s - debut
	if t < 0 or t > tau * 6 then return 0 end
	local v = 0
	for k = 1, #harm do
		v = v + harm[k] * sin(PI2 * f * k * t) * exp(-t * DECROIT[k] / tau)
	end
	if t < attaque then v = v * (0.5 - 0.5 * cos(PI * t / attaque)) end
	return v
end


local H_CLAIR = { 1, 0.28, 0.08 }
local function echantillonEteint(i)
	local s = i / TAUX
	local v = 0.7 * note(s, 0, 659.26, 0.10, H_CLAIR, 0.003) + note(s, 0.1, 987.77, 0.14, H_CLAIR, 0.003)
	return v * 0.17 * enveloppe(s, 0.55, 0.002, 0.05)
end



local H_GRAVE = { 1, 0.6, 0.3, 0.12 }
local function echantillonPerdu(i)
	local s = i / TAUX
	local v = note(s, 0, 196, 0.17, H_GRAVE, 0.006) + 0.8 * note(s, 0.16, 164.81, 0.2, H_GRAVE, 0.006)


	if s < 0.2 then
		local phase = 55 * s + 40 * 0.07 * (1 - exp(-s / 0.07))
		local montee = s < 0.004 and s / 0.004 or 1
		v = v + 0.9 * sin(PI2 * phase) * exp(-s / 0.03) * montee
	end
	return v * 0.2 * enveloppe(s, 0.6, 0.002, 0.06)
end




local H_HARPE = { 1, 0.38, 0.14, 0.05 }
local function echantillonPromotion(i)
	local s = i / TAUX
	local v = 0.8 * note(s, 0, 392, 0.3, H_HARPE, 0.004)
		+ 0.8 * note(s, 0.085, 493.88, 0.3, H_HARPE, 0.004)
		+ 0.85 * note(s, 0.17, 587.33, 0.34, H_HARPE, 0.004)
		+ 1.1 * note(s, 0.255, 783.99, 0.75, H_HARPE, 0.004)
		+ 0.6 * note(s, 0.255, 196, 0.8, H_HARPE, 0.004)
	return v * 0.11 * enveloppe(s, 1.5, 0.002, 0.2)
end


local H_COURT = { 1, 0.25 }
local function echantillonPrise(i)
	local s = i / TAUX
	local v = note(s, 0, 783.99, 0.05, H_COURT, 0.002) + 1.2 * note(s, 0.065, 1174.66, 0.07, H_COURT, 0.002)
	return v * 0.135 * enveloppe(s, 0.2, 0.002, 0.03)
end



local FABRIQUES = {
	alerte = { duree = 0.92, echantillon = echantillonAlerte, ecart = 0.9, coupable = true,
		repli = { f = "hl1/fvox/beep.wav", vol = 0.9, haut = 120 } },
	eteint = { duree = 0.55, echantillon = echantillonEteint, ecart = 0.5,
		repli = { f = "hl1/fvox/bell.wav", vol = 0.2, haut = 110 } },
	perdu = { duree = 0.6, echantillon = echantillonPerdu, ecart = 0.5,
		repli = { f = "buttons/button10.wav", vol = 0.4, haut = 100 } },
	promotion = { duree = 1.5, echantillon = echantillonPromotion, ecart = 1.2,
		repli = { f = "hl1/fvox/bell.wav", vol = 0.28, haut = 90 } },
	prise = { duree = 0.2, echantillon = echantillonPrise, ecart = 0.3,
		repli = { f = "buttons/button17.wav", vol = 0.3, haut = 110 } },
}



KvnPompiers.SonsFabriques = KvnPompiers.SonsFabriques or {}
local fabriques = KvnPompiers.SonsFabriques
local SESSION = tostring(math.floor(SysTime() * 1000))

local function fabriquer(nom, def)
	local id = fabriques[nom]
	if id ~= nil then return id end
	fabriques[nom] = false
	if not (sound and isfunction(sound.Generate)) then return false end
	local nouveau = "kvn_pompiers_" .. nom .. "_" .. SESSION
	if pcall(sound.Generate, nouveau, TAUX, def.duree, def.echantillon) then fabriques[nom] = nouveau end
	return fabriques[nom]
end



local derniers = {}

local function jouerFichier(def)
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local haut = def.haut
	if def.var and def.var > 0 then haut = haut + math.random(-def.var, def.var) end
	p:EmitSound(def.f, 75, haut, def.vol, CHAN_STATIC)
end


function KvnPompiers.Son(nom, force)
	local fichier, fabrique = FICHIERS[nom], FABRIQUES[nom]
	local reglage = fichier or fabrique
	if not reglage then return end
	if reglage.coupable and not force and not cvBip:GetBool() then return end
	local t = RealTime()
	if not force and t - (derniers[reglage] or -10) < reglage.ecart then return end
	derniers[reglage] = t
	if fichier then
		jouerFichier(fichier)
		return
	end
	local id = fabriquer(nom, fabrique)
	if id then surface.PlaySound(id) else jouerFichier(fabrique.repli) end
end


function KvnPompiers.SonRadio(actif)
	local def = RADIO[actif and true or false]
	local t = RealTime()
	if t - (derniers[def] or -10) < def.ecart then return end
	derniers[def] = t
	jouerFichier(def)
end





local ORDRE = { "alerte", "prise", "eteint", "perdu", "promotion" }
hook.Add("KvnPompiers_Etat", "KvnPompiers_Sons", function(t)
	if KvnPompiers.SonsPrets or not (istable(t) and t.service) then return end
	KvnPompiers.SonsPrets = true
	local i = 0
	timer.Create("kvn_pompiers_sons", 1, #ORDRE, function()
		i = i + 1
		local nom = ORDRE[i]
		if nom and FABRIQUES[nom] then fabriquer(nom, FABRIQUES[nom]) end
	end)
end)

