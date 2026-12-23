-- oink.industries
-- lua source: addons/zeros_growop2/lua/entities/zgo2_pump/shared.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

ENT.Type                    = "anim"
ENT.Base                    = "base_anim"
ENT.AutomaticFrameAdvance   = false
ENT.PrintName               = "Pump"
ENT.Author                  = "ZeroChain"
ENT.Category                = "Zeros GrowOP 2"
ENT.Spawnable               = true
ENT.AdminSpawnable          = false
ENT.Model                   = "models/zerochain/props_growop2/zgo2_pump.mdl"
ENT.RenderGroup             = RENDERGROUP_BOTH
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 1, "TurnedOn")
	self:NetworkVar("Int", 1, "Power")
	self:NetworkVar("Int", 2, "WaterTransferRate")
	if SERVER then
		self:SetTurnedOn(false)
		self:SetPower(0)
		self:SetWaterTransferRate(0)
	end
end

function ENT:CanProperty(ply)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 736221d25f202915ecf2e4abdfa1e20dbcb0eff7d9b39b8ca65b6db222851832

function ENT:CanTool(ply, tab, str)
    return ply:IsSuperAdmin()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392

function ENT:CanDrive(ply)
    return false
end

ENT.SwitchPos = Vector(15.8, 5.3, 8.8)
function ENT:OnSwitch(ply)
    local trace = ply:GetEyeTrace()
	//debugoverlay.Sphere(self:LocalToWorld(lsw_vec),1,0.1,Color( 0, 255, 0 ),true)
    if zclib.util.InDistance(self:LocalToWorld(self.SwitchPos), trace.HitPos, 6) then
        return true
    else
        return false
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

ENT.InputPos = Vector(7.6, -16, 5)
function ENT:OnConnect_Input(ply)
    local trace = ply:GetEyeTrace()
	//debugoverlay.Sphere(self:LocalToWorld(lsw_vec01),1,0.1,Color( 0, 255, 0 ),true)
    if zclib.util.InDistance(self:LocalToWorld(self.InputPos), trace.HitPos, 6) then
        return true
    else
        return false
    end
end

ENT.OutputPos = Vector(-9, 13.8, 20.3)
function ENT:OnConnect_Output(ply)
    local trace = ply:GetEyeTrace()
	//debugoverlay.Sphere(self:LocalToWorld(lsw_vec01),1,0.1,Color( 0, 255, 0 ),true)
    if zclib.util.InDistance(self:LocalToWorld(self.OutputPos), trace.HitPos, 6) then
        return true
    else
        return false
    end
end

/*
	How much power does this machine need
*/
function ENT:GetPowerNeed()
	return zgo2.config.Pump.PowerUsage
end

