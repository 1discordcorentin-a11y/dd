-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_s75/shared.lua
ENT.Base = "lvs_base_wheeldrive_trailer"

ENT.PrintName = "[LVS] S-75"

ENT.Category = "Véhicules autres - Véhicules"

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

ENT.MDL = "models/marnal/vehicules/mrp/9415cfb2c98e302b49b22f9d.mdl"
ENT.AITEAM = 1

ENT.MaxHealth = 500

local ImpSnds = {}
ImpSnds[1] = "sw/bomb/impact_1.wav"
ImpSnds[2] = "sw/bomb/impact_2.wav"
ImpSnds[3] = "sw/bomb/impact_3.wav"

local WtrImpSnds = {}
WtrImpSnds[1] = "sw/bomb/impact_wtr_1.wav"
WtrImpSnds[2] = "sw/bomb/impact_wtr_2.wav"
WtrImpSnds[3] = "sw/bomb/impact_wtr_3.wav"

local DbrSnds = {}
DbrSnds[1] = "sw/bomb/debris_1.wav"
DbrSnds[2] = "sw/bomb/debris_2.wav"
DbrSnds[3] = "sw/bomb/debris_3.wav"
DbrSnds[4] = "sw/bomb/debris_4.wav"

local ExpSnds = {}
ExpSnds[1] = "sw/explosion/exp_med_cls_1.wav"
ExpSnds[2] = "sw/explosion/exp_med_cls_2.wav"
ExpSnds[3] = "sw/explosion/exp_med_cls_3.wav"
ExpSnds[4] = "sw/explosion/exp_med_cls_4.wav"
ExpSnds[5] = "sw/explosion/exp_med_cls_5.wav"
ExpSnds[6] = "sw/explosion/exp_med_cls_6.wav"
ExpSnds[7] = "sw/explosion/exp_med_cls_7.wav"
ExpSnds[8] = "sw/explosion/exp_med_cls_8.wav"

local FarExpSnds = {}
FarExpSnds[1] = "sw/explosion/exp_med_dst_1.wav"
FarExpSnds[2] = "sw/explosion/exp_med_dst_2.wav"
FarExpSnds[3] = "sw/explosion/exp_med_dst_3.wav"
FarExpSnds[4] = "sw/explosion/exp_med_dst_4.wav"
FarExpSnds[5] = "sw/explosion/exp_med_dst_5.wav"
FarExpSnds[6] = "sw/explosion/exp_med_dst_6.wav"
FarExpSnds[7] = "sw/explosion/exp_med_dst_7.wav"
FarExpSnds[8] = "sw/explosion/exp_med_dst_8.wav"

local DstExpSnds = {}
DstExpSnds[1] = "sw/explosion/exp_med_far_1.wav"
DstExpSnds[2] = "sw/explosion/exp_med_far_2.wav"
DstExpSnds[3] = "sw/explosion/exp_med_far_3.wav"
DstExpSnds[4] = "sw/explosion/exp_med_far_4.wav"
DstExpSnds[5] = "sw/explosion/exp_med_far_5.wav"
DstExpSnds[6] = "sw/explosion/exp_med_far_6.wav"
DstExpSnds[7] = "sw/explosion/exp_med_far_7.wav"
DstExpSnds[8] = "sw/explosion/exp_med_far_8.wav"

local WtrExpSnds = {}
WtrExpSnds[1] = "sw/explosion/exp_trp_1.wav"
WtrExpSnds[2] = "sw/explosion/exp_trp_2.wav"
WtrExpSnds[3] = "sw/explosion/exp_trp_3.wav"

function ENT:OnSetupDataTables()
end

function ENT:InitWeapons()
	local missile = {}
	missile.Icon = Material("lvs/weapons/missile.png")
	missile.Ammo = 10
	missile.Delay = 10
	missile.Attack = function(ent)
		local Radar = self:GetNWEntity("Radar")
		if not IsValid(Radar) or not MarnalAA or not MarnalAA.VehicleReady(Radar, Radar:GetClosestEnt()) then return end
		
		local ID = self:LookupAttachment( "muzzle" )
		local Attachment = self:GetAttachment( ID )
		if not Attachment then return end

		if not IsValid( self.SNDMis ) then return end
			
		local projectile = MarnalWS.Launch(self, ent, {
			kind = "missile",
			pos = Attachment.Pos,
			ang = Attachment.Ang,
			damage = 5000,
			radius = 500,
			speed = 6406,
			target = Radar:GetClosestEnt(),
			antiair = "mistral", radar = Radar,
		})
		if IsValid(projectile) == false then return end
		self.SNDMis:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
		Radar:SetNWEntity("Missile",projectile)
		self:SetBodygroup(1,1)
		self:SetNWBool("Loaded",false)
		MarnalWS.Delay(self, 10,function()
			if IsValid(self) then
				self:SetBodygroup(1,0)
				self:SetNWBool("Loaded",true)
				if not IsValid( self.SNDRld ) then return end
				self.SNDRld:PlayOnce( 100 + math.cos( CurTime() + self:EntIndex() * 1337 ) * 5 + math.Rand(-1,1), 1 )
			end
		end)
		ent:TakeAmmo(1)
	end
	missile.OnThink = function(ent)
		if self:GetAI() then
			self:SetAI(false)
		end
	end
	self:AddWeapon( missile )
end

