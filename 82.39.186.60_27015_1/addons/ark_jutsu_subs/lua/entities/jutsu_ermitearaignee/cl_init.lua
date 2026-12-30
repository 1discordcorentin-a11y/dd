-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_ermitearaignee/cl_init.lua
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

include("shared.lua")

-- L'AURA TIENT SA PROPRE PARTICULE (16 octobre 2026). Elle l'attachait au
-- joueur une fois pour toutes : le premier StopParticles() d'une autre
-- technique sur ce joueur (Scalpel de chakra...) l'effacait pour de bon, mode
-- toujours actif ; et sa propre disparition effacait TOUS les effets du joueur.
-- Elle garde sa poignee, la rallume si on la lui a eteinte, et n'eteint qu'elle.
local FX = "arkaia_fuma_foot_boost_add_2_2"

-- PORTEUR CACHE, AURA CACHEE (30/11/2026, report #51). La particule est accrochee au JOUEUR : le SetNoDraw et la
-- coupure de transmission de l'Invisibilite Ninja ne l'atteignent pas, et le controle ci-dessous la rallumait.
-- Chez tout autre que le porteur : pas d'aura tant qu'il est invisible (ARK_IsPlayerInvisible) ou hors
-- transmission ; elle revient au premier controle ou il est de nouveau la.
local function Cache(owner)
    return owner ~= LocalPlayer() and (owner:IsDormant() or (ARK_IsPlayerInvisible ~= nil and ARK_IsPlayerInvisible(owner)))
end

function ENT:Allumer()
    local owner = self:GetOwner()
    if not IsValid(owner) or Cache(owner) then return end
    self.Fx = CreateParticleSystem(owner, FX, PATTACH_ABSORIGIN_FOLLOW, 0)
    owner.ArkAuraErmite = self
end

function ENT:Eteindre()
    local fx = self.Fx
    if fx and fx:IsValid() then fx:StopEmissionAndDestroyImmediately() end
    self.Fx = nil
end

function ENT:Initialize()
    self:Allumer()
end

function ENT:Think()
    local now = CurTime()
    if now < (self.ProchainControle or 0) then return end
    self.ProchainControle = now + 0.5
    local owner = self:GetOwner()
    if IsValid(owner) and Cache(owner) then self:Eteindre() return end
    local fx = self.Fx
    if not (fx and fx:IsValid() and not fx:IsFinished()) then self:Allumer() end
end

-- le porteur sort de la transmission : l'aura s'eteint tout de suite, meme si cette entite ne pense plus
hook.Add("NotifyShouldTransmit", "ArkAuraErmite_Transmis", function(ent, transmis)
    if transmis then return end
    local a = ent.ArkAuraErmite
    if a and IsValid(a) and a.Eteindre then a:Eteindre() end
end)

function ENT:OnRemove()
    local fx = self.Fx
    if fx and fx:IsValid() then fx:StopEmission(false, true) end
    self.Fx = nil
end

function ENT:Draw()
end

