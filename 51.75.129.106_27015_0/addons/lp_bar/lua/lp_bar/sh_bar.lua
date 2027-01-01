-- oink.industries
-- lua source: addons/lp_bar/lua/lp_bar/sh_bar.lua
--[[-------------------------------------------------------------------------
    lp_bar : fonctions partagées (client + serveur)
---------------------------------------------------------------------------]]
local B = LPBar
local cfg = B.Config

-- 2.0.0 : PREPARER vise la STATION ; TICKET / ANNULER_TICKET (barman), PAYER / REFUSER (client) visent la CAISSE.
-- COMMANDER et ANNULER (anciennes commandes des clients) ne sont plus utilisés (numéros gardés).
B.OP = { COMMANDER = 1, PREPARER = 2, REASSORT = 3, PRIX = 4, OUVRIR = 5, NOM = 6, ANNULER = 7,
         TICKET = 8, ANNULER_TICKET = 9, PAYER = 10, REFUSER = 11,
         FERMER = 12 }      -- 2.3.3 : le joueur a fermé la fenêtre (il ne reçoit plus les mises à jour)
B.BITS = 4

-- index des boissons et des familles
B.ParId, B.FamilleIndex = {}, {}
for i, b in ipairs(cfg.Boissons) do b.index = i B.ParId[b.id] = b end
for i, f in ipairs(cfg.Familles) do f.index = i B.FamilleIndex[f.id] = i end

function B.Boisson(i) return cfg.Boissons[tonumber(i) or 0] end

-- modèle du pack s'il est présent, sinon le modèle de secours (HL2).
-- Client : file.Exists (util.IsValidModel est faux côté client tant que le serveur n'a pas précaché le modèle).
local dispo = {}
function B.Modele(chemin, secours)
    if not chemin or chemin == "" then return secours end
    if dispo[chemin] == nil then
        if SERVER then dispo[chemin] = util.IsValidModel(chemin) else dispo[chemin] = file.Exists(chemin, "GAME") end
    end
    return dispo[chemin] and chemin or secours
end
function B.ModeleBoisson(b) return b and B.Modele(b.modele, b.secours) or "models/props_junk/PopCan01a.mdl" end

-- coût d'une dose (réassort) : sert de prix plancher affiché au barman
function B.CoutDose(famille)
    local f = cfg.Familles[B.FamilleIndex[famille] or 0]
    return f and math.ceil(f.prix / f.doses) or 0
end

function B.EstBarman(ply)
    if not IsValid(ply) or not ply.getJobTable then return false end
    local j = ply:getJobTable()
    return j ~= nil and j.name == cfg.Metier
end

function B.EstComptoir(e) return IsValid(e) and e:GetClass() == "lp_bar_comptoir" end
function B.EstStation(e) return IsValid(e) and e:GetClass() == "lp_bar_station" end

-- 2.0.0 : la caisse d'un barman (prix, stock, ouverture, nom du cocktail) ; nil s'il n'en a pas posé
function B.CaisseDe(ply)
    if not IsValid(ply) then return nil end
    for _, e in ipairs(ents.FindByClass("lp_bar_comptoir")) do
        if e.Getowning_ent and e:Getowning_ent() == ply then return e end
    end
end

-- alcoolémie actuelle (g/L), calculée à partir de la dernière prise (même calcul client et serveur)
function B.Taux(ply)
    if not IsValid(ply) then return 0 end
    local v = ply:GetNW2Float("lpbar_alc", 0)
    if v <= 0 then return 0 end
    local t0 = ply:GetNW2Float("lpbar_alct", 0)
    return math.max(0, v - cfg.Alcool.Elimination * (CurTime() - t0) / 60)
end

function B.TauxTexte(t)
    return string.format("%.2f g/L", t):gsub("%.", ",")
end

-- nom affiché d'une boisson (le cocktail peut être renommé sur un comptoir)
function B.NomBoisson(b, comptoir)
    if B.EstStation(comptoir) and comptoir.Getowning_ent then comptoir = B.CaisseDe(comptoir:Getowning_ent()) end   -- 2.0.0
    if b.renommable and B.EstComptoir(comptoir) then
        local n = comptoir:GetNW2String("lpbar_cocktail", "")
        if n ~= "" then return n end
    end
    return b.nom
end

-- nom du cocktail proposé par le barman : lettres, chiffres, espaces et ponctuation simple
function B.NomPropre(s)
    if not isstring(s) then return "" end
    s = s:gsub("[%c<>\"\\]", ""):gsub("%s+", " ")
    s = string.Trim(s)
    if utf8 and utf8.len(s) and utf8.len(s) > cfg.NomCocktailMax then
        s = s:sub(1, utf8.offset(s, cfg.NomCocktailMax + 1) - 1)
    elseif #s > cfg.NomCocktailMax * 2 then
        s = s:sub(1, cfg.NomCocktailMax * 2)
    end
    return s
end

---------------------------------------------------------------- F4 : catégorie « Bar » (barmans seulement) et comptoir
hook.Add("loadCustomDarkRPItems", "LPBar.F4", function()
    local equipes = {}
    for i, job in pairs(RPExtraTeams or {}) do
        if job.name == cfg.Metier then equipes[#equipes + 1] = i end
    end
    DarkRP.createCategory{
        name = cfg.Categorie, categorises = "entities", startExpanded = true,
        color = Color(198, 163, 94, 255), sortOrder = 95,
        canSee = function(ply) return B.EstBarman(ply) end,
    }
    DarkRP.createEntity(cfg.Comptoir.Nom, {
        ent = "lp_bar_comptoir",
        model = B.Modele(cfg.Comptoir.Modele, cfg.Comptoir.Secours),
        category = cfg.Categorie,
        price = cfg.Comptoir.Prix,
        max = 1,
        cmd = cfg.Comptoir.Commande,
        allowed = #equipes > 0 and equipes or nil,
        customCheck = function(ply) return B.EstBarman(ply) end,
        CustomCheckFailMsg = "Réservé au Barman.",
    })
    -- 2.0.0 : station de préparation (objet à part)
    local st = cfg.StationObjet
    DarkRP.createEntity(st.Nom, {
        ent = "lp_bar_station",
        model = B.Modele(st.Modele, st.Secours),
        category = cfg.Categorie,
        price = st.Prix,
        max = 1,
        cmd = st.Commande,
        allowed = #equipes > 0 and equipes or nil,
        customCheck = function(ply) return B.EstBarman(ply) end,
        CustomCheckFailMsg = "Réservé au Barman.",
    })
end)

