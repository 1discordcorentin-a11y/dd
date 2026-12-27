-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/client/mods.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local ENTITY, WEAPON = FindMetaTable("Entity"), FindMetaTable("Weapon")
local GetTable = ENTITY.GetTable

--[[Thanks to Clavus.  Like seriously, SCK was brilliant. Even though you didn't include a license anywhere I could find, it's only fit to credit you.]]
--

local vector_origin = Vector()
local GetBoneOrientationBase -- SWEP:GetBoneOrientation de ce fichier (plus bas) ; SUNSET PERF 30/10/2026 : declaree ici, aussi lue par VMOrientation

-- SUNSET PERF 28/10/2026 : capture client du 28/10 (65-70 joueurs) : DrawWorldModel des armes TFA
-- ~310 Ko/s au total (arx160 155 Ko/s, l85a2 82 Ko/s = ~5 Ko par dessin), surtout des Vector
-- intermediaires. pos + ang:Forward() * x + ang:Right() * y + ang:Up() * z creait 9 Vector, il en
-- reste 3 : memes operations (float) dans le meme ordre, resultat identique.
-- ATTENTION : pos est modifie, a n'utiliser que sur un Vector neuf (GetTranslation, GetAttachment...).
local function AddLocalOffset(pos, ang, x, y, z)
	local off = ang:Forward()
	off:Mul(x)
	pos:Add(off)

	off = ang:Right()
	off:Mul(y)
	pos:Add(off)

	off = ang:Up()
	off:Mul(z)
	pos:Add(off)

	return pos
end

-- SUNSET PERF 30/10/2026 : comme AddLocalOffset, mais le vecteur Haut de ang est rendu intact
-- (2e valeur). Les appelants s'en servent pour leur 1re rotation, RotateAroundAxis(ang:Up(), ...)
-- faite juste apres, ang pas encore modifie : meme axe, un Vector de moins. Memes operations
-- (float) dans le meme ordre sur pos. Meme ATTENTION que AddLocalOffset : pos est modifie.
local function AddLocalOffsetU(pos, ang, x, y, z)
	local off = ang:Forward()
	off:Mul(x)
	pos:Add(off)

	off = ang:Right()
	off:Mul(y)
	pos:Add(off)

	local up = ang:Up()
	off:Set(up)
	off:Mul(z)
	pos:Add(off)

	return pos, up
end

-- SUNSET PERF 30/10/2026 : meme principe que WMECles (plus bas) pour les elements du viewmodel :
-- "ViewModelElements.<nom>.active" etc. construites une fois par nom (avant : 3 a 5 concatenations
-- par element et par image). Memes chaines, memes lectures.
local vme_cles = {}

local function VMECles(name)
	local c = vme_cles[name]

	if not c then
		local base = "ViewModelElements." .. name
		c = { active = base .. ".active", material = base .. ".material", skin = base .. ".skin", materials = base .. ".materials", base = base, bodygroup = {} }
		vme_cles[name] = c
	end

	return c
end

local function VMECleBodygroup(c, b)
	local k = c.bodygroup[b]

	if not k then
		k = c.base .. ".bodygroup." .. b
		c.bodygroup[b] = k
	end

	return k
end

-- SUNSET PERF 29/10/2026 : cles de stat des elements du modele monde ("WorldModelElements.<nom>.active",
-- ".material", ".skin", ".bodygroup.<n>") construites une fois par nom, au lieu de 3 a 6 concatenations
-- par element et par dessin (12 elements sur l'arx160). Memes chaines, memes lectures.
local wme_cles = {}

local function WMECles(name)
	local c = wme_cles[name]

	if not c then
		local base = "WorldModelElements." .. name
		c = { active = base .. ".active", material = base .. ".material", skin = base .. ".skin", materials = base .. ".materials", base = base, bodygroup = {} }
		wme_cles[name] = c
	end

	return c
end

local function WMECleBodygroup(c, b)
	local k = c.bodygroup[b]

	if not k then
		k = c.base .. ".bodygroup." .. b
		c.bodygroup[b] = k
	end

	return k
end

--[[
Function Name:  InitMods
Syntax: self:InitMods().  Should be called only once for best performance.
Returns:  Nothing.
Notes:  Creates the VElements and WElements table, and sets up mods.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:InitMods()
	local self2 = GetTable(self)
	--Create a new table for every weapon instance.
	self2.SWEPConstructionKit = true

	self2.ViewModelElements = self2.CPTbl(self, self2.ViewModelElements)
	self2.WorldModelElements = self2.CPTbl(self, self2.WorldModelElements)
	self2.ViewModelBoneMods = self2.CPTbl(self, self2.ViewModelBoneMods)

	-- i have no idea how this gonna behave without that with SWEP Construction kit
	-- so we gonna leave this thing alone and precache everything
	self2.CreateModels(self, self2.ViewModelElements, true) -- create viewmodels
	self2.CreateModels(self, self2.WorldModelElements) -- create worldmodels

	--Build the bones and such.
	if self2.OwnerIsValid(self) then
		local vm = self2.OwnerViewModel

		if IsValid(vm) then
			--self:ResetBonePositions(vm)
			if (self2.ShowViewModel == nil or self2.ShowViewModel) then
				vm:SetColor(Color(255, 255, 255, 255))
				--This hides the viewmodel, FYI, lol.
			else
				vm:SetMaterial("Debug/hsv")
			end
		end
	end
end

--[[
Function Name:  UpdateProjectedTextures
Syntax: self:UpdateProjectedTextures().  Automatically called already.
Returns:  Nothing.
Notes:  This takes care of our flashlight and laser.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--

function SWEP:UpdateProjectedTextures(view)
	local self2 = GetTable(self)
	self2.DrawLaser(self, view)
	self2.DrawFlashlight(self, view)
end

local ShouldSkipVMDraw = TFA.ShouldSkipVMDraw

--[[
Function Name:  ViewModelDrawn
Syntax: self:ViewModelDrawn().  Automatically called already.
Returns:  Nothing.
Notes:  This draws the mods.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:PreDrawViewModel(vm, wep, ply, flags)
	if ShouldSkipVMDraw(vm, wep, flags) then return end

	local self2 = GetTable(self)
	self2.ProcessBodygroups(self)

	--vm:SetupBones()

	if self2.GetHidden(self) then
		render.SetBlend(0)
	end
end

SWEP.CameraAttachmentOffsets = {{"p", 0}, {"y", 0}, {"r", 0}}
SWEP.CameraAttachment = nil
SWEP.CameraAttachments = {"camera", "attach_camera", "view", "cam", "look"}
SWEP.CameraAngCache = nil
local tmpvec = Vector(0, 0, -2000)

do
	local reference_table

	local function rendersorter(a, b)
		local ar, br = reference_table[a], reference_table[b]

		if ar == br then
			return a > b
		end

		return ar > br
	end

	local function inc_references(lookup, name, entry, output, level)
		output[name] = (output[name] or 0) + level
		local elemother = lookup[entry.rel]

		if elemother then
			inc_references(lookup, entry.rel, elemother, output, level + 1)
		end
	end

	function SWEP:RebuildModsRenderOrder()
		local self2 = GetTable(self)
		self2.vRenderOrder = {}
		self2.wRenderOrder = {}
		self2.VElementsBodygroupsCache = {}
		self2.WElementsBodygroupsCache = {}

		local ViewModelElements = self2.GetStatRaw(self, "ViewModelElements", TFA.LatestDataVersion) or {}
		local WorldModelElements = self2.GetStatRaw(self, "WorldModelElements", TFA.LatestDataVersion) or {}

		if istable(ViewModelElements) then
			local target = self2.vRenderOrder
			reference_table = {}

			for k, v in pairs(ViewModelElements) do
				if v.type == "Model" then
					table.insert(target, k)
					inc_references(ViewModelElements, k, v, reference_table, 10000)
				elseif v.type == "Sprite" or v.type == "Quad" or v.type == "Bodygroup" then
					table.insert(target, k)
					inc_references(ViewModelElements, k, v, reference_table, 1)
				end
			end

			table.sort(target, rendersorter)
		end

		if istable(WorldModelElements) then
			local target2 = self2.wRenderOrder
			reference_table = {}

			for k, v in pairs(WorldModelElements) do
				if v.type == "Model" then
					table.insert(target2, 1, k)
					inc_references(WorldModelElements, k, v, reference_table, 10000)
				elseif v.type == "Sprite" or v.type == "Quad" or v.type == "Bodygroup" then
					table.insert(target2, k)
					inc_references(WorldModelElements, k, v, reference_table, 1)
				end
			end

			table.sort(target2, rendersorter)
		end

		return self2.vRenderOrder, self2.wRenderOrder
	end
end

function SWEP:RemoveModsRenderOrder()
	self.vRenderOrder = nil
end

local drawfn, drawself, fndrawpos, fndrawang, fndrawsize

local function dodrawfn()
	drawfn(drawself, fndrawpos, fndrawang, fndrawsize)
end

local next_setup_bones = 0

function TFA._IncNextSetupBones()
	next_setup_bones = next_setup_bones + 1
end

function TFA._GetNextSetupBones()
	return next_setup_bones
end

local mirror_scale = Vector(1, -1, 1)

local mirror = Matrix()

--[[
Function Name:  DrawWorldModel
Syntax: self:DrawWorldModel().  Automatically called already.
Returns:  Nothing.
Notes:  This draws the world model, plus its attachments.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
-- SUNSET PERF 22/12/2026 : le dessin de l'arme vue de l'exterieur est refait autour d'un PLAN par arme.
-- Avant, chaque dessin relisait tout : peau, matieres, bodygroups, os modifies, place dans la main, laser, lampe, puis pour chaque
-- accessoire son etat, sa matiere, sa peau, ses bodygroups et son parent (arx160 equipee : 0,57 ms par dessin a la capture du 21/12).
-- Rien de tout ca ne bouge d'une image a l'autre. Le plan retient ce qu'il y a a dessiner ; il est refait des qu'une stat, un
-- accessoire, un skin, le porteur ou son modele change (memes marqueurs que le cache des stats), et au moins toutes les 0,5 s.
-- Entre deux, un dessin = poser l'arme dans la main, la dessiner, poser et dessiner chaque accessoire.
-- Le squelette du porteur n'est plus recalcule de force deux fois par dessin (SetupBones + InvalidateBoneCache) : GetBonePosition
-- le met a jour s'il ne l'est pas deja (verifie en jeu, bots en mouvement et ombres coupees : meme position au millieme d'unite).
local PLAN_DUREE = 0.5

local ENTITY = FindMetaTable("Entity")
local GetTable, GetOwner, EstValide = ENTITY.GetTable, ENTITY.GetOwner, ENTITY.IsValid
local GetPos, GetModel, GetBonePosition, GetAttachment = ENTITY.GetPos, ENTITY.GetModel, ENTITY.GetBonePosition, ENTITY.GetAttachment
local GetBoneMatrix, SetupBones = ENTITY.GetBoneMatrix, ENTITY.SetupBones
local LookupBone, LookupAttachment = ENTITY.LookupBone, ENTITY.LookupAttachment
local SetPos, SetAngles, DrawModel = ENTITY.SetPos, ENTITY.SetAngles, ENTITY.DrawModel
local SetRenderOrigin, SetRenderAngles, InvalidateBoneCache = ENTITY.SetRenderOrigin, ENTITY.SetRenderAngles, ENTITY.InvalidateBoneCache
local GetModelScale, SetModelScale, GetSkin, SetSkin = ENTITY.GetModelScale, ENTITY.SetModelScale, ENTITY.GetSkin, ENTITY.SetSkin
local LocalPlayer, EyePos, RealTime, FrameNumber, LocalToWorld = LocalPlayer, EyePos, RealTime, FrameNumber, LocalToWorld
local SetBlend, SetColorModulation = render.SetBlend, render.SetColorModulation

local MAIN = "ValveBiped.Bip01_R_Hand"

-- SUNSET PERF 24/09/2026 : au-dela d'une certaine distance, l'arme d'un AUTRE joueur est dessinee sans ses accessoires, son laser
-- ni sa lampe. cl_tfa_perf_wmodel_distance (cree par sunseteasy_armes/autorun/cl_tfa_performance.lua, 1500 u, 0 = jamais).
-- SUNSET PERF 22/12/2026 : cl_tfa_perf_accessoires (900 u, 0 = regle coupee) tient compte du zoom : a 900 u sans lunette, un viseur
-- fait 3 pixels ; la vue zoomee la repousse d'autant. En visant, en Ultra (3000 u) ou regle coupee, seule la distance choisie dans
-- les reglages compte (une lunette a sa propre vue, son zoom n'est pas connu ici).
local cvLoin, cvAccessoires = nil, CreateClientConVar("cl_tfa_perf_accessoires", "900", true, false, "Distance d'affichage des accessoires sur les armes des autres joueurs (0 = regle coupee)")
local iSeuil, nSeuil = -1, 0

local function SunsetWorldModelIsFar(ply)
	if ply == LocalPlayer() then return false end

	local image = FrameNumber()

	if image ~= iSeuil then
		iSeuil = image
		cvLoin = cvLoin or GetConVar("cl_tfa_perf_wmodel_distance")

		local dist = cvLoin and cvLoin:GetFloat() or 1500
		local acc = cvAccessoires:GetFloat()
		local arme = LocalPlayer():GetActiveWeapon()

		if dist <= 0 then
			dist, acc = math.huge, 0
		elseif dist > 1500 or EstValide(arme) and (GetTable(arme).IronSightsProgressUnpredicted or 0) > 0.5 then
			acc = 0
		end

		if acc > 0 then
			dist = math.min(dist, acc) / math.tan(math.rad(math.Clamp(TFA.SunsetFOV or 90, 5, 140)) * 0.5)
		end

		nSeuil = dist * dist
	end

	return EyePos():DistToSqr(GetPos(ply)) > nSeuil
end

-- pos + Avant * x + Droite * y + Haut * z puis les trois rotations (Haut, Droite, Avant), sous forme de position et d'angle locaux :
-- LocalToWorld fait le meme calcul en un appel (avant : 3 vecteurs d'axe, 2 axes de rotation et 9 operations par dessin)
local function DecalageLocal(x, y, z, haut, droite, avant)
	local ang = Angle(0, 0, 0)
	ang:RotateAroundAxis(ang:Up(), haut)
	ang:RotateAroundAxis(ang:Right(), droite)
	ang:RotateAroundAxis(ang:Forward(), avant)

	return Vector(x, -y, z), ang
end

-- GetBonePosition ne connait que les os utilises par une zone de degats ou un point d'attache (sinon il rend la place de l'entite).
-- Controle en meme temps que le plan : si l'os n'en fait pas partie, on garde l'ancien calcul (squelette refait, puis matrice).
local function OsSur(ent, os)
	SetupBones(ent)
	local m, pos = GetBoneMatrix(ent, os), GetBonePosition(ent, os)

	return m ~= nil and pos ~= nil and pos:DistToSqr(m:GetTranslation()) < 0.0001
end

local function PlaceOs(ent, os, sur)
	if sur then return GetBonePosition(ent, os) end

	SetupBones(ent)
	InvalidateBoneCache(ent)
	local m = GetBoneMatrix(ent, os)

	if m then return m:GetTranslation(), m:GetAngles() end

	return GetBonePosition(ent, os)
end

local tMains = {} -- modele de joueur -> {os de la main droite, os sur}

local function MainDe(ply)
	local modele = GetModel(ply) or ""
	local d = tMains[modele]
	if d then return d.os, d.sur end

	local os = LookupBone(ply, MAIN)
	if not os then return end

	local sur = OsSur(ply, os)
	if not GetBoneMatrix(ply, os) then return os, false end -- squelette pas encore pret : controle au plan suivant

	tMains[modele] = {os = os, sur = sur}

	return os, sur
end

local function PlanValable(self2, plan, ply, t)
	return plan and t < plan.fin and plan.gen == self2.SunsetStatsL and plan.ordre == self2.wRenderOrder and plan.mat == self2.MaterialCached_W
		and plan.sck == self2.SCKMaterialCached_W and plan.peauStat == self2.Skin and plan.ply == ply and plan.modele == (plan.valide and GetModel(ply))
end

-- tout ce qui ne depend pas de l'image : peau, matieres, bodygroups, os modifies, place dans la main
local WorldModelOffsetUpdateBase

local function PlanPreparer(self, self2, ply, valide, t)
	local plan = self2.SunsetPlanWM

	if not plan then
		plan = {}
		self2.SunsetPlanWM = plan
	end

	local skinStat = self2.GetStatL(self, "Skin")

	if isnumber(skinStat) and GetSkin(self) ~= skinStat then
		SetSkin(self, skinStat)
	end

	if not self2.MaterialCached_W and self2.GetStatL(self, "MaterialTable_W") then
		self2.MaterialCached_W = {}
		self:SetSubMaterial()

		local collectedKeys = table.GetKeys(self2.GetStatL(self, "MaterialTable_W"))
		table.Merge(collectedKeys, table.GetKeys(self2.GetStatL(self, "MaterialTable")))

		for _, k in ipairs(collectedKeys) do
			if (k == "BaseClass") then goto CONTINUE end

			local v = self2.GetStatL(self, "MaterialTable_W")[k]

			if not self2.MaterialCached_W[k] then
				self:SetSubMaterial(k - 1, v)
				self2.MaterialCached_W[k] = true
			end

			::CONTINUE::
		end
	end

	-- elements de type "Bodygroup" : simples valeurs, lues par ProcessBodygroups juste apres
	local WorldModelElements = self2.GetStatRaw(self, "WorldModelElements", TFA.LatestDataVersion)

	if WorldModelElements then
		if not self2.wRenderOrder then
			self2.RebuildModsRenderOrder(self)
		end

		for index = 1, #self2.wRenderOrder do
			local name = self2.wRenderOrder[index]
			local element = WorldModelElements[name]

			if element and element.type == "Bodygroup" and element.index and element.value_active then
				self2.WorldModelBodygroups[element.index] = self2.GetStatL(self, WMECles(name).active) and element.value_active or (element.value_inactive or 0)
			end
		end
	end

	self2.ProcessBodygroups(self)
	self2.UpdateWMBonePositions(self)

	-- place de l'arme dans la main
	plan.main = nil
	plan.decalageBase = self2.WorldModelOffsetUpdate == WorldModelOffsetUpdateBase

	if plan.decalageBase then
		local WorldModelOffset = self2.GetStatRawL(self, "WorldModelOffset")

		if not valide then
			SetRenderOrigin(self, nil)
			SetRenderAngles(self, nil)

			if WorldModelOffset and WorldModelOffset.Scale then
				SetModelScale(self, WorldModelOffset.Scale, 0)
			end
		elseif WorldModelOffset and WorldModelOffset.Pos and WorldModelOffset.Ang then
			local os, sur = MainDe(ply)

			if os then
				local opos, oang = WorldModelOffset.Pos, WorldModelOffset.Ang

				plan.main, plan.mainSure = os, sur
				plan.lpos, plan.lang = DecalageLocal(opos.Forward, opos.Right, opos.Up, oang.Up, oang.Right, oang.Forward)
				plan.echelle = WorldModelOffset.Scale or 1
				SetModelScale(self, plan.echelle, 0)
				plan.echelleLue = GetModelScale(self)
			end
		end
	end

	plan.gen, plan.ordre, plan.mat, plan.sck, plan.peauStat = self2.SunsetStatsL, self2.wRenderOrder, self2.MaterialCached_W, self2.SCKMaterialCached_W, self2.Skin
	plan.ply, plan.valide, plan.modele = ply, valide, valide and GetModel(ply)
	plan.peau = isnumber(skinStat) and skinStat or nil
	plan.elements = nil -- refaits au premier dessin de pres
	plan.fin = t + PLAN_DUREE

	return plan
end

local FUSION, SIMPLE, RELATIF, SPRITE, QUAD = 1, 2, 3, 4, 5

-- les accessoires a dessiner : matiere, peau, bodygroups et parent sont poses ici, une fois
local function PlanElements(self, self2, plan, ply, valide)
	local L, n, lectures, parNom = {}, 0, {}, {}
	plan.elements, plan.n, plan.lireArme = L, 0, false

	local WorldModelElements = self2.GetStatRaw(self, "WorldModelElements", TFA.LatestDataVersion)

	if WorldModelElements then
		if not self2.SCKMaterialCached_W then
			self2.SCKMaterialCached_W = {}
			plan.sck = self2.SCKMaterialCached_W
		end

		local osBase = self2.GetBoneOrientation == GetBoneOrientationBase

		for index = 1, #self2.wRenderOrder do
			local name = self2.wRenderOrder[index]
			local element = WorldModelElements[name]

			if not element then
				self2.RebuildModsRenderOrder(self) -- nouvelle liste : le plan sera refait au dessin suivant
				break
			end

			if element.type == "Bodygroup" or element.hide then goto CONTINUE end

			local cles = WMECles(name)
			if self2.GetStatL(self, cles.active) == false then goto CONTINUE end

			self2.PrecacheElement(self, element, true)

			local model = element.curmodel
			local genre

			if element.type == "Model" and IsValid(model) then
				genre = element.bonemerge and FUSION or SIMPLE

				local material = self2.GetStatL(self, cles.material)

				if not material or material == "" then
					model:SetMaterial("")
				elseif model:GetMaterial() ~= material then
					model:SetMaterial(material)
				end

				local skin = self2.GetStatL(self, cles.skin)

				if skin and skin ~= model:GetSkin() then
					model:SetSkin(skin)
				end

				if not self2.SCKMaterialCached_W[name] then
					self2.SCKMaterialCached_W[name] = true

					local materialtable = self2.GetStatL(self, cles.materials, {})
					local entmats = table.GetKeys(model:GetMaterials())

					for _, k in ipairs(entmats) do
						model:SetSubMaterial(k - 1, materialtable[k] or "")
					end
				end

				if not self2.WElementsBodygroupsCache[index] then
					self2.WElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
				end

				if self2.WElementsBodygroupsCache[index] then
					for _b = 0, self2.WElementsBodygroupsCache[index] do
						local newbg = self2.GetStatL(self, WMECleBodygroup(cles, _b), 0) -- names are not supported, use overridetable

						if model:GetBodygroup(_b) ~= newbg then
							model:SetBodygroup(_b, newbg)
						end
					end
				end

				if element.bonemerge then
					if element.rel and WorldModelElements[element.rel] and IsValid(WorldModelElements[element.rel].curmodel) and WorldModelElements[element.rel].bone ~= "oof" then
						element.parModel = WorldModelElements[element.rel].curmodel
					else
						element.parModel = self
					end

					if model:GetParent() ~= element.parModel then
						model:SetParent(element.parModel)
					end

					if not model:IsEffectActive(EF_BONEMERGE) then
						model:AddEffects(EF_BONEMERGE)
						model:SetLocalPos(vector_origin)
						model:SetLocalAngles(angle_zero)
					end
				elseif model:IsEffectActive(EF_BONEMERGE) then
					model:RemoveEffects(EF_BONEMERGE)
					model:SetParent(nil)
				end
			elseif element.type == "Sprite" and element.spritemat then
				genre = SPRITE
			elseif element.type == "Quad" and element.draw_func then
				genre = QUAD
			else
				goto CONTINUE
			end

			local bone_ent = (valide and ply:LookupBone(element.bone or MAIN)) and ply or self
			local e = {genre = genre, element = element, model = model, ent = bone_ent}

			if genre ~= FUSION then
				if genre ~= SPRITE then
					e.lpos, e.lang = DecalageLocal(element.pos.x, element.pos.y, element.pos.z, element.angle.y, element.angle.p, element.angle.r)
				else
					e.lpos, e.lang = Vector(element.pos.x, -element.pos.y, element.pos.z), Angle(0, 0, 0)
				end
			end

			-- os ou point d'attache lu par cet accessoire (les memes que GetBoneOrientation). Un accessoire place par rapport a un
			-- autre (rel) sans fusion garde le calcul complet.
			if osBase and (element.bonemerge or not element.rel or element.rel == "") then
				local att = element.attachment ~= nil
				local id

				if att then
					id = bone_ent:LookupAttachment(element.bone and element.attachment or MAIN)
				else
					id = bone_ent:LookupBone(element.bone or MAIN) or 0
				end

				if id and id ~= -1 then
					for i = 1, #lectures do
						local l = lectures[i]
						if l.ent == bone_ent and l.att == att and l.id == id then e.lecture = l break end
					end

					if not e.lecture then
						e.lecture = {ent = bone_ent, att = att, id = id, arme = bone_ent == self, sur = bone_ent ~= self and not att and OsSur(bone_ent, id)}
						lectures[#lectures + 1] = e.lecture
						if bone_ent == self then plan.lireArme = true end
					end
				elseif genre ~= FUSION then
					goto CONTINUE
				end
			else
				e.elements = WorldModelElements
			end

			n = n + 1
			L[n] = e
			parNom[name] = e

			::CONTINUE::
		end
	end

	-- un accessoire qui en porte d'autres : le moteur a pu calculer ses os plus tot dans l'image, a la place de l'image d'avant
	-- (l'USP de Noel etait dessinee avec une image de retard sur la main). Ses os sont refaits a chaque dessin, une fois en place.
	for i = 1, n do
		local rel = L[i].element.rel
		local parent = rel and parNom[rel]
		if parent then parent.porte = true end
	end

	plan.n = n
	plan.laser, plan.laserAtt = self2.SunsetLaserAttache(self, self2)
	plan.lampe = self2.SunsetLampeAttache(self, self2) ~= nil
end

local iTour = 0

-- position d'un os ou d'un point d'attache, lue une fois par dessin (les accessoires fusionnes lisent tous le meme os de l'arme)
local function LireOs(l)
	if l.tour ~= iTour then
		l.tour = iTour
		l.pos, l.ang = nil, nil

		if l.att then
			local a = GetAttachment(l.ent, l.id)
			if a then l.pos, l.ang = a.Pos, a.Ang end
		elseif l.arme then
			local m = GetBoneMatrix(l.ent, l.id) -- os de l'arme : calcules en tete de DessinerElements et de DessinerVue
			if m then l.pos, l.ang = m:GetTranslation(), m:GetAngles() end
		else
			l.pos, l.ang = PlaceOs(l.ent, l.id, l.sur)
		end

		if not l.pos then
			l.pos, l.ang = Vector(0, 0, 0), Angle(0, 0, 0)
		end

		if l.flip then l.ang.r = -l.ang.r end -- modele en main en miroir (ViewModelFlip)
	end

	return l.pos, l.ang
end

-- rend faux si un modele a disparu depuis le plan (arme rangee puis ressortie) : voir DessinerPlan
local function DessinerElements(self, self2, plan)
	local L = plan.elements

	iTour = iTour + 1
	SetColorModulation(1, 1, 1)
	SetBlend(1)

	if plan.lireArme then
		SetupBones(self)
	end

	for i = 1, plan.n do
		local e = L[i]
		local element, genre = e.element, e.genre
		local pos, ang

		if e.lecture then
			pos, ang = LireOs(e.lecture)
		elseif e.elements then
			if element.bone then
				pos, ang = self2.GetBoneOrientation(self, e.elements, element, e.ent)
			else
				pos, ang = self2.GetBoneOrientation(self, e.elements, element, e.ent, MAIN)
			end
		end

		if genre ~= FUSION then
			if not pos then goto CONTINUE end
			pos, ang = LocalToWorld(e.lpos, e.lang, pos, ang)
		end

		if genre <= RELATIF then
			local model = e.model

			if element.curmodel ~= model or not EstValide(model) then return false end

			if pos then
				SetPos(model, pos)
				SetAngles(model, ang)
			end

			if e.porte then
				InvalidateBoneCache(model)
				SetupBones(model)
				model.tfa_next_setup_bones = next_setup_bones
			end

			if element.surpresslightning then
				render.SuppressEngineLighting(true)
			end

			local c = element.color

			if c.r == 255 and c.g == 255 and c.b == 255 and c.a == 255 then
				DrawModel(model)
			else
				SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
				SetBlend(c.a / 255)

				DrawModel(model)

				SetBlend(1)
				SetColorModulation(1, 1, 1)
			end

			if element.surpresslightning then
				render.SuppressEngineLighting(false)
			end
		elseif genre == SPRITE then
			render.SetMaterial(element.spritemat)
			render.DrawSprite(pos, element.size.x, element.size.y, element.color)
		else
			cam.Start3D2D(pos, ang, element.size)

			drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func, self, nil, nil, nil
			ProtectedCall(dodrawfn)

			cam.End3D2D()
		end

		::CONTINUE::
	end

	return true
end

local function DessinerPlan(self, self2, plan, ply, valide, t)
	if plan.n == 0 or DessinerElements(self, self2, plan) then return end

	plan = PlanPreparer(self, self2, ply, valide, t)
	PlanElements(self, self2, plan, ply, valide)

	if plan.n > 0 then
		DessinerElements(self, self2, plan)
	end
end

function SWEP:DrawWElements()
	local self2 = GetTable(self)
	local ply = GetOwner(self)
	local valide = EstValide(ply)
	local plan, t = self2.SunsetPlanWM, RealTime()

	if not PlanValable(self2, plan, ply, t) then
		plan = PlanPreparer(self, self2, ply, valide, t)
	end

	if not plan.elements then
		PlanElements(self, self2, plan, ply, valide)
	end

	DessinerPlan(self, self2, plan, ply, valide, t)
end

local DrawWElementsBase = SWEP.DrawWElements

function SWEP:DrawWorldModel()
	local self2 = GetTable(self)
	local ply = GetOwner(self)
	local valide = EstValide(ply)
	local plan, t = self2.SunsetPlanWM, RealTime()

	if not PlanValable(self2, plan, ply, t) then
		plan = PlanPreparer(self, self2, ply, valide, t)
	elseif valide and ply == LocalPlayer() then
		-- sa propre arme : la prediction peut remettre peau et bodygroups du serveur, controles a chaque dessin comme avant
		if plan.peau and GetSkin(self) ~= plan.peau then SetSkin(self, plan.peau) end
		self2.ProcessBodygroups(self)
	end

	local loin = valide and SunsetWorldModelIsFar(ply)
	local montree = self2.ShowWorldModel == nil or self2.ShowWorldModel or not valide

	if montree then
		if not plan.decalageBase then
			self2.WorldModelOffsetUpdate(self, ply)
		elseif plan.main then
			local pos, ang = PlaceOs(ply, plan.main, plan.mainSure)

			if pos then
				pos, ang = LocalToWorld(plan.lpos, plan.lang, pos, ang)
				SetRenderOrigin(self, pos)
				SetRenderAngles(self, ang)
			end

			if GetModelScale(self) ~= plan.echelleLue then
				SetModelScale(self, plan.echelle, 0)
			end
		end

		InvalidateBoneCache(self)
		DrawModel(self)
	elseif valide then
		InvalidateBoneCache(self)
	end

	-- arme lointaine : modele de base seul, laser et lampe eteints. Exception : ShowWorldModel == false (l'arme visible EST un
	-- accessoire) : ils restent dessines pour qu'elle ne disparaisse pas.
	if loin then
		if self2.ShowWorldModel == false then
			self2.DrawWElements(self)
		end

		local tp = GetTable(ply)
		if tp.TFALaserDot then self2.CleanLaser(self) end
		if tp.TFAFlashlightGun then self2.CleanFlashlight(self) end

		return
	end

	if self2.DrawWElements == DrawWElementsBase then
		if not plan.elements then
			PlanElements(self, self2, plan, ply, valide)
		end

		DessinerPlan(self, self2, plan, ply, valide, t)
	else
		self2.DrawWElements(self)
	end

	if not valide or ply == LocalPlayer() and self2.IsFirstPerson(self) then return end

	if plan.laser then
		self2.SunsetLaserMonde(self, ply, plan.laser, plan.laserAtt)
	elseif GetTable(ply).TFALaserDot then
		self2.CleanLaser(self)
	end

	if plan.lampe and self2.GetFlashlightEnabled(self) then
		self2.DrawFlashlight(self, false)
	elseif GetTable(ply).TFAFlashlightGun then
		self2.CleanFlashlight(self)
	end
end

function SWEP:WorldModelOffsetUpdate(ply)
	local self2 = GetTable(self)
	if not IsValid(ply) then
		ENTITY.SetRenderOrigin(self, nil)
		ENTITY.SetRenderAngles(self, nil)

		local WorldModelOffset = self2.GetStatRawL(self, "WorldModelOffset")

		if WorldModelOffset and WorldModelOffset.Scale then
			ENTITY.SetModelScale(self, WorldModelOffset.Scale, 0)
		end

		return
	end

	local WorldModelOffset = self2.GetStatRawL(self, "WorldModelOffset")

		-- THIS IS DANGEROUS
	if WorldModelOffset and WorldModelOffset.Pos and WorldModelOffset.Ang then
		-- TO DO ONLY CLIENTSIDE
		-- since this will break hitboxes!
		local handBone = ply:LookupBone(MAIN)

		if handBone then
			local pos, ang = PlaceOs(ply, handBone, false)
			local opos, oang = WorldModelOffset.Pos, WorldModelOffset.Ang

			pos, ang = LocalToWorld(Vector(0, 0, 0), select(2, DecalageLocal(0, 0, 0, oang.Up, oang.Right, oang.Forward)), pos + ang:Forward() * opos.Forward + ang:Right() * opos.Right + ang:Up() * opos.Up, ang)
			ENTITY.SetRenderOrigin(self, pos)
			ENTITY.SetRenderAngles(self, ang)
			ENTITY.SetModelScale(self, WorldModelOffset.Scale or 1, 0)
		end
	end
end

WorldModelOffsetUpdateBase = SWEP.WorldModelOffsetUpdate

--[[ ARME EN MAIN (SUNSET PERF 22/12/2026)
	Meme principe que le plan de l'arme vue de l'exterieur. Avant, chaque image relisait l'etat, la matiere, la peau, les bodygroups, le
	parent et la place de TOUS les accessoires possibles (une vingtaine sur un fusil INS2, meme sans rien de monte), et recalculait le
	squelette du modele que le moteur venait de dessiner. Maintenant le plan garde les accessoires montes ; il est refait des qu'une
	stat, un accessoire ou le sens du modele change, et au moins toutes les 0,5 s. ]]
local osVM = {} -- os du modele deja regles par UpdateBonePositions (plus bas) : arme, generation des stats, modele, echeance

-- a appeler apres avoir remis a zero les os du modele en main ailleurs qu'ici : ils sont tous reposes a l'image suivante
function TFA.SunsetOsARefaire()
	osVM.repos, osVM.change = false, true
end

local function PlanVueValable(self2, plan, vm, t)
	return plan and t < plan.fin and plan.gen == self2.SunsetStatsL and plan.ordre == self2.vRenderOrder and plan.sck == self2.SCKMaterialCached_V
		and plan.vm == vm and plan.flip == self2.ViewModelFlip and plan.modele == GetModel(vm)
end

local function PlanVuePreparer(self, self2, vm, t)
	local plan = self2.SunsetPlanVM

	if not plan then
		plan = {}
		self2.SunsetPlanVM = plan
	end

	self2.SCKMaterialCached_V = self2.SCKMaterialCached_V or {}

	if not self2.vRenderOrder then
		self2.RebuildModsRenderOrder(self)
	end

	local gen, vides = self2.SunsetStatsL, self2.SunsetVidesL
	local ordre, flip = self2.vRenderOrder, self2.ViewModelFlip
	local L, n, apres, nApres, quads, nQuads, lectures, parNom = {}, 0, {}, 0, {}, 0, {}, {}
	local ViewModelElements = self2.GetStatRawL(self, "ViewModelElements") or {}
	local ViewModelBodygroups = self2.GetStatRawL(self, "ViewModelBodygroups")
	local osBase = self2.GetBoneOrientation == GetBoneOrientationBase
	local fixe = true

	plan.gen, plan.ordre, plan.sck, plan.vm, plan.flip, plan.elements = gen, ordre, self2.SCKMaterialCached_V, vm, flip, ViewModelElements
	plan.modele = GetModel(vm)
	plan.liste, plan.apres, plan.quads, plan.os = L, apres, quads, false
	plan.procedural = self2.GetStat(self, "ProceduralSight", false) and true or false

	for index = 1, #ordre do
		local name = ordre[index]
		local element = ViewModelElements[name]

		if not element then
			self2.RebuildModsRenderOrder(self) -- nouvelle liste : le plan sera refait a l'image suivante
			break
		end

		if element.hide and element.type ~= "Bodygroup" then goto CONTINUE end

		local cles = VMECles(name)
		local actif = self2.GetStatL(self, cles.active)

		-- etat calcule par une fonction : relu a chaque image
		if gen[cles.active] == nil and vides[cles.active] == nil then fixe = false end

		if element.type == "Bodygroup" then
			-- simple valeur, lue par ProcessBodygroups
			if element.index and element.value_active and ViewModelBodygroups then
				ViewModelBodygroups[element.index] = actif and element.value_active or (element.value_inactive or 0)
			end

			goto CONTINUE
		end

		if actif == false then goto CONTINUE end

		if element.type == "Quad" and element.draw_func_outer then
			if element.bone or element.attachment and element.attachment ~= "" then
				nQuads = nQuads + 1
				quads[nQuads] = element
			end

			goto CONTINUE
		end

		if not element.bone and not element.attachment then goto CONTINUE end

		self2.PrecacheElement(self, element, true)

		local model = element.curmodel
		local genre

		if element.type == "Model" and IsValid(model) then
			genre = element.bonemerge and FUSION or SIMPLE

			local material = self2.GetStatL(self, cles.material)

			if not material or material == "" then
				model:SetMaterial("")
			elseif model:GetMaterial() ~= material then
				model:SetMaterial(material)
			end

			local skin = self2.GetStatL(self, cles.skin)

			if skin and skin ~= model:GetSkin() then
				model:SetSkin(skin)
			end

			if not self2.SCKMaterialCached_V[name] then
				self2.SCKMaterialCached_V[name] = true

				local materialtable = self2.GetStatL(self, cles.materials, {})
				local entmats = table.GetKeys(model:GetMaterials())

				for _, k in ipairs(entmats) do
					model:SetSubMaterial(k - 1, materialtable[k] or "")
				end
			end

			if not self2.VElementsBodygroupsCache[index] then
				self2.VElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
			end

			for _b = 0, self2.VElementsBodygroupsCache[index] do
				local newbg = self2.GetStatL(self, VMECleBodygroup(cles, _b), 0) -- names are not supported, use overridetable

				if model:GetBodygroup(_b) ~= newbg then
					model:SetBodygroup(_b, newbg)
				end
			end

			if element.bonemerge then
				if element.rel and ViewModelElements[element.rel] and IsValid(ViewModelElements[element.rel].curmodel) then
					element.parModel = ViewModelElements[element.rel].curmodel
				else
					element.parModel = self2.OwnerViewModel or self
				end

				if model:GetParent() ~= element.parModel then
					model:SetParent(element.parModel)
				end

				if not model:IsEffectActive(EF_BONEMERGE) then
					model:AddEffects(EF_BONEMERGE)
					model:AddEffects(EF_BONEMERGE_FASTCULL)
					model:SetMoveType(MOVETYPE_NONE)
					model:SetLocalPos(vector_origin)
					model:SetLocalAngles(angle_zero)
				end
			else
				mirror:Identity()

				if flip then
					mirror:Scale(mirror_scale)
				end

				mirror:Scale(element.size)
				model:EnableMatrix("RenderMultiply", mirror)

				if model:IsEffectActive(EF_BONEMERGE) then
					model:RemoveEffects(EF_BONEMERGE)
					model:SetParent(NULL)
				end
			end
		elseif element.type == "Sprite" and element.spritemat then
			genre = SPRITE
		elseif element.type == "Quad" and element.draw_func then
			genre = QUAD
		else
			goto CONTINUE
		end

		local e = {genre = genre, element = element, model = model, nom = name, apres = element.translucent == true}

		if genre ~= FUSION then
			local p, a = element.pos, element.angle

			if genre == SPRITE then
				e.lpos, e.lang = Vector(p.x, -p.y, p.z), Angle(0, 0, 0)
			elseif flip and genre == SIMPLE then
				e.lpos, e.lang = DecalageLocal(p.x, -p.y, p.z, -a.y, a.p, -a.r)
			else
				e.lpos, e.lang = DecalageLocal(p.x, p.y, p.z, a.y, a.p, a.r)
			end
		end

		-- os ou point d'attache de l'arme (le meme que GetBoneOrientation). Un accessoire place par rapport a un autre (rel) sans
		-- fusion garde le calcul complet.
		if osBase and (element.bonemerge or not element.rel or element.rel == "") then
			local att = element.attachment ~= nil
			local id

			if att then
				id = vm:LookupAttachment(element.attachment)
			else
				id = vm:LookupBone(element.bone) or 0
			end

			if id and id ~= -1 then
				for i = 1, #lectures do
					local l = lectures[i]
					if l.att == att and l.id == id then e.lecture = l break end
				end

				if not e.lecture then
					e.lecture = {ent = vm, att = att, id = id, arme = not att, flip = flip}
					lectures[#lectures + 1] = e.lecture
				end

				if not att then plan.os = true end
			elseif genre ~= FUSION then
				goto CONTINUE
			end
		end

		n = n + 1
		L[n] = e
		parNom[name] = e

		if e.apres then
			nApres = nApres + 1
			apres[nApres] = e
		end

		::CONTINUE::
	end

	-- accessoires qui en portent d'autres (ou un viseur) : leurs os sont refaits des qu'ils sont en place
	for i = 1, n do
		local rel = L[i].element.rel
		if rel and parNom[rel] then parNom[rel].porte = true end
	end

	for i = 1, nQuads do
		local rel = quads[i].rel
		if rel and parNom[rel] then parNom[rel].porte = true end
	end

	plan.n, plan.nApres, plan.nQuads = n, nApres, nQuads
	plan.fin = fixe and t + PLAN_DUREE or 0

	return plan
end

local function DessinerModeleVue(element, model, flip)
	local c = element.color
	local teinte = c.r ~= 255 or c.g ~= 255 or c.b ~= 255 or c.a ~= 255

	if element.surpresslightning then
		render.SuppressEngineLighting(true)
	end

	if teinte then
		SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
		SetBlend(c.a / 255)
	end

	if flip then
		render.CullMode(MATERIAL_CULLMODE_CW)
		DrawModel(model)
		render.CullMode(MATERIAL_CULLMODE_CCW)
	else
		DrawModel(model)
	end

	if teinte then
		SetBlend(1)
		SetColorModulation(1, 1, 1)
	end

	if element.surpresslightning then
		render.SuppressEngineLighting(false)
	end
end

-- place d'un accessoire dans le monde (rien : os introuvable)
local function PlaceVue(self, self2, plan, vm, e)
	local pos, ang

	if e.lecture then
		pos, ang = LireOs(e.lecture)
	else
		pos, ang = self2.GetBoneOrientation(self, plan.elements, e.element, vm, nil, true)
	end

	if pos and e.lpos then
		return LocalToWorld(e.lpos, e.lang, pos, ang)
	end

	return pos, ang
end

local function DessinerQuadVue(self, element, pos, ang)
	cam.Start3D2D(pos, ang, element.size)
	render.PushFilterMin(TEXFILTER.ANISOTROPIC)
	render.PushFilterMag(TEXFILTER.ANISOTROPIC)

	drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func, self, nil, nil, nil
	ProtectedCall(dodrawfn)

	render.PopFilterMin()
	render.PopFilterMag()
	cam.End3D2D()
end

-- rend faux si un modele a disparu depuis le plan (arme rangee puis ressortie) : le plan est alors refait tout de suite
local function DessinerVue(self, self2, plan, vm)
	local L, flip = plan.liste, plan.flip
	local viseur = self2.TFA_IsDrawingStencilSights and self2.GetStatL(self, "StencilSight_VElement")

	iTour = iTour + 1
	SetColorModulation(1, 1, 1)
	SetBlend(1)

	-- le moteur vient de dessiner le modele, mais seulement avec les os qui portent des sommets : les autres (points de montage
	-- des accessoires) sont calcules ici, une fois
	if plan.os then
		SetupBones(vm)
		vm.tfa_next_setup_bones = next_setup_bones
	end

	for i = 1, plan.n do
		local e = L[i]
		local element, genre = e.element, e.genre

		if genre > RELATIF and e.apres or viseur and viseur == e.nom then goto CONTINUE end

		local pos, ang = PlaceVue(self, self2, plan, vm, e)
		if not pos and genre ~= FUSION then goto CONTINUE end

		if genre <= RELATIF then
			local model = e.model
			if element.curmodel ~= model or not EstValide(model) then return false end

			if pos then
				SetPos(model, pos)
				SetAngles(model, ang)
			end

			-- le laser et la lampe lisent leur point d'attache plus tot dans l'image : sans ca, l'accessoire garderait la place d'avant
			InvalidateBoneCache(model)

			if e.porte then
				SetupBones(model)
				model.tfa_next_setup_bones = next_setup_bones
			end

			if not e.apres then
				DessinerModeleVue(element, model, flip)
			end
		elseif genre == SPRITE then
			render.SetMaterial(element.spritemat)
			render.DrawSprite(pos, element.size.x, element.size.y, element.color)
		else
			DessinerQuadVue(self, element, pos, ang)
		end

		::CONTINUE::
	end

	return true
end

function SWEP:ViewModelDrawn()
	local self2 = GetTable(self)
	SetBlend(1)

	if self2.DrawHands then
		self2.DrawHands(self)
	end

	local vm = self2.OwnerViewModel
	if not IsValid(vm) then return end

	local owner = GetOwner(self)
	if not owner.GetHands then return end

	if self2.UseHands then
		local hands = owner:GetHands()

		if IsValid(hands) then
			if not self2.GetHidden(self) then
				hands:SetParent(vm)
			else
				hands:SetParent(nil)
				hands:SetPos(tmpvec)
			end
		end
	end

	self2.UpdateBonePositions(self, vm)

	if not self2.CameraAttachment then
		self2.CameraAttachment = -1

		for _, v in ipairs(self2.CameraAttachments) do
			local attid = vm:LookupAttachment(v)

			if attid and attid > 0 then
				self2.CameraAttachment = attid
				break
			end
		end
	end

	-- SUNSET PERF 22/12/2026 : le mouvement de camera ne sert qu'a CalcView (client/viewbob.lua), pas pendant que la vue est au repos
	if self2.CameraAttachment > 0 and not (self2.SunsetVueRepos and self2.CameraAngCache) then
		self2.SunsetCamera(self, self2, vm)
	end

	if self2.HasInitAttachments then
		local t = RealTime()
		local plan = self2.SunsetPlanVM

		if not PlanVueValable(self2, plan, vm, t) then
			plan = PlanVuePreparer(self, self2, vm, t)
		end

		next_setup_bones = next_setup_bones + 1

		-- des os viennent d'etre deplaces (recul de la culasse...) : le squelette calcule par le moteur est a refaire
		if osVM.change then
			osVM.change = false
			InvalidateBoneCache(vm)
		end

		if plan.n > 0 and not DessinerVue(self, self2, plan, vm) then
			DessinerVue(self, self2, PlanVuePreparer(self, self2, vm, t), vm)
		end
	end

	if not self2.UseHands and self2.ViewModelDrawnPost then
		self2.ViewModelDrawnPost(self)
		self2.ViewModelDrawnPostFinal(self)
	end

	if self2.ShellEjectionQueue ~= 0 then
		for i = 1, self2.ShellEjectionQueue do
			self2.MakeShell(self, true)
		end

		self2.ShellEjectionQueue = 0
	end
end

-- angle du point d'attache « camera » du modele, lisse (corps inchange, sorti de ViewModelDrawn)
function SWEP:SunsetCamera(self2, vm)
	local angpos = vm:GetAttachment(self2.CameraAttachment)
	local cache = self2.CameraAngCache

	if not (angpos and angpos.Ang) then
		if cache then cache.p, cache.y, cache.r = 0, 0, 0 end

		return
	end

	local off = vm:WorldToLocalAngles(angpos.Ang)
	local cycl = vm:GetCycle()

	if not cache then
		cache = Angle(off.p, off.y, off.r)
		self2.CameraAngCache = cache
	end

	for _, v in pairs(self2.CameraAttachmentOffsets) do
		local offtype = v[1]
		local offang = v[2]

		if offang ~= 0 then
			if offtype == "p" then
				off:RotateAroundAxis(off:Right(), offang)
			elseif offtype == "y" then
				off:RotateAroundAxis(off:Up(), offang)
			elseif offtype == "r" then
				off:RotateAroundAxis(off:Forward(), offang)
			end
		end
	end

	if self2.ViewModelFlip then
		off:Zero()
	end

	local stat = self2.GetStatus(self)
	local mul = 1

	if stat == TFA.Enum.STATUS_DRAW and cycl < 0.05 then
		mul = cycl / 0.05
	elseif TFA.Enum.HolsterStatus[stat] and cycl > 0.95 and not self2.GetStatL(self, "ProceduralHolsterEnabled") then
		mul = 1 - (cycl - 0.95) / 0.05
	end

	local k = FrameTime() * 15
	local p, y, r = cache.p * mul, cache.y * mul, cache.r * mul

	cache.p = math.Approach(p, off.p, (p - off.p) * k)
	cache.y = math.Approach(y, off.y, (y - off.y) * k)
	cache.r = math.Approach(r, off.r, (r - off.r) * k)
end

-- accessoires transparents, dessines apres les mains
function SWEP:ViewModelDrawnPostFinal()
	local self2 = GetTable(self)
	local plan = self2.SunsetPlanVM
	if not plan or plan.nApres == 0 then return end

	local vm = self2.OwnerViewModel
	if not IsValid(vm) or plan.vm ~= vm then return end

	iTour = iTour + 1
	SetColorModulation(1, 1, 1)
	SetBlend(1)

	for i = 1, plan.nApres do
		local e = plan.apres[i]
		local element, genre = e.element, e.genre

		if genre <= RELATIF then
			if element.curmodel == e.model and EstValide(e.model) then
				DessinerModeleVue(element, e.model, plan.flip)
			end
		else
			local pos, ang = PlaceVue(self, self2, plan, vm, e)

			if pos then
				if genre == SPRITE then
					render.SetMaterial(element.spritemat)
					render.DrawSprite(pos, element.size.x, element.size.y, element.color)
				else
					DessinerQuadVue(self, element, pos, ang)
				end
			end
		end
	end
end

function SWEP:ViewModelDrawnPost()
	local self2 = GetTable(self)
	if not self2.VMIV(self) then return end

	local plan = self2.SunsetPlanVM

	if not self2.ViewModelFlip and (not plan or plan.procedural or self2.SightsAttPos) then
		self2.CacheSightsPos(self, self2.OwnerViewModel, false)
	end

	if not plan or plan.nQuads == 0 or plan.vm ~= self2.OwnerViewModel then return end

	for i = 1, plan.nQuads do
		local element = plan.quads[i]
		local pos, ang = self2.GetBoneOrientation(self, plan.elements, element, plan.vm)

		if pos then
			local drawpos = pos + ang:Forward() * element.pos.x + ang:Right() * element.pos.y + ang:Up() * element.pos.z

			ang:RotateAroundAxis(ang:Up(), element.angle.y)
			ang:RotateAroundAxis(ang:Right(), element.angle.p)
			ang:RotateAroundAxis(ang:Forward(), element.angle.r)

			drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func_outer, self, drawpos, ang, element.size
			ProtectedCall(dodrawfn)
		end
	end
end

--[[
Function Name:  GetBoneOrientation
Syntax: self:GetBoneOrientation( base bone mod table, bone mod table, entity, bone override ).
Returns:  Position, Angle.
Notes:  This is a very specific function for a specific purpose, and shouldn't be used generally to get a bone's orientation.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:GetBoneOrientation(basetabl, tabl, ent, bone_override, isVM, isAttachment, isNonRoot)
	local bone, pos, ang

	if not IsValid(ent) then return Vector(), Angle() end

	local self2 = GetTable(self)
	if not isNonRoot and tabl.rel and tabl.rel ~= "" and not tabl.bonemerge then
		local v = basetabl[tabl.rel]
		if not v then return Vector(), Angle() end

		local boneName = tabl.bone

		if tabl.attachment and tabl.attachment ~= "" and v.curmodel:LookupAttachment(tabl.attachment) ~= 0 then
			pos, ang = self2.GetBoneOrientation(self, basetabl, v, v.curmodel, tabl.attachment, isVM, true, true)

			if pos and ang then return pos, ang end
		elseif v.curmodel and ent ~= v.curmodel and (v.bonemerge or (boneName and boneName ~= "" and v.curmodel:LookupBone(boneName))) then
			pos, ang = self2.GetBoneOrientation(self, basetabl, v, v.curmodel, boneName, isVM, false, true)

			if pos and ang then return pos, ang end
		else
			--As clavus states in his original code, don't make your elements named the same as a bone, because recursion.
			pos, ang = self2.GetBoneOrientation(self, basetabl, v, ent, nil, isVM, false, true)

			if pos and ang then
				-- SUNSET PERF 28/10/2026 : pos est neuf (appel ci-dessus), voir AddLocalOffset
				-- SUNSET PERF 30/10/2026 : 1er axe = Up rendu par AddLocalOffsetU (ang pas encore tourne)
				local up
				pos, up = AddLocalOffsetU(pos, ang, v.pos.x, v.pos.y, v.pos.z)

				ang:RotateAroundAxis(up, v.angle.y)
				ang:RotateAroundAxis(ang:Right(), v.angle.p)
				ang:RotateAroundAxis(ang:Forward(), v.angle.r)

				-- For mirrored viewmodels.  You might think to scale negatively on X, but this isn't the case.

				return pos, ang
			end
		end
	end

	if isAttachment == nil then isAttachment = tabl.attachment ~= nil end

	if isnumber(bone_override) then
		bone = bone_override
	elseif isAttachment then
		bone = ent:LookupAttachment(bone_override or tabl.attachment)
	else
		bone = ent:LookupBone(bone_override or tabl.bone) or 0
	end

	if not bone or bone == -1 then return end
	-- SUNSET PERF 28/10/2026 : le Vector/Angle nuls n'etaient utilises que si l'os ou l'attache manque ;
	-- ils etaient crees a chaque appel puis remplaces. Crees seulement dans ce cas (resultat identique).
	local found

	if ent.tfa_next_setup_bones ~= next_setup_bones then
		ent:InvalidateBoneCache()
		ent:SetupBones()
		ent.tfa_next_setup_bones = next_setup_bones
	end

	if isAttachment then
		-- mmmm yes tasty LuaVM memory
		-- GC screams in agony
		local get = ent:GetAttachment(bone)

		if get then
			pos, ang, found = get.Pos, get.Ang, true
		end
	else

		local m = ent:GetBoneMatrix(bone)

		if m then
			pos, ang, found = m:GetTranslation(), m:GetAngles(), true
		end
	end

	if not found then
		pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
	end

	-- SUNSET PERF 29/10/2026 : local owner = self:GetOwner() retire (jamais lu, un appel C par element dessine)

	if isVM and self2.ViewModelFlip then
		ang.r = -ang.r
	end

	return pos, ang
end

GetBoneOrientationBase = SWEP.GetBoneOrientation
--[[
Function Name:  CleanModels
Syntax: self:CleanModels( elements table ).
Returns:   Nothing.
Notes:  Removes all existing models.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:CleanModels(input)
	if not istable(input) then return end

	for _, v in pairs(input) do
		if (v.type == "Model" and v.curmodel) then
			if IsValid(v.curmodel) then
				v.curmodel:Remove()
			end

			v.curmodel = nil
		elseif (v.type == "Sprite" and v.sprite and v.sprite ~= "" and (not v.spritemat or v.cursprite ~= v.sprite)) then
			v.cursprite = nil
			v.spritemat = nil
		end
	end
end

function SWEP:PrecacheElementModel(element, is_vm)
	element.curmodel = ClientsideModel(element.model, RENDERGROUP_OTHER)
	element.curmodel.tfa_gun_parent = self
	element.curmodel.tfa_gun_clmodel = true

	if self.SWEPConstructionKit then
		TFA.RegisterClientsideModel(element.curmodel, self)
	end

	if not IsValid(element.curmodel) then
		element.curmodel = nil
		return
	end

	element.curmodel:SetPos(ENTITY.GetPos(self))
	element.curmodel:SetAngles(ENTITY.GetAngles(self))
	element.curmodel:SetParent(self)
	element.curmodel:SetOwner(self)
	element.curmodel:SetNoDraw(true)

	if element.material then
		element.curmodel:SetMaterial(element.material or "")
	end

	if element.skin then
		element.curmodel:SetSkin(element.skin)
	end

	local matrix = Matrix()
	matrix:Scale(element.size)

	element.curmodel:EnableMatrix("RenderMultiply", matrix)
	element.curmodelname = element.model
	element.view = is_vm == true

	-- // make sure we create a unique name based on the selected options
end

do
	local tocheck = {"nocull", "additive", "vertexalpha", "vertexcolor", "ignorez"}

	function SWEP:PrecacheElementSprite(element, is_vm)
		if element.vmt then
			element.spritemat = Material(element.sprite)
			element.cursprite = element.sprite
			return
		end

		local name = "tfa-" .. element.sprite .. "-"

		local params = {
			["$basetexture"] = element.sprite
		}

		for _, element_property in ipairs(tocheck) do
			if (element[element_property]) then
				params["$" .. element_property] = 1
				name = name .. "1"
			else
				name = name .. "0"
			end
		end

		element.cursprite = element.sprite
		element.spritemat = CreateMaterial(name, "UnlitGeneric", params)
	end
end

function SWEP:PrecacheElement(element, is_vm)
	local self2 = GetTable(self)
	if element.type == "Model" and element.model and (not IsValid(element.curmodel) or element.curmodelname ~= element.model) and element.model ~= "" then
		if IsValid(element.curmodel) then
			element.curmodel:Remove()
		end

		self2.PrecacheElementModel(self, element, is_vm)
	elseif (element.type == "Sprite" and element.sprite and element.sprite ~= "" and (not element.spritemat or element.cursprite ~= element.sprite)) then
		self2.PrecacheElementSprite(self, element, is_vm)
	end
end

--[[
Function Name:  CreateModels
Syntax: self:CreateModels( elements table ).
Returns:   Nothing.
Notes:  Creates the elements for whatever you give it.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:CreateModels(input, is_vm)
	if not istable(input) then return end

	for _, element in pairs(input) do
		self:PrecacheElement(element, is_vm)
	end
end

--[[
Function Name:  UpdateBonePositions
Syntax: self:UpdateBonePositions( viewmodel ).
Returns:   Nothing.
Notes:   Updates the bones for a viewmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
local bpos, bang
local onevec = Vector(1, 1, 1)
local getKeys = table.GetKeys

local function appendTable(t, t2)
	for i = 1, #t2 do
		t[#t + 1] = t2[i]
	end
end

SWEP.ChildrenScaled = {}
SWEP.ViewModelBoneMods_Children = {}

function SWEP:ScaleChildBoneMods(ent,bone,cumulativeScale)
	local self2 = GetTable(self)
	if self2.ChildrenScaled[bone] then
		return
	end
	self2.ChildrenScaled[bone] = true
	local boneid = ent:LookupBone(bone)
	if not boneid then return end
	local curScale = (cumulativeScale or Vector(1,1,1)) * 1
	if self2.ViewModelBoneMods[bone] then
		curScale = curScale * self2.ViewModelBoneMods[bone].scale
	end
	local ch = ent:GetChildBones(boneid)
	if ch and #ch > 0 then
		for _, boneChild in ipairs(ch) do
			self2.ScaleChildBoneMods(self, ent,ent:GetBoneName(boneChild),curScale)
		end
	end
	if self2.ViewModelBoneMods[bone] then
		self2.ViewModelBoneMods[bone].scale = curScale
	else
		self2.ViewModelBoneMods_Children[bone] = {
			["pos"] = vector_origin,
			["angle"] = angle_zero,
			["scale"] = curScale * 1
		}
	end
end

local vmbm_old_count = 0

-- SUNSET PERF 30/10/2026 : lecture directe d'une table de stat de la liste noire du cache (voir
-- bonemodsDirects plus bas, meme regle) : quand ni accessoire, ni table-fonction, ni traduction de
-- version, ni hook TFA_GetStat ne touche a la table de l'arme, GetStatL rend une copie
-- (table.Copy : memes cles, memes valeurs, meme metatable) de cette table. Lecture seule ici.
local function statDirecte(self, self2, nom)
	local statPath, currentVersionStat, translate = self2.GetStatPath(self, nom, TFA.LatestDataVersion)
	local n = #statPath
	local src = self2

	for i = 1, n - 1 do
		src = src[statPath[i]]
		if not istable(src) then return end
	end

	local raw = src[statPath[n]]
	if not istable(raw) or raw.functionTable then return end

	local att = self2.AttachmentTableCache
	for i = 1, n do
		if not istable(att) then att = nil break end
		att = att[statPath[i]]
	end
	if att ~= nil then return end

	if translate(raw) ~= raw then return end
	if hook.Run("TFA_GetStat", self, currentVersionStat, raw) ~= nil then return end

	return raw
end

-- corps de la boucle de UpdateBonePositions, pour un nom d'os (inchange)
local function UpdateBoneMod(self, self2, vm, vmbm, k)
	if k == "wepEnt" then return end

	local v = vmbm[k] or self2.GetStatL(self, "ViewModelBoneMods." .. k)
	if not v then return end

	local vscale, vangle, vpos = v.scale, v.angle, v.pos

	local bone = vm:LookupBone(k)
	if not bone then return end

	local b = self2.GetStatL(self, "BlowbackBoneMods." .. k)

	if b then
		vscale = Lerp(self2.BlowbackCurrent, vscale, vscale * b.scale)
		vangle = vangle + b.angle * self2.BlowbackCurrent
		vpos = vpos + b.pos * self2.BlowbackCurrent
	end

	if vm:GetManipulateBoneScale(bone) ~= vscale then
		vm:ManipulateBoneScale(bone, vscale)
		osVM.change = true
	end

	if vm:GetManipulateBoneAngles(bone) ~= vangle then
		vm:ManipulateBoneAngles(bone, vangle)
		osVM.change = true
	end

	if vm:GetManipulateBonePosition(bone) ~= vpos then
		vm:ManipulateBonePosition(bone, vpos)
		osVM.change = true
	end
end

function SWEP:UpdateBonePositions(vm)
	local self2 = GetTable(self)
	local t = RealTime()

	-- SUNSET PERF 22/12/2026 : un reglage d'os reste pose sur le modele. Tant que la culasse est au repos et que ni l'arme, ni ses
	-- stats, ni le modele n'ont change, il n'y a rien a reposer (tout est quand meme repris deux fois par seconde).
	if osVM.repos and osVM.arme == self and t < osVM.fin and (self2.BlowbackCurrent or 0) == 0 and osVM.gen == self2.SunsetStatsL and osVM.vm == vm
		and osVM.mods == self2.ViewModelBoneMods and osVM.culasse == self2.BlowbackBoneMods and osVM.modele == GetModel(vm) then return end

	-- SUNSET PERF 30/10/2026 : capture client du 30/10 14h18 (weapon_neon_rifle, 1 os modifie) :
	-- ViewModelBoneMods est dans la liste noire du cache des stats, GetStatL en refaisait une copie
	-- profonde a chaque image. Lue directement (statDirecte) des la 2e image : a la 1re
	-- (HasSetMetaVMBM pas encore pose), ScaleChildBoneMods et "wepEnt" modifient la table de l'arme
	-- APRES cette lecture, la copie d'avant est gardee pour cette image-la.
	local vmbm = self2.HasSetMetaVMBM and statDirecte(self, self2, "ViewModelBoneMods") or self2.GetStatL(self, "ViewModelBoneMods")

	local vmbm_count = 0

	if vmbm then
		vmbm_count = table.Count(vmbm)
	end

	if vmbm_old_count ~= vmbm_count then
		self2.ResetBonePositions(self)
	end

	vmbm_old_count = vmbm_count

	if vmbm then
		local stat = self2.GetStatus(self)

		if not self2.BlowbackBoneMods then
			self2.BlowbackBoneMods = {}
			self2.BlowbackCurrent = 0
		end

		if not self2.HasSetMetaVMBM then
			for k,v in pairs(self2.ViewModelBoneMods) do
				if (k == "BaseClass") then goto CONTINUE end -- do not name your bones like this pls

				local scale = v.scale

				if scale and scale.x ~= 1 or scale.y ~= 1 or scale.z ~= 1 then
					self2.ScaleChildBoneMods(self, vm, k)
				end

				::CONTINUE::
			end

			for _,v in pairs(self2.BlowbackBoneMods) do
				v.pos_og = v.pos
				v.angle_og = v.angle
				v.scale_og = v.scale or onevec
			end

			self2.HasSetMetaVMBM = true
			self2.ViewModelBoneMods["wepEnt"] = self

			setmetatable(self2.ViewModelBoneMods, {__index = function(t,k)
				if not IsValid(self) then return end
				if self2.ViewModelBoneMods_Children[k] then return self2.ViewModelBoneMods_Children[k] end
				if not self2.BlowbackBoneMods[k] then return end
				if not ( self2.SequenceEnabled[ACT_VM_RELOAD_EMPTY] and TFA.Enum.ReloadStatus[stat] and self2.Blowback_PistolMode ) then
					self2.BlowbackBoneMods[k].pos = self2.BlowbackBoneMods[k].pos_og * self2.BlowbackCurrent
					self2.BlowbackBoneMods[k].angle = self2.BlowbackBoneMods[k].angle_og * self2.BlowbackCurrent
					self2.BlowbackBoneMods[k].scale = Lerp(self2.BlowbackCurrent, onevec, self2.BlowbackBoneMods[k].scale_og)
					return self2.BlowbackBoneMods[k]
				end
			end})
		end

		if not ( self2.SequenceEnabled[ACT_VM_RELOAD_EMPTY] and TFA.Enum.ReloadStatus[stat] and self2.Blowback_PistolMode ) then
			self2.BlowbackCurrent = math.Approach(self2.BlowbackCurrent, 0, self2.BlowbackCurrent * FrameTime() * 30)

			-- la division a chaque image n'arrivait jamais tout a fait a 0 : sous un dix-millieme, la culasse est au repos
			if self2.BlowbackCurrent < 0.0001 then self2.BlowbackCurrent = 0 end
		end

		-- SUNSET PERF 30/10/2026 : les 3 listes de cles (3 tables par image) ne sont plus construites :
		-- memes tables parcourues dans le meme ordre (vmbm, Blowback, enfants), lues aux memes moments,
		-- aucune n'est modifiee pendant la boucle (seuls des champs de BlowbackBoneMods[k] le sont).
		local bbm = self2.GetStatL(self, "BlowbackBoneMods") or self2.BlowbackBoneMods
		local enfants = self2.ViewModelBoneMods_Children

		for k in pairs(vmbm) do
			UpdateBoneMod(self, self2, vm, vmbm, k)
		end

		for k in pairs(bbm) do
			UpdateBoneMod(self, self2, vm, vmbm, k)
		end

		for k in pairs(enfants) do
			UpdateBoneMod(self, self2, vm, vmbm, k)
		end
	elseif self2.BlowbackBoneMods then
		for bonename, tbl in pairs(self2.BlowbackBoneMods) do
			local bone = vm:LookupBone(bonename)

			if bone and bone >= 0 then
				bpos = tbl.pos * self2.BlowbackCurrent
				bang = tbl.angle * self2.BlowbackCurrent
				vm:ManipulateBonePosition(bone, bpos)
				vm:ManipulateBoneAngles(bone, bang)
				osVM.change = true
			end
		end
	end

	osVM.arme, osVM.gen, osVM.vm, osVM.modele, osVM.fin = self, self2.SunsetStatsL, vm, GetModel(vm), t + PLAN_DUREE
	osVM.mods, osVM.culasse, osVM.repos = self2.ViewModelBoneMods, self2.BlowbackBoneMods, (self2.BlowbackCurrent or 0) == 0
end

--[[
Function Name:  ResetBonePositions
Syntax: self:ResetBonePositions( viewmodel ).
Returns:   Nothing.
Notes:   Resets the bones for a viewmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:ResetBonePositions(val)
	if SERVER then
		WEAPON.CallOnClient(self, "ResetBonePositions", "")

		return
	end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end
	if (not vm:GetBoneCount()) then return end

	osVM.repos, osVM.change = false, true -- tout est a reposer (voir UpdateBonePositions)

	for i = 0, vm:GetBoneCount() do
		vm:ManipulateBoneScale(i, Vector(1, 1, 1))
		vm:ManipulateBoneAngles(i, Angle(0, 0, 0))
		vm:ManipulateBonePosition(i, vector_origin)
	end
end

--[[
Function Name:  UpdateWMBonePositions
Syntax: self:UpdateWMBonePositions( worldmodel ).
Returns:   Nothing.
Notes:   Updates the bones for a worldmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
-- SUNSET PERF 29/10/2026 : capture client du 28/10 22h22 (74 joueurs) : DrawWorldModel de
-- tfa_ins2_arx160 510 Ko/s (5,5 Ko et 0,243 ms par dessin), ins2_ddm4v5 100 Ko/s (4,8 Ko par
-- dessin), tfa_ump45 0,55 Ko seulement. Cause : WorldModelBoneMods est dans la liste noire du cache
-- des stats (stat.lua), GetStatL le recalculait a chaque dessin avec 3 copies profondes de la table
-- (table.Copy, table.Copy, table.Merge). Meme remede que bodygroupsDirects (attachments.lua) : quand
-- ni accessoire, ni table-fonction, ni traduction de version, ni hook TFA_GetStat ne touche a la
-- table de l'arme, GetStatL rend exactement son contenu : on la lit directement (lecture seule ici).
-- Sinon, GetStatL comme avant.
-- SUNSET PERF 30/10/2026 : meme corps, mis en commun dans statDirecte (plus haut)
local function bonemodsDirects(self, self2)
	return statDirecte(self, self2, "WorldModelBoneMods")
end

-- SUNSET PERF 29/10/2026 : noms et parents des os du modele monde, fixes pour un modele : lus une
-- fois par modele (et par nombre d'os, au cas ou le modele n'etait pas encore charge) au lieu d'un
-- GetBoneName par os et par dessin (+ GetBoneParent / GetBoneName des parents des os modifies).
local wm_squelettes = {}

local function WMSquelette(ent)
	local mdl = ent:GetModel()
	local n = ent:GetBoneCount()
	local sq = mdl and wm_squelettes[mdl]

	if sq and sq.n == n then return sq end

	sq = { n = n, noms = {}, parents = {} }

	for bone = 0, n - 1 do
		sq.noms[bone] = ent:GetBoneName(bone)
		sq.parents[bone] = ent:GetBoneParent(bone)
	end

	if mdl and n > 0 then
		wm_squelettes[mdl] = sq
	end

	return sq
end

function SWEP:UpdateWMBonePositions()
	local self2 = GetTable(self)
	if not self2.WorldModelBoneMods then
		self2.WorldModelBoneMods = {}
	end

	local WM_BoneMods = bonemodsDirects(self, GetTable(self)) or self2.GetStatL(self, "WorldModelBoneMods", self2.WorldModelBoneMods)

	if next(WM_BoneMods) then
		local sq = WMSquelette(self)
		local noms, parents = sq.noms, sq.parents

		for bone = 0, sq.n - 1 do
			local bonemod = WM_BoneMods[noms[bone]]
			if not bonemod then goto CONTINUE end

			local childscale
			local cur = parents[bone]

			while (cur ~= -1) do
				local par = WM_BoneMods[noms[cur]]

				if par then
					childscale = (childscale or onevec) * (par.scale or onevec)
				end

				cur = parents[cur] or -1
			end

			local s = (bonemod.scale or onevec)
			if childscale then
				s = s * childscale
			end

			if ENTITY.GetManipulateBoneScale(self, bone) ~= s then
				ENTITY.ManipulateBoneScale(self, bone, s)
			end

			local a = bonemod.angle or angle_zero

			if ENTITY.GetManipulateBoneAngles(self, bone) ~= a then
				ENTITY.ManipulateBoneAngles(self, bone, a)
			end

			local p = bonemod.pos or vector_origin

			if ENTITY.GetManipulateBonePosition(self, bone) ~= p then
				ENTITY.ManipulateBonePosition(self, bone, p)
			end

			::CONTINUE::
		end
	end
end

--[[
Function Name:  ResetWMBonePositions
Syntax: self:ResetWMBonePositions( worldmodel ).
Returns:   Nothing.
Notes:   Resets the bones for a worldmodel.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:ResetWMBonePositions(wm)
	if SERVER then
		WEAPON.CallOnClient(self, "ResetWMBonePositions", "")

		return
	end

	if not wm then
		wm = self
	end

	if not IsValid(wm) then return end

	for i = 0, wm:GetBoneCount() - 1 do
		wm:ManipulateBoneScale(i, Vector(1, 1, 1))
		wm:ManipulateBoneAngles(i, Angle(0, 0, 0))
		wm:ManipulateBonePosition(i, vector_origin)
	end
end

function SWEP:PreDrawStencilSight(vm, ply, SightElementTable)
end

function SWEP:PostDrawStencilSight(vm, ply, SightElementTable)
end

