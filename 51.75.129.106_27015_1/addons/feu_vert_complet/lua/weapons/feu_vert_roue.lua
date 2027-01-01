-- oink.industries
-- lua source: addons/feu_vert_complet/lua/weapons/feu_vert_roue.lua
AddCSLuaFile()

SWEP.PrintName = "Roue de secours"
SWEP.Author = "Feu Vert"
SWEP.Instructions = "Clic gauche maintenu sur une roue crevée : la changer\nALT + clic droit aux portes arrière du Master : changer / ranger"
SWEP.Category = "Feu Vert"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 5
SWEP.SlotPos = 3

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_vehicles/carparts_tire01a.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 60
SWEP.HoldType = "physgun"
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

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then return end

function SWEP:Holster()
    self.FeuVertRoue = nil
    return true
end

function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid( ply ) then return end
    local C = FeuVert.Config
    local t = CurTime()

    if not ply:KeyDown( IN_ATTACK ) then
        if self.FeuVertRoue then
            self.FeuVertRoue = nil
            ply:PrintMessage( HUD_PRINTCENTER, "" )
        end
        return
    end

    local veh, tr = FeuVert.VehiculeVise( ply )
    local enCours = self.FeuVertRoue

    if not enCours then
        if not veh then return end
        local roue = FeuVert.RoueCreveeProche( veh, tr.HitPos )
        if not roue then
            FeuVert.Refuser( ply, "Visez une roue crevée." )
            return
        end
        self.FeuVertRoue = { roue = roue, debut = t }
        ply:EmitSound( "physics/rubber/rubber_tire_impact_soft1.wav", 60, 100, 0.5 )
        return
    end

    local roue = enCours.roue
    if not IsValid( roue ) or not tr or tr.HitPos:Distance( roue:GetPos() ) > 110 then
        self.FeuVertRoue = nil
        ply:PrintMessage( HUD_PRINTCENTER, "" )
        return
    end

    local f = ( t - enCours.debut ) / C.TempsRoue
    if f < 1 then
        if ( self.FeuVertAffiche or 0 ) < t then
            self.FeuVertAffiche = t + 0.2
            FeuVert.Progression( ply, "Changement de roue", f )
        end
        return
    end

    self.FeuVertRoue = nil
    ply:PrintMessage( HUD_PRINTCENTER, "" )
    if FeuVert.ChangerRoue( roue ) then
        FeuVert.Notifier( ply, "Roue changée.", "outil" )
        if C.RoueConsommee then

            timer.Simple( 0, function()
                if IsValid( ply ) then FeuVert.RangerOutil( ply, true ) end
            end )
        end
    end
end

