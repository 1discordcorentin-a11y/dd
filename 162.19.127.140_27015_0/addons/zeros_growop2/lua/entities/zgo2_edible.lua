-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_edible.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

AddCSLuaFile()
DEFINE_BASECLASS("zgo2_item_base")
ENT.Type                    = "anim"
ENT.Base                    = "zgo2_item_base"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Edible"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = false
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_food_muffin.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end

function ENT:CanDrive(ply)
    return false
end

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "WeedID")
	self:NetworkVar("Int", 1, "WeedAmount")
	self:NetworkVar("Int", 2, "WeedTHC")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

	self:NetworkVar("Int", 3, "EdibleID")
	if SERVER then
		self:SetWeedID(0)
		self:SetWeedAmount(0)
		self:SetWeedTHC(0)

		self:SetEdibleID(0)
	end
end

if SERVER then
	function ENT:PostInitialize()
		zgo2.Edible.Initialize(self)
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

	function ENT:AcceptInput(inputName, activator, caller, data)
		if inputName == "Use" and IsValid(activator) and activator:IsPlayer() and activator:Alive() then
			zgo2.Edible.USE(self,activator)
		end
	end
end

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

if CLIENT then
	function ENT:Initialize()
		zgo2.Edible.Initialize(self)
	end

	function ENT:Think()
		zgo2.Edible.Think(self)
	end

	function ENT:Draw()
		zgo2.Edible.Draw(self)
	end
end

