-- oink.industries
-- lua source: addons/kvn_bucheron/lua/entities/fw_log_cart/shared.lua
local FW = ForestWorks

ENT.Type = "anim"
ENT.Base = "fw_base"
ENT.PrintName = FW.L("ent_cart")
ENT.Category = FW.L("category")
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.ModelKey = "LogCart"


function FW.ParseCargo(text)
	local list = {}

	for kind, skin in string.gmatch(text or "", "(%a)(%d+)") do
		list[#list + 1] = { kind = kind, species = FW.Config.SpeciesOrder[tonumber(skin) + 1] }
	end

	return list
end


function ENT:HandleAimed(ply)
	if not IsValid(ply) then return false end

	local start = ply:EyePos()
	local tr = util.TraceLine({ start = start, endpos = start + ply:GetAimVector() * 110, filter = ply })
	if tr.Entity ~= self then return false end

	local hit = self:WorldToLocal(tr.HitPos)

	return FW.CartPull.OnHandle({ hit.x, hit.y, hit.z })
end


function ENT:SetupFWData()
	self:NetworkVar("Entity", 1, "Pusher")
	self:NetworkVar("Bool", 0, "Locked")
	self:NetworkVar("Bool", 1, "Upgraded")
	self:NetworkVar("Int", 0, "LoadCount")
	self:NetworkVar("Int", 1, "LoadWeight")
	self:NetworkVar("Int", 2, "MaxCount")
	self:NetworkVar("Int", 3, "MaxWeight")

	self:NetworkVar("Vector", 0, "AddFrom")
	self:NetworkVar("Float", 0, "AddAt")
	self:NetworkVar("Int", 4, "AddCount")
	self:NetworkVar("String", 0, "Load")
end

