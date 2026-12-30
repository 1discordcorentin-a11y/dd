-- oink.industries
-- lua source: addons/ark_combat/lua/entities/ent_ark_aura_recharge.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Le porteur de l'aura de recharge du chakra.
--
-- POURQUOI UNE ENTITE A PART. Le serveur ne sait PAS arreter une particule par
-- son nom : `StopParticlesNamed` n'existe que cote client (absent de
-- server.dll, verifie le 14/10/2026). Posee sur le joueur, l'aura de recharge
-- ne pouvait donc s'eteindre que par `ply:StopParticles()`, qui eteint TOUTES
-- les particules du joueur chez tous les clients : le mode ermite, la Voie du
-- fer, les auras de clan... disparaissaient a chaque fin de recharge et ne
-- revenaient plus (report du 13/10/2026).
--
-- Posee sur ce porteur, l'aura s'eteint avec lui : on le retire, et rien
-- d'autre ne bouge sur le joueur. Le porteur est un enfant du joueur : il le
-- suit, et il est transmis avec lui (un client qui arrive pendant la recharge
-- voit l'aura, comme avant).

AddCSLuaFile()

ENT.Type        = "anim"
ENT.Base        = "base_anim"
ENT.PrintName   = "Aura de recharge"
ENT.Spawnable   = false
ENT.RenderGroup = RENDERGROUP_OTHER

function ENT:Initialize()
    if CLIENT then return end
    -- Un modele minuscule et invisible, comme les auras d'ermite : il faut un
    -- modele pour que l'entite soit transmise, rien a dessiner pour autant.
    self:SetModel("models/props_junk/PopCan01a.mdl")
    self:SetNoDraw(true)
    self:SetSolid(SOLID_NONE)
    self:SetMoveType(MOVETYPE_NONE)
    self:DrawShadow(false)
end

function ENT:Draw() end

if SERVER then
    -- FILET : un porteur dont le joueur est parti, ou qui ne charge plus, se
    -- retire seul. La fin de recharge le retire deja ; ce test couvre ce qui
    -- l'aurait rate (deconnexion, rechargement a chaud, chemin oublie).
    function ENT:Think()
        local p = self:GetParent()
        if not IsValid(p) or not p.Ark_ChakraCharging then
            self:Remove()
            return
        end
        self:NextThink(CurTime() + 0.5)
        return true
    end
end

