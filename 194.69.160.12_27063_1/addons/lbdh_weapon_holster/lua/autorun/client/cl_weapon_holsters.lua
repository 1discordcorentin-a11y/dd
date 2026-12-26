-- oink.industries
-- lua source: addons/lbdh_weapon_holster/lua/autorun/client/cl_weapon_holsters.lua
--[[
	Weapon Holsters LBDH - côté client
	- placement AUTOMATIQUE : chaque modèle d'arme est mesuré (bounding box :
	  centre réel, axe du canon, longueur) et posé sur un repère anatomique
	  calculé depuis les os du playermodel (épaules, colonne, bassin).
	  Aucun réglage manuel nécessaire ; les sliders de l'éditeur deviennent
	  un ajustement fin appliqué par-dessus.
	- scan des armes throttlé (2 Hz) au lieu de chaque tick
	- cache des bones par joueur, culling par distance et par dormance
	- réception de la table complète en JSON compressé
]]

CreateClientConVar("cl_weapon_holsters", "1", true, false, "Afficher les armes rengainées des joueurs")
-- 23/12 (FPS) : 3000 -> 1500. Une arme rangée pèse 15 000 à 38 000 triangles, sans version allégée, et chaque
-- joueur en porte une ou deux. 3000 est resté enregistré chez les joueurs : lu comme « pas de choix » (Portee).
CreateClientConVar("cl_weapon_holsters_distance", "1500", true, false, "Distance max d'affichage des holsters (0 = illimitée)")
-- Au-delà, l'arme rangée garde sa finition mais perd ses accessoires à modèle
-- (lunette, feuillage) : les monter coûte un jeu de modèles par arme, ce qui se
-- paie quand beaucoup de joueurs sont en vue. 0 = jamais d'accessoires.
CreateClientConVar("cl_weapon_holsters_accessoires", "400", true, false, "Distance max d'affichage des accessoires sur les armes rangées (0 = aucun)")

WepHolster = WepHolster or {}

-- Champ de la vue en cours de dessin (90 = vue normale en 16:9). Pas ply:GetFOV() : une lunette ARC9 zoome dans
-- CalcView ou redessine la scène (RenderView) sans toucher au FOV du joueur. Lu une fois par vue, avant les joueurs.
local fovVue = 90

hook.Add("PreDrawOpaqueRenderables", "WeaponHolster_Zoom", function()
	local vue = render.GetViewSetup(true)
	fovVue = vue and vue.fov or 90
end)

-- Portée d'une convar, l'ancien réglage par défaut compté comme le nouveau, agrandie avec le zoom (jumelles, lunette).
local function Portee(cv, ancien, nouveau)
	local v = cv:GetFloat()
	if v == ancien then v = nouveau end

	return v * math.max(1, 90 / math.max(fovVue, 1))
end
WepHolster.wepInfo = WepHolster.wepInfo or {}
-- [entindex du joueur][classe d'arme] = ClientsideModel (structure utilisée aussi par l'éditeur)
WepHolster.HolsteredWeps = WepHolster.HolsteredWeps or {}

local cv_cl, cv_sv, cv_dist, cv_acc

-- On ne coupe l'affichage que sur une convar réellement présente ET à 0 :
-- si la convar répliquée du serveur n'est pas encore arrivée, on affiche.
local function enabled()
	cv_cl = cv_cl or GetConVar("cl_weapon_holsters")
	cv_sv = cv_sv or GetConVar("sv_weapon_holsters")

	if cv_cl and not cv_cl:GetBool() then return false end
	if cv_sv and not cv_sv:GetBool() then return false end

	return true
end

----------------------------------------------------------------
-- Cache des bones par joueur (invalidé si le playermodel change)
----------------------------------------------------------------

local function getBoneCached(ply, bonename)
	local cache = ply.WH_BoneCache

	if not cache or cache.__mdl ~= ply:GetModel() then
		cache = {__mdl = ply:GetModel()}
		ply.WH_BoneCache = cache
	end

	local id = cache[bonename]

	if id == nil then
		id = ply:LookupBone(bonename) or false
		cache[bonename] = id
	end

	return id ~= false and id or nil
end

local function bonePos(ply, bonename)
	local id = getBoneCached(ply, bonename)

	if not id then return end

	local m = ply:GetBoneMatrix(id)

	return m and m:GetTranslation() or nil
end

----------------------------------------------------------------
-- Mesure automatique des modèles d'arme
-- L'axe le plus long de la bounding box = le canon, le deuxième = la hauteur
-- (visée). On en déduit la rotation de correction et le décalage qui amène
-- le CENTRE du modèle sur le point d'ancrage, quel que soit son origine.
----------------------------------------------------------------

local modelSpecCache = {}
local axisVec = {x = Vector(1, 0, 0), y = Vector(0, 1, 0), z = Vector(0, 0, 1)}

-- NOTE : on mesure via GetModelBounds() (enveloppe du modèle). Les sommets
-- réels du mesh (util.GetModelMeshes) sont en pose de référence, qui ne
-- correspond PAS à la pose rendue de ces viewmodels c_* — testé en jeu,
-- l'enveloppe donne le bon axe et un centre proche de la réalité.
local function measureModel(mdl, mdlpath)
	local cached = modelSpecCache[mdlpath]

	if cached then return cached end

	local mins, maxs = mdl:GetModelBounds()

	-- Modèle pas encore chargé : GetModelBounds rend nil, ou une boîte vide.
	-- On NE MET RIEN EN CACHE -- la mesure sera reprise au tour de garde suivant.
	-- Jusqu'au 03/10 l'échec était gardé pour toute la session : l'arme restait
	-- alors plaquée sur la clavicule sans décalage, enfoncée dans le torse.
	-- C'était le « des fois ça ne se met pas en bandoulière ».
	if not mins or not maxs then return end

	local size = maxs - mins

	if size.x + size.y + size.z < 1 then return end
	local center = (maxs + mins) * 0.5
	local dims = {{"x", size.x}, {"y", size.y}, {"z", size.z}}

	table.sort(dims, function(a, b) return a[2] > b[2] end)

	local f = axisVec[dims[1][1]] -- axe du canon
	local u = axisVec[dims[2][1]] -- axe de la hauteur (visée)
	local m = Matrix()
	m:SetForward(f)
	m:SetUp(u)
	m:SetRight(f:Cross(u))
	local corr = m:GetInverseTR():GetAngles()
	local localPos = center * -1
	localPos:Rotate(corr)

	local spec = {
		corr = corr,      -- rotation modèle -> repère du holster
		localPos = localPos, -- amène le centre du modèle sur l'ancre
		length = dims[1][2],
		height = dims[2][2],
		axis = dims[1][1],
		center = center,
	}

	modelSpecCache[mdlpath] = spec

	return spec
end

-- diagnostic côté joueur : dit en une commande où ça coince (convar, table
-- reçue du serveur, ou modèles créés)
concommand.Add("weapon_holsters_client_status", function()
	local svcv = GetConVar("sv_weapon_holsters")
	local clcv = GetConVar("cl_weapon_holsters")
	print("[Weapon Holsters] cl_weapon_holsters = " .. (clcv and (clcv:GetBool() and "1" or "0 (vous avez coupe l'affichage)") or "ABSENTE"))
	print("[Weapon Holsters] sv_weapon_holsters = " .. (svcv and (svcv:GetBool() and "1" or "0 (coupe par le serveur)") or "pas encore repliquee par le serveur"))
	print("[Weapon Holsters] affichage actif : " .. (enabled() and "oui" or "NON"))
	print("[Weapon Holsters] " .. table.Count(WepHolster.wepInfo) .. " holster(s) recu(s) du serveur")

	local models = 0

	for _, weps in pairs(WepHolster.HolsteredWeps) do
		models = models + table.Count(weps)
	end

	print("[Weapon Holsters] " .. models .. " modele(s) affiche(s) sur les joueurs visibles")

	local lp = LocalPlayer()
	local known, total = 0, 0

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= lp then
			total = total + 1

			if WepHolster.PlayerWeps[ply:EntIndex()] then
				known = known + 1
			end
		end
	end

	print("[Weapon Holsters] listes d'armes recues pour " .. known .. " / " .. total .. " autre(s) joueur(s)")

	-- mes armes, une par une : c'est la que se voit celle qui ne part pas au dos
	local mien = WepHolster.HolsteredWeps[lp:EntIndex()] or {}
	local active = lp:GetActiveWeapon()
	local activeclass = IsValid(active) and active:GetClass() or ""
	print("[Weapon Holsters] mes armes :")

	for _, wep in ipairs(lp:GetWeapons()) do
		if IsValid(wep) then
			local class = wep:GetClass()
			local info = WepHolster.wepInfo[class]
			local mdl = mien[class]
			local etat

			if class == activeclass then etat = "en main (normal : pas dessinee au dos)"
			elseif not info then etat = "AUCUN HOLSTER pour cette classe"
			elseif not IsValid(mdl) then etat = "modele pas cree (" .. tostring(info.Model) .. ")"
			elseif info.Auto and not mdl.WH_Spec then etat = "MODELE NON MESURE : pose a plat sur l'os"
			else etat = "ok" .. (info.Auto and (" (auto, " .. tostring(info.Family) .. ")") or " (place a la main)")
			end

			print("   " .. class .. " : " .. etat)
		end
	end
end)

-- diagnostic : affiche les mesures des modèles de holster en cache
concommand.Add("weapon_holsters_measure", function()
	print("[Weapon Holsters] Modèles mesurés :")

	for path, spec in pairs(modelSpecCache) do
		if spec then
			print(string.format("  %s : longueur %.1f (axe %s), hauteur %.1f, centre (%.1f %.1f %.1f)",
				path, spec.length, spec.axis, spec.height, spec.center.x, spec.center.y, spec.center.z))
		else
			print("  " .. path .. " : mesure impossible")
		end
	end
end)

----------------------------------------------------------------
-- Repères anatomiques (recalculés une fois par joueur et par frame)
----------------------------------------------------------------

local B_PELVIS = "ValveBiped.Bip01_Pelvis"
local B_SPINE1 = "ValveBiped.Bip01_Spine1"
local B_SPINE2 = "ValveBiped.Bip01_Spine2"
local B_SPINE4 = "ValveBiped.Bip01_Spine4"
local B_RCLAV = "ValveBiped.Bip01_R_Clavicle"
local B_LCLAV = "ValveBiped.Bip01_L_Clavicle"
local B_RTHIGH = "ValveBiped.Bip01_R_Thigh"
local B_LTHIGH = "ValveBiped.Bip01_L_Thigh"

-- torse : origine Spine2, right (épaules), up (colonne), back (dos)
local function calcTorso(ply)
	local rc, lc = bonePos(ply, B_RCLAV), bonePos(ply, B_LCLAV)
	local s1 = bonePos(ply, B_SPINE1)
	local s2 = bonePos(ply, B_SPINE2)
	local s4 = bonePos(ply, B_SPINE4) or s2

	if not (rc and lc and s1 and s2 and s4) then return false end

	local right = rc - lc

	if right:LengthSqr() < 1 then return false end

	right:Normalize()
	local up = s4 - s1

	if up:LengthSqr() < 0.25 then
		up = Vector(0, 0, 1)
	else
		up:Normalize()
	end

	local back = right:Cross(up)

	return {origin = s2, right = right, up = up, back = back}
end

-- hanches : origine Pelvis, right (cuisses), up (colonne), fwd (ventre)
local function calcHip(ply)
	local pv = bonePos(ply, B_PELVIS)
	local rt, lt = bonePos(ply, B_RTHIGH), bonePos(ply, B_LTHIGH)
	local s1 = bonePos(ply, B_SPINE1) or bonePos(ply, B_SPINE2)

	if not (pv and rt and lt and s1) then return false end

	local right = rt - lt

	if right:LengthSqr() < 1 then return false end

	right:Normalize()
	local up = s1 - pv

	if up:LengthSqr() < 0.25 then
		up = Vector(0, 0, 1)
	else
		up:Normalize()
	end

	local fwd = up:Cross(right)

	return {origin = pv, right = right, up = up, fwd = fwd}
end

-- cache par joueur, une frame de validité
local function getFrames(ply)
	local fc = ply.WH_Frames
	local now = RealTime()

	if not fc or fc.time ~= now then
		fc = {time = now}
		ply.WH_Frames = fc
	end

	return fc
end

local function getTorso(ply)
	local fc = getFrames(ply)

	if fc.torso == nil then
		fc.torso = calcTorso(ply)
	end

	return fc.torso or nil
end

local function getHip(ply)
	local fc = getFrames(ply)

	if fc.hip == nil then
		fc.hip = calcHip(ply)
	end

	return fc.hip or nil
end

----------------------------------------------------------------
-- Familles de placement automatique
-- Chaque fonction rend : ancre (centre de l'arme), direction du canon,
-- direction "extérieure" (où pointe le dessus/la visée de l'arme).
----------------------------------------------------------------

local FAMILIES = {}

-- fusils / SMG / MG : en travers du dos, canon vers le haut à droite,
-- collé contre le dos (profondeur fixe : la hauteur d'enveloppe est gonflée
-- par l'animation, s'en servir éloignait l'arme du corps)
FAMILIES.longgun = function(ply, spec)
	local t = getTorso(ply)

	if not t then return end

	local dir = t.up * 0.92 + t.right * 0.39
	dir:Normalize()
	local anchor = t.origin + t.back * 4.5 - t.up * 2

	return anchor, dir, t.back
end

-- lance-roquettes : diagonale opposée (dos gauche), par-dessus le fusil
FAMILIES.launcher = function(ply, spec)
	local t = getTorso(ply)

	if not t then return end

	local dir = t.up * 0.87 - t.right * 0.5
	dir:Normalize()
	local anchor = t.origin + t.back * 6.5

	return anchor, dir, t.back
end

-- pistolets : hanche droite, canon vers le bas, crosse vers l'arrière
FAMILIES.pistol = function(ply, spec)
	local h = getHip(ply)

	if not h then return end

	local dir = h.up * -0.96 + h.fwd * 0.28
	dir:Normalize()
	local anchor = h.origin + h.right * 4 + h.fwd * 0.5 - h.up * 2

	return anchor, dir, h.right
end

-- grenades : ceinture, côté gauche du ventre, tête en bas
FAMILIES.grenade = function(ply, spec)
	local h = getHip(ply)

	if not h then return end

	local dir = h.up * -1
	local anchor = h.origin - h.right * 4 + h.fwd * 2.5 + h.up * 1

	return anchor, dir, h.fwd
end

----------------------------------------------------------------
-- Gestion des modèles clientside
----------------------------------------------------------------

function WepHolster.RemoveHolsters(class)
	for idx, weps in pairs(WepHolster.HolsteredWeps) do
		for cls, mdl in pairs(weps) do
			if not class or class == "" or cls == class then
				if IsValid(mdl) then mdl:Remove() end
				weps[cls] = nil
			end
		end

		if next(weps) == nil then
			WepHolster.HolsteredWeps[idx] = nil
		end
	end
end

----------------------------------------------------------------
-- Personnalisation : le modèle rangé porte la finition de l'arme
----------------------------------------------------------------

-- L'entité arme correspondant à une classe portée. Pour soi, GetWeapon suffit ;
-- pour les autres, Player:GetWeapons ne renvoie rien côté client (c'est d'ailleurs
-- pour ça que le serveur nous envoie la liste des classes), mais les entités
-- existent dans le monde avec leur porteur comme propriétaire.
-- LBDH : ents.FindByClass etait relance pour chaque joueur et chaque classe a chaque
-- balayage (50 joueurs x 3 armes = 150 parcours de la liste d'entites). On garde le
-- resultat par classe le temps d'une image.
local parClasse = {}
local parClasseImage = -1

local function entitesDeClasse(class)
	local img = FrameNumber()
	if parClasseImage ~= img then
		parClasse = {}
		parClasseImage = img
	end
	local liste = parClasse[class]
	if not liste then
		liste = ents.FindByClass(class)
		parClasse[class] = liste
	end
	return liste
end

local function armeDe(ply, class)
	if ply == LocalPlayer() then
		local w = ply:GetWeapon(class)

		if IsValid(w) then return w end
	end

	for _, e in ipairs(entitesDeClasse(class)) do
		if IsValid(e) and e:GetOwner() == ply then return e end
	end
end

-- Les skins LBDH (finitions, usure, camouflages peints, marquages) sont un skin
-- du modèle plus des remplacements de matériaux par index, qu'ARC9 pose sur son modèle monde dans
-- arc9_base/cl_drawmodel.lua. Le modèle rangé est LE MÊME (sh_weapon_holsters.lua
-- choisit WorldModelMirror puis le viewmodel, dans l'ordre d'ARC9), donc les index
-- correspondent et on peut reprendre les mêmes valeurs.
--
-- Non repris : les accessoires à MODÈLE (lunettes, filets de camouflage, feuillage),
-- qu'ARC9 attache comme des entités séparées à son propre modèle. Les reproduire ici
-- demanderait de rejouer son montage d'accessoires.
-- Remplacements de matériaux par index (SubMaterial<i>) de l'arme sur un modèle.
-- Vrai si posés ; faux si le modèle n'est pas encore chargé (à retenter).
local function poserMateriaux(mdl, wep)
	if not mdl.WH_NbMateriaux or mdl.WH_NbMateriaux == 0 then
		local n = table.Count(mdl:GetMaterials() or {})

		if n == 0 then return false end

		mdl.WH_NbMateriaux = n
	end

	for i = 0, mdl.WH_NbMateriaux do
		local lu, val = pcall(wep.GetProcessedValue, wep, "SubMaterial" .. i, true)

		if lu and val then
			mdl:SetSubMaterial(i, val)
		else
			mdl:SetSubMaterial(i)
		end
	end

	return true
end

local function appliquerPersonnalisation(mdl, wep)
	if not IsValid(mdl) then return end

	if not IsValid(wep) or not wep.ARC9 or not isfunction(wep.GetProcessedValue) then
		return
	end

	local ok, mat = pcall(wep.GetProcessedValue, wep, "Material", true)
	if ok then mdl:SetMaterial(mat or "") end

	-- Skin du modèle (famille de textures). Les finitions LBDH ne font pas que
	-- remplacer des matériaux : sh_lbdh_finitions.lua pose aussi un skin
	-- (LBDH_Skin, ou LBDH_SkinPeint quand l'arme est peinte) via
	-- ARC9_Hook_ModifyBodygroups, et les SubMaterial visent les matériaux de CE
	-- skin. Le modèle rangé gardait le DefaultSkin : les matériaux remplacés
	-- n'étaient pas ceux dessinés, et choisir un tel skin ne changeait rien dans
	-- le dos (signalé le 15/10). On rejoue donc la partie skin/bodygroups de
	-- SWEP:DoBodygroups (arc9_base/sh_bodygroups.lua) sur notre modèle.
	pcall(function()
		mdl:SetSkin(wep.DefaultSkin or 0)
		mdl:SetBodyGroups(wep.DefaultBodygroups or "")

		for _, ele in ipairs(wep:GetAttachmentElements()) do
			for _, j in pairs(ele.Bodygroups or {}) do
				if istable(j) and isnumber(j[1]) then mdl:SetBodygroup(j[1], j[2] or 0) end
			end

			if ele.Skin then mdl:SetSkin(ele.Skin) end
		end

		mdl.CustomCamoTexture = wep:GetProcessedValue("CustomCamoTexture", true)
		mdl.CustomCamoScale = wep:GetProcessedValue("CustomCamoScale", true)
		mdl.CustomBlendFactor = wep:GetProcessedValue("CustomBlendFactor", true)
		-- les proxys de camouflage ARC9 lisent l'arme ici, sinon l'arme EN MAIN
		mdl.weapon = wep
	end)

	-- Hooks de l'arme puis hook global (celui des finitions LBDH). Le hook propre à
	-- une arme peut viser son viewmodel et lever une erreur sur notre modèle : le
	-- hook global passe alors seul, pour ne pas perdre le skin de la finition.
	local lu, elements = pcall(wep.GetElements, wep)
	local data = {model = mdl, elements = lu and istable(elements) and elements or {}}

	if not pcall(wep.RunHook, wep, "Hook_ModifyBodygroups", data) then
		pcall(hook.Run, "ARC9_Hook_ModifyBodygroups", wep, data)
	end

	-- Le nombre de matériaux était retenu dès le premier passage. Sur un modèle
	-- pas encore chargé, GetMaterials rend une liste VIDE : on retenait 0, pour
	-- toujours, et la boucle ci-dessous ne voyait plus que l'indice 0. Les skins
	-- posés sur des indices élevés -- la Pièce d'apparat du Springfield est sur
	-- SubMaterial7 et 8 -- n'étaient donc jamais appliqués : l'arme restait dans
	-- le dos avec son apparence d'origine (signalé le 08/10).
	-- Même piège que la mesure du modèle (99753d89) : on ne retient jamais un
	-- échec, et le tour de garde repasse toutes les demi-secondes.
	poserMateriaux(mdl, wep)
end

local function appliquerMunitions(mdl, wep)
	if not IsValid(mdl) or not IsValid(wep) or not wep.ARC9
		or not isfunction(wep.GetProcessedValue) then return end

	local bulletBones = wep:GetProcessedValue("BulletBones", true)
	local stripperBones = wep:GetProcessedValue("StripperClipBones", true)
	local reloading = wep.dt and wep.dt.Reloading
	local loaded = reloading and wep.dt.LoadedRounds or wep:Clip1()

	if wep:GetProcessedValue("BottomlessClip", true) then
		loaded = wep:Ammo1()
	elseif wep:GetProcessedValue("BulletBonesSub1", true) then
		loaded = loaded - 1
	end

	loaded = tonumber(loaded) or 0

	local function updateBones(bones, count)
		if not istable(bones) then return end

		for i, bone in ipairs(bones) do
			local boneList = istable(bone) and bone or {bone}
			local scale = i > count and 0 or 1

			for _, boneName in ipairs(boneList) do
				local boneId = isnumber(boneName) and boneName or mdl:LookupBone(boneName)

				if boneId then
					mdl:ManipulateBoneScale(boneId, Vector(scale, scale, scale))
				end
			end
		end
	end

	updateBones(bulletBones, loaded)

	if reloading and isfunction(wep.GetLoadingIntoClip) then
		updateBones(stripperBones, tonumber(wep:GetLoadingIntoClip()) or 0)
	end
end

-- Pièces de rechargement des modèles « mains » (c_*.mdl) : lame-chargeur et ses
-- cartouches, cartouche de rechargement, balles du menu de personnalisation. Au repos
-- elles sont garées hors champ, à 40-130 unités de l'arme (K98 : K98_Stripper_Clip_1
-- à 41 u), et c'est l'animation de rechargement qui les amène à la main. Sur l'arme
-- rangée rien ne les cache : elles tombaient à un mètre du soldat, des lames pleines
-- au sol autour de lui (signalé le 22/10). Os repérés dans les c_*.mdl du pack DOI ;
-- l'os et tous ses enfants sont masqués.
local PIECES_RECHARGEMENT = {
	"stripper", "reload_round", "round_blank", "menu_?rounds", "menu_bullets",
	"^clip_gl$", "^gl_round$", "^clip_%d+_rounds$",
}

local function estPieceRechargement(nom)
	nom = string.lower(nom or "")
	for _, motif in ipairs(PIECES_RECHARGEMENT) do
		if string.find(nom, motif) then return true end
	end
	return false
end

-- Le motif ne suffit pas (22/12) : la lame du Garand (« Clip »), les cartouches du C96
-- (« Strip_B_1 »...) et celles du G41 (« clip_bullet1 », « bullet1 ») ont d'autres noms.
-- Chaque arme ARC9 liste déjà ses pièces à cacher hors rechargement dans SWEP.HideBones
-- (noms ou numéros d'os) : on la reprend, avec les motifs en complément.
local function osCachesDeLArme(mdl, class)
	local swep = class and weapons.Get(class)
	local cachees = {}

	for _, os_arme in ipairs(swep and istable(swep.HideBones) and swep.HideBones or {}) do
		local id = isnumber(os_arme) and os_arme or mdl:LookupBone(os_arme)

		if id then cachees[id] = true end
	end

	return cachees
end

-- Tête du Panzerfaust (22/12) : la séquence 0 du modèle est la pose « tirée », qui
-- envoie la tête à 149 u du tube pour la faire disparaître à l'écran. L'arme rangée
-- reste sur cette séquence (les emplacements sont réglés dessus) : la tête flottait
-- donc à près de 3 m du soldat. On la remet au bout du tube, là où elle est sur l'arme
-- en main (« pos » = place dans le repère du tube, lue dans la séquence base_idle).
-- 24/12 : plus de ManipulateBonePosition, que le moteur limite à 128 u par axe : il en
-- faut 153, la tête restait au milieu du tube. L'os est posé au calcul du squelette.
local OS_RAMENES = {
	["models/weapons/arc9_doi/c_panzerfaust.mdl"] = {os = "PANZ_WARHEAD", tube = "PANZ", pos = Vector(0, -16.11, -0.09)},
}

local function osRamene(mdl)
	return OS_RAMENES[string.lower(mdl:GetModel() or "")]
end

local function ramenerOs(mdl)
	local ramene = not mdl.WH_OsRamene and osRamene(mdl)
	if not ramene then return end

	local tete, tube = mdl:LookupBone(ramene.os), mdl:LookupBone(ramene.tube)
	if not tete or not tube then return end

	local pos = ramene.pos
	mdl.WH_OsRamene = mdl:AddCallback("BuildBonePositions", function(ent)
		if ent:GetSequence() ~= 0 then return end

		local m, t = ent:GetBoneMatrix(tete), ent:GetBoneMatrix(tube)
		if not m or not t then return end

		m:SetTranslation(t * pos)
		ent:SetBoneMatrix(tete, m)
	end)
end

local function cacherPiecesRechargement(mdl, class)
	if not IsValid(mdl) then return end

	-- À la création, le modèle a ses os mais pas encore leurs noms (22/10) : une liste
	-- faite à ce moment-là n'est pas retenue. Une liste vide est refaite chaque seconde.
	local deja = mdl.WH_PiecesRechargement
	if not deja or not mdl.WH_PiecesNommees or (#deja == 0 and CurTime() >= (mdl.WH_PiecesRechargementT or 0)) then
		local n = mdl:GetBoneCount() or 0
		if n <= 0 then return end

		local cachees, liste, nommees = osCachesDeLArme(mdl, class), {}, false
		for i = 0, n - 1 do
			local parent = mdl:GetBoneParent(i)
			local nom = mdl:GetBoneName(i)
			if nom and nom ~= "" and nom ~= "__INVALIDBONE__" then nommees = true end
			if cachees[i] or estPieceRechargement(nom) or (parent and parent >= 0 and cachees[parent]) then
				cachees[i] = true
				liste[#liste + 1] = i
			end
		end
		mdl.WH_PiecesRechargement = liste
		mdl.WH_PiecesRechargementT = CurTime() + 1
		mdl.WH_PiecesNommees = nommees

		ramenerOs(mdl)
	end

	-- reposé à chaque tour : appliquerMunitions peut remettre une balle à l'échelle 1
	for _, idx in ipairs(mdl.WH_PiecesRechargement) do
		mdl:ManipulateBoneScale(idx, vector_origin)
	end
end

-- partagé avec l'aperçu de l'éditeur (wh_gui.lua)
function WepHolster.CacherPieces(mdl, class)
	cacherPiecesRechargement(mdl, class)
end

local function createHolsterModel(class, info)
	local mdl = ClientsideModel(info.Model, RENDERGROUP_OPAQUE)

	if not IsValid(mdl) then return end

	mdl:SetNoDraw(true)

	if isstring(info.Bodygroups) then
		for i = 1, #info.Bodygroups do
			local v = tonumber(string.sub(info.Bodygroups, i, i), 36)

			if v and v > 0 then
				mdl:SetBodygroup(i - 1, v)
			end
		end
	end

	if isnumber(info.Skin) and info.Skin > 0 then
		mdl:SetSkin(info.Skin)
	end

	-- echelle optionnelle (reservoirs des lance-flammes TFA, a 1,1 comme la TFA)
	if isnumber(info.Scale) and info.Scale > 0 and info.Scale ~= 1 then
		mdl:SetModelScale(info.Scale, 0)
	end

	if info.isEditing then
		mdl:SetMaterial("models/wireframe")
	end

	if info.Auto then
		mdl.WH_Spec = measureModel(mdl, info.Model)
	end

	return mdl
end

----------------------------------------------------------------
-- Réception réseau
----------------------------------------------------------------

net.Receive("sendWholeWHData", function()
	local len = net.ReadUInt(24)
	local json = util.Decompress(net.ReadData(len))
	local tbl = json and util.JSONToTable(json)

	if istable(tbl) then
		WepHolster.wepInfo = tbl
		WepHolster.RemoveHolsters()
	end
end)

net.Receive("sendWHData", function()
	local class = net.ReadString()
	local tbl = net.ReadTable()
	WepHolster.wepInfo[class] = tbl.Model and tbl or nil
	WepHolster.RemoveHolsters(class)
end)

----------------------------------------------------------------
-- Armes portées par chaque joueur (envoyées par le serveur)
--
-- ply:GetWeapons() ne renvoie RIEN côté client pour les AUTRES joueurs :
-- dans Source, la liste des armes d'un joueur (m_hMyWeapons) est dans la
-- SendTable "local player exclusive", seule l'arme ACTIVE est réseau. Or le
-- holster dessine justement les armes NON actives — il ne pouvait donc
-- apparaître que sur soi-même, en vue à la troisième personne.
-- Le serveur envoie maintenant la liste lui-même (message "whPlayerWeps").
----------------------------------------------------------------

WepHolster.PlayerWeps = WepHolster.PlayerWeps or {} -- [entindex] = {list = {}, set = {}}

local EMPTY_LIST = {}
local EMPTY_SET = {}

-- pour soi-même, GetWeapons() est fiable et sans latence réseau
local function localCarried()
	local ply = LocalPlayer()
	local list, set = {}, {}

	for _, wep in ipairs(ply:GetWeapons()) do
		if IsValid(wep) then
			local class = wep:GetClass()
			list[#list + 1] = class
			set[class] = true
		end
	end

	return list, set
end

function WepHolster.CarriedClasses(ply)
	if ply == LocalPlayer() then
		local list = localCarried()

		return list
	end

	local entry = WepHolster.PlayerWeps[ply:EntIndex()]

	return entry and entry.list or EMPTY_LIST
end

function WepHolster.CarriedSet(ply)
	if ply == LocalPlayer() then
		local _, set = localCarried()

		return set
	end

	local entry = WepHolster.PlayerWeps[ply:EntIndex()]

	return entry and entry.set or EMPTY_SET
end

net.Receive("whPlayerWeps", function()
	local count = net.ReadUInt(8)

	for _ = 1, count do
		local ply = net.ReadEntity()
		local n = net.ReadUInt(8)
		local list, set = {}, {}

		-- on lit toujours les chaînes, même si l'entité n'est pas encore
		-- connue du client, sinon le message suivant est décalé
		for _ = 1, n do
			local class = net.ReadString()
			list[#list + 1] = class
			set[class] = true
		end

		if IsValid(ply) and ply:IsPlayer() then
			WepHolster.PlayerWeps[ply:EntIndex()] = {list = list, set = set}
		end
	end
end)

-- Demande de la table au serveur.
-- "InitPostEntity" ne suffit pas : il ne se produit qu'une fois par connexion.
-- Si le serveur repond une table vide (chargement pas encore fait), si un
-- joueur n'etait pas encore connu du client au moment de la reponse, ou si ce
-- fichier est reinclus par l'auto-refresh Lua apres un deploiement, le client
-- reste sans holster jusqu'a la prochaine reconnexion. On redemande donc tant
-- qu'il manque quelque chose, espace de 15 s et borne a 20 essais.
local askTries = 0
local nextAsk = 0

local function requestData()
	if not IsValid(LocalPlayer()) then return end

	net.Start("reloadWholeWH")
	net.SendToServer()
end

-- il manque des donnees si la table des holsters est vide, ou si un joueur
-- present n'a pas encore de liste d'armes
local function missingData()
	if next(WepHolster.wepInfo) == nil then return true end

	local lp = LocalPlayer()

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= lp and IsValid(ply) and not WepHolster.PlayerWeps[ply:EntIndex()] then
			return true
		end
	end

	return false
end

local function requestIfEmpty()
	if askTries >= 20 then return end
	if not missingData() then return end

	local now = RealTime()

	if now < nextAsk then return end

	nextAsk = now + 15
	askTries = askTries + 1
	requestData()

	if askTries == 20 and next(WepHolster.wepInfo) == nil then
		print("[Weapon Holsters] le serveur n'a envoye aucun holster apres 20 demandes. Un superadmin peut lancer weapon_holsters_status puis weapon_holsters_reload en console serveur.")
	end
end

hook.Add("InitPostEntity", "WepHolster_RequestData", function()
	askTries = 0
	nextAsk = 0
	requestData()
end)

-- rechargement a chaud du fichier : LocalPlayer() est deja valide, on redemande
-- tout de suite au lieu d'attendre un "InitPostEntity" qui ne viendra pas
if IsValid(LocalPlayer()) then
	askTries = 0
	nextAsk = 0
	requestData()
end

----------------------------------------------------------------
-- Scan throttlé : crée/supprime les modèles (2 fois par seconde)
----------------------------------------------------------------

local nextScan = 0

-- LBDH : le balayage traitait les 50 joueurs d'un coup toutes les 0,5 s (finitions,
-- bodygroups, munitions, FindByClass pour chacun) : ~0,4 ms par image en moyenne a
-- l'heure de pointe, concentres en un pic. On traite maintenant un paquet de joueurs
-- par image (un dixieme de la liste, au moins 4) : le tour complet dure ~10 images et
-- reprend toutes les 0,5 s au plus tot ; le nettoyage reste par tour.
local fileJoueurs = {}
local parImage = 4

local function traiterJoueur(ply, info, holstered)
	if not (IsValid(ply) and ply:Alive() and not ply:IsDormant()) then return end

	local idx = ply:EntIndex()

	for _, class in ipairs(WepHolster.CarriedClasses(ply)) do
		local data = info[class]

		if data then
			holstered[idx] = holstered[idx] or {}

			if not IsValid(holstered[idx][class]) then
				holstered[idx][class] = createHolsterModel(class, data)
			end

			-- Repassé à chaque tour de garde, pas seulement à la création :
			-- le joueur peut changer de finition en cours de partie, et pour
			-- les autres joueurs l'entité arme n'est pas toujours arrivée au
			-- moment où l'on pose le modèle.
			local mdl = holstered[idx][class]

			-- mesure reprise si elle a manqué à la création (modèle pas encore
			-- chargé) : sans elle le placement retombe sur l'os nu
			if data.Auto and IsValid(mdl) and not mdl.WH_Spec then
				mdl.WH_Spec = measureModel(mdl, data.Model)
			end

			local wep = armeDe(ply, class)

			appliquerPersonnalisation(mdl, wep)
			appliquerMunitions(mdl, wep)
			cacherPiecesRechargement(mdl, class)

			-- retenue pour le dessin : la retrouver à chaque image coûterait
			if IsValid(mdl) then mdl.WH_Arme = wep end
		end
	end
end

hook.Add("Think", "WeaponHolster", function()
	local info = WepHolster.wepInfo
	local holstered = WepHolster.HolsteredWeps

	-- un paquet de joueurs par image, tant que le tour en cours n'est pas fini
	if #fileJoueurs > 0 then
		local actif = enabled()
		for _ = 1, parImage do
			local n = #fileJoueurs
			if n == 0 then break end
			local ply = fileJoueurs[n]
			fileJoueurs[n] = nil
			if actif then traiterJoueur(ply, info, holstered) end
		end
		return
	end

	local now = CurTime()

	if now < nextScan then return end

	nextScan = now + 0.5

	requestIfEmpty()

	if not enabled() then
		if next(WepHolster.HolsteredWeps) ~= nil then
			WepHolster.RemoveHolsters()
		end

		return
	end

	-- nouveau tour : la file des joueurs a traiter, par paquets
	fileJoueurs = player.GetAll()
	parImage = math.max(4, math.ceil(#fileJoueurs / 10))

	-- nettoyage : joueur parti/mort/dormant, arme perdue ou holster supprimé
	for idx, weps in pairs(holstered) do
		local ply = Entity(idx)
		local drop = not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply:IsDormant()
		local carried = not drop and WepHolster.CarriedSet(ply) or nil

		for class, mdl in pairs(weps) do
			if drop or not info[class] or not carried[class] then
				if IsValid(mdl) then mdl:Remove() end
				weps[class] = nil
			end
		end

		if next(weps) == nil then
			holstered[idx] = nil
		end
	end
end)

-- suppression immédiate quand un joueur quitte le PVS ou se déconnecte
hook.Add("EntityRemoved", "WeaponHolster_Cleanup", function(ent)
	if not ent:IsPlayer() then return end
	WepHolster.PlayerWeps[ent:EntIndex()] = nil
	local weps = WepHolster.HolsteredWeps[ent:EntIndex()]

	if not weps then return end

	for _, mdl in pairs(weps) do
		if IsValid(mdl) then mdl:Remove() end
	end

	WepHolster.HolsteredWeps[ent:EntIndex()] = nil
end)

----------------------------------------------------------------
-- Rendu
----------------------------------------------------------------

-- Calcule la position/l'angle monde d'une arme rengainée sur une entité.
-- Fonctionne sur un joueur comme sur un mannequin d'aperçu (DModelPanel),
-- ce qui permet à l'éditeur d'afficher exactement le rendu final.
-- spec = mesure du modèle (WepHolster.MeasureModel), requis en mode auto.
function WepHolster.GetTransform(ent, info, spec)
	if info.Auto and spec then
		local place = FAMILIES[info.Family] or FAMILIES.longgun
		local anchor, dir, out = place(ent, spec)

		if not anchor then return end

		local frameAng = dir:AngleEx(out)
		local off = info.BoneOffset and info.BoneOffset[1]
		local rot = info.BoneOffset and info.BoneOffset[2]

		if rot and (rot.p ~= 0 or rot.y ~= 0 or rot.r ~= 0) then
			frameAng:RotateAroundAxis(frameAng:Forward(), rot.p)
			frameAng:RotateAroundAxis(frameAng:Up(), rot.y)
			frameAng:RotateAroundAxis(frameAng:Right(), rot.r)
		end

		if off and (off.x ~= 0 or off.y ~= 0 or off.z ~= 0) then
			anchor = anchor + frameAng:Right() * off.x + frameAng:Forward() * off.y + frameAng:Up() * off.z
		end

		return LocalToWorld(spec.localPos, spec.corr, anchor, frameAng)
	end

	-- placement manuel : os + offset absolu
	local boneid = getBoneCached(ent, info.Bone)

	if not boneid then return end

	local matrix = ent:GetBoneMatrix(boneid)

	if not matrix then return end

	local pos = matrix:GetTranslation()
	local ang = matrix:GetAngles()
	local off = info.BoneOffset[1]
	local rot = info.BoneOffset[2]
	pos = pos + ang:Right() * off.x + ang:Forward() * off.y + ang:Up() * off.z
	ang:RotateAroundAxis(ang:Forward(), rot.p)
	ang:RotateAroundAxis(ang:Up(), rot.y)
	ang:RotateAroundAxis(ang:Right(), rot.r)

	return pos, ang
end

-- exposé pour l'éditeur (mesure d'un modèle d'arme déjà créé)
function WepHolster.MeasureModel(mdl, mdlpath)
	return measureModel(mdl, mdlpath)
end

-- Accessoires à modèle (lunette, feuillage, filet) : ARC9 sait déjà monter une arme
-- complète et la dessiner où on veut, c'est ce qu'il fait pour l'aperçu de son menu
-- de personnalisation. On lui demande la même chose à la place du holster plutôt que
-- de rejouer son montage.
--
-- Deux garde-fous. D'abord la distance : chaque arme ainsi dessinée se paie un jeu de
-- modèles (base + un par accessoire), ce qui compte quand trente joueurs sont en vue ;
-- au-delà, on retombe sur le modèle simple, qui garde sa finition. Ensuite le menu de
-- personnalisation : il travaille sur les mêmes modèles, on lui laisse la main.
local function dessinerAvecAccessoires(mdl, pos, ang)
	local wep = mdl.WH_Arme

	if not IsValid(wep) or not wep.ARC9 or not isfunction(wep.DrawCustomModel) then
		return false
	end

	if isfunction(wep.GetCustomize) and wep:GetCustomize() then return false end

	cv_acc = cv_acc or GetConVar("cl_weapon_holsters_accessoires")
	local portee = Portee(cv_acc, 800, 400)

	if portee <= 0 or EyePos():DistToSqr(pos) > portee * portee then return false end

	-- ARC9 sort de DrawCustomModel SANS RIEN DESSINER, et SANS lever d'erreur, dans
	-- deux cas (arc9_base/cl_drawmodel.lua) : son jeu de modèles est absent, il le
	-- reconstruit et rend la main (ligne 130) ; ou l'un des modèles du jeu n'est plus
	-- valide, il détruit tout le jeu et sort en plein milieu de la boucle (ligne 163).
	-- Un pcall qui réussit ne veut donc PAS dire qu'il a dessiné quelque chose.
	--
	-- Or ARC9 détruit son jeu (KillModel) à CHAQUE changement d'accessoire, donc à
	-- chaque fois qu'on pose un skin. On rendait « vrai » quand même, drawHolster
	-- s'arrêtait là, et l'arme disparaissait du dos le temps de la reconstruction
	-- (signalé le 08/10 : « des fois on ne voit pas les armes dans le dos quand je
	-- mets un skin »).
	--
	-- On ne peut pas se contenter de refuser quand le jeu est absent : c'est l'appel
	-- lui-même qui le construit. On appelle donc, mais on ne revendique le dessin que
	-- si le jeu était déjà là ET entier AVANT l'appel. Sinon le modèle simple prend
	-- cette image — il porte déjà la finition, il ne manque que les accessoires, et
	-- l'image suivante est complète.
	--
	-- Jeu PÉRIMÉ (signalé le 15/10 : « je change de camo, le dos garde l'arme de
	-- base ; si je la drop et la reprends, le camo apparaît, puis plus rien au
	-- changement suivant »). Changer d'accessoire appelle KillModel() SANS argument,
	-- qui détruit les modèles vue et monde mais PAS ce jeu-ci (KillModel(true)
	-- seulement, cl_model.lua). Le dos restait donc monté avec les accessoires du
	-- moment de sa construction. ModelVersion avance à chaque KillModel : s'il a
	-- bougé depuis la construction, on jette le jeu et ARC9 le remonte à jour.
	if wep.CModel and wep.WH_VersionJeu ~= wep.ModelVersion then
		pcall(wep.KillModel, wep, true)
	end

	local jeu = wep.CModel
	local pret = istable(jeu) and #jeu > 0

	if pret then
		for i = 1, #jeu do
			if not IsValid(jeu[i]) then
				pret = false

				break
			end
		end
	end

	-- ARC9 joue l'animation d'attente sur son modèle (cl_model.lua : ResetSequence
	-- sur la source de « idle »), alors que le modèle nu de l'armurerie reste dans
	-- sa pose par défaut. Sur un viewmodel, cette pose déplace l'arme par rapport à
	-- l'origine du modèle : les emplacements réglés à la main dans l'éditeur ne
	-- tombaient plus juste (signalé le 02/10, « ça modifie l'emplacement »).
	if pret and jeu[1]:GetSequence() ~= 0 then
		jeu[1]:ResetSequence(0)
	end

	-- Finition (signalé le 15/10 : Pièce d'apparat, Trempe des maîtres absentes du
	-- dos). DrawCustomModel ne pose les SubMaterial que sur le modèle MONDE
	-- (cl_drawmodel.lua, branche « mdl = self.WModel ») ; ce jeu-ci garde les
	-- matériaux d'origine, il fallait donc les poser nous-mêmes. Une fois par jeu :
	-- un changement de finition fait avancer ModelVersion, donc un jeu neuf.
	if pret and not jeu[1].WH_Materiaux then
		pcall(function()
			jeu[1]:SetMaterial(wep:GetProcessedValue("Material", true) or "")
			jeu[1].WH_Materiaux = poserMateriaux(jeu[1], wep)
		end)
	end

	-- Pièces de rechargement (signalé le 22/12 : des joueurs voyaient encore des
	-- cartouches dans le vide). Le correctif du 22/10 ne les cachait que sur le modèle
	-- simple et sur l'arme tenue. Ce jeu-ci, dessiné à moins de 800 u, passait à côté :
	-- ARC9 ne les y cache qu'une fois, à la construction, quand les os n'ont pas
	-- toujours leurs noms. D'où un défaut visible de près, et pas chez tout le monde.
	if pret and RealTime() >= (jeu[1].WH_PiecesProchain or 0) then
		-- Panzerfaust (24/12) : ARC9 monte ce jeu sans la tête tant que l'arme n'a jamais été
		-- sortie (LoadedRounds à 0). On la remontre si l'arme est chargée, comme de loin.
		if osRamene(jeu[1]) then appliquerMunitions(jeu[1], wep) end

		cacherPiecesRechargement(jeu[1], wep:GetClass())
		jeu[1].WH_PiecesProchain = jeu[1].WH_PiecesNommees and RealTime() + 0.5 or 0
	end

	local ok = pcall(wep.DrawCustomModel, wep, true, pos, ang)

	-- jeu (re)monté par cet appel : on retient la version qu'il reflète
	if not pret and wep.CModel then wep.WH_VersionJeu = wep.ModelVersion end

	return (ok and pret) and true or false
end

local function drawHolster(ply, mdl, info)
	local pos, ang = WepHolster.GetTransform(ply, info, mdl.WH_Spec)

	if not pos then return end

	if dessinerAvecAccessoires(mdl, pos, ang) then return end

	mdl:SetRenderOrigin(pos)
	mdl:SetRenderAngles(ang)
	mdl:DrawModel()
end

hook.Add("PostPlayerDraw", "WeaponHolster", function(ply, flags)
	-- LBDH : ARC9 a releve (arc9/client/cl_tpik.lua) des appels de PrePlayerDraw
	-- avec flags = 0, un par entite fusionnee au joueur (son arme en main). Un appel
	-- sans STUDIO_RENDER ne dessine pas le joueur : y dessiner les armes rangees les
	-- dessinerait une seconde fois dans l'image. Les vraies passes de rendu (vue,
	-- lunette, reflets, profondeur) portent toutes STUDIO_RENDER : rien ne change a
	-- l'ecran, et s'il n'y a pas de tels appels ce test ne coute rien.
	if flags and bit.band(flags, STUDIO_RENDER) == 0 then return end

	local weps = WepHolster.HolsteredWeps[ply:EntIndex()]

	if not weps or next(weps) == nil then return end
	if not enabled() then return end

	cv_dist = cv_dist or GetConVar("cl_weapon_holsters_distance")
	local maxdist = Portee(cv_dist, 3000, 1500)

	if maxdist > 0 and EyePos():DistToSqr(ply:GetPos()) > maxdist * maxdist then return end

	local active = ply:GetActiveWeapon()
	local activeclass = IsValid(active) and active:GetClass() or nil

	for class, mdl in pairs(weps) do
		if class ~= activeclass and IsValid(mdl) then
			local info = WepHolster.wepInfo[class]

			if info then
				drawHolster(ply, mdl, info)
			end
		end
	end
end)


--[[ Diagnostic (12/10) : « les camouflages ne se voient pas dans le dos » ------
    Une arme rangée peut rester d'origine pour trois raisons très différentes,
    et seule la machine du joueur peut dire laquelle :

      1. l'ENTITÉ de l'arme est introuvable chez lui (sans elle, ni finition ni
         accessoires : c'est toujours le cas pour l'arme rangée d'un AUTRE
         joueur, que le moteur ne lui envoie pas) ;
      2. la finition est posée mais ARC9 ne dessine pas l'arme complète, donc
         pas les accessoires à modèle — lunette, filet, feuillage, camouflage ;
      3. le dessin complet est coupé par la distance ou par le menu.

    « lbdh_holster_etat » en console donne les trois d'un coup, arme par arme.
]]
concommand.Add("lbdh_holster_etat", function()
	local ply = LocalPlayer()

	if not IsValid(ply) then return end

	cv_acc = cv_acc or GetConVar("cl_weapon_holsters_accessoires")

	print("=== lbdh_holster_etat ===")
	print(string.format("affichage actif : %s | portee accessoires : %s",
		tostring(enabled()), tostring(cv_acc and cv_acc:GetFloat())))

	local weps = WepHolster.HolsteredWeps[ply:EntIndex()] or {}
	local active = ply:GetActiveWeapon()
	local activeclass = IsValid(active) and active:GetClass() or ""
	local n = 0

	for _, w in ipairs(ply:GetWeapons()) do
		if IsValid(w) then
			local classe = w:GetClass()
			local mdl = weps[classe]
			local arme = IsValid(mdl) and mdl.WH_Arme or nil
			local jeu = IsValid(arme) and arme.CModel or nil
			local entier = istable(jeu) and #jeu > 0

			if entier then
				for i = 1, #jeu do
					if not IsValid(jeu[i]) then entier = false break end
				end
			end

			n = n + 1
			print(string.format("%-28s %s", classe,
				classe == activeclass and "(en main)" or ""))
			print(string.format("   modele range : %s | mesure : %s | materiaux retenus : %s",
				IsValid(mdl) and "oui" or "NON", IsValid(mdl) and tostring(mdl.WH_Spec ~= nil) or "-",
				IsValid(mdl) and tostring(mdl.WH_NbMateriaux) or "-"))
			print(string.format("   entite de l'arme : %s | ARC9 : %s",
				IsValid(arme) and "trouvee" or "INTROUVABLE",
				IsValid(arme) and tostring(arme.ARC9 == true) or "-"))
			print(string.format("   jeu de modeles ARC9 : %s (%d) -> arme complete dessinee : %s",
				istable(jeu) and "present" or "absent", istable(jeu) and #jeu or 0,
				entier and "OUI" or "non, modele simple"))

			if IsValid(arme) and isfunction(arme.GetProcessedValue) then
				local poses = {}

				for i = 0, 20 do
					local ok, v = pcall(arme.GetProcessedValue, arme, "SubMaterial" .. i, true)

					if ok and v then poses[#poses + 1] = i .. "=" .. tostring(v) end
				end

				print("   skins de l'arme : " .. (#poses > 0 and table.concat(poses, "  ") or "aucun"))
			end
		end
	end

	if n == 0 then print("   aucune arme sur toi") end

	print("Une ligne « INTROUVABLE » = l'arme n'existe pas chez toi.")
	print("« modele simple » = pas d'accessoires a modele (camouflage, filet, lunette).")
end)

