-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_palette.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

AddCSLuaFile()
DEFINE_BASECLASS("zgo2_item_base")
ENT.Type                    = "anim"
ENT.Base                    = "zgo2_item_base"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Palette"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_palette.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

function ENT:CanDrive(ply)
    return false
end

if SERVER then
	function ENT:Initialize()
		zgo2.Palette.Initialize(self)
	end

	function ENT:OnRemove()
		zgo2.Palette.OnRemove(self)
	end

	function ENT:AcceptInput(inputName, activator, caller, data)
		if inputName == "Use" and IsValid(activator) and activator:IsPlayer() and activator:Alive() then
			zgo2.Palette.OnUse(self, activator)
		end
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

	function ENT:StartTouch(other)
		zgo2.Palette.OnStartTouch(self, other)
	end

	function ENT:UpdateTransmitState()
		return TRANSMIT_ALWAYS
	end
else
	function ENT:Initialize()
		zgo2.Palette.Initialize(self)
	end

	function ENT:Draw()
		self:DrawModel()
	end

	function ENT:OnRemove()
		zgo2.Palette.OnRemove(self)
	end

	function ENT:Think()
		zgo2.Palette.Think(self)
	end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

