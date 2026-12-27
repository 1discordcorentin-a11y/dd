-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_model_base.lua
-- Models of the escape tools (cutter, hammer, lockpick; user choice 2026-12-25), shared drawing code.
-- The models come from Workshop addons of other authors, downloaded from their own page (gameplay/sv_gameplay.lua).
-- A tool only sets fields, all optional:
--   ViewModel / WorldModel : a missing file is replaced by the HL2 crowbar (FallbackView / FallbackWorld), never ERROR
--   HandProp = { model, pos, ang, scale, view, world } : a model without usable hand bone, drawn in the right hand.
--     pos / ang are relative to the bone ValveBiped.Bip01_R_Hand (the tool head points towards -z of the hand).
--     view = true: first person, instead of the mesh of the view model (its hands and animations are kept)
--     world = true: third person. On the floor it is always the plain WorldModel.
-- To tune an offset: change the tool's file, save, then take the tool again.
AddCSLuaFile()

SWEP.PrintName = "Outil"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = false

SWEP.FallbackView = "models/weapons/c_crowbar.mdl"
SWEP.FallbackWorld = "models/weapons/w_crowbar.mdl"

local BASE = "weapon_jb_model_base"

-- Once every weapon is registered. The copies (_2, _3) inherit from the stored tables changed here.
hook.Add("Initialize", "JailBreak:ToolModels", function()
	for _, info in ipairs(weapons.GetList()) do
		local swep = weapons.GetStored(info.ClassName)
		if not swep or not weapons.IsBasedOn(info.ClassName, BASE) then continue end
		local base = weapons.GetStored(BASE)
		if swep.ViewModel and not file.Exists(swep.ViewModel, "GAME") then
			MsgN("[JailBreak] missing model ", swep.ViewModel, " (", info.ClassName, "), crowbar used")
			swep.ViewModel, swep.JBViewMissing = base.FallbackView, true
		end
		if swep.WorldModel and not file.Exists(swep.WorldModel, "GAME") then
			MsgN("[JailBreak] missing model ", swep.WorldModel, " (", info.ClassName, "), crowbar used")
			swep.WorldModel, swep.JBWorldMissing = base.FallbackWorld, true
		end
		if swep.HandProp and not file.Exists(swep.HandProp.model, "GAME") then swep.HandProp = false end
	end
end)

function SWEP:Holster()
	self:ClearToolModel()
	return true
end

function SWEP:OnRemove() self:ClearToolModel() end
function SWEP:OwnerChanged() self:ClearToolModel() end

if SERVER then
	function SWEP:ClearToolModel() end
	return
end

local HAND = "ValveBiped.Bip01_R_Hand"
CreateMaterial("jb_tool_invisible", "VertexLitGeneric", {
	["$basetexture"] = "color/white", ["$alpha"] = "0", ["$translucent"] = "1", ["$no_draw"] = "1",
})

-- Removes the prop and gives the view model its materials back
function SWEP:ClearToolModel()
	if IsValid(self.JBProp) then self.JBProp:Remove() end
	self.JBProp = nil
	if IsValid(self.JBHiddenVM) then self.JBHiddenVM:SetSubMaterial() end
	self.JBHiddenVM = nil
end

-- One prop per weapon, created when it is first drawn, used for both views
function SWEP:ToolProp()
	if IsValid(self.JBProp) then return self.JBProp end
	local ent = ClientsideModel(self.HandProp.model, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:SetModelScale(self.HandProp.scale or 1)
	self.JBProp = ent
	return ent
end

-- Draws the prop in the right hand of `holder` (view model or player), false when it cannot
function SWEP:DrawHandProp(holder)
	local bone = holder:LookupBone(HAND)
	local m = bone and holder:GetBoneMatrix(bone)
	local ent = m and self:ToolProp()
	if not ent then return false end
	local pos, ang = LocalToWorld(self.HandProp.pos, self.HandProp.ang, m:GetTranslation(), m:GetAngles())
	ent:SetPos(pos)
	ent:SetAngles(ang)
	ent:SetupBones()
	ent:DrawModel()
	return true
end

function SWEP:PreDrawViewModel(vm)
	-- The server has the model but this player does not (download refused)
	if self.JBViewMissing then
		if vm:GetModel() ~= self.ViewModel then vm:SetModel(self.ViewModel) end
		vm:SetSequence(math.max(vm:SelectWeightedSequence(ACT_VM_IDLE), 0))
	end
	-- Hidden for this draw only: the view model entity is shared by all the weapons
	if self.HandProp and self.HandProp.view and self:ToolProp() then
		self.JBHiddenVM = vm
		for i = 1, #vm:GetMaterials() do vm:SetSubMaterial(i - 1, "!jb_tool_invisible") end
	end
end

function SWEP:PostDrawViewModel(vm)
	if not IsValid(self.JBHiddenVM) then return end
	self.JBHiddenVM:SetSubMaterial()
	self.JBHiddenVM = nil
	self:DrawHandProp(vm)
end

function SWEP:DrawWorldModel(flags)
	if self.JBWorldMissing and self:GetModel() ~= self.WorldModel then self:SetModel(self.WorldModel) end
	local owner = self:GetOwner()
	if self.HandProp and self.HandProp.world and IsValid(owner) and self:DrawHandProp(owner) then return end
	self:DrawModel(flags)
end

