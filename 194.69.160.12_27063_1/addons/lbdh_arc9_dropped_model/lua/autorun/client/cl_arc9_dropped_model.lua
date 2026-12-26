-- oink.industries
-- lua source: addons/lbdh_arc9_dropped_model/lua/autorun/client/cl_arc9_dropped_model.lua
--[[
	LBDH - Modele correct pour les armes ARC9 posees au sol

	Probleme :
	Le /drop de DarkRP supprime la SWEP et la remplace par une entite
	"spawned_weapon" qui recopie weapon:GetModel() (voir
	gamemodes/darkrp/entities/weapons/weapon_cs_base2/sv_commands.lua).
	Les armes ARC9 declarent un WorldModel placeholder CS:S (w_rif_ak47,
	w_mach_m249para, w_snip_scout...) et affichent en realite leur viewmodel
	grace a MirrorVMWM. Sur l'entite droppee, plus aucun code ARC9 ne tourne :
	on voit donc l'AK47 / la M249 brute.

	Correctif :
	DarkRP expose le hook "onDrawSpawnedWeapon" (spawned_weapon/cl_init.lua).
	On y dessine le viewmodel ARC9 avec le WorldModelOffset de l'arme (memes
	calculs que SWEP:GetAttachmentPos dans arc9_base/cl_model.lua), et on
	empeche le rendu du placeholder.

	Uniquement client : l'entite, sa physique et son ramassage DarkRP ne
	changent pas, seul l'affichage est corrige.
]]--

if SERVER then
	AddCSLuaFile()
	return
end

local VEC0 = Vector(0, 0, 0)
local DEFAULT_ANG = Angle(-5, 0, 180) -- defaut ARC9 quand WorldModelOffset.Ang est absent

local models = {}   -- [entindex] = {ent = ent, mdl = csmodel}
local ignored = {}  -- [class] = true : classes non concernees (evite de refaire weapons.Get)
local infos = {}    -- [class] = {path, offset, bodygroups, skin}

----------------------------------------------------------------
-- Infos d'arme
----------------------------------------------------------------

local function getInfo(class)
	if ignored[class] then return end
	if infos[class] then return infos[class] end

	local swep = weapons.Get(class)

	if not swep or not swep.ARC9 or not swep.MirrorVMWM then
		ignored[class] = true
		return
	end

	local path = swep.WorldModelMirror or swep.ViewModel

	if not isstring(path) or path == "" or not util.IsValidModel(path) then
		ignored[class] = true
		return
	end

	local off = istable(swep.WorldModelOffset) and swep.WorldModelOffset or {}

	local info = {
		path = path,
		pos = off.Pos or VEC0,
		ang = off.Ang or DEFAULT_ANG,
		scale = off.Scale or 1,
		bodygroups = swep.DefaultBodygroups,
		skin = swep.DefaultSkin,
	}

	infos[class] = info

	return info
end

----------------------------------------------------------------
-- Modele clientside
----------------------------------------------------------------

local function applyBodygroups(mdl, str)
	if not isstring(str) then return end

	for i = 1, #str do
		mdl:SetBodygroup(i - 1, tonumber(string.sub(str, i, i)) or 0)
	end
end

local function createModel(info)
	local mdl = ClientsideModel(info.path, RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return end

	mdl:SetNoDraw(true)
	mdl:SetSkin(info.skin or 0)
	applyBodygroups(mdl, info.bodygroups)

	-- pose de repos, comme ARC9 le fait pour son world model
	local seq = mdl:LookupSequence("idle")
	if seq and seq >= 0 then mdl:ResetSequence(seq) end

	if info.scale ~= 1 then
		local m = Matrix()
		m:Scale(Vector(1, 1, 1) * info.scale)
		mdl:EnableMatrix("RenderMultiply", m)
	end

	return mdl
end

local function getModel(ent, info)
	local id = ent:EntIndex()
	local entry = models[id]

	if entry and entry.ent == ent and IsValid(entry.mdl) then
		return entry.mdl
	end

	if entry then SafeRemoveEntity(entry.mdl) end

	local mdl = createModel(info)
	if not mdl then return end

	models[id] = {ent = ent, mdl = mdl}

	return mdl
end

----------------------------------------------------------------
-- Pieces de rechargement (23/10)
----------------------------------------------------------------

-- Le modele « mains » garde hors champ, a 40-130 u de l'arme, la lame-chargeur et
-- ses cartouches, la cartouche de rechargement et les balles du menu : au sol elles
-- flottaient dans le vide derriere l'arme. Meme liste que arc9_base/sh_bodygroups.lua
-- et lbdh_weapon_holster. Masquees en ecrasant leurs matrices juste avant le dessin.
local PIECES = {
	"stripper", "reload_round", "round_blank", "menu_?rounds", "menu_bullets",
	"^clip_gl$", "^gl_round$", "^clip_%d+_rounds$",
}
local ZERO = Vector(0, 0, 0)

-- Liste par modele. Vide = pas definitive : juste apres sa creation, le modele a ses
-- os mais pas encore leurs noms (constate le 22/10) ; on la refait chaque seconde.
local function piecesDe(mdl)
	local liste = mdl.LBDH_Pieces
	if liste and (#liste > 0 or CurTime() < (mdl.LBDH_PiecesT or 0)) then return liste end

	local n = mdl:GetBoneCount() or 0
	local cachees = {}
	liste = {}

	for i = 0, n - 1 do
		local nom = string.lower(mdl:GetBoneName(i) or "")
		local parent = mdl:GetBoneParent(i)
		local piece = parent and parent >= 0 and cachees[parent]

		if not piece then
			for _, motif in ipairs(PIECES) do
				if string.find(nom, motif) then piece = true break end
			end
		end

		if piece then
			cachees[i] = true
			liste[#liste + 1] = i
		end
	end

	mdl.LBDH_Pieces = liste
	mdl.LBDH_PiecesT = CurTime() + 1

	return liste
end

local function cacherPieces(mdl)
	for _, i in ipairs(piecesDe(mdl)) do
		local m = mdl:GetBoneMatrix(i)

		if m then
			m:Scale(ZERO)
			mdl:SetBoneMatrix(i, m)
		end
	end
end

----------------------------------------------------------------
-- Rendu
----------------------------------------------------------------

-- Reprend SWEP:GetAttachmentPos (arc9_base/cl_model.lua) pour le modele de
-- base du world model : offset applique dans le repere de l'entite, puis
-- rotation axe par axe.
local function placeModel(mdl, ent, info)
	local bpos, bang = ent:GetPos(), ent:GetAngles()
	local off = info.pos * info.scale

	local apos = bpos
		+ bang:Forward() * off.x
		+ bang:Right() * off.y
		+ bang:Up() * off.z

	local aang = Angle(bang)
	local f, r, u = aang:Forward(), aang:Right(), aang:Up()

	aang:RotateAroundAxis(f, info.ang.r)
	aang:RotateAroundAxis(r, info.ang.p)
	aang:RotateAroundAxis(u, info.ang.y)

	mdl:SetPos(apos)
	mdl:SetAngles(aang)
	mdl:SetRenderOrigin(apos)
	mdl:SetRenderAngles(aang)
	mdl:SetupBones()
end

-- Compteur "x2, x3..." des shipments : DarkRP le dessine dans ENT:Draw, or on
-- coupe ce Draw. On le refait ici a l'identique.
local color_red = Color(140, 0, 0, 100)

local function drawAmount(ent)
	local amount = ent:Getamount()
	if not amount or amount <= 1 then return end

	local pos = ent:GetPos()
	local ang = ent:GetAngles()
	local text = DarkRP.getPhrase("amount") .. amount

	surface.SetFont("HUDNumber5")
	local w = surface.GetTextSize(text)

	ang:RotateAroundAxis(ang:Forward(), 90)

	cam.Start3D2D(pos + ang:Up(), ang, 0.11)
		draw.WordBox(2, 0, -40, text, "HUDNumber5", color_red, color_white)
	cam.End3D2D()

	ang:RotateAroundAxis(ang:Right(), 180)

	cam.Start3D2D(pos + ang:Up() * 3, ang, 0.11)
		draw.WordBox(2, -w, -40, text, "HUDNumber5", color_red, color_white)
	cam.End3D2D()
end

hook.Add("onDrawSpawnedWeapon", "LBDH_ARC9_DroppedModel", function(ent)
	if not IsValid(ent) then return end

	local class = ent:GetWeaponClass()
	if not isstring(class) or class == "" then return end

	local info = getInfo(class)
	if not info then return end -- pas une arme ARC9 mirroir : rendu DarkRP normal

	-- L'ombre, elle, ne passe pas par ENT:Draw : le moteur la projette depuis le
	-- VRAI modèle de l'entité, c'est-à-dire le placeholder CS:S. Une Springfield
	-- posée au sol avait donc l'ombre d'un Scout (signalé le 08/10). On la coupe :
	-- le modèle que l'on dessine est en NoDraw, il n'en projette pas non plus.
	if not ent.LBDH_SansOmbre then
		ent.LBDH_SansOmbre = true

		ent:DrawShadow(false)
	end

	local mdl = getModel(ent, info)
	if not mdl then return end

	placeModel(mdl, ent, info)
	cacherPieces(mdl)
	mdl:DrawModel()

	drawAmount(ent)

	return true -- empeche le rendu du placeholder (w_rif_ak47 & co)
end)

----------------------------------------------------------------
-- Nettoyage
----------------------------------------------------------------

hook.Add("EntityRemoved", "LBDH_ARC9_DroppedModel_Clean", function(ent)
	local id = ent:EntIndex()
	local entry = models[id]

	if entry and entry.ent == ent then
		SafeRemoveEntity(entry.mdl)
		models[id] = nil
	end
end)

-- filet de securite : EntityRemoved peut manquer un cas (changement de map,
-- entite hors PVS supprimee cote serveur)
timer.Create("LBDH_ARC9_DroppedModel_GC", 10, 0, function()
	for id, entry in pairs(models) do
		if not IsValid(entry.ent) or entry.ent:GetClass() ~= "spawned_weapon" then
			SafeRemoveEntity(entry.mdl)
			models[id] = nil
		end
	end
end)

hook.Add("OnReloaded", "LBDH_ARC9_DroppedModel_Reload", function()
	for id, entry in pairs(models) do
		SafeRemoveEntity(entry.mdl)
		models[id] = nil
	end

	ignored = {}
	infos = {}
end)

