-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/weapons/tfa_gun_base/client/mods.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
--[[Thanks to Clavus.  Like seriously, SCK was brilliant. Even though you didn't include a license anywhere I could find, it's only fit to credit you.]]
--

local vector_origin = Vector()
local angle_zero = Angle()

local FrameTime = FrameTime
local FrameNumber = FrameNumber

--[[
Function Name:  InitMods
Syntax: self:InitMods().  Should be called only once for best performance.
Returns:  Nothing.
Notes:  Creates the VElements and WElements table, and sets up mods.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:InitMods()
	--Create a new table for every weapon instance.
	self.SWEPConstructionKit = true

	self.ViewModelElements = self:CPTbl(self.ViewModelElements)
	self.WorldModelElements = self:CPTbl(self.WorldModelElements)
	self.ViewModelBoneMods = self:CPTbl(self.ViewModelBoneMods)

	-- i have no idea how this gonna behave without that with SWEP Construction kit
	-- so we gonna leave this thing alone and precache everything
	self:CreateModels(self.ViewModelElements, true) -- create viewmodels
	self:CreateModels(self.WorldModelElements) -- create worldmodels

	--Build the bones and such.
	if self:OwnerIsValid() then
		local vm = self.OwnerViewModel

		if IsValid(vm) then
			--self:ResetBonePositions(vm)
			if (self.ShowViewModel == nil or self.ShowViewModel) then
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
	if MarnalSetAside.LasersAndLights then return end

	self:DrawLaser(view)
	self:DrawFlashlight(view)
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

	local self2 = self:GetTable()

	self2.CalcViewModelOffsets(self, vm, ply, flags)
	self2.UpdateProjectedTextures(self, vm)

	self2.ProcessBodygroups(self)

	--vm:SetupBones()

	if self2.GetHidden(self) then
		render.SetBlend(0)
	end

end

SWEP.LastSwayVector = vector_origin * 1
SWEP.LastSwayAngle = angle_zero * 1

local lastframe = FrameNumber() - 1
function SWEP:CalcViewModelOffsets(vm, ply, flags)
	if lastframe == FrameNumber() then return end
	lastframe = FrameNumber()

	local self2 = self:GetTable()
	self2.UpdateEngineBob(self)

	local delta = FrameTime()

	self2.Sway(self, self2.LastSwayVector, self2.LastSwayAngle, delta)
	self2.CalculateViewModelOffset(self, delta)
	self2.CalculateViewModelFlip(self)
end

SWEP.CameraAttachmentOffsets = {{"p", 0}, {"y", 0}, {"r", 0}}
SWEP.CameraAttachment = nil
SWEP.CameraAttachments = {"camera", "attach_camera", "view", "cam", "look"}
SWEP.CameraAngCache = Angle()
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
		self.vRenderOrder = {}
		self.wRenderOrder = {}
		self.VElementsBodygroupsCache = {}
		self.WElementsBodygroupsCache = {}

		local ViewModelElements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion) or {}
		local WorldModelElements = self:GetStatRaw("WorldModelElements", TFA.LatestDataVersion) or {}

		if istable(ViewModelElements) then
			local target = self.vRenderOrder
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
			local target2 = self.wRenderOrder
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

		return self.vRenderOrder, self.wRenderOrder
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

local DRAW_AND_SETUP = 0
local ONLY_DRAW = 1
local ONLY_SETUP = 2

local STUDIO_SSAODEPTHTEXTURE = STUDIO_SSAODEPTHTEXTURE
local STUDIO_SHADOWDEPTHTEXTURE = STUDIO_SHADOWDEPTHTEXTURE

local bit_band = bit.band
local bit_bor = bit.bor
local bit_bnot = bit.bnot

-- pos + ang:Forward() * x + ang:Right() * y + ang:Up() * z, evaluated in the same order but in place on `pos`
-- (callers only pass the fresh vector returned by GetBoneOrientation / bone matrices): 3 allocations instead of 9
local function OffsetInPlace(pos, ang, x, y, z)
	local axis = ang:Forward()
	axis:Mul(x)
	pos:Add(axis)

	axis = ang:Right()
	axis:Mul(y)
	pos:Add(axis)

	axis = ang:Up()
	axis:Mul(z)
	pos:Add(axis)

	return pos
end

-- What other players carry is placed with plain numbers. A vector, an angle or a matrix created on every frame is thrown away
-- at once, and the game freezes for as long as it takes to visit all those thrown away since the previous time.
-- A frame here is 12 numbers: the three axes written line by line (xx, xy, xz, yx...), then the position.
local sqrt, sin, cos, atan2, rad, deg = math.sqrt, math.sin, math.cos, math.atan2, math.rad, math.deg
local drawPos, drawAng = Vector(), Angle() -- only read by the calls that receive them, which keep a copy

local function AxesFromAngle(p, y, r)
	p, y, r = rad(p), rad(y), rad(r)
	local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)

	return cp * cy, sp * sr * cy - cr * sy, sp * cr * cy + sr * sy,
		cp * sy, sp * sr * sy + cr * cy, sp * cr * sy - sr * cy,
		-sp, sr * cp, cr * cp
end

-- Same angles as VMatrix:GetAngles
local function SetAngleFromAxes(ang, xx, xy, xz, yx, yy, yz, zx, zy, zz)
	local flat = sqrt(xx * xx + yx * yx)

	if flat > 0.001 then
		ang:SetUnpacked(deg(atan2(-zx, flat)), deg(atan2(yx, xx)), deg(atan2(zy, zz)))
	else
		ang:SetUnpacked(deg(atan2(-zx, flat)), deg(atan2(-xy, yy)), 0)
	end
end

-- Frame of a bone matrix, as given by its GetTranslation and GetAngles: a scaled bone gives axes of length 1
local function FrameFromMatrix(xx, xy, xz, x, yx, yy, yz, y, zx, zy, zz, z)
	local flat = sqrt(xx * xx + yx * yx)
	local length = sqrt(flat * flat + zx * zx)
	local sp, cp, sy, cy, sr, cr = 0, 1, 0, 1, 0, 1

	if length > 0 then
		sp, cp = -zx / length, flat / length
	end

	if flat > 0.001 then
		sy, cy = yx / flat, xx / flat

		local side = sqrt(zy * zy + zz * zz)

		if side > 0 then
			sr, cr = zy / side, zz / side
		end
	else
		local side = sqrt(xy * xy + yy * yy)

		if side > 0 then
			sy, cy = -xy / side, yy / side
		end
	end

	return cp * cy, sp * sr * cy - cr * sy, sp * cr * cy + sr * sy,
		cp * sy, sp * sr * sy + cr * cy, sp * cr * sy - sr * cy,
		-sp, sr * cp, cr * cp,
		x, y, z
end

-- [table holding the angle] = {pitch, yaw, roll, then the axes they give}
local turns = setmetatable({}, {__mode = "k"})

-- Same place as OffsetInPlace(pos, ang, right, down, up) followed by the rotations around Up, Right and Forward
local function PlaceInFrame(holder, right, down, up, pitch, yaw, roll, xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z)
	local turn = turns[holder]

	if not turn or turn[1] ~= pitch or turn[2] ~= yaw or turn[3] ~= roll then
		turn = {pitch, yaw, roll, AxesFromAngle(-pitch, yaw, roll)}
		turns[holder] = turn
	end

	local a, b, c, d, e, f, g, h, i = turn[4], turn[5], turn[6], turn[7], turn[8], turn[9], turn[10], turn[11], turn[12]

	return xx * a + xy * d + xz * g, xx * b + xy * e + xz * h, xx * c + xy * f + xz * i,
		yx * a + yy * d + yz * g, yx * b + yy * e + yz * h, yx * c + yy * f + yz * i,
		zx * a + zy * d + zz * g, zx * b + zy * e + zz * h, zx * c + zy * f + zz * i,
		x + xx * right - xy * down + xz * up, y + yx * right - yy * down + yz * up, z + zx * right - zy * down + zz * up
end

local function PlaceElement(element, ...)
	local x, y, z = element.pos:Unpack()
	local p, w, r = element.angle:Unpack()

	return PlaceInFrame(element, x, y, z, p, w, r, ...)
end

-- MarnalPackChemins remaps are static after load; it lower/replace-allocates on every string call
local resolvedMaterials = setmetatable({}, {__index = function(t, k)
	local v = MarnalPackChemins.Material(k)
	t[k] = v
	return v
end})

-- skip SetMaterial calls that would not change the model (old code re-set remapped materials every frame)
local function SyncElementMaterial(model, material)
	local current = model:GetMaterial()

	if not material or material == "" then
		if current ~= "" then
			model:SetMaterial("")
		end
	elseif current ~= material then
		local resolved = resolvedMaterials[material]

		if current ~= resolved then
			model:SetMaterial(resolved)
		end
	end
end

local function draw_element_closure(self, self2, name, index, vm, ViewModelElements, element, nodraw, flags)
	if self2.GetStatL(self, "ViewModelElements." .. name .. ".active") == false then return end
	if self2.TFA_IsDrawingStencilSights and self2.GetStatL(self, "StencilSight_VElement") == name then return end

	local pos, ang = self:GetBoneOrientation(ViewModelElements, element, vm, nil, true)
	if not pos and not element.bonemerge then return end

	self:PrecacheElement(element, true)

	local model = element.curmodel
	local sprite = element.spritemat

	local dodraw = nodraw == DRAW_AND_SETUP or nodraw == ONLY_DRAW
	local dosetup = nodraw == DRAW_AND_SETUP or nodraw == ONLY_SETUP

	if dodraw and element.translucent then
		if nodraw == ONLY_DRAW and (bit_band(flags or 0, STUDIO_SSAODEPTHTEXTURE) ~= 0 or bit_band(flags or 0, STUDIO_SHADOWDEPTHTEXTURE) ~= 0) then
			dodraw = false
		end

		flags = bit_bor(flags or 0, STUDIO_TWOPASS)
		if nodraw == DRAW_AND_SETUP then
			flags = bit_band(flags or 0, bit_bnot(STUDIO_TRANSPARENCY))
		end
	end

	if element.type == "Model" and IsValid(model) then
		if not element.bonemerge and dosetup then
			mirror:Identity()

			if self2.ViewModelFlip then
				-- in place, same order as pos + F * x - R * y + U * z
				local axis = ang:Forward()
				axis:Mul(element.pos.x)
				pos:Add(axis)
				axis = ang:Right()
				axis:Mul(element.pos.y)
				pos:Sub(axis)
				axis = ang:Up()
				axis:Mul(element.pos.z)
				pos:Add(axis)
				model:SetPos(pos)

				ang:RotateAroundAxis(ang:Up(), -element.angle.y)
				ang:RotateAroundAxis(ang:Right(), element.angle.p)
				ang:RotateAroundAxis(ang:Forward(), -element.angle.r)

				mirror:Scale(mirror_scale)
				mirror:Scale(element.size)
			else
				model:SetPos(OffsetInPlace(pos, ang, element.pos.x, element.pos.y, element.pos.z))

				ang:RotateAroundAxis(ang:Up(), element.angle.y)
				ang:RotateAroundAxis(ang:Right(), element.angle.p)
				ang:RotateAroundAxis(ang:Forward(), element.angle.r)

				-- (the former mirror:Scale(Vector(1, 1, 1)) on the identity was a no-op C call)
				mirror:Scale(element.size)
			end

			model:SetAngles(ang)
			model:EnableMatrix("RenderMultiply", mirror)
		end

		if dodraw then
			if element.surpresslightning then
				render.SuppressEngineLighting(true)
			end
		end

		if dosetup then
			SyncElementMaterial(model, self:GetStatL("ViewModelElements." .. name .. ".material"))

			local skin = self:GetStatL("ViewModelElements." .. name .. ".skin")

			if skin and skin ~= model:GetSkin() then
				model:SetSkin(skin)
			end

			if not self2.SCKMaterialCached_V[name] then
				self2.SCKMaterialCached_V[name] = true

				local materialtable = self:GetStatL("ViewModelElements." .. name .. ".materials", {})
				local entmats = table.GetKeys(model:GetMaterials())

				for _, k in ipairs(entmats) do
					model:SetSubMaterial(k - 1, MarnalPackChemins.Material(materialtable[k] or ""))
				end
			end

			if not self2.VElementsBodygroupsCache[index] then
				self2.VElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
			end

			if self2.VElementsBodygroupsCache[index] then
				for _b = 0, self2.VElementsBodygroupsCache[index] do
					local newbg = self2.GetStatL(self, "ViewModelElements." .. name .. ".bodygroup." .. _b, 0) -- names are not supported, use overridetable

					if model:GetBodygroup(_b) ~= newbg then
						model:SetBodygroup(_b, newbg)
					end
				end
			end

			if element.bonemerge then
				model:SetPos(pos)
				model:SetAngles(ang)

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
			elseif model:IsEffectActive(EF_BONEMERGE) then
				model:RemoveEffects(EF_BONEMERGE)
				model:SetParent(NULL)
			end
		end

		if dodraw then
			render.SetColorModulation(element.color.r / 255, element.color.g / 255, element.color.b / 255)
			render.SetBlend(element.color.a / 255)
		end

		if dosetup and model.tfa_next_setup_bones ~= next_setup_bones then
			model:InvalidateBoneCache()
			model:SetupBones()
			model.tfa_next_setup_bones = next_setup_bones
		end

		if dodraw then
			if self2.ViewModelFlip then
				render.CullMode(MATERIAL_CULLMODE_CW)
			end

			model:DrawModel(flags)

			render.SetBlend(1)
			render.SetColorModulation(1, 1, 1)

			if self2.ViewModelFlip then
				render.CullMode(MATERIAL_CULLMODE_CCW)
			end

			if element.surpresslightning then
				render.SuppressEngineLighting(false)
			end
		end
	elseif dodraw and element.type == "Sprite" and sprite then
		local drawpos = OffsetInPlace(pos, ang, element.pos.x, element.pos.y, element.pos.z)
		render.SetMaterial(MarnalPackChemins.Material(sprite))
		render.DrawSprite(drawpos, element.size.x, element.size.y, element.color)
	elseif dodraw and element.type == "Quad" and element.draw_func then
		local drawpos = OffsetInPlace(pos, ang, element.pos.x, element.pos.y, element.pos.z)
		ang:RotateAroundAxis(ang:Up(), element.angle.y)
		ang:RotateAroundAxis(ang:Right(), element.angle.p)
		ang:RotateAroundAxis(ang:Forward(), element.angle.r)

		cam.Start3D2D(drawpos, ang, element.size)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		render.PushFilterMag(TEXFILTER.ANISOTROPIC)

		drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func, self, nil, nil, nil
		ProtectedCall(dodrawfn)

		render.PopFilterMin()
		render.PopFilterMag()
		cam.End3D2D()
	end
end

function SWEP:UpdateCameraAttachment(vm)
	local self2 = self:GetTable()

	if self2.CameraAttachment then return end
	self2.CameraAttachment = -1

	for _, v in ipairs(self2.CameraAttachments) do
		local attid = vm:LookupAttachment(v)

		if attid > 0 then
			self2.CameraAttachment = attid

			break
		end
	end
end

function SWEP:UpdateCameraAngles(vm)
	local self2 = self:GetTable()
	if not self2.CameraAttachment or self2.CameraAttachment <= 0 then return end

	local angpos = vm:GetAttachment(self2.CameraAttachment)
	if not angpos or not angpos.Ang then
		self2.CameraAngCache = angle_zero * 1

		return
	end

	local off = vm:WorldToLocalAngles(angpos.Ang)

	for _, v in ipairs(self2.CameraAttachmentOffsets) do
		local offtype = v[1]
		local offang = v[2]

		if offtype == "p" then
			off:RotateAroundAxis(off:Right(), offang)
		elseif offtype == "y" then
			off:RotateAroundAxis(off:Up(), offang)
		elseif offtype == "r" then
			off:RotateAroundAxis(off:Forward(), offang)
		end
	end

	if self2.ViewModelFlip then
		off = angle_zero * 1
	end

	local cycl = vm:GetCycle()
	local stat = self2.GetStatus(self)
	if (stat == TFA.Enum.STATUS_DRAW) and cycl < 0.05 then
		local mul = cycl / 0.05

		self2.CameraAngCache = self2.CameraAngCache * mul
	elseif TFA.Enum.HolsterStatus[stat] and cycl > 0.95 and not self2.GetStatL(self, "ProceduralHolsterEnabled") then
		local mul = 1 - (cycl - 0.95) / 0.05

		self2.CameraAngCache = self2.CameraAngCache * mul
	end

	local spd = FrameTime() * 15
	self2.CameraAngCache.p = math.ApproachAngle(self2.CameraAngCache.p, off.p, (self2.CameraAngCache.p - off.p) * spd)
	self2.CameraAngCache.y = math.ApproachAngle(self2.CameraAngCache.y, off.y, (self2.CameraAngCache.y - off.y) * spd)
	self2.CameraAngCache.r = math.ApproachAngle(self2.CameraAngCache.r, off.r, (self2.CameraAngCache.r - off.r) * spd)
end

function SWEP:ViewModelDrawn(vm, flags)
	local self2 = self:GetTable()
	render.SetBlend(1)

	if self2.DrawHands then
		self2.DrawHands(self)
	end

	if not IsValid(vm) then return end
	if not self:GetOwner().GetHands then return end

	if self2.UseHands then
		local hands = self:GetOwner():GetHands()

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

	self2.UpdateCameraAttachment(self, vm)
	self2.UpdateCameraAngles(self, vm)

	local ViewModelElements = self:GetStatRawL("ViewModelElements") or {}
	local ViewModelBodygroups = self:GetStatRawL("ViewModelBodygroups") or {}

	if ViewModelElements and self2.HasInitAttachments then
		-- ViewModelElements = self:GetStatL("ViewModelElements")
		-- self:CreateModels(ViewModelElements, true)

		self2.SCKMaterialCached_V = self2.SCKMaterialCached_V or {}

		if not self2.vRenderOrder then
			self:RebuildModsRenderOrder()
		end

		vm:InvalidateBoneCache()
		vm:SetupBones()
		next_setup_bones = next_setup_bones + 1

		for index = 1, #self2.vRenderOrder do
			local name = self2.vRenderOrder[index]
			local element = ViewModelElements[name]

			if not element then
				self:RebuildModsRenderOrder()
				break
			end

			if element.type == "Bodygroup" then
				if element.index and element.value_active then
					ViewModelBodygroups[element.index] = self2.GetStatL(self, "ViewModelElements." .. name .. ".active") and element.value_active or (element.value_inactive or 0)
				end

				goto CONTINUE
			end

			if element.hide then goto CONTINUE end

			if element.type == "Quad" and element.draw_func_outer then goto CONTINUE end
			if not element.bone and not element.attachment then goto CONTINUE end

			draw_element_closure(self, self2, name, index, vm, ViewModelElements, element, DRAW_AND_SETUP, flags)

			::CONTINUE::
		end
	end

	if not self2.UseHands and self2.ViewModelDrawnPost then
		self:ViewModelDrawnPost(vm, flags)
		self:ViewModelDrawnPostFinal(vm, flags)
	end

	if self2.ShellEjectionQueue ~= 0 then
		for i = 1, self2.ShellEjectionQueue do
			self:MakeShell(true)
		end

		self2.ShellEjectionQueue = 0
	end
end

function SWEP:ViewModelDrawnPostFinal(vm, flags)
	if not IsValid(vm) then return end
	local self2 = self:GetTable()

	local ViewModelElements = self:GetStatRawL("ViewModelElements")
	if not ViewModelElements then return end

	for index = 1, #self2.vRenderOrder do
		local name = self2.vRenderOrder[index]
		local element = ViewModelElements[name]

		if element.hide or not element.translucent then goto CONTINUE end

		if element.type == "Quad" and element.draw_func_outer then goto CONTINUE end
		if not element.bone and not element.attachment then goto CONTINUE end

		draw_element_closure(self, self2, name, index, vm, ViewModelElements, element, ONLY_DRAW, flags)

		::CONTINUE::
	end
end

function SWEP:ViewModelDrawnPost(vm, flags)
	local self2 = self:GetTable()
	if not self2.VMIV(self) then return end

	if not self.ViewModelFlip then
		self2.CacheSightsPos(self, self.OwnerViewModel, false)
	end

	local ViewModelElements = self:GetStatRaw("ViewModelElements", TFA.LatestDataVersion)

	if not ViewModelElements or not self2.vRenderOrder then return end

	for index = 1, #self2.vRenderOrder do
		local name = self2.vRenderOrder[index]
		local element = ViewModelElements[name]

		if element.type == "Quad" and element.draw_func_outer and not element.hide and (element.bone or element.attachment and element.attachment ~= "") and self:GetStatL("ViewModelElements." .. name .. ".active") ~= false then
			local pos, ang = self:GetBoneOrientation(ViewModelElements, element, self2.OwnerViewModel)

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
end

--[[
Function Name:  DrawWorldModel
Syntax: self:DrawWorldModel().  Automatically called already.
Returns:  Nothing.
Notes:  This draws the world model, plus its attachments.
Purpose:  SWEP Construction Kit Compatibility / Basic Attachments.
]]
--
function SWEP:DrawWorldModel()
	local self2 = self:GetTable()

	local skinStat = self2.GetStatL(self, "Skin")
	if isnumber(skinStat) then
		if self:GetSkin() ~= skinStat then
			self:SetSkin(skinStat)
		end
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
				self:SetSubMaterial(k - 1, MarnalPackChemins.Material(v))
				self2.MaterialCached_W[k] = true
			end

			::CONTINUE::
		end
	end

	local ply = self:GetOwner()
	local validowner = IsValid(ply)

	if validowner then
		-- why? this tanks FPS because source doesn't have a chance to setup bones when it needs to
		-- instead we ask it to do it `right now`
		-- k then
		-- (the bones of the player are kept: throwing them away here made the game place them again for the weapon, then again
		-- for the player, with the same result)
		ply:SetupBones()
		self:InvalidateBoneCache()
	end

	if self2.ShowWorldModel == nil or self2.ShowWorldModel or not validowner then
		self2.WorldModelOffsetUpdate(self, ply)
		self2.ProcessBodygroups(self)

		-- every bone is placed here, once: DrawModel uses them as they are, then the accessories find theirs
		self:SetupBones()
		self:DrawModel()
	else
		self:SetupBones()
	end

	self2.UpdateWMBonePositions(self)

	self:DrawWElements()

	if IsValid(self) and self.IsTFAWeapon and (self:GetOwner() ~= LocalPlayer() or not self:IsFirstPerson()) then
		self2.UpdateProjectedTextures(self, false)
	end
end

-- The names under which the settings of an accessory are read never change: built once per accessory name, instead of
-- several strings for every accessory drawn on every frame.
local elementStats = setmetatable({}, {__index = function(t, name)
	local path = "WorldModelElements." .. name

	local names = {
		active = path .. ".active",
		material = path .. ".material",
		materials = path .. ".materials",
		skin = path .. ".skin",
		bodygroups = setmetatable({}, {__index = function(t2, id)
			local v = path .. ".bodygroup." .. id
			t2[id] = v
			return v
		end})
	}

	t[name] = names
	return names
end})

local HAND = "ValveBiped.Bip01_R_Hand"

-- the last bone read, for the accessories of one weapon that hang from the same one
local boneEnt, boneId, bxx, bxy, bxz, byx, byy, byz, bzx, bzy, bzz, bx, by, bz

-- Frame of a bone or of an attachment, as read by GetBoneOrientation
local function GetFrame(ent, id, isAttachment)
	if not id or id == -1 then return end

	if ent.tfa_next_setup_bones ~= next_setup_bones then
		ent:InvalidateBoneCache()
		ent:SetupBones()
		ent.tfa_next_setup_bones = next_setup_bones
		boneEnt = nil
	end

	if isAttachment then
		local found = ent:GetAttachment(id)
		if not found then return 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0 end

		local xx, xy, xz, yx, yy, yz, zx, zy, zz = AxesFromAngle(found.Ang:Unpack())

		return xx, xy, xz, yx, yy, yz, zx, zy, zz, found.Pos:Unpack()
	end

	if boneEnt ~= ent or boneId ~= id then
		local matrix = ent:GetBoneMatrix(id)
		if not matrix then return 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0 end

		bxx, bxy, bxz, byx, byy, byz, bzx, bzy, bzz, bx, by, bz = FrameFromMatrix(matrix:Unpack())
		boneEnt, boneId = ent, id
	end

	return bxx, bxy, bxz, byx, byy, byz, bzx, bzy, bzz, bx, by, bz
end

-- Same frame as GetBoneOrientation gives for an accessory of the world model, `ownerBone` being its bone on the owner
local function GetElementFrame(elements, element, ent, ownerBone)
	local rel, attachment, bone = element.rel, element.attachment, element.bone

	if rel and rel ~= "" and not element.bonemerge then
		local parent = elements[rel]
		if not parent then return 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0 end

		local model = parent.curmodel
		local onAttachment = attachment and attachment ~= "" and model:LookupAttachment(attachment)

		if onAttachment and onAttachment ~= 0 then
			if onAttachment ~= -1 then return GetFrame(model, onAttachment, true) end
		elseif model and ent ~= model and (parent.bonemerge or (bone and bone ~= "" and model:LookupBone(bone))) then
			if not IsValid(model) then return 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0 end

			return GetFrame(model, model:LookupBone(bone or parent.bone) or 0)
		else
			return PlaceElement(parent, GetFrame(ent, ent:LookupBone(parent.bone) or 0))
		end
	end

	if attachment ~= nil then return GetFrame(ent, ent:LookupAttachment(bone and attachment or HAND), true) end

	return GetFrame(ent, ownerBone or ent:LookupBone(bone or HAND) or 0)
end

function SWEP:DrawWElements()
	local self2 = self:GetTable()

	local WorldModelElements = self2.GetStatRaw(self, "WorldModelElements", TFA.LatestDataVersion)

	if not WorldModelElements then return end

	if not self2.SCKMaterialCached_W then
		self2.SCKMaterialCached_W = {}
	end

	if not self2.wRenderOrder then
		self2.RebuildModsRenderOrder(self)
	end

	local ply = self:GetOwner()
	local validowner = IsValid(ply)
	local lookedUp, ownerBone

	boneEnt = nil

	for index = 1, #self2.wRenderOrder do
		local name = self2.wRenderOrder[index]
		local element = WorldModelElements[name]

		if not element then
			self2.RebuildModsRenderOrder(self)
			break
		end

		local stats = elementStats[name]

		if element.type == "Bodygroup" then
			if element.index and element.value_active then
				self2.WorldModelBodygroups[element.index] = self2.GetStatL(self, stats.active) and element.value_active or (element.value_inactive or 0)
			end

			goto CONTINUE
		end

		if element.hide then goto CONTINUE end
		if self2.GetStatL(self, stats.active) == false then goto CONTINUE end

		local bone = element.bone or HAND

		if bone ~= lookedUp then
			lookedUp, ownerBone = bone, validowner and ply:LookupBone(bone) or nil
		end

		local bone_ent = ownerBone and ply or self
		local isModel = element.type == "Model"
		local pos, ang, xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z

		if isModel then
			xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z = GetElementFrame(WorldModelElements, element, bone_ent, ownerBone)
		elseif element.bone then
			pos, ang = self2.GetBoneOrientation(self, WorldModelElements, element, bone_ent)
		else
			pos, ang = self2.GetBoneOrientation(self, WorldModelElements, element, bone_ent, HAND)
		end

		if not xx and not pos and not element.bonemerge then goto CONTINUE end

		self2.PrecacheElement(self, element, true)

		local model = element.curmodel
		local sprite = element.spritemat

		if isModel and IsValid(model) then
			if xx then
				if not element.bonemerge then
					xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z = PlaceElement(element, xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z)
				end

				drawPos:SetUnpacked(x, y, z)
				SetAngleFromAxes(drawAng, xx, xy, xz, yx, yy, yz, zx, zy, zz)
				model:SetPos(drawPos)
				model:SetAngles(drawAng)
			end

			SyncElementMaterial(model, self2.GetStatL(self, stats.material))

			local skin = self2.GetStatL(self, stats.skin)

			if skin and skin ~= model:GetSkin() then
				model:SetSkin(skin)
			end

			if not self2.SCKMaterialCached_W[name] then
				self2.SCKMaterialCached_W[name] = true

				local materialtable = self2.GetStatL(self, stats.materials, {})
				local entmats = table.GetKeys(model:GetMaterials())

				for _, k in ipairs(entmats) do
					model:SetSubMaterial(k - 1, MarnalPackChemins.Material(materialtable[k] or ""))
				end
			end

			if not self2.WElementsBodygroupsCache[index] then
				self2.WElementsBodygroupsCache[index] = #model:GetBodyGroups() - 1
			end

			if self2.WElementsBodygroupsCache[index] then
				for _b = 0, self2.WElementsBodygroupsCache[index] do
					local newbg = self2.GetStatL(self, stats.bodygroups[_b], 0) -- names are not supported, use overridetable

					if model:GetBodygroup(_b) ~= newbg then
						model:SetBodygroup(_b, newbg)
					end
				end
			end

			if element.surpresslightning then
				render.SuppressEngineLighting(true)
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

			render.SetColorModulation(element.color.r / 255, element.color.g / 255, element.color.b / 255)
			render.SetBlend(element.color.a / 255)

			model:DrawModel()

			render.SetBlend(1)
			render.SetColorModulation(1, 1, 1)

			if element.surpresslightning then
				render.SuppressEngineLighting(false)
			end
		elseif element.type == "Sprite" and sprite then
			local drawpos = OffsetInPlace(pos, ang, element.pos.x, element.pos.y, element.pos.z)
			render.SetMaterial(MarnalPackChemins.Material(sprite))
			render.DrawSprite(drawpos, element.size.x, element.size.y, element.color)
		elseif element.type == "Quad" and element.draw_func then
			local drawpos = OffsetInPlace(pos, ang, element.pos.x, element.pos.y, element.pos.z)
			ang:RotateAroundAxis(ang:Up(), element.angle.y)
			ang:RotateAroundAxis(ang:Right(), element.angle.p)
			ang:RotateAroundAxis(ang:Forward(), element.angle.r)
			cam.Start3D2D(drawpos, ang, element.size)

			drawfn, drawself, fndrawpos, fndrawang, fndrawsize = element.draw_func, self, nil, nil, nil
			ProtectedCall(dodrawfn)

			cam.End3D2D()
		end

		::CONTINUE::
	end
end

function SWEP:WorldModelOffsetUpdate(ply)
	if not IsValid(ply) then
		self:SetRenderOrigin(nil)
		self:SetRenderAngles(nil)

		local WorldModelOffset = self:GetStatRawL("WorldModelOffset")

		if WorldModelOffset and WorldModelOffset.Scale then
			self:SetModelScale(WorldModelOffset.Scale, 0)
		end

		return
	end


	local WorldModelOffset = self:GetStatRawL("WorldModelOffset")

		-- THIS IS DANGEROUS
	if WorldModelOffset and WorldModelOffset.Pos and WorldModelOffset.Ang then
		-- TO DO ONLY CLIENTSIDE
		-- since this will break hitboxes!
		local handBone = ply:LookupBone("ValveBiped.Bip01_R_Hand")

		if handBone then
			local xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z
			local mat = ply:GetBoneMatrix(handBone)

			if mat then
				xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z = FrameFromMatrix(mat:Unpack())
			else
				local pos, ang = ply:GetBonePosition(handBone)
				xx, xy, xz, yx, yy, yz, zx, zy, zz = AxesFromAngle(ang:Unpack())
				x, y, z = pos:Unpack()
			end

			local opos, oang, oscale = WorldModelOffset.Pos, WorldModelOffset.Ang, WorldModelOffset.Scale

			xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z = PlaceInFrame(oang, opos.Forward, opos.Right, opos.Up, oang.Right, oang.Up, oang.Forward,
				xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z)

			drawPos:SetUnpacked(x, y, z)
			SetAngleFromAxes(drawAng, xx, xy, xz, yx, yy, yz, zx, zy, zz)
			self:SetRenderOrigin(drawPos)
			self:SetRenderAngles(drawAng)
			--if WorldModelOffset.Scale and ( !self2.MyModelScale or ( WorldModelOffset and self2.MyModelScale!=WorldModelOffset.Scale ) ) then
			self:SetModelScale(oscale or 1, 0)
			--end

			-- where the weapon is now, for marnal_world_aim.lua which turns it towards the aim
			return xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z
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

	if not isNonRoot and tabl.rel and tabl.rel ~= "" and not tabl.bonemerge then
		local v = basetabl[tabl.rel]
		if not v then return Vector(), Angle() end

		local boneName = tabl.bone

		if tabl.attachment and tabl.attachment ~= "" and v.curmodel:LookupAttachment(tabl.attachment) ~= 0 then
			pos, ang = self:GetBoneOrientation(basetabl, v, v.curmodel, tabl.attachment, isVM, true, true)

			if pos and ang then return pos, ang end
		elseif v.curmodel and ent ~= v.curmodel and (v.bonemerge or (boneName and boneName ~= "" and v.curmodel:LookupBone(boneName))) then
			pos, ang = self:GetBoneOrientation(basetabl, v, v.curmodel, boneName, isVM, false, true)

			if pos and ang then return pos, ang end
		else
			--As clavus states in his original code, don't make your elements named the same as a bone, because recursion.
			pos, ang = self:GetBoneOrientation(basetabl, v, ent, nil, isVM, false, true)

			if pos and ang then
				pos = OffsetInPlace(pos, ang, v.pos.x, v.pos.y, v.pos.z)

				ang:RotateAroundAxis(ang:Up(), v.angle.y)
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

	if ent.tfa_next_setup_bones ~= next_setup_bones then
		ent:InvalidateBoneCache()
		ent:SetupBones()
		ent.tfa_next_setup_bones = next_setup_bones
	end

	-- the zero placeholders are only built when the lookup fails (they were allocated and discarded every call)
	if isAttachment then
		-- mmmm yes tasty LuaVM memory
		-- GC screams in agony
		local get = ent:GetAttachment(bone)

		if get then
			pos, ang = get.Pos, get.Ang
		else
			pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
		end
	else

		local m = ent:GetBoneMatrix(bone)

		if m then
			pos, ang = m:GetTranslation(), m:GetAngles()
		else
			pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
		end
	end

	if isVM and self.ViewModelFlip then
		ang.r = -ang.r
	end

	return pos, ang
end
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

local STUDIOHDR_FLAGS_TRANSLUCENT_TWOPASS = 0x00000008

function SWEP:PrecacheElementModel(element, is_vm)
	element.curmodel = ClientsideModel(MarnalPackChemins.Model(element.model), RENDERGROUP_OTHER)
	element.curmodel.tfa_gun_parent = self
	element.curmodel.tfa_gun_clmodel = true

	if self.SWEPConstructionKit then
		TFA.RegisterClientsideModel(element.curmodel, self)
	end

	if not IsValid(element.curmodel) then
		element.curmodel = nil
		return
	end

	element.curmodel:SetPos(self:GetPos())
	element.curmodel:SetAngles(self:GetAngles())
	element.curmodel:SetParent(self)
	element.curmodel:SetOwner(self)
	element.curmodel:SetNoDraw(true)

	if element.material then
		element.curmodel:SetMaterial(MarnalPackChemins.Material(element.material or ""))
	end

	if element.skin then
		element.curmodel:SetSkin(element.skin)
	end

	local matrix = Matrix()
	matrix:Scale(element.size)

	element.curmodel:EnableMatrix("RenderMultiply", matrix)
	element.curmodelname = element.model
	element.view = is_vm == true

	local info = util.GetModelInfo(MarnalPackChemins.Model(element.model))
	if info and info.Flags and bit_band(info.Flags, STUDIOHDR_FLAGS_TRANSLUCENT_TWOPASS) != 0 then
		element.translucent = true
	end

	-- // make sure we create a unique name based on the selected options
end

do
	local tocheck = {"nocull", "additive", "vertexalpha", "vertexcolor", "ignorez"}

	function SWEP:PrecacheElementSprite(element, is_vm)
		if element.vmt then
			element.spritemat = Material(MarnalPackChemins.Material(element.sprite))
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
	if element.type == "Model" and element.model and (not IsValid(element.curmodel) or element.curmodelname ~= element.model) and element.model ~= "" then
		if IsValid(element.curmodel) then
			element.curmodel:Remove()
		end

		self:PrecacheElementModel(element, is_vm)
	elseif (element.type == "Sprite" and element.sprite and element.sprite ~= "" and (not element.spritemat or element.cursprite ~= element.sprite)) then
		self:PrecacheElementSprite(element, is_vm)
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
	if self.ChildrenScaled[bone] then
		return
	end
	self.ChildrenScaled[bone] = true
	local boneid = ent:LookupBone(bone)
	if not boneid then return end
	local curScale = (cumulativeScale or Vector(1,1,1)) * 1
	if self.ViewModelBoneMods[bone] then
		curScale = curScale * self.ViewModelBoneMods[bone].scale
	end
	local ch = ent:GetChildBones(boneid)
	if ch and #ch > 0 then
		for _, boneChild in ipairs(ch) do
			self:ScaleChildBoneMods(ent,ent:GetBoneName(boneChild),curScale)
		end
	end
	if self.ViewModelBoneMods[bone] then
		self.ViewModelBoneMods[bone].scale = curScale
	else
		self.ViewModelBoneMods_Children[bone] = {
			["pos"] = vector_origin,
			["angle"] = angle_zero,
			["scale"] = curScale * 1
		}
	end
end

local vmbm_old_count = 0

function SWEP:UpdateBonePositions(vm)
	local self2 = self:GetTable()
	local vmbm = self2.GetStatL(self, "ViewModelBoneMods")

	local vmbm_count = 0

	if vmbm then
		vmbm_count = table.Count(vmbm)
	end

	if vmbm_old_count ~= vmbm_count then
		self:ResetBonePositions()
	end

	vmbm_old_count = vmbm_count

	if vmbm then
		local stat = self:GetStatus()

		if not self2.BlowbackBoneMods then
			self2.BlowbackBoneMods = {}
			self2.BlowbackCurrent = 0
		end

		if not self2.HasSetMetaVMBM then
			for k,v in pairs(self2.ViewModelBoneMods) do
				if (k == "BaseClass") then goto CONTINUE end -- do not name your bones like this pls

				local scale = v.scale

				if scale and scale.x ~= 1 or scale.y ~= 1 or scale.z ~= 1 then
					self:ScaleChildBoneMods(vm, k)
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
		end

		local keys = getKeys(vmbm)
		appendTable(keys, getKeys(self2.GetStatL(self, "BlowbackBoneMods") or self2.BlowbackBoneMods))
		appendTable(keys, getKeys(self2.ViewModelBoneMods_Children))

		for _,k in pairs(keys) do
			if k == "wepEnt" then goto CONTINUE end

			local v = vmbm[k] or self2.GetStatL(self, "ViewModelBoneMods." .. k)
			if not v then goto CONTINUE end

			local vscale, vangle, vpos = v.scale, v.angle, v.pos

			local bone = vm:LookupBone(k)
			if not bone then goto CONTINUE end

			local b = self2.GetStatL(self, "BlowbackBoneMods." .. k)

			if b then
				vscale = Lerp(self2.BlowbackCurrent, vscale, vscale * b.scale)
				vangle = vangle + b.angle * self2.BlowbackCurrent
				vpos = vpos + b.pos * self2.BlowbackCurrent
			end

			if vm:GetManipulateBoneScale(bone) ~= vscale then
				vm:ManipulateBoneScale(bone, vscale)
			end

			if vm:GetManipulateBoneAngles(bone) ~= vangle then
				vm:ManipulateBoneAngles(bone, vangle)
			end

			if vm:GetManipulateBonePosition(bone) ~= vpos then
				vm:ManipulateBonePosition(bone, vpos)
			end

			::CONTINUE::
		end
	elseif self2.BlowbackBoneMods then
		for bonename, tbl in pairs(self2.BlowbackBoneMods) do
			local bone = vm:LookupBone(bonename)

			if bone and bone >= 0 then
				bpos = tbl.pos * self2.BlowbackCurrent
				bang = tbl.angle * self2.BlowbackCurrent
				vm:ManipulateBonePosition(bone, bpos)
				vm:ManipulateBoneAngles(bone, bang)
			end
		end
	end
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
		self:CallOnClient("ResetBonePositions", "")

		return
	end

	local vm = self.OwnerViewModel
	if not IsValid(vm) then return end
	if (not vm:GetBoneCount()) then return end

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
-- [model] = its bones. Compared with the entity on every call: a model still loading is replaced by another one meanwhile
local skeletons = {}

local function GetSkeleton(ent)
	local model, count, first = ent:GetModel() or "", ent:GetBoneCount(), ent:GetBoneName(0)
	local skeleton = skeletons[model]
	if skeleton and skeleton.count == count and skeleton.names[0] == first then return skeleton end

	skeleton = {count = count, names = {[0] = first}, parents = {}}

	for bone = 0, count - 1 do
		skeleton.names[bone], skeleton.parents[bone] = ent:GetBoneName(bone), ent:GetBoneParent(bone)
	end

	skeletons[model] = skeleton
	return skeleton
end

local modScale, modAngle, modPos = Vector(), Angle(), Vector()
local CHECK_EVERY = 8 -- draws

function SWEP:UpdateWMBonePositions()
	local self2 = self:GetTable()

	if not self2.WorldModelBoneMods then
		self2.WorldModelBoneMods = {}
	end

	-- the weapon's own changes, then those of its attachments, which come first field by field
	local own, extra = self2.GetStatTables(self, "WorldModelBoneMods", TFA.LatestDataVersion)

	if not own then
		own = self2.GetStatL(self, "WorldModelBoneMods", self2.WorldModelBoneMods)
	end

	if not next(own) and not (extra and next(extra)) then return end

	local skeleton = GetSkeleton(self)
	local names, parents = skeleton.names, skeleton.parents
	local applied = self2.WorldModelBonesApplied

	if not applied or applied.skeleton ~= skeleton then
		applied = {skeleton = skeleton, draws = 0}
		self2.WorldModelBonesApplied = applied
	end

	-- asking the entity what it has creates three objects per bone: only when something changes, and once every few draws
	applied.draws = applied.draws + 1

	local check = applied.draws >= CHECK_EVERY

	if check then
		applied.draws = 0
	end

	for bone = 0, skeleton.count - 1 do
		local a, b = own[names[bone]], extra and extra[names[bone]]
		if not a and not b then goto CONTINUE end

		local scale, angle, pos = b and b.scale or a and a.scale, b and b.angle or a and a.angle, b and b.pos or a and a.pos
		local sx, sy, sz, p, w, r, x, y, z = 1, 1, 1, 0, 0, 0, 0, 0, 0

		if scale then sx, sy, sz = scale:Unpack() end
		if angle then p, w, r = angle:Unpack() end
		if pos then x, y, z = pos:Unpack() end

		local cur = parents[bone]

		while cur and cur ~= -1 do
			local c, d = own[names[cur]], extra and extra[names[cur]]
			local parentScale = d and d.scale or c and c.scale

			if parentScale then
				local px, py, pz = parentScale:Unpack()
				sx, sy, sz = sx * px, sy * py, sz * pz
			end

			cur = parents[cur]
		end

		local last = applied[bone]

		if last and not check and last[1] == sx and last[2] == sy and last[3] == sz and last[4] == p and last[5] == w and last[6] == r
			and last[7] == x and last[8] == y and last[9] == z then goto CONTINUE end

		if not last then
			last = {}
			applied[bone] = last
		end

		last[1], last[2], last[3], last[4], last[5], last[6], last[7], last[8], last[9] = sx, sy, sz, p, w, r, x, y, z
		modScale:SetUnpacked(sx, sy, sz)
		modAngle:SetUnpacked(p, w, r)
		modPos:SetUnpacked(x, y, z)

		if self:GetManipulateBoneScale(bone) ~= modScale then
			self:ManipulateBoneScale(bone, modScale)
		end

		if self:GetManipulateBoneAngles(bone) ~= modAngle then
			self:ManipulateBoneAngles(bone, modAngle)
		end

		if self:GetManipulateBonePosition(bone) ~= modPos then
			self:ManipulateBonePosition(bone, modPos)
		end

		::CONTINUE::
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
		self:CallOnClient("ResetWMBonePositions", "")

		return
	end

	if not wm then
		wm = self
	end

	if not IsValid(wm) then return end

	self.WorldModelBonesApplied = nil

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

