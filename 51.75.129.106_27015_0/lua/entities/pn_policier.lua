-- oink.industries
-- lua source: lua/entities/pn_policier.lua
-- Policier debout, à faire apparaître depuis le menu Q > Entités > Police Nationale.
-- Clic droit dessus avec C maintenu > Bodygroups : haut, pantalon, grade, écusson, chapeau, gilet, visage.
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Policier - Polo manches longues"
ENT.Category = "Police Nationale"
ENT.Author = "Tenue : Bastien Carter (USSF)"
ENT.Spawnable = true
ENT.IconOverride = "entities/pn_policier.png"
ENT.AutomaticFrameAdvance = true

local MODELE = "models/pn_tenues/pn_polo_long.mdl"
local MINS, MAXS = Vector( -13, -13, 0 ), Vector( 13, 13, 72 )

function ENT:SpawnFunction( ply, tr, classe )
    if not tr.Hit then return end

    local ent = ents.Create( classe )
    ent:SetPos( tr.HitPos )
    ent:SetAngles( Angle( 0, ply:EyeAngles().y + 180, 0 ) )
    ent:Spawn()
    ent:Activate()

    return ent
end

function ENT:Initialize()
    if CLIENT then return end

    self:SetModel( MODELE )
    self:PhysicsInitBox( MINS, MAXS )
    self:SetMoveType( MOVETYPE_VPHYSICS )
    self:SetSolid( SOLID_VPHYSICS )
    self:SetCollisionBounds( MINS, MAXS )
    PNTenues.Appliquer( self, {} )
    self:ResetSequence( "idle_all_01" )

    -- figé debout ; le Physgun permet de le déplacer
    local phys = self:GetPhysicsObject()
    if IsValid( phys ) then
        phys:SetMass( 80 )
        phys:EnableMotion( false )
    end
end

-- posé au Physgun : les semelles reviennent sur le sol, même s'il a été lâché un peu trop bas ou trop haut
local AU_DESSUS, EN_DESSOUS = 30, 20

function ENT:PoserAuSol()
    local pos = self:GetPos()
    local tr = util.TraceLine( {
        start = pos + Vector( 0, 0, AU_DESSUS ),
        endpos = pos - Vector( 0, 0, EN_DESSOUS ),
        filter = self,
        mask = MASK_SOLID,
    } )
    if not tr.Hit or tr.StartSolid then return end

    self:SetPos( tr.HitPos )
    self:SetAngles( Angle( 0, self:GetAngles().y, 0 ) )
    local phys = self:GetPhysicsObject()
    if IsValid( phys ) then phys:EnableMotion( false ) end
end

if SERVER then
    hook.Add( "PhysgunDrop", "PnPolicierPoser", function( _, ent )
        if not ent.PoserAuSol then return end
        timer.Simple( 0, function()
            if IsValid( ent ) then ent:PoserAuSol() end
        end )
    end )
end

function ENT:ChangerVisage( modele )
    self:SetModel( modele )
    self:ResetSequence( "idle_all_01" )
end

function ENT:Think()
    if CLIENT then return end
    self:NextThink( CurTime() )
    return true
end

