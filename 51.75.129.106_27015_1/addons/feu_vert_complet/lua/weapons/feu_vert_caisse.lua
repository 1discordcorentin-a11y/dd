-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/feu_vert_caisse.lua
AddCSLuaFile()

SWEP.PrintName = "Caisse à outils"
SWEP.Author = "Feu Vert"
SWEP.Instructions = "Clic gauche maintenu sur un véhicule : réparer\nALT + clic droit aux portes arrière du Master : changer / ranger"
SWEP.Category = "Feu Vert"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 5
SWEP.SlotPos = 2

SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 60
SWEP.HoldType = "melee"
SWEP.DrawAmmo = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType( self.HoldType )
end

function SWEP:Reload() end
function SWEP:SecondaryAttack() end

if CLIENT then
    function SWEP:PrimaryAttack() end
    return
end

function SWEP:PrimaryAttack()
    local C = FeuVert.Config
    self:SetNextPrimaryFire( CurTime() + C.CadenceReparation )
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end

    local veh, tr = FeuVert.VehiculeVise( ply )
    if not veh then return end

    local res, info = FeuVert.CoupDeReparation( veh )
    if res == "repare" then
        FeuVert.Progression( ply, "Réparation", info )

        local t = CurTime()
        if ( self.FeuVertCoup or 0 ) < t then
            self.FeuVertCoup = t + 0.6
            self:SendWeaponAnim( ACT_VM_HITCENTER )
            ply:SetAnimation( PLAYER_ATTACK1 )
            ply:EmitSound( "physics/metal/metal_solid_impact_hard" .. math.random( 1, 5 ) .. ".wav", 65, math.random( 95, 110 ), 0.35 )
            local fx = EffectData()
            fx:SetOrigin( tr.HitPos + tr.HitNormal * 2 )
            fx:SetNormal( tr.HitNormal )
            fx:SetMagnitude( 1 )
            fx:SetScale( 1 )
            fx:SetRadius( 2 )
            util.Effect( "Sparks", fx, true, true )
        end
        if info >= 1 then
            ply:EmitSound( "buttons/lever6.wav", 65, 115, 0.5 )
            FeuVert.Notifier( ply, "Véhicule réparé.", "moteur" )
        end
    elseif res == "fini" then
        FeuVert.Refuser( ply, "Ce véhicule est déjà en état." )
    else
        FeuVert.Refuser( ply, info )
    end
end

