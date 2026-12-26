-- oink.industries
-- lua source: addons/gredwitch_base_fixed_3295886276/lua/entities/gb_rocket_hellcannon.lua
AddCSLuaFile()

DEFINE_BASECLASS( "base_rocket" )

local ExploSnds = {}
ExploSnds[1]                         =  "explosions/doi_generic_01.wav"
ExploSnds[2]                         =  "explosions/doi_generic_02.wav"
ExploSnds[3]                         =  "explosions/doi_generic_03.wav"
ExploSnds[4]                         =  "explosions/doi_generic_04.wav"

local CloseExploSnds = {}
CloseExploSnds[1]                         =  "explosions/doi_generic_01_close.wav"
CloseExploSnds[2]                         =  "explosions/doi_generic_02_close.wav"
CloseExploSnds[3]                         =  "explosions/doi_generic_03_close.wav"
CloseExploSnds[4]                         =  "explosions/doi_generic_04_close.wav"

local DistExploSnds = {}
DistExploSnds[1]                         =  "explosions/doi_generic_01_dist.wav"
DistExploSnds[2]                         =  "explosions/doi_generic_02_dist.wav"
DistExploSnds[3]                         =  "explosions/doi_generic_03_dist.wav"
DistExploSnds[4]                         =  "explosions/doi_generic_04_dist.wav"

local WaterExploSnds = {}
WaterExploSnds[1]                         =  "explosions/doi_generic_01_water.wav"
WaterExploSnds[2]                         =  "explosions/doi_generic_02_water.wav"
WaterExploSnds[3]                         =  "explosions/doi_generic_03_water.wav"
WaterExploSnds[4]                         =  "explosions/doi_generic_04_water.wav"

local CloseWaterExploSnds = {}
CloseWaterExploSnds[1]                         =  "explosions/doi_generic_02_closewater.wav"
CloseWaterExploSnds[2]                         =  "explosions/doi_generic_02_closewater.wav"
CloseWaterExploSnds[3]                         =  "explosions/doi_generic_03_closewater.wav"
CloseWaterExploSnds[4]                         =  "explosions/doi_generic_04_closewater.wav"

ENT.Spawnable		        =  true         
ENT.AdminSpawnable		    =  true 

ENT.PrintName		        =  "[ROCKETS]Hellcannon Rocket"
ENT.Author			        =  ""
ENT.Contact			        =  ""
ENT.Category                =  "Gredwitch's Stuff"

ENT.Model                	=  "models/squad_shelby/emplacements/hellcannon_projectile.mdl"
ENT.RocketTrail          	=  "rockettrail"
ENT.RocketBurnoutTrail   	=  "grenadetrail"
ENT.Effect               	=  "cloudmaker_ground"
ENT.EffectAir            	=  "cloudmaker_ground"
ENT.EffectWater          	=  "water_huge"
ENT.AngEffect			 	=   true

ENT.ExplosionSound          =  table.Random(CloseExploSnds)
ENT.FarExplosionSound		=  table.Random(ExploSnds)
ENT.DistExplosionSound		=  table.Random(DistExploSnds)
ENT.WaterExplosionSound		=  table.Random(CloseWaterExploSnds)
ENT.WaterFarExplosionSound	=  table.Random(WaterExploSnds)

ENT.RSound					=	0

ENT.StartSound              =  ""
ENT.ArmSound                =  ""            
ENT.ActivationSound         =  ""
ENT.EngineSound             =  ""
ENT.StartSoundFollow		=	true
ENT.ShouldIgnite            = 	true
ENT.ShouldExplodeOnImpact   = 	true
ENT.Flamable                = 	true

ENT.ExplosionDamage			=	500
ENT.ExplosionRadius			=	1500
ENT.Mass           			=	30
ENT.EnginePower    			=	45000
ENT.TNTEquivalent			=	10
ENT.FuelBurnoutTime			=	5
ENT.MaxVelocity				=	200
ENT.Caliber					=	150
ENT.Decal					=	"scorch_huge"
ENT.RotationalForce			=	0
ENT.PhysForce               =  1000

function ENT:SpawnFunction( ply, tr )
    if (!tr.Hit) then return end
	
    local ent = ents.Create(self.ClassName)
	ent:SetPhysicsAttacker(ply)
	ent.Owner = ply
    ent:SetPos(tr.HitPos + tr.HitNormal * 16) 
    ent:Spawn()
    ent:Activate()
	
    return ent
end

function ENT:AddOnExplode()
	local ent = ents.Create("base_hellcannon")
	local pos = self:GetPos()
	ent:SetPos(pos)
	ent:Spawn()
	ent:Activate()
	ent:SetVar("GBOWNER",self.GBOWNER)
end

function ENT:DoPreInit()
	self.ExplosionSound	= CloseExploSnds[math.random(#CloseExploSnds)]
	self.FarExplosionSound	= ExploSnds[math.random(#ExploSnds)]
	self.DistExplosionSound	= DistExploSnds[math.random(#DistExploSnds)]
	self.WaterExplosionSound	= CloseWaterExploSnds[math.random(#CloseWaterExploSnds)]
	self.WaterFarExplosionSound	= WaterExploSnds[math.random(#WaterExploSnds)]
end
