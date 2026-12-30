-- oink.industries
-- lua source: addons/ark_combat/lua/ark_menu/sh_combat_slots_medicaux.lua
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

--
-- LES DEUX SLOTS MÉDICAUX (12 octobre 2026).
--
-- Le personnel de l'hôpital reçoit la Radiographie et la Chirurgie, qui ne se
-- lancent que depuis un slot de combat. Elles mangeaient deux des douze slots
-- de combat. Elles ont maintenant les leurs, à côté de la barre :
--
--   · slots 13 et 14, touches 7 et 8 par défaut, quelle que soit la barre
--     active ;
--   · un slot médical ne prend QU'UNE technique médicale, et une technique
--     médicale ne va QUE dans un slot médical. Aucune technique de combat n'y
--     entre ; aucune technique médicale ne reprend un slot de combat ;
--   · une technique est médicale quand sa fiche porte `slot_medical = 1` ou
--     `2` (sa place par défaut). C'est une donnée de configuration, pas une
--     liste écrite ici.
--
-- Fichier partagé : le serveur refuse, le client n'essaie pas. Le serveur
-- reste seul juge (ecriture de barre, slot vu au lancer, chargement).

ARK_SLOTS_MEDICAUX = ARK_SLOTS_MEDICAUX or {}
local M = ARK_SLOTS_MEDICAUX

M.PREMIER, M.DERNIER = 13, 14
M.MAX = 14    -- dernier slot de toute la barre : 6 + 6 + 2 (tient sur 4 bits)

function M.EstSlot(slot)
    return slot == 13 or slot == 14
end

--- Place par défaut (1 ou 2) d'une technique médicale, nil sinon. Lue dans
--- SUB_JUTSU_TREE à l'appel : ark_medical se charge après ark_combat.
function M.Rang(key)
    if not isstring(key) or not SUB_JUTSU_TREE then return nil end
    local d = SUB_JUTSU_TREE[key]
    local r = istable(d) and tonumber(d.slot_medical) or nil
    if r == 1 or r == 2 then return r end
    return nil
end

function M.EstTechnique(key)
    return M.Rang(key) ~= nil
end

--- LA règle, des deux côtés : une technique médicale dans un slot médical, une
--- technique de combat dans un slot de combat. Un slot vide est toujours bon.
function M.Accepte(slot, key)
    if key == nil then return true end
    return M.EstSlot(slot) == M.EstTechnique(key)
end

--- Techniques médicales, dans l'ordre de leur place par défaut.
local liste
function M.Techniques()
    if liste and #liste > 0 then return liste end
    liste = {}
    for key in pairs(SUB_JUTSU_TREE or {}) do
        if M.Rang(key) then liste[#liste + 1] = key end
    end
    table.sort(liste, function(a, b)
        local ra, rb = M.Rang(a), M.Rang(b)
        if ra ~= rb then return ra < rb end
        return a < b
    end)
    return liste
end

if CLIENT then
    --- Faut-il montrer les slots médicaux ? À qui en a une technique apprise,
    --- ou une posée (le temps que la liste des techniques arrive).
    function M.Visible()
        local eq = ARK_COMBAT and ARK_COMBAT.EquippedJutsus
        if eq and (eq[13] or eq[14]) then return true end
        local appris = ARK_COMBAT and ARK_COMBAT.LearnedJutsus
        if not appris then return false end
        local t = M.Techniques()
        for i = 1, #t do
            if (tonumber(appris[t[i]]) or 0) > 0 then return true end
        end
        return false
    end
end

