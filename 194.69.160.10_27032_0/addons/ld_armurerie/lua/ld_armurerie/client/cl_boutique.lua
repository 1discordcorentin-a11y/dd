-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/client/cl_boutique.lua
-- LockDown Armurerie - client: shop helpers (state, model, ARC9 stats)
-- UI boutique plein ecran: cl_shop.lua (LDArmory.OpenShop).
if not CLIENT then return end

local NET = LDArmory.NET
local S = function(value) return LDUI.S(value) end
local C = LDUI.C
local floor, min, max = math.floor, math.min, math.max
local noop = function() end

---------------------------------------------------------------------------
-- Availability
---------------------------------------------------------------------------

-- Current availability of an item for the local player.
-- @return string state ready|issued|owned|full|cooldown|denied, number|nil remaining seconds
function LDArmory.ItemState(armory, item)
	local ply = LocalPlayer()
	local forced = LDArmory.ForcedAccess == true
	local shopForced = IsValid(LDArmory._shop) and LDArmory._shop._forced == true
	if item.type == "armor" then
		if forced or shopForced or not LDArmory.CanUse(ply, armory, item) then return "denied" end
		if LDArmory.ArmorGain(ply, item) <= 0 then return "full" end
	else
		if (forced or shopForced) and LDAmnesiques and LDAmnesiques.Classes[item.class] then return "denied" end
		if not forced and not shopForced and not LDArmory.CanUse(ply, armory, item) then return "denied" end
		if LDArmory.GetIssuedWeapon(ply, item) then return "issued" end
		if ply:HasWeapon(item.class) then return "owned" end
		if forced or shopForced then
			local untilT = LDArmory.BreakInUntil or 0
			if untilT > CurTime() then return "cooldown", untilT - CurTime() end
			if not forced then return "denied" end -- session d'intrusion consommee
			return "ready"
		end
	end
	local expires = LDArmory.Cooldowns[LDArmory.Key(armory.id, item.id)]
	if expires and expires > CurTime() then return "cooldown", expires - CurTime() end
	return "ready"
end

local function sendAction(ent, action, item)
	net.Start(NET.ACTION)
	net.WriteEntity(ent)
	net.WriteUInt(action, 2)
	net.WriteString(item.id)
	net.SendToServer()
end

local function canAfford(amount)
	local ply = LocalPlayer()
	if amount <= 0 or not ply.canAfford then return true end
	return ply:canAfford(amount)
end

local function priceLabel(amount)
	return amount > 0 and LDArmory.FormatMoney(amount) or "GRATUIT"
end

local function clock(seconds)
	seconds = math.ceil(seconds)
	return string.format("%d:%02d", floor(seconds / 60), seconds % 60)
end

---------------------------------------------------------------------------
-- Weapon data (model + ARC9 stats)
---------------------------------------------------------------------------

local HL2_MODELS = {
	weapon_pistol = "models/weapons/w_pistol.mdl", weapon_357 = "models/weapons/w_357.mdl",
	weapon_smg1 = "models/weapons/w_smg1.mdl", weapon_ar2 = "models/weapons/w_irifle.mdl",
	weapon_shotgun = "models/weapons/w_shotgun.mdl", weapon_crossbow = "models/weapons/w_crossbow.mdl",
	weapon_crowbar = "models/weapons/w_crowbar.mdl", weapon_stunstick = "models/weapons/w_stunbaton.mdl",
	weapon_frag = "models/weapons/w_grenade.mdl", weapon_rpg = "models/weapons/w_rocket_launcher.mdl",
	weapon_slam = "models/weapons/w_slam.mdl",
}

-- True when a path is a CSS/HL2 placeholder, not the real ARC9 mesh.
local function isPlaceholderModel(path)
	if not isstring(path) or path == "" or path == "models/error.mdl" then return true end
	path = string.lower(path)
	if string.find(path, "/arc9/", 1, true) or string.find(path, "darsu_eft", 1, true) then
		return false
	end
	return string.StartWith(path, "models/weapons/w_") or string.StartWith(path, "models/weapons/v_")
end

-- Model shown in the preview. Prefer ARC9 viewmodels (c_*.mdl); ignore CSS stand-ins
-- that many EFT SWEPs put in WorldModel (w_rif_ak47, w_snip_awp...).
-- @param item table
-- @return string|nil
function LDArmory.ItemModel(item)
	if item.model and item.model ~= "" then return item.model end
	local st = weapons.Get(item.class)
	if st then
		local vm = st.ViewModel
		local mirror = st.WorldModelMirror
		local wm = st.WorldModel
		-- ARC9 EFT: the authored mesh is the viewmodel (also used as MirrorVMWM).
		if isstring(vm) and vm ~= "" and not isPlaceholderModel(vm) then return vm end
		if isstring(mirror) and mirror ~= "" and not isPlaceholderModel(mirror) then return mirror end
		if isstring(wm) and wm ~= "" and not isPlaceholderModel(wm) and file.Exists(wm, "GAME") then
			return wm
		end
		if isstring(vm) and vm ~= "" then return vm end
	end
	return HL2_MODELS[item.class]
end

-- 0-1 bar with ARC9's "fifty" idea: value == fifty gives a half bar.
local function bar(value, fifty, lowerIsBetter)
	value = tonumber(value) or 0
	if value <= 0 then return lowerIsBetter and 1 or 0 end
	local f = value / (value + fifty)
	return lowerIsBetter and (1 - f) or f
end

local function round(v, decimals)
	local m = 10 ^ (decimals or 0)
	return math.Round((tonumber(v) or 0) * m) / m
end

local function firemodesText(modes)
	local parts = {}
	for _, fm in ipairs(istable(modes) and modes or {}) do
		local mode = tonumber(fm.Mode) or 1
		if mode < 0 then parts[#parts + 1] = "AUTO"
		elseif mode == 1 then parts[#parts + 1] = "SEMI"
		elseif mode > 1 then parts[#parts + 1] = "RAFALE " .. mode end
	end
	return #parts > 0 and table.concat(parts, " / ") or nil
end

-- Base stats of a weapon class (ARC9 fields, same conversions as ARC9's stats tab).
-- @param class string
-- @return table stats {label, value, frac|nil}, string|nil weapon type
function LDArmory.WeaponStats(class)
	local st = weapons.Get(class)
	local out = {}
	local function add(label, value, frac) out[#out + 1] = {label = label, value = value, frac = frac} end
	if not st then return out end

	if st.ARC9 then
		local hu = ARC9 and ARC9.HUToM or 0.0254
		local num = max(1, tonumber(st.Num) or 1)
		local dmg = tonumber(st.DamageMax) or 0
		local perShot = (st.DistributeDamage or st.NormalizeNumDamage or num == 1) and round(dmg) .. " DMG" or (round(dmg) .. " x " .. num)
		add("Dégâts", perShot, bar(dmg * ((st.DistributeDamage or st.NormalizeNumDamage) and 1 or num), 50))
		add("Cadence", round(st.RPM) .. " coups/min", bar(st.RPM, 600))
		local clip = round(st.ClipSize)
		add("Capacité", clip .. ((tonumber(st.ChamberSize) or 0) > 0 and ("+" .. st.ChamberSize) or ""), bar(clip, 20))
		add("Portée", round((st.RangeMax or 0) * hu) .. " m", bar((st.RangeMax or 0) * hu, 150))
		if (tonumber(st.Spread) or 0) > 0 then add("Précision", round(st.Spread * 360 * 60 / 10, 1) .. " MOA", bar(st.Spread * 360 * 60 / 10, 10, true)) end
		if not st.ShootEnt then
			add("Vélocité", round((st.PhysBulletMuzzleVelocity or 0) * hu) .. " m/s", bar((st.PhysBulletMuzzleVelocity or 0) * hu, 400))
			add("Pénétration", round((st.Penetration or 0) * hu * 1000) .. " mm", bar((st.Penetration or 0) * hu * 1000, 300))
		end
		add("Perforation", round((st.ArmorPiercing or 0) * 100) .. " %", math.Clamp(st.ArmorPiercing or 0, 0, 1))
		add("Mobilité", round((st.SpeedMult or 1) * 100) .. " %", math.Clamp(st.SpeedMult or 1, 0, 1))
		add("Visée", round(st.AimDownSightsTime, 2) .. " s", bar(st.AimDownSightsTime, 0.3, true))
		add("Sortie de sprint", round(st.SprintToFireTime, 2) .. " s", bar(st.SprintToFireTime, 0.3, true))
		local modes = firemodesText(st.Firemodes)
		if modes then add("Modes de tir", modes) end
		if isstring(st.Ammo) and st.Ammo ~= "" then
			add("Munitions", (ARC9 and ARC9:GetPhrase("ammo." .. st.Ammo)) or st.Ammo)
		end
		local wtype = st.Class
		if ARC9 and isstring(wtype) then wtype = ARC9:GetPhrase(wtype) or wtype end
		return out, wtype
	end

	local primary = istable(st.Primary) and st.Primary or {}
	if tonumber(primary.Damage) then
		local num = max(1, tonumber(primary.NumShots or primary.NumberofShots) or 1)
		add("Dégâts", round(primary.Damage) .. (num > 1 and (" x " .. num) or " DMG"), bar(primary.Damage * num, 50))
	end
	if tonumber(primary.Delay) and primary.Delay > 0 then add("Cadence", round(60 / primary.Delay) .. " coups/min", bar(60 / primary.Delay, 600)) end
	if tonumber(primary.ClipSize) and primary.ClipSize > 0 then add("Capacité", tostring(primary.ClipSize), bar(primary.ClipSize, 20)) end
	if primary.Automatic ~= nil then add("Mode de tir", primary.Automatic and "AUTO" or "SEMI") end
	if isstring(primary.Ammo) and primary.Ammo ~= "" and primary.Ammo ~= "none" then add("Munitions", primary.Ammo) end
	return out, nil
end

---------------------------------------------------------------------------
-- 3D preview
---------------------------------------------------------------------------

-- Bones that belong to arms / camera rigs inside viewmodels (not the weapon itself).
local RIG_BONES = {
	"valvebiped", "bip01", "finger", "hand", "arm", "clavicle", "wrist", "ulna",
	"camera", "cam_", "root", "spine", "neck", "head", "pelvis", "thigh", "calf",
	"toe", "foot", "ankle", "leg", "hip", "torso", "chest", "shoulder", "elbow",
}

local function isWeaponBone(name)
	name = string.lower(name or "")
	if name == "" then return false end
	for _, key in ipairs(RIG_BONES) do
		if string.find(name, key, 1, true) then return false end
	end
	return true
end

-- Studio body index of the current bodygroups (for util.GetModelMeshes).
-- Declared above meshPoints: Lua locals are not visible before their declaration.
local function bodyIndex(ent)
	local index, base = 0, 1
	for i = 0, ent:GetNumBodyGroups() - 1 do
		index = index + ent:GetBodygroup(i) * base
		base = base * max(1, ent:GetBodygroupCount(i))
	end
	return index
end

-- True when the skinned vertex is mostly driven by weapon bones (not arms).
local function mostlyWeaponWeights(ent, weights)
	if not istable(weights) or #weights == 0 then return true end
	local weapon = 0
	for _, wt in ipairs(weights) do
		if isWeaponBone(ent:GetBoneName(wt.bone)) then
			weapon = weapon + (wt.weight or 0)
		end
	end
	return weapon >= 0.4
end

-- Skinned vertices of the rendered mesh (sampled), in entity-local space.
-- Uses the bind poses from util.GetModelMeshes and the current bone matrices,
-- i.e. the geometry exactly as it is drawn. Returns nil when unavailable.
local MAX_SAMPLES = 2500

local function meshPoints(ent)
	local meshes, binds = util.GetModelMeshes(ent:GetModel(), 0, bodyIndex(ent))
	if not istable(meshes) or #meshes == 0 then return nil end
	local total = 0
	for _, m in ipairs(meshes) do total = total + #(m.triangles or {}) end
	if total == 0 then return nil end
	local stride = max(1, floor(total / MAX_SAMPLES))
	local matrices, points, index = {}, {}, 0
	for _, m in ipairs(meshes) do
		for _, vertex in ipairs(m.triangles or {}) do
			index = index + 1
			if index % stride == 0 and vertex.pos then
				local weights = vertex.weights
				-- Skip arms / camera-rig skinning that pulls the frame away.
				if mostlyWeaponWeights(ent, weights) then
					if istable(binds) and istable(weights) and #weights > 0 then
						local pos = Vector(0, 0, 0)
						for _, wt in ipairs(weights) do
							local bone, bind = wt.bone, binds[wt.bone]
							local matrix = matrices[bone]
							if matrix == nil then
								matrix = ent:GetBoneMatrix(bone) or false
								matrices[bone] = matrix
							end
							if matrix and bind and bind.matrix then
								pos = pos + (matrix * bind.matrix * vertex.pos) * wt.weight
							else
								pos = pos + vertex.pos * wt.weight
							end
						end
						points[#points + 1] = pos
					else
						points[#points + 1] = vertex.pos
					end
				end
			end
		end
	end
	return #points >= 8 and points or nil
end

-- AABB corners of model / render bounds (entity-local, identity pose).
local function boundCorners(mins, maxs)
	return {
		Vector(mins.x, mins.y, mins.z), Vector(maxs.x, mins.y, mins.z),
		Vector(mins.x, maxs.y, mins.z), Vector(maxs.x, maxs.y, mins.z),
		Vector(mins.x, mins.y, maxs.z), Vector(maxs.x, mins.y, maxs.z),
		Vector(mins.x, maxs.y, maxs.z), Vector(maxs.x, maxs.y, maxs.z),
	}
end

-- Points outlining the visible weapon, in entity-local space.
-- 1) rendered mesh vertices (weapon-weighted), 2) weapon bones + attachments,
-- 3) render / model bounds.
-- @return table points, string method
local function weaponPoints(ent)
	ent:SetPos(vector_origin)
	ent:SetAngles(angle_zero)
	ent:SetupBones()

	local ok, mesh = pcall(meshPoints, ent)
	if ok and mesh then return mesh, "mesh" end

	local points, all = {}, {}
	for i = 0, ent:GetBoneCount() - 1 do
		local pos = ent:GetBonePosition(i)
		if pos then
			all[#all + 1] = pos
			if isWeaponBone(ent:GetBoneName(i)) then points[#points + 1] = pos end
		end
	end
	for _, att in ipairs(ent:GetAttachments() or {}) do
		local data = ent:GetAttachment(att.id)
		if data and data.Pos then points[#points + 1] = data.Pos end
	end
	if #points >= 3 then return points, "bones" end

	local rmins, rmaxs = ent:GetRenderBounds()
	if rmins and rmaxs and rmins ~= rmaxs then
		return boundCorners(rmins, rmaxs), "render"
	end
	if #all >= 3 then return all, "all bones" end
	local mins, maxs = ent:GetModelBounds()
	return boundCorners(mins, maxs), "bounds"
end

-- Axis-aligned box of a point cloud; drops extreme outliers (viewmodel debris).
-- @return Vector center, number radius
local function frameFromPoints(points)
	local lo = Vector(math.huge, math.huge, math.huge)
	local hi = Vector(-math.huge, -math.huge, -math.huge)
	for _, p in ipairs(points) do
		lo.x, lo.y, lo.z = min(lo.x, p.x), min(lo.y, p.y), min(lo.z, p.z)
		hi.x, hi.y, hi.z = max(hi.x, p.x), max(hi.y, p.y), max(hi.z, p.z)
	end
	local center = (lo + hi) * 0.5
	local extents = (hi - lo) * 0.5
	-- Soft clamp: if one axis dwarfs the others (leftover arm), shrink toward the median axis.
	local axes = {extents.x, extents.y, extents.z}
	table.sort(axes)
	local median = axes[2]
	if median > 0.1 and axes[3] > median * 3.5 then
		local limit = median * 2.5
		lo.x, hi.x = max(lo.x, center.x - limit), min(hi.x, center.x + limit)
		lo.y, hi.y = max(lo.y, center.y - limit), min(hi.y, center.y + limit)
		lo.z, hi.z = max(lo.z, center.z - limit), min(hi.z, center.z + limit)
		center = (lo + hi) * 0.5
	end
	local radius = 0
	for _, p in ipairs(points) do
		local q = Vector(
			math.Clamp(p.x, lo.x, hi.x),
			math.Clamp(p.y, lo.y, hi.y),
			math.Clamp(p.z, lo.z, hi.z)
		)
		radius = max(radius, q:Distance(center))
	end
	return center, max(4, radius)
end

-- Distance so a sphere of `radius` fills ~`fill` of the panel (vertical FOV).
local function fitDistance(radius, w, h, fov, fill)
	fill = fill or 0.78
	local aspect = max(w, 1) / max(h, 1)
	local half = math.tan(math.rad(fov * 0.5))
	local distV = radius / (half * fill)
	local distH = radius / (half * aspect * fill)
	return max(distV, distH, radius * 1.2)
end

-- Base orientation: ARC9 viewmodels use the author's customize angle (side profile),
-- converted from ARC9's camera (looking +x) to ours (looking +y).
-- Worldmodels keep identity: Source WMs are usually barrel-+X, which is already a side view
-- for a camera looking along +Y.
local function baseAngle(st, isViewModel)
	local ang = Angle(0, 0, 0)
	if not (st and isViewModel) then return ang end
	local ca = st.CustomizeAng or Angle(90, 0, 0)
	local sa = st.CustomizeSnapshotAng or angle_zero
	ang:RotateAroundAxis(Vector(0, 0, 1), ca.p + sa.p)
	ang:RotateAroundAxis(Vector(0, -1, 0), ca.y + sa.y)
	ang:RotateAroundAxis(Vector(1, 0, 0), ca.r + sa.r)
	ang:RotateAroundAxis(Vector(0, 0, 1), 90)
	return ang
end

---------------------------------------------------------------------------
-- ARC9 default attachments (modular weapons: barrel, stock, mag... are attachments)
---------------------------------------------------------------------------

-- Attachment installed by default in a slot (Installed, then Integral).
local function defaultAtt(slot)
	if isstring(slot.Installed) and ARC9.Attachments[slot.Installed] then return slot.Installed end
	if isstring(slot.Integral) and ARC9.Attachments[slot.Integral] then return slot.Integral end
	if slot.Integral and slot.Category then
		local atts = ARC9.GetAttsForCats(slot.Category)
		table.sort(atts)
		return atts[1]
	end
end

-- Flatten the default attachment tree, positioning sub-slots like SWEP:BuildSubAttachmentTree,
-- and collect the active elements like SWEP:GetElements.
-- @param st table stored ARC9 weapon
-- @return table parts {slot, atttbl}, table elements set
local function defaultParts(st)
	local parts, elements = {}, {}
	local function addElements(list)
		if isstring(list) then elements[list] = true return end
		for _, e in ipairs(istable(list) and list or {}) do elements[e] = true end
	end
	-- Variant elements must be known before resolving inherited slots (e.g. sawed-off stock).
	addElements(st.DefaultElements)
	local function walk(slot, depth)
		local excluded = slot.ExcludeElements
		if isstring(excluded) then excluded = {excluded} end
		for _, element in ipairs(istable(excluded) and excluded or {}) do
			if elements[element] then return end
		end
		local att = defaultAtt(slot)
		local atttbl = att and ARC9.GetAttTable(att)
		if atttbl then
			-- Resolve weapon overrides and the selected folding-stock state, as ARC9 does.
			atttbl = table.Copy(atttbl)
			local overrides = st.AttachmentTableOverrides and st.AttachmentTableOverrides[att]
			if overrides then table.Merge(atttbl, overrides) end
			local toggle = atttbl.ToggleStats and atttbl.ToggleStats[slot.ToggleNum or 1]
			if toggle then table.Merge(atttbl, toggle) end
		end
		if not atttbl then
			addElements(slot.UnInstalledElements)
			return
		end
		addElements(slot.InstalledElements)
		addElements(att)
		addElements(atttbl.ActivateElements)
		addElements(atttbl.Category)
		if not slot.NoDraw then parts[#parts + 1] = {slot = slot, atttbl = atttbl} end
		if depth >= 4 or not istable(atttbl.Attachments) then return end
		for index, sub in ipairs(atttbl.Attachments) do
			local child = table.Copy(sub)
			-- Attachment definitions describe slots; the weapon supplies their installed parts.
			local installed = slot.SubAttachments and slot.SubAttachments[index]
			if installed then table.Merge(child, installed) end
			child.Bone = slot.Bone
			child.Scale = (child.Scale or 1) * (slot.Scale or 1)
			local parentPos = slot.Pos or Vector()
			local parentAng = slot.Ang or Angle()
			local forward, up, right = Angle(0, 0, 0):Forward(), Angle(0, 0, 0):Up(), Angle(0, 0, 0):Right()
			forward:Rotate(-parentAng)
			up:Rotate(-parentAng)
			right:Rotate(-parentAng)
			local sp = (child.Pos or Vector()) * child.Scale
			child.Pos = parentPos + forward * -sp.x + right * -sp.y + up * -sp.z
			child.Ang = parentAng + (child.Ang or Angle())
			walk(child, depth + 1)
		end
	end
	for _, slot in ipairs(istable(st.Attachments) and st.Attachments or {}) do walk(table.Copy(slot), 0) end
	return parts, elements
end

-- Default look of an ARC9 model: skin, bodygroups, element bodygroups, hidden bones
-- (same steps as SWEP:DoBodygroups in the customize menu).
local function applyArc9Look(ent, st, elements)
	ent:SetSkin(st.DefaultSkin or 0)
	ent:SetBodyGroups(st.DefaultBodygroups or "")
	local defs = table.Copy(istable(st.AttachmentElements) and st.AttachmentElements or {})
	local loaded = tonumber(st.ClipSize) or 0
	local parts = defaultParts(st)
	for _, part in ipairs(parts) do
		local att = part.atttbl
		if isnumber(att.ClipSize) then loaded = att.ClipSize end
		if istable(att.Element) then
			defs[att] = att.Element
			elements[att] = true
		end
	end
	for name in pairs(elements) do
		local ele = defs[name]
		if istable(ele) then
			for _, bg in pairs(istable(ele.Bodygroups) and ele.Bodygroups or {}) do
				if istable(bg) and isnumber(bg[1]) then ent:SetBodygroup(bg[1], bg[2] or 0) end
			end
			if ele.Skin then ent:SetSkin(ele.Skin) end
		end
	end
	-- The model contains rounds for the largest magazine, including reload-only rounds.
	for index, bones in ipairs(istable(st.BulletBones) and st.BulletBones or {}) do
		if index > loaded - (st.BulletBonesSub1 and 1 or 0) then
			for _, bone in ipairs(istable(bones) and bones or {bones}) do
				local id = isnumber(bone) and bone or ent:LookupBone(bone)
				if id then ent:ManipulateBoneScale(id, Vector(0, 0, 0)) end
			end
		end
	end
	for _, bone in ipairs(istable(st.HideBones) and st.HideBones or {}) do
		local id = isnumber(bone) and bone or ent:LookupBone(bone)
		if id then ent:ManipulateBoneScale(id, Vector(0, 0, 0)) end
	end
end

-- World transform of an attachment model (same math as SWEP:GetAttachmentPos).
local function partTransform(ent, part)
	local slot, atttbl = part.slot, part.atttbl
	local bpos, bang
	local bone = slot.Bone and ent:LookupBone(slot.Bone)
	if bone then
		local matrix = ent:GetBoneMatrix(bone)
		if matrix then bpos, bang = matrix:GetTranslation(), matrix:GetAngles() end
	end
	if not bpos then bpos, bang = ent:GetPos(), ent:GetAngles() end
	local op = slot.Pos or vector_origin
	local oa = (slot.Ang or angle_zero) + (atttbl.ModelAngleOffset or angle_zero)
	local apos = LocalToWorld(Vector(op.x, -op.y, op.z), bang, bpos, bang)
	local aang = Angle(bang.p, bang.y, bang.r)
	local forward, right, up = aang:Forward(), aang:Right(), aang:Up()
	aang:RotateAroundAxis(forward, oa.r)
	aang:RotateAroundAxis(right, oa.p)
	aang:RotateAroundAxis(up, oa.y)
	if atttbl.ModelOffset then
		local mo = atttbl.ModelOffset * (slot.Scale or 1)
		apos = apos + aang:Forward() * mo.x + aang:Right() * mo.y + aang:Up() * mo.z
	end
	return apos, aang
end

-- Clientside models of the default attachments.
local function buildParts(st)
	local out = {}
	local parts, elements = defaultParts(st)
	for _, part in ipairs(parts) do
		local atttbl = part.atttbl
		local model = atttbl.Model
		if isstring(model) and model ~= "" and not atttbl.NoDraw and file.Exists(model, "GAME") then
			local csm = ClientsideModel(model, RENDERGROUP_OPAQUE)
			if IsValid(csm) then
				csm:SetNoDraw(true)
				if atttbl.ModelSkin then csm:SetSkin(atttbl.ModelSkin) end
				if atttbl.ModelBodygroups then csm:SetBodyGroups(atttbl.ModelBodygroups) end
				if atttbl.ModelMaterial then
					for i = 0, 4 do csm:SetSubMaterial(i, atttbl.ModelMaterial) end
				end
				local scale = (atttbl.Scale or 1) * (part.slot.Scale or 1)
				if scale ~= 1 then
					local matrix = Matrix()
					matrix:Scale(Vector(scale, scale, scale))
					csm:EnableMatrix("RenderMultiply", matrix)
				end
				part.model, part.scale = csm, scale
				out[#out + 1] = part
			end
		end
	end
	return out, elements
end

local function removeParts(parts)
	for _, part in ipairs(parts or {}) do
		if IsValid(part.model) then part.model:Remove() end
	end
end

-- Place and draw attachments on the current pose of `ent`.
local function drawParts(ent, parts)
	for _, part in ipairs(parts) do
		local pos, ang = partTransform(ent, part)
		part.model:SetPos(pos)
		part.model:SetAngles(ang)
		part.model:DrawModel()
	end
end

-- Turntable model view (drag to rotate, gentle idle sway).
local function createPreview(parent)
	local view = vgui.Create("DPanel", parent)
	view._yaw = 0
	view._parts = {}
	view:SetMouseInputEnabled(true)
	view:SetCursor("sizewe")

	-- @param path string|nil model path
	-- @param arc9 table|nil stored ARC9 weapon table when path is its viewmodel
	view.SetModelPath = function(self, path, arc9)
		if IsValid(self._ent) then self._ent:Remove() end
		removeParts(self._parts)
		self._ent, self._parts, self._yaw, self._fade = nil, {}, 0, 0
		-- util.IsValidModel is false client-side for models not precached yet: check the file instead.
		if not path or path == "" then return end
		if not file.Exists(path, "GAME") then
			MsgN("[LDArmory] apercu : modele introuvable " .. path)
			return
		end
		util.PrecacheModel(path)
		local ent = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if not IsValid(ent) then
			MsgN("[LDArmory] apercu : impossible de charger " .. path)
			return
		end
		ent:SetNoDraw(true)
		-- Freeze the authored idle pose, including the magazine and barrel bones.
		local idle = arc9 and arc9.Animations and arc9.Animations.idle
		local source = idle and idle.Source or "idle"
		if istable(source) then source = source[1] end
		local seq = isstring(source) and ent:LookupSequence(source)
		if seq and seq >= 0 then ent:ResetSequence(seq) end
		ent:SetCycle(0)
		ent:SetPlaybackRate(0)
		if arc9 and ARC9 and ARC9.GetAttTable then
			local parts, elements = buildParts(arc9)
			self._parts = parts
			applyArc9Look(ent, arc9, elements)
		end
		local points, method = weaponPoints(ent)
		if #self._parts > 0 then
			for _, part in ipairs(self._parts) do
				local pos, ang = partTransform(ent, part)
				local mins, maxs = part.model:GetModelBounds()
				mins, maxs = mins * part.scale, maxs * part.scale
				for _, corner in ipairs(boundCorners(mins, maxs)) do
					points[#points + 1] = LocalToWorld(corner, angle_zero, pos, ang)
				end
			end
		end
		local center, radius = frameFromPoints(points)
		self._center = center
		-- bones sit inside the mesh: add a margin unless the real geometry was measured
		self._radius = radius * (method == "mesh" and 1.08 or 1.22)
		LDArmory._previewDebug = string.format("model=%s method=%s points=%d parts=%d center=(%.1f %.1f %.1f) radius=%.1f",
			path, method, #points, #self._parts, center.x, center.y, center.z, self._radius)
		self._base = baseAngle(arc9, arc9 ~= nil)
		self._ent = ent
	end

	view.OnRemove = function(self)
		if IsValid(self._ent) then self._ent:Remove() end
		removeParts(self._parts)
	end

	view.OnMousePressed = function(self, code)
		if code == MOUSE_LEFT then self._drag = {x = gui.MouseX(), yaw = self._yaw} end
	end

	view.Think = function(self)
		if self._drag then
			if input.IsMouseDown(MOUSE_LEFT) then
				self._yaw = self._drag.yaw + (gui.MouseX() - self._drag.x) * 0.5
			else
				self._drag = nil
			end
		end
	end

	view.Paint = function(self, w, h)
		local ent = self._ent
		if not IsValid(ent) then
			draw.SimpleText("Aperçu indisponible", "LD.Small", w * 0.5, h * 0.5, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end
		self._fade = min(1, (self._fade or 0) + FrameTime() * 3)
		local sway = self._drag and 0 or math.sin(CurTime() * 0.5) * 14
		local base = self._base or angle_zero
		local ang = Angle(base.p, base.y, base.r)
		ang:RotateAroundAxis(Vector(0, 0, 1), self._yaw + sway)
		local offset = Vector(self._center)
		offset:Rotate(ang)
		ent:SetAngles(ang)
		ent:SetPos(-offset)

		local fov = 28
		local dist = fitDistance(self._radius, w, h, fov, 0.8)
		local sx, sy = self:LocalToScreen(0, 0)
		cam.Start3D(Vector(0, -dist, 0), Angle(0, 90, 0), fov, sx, sy, w, h, 1, dist * 5)
			render.SuppressEngineLighting(true)
			render.ResetModelLighting(0.32, 0.32, 0.32)
			render.SetModelLighting(BOX_TOP, 1, 1, 1)
			render.SetModelLighting(BOX_FRONT, 0.85, 0.85, 0.85)
			render.SetModelLighting(BOX_RIGHT, 0.5, 0.5, 0.5)
			render.SetBlend(self._fade)
			ent:SetupBones()
			ent:DrawModel()
			if #self._parts > 0 then drawParts(ent, self._parts) end
			render.SetBlend(1)
			render.SuppressEngineLighting(false)
		cam.End3D()
	end

	return view
end

-- Legacy preview debug (framing helpers above remain available for tools).
concommand.Add("ld_armurerie_preview_debug", function()
	MsgN("[LDArmory] " .. tostring(LDArmory._previewDebug or "aucun apercu"))
end)

