-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_epee_foudre_aura.lua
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

if SERVER then return end

net.Receive("ARK_EpeeFoudreAura", function()
    local ply    = net.ReadEntity()
    local active = net.ReadBool()
    if not IsValid(ply) then return end

    if ply.ARK_EpeeFoudre_Aura and ply.ARK_EpeeFoudre_Aura:IsValid() then
        ply.ARK_EpeeFoudre_Aura:StopEmission()
        ply.ARK_EpeeFoudre_Aura = nil
    end
    if ply.ARK_EpeeFoudre_Trail and ply.ARK_EpeeFoudre_Trail:IsValid() then
        ply.ARK_EpeeFoudre_Trail:StopEmission()
        ply.ARK_EpeeFoudre_Trail = nil
    end

    if active then
        ply.ARK_EpeeFoudre_Aura  = CreateParticleSystem(ply, "arkaia_aura",   PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
        ply.ARK_EpeeFoudre_Trail = CreateParticleSystem(ply, "arkaia_trail_1", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 50))
    end
end)

