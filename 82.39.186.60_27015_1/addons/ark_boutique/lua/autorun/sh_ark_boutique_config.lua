-- oink.industries
-- lua source: addons/ark_boutique/lua/autorun/sh_ark_boutique_config.lua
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

ArkBoutique = ArkBoutique or {}
ArkBoutique.Config = ArkBoutique.Config or {}

ArkBoutique.Config.CreatorCodes = {
    ["slayn"] = true,
    ["aizen"] = true,
    ["nouvellean"] = true,
}

-- Les avantages QUOTIDIENS du palier (sh_vip_config.lua, ARK_VIP_AVANTAGES),
-- gemmes versees apres une heure de jeu dans la journee ;
-- l'ancien « + 500 Gemmes offertes » n'etait verse que par les commandes
-- console, jamais par un achat sur le site. Detail complet sur la boutique web.
ArkBoutique.Config.VIPItems = {
    { name = "VIP 1",   price = "19.99 €", sub = "2 rerolls + 150 gemmes/jour", link = "https://arkaia-community.com/#gemmes" },
    { name = "VIP 2",   price = "39.99 €", sub = "4 rerolls + 350 gemmes/jour", link = "https://arkaia-community.com/#gemmes" },
    { name = "VIP 3",   price = "69.99 €", sub = "6 rerolls + 650 gemmes/jour", link = "https://arkaia-community.com/#gemmes" },
}

function ArkBoutique.IsCreatorCodeValid(code)
    if not code or code == "" then return false end
    local cleanCode = string.lower(string.Trim(code))
    return ArkBoutique.Config.CreatorCodes[cleanCode] == true
end

