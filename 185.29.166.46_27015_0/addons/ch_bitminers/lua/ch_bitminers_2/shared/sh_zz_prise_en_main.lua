-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/shared/sh_zz_prise_en_main.lua
-- Military RP : prendre, porter, poser et brancher les machines Bitminers avec les mains (mrp_hands).
--
-- Les joueurs n'ont ni gravity gun ni physgun. Avec les mains :
--   * viser une machine ou une pièce affiche une main au centre de l'écran ;
--   * clic gauche : prendre. Tout objet porté est tenu dans la main droite ; les machines y sont
--     en miniature (affichage seulement), et reprennent leur taille réelle une fois posées ;
--   * machine portée : un aperçu montre où elle sera posée. Clic droit (maintenu) la tourne,
--     clic gauche la pose et la fixe au sol ;
--   * pièce portée (câble, module, carburant...) : viser une machine compatible puis clic gauche
--     la branche ou l'installe (même code que le contact de l'addon). Clic droit : lâcher.
-- La machine n'est jamais recréée : elle garde ses modules, son or miné et ses branchements.
-- La pose est refusée si un câble branché à une autre machine serait trop court, pour
-- qu'aucun câble ne tire sur une machine posée à distance.
-- Un seul objet porté à la fois. Tant qu'il est porté, le changement d'arme est refusé (molette, touches,
-- menu, téléphone) : il faut d'abord poser ou lâcher l'objet.
-- Si le porteur meurt, tombe à terre, est menotté, change de personnage ou de métier, monte en véhicule,
-- traîne un corps ou se déconnecte, la machine est posée et fixée à côté de lui (ou remise à sa place de
-- départ si la place manque, et il en est averti).
-- Chargé après les autres fichiers shared (ordre alphabétique de l'initialiseur).

CH_Bitminers.Mains = CH_Bitminers.Mains or {}
local M = CH_Bitminers.Mains

M.Config = {
	Arme = "mrp_hands", -- arme qui sert de mains
	PorteePrise = 110, -- distance maximale pour attraper une machine ou une pièce (u)
	PorteeBranchement = 120, -- distance maximale de la machine visée pour brancher une pièce (u)
	PorteePose = 140, -- distance maximale de pose devant soi (u)
	SolMin = 0.7, -- composante verticale minimale de la normale du sol (0,7 = pente de 45° au plus)
	MargeCable = 40, -- portée d'un câble = CableRopeLenght + MargeCable (le câble s'étire de 50 u)
	PasRotation = 15, -- degrés par cran de rotation
	DelaiRotation = 0.12, -- secondes entre deux crans quand le clic droit reste enfoncé
	Delai = 0.35, -- délai entre deux actions (s)
	ProprietaireSeul = true, -- seul le propriétaire (ou un superadmin) peut prendre ses machines
}

-- Machines : portées puis posées et fixées au sol.
M.Machines = {
	["ch_bitminer_shelf"] = "Étagère de minage",
	["ch_bitminer_laptop"] = "Ordinateur de minage",
	["ch_bitminer_power_generator"] = "Groupe électrogène",
	["ch_bitminer_power_solar"] = "Panneau solaire",
	["ch_bitminer_power_windturbine"] = "Éolienne",
	["ch_bitminer_power_rtg"] = "Générateur à radio-isotope",
	["ch_bitminer_power_combiner"] = "Combineur électrique",
}

-- Pièces : tenues en main puis branchées ou installées sur une machine.
M.Pieces = {
	["ch_bitminer_power_cable"] = "Prise du câble",
	["ch_bitminer_power_cable_end"] = "Prise du câble",
	["ch_bitminer_power_wireless_cable"] = "Connecteur sans fil",
	["ch_bitminer_power_wireless_cable_end"] = "Connecteur sans fil",
	["ch_bitminer_upgrade_miner"] = "Module de minage",
	["ch_bitminer_upgrade_ups"] = "Onduleur",
	["ch_bitminer_upgrade_cooling1"] = "Refroidissement niv. 1",
	["ch_bitminer_upgrade_cooling2"] = "Refroidissement niv. 2",
	["ch_bitminer_upgrade_cooling3"] = "Refroidissement niv. 3",
	["ch_bitminer_upgrade_rgb"] = "Éclairage RGB",
	["ch_bitminer_upgrade_mute"] = "Insonorisation",
	["ch_bitminer_upgrade_alarm"] = "Alarme",
	["ch_bitminer_upgrade_repair"] = "Kit de réparation",
	["ch_bitminer_upgrade_battery"] = "Batterie d'ordinateur",
	["ch_bitminer_upgrade_clean_dirt"] = "Kit de nettoyage",
	["ch_bitminer_power_generator_fuel_small"] = "Bidon de carburant (petit)",
	["ch_bitminer_power_generator_fuel_medium"] = "Bidon de carburant (moyen)",
	["ch_bitminer_power_generator_fuel_large"] = "Bidon de carburant (grand)",
}

-- Câbles à corde : leur portée limite la pose des machines.
M.Cables = {
	["ch_bitminer_power_cable"] = true,
	["ch_bitminer_power_cable_end"] = true,
}

local SOURCES = {
	"ch_bitminer_power_generator", "ch_bitminer_power_rtg", "ch_bitminer_power_solar", "ch_bitminer_power_windturbine",
}

local function set(list, extra)
	local out = {}
	for _, class in ipairs(list) do out[class] = true end
	for _, class in ipairs(extra or {}) do out[class] = true end
	return out
end

local cable = set(SOURCES, {"ch_bitminer_shelf", "ch_bitminer_power_combiner"})
local wireless = set(SOURCES, {"ch_bitminer_shelf", "ch_bitminer_power_combiner"})
local shelf = set({"ch_bitminer_shelf"})
local shelfLaptop = set({"ch_bitminer_shelf", "ch_bitminer_laptop"})

-- Pièce tenue -> machines sur lesquelles elle se branche ou s'installe (mêmes règles que les StartTouch).
M.Cibles = {
	["ch_bitminer_power_cable"] = cable,
	["ch_bitminer_power_cable_end"] = cable,
	["ch_bitminer_power_wireless_cable"] = wireless,
	["ch_bitminer_power_wireless_cable_end"] = wireless,
	["ch_bitminer_upgrade_miner"] = shelf,
	["ch_bitminer_upgrade_ups"] = shelf,
	["ch_bitminer_upgrade_cooling1"] = shelf,
	["ch_bitminer_upgrade_cooling2"] = shelf,
	["ch_bitminer_upgrade_cooling3"] = shelf,
	["ch_bitminer_upgrade_alarm"] = shelf,
	["ch_bitminer_upgrade_rgb"] = shelfLaptop,
	["ch_bitminer_upgrade_mute"] = shelfLaptop,
	["ch_bitminer_upgrade_repair"] = shelfLaptop,
	["ch_bitminer_upgrade_battery"] = set({"ch_bitminer_laptop"}),
	["ch_bitminer_upgrade_clean_dirt"] = set({"ch_bitminer_power_solar"}),
	["ch_bitminer_power_generator_fuel_small"] = set({"ch_bitminer_power_generator"}),
	["ch_bitminer_power_generator_fuel_medium"] = set({"ch_bitminer_power_generator"}),
	["ch_bitminer_power_generator_fuel_large"] = set({"ch_bitminer_power_generator"}),
}

-- Verbe affiché pour l'action sur la machine visée.
function M.Verbe(class)
	if M.Cables[class] or class == "ch_bitminer_power_wireless_cable" or class == "ch_bitminer_power_wireless_cable_end" then
		return "Brancher sur"
	elseif class and class:find("fuel", 1, true) then
		return "Remplir"
	end
	return "Installer sur"
end

function M.Nom(ent)
	local class = IsValid(ent) and ent:GetClass()
	return M.Machines[class] or M.Pieces[class] or "Objet"
end

function M.EstGerable(ent)
	if not IsValid(ent) then return false end
	local class = ent:GetClass()
	return M.Machines[class] ~= nil or M.Pieces[class] ~= nil
end

function M.EstMachine(ent)
	return IsValid(ent) and M.Machines[ent:GetClass()] ~= nil
end

function M.PorteeCable()
	return (CH_Bitminers.Config.CableRopeLenght or 100) + M.Config.MargeCable
end

function M.Porte(ply)
	local ent = IsValid(ply) and ply:GetNW2Entity("CHB_Porte") or NULL
	return IsValid(ent) and ent or nil
end

function M.ADesMains(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	return IsValid(wep) and wep:GetClass() == M.Config.Arme
end

-- Changements d'arme imposés par le serveur, à ne pas refuser : mode staff, blessé à terre (bandage), mort.
function M.ChangementImpose(ply)
	if not ply:Alive() then return true end
	local mrp = ParadoxMRP
	if not mrp then return false end
	local staff, medical = mrp.StaffMode, mrp.Medical
	if staff and staff.IsActive and staff.IsActive(ply) then return true end
	return medical ~= nil and medical.State ~= nil and medical.State(ply) ~= medical.NORMAL
end

function M.TexteBlocage(ent)
	return M.EstMachine(ent) and "Posez d'abord l'objet porté (clic gauche) pour changer d'arme."
		or "Lâchez d'abord l'objet porté (clic droit) pour changer d'arme."
end

-- Joué des deux côtés : le client ne prédit pas un changement que le serveur refuse.
hook.Add("PlayerSwitchWeapon", "CH_Bitminers.Mains.Blocage", function(ply, _, nouvelle)
	local ent = M.Porte(ply)
	if not ent or not M.ADesMains(ply) or M.ChangementImpose(ply) then return end
	if IsValid(nouvelle) and nouvelle:GetClass() == M.Config.Arme then return end

	if SERVER and (ply.CHB_ProchainAvis or 0) <= CurTime() then
		ply.CHB_ProchainAvis = CurTime() + 2
		CH_Bitminers.NotifyPlayer(ply, M.TexteBlocage(ent))
	end
	return true
end)

function M.EstCompatible(piece, cible)
	if not IsValid(piece) or not IsValid(cible) then return false end
	local cibles = M.Cibles[piece:GetClass()]
	if not cibles or not cibles[cible:GetClass()] then return false end
	if cible:GetClass() == "ch_bitminer_power_combiner" and not M.Cables[piece:GetClass()] then
		local cfg = CH_Bitminers.Config.PowerCombiner
		return cfg ~= nil and cfg.AllowWirelessConnectors == true
	end
	return true
end

-- Ce que le joueur vise (entité dans la portée donnée).
function M.Vise(ply, portee, filtre)
	local eye = ply:EyePos()
	local tr = util.TraceLine({
		start = eye,
		endpos = eye + ply:GetAimVector() * portee,
		filter = filtre or ply,
		mask = MASK_SHOT_HULL,
	})
	return tr.Entity, tr
end

-- Façon de porter : une petite pièce dans la main droite ; une machine à deux mains devant soi, comme
-- une caisse, montrée en miniature (affichage seulement, voir M.Echelle) puis posée en taille réelle.
function M.Facon(ent)
	return M.EstMachine(ent) and "deux" or "main"
end

-- Posture des bras (type de prise de l'arme mains), vue à la troisième personne.
M.Postures = {main = "slam", deux = "duel"}
-- Doigts de la main droite refermés sur une petite pièce (angles ajoutés aux phalanges, vus de tous).
M.DoigtsMain = {base = Angle(0, -40, 0), bout = Angle(0, -45, 0), pouce = Angle(0, 0, 0)}
M.Miniature = 34 -- taille (u) de la plus grande dimension d'une machine portée, vue de l'extérieur
M.SeuilMiniature = 34 -- au-delà de cette dimension (u), l'objet porté est réduit

-- Échelle d'affichage d'un objet porté (1 s'il est déjà assez petit).
function M.Echelle(ent)
	local taille = ent:OBBMaxs() - ent:OBBMins()
	local plusGrand = math.max(taille.x, taille.y, taille.z)
	if plusGrand <= M.SeuilMiniature then return 1 end
	return M.Miniature / plusGrand
end

-- Machine portée à deux mains : son côté le plus étroit entre les mains, le plus long dans l'axe de la
-- marche. Lacet ajouté à celui du joueur.
function M.LacetObjet(ent)
	local taille = ent:OBBMaxs() - ent:OBBMins()
	return taille.y > taille.x and 90 or 180
end
-- Largeur (u, affichée) entre les deux mains et profondeur dans l'axe de la marche.
function M.LargeurPortee(ent)
	local taille = (ent:OBBMaxs() - ent:OBBMins()) * M.Echelle(ent)
	if M.LacetObjet(ent) == 90 then return taille.x, taille.y end
	return taille.y, taille.x
end
M.AvantDeux = 7 -- distance (u) entre le ventre du porteur et l'arrière de la machine portée
M.HauteurDeux = 40 -- hauteur (u) du centre de la machine portée au-dessus des pieds
M.HauteurPrise = 0 -- vue de l'extérieur : hauteur (u) du centre de la machine au-dessus du milieu des paumes

-- Position et angle de l'objet porté côté serveur (repère du joueur, lacet seulement), là où le client
-- le dessine. L'objet est non solide pendant le port.
function M.PositionPortee(ply, ent)
	local facon = M.Facon(ent)
	local lacet = ply:EyeAngles().y
	local repere = Angle(0, lacet, 0)
	local ang, centre
	if facon == "deux" then
		local _, profondeur = M.LargeurPortee(ent)
		ang = Angle(0, lacet + M.LacetObjet(ent), 0)
		centre = ply:GetPos() + repere:Forward() * (M.AvantDeux + profondeur * 0.5)
			+ Vector(0, 0, M.HauteurDeux - (ply:Crouching() and 16 or 0))
	else
		local tangage = math.Clamp(ply:EyeAngles().p, -40, 50)
		ang = Angle(0, lacet + 180, 0)
		centre = ply:GetPos() + repere:Forward() * 22 + repere:Right() * 4 + Vector(0, 0, 46 - tangage * 0.25)
	end
	local decalage = ent:OBBCenter() * M.Echelle(ent)
	decalage:Rotate(ang)
	return centre - decalage, ang, facon
end

-- Ce qu'on ne doit pas heurter en posant : la machine, ses prises, et les petites pièces au sol.
local function filtrePose(ent)
	local ignore = {[ent] = true}
	for _, enfant in ipairs(ent:GetChildren()) do ignore[enfant] = true end
	return function(e)
		if ignore[e] then return false end
		if IsValid(e) and M.Pieces[e:GetClass()] then return false end
		return true
	end
end

-- Câbles branchés sur cette machine dont l'autre bout est branché ailleurs : toujours dans la portée ?
function M.CablesOK(ent, pos, ang)
	local limite = M.PorteeCable()
	local pire = 0
	for _, prise in ipairs(ent:GetChildren()) do
		if IsValid(prise) and M.Cables[prise:GetClass()] then
			local autre = prise:GetNW2Entity("CHB_AutreBout")
			local support = IsValid(autre) and autre:GetParent()
			if IsValid(support) and support ~= ent then
				local local_ = ent:WorldToLocal(prise:GetPos())
				-- Pendant le port, les prises sont rapprochées de la miniature : on reprend leur vraie place.
				local echelle = IsValid(ent:GetNW2Entity("CHB_Porteur")) and M.Echelle(ent) or 1
				if echelle < 1 then local_ = local_ * (1 / echelle) end
				local nouvelle = LocalToWorld(local_, angle_zero, pos, ang)
				pire = math.max(pire, nouvelle:Distance(autre:GetPos()) - limite)
			end
		end
	end
	return pire <= 0, pire
end

-- Pièce tenue : l'autre bout du câble est-il assez près de la machine visée ?
function M.PriseOK(piece, cible)
	if not M.Cables[piece:GetClass()] then return true, 0 end
	local autre = piece:GetNW2Entity("CHB_AutreBout")
	local support = IsValid(autre) and autre:GetParent()
	if not IsValid(support) or support == cible then return true, 0 end
	local ecart = autre:GetPos():Distance(cible:NearestPoint(autre:GetPos())) - M.PorteeCable()
	return ecart <= 0, ecart
end

-- Ce qu'on ne doit pas heurter en posant, pour ce joueur.
function M.FiltrePose(ent, ply)
	local ignore = filtrePose(ent)
	return function(e) return e ~= ply and ignore(e) end
end

-- Vérifie une pose à partir d'une trace qui touche le sol. Renvoie ok, pos, ang, raison.
-- sansJoueur : le corps du porteur ne compte pas comme un obstacle (mort ou départ).
function M.Valider(ply, ent, tr, ang, sansJoueur)
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	local socle = Vector((mins.x + maxs.x) * 0.5, (mins.y + maxs.y) * 0.5, mins.z)
	socle:Rotate(ang)
	local pos = tr.HitPos - socle + Vector(0, 0, 0.5)

	-- 5e valeur : rien de visé (ciel, trop loin) : pas d'aperçu à dessiner.
	if not tr.Hit then return false, pos, ang, "Visez le sol", true end
	if tr.HitNormal.z < M.Config.SolMin then return false, pos, ang, "Surface trop inclinée" end
	if IsValid(tr.Entity) and M.Machines[tr.Entity:GetClass()] then
		return false, pos, ang, "Pas sur une autre machine"
	end

	-- Encombrement : boîte englobante de la machine tournée, un peu réduite.
	local bmin, bmax = Vector(math.huge, math.huge, 0), Vector(-math.huge, -math.huge, 0)
	for _, coin in ipairs({
		Vector(mins.x, mins.y, 0), Vector(maxs.x, mins.y, 0), Vector(mins.x, maxs.y, 0), Vector(maxs.x, maxs.y, 0),
	}) do
		coin:Rotate(ang)
		bmin.x, bmin.y = math.min(bmin.x, coin.x), math.min(bmin.y, coin.y)
		bmax.x, bmax.y = math.max(bmax.x, coin.x), math.max(bmax.y, coin.y)
	end
	local centre = pos + Vector((bmin.x + bmax.x) * 0.5, (bmin.y + bmax.y) * 0.5, 0)
	local demi = (bmax - bmin) * 0.5 * 0.85
	local hull = util.TraceHull({
		start = centre,
		endpos = centre,
		mins = Vector(-demi.x, -demi.y, mins.z + 3),
		maxs = Vector(demi.x, demi.y, maxs.z),
		filter = sansJoueur and M.FiltrePose(ent, ply) or filtrePose(ent),
		mask = MASK_SOLID,
	})
	if hull.Hit or hull.StartSolid then return false, pos, ang, "Pas assez de place" end

	local ok, ecart = M.CablesOK(ent, pos, ang)
	if not ok then
		return false, pos, ang, string.format("Câble trop court (%d cm de trop)", math.ceil(ecart * 2.54))
	end

	return true, pos, ang
end

-- Où la machine portée serait posée, d'après le regard du joueur.
function M.Pose(ply, ent, rotation)
	local eye = ply:EyePos()
	local tr = util.TraceLine({
		start = eye,
		endpos = eye + ply:GetAimVector() * M.Config.PorteePose,
		filter = M.FiltrePose(ent, ply),
		mask = MASK_SOLID,
	})
	return M.Valider(ply, ent, tr, Angle(0, ply:EyeAngles().y + 180 + (rotation or 0), 0))
end


