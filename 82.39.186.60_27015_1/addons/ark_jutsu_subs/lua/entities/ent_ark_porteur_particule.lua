-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_porteur_particule.lua
-- Porteur de particule : une entite enfant, invisible, qui porte UNE aura posee sur un joueur (ou une autre entite).
--
-- POURQUOI. Le serveur ne sait pas arreter une particule par son nom : `StopParticlesNamed` n'existe que cote client
-- (absent de bin/win64/server.dll, verifie le 19/12/2026). Posee sur le joueur, une aura ne s'eteignait donc que par
-- `ply:StopParticles()`, qui eteint TOUTES ses particules chez tous les clients (auras de clan, mode ermite, Voie du
-- fer...), ou jamais, quand l'arret passait par un `if ply.StopParticlesNamed then`, toujours faux au serveur.
-- Posee sur ce porteur, l'aura s'eteint avec lui : on le retire, rien d'autre ne bouge. Meme modele que
-- ent_ark_aura_recharge (ark_combat), en jeu depuis octobre. Pose et retrait : ARK_PorteurParticule / ARK_PorteurRetirer
-- (ark_jutsu_subs/lua/autorun/server/sv_porteur_particule.lua).

AddCSLuaFile()

ENT.Type        = "anim"
ENT.Base        = "base_anim"
ENT.PrintName   = "Porteur de particule"
ENT.Spawnable   = false
ENT.RenderGroup = RENDERGROUP_OTHER

function ENT:Initialize()
    if CLIENT then return end
    -- Un modele minuscule : il faut un modele pour que l'entite soit transmise. Rien n'est dessine (Draw vide).
    -- PAS de SetNoDraw(true) : dans Source, une entite EF_NODRAW sans enfant n'est pas transmise aux clients, et la
    -- particule posee sur elle ne s'afficherait pas.
    self:SetModel("models/props_junk/PopCan01a.mdl")
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:DrawShadow(false)
end

function ENT:Draw() end

if SERVER then
    function ENT:UpdateTransmitState() return TRANSMIT_PVS end

    -- FILET : un porteur se retire seul quand son entite est partie (deconnexion) ou quand sa garde dit que la
    -- technique est finie, quel que soit le chemin de fin (nettoyage general, greffe, anesthesie, equilibreur...).
    function ENT:Think()
        local p = self:GetParent()
        if not IsValid(p) or (self.ArkGarde and not self.ArkGarde(p)) then
            self:Remove()
            return
        end
        self:NextThink(CurTime() + 0.25)
        return true
    end
end

