-- oink.industries
-- lua source: addons/ld_sck/lua/ld_sck/client/cl_math.lua
-- LD SCK Pose · math bone / element (meme convention que Clavus SCK)
LDSck = LDSck or {}

--[[
Orientation bone (ou relative) pour un element SCK.
@param basetab table
@param tab table
@param ent Entity
@param bone_override string|nil
@return Vector|nil, Angle|nil
]]
function LDSck.GetBoneOrientation(basetab, tab, ent, bone_override)
	if not istable(tab) or not IsValid(ent) then return end

	local pos, ang
	if tab.rel and tab.rel ~= "" then
		local v = basetab and basetab[tab.rel]
		if not v then return end
		pos, ang = LDSck.GetBoneOrientation(basetab, v, ent)
		if not pos then return end
		pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
		ang:RotateAroundAxis(ang:Up(), v.angle.y)
		ang:RotateAroundAxis(ang:Right(), v.angle.p)
		ang:RotateAroundAxis(ang:Forward(), v.angle.r)
	else
		local bone = ent:LookupBone(bone_override or tab.bone)
		if not bone then return end
		pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
		local m = ent:GetBoneMatrix(bone)
		if m then
			pos, ang = m:GetTranslation(), m:GetAngles()
		end
	end
	return pos, ang
end

--[[
Transform monde d'un element SCK (origine modele + angles finaux).
@param basetab table
@param tab table
@param ent Entity
@return Vector|nil, Angle|nil, Angle|nil boneAng
]]
function LDSck.GetElementTransform(basetab, tab, ent)
	local bonePos, boneAng = LDSck.GetBoneOrientation(basetab, tab, ent)
	if not bonePos then return end

	local pos = bonePos
		+ boneAng:Forward() * tab.pos.x
		+ boneAng:Right() * tab.pos.y
		+ boneAng:Up() * tab.pos.z

	local ang = Angle(boneAng.p, boneAng.y, boneAng.r)
	ang:RotateAroundAxis(ang:Up(), tab.angle.y)
	ang:RotateAroundAxis(ang:Right(), tab.angle.p)
	ang:RotateAroundAxis(ang:Forward(), tab.angle.r)

	return pos, ang, boneAng
end

--[[
Liste les cles d'elements Model d'une table SCK.
@param tab table|nil
@return table string[]
]]
function LDSck.ListElements(tab)
	local out = {}
	if not istable(tab) then return out end
	for k, v in pairs(tab) do
		if istable(v) and v.type == "Model" then
			out[#out + 1] = k
		end
	end
	table.sort(out)
	return out
end

--[[
Snippet Lua pret a coller pour pos/angle/size.
@param tab table
@return string
]]
function LDSck.FormatElementLua(tab)
	if not istable(tab) then return "" end
	local p, a, s = tab.pos, tab.angle, tab.size
	return string.format(
		"pos = Vector(%.3f, %.3f, %.3f),\nangle = Angle(%.3f, %.3f, %.3f),\nsize = Vector(%.3f, %.3f, %.3f),",
		p.x, p.y, p.z,
		a.p, a.y, a.r,
		s.x, s.y, s.z
	)
end

