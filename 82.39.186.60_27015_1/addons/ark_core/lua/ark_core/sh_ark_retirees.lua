-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/sh_ark_retirees.lua
-- ═══════════════════════════════════════════════════════════════
--  LES TECHNIQUES RETIREES DU JEU
-- ═══════════════════════════════════════════════════════════════
--
-- `hide_from_inventory = true` posé sur une entrée d'arbre veut dire UNE seule
-- chose : cette technique n'existe plus. Ni dans l'arbre, ni dans la barre de
-- combat, ni au tir — y compris pour quelqu'un qui l'avait déjà apprise avant
-- le retrait et dont la base garde le niveau.
--
-- POURQUOI UN FICHIER PLUTOT QUE TROIS TESTS. Le 28 septembre, le drapeau était
-- honoré par l'arbre du personnage et par le menu de combat pour les sub-jutsus
-- seulement. Les trois anciennes techniques de kenjutsu expert disparaissaient
-- donc de l'arbre mais restaient équipables ET tirables : le serveur ne
-- demandait le drapeau à personne. Une règle qui vit à trois endroits dérive
-- toujours ; celle-ci vit ici, et le serveur est seul juge.
--
-- LE RECENSEMENT EST CACHE. Les arbres sont figés après le chargement (le hot
-- reload Lua est désactivé, tout passe par un redémarrage), et une poignée
-- d'entrées portent le drapeau. On parcourt une fois, à la première question.
-- `ARK_RecenserRetirees()` force un nouveau parcours si une config est
-- rechargée à la main.

local RETIREES
local PLATS = { "SUB_JUTSU_TREE", "TAIJUTSU_TREE", "KENJUTSU_TREE", "KENJUTSU_EXPERT_TREE", "BUKIJUTSU_TREE" }

local function Ajouter(out, arbre)
    if not istable(arbre) then return end
    for cle, e in pairs(arbre) do
        if istable(e) and e.hide_from_inventory then out[cle] = true end
    end
end

--- Reconstruit la liste des clés retirées. Rendue globale pour la console.
function ARK_RecenserRetirees()
    local out = {}

    for _, nom in ipairs(PLATS) do Ajouter(out, _G[nom]) end

    for _, arbre in pairs(JUTSU_SKILL_TREES or {}) do Ajouter(out, arbre) end
    for _, arbre in pairs(ARK_KEKKEI_GENKAI_TREES or {}) do Ajouter(out, arbre) end
    for _, clan in pairs(ARK_CLANS or {}) do
        if istable(clan) then Ajouter(out, clan.jutsu_tree) end
    end
    for _, classe in pairs(CLASS_SKILL_TREES or {}) do
        if istable(classe) then Ajouter(out, classe.jutsus) end
    end

    RETIREES = out
    return out
end

--- La technique a-t-elle été retirée du jeu ?
function ARK_EstTechniqueRetiree(cle)
    if not cle or cle == "" then return false end
    if not RETIREES then ARK_RecenserRetirees() end
    return RETIREES[cle] == true
end

