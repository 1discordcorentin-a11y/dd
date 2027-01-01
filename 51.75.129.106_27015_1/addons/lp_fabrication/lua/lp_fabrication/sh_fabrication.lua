-- oink.industries
-- lua source: addons/lp_fabrication/lua/lp_fabrication/sh_fabrication.lua
--[[-------------------------------------------------------------------------
    lp_fabrication : fonctions communes (recettes, coûts) + F4
---------------------------------------------------------------------------]]
local F = LPFab
local cfg = F.Config
local ceil, max = math.ceil, math.max

F.NET_OUVRIR, F.NET_ACTION, F.NET_INFO = "LPFab.Ouvrir", "LPFab.Action", "LPFab.Info"
F.NET_PLANS = "LPFab.Plans"      -- 0.1.14 : serveur → client, plans d'armes du personnage
F.ACT_PLAN = 7                   -- 0.1.14 : acheter le plan d'une arme
F.ACT_DEPOSER_BOIS, F.ACT_DEPOSER, F.ACT_RETIRER, F.ACT_LANCER, F.ACT_PRENDRE, F.ACT_ANNULER = 1, 2, 3, 4, 5, 6

-- index d'une matière
F.IndexMatiere = {}
for i, m in ipairs(cfg.Matieres) do F.IndexMatiere[m.id] = i end

-- recette n → { classe, nom, famille, duree, cout = { [index matière] = quantité } }
F.Recettes = {}
for i, a in ipairs(cfg.Armes) do
    local fam = cfg.Familles[a[3]]
    if fam then
        local k = a[4] or 1
        local cout = {}
        local rythme = tonumber(cfg.Rythme) or 1
        for id, n in pairs(fam.cout) do
            local im = F.IndexMatiere[id]
            -- 0.1.19 : RythmeBois (facultatif) règle les planches à part.
            -- Le « - 1e-6 » : 6 × 0,8 × 5 donne 24,000000000000004 en virgule flottante, que l'arrondi au-dessus
            -- changeait en 25. Les coûts qui tombent juste restent justes ; les autres sont arrondis au-dessus comme avant.
            local kr = id == "bois" and tonumber(cfg.RythmeBois) or rythme
            if im then cout[im] = max(1, ceil(n * k * kr - 1e-6)) end
        end
        local P = cfg.Plans
        local plan = P and P.Actif and max(0, math.floor(tonumber(P.Prix and P.Prix[a[1]]) or tonumber(P.Defaut) or 0)) or 0
        F.Recettes[#F.Recettes + 1] = { classe = a[1], nom = a[2], famille = a[3], duree = max(5, ceil(fam.duree * k)), cout = cout, plan = plan }
    end
end

-- 0.1.19 : l'établi doit pouvoir contenir la recette la plus chère. Si le maximum d'une matière (sh_config.lua) est plus
-- petit que ce que demande une recette, il est relevé ici : un changement de Rythme ne rend jamais une arme infaisable.
for im, m in ipairs(cfg.Matieres) do
    local besoin = 0
    for _, recette in ipairs(F.Recettes) do besoin = max(besoin, recette.cout[im] or 0) end
    if (tonumber(m.max) or 0) < besoin then m.max = besoin end
end

-- 0.1.14 : faut-il un plan pour cette recette ? (prix 0 = arme libre)
function F.PlanRequis(recette) return recette ~= nil and (recette.plan or 0) > 0 end

function F.EstEtabli(e) return IsValid(e) and e:GetClass() == cfg.Etabli.Classe end

-- stock de l'établi pour la matière n (1 à 4)
function F.Stock(e, n) return e:GetNW2Int("LPFabS" .. n, 0) end

function F.StockSuffit(e, recette)
    for im, n in pairs(recette.cout) do
        if F.Stock(e, im) < n then return false end
    end
    return true
end

-- état : "libre", "encours", "pret"
function F.Etat(e)
    if e:GetNW2Int("LPFabRecette", 0) <= 0 then return "libre" end
    return e:GetNW2Bool("LPFabPret", false) and "pret" or "encours"
end

---------------------------------------------------------------- F4 (catégorie visible de tous)
hook.Add("loadCustomDarkRPItems", "LPFab.F4", function()
    local E = cfg.Etabli
    DarkRP.createCategory{
        name = E.Categorie, categorises = "entities", startExpanded = true,
        color = Color(216, 178, 110, 255), sortOrder = 60,
        canSee = function() return true end,
    }
    DarkRP.createEntity(E.Nom, {
        ent = E.Classe,
        model = E.Modele,
        category = E.Categorie,
        price = E.Prix,
        max = E.Max,
        cmd = E.Commande,
    })
end)

