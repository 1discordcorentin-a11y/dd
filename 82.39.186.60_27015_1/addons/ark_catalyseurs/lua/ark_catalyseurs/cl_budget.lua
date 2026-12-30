-- oink.industries
-- lua source: addons/ark_catalyseurs/lua/ark_catalyseurs/cl_budget.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- BUDGET DES CATALYSEURS (16/11/2026, retours en jeu : chutes de FPS près des porteurs, l'Essaim surtout).
-- 1. Mode ULTRA du fpsboost (ark_hide_cosmetics 1) : plus aucun effet sur les autres joueurs (catalyseurs, empreintes,
--    auras) ; chacun garde les siens, au niveau léger (16/12/2026). Lu par le relevé de cl_rendu (C.MoiSeul).
-- 2. Chaque effet est plafonné à BUDGET « particules vivantes » : somme sur ses couches de taux × vie moyenne × passes.
--    Au-delà, tous ses débits (taux, tauxVitesse) sont réduits d'un même facteur ; le dessin reste le même, en moins
--    dense. Les définitions sont lues à chaque image par le moteur (e.def) : effet immédiat, même sur les lames déjà
--    affichées. Valeurs d'origine gardées dans _taux0 / _tv0 (rejouable sans cumuler).
if SERVER then return end
local C = ARK_CATALYSEURS
local O = ARK_CATALYSEURS_OBJETS
if not C or not O then return end

ARK_CATALYSEURS_BUDGET = 70

local vrai = O.CV_ACTIF_VRAI or O.CV_ACTIF
O.CV_ACTIF_VRAI = vrai
local cacher = GetConVar("ark_hide_cosmetics")
O.CV_ACTIF = vrai
function C.MoiSeul()
    cacher = cacher or GetConVar("ark_hide_cosmetics")
    return cacher ~= nil and cacher:GetBool()
end

local function vieMoyenne(v)
    if istable(v) then return ((tonumber(v[1]) or 1) + (tonumber(v[2]) or tonumber(v[1]) or 1)) / 2 end
    return tonumber(v) or 1
end

local function borner(def)
    if not istable(def) or not istable(def.sprites) then return end
    local total = 0
    for _, s in ipairs(def.sprites) do
        if istable(s) then
            s._taux0 = s._taux0 or tonumber(s.taux) or 0
            if s._tv0 == nil then s._tv0 = s.tauxVitesse or false end
            -- couche de poussière regroupée en nuées par le moteur (cl_moteur.lua, C.NueeFacteur) : un sprite
            -- y porte G grains, elle compte G fois moins (et le moteur la joue à ses débits d'origine)
            local G = C.NueeFacteur and C.NueeFacteur(s) or 1
            total = total + s._taux0 * vieMoyenne(s.vie) * (istable(s.passes) and #s.passes or 1) / G
        end
    end
    local k = total > ARK_CATALYSEURS_BUDGET and ARK_CATALYSEURS_BUDGET / total or 1
    for _, s in ipairs(def.sprites) do
        if istable(s) then
            s.taux = s._taux0 * k
            if s._tv0 then s.tauxVitesse = s._tv0 * k end
        end
    end
    def._echelle = k
end

function ARK_CATALYSEURS_BORNER()
    local n, reduits = 0, 0
    -- PAS LES AURAS (report #58, 25/11/2026 : « Plumes de phénix : on ne voit rien », « pareil pour beaucoup
    -- d'auras »). Validées en jeu le 16/11 à 17 h, ce plafond posé 4 h plus tard pour les lames (l'Essaim) les
    -- ramenait à 21-27 % de leur débit : la colonne de lueurs additives (alpha 30-40) ne se fondait plus en brume.
    -- Une aura ne joue que pendant une recharge, au plus MAX_AURAS, sous BUDGET.aura de cl_rendu.lua et le
    -- garde-fou de temps : elle garde ses débits validés.
    for _, liste in ipairs({C.Liste, C.Empreintes, C.Shunshins}) do
        for _, def in pairs(liste or {}) do
            borner(def)
            n = n + 1
            if istable(def) and (def._echelle or 1) < 1 then reduits = reduits + 1 end
        end
    end
    return n, reduits
end
ARK_CATALYSEURS_BORNER()
-- des définitions peuvent arriver après ce fichier (ordre des autorun) : on repasse une fois tout chargé
hook.Add("InitPostEntity", "ARK_Catalyseurs_Budget", function() ARK_CATALYSEURS_BORNER() end)

