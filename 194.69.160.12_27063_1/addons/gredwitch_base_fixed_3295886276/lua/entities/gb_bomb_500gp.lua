-- oink.industries
-- lua source: addons/gredwitch_base_fixed_3295886276/lua/entities/gb_bomb_500gp.lua
AddCSLuaFile()

DEFINE_BASECLASS( "base_bomb" )

ENT.Spawnable		            	 =  true         
ENT.AdminSpawnable		             =  true 

ENT.PrintName		                 =  "[BOMBS]GP 500Lb"
ENT.Author			                 =  "Gredwitch"
ENT.Contact		                     =  "contact.gredwitch@gmail.com"
ENT.Category                         =  "Gredwitch's Stuff"

-- LBDH 10/10 : models/damik/ n'est livre par AUCUN pack de la collection. Il
-- n'existait que dans l'ancien « TFA LBDH », jamais republie, et l'allegement du
-- 11/09 l'a perdu : la bombe sortait en panneau ERROR sous le P-51.
--
-- On ne remplace pas un chemin absent par un autre chemin suppose present (le
-- pack Gredwitch fait 753 Mo sur le serveur, impossible a verifier d'ici) : on
-- prend le PREMIER modele reellement livre chez le joueur. file.Exists et pas
-- util.IsValidModel, qui ment chez le client (cf gmod-pieges-client-sons-modeles).
local function PremierLivre(...)
	local replis = {...}

	for _, chemin in ipairs(replis) do
		if file.Exists(chemin, "GAME") then return chemin end
	end

	return replis[#replis]
end

ENT.Model                            =  PremierLivre(
	"models/damik/500lb.mdl",
	"models/gredwitch/bombs/1000lbgp.mdl",
	"models/gbombs/250lbgp.mdl",
	"models/gredwitch/bombs/sc250.mdl"
)
ENT.Effect                           =  "doi_stuka_explosion"
ENT.EffectAir                        =  "doi_stuka_explosion"
ENT.EffectWater                      =  "ins_water_explosion"
ENT.AngEffect						 =	true
ENT.ArmSound                         =  "npc/roller/mine/rmine_blip3.wav"            
ENT.ActivationSound                  =  "buttons/button14.wav"

ENT.ExplosionSound                   =  "explosions/doi_stuka_close.wav"
ENT.FarExplosionSound				 =  "explosions/doi_stuka_far.wav"
ENT.DistExplosionSound				 =  "explosions/doi_stuka_dist.wav"

ENT.WaterExplosionSound              =  "explosions/doi_stuka_closewater.wav"
ENT.WaterFarExplosionSound			 =  "explosions/doi_stuka_farwater.wav"
ENT.RSound							 =	0

ENT.ShouldUnweld                     =  true
ENT.ShouldIgnite                     =  false
ENT.ShouldExplodeOnImpact            =  true
ENT.Flamable                         =  true
ENT.UseRandomSounds                  =  false
ENT.UseRandomModels                  =  false
ENT.Timed                            =  false

ENT.ExplosionDamage                  =  16000
ENT.PhysForce                        =  500
ENT.ExplosionRadius                  =  1500
ENT.SpecialRadius                    =  1500
ENT.MaxIgnitionTime                  =  0 
ENT.Life                             =  50
ENT.MaxDelay                         =  0                                 
ENT.TraceLength                      =  1000
ENT.ImpactSpeed                      =  200
ENT.Mass                             =  500
ENT.ArmDelay                         =  0.1   
ENT.Timer                            =  0
ENT.RSound							 =  0
ENT.Shocktime                        =  0
ENT.Decal							 =	"scorch_big"
ENT.GBOWNER                          =  nil    


function ENT:SpawnFunction( ply, tr )
     if ( !tr.Hit ) then return end
     self.GBOWNER = ply
     local ent = ents.Create( self.ClassName )
     ent:SetPhysicsAttacker(ply)
     ent:SetPos( tr.HitPos + tr.HitNormal * 16 ) 
	 ent:SetAngles(Angle(0,90,0))
     ent:Spawn()
     ent:Activate()

     return ent
end

