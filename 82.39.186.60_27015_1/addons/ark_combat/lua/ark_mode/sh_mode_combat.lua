-- oink.industries
-- lua source: addons/ark_combat/lua/ark_mode/sh_mode_combat.lua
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

ARK_COMBAT = ARK_COMBAT or {}

_G.ARK_COMBAT_MODE_ACTIVE = false

-- FORMES DE VOL OU L'ON RECHARGE SON CHAKRA SANS MODE COMBAT.
--
-- Certaines montures et formes de vol ferment le mode combat (ce sont des
-- transformations) : sans exception, R n'y rechargeait plus rien. La liste est
-- ici, partagee, pour que le client envoie la demande dans exactement les cas
-- que le serveur accepte, et pas un de plus. Le serveur garde le dernier mot :
-- il relit ces drapeaux et toutes ses autres conditions (contrecoup du
-- Byakugo, blocage de chakra, course chakra...) a chaque tour de recharge.
ARK_COMBAT.VOLS_RECHARGE = {
    "Ark_IsFlyingSakin",    -- nuage Sakin
    "Ark_Bakuton_OnBird",   -- oiseau Bakuton
    "MugenFlightActive",    -- ailes de Buken (clan Mugen), decision du 04/12/2026
}

function ARK_COMBAT.EnVolRecharge(ply)
    if not IsValid(ply) then return false end
    for _, flag in ipairs(ARK_COMBAT.VOLS_RECHARGE) do
        if ply:GetNWBool(flag, false) then return true end
    end
    return false
end

