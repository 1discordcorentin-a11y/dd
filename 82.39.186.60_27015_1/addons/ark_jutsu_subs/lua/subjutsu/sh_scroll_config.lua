-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/sh_scroll_config.lua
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

ARK_SCROLL_CFG = {
    COOLDOWN_DURATION = 7200,
    COMBO_MIN_LENGTH  = 4,
    COMBO_MAX_LENGTH  = 6,
}

ARK_MUDRAS = {
    "buffle", "cheval", "chevre", "chien", "cochon", "coq",
    "dragon", "lievre", "rat", "serpent", "singe", "tigre"
}

ARK_MUDRA_INDEX = {}
for i, name in ipairs(ARK_MUDRAS) do
    ARK_MUDRA_INDEX[name] = i
end

ARK_SCROLL_MODELS = {
    "models/arkaia/slayn/701/give_lda/scrolls/secret scroll/secret scroll.mdl",
    "models/arkaia/slayn/687/scrolls/heaven scroll/heaven scroll.mdl",
    "models/arkaia/slayn/687/scrolls/earth scroll/earth scroll.mdl",
    "models/arkaia/slayn/15/naruto_accessories/heaven scroll.mdl",
    "models/arkaia/slayn/15/naruto_accessories/earth scroll.mdl",
    "models/arkaia/slayn/687/scrolls/naruto's scroll/naruto's scroll 1/naruto's scroll 1.mdl",
    "models/arkaia/slayn/687/scrolls/naruto's scroll/naruto's scroll 2/naruto's scroll 2.mdl",
    "models/arkaia/slayn/687/scrolls/naruto's scroll/naruto's scroll 3/naruto's scroll 3.mdl",
}

-- ── Protection des rouleaux (objets INSUPPRIMABLES) ────────────────────────
-- Un rouleau `ark_scroll_<jutsu_key>` est un objet UNIQUE et non reproductible :
-- il porte l'accès à une technique. Il ne doit JAMAIS pouvoir être détruit, jeté
-- au sol, vendu à l'HDV ou mis aux enchères PAR LE JOUEUR.
--
-- Restent autorisés (ce sont d'autres chemins de code, jamais les net joueur) :
--   • staff : visualiseur d'inventaire (ARK_InvView_DeleteItem / ARK_InvView_GiveItem)
--   • pont hub : `remove_scroll`, `give_scroll`, `transfer_scroll` (ark_hub_bridge)
--   • RPK : dépôt automatique au coffre du village (ark_rpk_scrolls)
--   • coffres : dépôt / retrait / tri (déplacement, pas destruction)
--
-- Shared : le serveur BLOQUE, le client MASQUE les options correspondantes.
function ARK_IsScrollItem(itemID)
    if not isstring(itemID) or itemID == "" then return false end

    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    if cfg then return cfg.scroll == true end

    -- Config pas encore générée (ordre de chargement) : repli sur le préfixe.
    return string.match(itemID, "^ark_scroll_[a-zA-Z0-9_]+$") ~= nil
end

ARK_SCROLL_LOCK_MSG = "🔒 Un rouleau de technique ne peut être ni jeté, ni détruit, ni vendu. Il se transmet en main propre (coffre / staff)."

local function ScrollModelForKey(key)
    local hash = 0
    for i = 1, #key do
        hash = (hash * 31 + string.byte(key, i)) % 2147483647
    end
    return ARK_SCROLL_MODELS[(hash % #ARK_SCROLL_MODELS) + 1]
end

-- ── Rouleaux de techniques passees dans un ARBRE DE CLAN ─────────────────────
-- Un sub-jutsu qui rejoint un arbre de clan quitte SUB_JUTSU_TREE : son rouleau
-- n'etait plus genere, et celui qui dormait dans un sac ou un coffre devenait un
-- objet inconnu, qui ne s'ouvrait plus sans rien dire. On garde donc l'objet, sous
-- la meme cle, pour qu'il reste lisible ; a l'ouverture, le serveur le refuse avec
-- un message (sv_scroll_logic.lua). Ni le staff ni le hub n'en redonnent : leurs
-- remises exigent une entree de SUB_JUTSU_TREE.
ARK_SCROLL_VERS_CLAN = ARK_SCROLL_VERS_CLAN or {}
-- 13/11/2026 : Invocation : Megalodons rejoint l'arbre du clan Hoshigaki.
ARK_SCROLL_VERS_CLAN["sub_hoshigaki_requin_bleu"] = { clan = "Hoshigaki", name = "Invocation : Mégalodons" }

local function GenerateScrollItems()
    if not SUB_JUTSU_TREE then return end
    if not ArkItemConfig then return end

    for key, ancien in pairs(ARK_SCROLL_VERS_CLAN) do
        local itemID = "ark_scroll_" .. key
        if not SUB_JUTSU_TREE[key] and not ArkItemConfig[itemID] then
            ArkItemConfig[itemID] = {
                name         = "Rouleau - " .. ancien.name,
                description  = "Un ancien parchemin. Cette technique ne s'apprend plus au rouleau : elle fait partie de l'arbre du clan "
                    .. ancien.clan .. " (F4, onglet Clan).",
                weight       = 0.5,
                rarity       = "legendaire",
                equipable    = false,
                stackable    = false,
                consommable  = false,
                scroll       = true,
                scroll_jutsu = key,
                no_drop      = true,
                no_destroy   = true,
                no_sell      = true,
                model        = ScrollModelForKey(key),
                price        = 0,
            }
        end
    end

    for key, data in pairs(SUB_JUTSU_TREE) do
        -- `force_scroll` : cachee de l'arbre mais obtenable par parchemin (demande du
        -- 01/08). Seule la base des combinaisons le lisait ; sans lui ici, le rouleau
        -- de l'Oeil du Cyclone, de la Prison de Roche et du Meteore n'existait jamais.
        if (not data.hidden or data.force_scroll) and not data.no_scroll then
        local itemID = "ark_scroll_" .. key
        if not ArkItemConfig[itemID] then
            ArkItemConfig[itemID] = {
                name         = "Rouleau - " .. (data.name or key),
                description  = "Un parchemin ancien contenant les secrets du " .. (data.name or key) .. ". Ouvrez-le et entrez la bonne combinaison de mudras pour apprendre cette technique.",
                weight       = 0.5,
                rarity       = "legendaire",
                equipable    = false,
                stackable    = false,
                consommable  = false,
                scroll       = true,
                scroll_jutsu = key,
                -- Insupprimable : bloqué côté serveur (net joueur) + masqué côté client.
                no_drop      = true,
                no_destroy   = true,
                no_sell      = true,
                model        = ScrollModelForKey(key),
                price        = 0,
            }
        end
        end
    end
end

hook.Add("InitPostEntity", "ARK_Scroll_GenerateItems", function()
    GenerateScrollItems()
end)

GenerateScrollItems()

