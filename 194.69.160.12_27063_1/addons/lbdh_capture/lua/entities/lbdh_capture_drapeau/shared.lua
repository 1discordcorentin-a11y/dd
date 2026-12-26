-- oink.industries
-- lua source: addons/lbdh_capture/lua/entities/lbdh_capture_drapeau/shared.lua
--[[ LBDH Capture - le drapeau d'un point de capture.

     Modèle du drapeau animé livré par Military Stuff 1 (anim_flag, étoffe qui
     flotte). Posé et retiré par le moteur (sv_moteur.lua) : ni physgun, ni
     outil, ni propriété, ni duplication. L'étoffe prend le motif du camp qui
     tient le point et descend le long du mât pendant une neutralisation. ]]

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Drapeau de point de capture"
ENT.Author = "LBDH"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.PhysgunDisabled = true
ENT.DisableDuplicator = true
ENT.DoNotDuplicate = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.Modele = "models/anim_flag_rework/anim_flag_rework.mdl"

--[[ Le modèle est livré avec un socle carré (47 x 47 unités, 9 de haut) fondu
     dans le même maillage que le mât : aucun bodygroup ne le retire. Les mâts
     des points sont souvent plantés sur des toits, où un socle n'a rien à faire :
     l'origine du modèle est enfoncée sous la surface (Enfoncement) et le client
     coupe tout ce qui est sous le haut du socle (HautSocle), de sorte que seul
     le mât sorte du sol ou du toit. Le pied du mât (la position du point)
     reste à la surface : voir ENT:Pied(). ]]
ENT.Enfoncement = 20
ENT.HautSocle = 9.5

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Camp")         -- 0 neutre, 1 Alliés, 2 Axe
    self:NetworkVar("Int", 1, "Attaquant")    -- camp qui prend ou neutralise
    self:NetworkVar("Float", 0, "Progress")   -- 0..100, même valeur que la zone
end

-- Position du pied du mât (celle du point), l'origine étant enfoncée.
function ENT:Pied()
    return self:GetPos() + self:GetUp() * self.Enfoncement
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end
function ENT:GravGunPickupAllowed() return false end
function ENT:PhysgunPickup() return false end

