-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_weedblock.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

AddCSLuaFile()
DEFINE_BASECLASS("zgo2_item_base")
ENT.Type                    = "anim"
ENT.Base                    = "zgo2_item_base"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "WeedBlock"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_weedblock.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH

function ENT:CanProperty(ply)
	return ply:IsSuperAdmin()
end

function ENT:CanTool(ply, tab, str)
	return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

function ENT:CanDrive(ply)
	return false
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "WeedID")
	self:NetworkVar("Int", 1, "Progress")

	if SERVER then
		self:SetWeedID(1)
		self:SetProgress(0)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

if SERVER then
	function ENT:PostInitialize()
		zgo2.Weedblock.Initialize(self)
	end

	function ENT:AcceptInput(inputName, activator, caller, data)
		if inputName == "Use" and IsValid(activator) and activator:IsPlayer() and activator:Alive() then
			zgo2.Weedblock.OnUse(self, ply)
		end
	end
end

if CLIENT then
	function ENT:Initialize()
		zgo2.Weedblock.Initialize(self)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

	function ENT:Think()
		zgo2.Weedblock.Think(self)
	end

	function ENT:Draw()
		self:DrawModel()
		zgo2.Weedblock.Draw(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

