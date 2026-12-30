-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_recettes_balance.lua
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

-- ============================================================================
--  ARK_CRAFT — LES RECETTES, REGLABLES DEPUIS LE PANNEAU
--
--  Chaque quantite d'ingredient, chaque quantite produite, chaque chance de
--  reussite est presentee au panneau d'equilibrage. Les fichiers Lua restent la
--  valeur par defaut ; le site n'ecrit que des surcharges.
--
--  CE QUI N'EST PAS PRESENTE, ET NE DOIT PAS L'ETRE : ce que la recette DEMANDE
--  et ce qu'elle PRODUIT — les identifiants de ressources, les positions dans la
--  grille, les reglages de chauffe et de duree. Ce sont eux qui font la
--  signature d'une recette : les laisser regler, c'est laisser fabriquer une
--  collision depuis un navigateur. Seuls les NOMBRES bougent.
--
--  ET REGLER UN NOMBRE CHANGE LA SIGNATURE. Deux branches au lieu de trois, et
--  la recette peut devenir le sosie d'une autre. On revalide donc l'ensemble
--  avant d'accepter, et on reconstruit l'index d'un seul geste — ou on ne
--  change rien du tout.
-- ============================================================================

-- PARTAGÉ depuis le 16 septembre 2026. Le client a une copie du livre des
-- recettes ; il doit lui appliquer les mêmes surcharges que le serveur, sinon
-- le menu afficherait une quantité ou une chance que la fabrication n'utilise
-- pas. Côté client, seules les références (REFS) et l'application comptent :
-- les définitions du panneau restent une affaire de serveur.

ARK_CRAFT = ARK_CRAFT or {}
ARK_CRAFT.EQ_RECETTES = ARK_CRAFT.EQ_RECETTES or {}

local REFS = ARK_CRAFT.EQ_RECETTES

--- Les valeurs d'origine, relevees avant toute surcharge.
---
--- SANS ELLES, ON NE SAIT PLUS REVENIR. Le bouton « reinitialiser » du site
--- efface la surcharge ; c'est ici qu'on retrouve ce qu'il faut remettre.
local ORIGINE = {}

-- ── LIRE ET ECRIRE UNE VALEUR DESIGNEE PAR SA REFERENCE ─────────────────────

--- La recette d'un identifiant, dans la table vivante.
local function Recette(id)
    for _, r in ipairs(ARK_CRAFT.RECETTES or {}) do
        if r.id == id then return r end
    end
end

--- Rend l'emplacement (une table portant `.n`) que la reference designe.
local function Emplacement(r, ref)
    if not r then return nil end

    if ref.ou == "grille" then
        local c = r.grille and r.grille[ref.index]
        return istable(c) and c or nil

    elseif ref.ou == "slot" then
        return r.slots and r.slots[ref.index] or nil

    elseif ref.ou == "ing" then
        return r.ingredients and r.ingredients[ref.index] or nil

    elseif ref.ou == "sortie" then
        return r.sortie
    end
end

--- Lit la valeur courante que la reference designe.
local function Lire(ref)
    local r = Recette(ref.recette)
    if not r then return nil end

    if ref.ou == "taux"   then return r.taux end
    if ref.ou == "palier" then return r.palier end

    local e = Emplacement(r, ref)
    return e and e.n or nil
end

--- Ecrit une valeur. `nil` remet celle du fichier Lua.
local function Ecrire(ref, valeur, cle)
    local r = Recette(ref.recette)
    if not r then return false end

    local v = valeur
    if v == nil then v = ORIGINE[cle] end
    if v == nil then return false end

    if ref.ou == "taux"   then r.taux = v   return true end
    if ref.ou == "palier" then r.palier = v return true end

    local e = Emplacement(r, ref)
    if not e then return false end
    e.n = v
    return true
end

-- ── LA SIGNATURE D'UNE RECETTE ──────────────────────────────────────────────
--
--  Deux recettes du meme poste et du meme mode qui demandent EXACTEMENT la meme
--  chose sont indiscernables : le juge parcourt la liste et rend la premiere
--  qui correspond. La seconde devient injouable, sans un mot.
--
--  On compose donc une empreinte de ce qu'une recette demande — positions,
--  ressources, quantites et reglages — et on refuse deux empreintes egales.

local function Empreinte(r)
    local bouts = { r.poste or "?", r.mode or "?" }

    if r.grille then
        for i = 1, 9 do
            local c = r.grille[i]
            if not istable(c) then
                bouts[#bouts + 1] = i .. ":-"
            elseif c.equip then
                -- LA CASE DE L'AMELIORATION porte l'objet a ameliorer, sans
                -- quantite. Elle compte dans la signature — c'est elle qui
                -- distingue « ameliorer un haut T1 » d'« ameliorer un pantalon ».
                bouts[#bouts + 1] = i .. ":e=" .. tostring(c.equip)
            else
                bouts[#bouts + 1] = i .. ":" .. tostring(c.res) .. "x" .. tostring(c.n)
            end
        end
    end

    if r.slots then
        -- LES CLES D'UNE TABLE N'ONT PAS D'ORDRE. Sans tri, deux empreintes
        -- identiques pourraient s'ecrire differemment d'un appel a l'autre, et
        -- la detection de collision deviendrait aleatoire.
        local noms = {}
        for nom in pairs(r.slots) do noms[#noms + 1] = nom end
        table.sort(noms)
        for _, nom in ipairs(noms) do
            local s = r.slots[nom]
            bouts[#bouts + 1] = nom .. ":" .. tostring(s.res) .. "x" .. tostring(s.n)
        end
    end

    if r.ingredients then
        local parts = {}
        for _, i in ipairs(r.ingredients) do
            parts[#parts + 1] = tostring(i.res) .. "x" .. tostring(i.n)
        end
        table.sort(parts)
        bouts[#bouts + 1] = table.concat(parts, "+")
    end

    if r.reglages then
        local noms = {}
        for nom in pairs(r.reglages) do noms[#noms + 1] = nom end
        table.sort(noms)
        for _, nom in ipairs(noms) do
            bouts[#bouts + 1] = nom .. "=" .. tostring(r.reglages[nom])
        end
    end

    return table.concat(bouts, "|")
end

-- ── VALIDER L'ENSEMBLE ──────────────────────────────────────────────────────

--- Le livre de recettes est-il jouable ?
---
--- Rend `true`, ou `false` et la raison. On valide TOUT, pas seulement ce qui
--- vient de changer : une collision se fait a deux, et la seconde recette n'a
--- pas bouge.
function ARK_CRAFT.ValiderRecettes()
    local vues = {}

    for _, r in ipairs(ARK_CRAFT.RECETTES or {}) do
        -- UNE QUANTITE NULLE OU NEGATIVE N'EST PAS UNE RECETTE.
        if not r.sortie or not isnumber(r.sortie.n) or r.sortie.n < 1 then
            return false, ("%s : quantite produite invalide"):format(tostring(r.id))
        end

        local entrees = 0

        for i = 1, 9 do
            local c = r.grille and r.grille[i]
            if istable(c) then
                -- UNE CASE D'AMELIORATION N'A PAS DE QUANTITE, et c'est normal :
                -- elle porte l'objet a ameliorer, pas un tas de matiere. Exiger
                -- un nombre la declarait invalide et faisait refuser TOUT le
                -- livre de recettes — soixante-quinze ameliorations avec.
                if c.equip then
                    entrees = entrees + 1
                elseif not isnumber(c.n) or c.n < 1 then
                    return false, ("%s : case %d a une quantite invalide"):format(tostring(r.id), i)
                else
                    entrees = entrees + 1
                end
            end
        end

        for nom, s in pairs(r.slots or {}) do
            if not isnumber(s.n) or s.n < 1 then
                return false, ("%s : emplacement %s a une quantite invalide"):format(tostring(r.id), nom)
            end
            entrees = entrees + 1
        end

        for k, i in ipairs(r.ingredients or {}) do
            if not isnumber(i.n) or i.n < 1 then
                return false, ("%s : ingredient %d a une quantite invalide"):format(tostring(r.id), k)
            end
            entrees = entrees + 1
        end

        -- UNE RECETTE SANS ENTREE SE FABRIQUERAIT AVEC RIEN.
        if entrees == 0 and r.mode ~= "amelioration" then
            return false, ("%s : aucune entree"):format(tostring(r.id))
        end

        if isnumber(r.taux) and (r.taux < 1 or r.taux > 100) then
            return false, ("%s : chance de reussite hors de 1-100"):format(tostring(r.id))
        end

        local e = Empreinte(r)
        if vues[e] then
            return false, ("%s et %s demandent exactement la meme chose")
                :format(tostring(vues[e]), tostring(r.id))
        end
        vues[e] = r.id
    end

    return true
end

-- ── APPLIQUER, D'UN SEUL GESTE ──────────────────────────────────────────────

--- Repose toutes les surcharges connues, valide, puis reconstruit l'index.
---
--- TOUT OU RIEN. Si la configuration obtenue n'est pas jouable, on remet
--- exactement ce qu'il y avait avant et on ne touche pas a l'index : le serveur
--- continue avec le livre de recettes qui marchait.
function ARK_CRAFT.AppliquerEquilibrageRecettes()
    if not ARK_EQ or not ARK_CRAFT.RECETTES then return false, "rien a appliquer" end

    -- L'etat d'avant, pour pouvoir y revenir a l'identique.
    local avant = {}
    for cle, ref in pairs(REFS) do avant[cle] = Lire(ref) end

    local pose = 0
    for cle, ref in pairs(REFS) do
        if Ecrire(ref, ARK_EQ.Values and ARK_EQ.Values[cle], cle) then pose = pose + 1 end
    end

    local ok, raison = ARK_CRAFT.ValiderRecettes()
    if not ok then
        for cle, ref in pairs(REFS) do Ecrire(ref, avant[cle], cle) end
        ErrorNoHalt("[ark_craft] equilibrage refuse : " .. tostring(raison) .. "\n")
        return false, raison
    end

    -- ── L'INDEX, ET CE QU'IL FAIT VRAIMENT ──────────────────────────────
    --
    --  IL NE CACHE PAS LES QUANTITES. `Indexer` range des REFERENCES vers les
    --  recettes : regler une case modifie la table que l'index designe deja, et
    --  le poste voit la nouvelle valeur sans qu'on lui demande rien. Verifie en
    --  retirant cet appel — le banc reste vert sur les quantites.
    --
    --  IL SERT QUAND LA LISTE CHANGE : une recette ajoutee, retiree ou dont le
    --  poste bouge n'existe pour le juge qu'apres reconstruction. On le fait
    --  donc ici, une fois l'ensemble juge jouable, plutot que de parier sur le
    --  fait que seules des quantites bougeront toujours.
    if ARK_CRAFT.Resolve and ARK_CRAFT.Resolve.Reindexer then
        ARK_CRAFT.Resolve.Reindexer()
    end

    return true, pose
end

-- ── DECLARER AU PANNEAU ─────────────────────────────────────────────────────

local BORNES = {
    quantite = {  1,  99, 1, "quantite" },
    sortie   = {  1,  99, 1, "quantite" },
    taux     = {  1, 100, 1, "pourcentage" },
    palier   = {  1,  10, 1, "quantite" },
}

local function Declarer()
    if not ARK_EQ or not ARK_EQ.Definitions or not ARK_EQ.Categories then return end
    if not ARK_CRAFT.RECETTES then return end
    if ARK_CRAFT.__recettesDeclarees then return end
    ARK_CRAFT.__recettesDeclarees = true

    local trouve = CLIENT and true or false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == "craft" then trouve = true break end
    end
    if not trouve then
        table.insert(ARK_EQ.Categories, {
            id = "craft", name = "Artisanat",
            icon = "icon16/wrench.png", color = Color(220, 170, 90),
        })
    end

    ARK_EQ.Unites = ARK_EQ.Unites or {}

    local function Poser(cle, defaut, borne, ref, libelle)
        if REFS[cle] then return end
        REFS[cle] = ref
        ORIGINE[cle] = defaut
        if CLIENT then return end
        if ARK_EQ.Definitions[cle] then return end
        ARK_EQ.Definitions[cle] = { defaut, "craft", libelle, borne[1], borne[2], borne[3] }
        ARK_EQ.Unites[cle] = borne[4]
    end

    --- Le nom lisible d'une ressource, pour que le libelle se lise.
    local function NomRes(id)
        local f = ARK_CRAFT.RES and ARK_CRAFT.RES[id]
        return (f and f.label) or tostring(id)
    end

    for _, r in ipairs(ARK_CRAFT.RECETTES) do
        local nom = r.nom or r.id

        -- La grille de l'atelier : neuf cases, seules les pleines comptent.
        for i = 1, 9 do
            local c = r.grille and r.grille[i]
            if istable(c) and isnumber(c.n) then
                Poser(("craft_%s_case%d_lv1"):format(r.id, i), c.n, BORNES.quantite,
                    { recette = r.id, ou = "grille", index = i },
                    ("%s — case %d : %s"):format(nom, i, NomRes(c.res)))
            end
        end

        -- Les emplacements nommes de la forge et de l'alchimie.
        for slot, s in pairs(r.slots or {}) do
            if isnumber(s.n) then
                Poser(("craft_%s_slot_%s_lv1"):format(r.id, slot), s.n, BORNES.quantite,
                    { recette = r.id, ou = "slot", index = slot },
                    ("%s — %s : %s"):format(nom, slot, NomRes(s.res)))
            end
        end

        -- Les ingredients libres.
        for i, ing in ipairs(r.ingredients or {}) do
            if isnumber(ing.n) then
                Poser(("craft_%s_ing%d_lv1"):format(r.id, i), ing.n, BORNES.quantite,
                    { recette = r.id, ou = "ing", index = i },
                    ("%s — ingredient : %s"):format(nom, NomRes(ing.res)))
            end
        end

        -- Ce qu'elle produit.
        if r.sortie and isnumber(r.sortie.n) then
            Poser(("craft_%s_sortie_lv1"):format(r.id), r.sortie.n, BORNES.sortie,
                { recette = r.id, ou = "sortie" },
                ("%s — quantite produite"):format(nom))
        end

        -- Sa chance de reussite propre, quand elle en a une — AMELIORATIONS
        -- seulement : une fabrication ne rate plus, son taux ne se lit plus
        -- (un curseur qui ne fait rien n'a rien a faire au panneau).
        if isnumber(r.taux) and r.mode == "amelioration" then
            Poser(("craft_%s_taux_lv1"):format(r.id), r.taux, BORNES.taux,
                { recette = r.id, ou = "taux" },
                ("%s — chance de reussite"):format(nom))
        end

        -- Son palier d'atelier.
        if isnumber(r.palier) then
            Poser(("craft_%s_palier_lv1"):format(r.id), r.palier, BORNES.palier,
                { recette = r.id, ou = "palier" },
                ("%s — palier requis"):format(nom))
        end
    end
end

-- ── LES BRANCHEMENTS ────────────────────────────────────────────────────────

-- COTE CLIENT : les valeurs arrivent par `ARK_EQ_SyncValues` (3 s apres le
-- spawn, puis a chaque changement) ; on applique a ce moment-la, et a chaque
-- fois. Les ecrans lisent le livre au dessin : ils se corrigent seuls.
if CLIENT then
    hook.Add("ARK_EQ_ValuesSynced", "ARK_Craft_RecettesEquilibrage", function()
        Declarer()
        ARK_CRAFT.AppliquerEquilibrageRecettes()
    end)
    Declarer()
    return
end

hook.Add("InitPostEntity", "ARK_Craft_RecettesEquilibrage", function()
    timer.Simple(4, function()
        Declarer()
        local ok, n = ARK_CRAFT.AppliquerEquilibrageRecettes()
        if ok and n and n > 0 then
            print(("[ark_craft] equilibrage : %d valeur(s) de recette suivies"):format(n))
        end
    end)
end)

--  UNE VALEUR CHANGE : on repasse par le chemin complet — validation puis
--  reconstruction. Regler une case en direct sans revalider laisserait passer
--  la collision que ce fichier existe pour empecher.
hook.Add("ARK_EQ_ServerValueChanged", "ARK_Craft_RecettesEquilibrage", function(cle)
    if REFS[cle] then ARK_CRAFT.AppliquerEquilibrageRecettes() end
end)

hook.Add("ARK_BalanceReloaded", "ARK_Craft_RecettesEquilibrage", function()
    ARK_CRAFT.AppliquerEquilibrageRecettes()
end)

Declarer()

