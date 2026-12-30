-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/atelier/cl_atelier_pont.lua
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
--  ATELIER — LE PONT
--
--  L'écran de l'atelier a été livré fini : deux mille deux cents lignes de
--  disposition, mille cent cinquante de rendu, et c'est du bon travail. Ce qui
--  était en dessous, en revanche, était un prototype local — un stock de démo
--  dans un fichier que le joueur pouvait ouvrir au bloc-notes.
--
--  Plutôt que de réécrire l'écran, on remplace ce qu'il y a dessous. Ce fichier
--  expose EXACTEMENT l'interface que le rendu appelle — `L.resources`,
--  `L.matched`, `L.DoCraft`… — mais chaque valeur vient du serveur et chaque
--  action y retourne.
--
--  CE QUI A DISPARU AU PASSAGE, et c'est l'essentiel : l'appariement, le tirage
--  au sort, le débit de l'inventaire, l'expérience. Aucun de ces calculs ne se
--  fait plus ici. L'écran pose des choses sur une table et demande ce que ça
--  donne ; il ne le décide plus.
--
--  `L.matched` mérite un mot. Le rendu le lit une vingtaine de fois par image,
--  ce qui était gratuit quand la recherche était locale. Maintenant c'est le
--  serveur qui apparie : `matched` retient sa DERNIÈRE réponse, et une nouvelle
--  demande part quand la table change — pas à chaque image.
-- ============================================================================

if not CLIENT then return end

ArkAtelier = ArkAtelier or {}
ArkAtelier.Data  = ArkAtelier.Data or {}
ArkAtelier.Logic = ArkAtelier.Logic or {}

local D = ArkAtelier.Data
local L = ArkAtelier.Logic
local E = ARK_CRAFT.Etat

-- ── Les données que le rendu consulte ───────────────────────────────────────
--
--  Il ne lit que `RESOURCES` et `UTIL` : on les construit une fois depuis le
--  registre partagé, au lieu d'embarquer une seconde description des mêmes
--  objets — c'est cette duplication-là qui avait cassé les cent deux recettes.

D.RESOURCES = {}
D.UTIL      = {}
D.RESOURCE_ORDER = {}

do
    for id, r in pairs(ARK_CRAFT.RES) do
        D.RESOURCES[id] = {
            label   = r.label,
            iconSrc = r.icone,
            -- La rarete du registre. Sans elle, la fiche de la colonne disait
            -- « Commun » pour tout, ressources rares et epiques comprises.
            rarity  = r.rarete,
            kind    = (r.cat == "brute") and "raw"
                   or (r.cat == "composant" or r.cat == "alliage") and "forge"
                   or "inter",
        }
        if r.util then D.UTIL[id] = r.util end
        D.RESOURCE_ORDER[#D.RESOURCE_ORDER + 1] = id
    end
    table.sort(D.RESOURCE_ORDER, function(a, b)
        return (D.RESOURCES[a].label or a) < (D.RESOURCES[b].label or b)
    end)
end

--- Les recettes, par identifiant : seulement ce que le catalogue dit.
---
--- IL N'Y A PAS DE COMBINAISON DEDANS. Le rendu n'en a pas besoin — il affiche
--- un nom et une icône — et les combinaisons ne descendent jamais chez le
--- joueur.
---
--- Le catalogue écrit `nom`, l'écran lit `name` : rendre le catalogue brut est
--- ce qui a arrêté le rendu sur `"Fabriqué : " .. nil` (ui/atelier:921). On
--- adapte au bord — `sh_craft_catalogue.lua` est GENERE, son schéma ne bouge
--- pas. Vue construite à la demande et gardée en cache : elle est lue dans des
--- chemins de rendu (OPTIMISATION.md §2 — zéro allocation par frame).
--- Posé plus bas, une fois `L.discovered` disponible.

--- Les équipements, pour la colonne de gauche et le panneau d'amélioration.
L.EquipInfo = {}
for id, c in pairs(ARK_CRAFT.CATALOGUE) do
    if c.palier then L.EquipInfo[id] = c end
end

-- Les taux, pour l'affichage seul : c'est le serveur qui tranche.
L.UPGRADE_RATES     = { [2] = 0.80, [3] = 0.55, [4] = 0.35 }
L.UPGRADE_FAIL_LOSS = { [2] = 0.25, [3] = 0.40, [4] = 0.60 }

-- ── L'état, reflété depuis le serveur ───────────────────────────────────────

L.grid          = L.grid or {}
L.currentFilter = L.currentFilter or "ressources"
L.scrollRow     = L.scrollRow or 0
L.matched       = nil
L.crafting      = false
L.hint          = nil

--- Le stock. C'est une VUE sur l'état partagé, pas une copie : le rendu lit
--- `L.resources[id]` à chaque image, et recopier soixante-quatorze entrées à
--- chaque changement pour le plaisir d'avoir deux tables n'aiderait personne.
L.resources = setmetatable({}, {
    __index = function(_, k) return E.stock[k] or 0 end,
})

--- Ce que le personnage porte, sac et tenue confondus.
---
--- ON COMPTE AUSSI CE QUI EST SUR LUI. Un joueur améliore le plastron qu'il a
--- sur le dos, pas celui qu'il garde au fond du sac : ne regarder que le sac
--- ferait répondre « tu n'as pas cet équipement » à quelqu'un qui l'a sous les
--- yeux — et le serveur, lui, accepterait.
L.equipInv = setmetatable({}, {
    __index = function(_, k)
        if not ArkInventory or not ArkInventory.GetBag then return 0 end

        -- L'identifiant du catalogue est celui de l'artisanat ; dans le sac,
        -- c'est celui du serveur.
        local vrai = ARK_CRAFT.EQUIP[k] or k
        local n = 0

        for _, d in pairs(ArkInventory.GetBag() or {}) do
            if d and d.item == vrai then n = n + (d.qty or 1) end
        end
        for _, id in pairs(ArkInventory.GetEquipment() or {}) do
            if id == vrai then n = n + 1 end
        end
        return n
    end,
})

L.discovered = setmetatable({}, {
    -- Toute recette du catalogue est « connue » (16 septembre 2026).
    __index = function(_, k) return ARK_CRAFT.Connue(k) or nil end,
})

-- La vue des recettes, dans la forme que l'écran lit (voir plus haut).
--  Le cache se refait sur DEUX signaux : la découverte de la recette par
--  le joueur, et la génération des noms. Le second compte : `ArkItemConfig`
--  arrive après `ark_craft`, et une vue fabriquée avant lui garderait
--  « Objet inconnu » pour toute la session.
local vues, vuesConnue = {}, {}
local gen = -1
L.RecipeById = setmetatable({}, {
    __index = function(_, id)
        if not ARK_CRAFT.CATALOGUE[id] then return nil end

        local g = ARK_CRAFT.GenerationNoms()
        if g ~= gen then vues, vuesConnue, gen = {}, {}, g end

        local connue = L.discovered[id] and true or false
        if vues[id] == nil or vuesConnue[id] ~= connue then
            vues[id]       = ARK_CRAFT.VueRecette(id, connue)
            vuesConnue[id] = connue
        end
        return vues[id]
    end,
})

--- L'expérience du métier d'atelier.
L.xp = setmetatable({}, {
    __index = function(_, k)
        local m = E.metiers.atelier
        if not m then return k == "level" and 1 or 0 end
        if k == "current"  then return m.xp end
        if k == "required" then return m.seuil end
        if k == "level"    then return m.niveau end
        return 0
    end,
})

function L.MasterySteps()
    local m = E.metiers.atelier
    return math.min(5, math.floor(((m and m.niveau) or 1) / 10))
end

-- ── La table de travail ─────────────────────────────────────────────────────

--- Ce qui reste disponible d'une ressource, une fois déduit ce qui est posé.
function L.AvailableQty(resId)
    local n = E.stock[resId] or 0
    for i = 1, 9 do
        local c = L.grid[i]
        if c and c.res == resId then n = n - (c.n or 1) end
    end
    return n
end

--- Y a-t-il un équipement au centre ?
function L.IsUpgradeGrid()
    local c = L.grid[5]
    return c ~= nil and c.equip ~= nil
end

--- Demande au serveur ce que la table donne. Appelé à chaque changement.
local function Reevaluer()
    L.matched = nil
    L.hint    = nil

    local vide = true
    for i = 1, 9 do if L.grid[i] then vide = false break end end
    if vide then return end

    ARK_CRAFT.DemanderApercu("atelier", L.grid)
end

--- @return boolean, string  false et le motif a montrer au joueur
function L.PlaceResource(cellIdx, resId)
    if L.crafting then return false, "Une fabrication est déjà en cours." end
    if cellIdx < 1 or cellIdx > 9 then return false, "Cette case n'existe pas." end

    local c = L.grid[cellIdx]
    if c and c.equip then
        return false, "Cette case porte l'équipement à améliorer."
    end
    if L.AvailableQty(resId) <= 0 then
        local info = ARK_CRAFT.RES[resId]
        return false, string.format("Tu n'as plus de %s disponible.",
            (info and info.label) or resId)
    end

    if c and c.res == resId then
        -- L'empilement n'existe qu'en amélioration : en fabrication, une unité
        -- par case. C'est la règle de l'atelier, et elle rend les formes
        -- lisibles au lieu d'être des nombres posés dans des cases.
        if not L.IsUpgradeGrid() then
            return false, "Une seule unité par case en fabrication."
        end
        c.n = (c.n or 1) + 1
    elseif c == nil then
        L.grid[cellIdx] = { res = resId, n = 1 }
    else
        local info = ARK_CRAFT.RES[c.res]
        return false, string.format("Cette case porte déjà du %s.",
            (info and info.label) or c.res)
    end

    Reevaluer()
    return true
end

--- @return boolean, string  false et le motif a montrer au joueur
function L.PlaceEquip(equipId)
    if L.crafting then return false, "Une fabrication est déjà en cours." end

    local c = L.grid[5]
    if c and not c.equip then
        return false, "La case centrale porte déjà une matière."
    end
    if (L.equipInv[equipId] or 0) <= 0 then
        return false, "Tu n'as pas cet équipement."
    end

    local info = L.EquipInfo[equipId]
    if not info then return false, "Cet équipement ne s'améliore pas ici." end
    if (info.palier or 1) >= 4 then
        return false, ARK_CRAFT.NomAffichable(info) .. " est déjà au niveau maximal."
    end

    L.grid[5] = { equip = ARK_CRAFT.EQUIP[equipId] or equipId, source = equipId }
    Reevaluer()
    return true
end

function L.RemoveFromCell(i)
    if L.crafting then return false end
    local c = L.grid[i]
    if not c then return false end

    if c.equip or (c.n or 1) <= 1 then
        L.grid[i] = nil
    else
        c.n = c.n - 1
    end

    Reevaluer()
    return true
end

function L.ClearGrid()
    for i = 1, 9 do L.grid[i] = nil end
    Reevaluer()
end

--- Remplit la table depuis une recette connue. NE FABRIQUE PAS.
---
--- La combinaison est demandée au serveur, qui vérifie que le joueur la connaît
--- avant de la donner. Elle arrive donc plus tard : le remplissage se fait à la
--- réception.
-- TOUTE RECETTE DU CATALOGUE SE CONSULTE, verrouillee ou non : le clic remplit
-- la grille, le bouton dit ensuite s'il manque le niveau.
function L.AutoPlace(r)
    local id = r and (r.id or r)
    if not id or not ARK_CRAFT.CATALOGUE[id] then return false end
    ARK_CRAFT.DemanderCombinaison(id)
    return true
end

hook.Add("ARK_Craft_Combinaison", "ArkAtelier_Remplir", function(id, poste, pose)
    if poste ~= "atelier" then return end
    for i = 1, 9 do L.grid[i] = pose[i] end
    Reevaluer()
end)

-- ── Ce que le serveur répond ────────────────────────────────────────────────

hook.Add("ARK_Craft_Apercu", "ArkAtelier_Apercu", function(a)
    if not a.trouve then
        L.matched = nil
        L.hint = a.indice
        return
    end

    -- Le rendu attend un objet de recette : on lui donne l'entrée de catalogue
    -- quand elle est connue, et un objet muet sinon — il affichera « ???? ».
    -- LE RENDU LIT `name`, LE CATALOGUE ECRIT `nom`. Rendre l'entree brute est
    -- ce qui a fait afficher « nil » dans le panneau de droite de l'Atelier sur
    -- une recette pourtant connue — `pierre_taillee`, trois pierres en ligne
    -- centrale. C'est le TROISIEME endroit qui passait le catalogue tel quel ;
    -- les deux autres ont ete corriges, celui-ci avait ete manque.
    --
    -- ET ON NE MUTE PLUS LE CATALOGUE. Les quatre lignes qui suivaient
    -- ecrivaient `assez`, `chances`, `manque` et `id` DANS `ARK_CRAFT.CATALOGUE`,
    -- une table partagee par tout le systeme : l'etat d'un apercu se retrouvait
    -- colle a la recette pour tout le monde, et `VueRecette` le recopiait.
    local vue = a.recette and ARK_CRAFT.VueRecette(a.recette, a.connue)
    if not vue then
        -- Recette non decouverte, ou identifiant inconnu : on affiche le secret.
        -- `name` ET `nom` sont poses : les deux orthographes existent dans les
        -- ecrans, et un titre manquant se dessine « nil ».
        vue = { name = ARK_CRAFT.NOM_SECRET, nom = ARK_CRAFT.NOM_SECRET,
                inconnue = true }
    end
    vue.assez   = a.assez
    vue.chances = a.chances
    vue.manque  = a.manque
    vue.id      = a.recette
    L.matched   = vue
    L.hint = nil
end)

--- Le rendu appelle ceci deux fois par image : il ne fait que relire la
--- dernière réponse, il ne déclenche rien.
function L.FindMatch()
    return L.matched
end

function L.HasIngredients(r)
    return (r and r.assez) and true or false
end

function L.MissingIngredients(r)
    local out = {}
    for _, m in ipairs((r and r.manque) or {}) do
        local info = ARK_CRAFT.RES[m.res]
        out[#out + 1] = string.format("%s ×%d", (info and info.label) or m.res, m.n)
    end
    return out
end

--- La recette posee est-elle au-dessus du niveau du metier ?
--- @return boolean verrouillee, number requis, number niveau
function L.Verrouille()
    local m = L.matched
    if not m or not m.id then return false, 1, 1 end
    local v, requis = ARK_CRAFT.Verrouillee(m.id, "atelier")
    return v, requis or 1, ARK_CRAFT.NiveauMetier("atelier")
end

--- Le texte du bouton : le geste, ou le verrou de niveau.
function L.TexteBouton(geste)
    local v, requis, niveau = L.Verrouille()
    if v then return ARK_CRAFT.TexteVerrou("atelier", requis, niveau) end
    return geste
end

-- LE NIVEAU VERROUILLE LE BOUTON (voir cl_pont_slots.lua). Relu au dessin :
-- il se rouvre seul quand `ARK_Craft_Metiers` apporte le nouveau niveau.
function L.CanCraft()
    return L.matched ~= nil and L.matched.assez and not L.crafting
       and not L.Verrouille()
end

function L.CraftHint()
    return L.hint
end

-- ── Fabriquer ───────────────────────────────────────────────────────────────

local rappel = nil

--- Envoie la table au serveur. Le résultat arrive plus tard.
---
--- ON N'ATTEND PLUS UN DÉLAI POUR FAIRE JOLI. Le prototype relevait le coût,
--- patientait une demi-seconde, puis débitait sans revérifier — avec un stock
--- partagé par trois postes, c'est la fenêtre qu'il faut pour dépenser deux fois
--- le même minerai. Le serveur tranche d'un bloc ; l'attente, si on en veut une,
--- est une animation d'écran, pas un état de jeu.
--- L'ECRAN N'EST PAS JUGE. `matched` n'est que la DERNIERE reponse du serveur a
--- une pose passee : s'en servir comme autorisation, c'est refuser en silence
--- des tables que le serveur aurait acceptees — un apercu perdu par le
--- garde-fou reseau suffisait a rendre le bouton muet pour de bon.
---
--- Le serveur tranche deja tout : metier, poste, appariement, ressources. Et il
--- ne prend RIEN quand la combinaison est fausse. On lui laisse la decision.
local function GrilleVide()
    for i = 1, 9 do if L.grid[i] then return false end end
    return true
end

--- Pourquoi ce clic ne partira pas, ou nil s'il part.
function L.RaisonRefus()
    if L.crafting then
        return "Une fabrication est déjà en cours."
    end
    if GrilleVide() then
        return "Il n'y a rien sur la table."
    end
    do
        local v, requis, niveau = L.Verrouille()
        if v then return ARK_CRAFT.TexteVerrou("atelier", requis, niveau) end
    end
    local ok, reste = ARK_CRAFT.PeutFabriquer()
    if not ok then
        return string.format("Doucement — encore %.1f s.", reste)
    end
    return nil
end

--- Le chemin du bouton. Envoie, ou dit pourquoi il n'envoie pas.
---
--- @return boolean, string  false et le motif a afficher si rien n'est parti
function L.TenterCraft(cb)
    local motif = L.RaisonRefus()
    if motif then return false, motif end

    L.crafting = true
    rappel = cb
    ARK_CRAFT.Fabriquer("atelier", L.grid, ARK_CRAFT.Lot("atelier"))
    return true
end

--- Ancien nom, garde pour les appels existants.
function L.DoCraft(cb)
    return (L.TenterCraft(cb))
end

hook.Add("ARK_Craft_Resultat", "ArkAtelier_Resultat", function(r)
    L.crafting = false

    local cb = rappel
    rappel = nil
    if not cb then return end

    -- On traduit dans la forme que le rendu connaît déjà. `VueRecette` porte
    -- `name` : le rendu concatène ce champ, et le catalogue brut n'en a pas.
    -- Une recette qui vient d'être fabriquée est forcément connue.
    local rec = r.recette and ARK_CRAFT.VueRecette(r.recette, true) or nil
    -- LE REFUS POUR RESSOURCES N'A PAS DE TEXTE. Le serveur envoie la LISTE de
    -- ce qui manque plutot qu'une phrase — c'est ce qui permet de l'afficher
    -- traduit. Sans cette mise en mots, l'ecran affichait un message vide sur
    -- le seul refus que le joueur peut corriger lui-meme.
    local texte = r.texte
    if (texte == nil or texte == "") and r.etat == "manque" then
        local liste = L.MissingIngredients(r)
        texte = (#liste > 0) and ("Il te manque : " .. table.concat(liste, ", "))
                              or "Il te manque des ressources."
    end

        -- L'INDICE REMPLACE LA PHRASE VIDE.
        --
        --  « Rien ne se produit » est vrai mais inutile : le joueur le voyait
        --  deja. L'indice lui dit ce qui cloche — « il manque quelque chose »,
        --  « le fer perturbe », « la chauffe est trop forte » — sans jamais
        --  nommer la recette visee.
        --
        --  IL N'ARRIVE QUE SUR UNE VRAIE TENTATIVE. Refaire une combinaison
        --  deja essayee n'en produit aucun : le serveur ne la compte pas, et
        --  l'ecran affiche alors la phrase de depart.
        if r.etat == "inconnu" then
            local phrase = r.indice and ARK_CRAFT.TexteIndice(r.indice, r.charge, "atelier")
            if phrase then texte = phrase end
            if r.carnet_plein then
                texte = "Carnet plein. Abandonne une piste pour en ouvrir une autre."
            end
        end

    cb({
        -- L'ETAT BRUT. Sans lui, l'ecran ne sait pas distinguer une fabrication
        -- ratee — qui coute des ingredients — d'un refus qui ne prend rien, et
        -- affiche le panneau des pertes sur les deux.
        etat     = r.etat,
        manque   = r.manque,
        ok       = (r.etat == "reussi"),
        recipe   = rec,
        first    = r.premiere,
        upgrade  = (rec and rec.upgrade) or false,
        technique = (r.etat == "indisponible"),
        levelUp  = r.niveau ~= nil,
        rp       = texte,
        lost     = {},
        kept     = {},
        unknown  = (r.etat == "inconnu"),
        missing  = (r.etat == "manque"),
        faits    = r.faits,
        demande  = r.demande,
    })

    if r.etat == "reussi" then L.ClearGrid() end
end)

-- ── La colonne de gauche ────────────────────────────────────────────────────

--- Ce qu'on montre, selon le filtre. Uniquement ce que le joueur possède —
--- sauf l'onglet des recettes, qui montre TOUTES les recettes de l'Atelier.
--- Le meme decompte que `L.equipInv`, fait UNE fois pour tout le sac. Un filtre
--- d'equipement interrogeait `L.equipInv` pour chaque objet du catalogue, a chaque
--- image, et chaque question reparcourait le sac et la tenue.
local function Possedes()
    local n = {}
    if not ArkInventory or not ArkInventory.GetBag then return n end
    for _, d in pairs(ArkInventory.GetBag() or {}) do
        if d and d.item ~= nil then n[d.item] = (n[d.item] or 0) + (d.qty or 1) end
    end
    for _, id in pairs(ArkInventory.GetEquipment() or {}) do
        n[id] = (n[id] or 0) + 1
    end
    return n
end

function L.InvList()
    local out = {}
    local f = L.currentFilter

    if f == "crafts_connus" then
        -- TOUTES LES RECETTES DE L'ATELIER, des la premiere ouverture, les
        -- verrouillees comprises (marquees `verrou`, avec le niveau requis).
        -- Chacun ses recettes : celles de la Forge ou de l'Alchimie restent
        -- dans leur poste. Triees par palier puis par nom.
        for id, c in pairs(ARK_CRAFT.CATALOGUE) do
            if c.poste == "atelier" then
                local v, requis = ARK_CRAFT.Verrouillee(id, "atelier")
                local r = ARK_CRAFT.RecetteClient and ARK_CRAFT.RecetteClient(id)
                out[#out + 1] = { kind = "recipe", id = id, verrou = v, requis = requis or 1,
                                  palier = (ARK_CRAFT.PalierRecette and r and ARK_CRAFT.PalierRecette(r))
                                           or c.palier or 1 }
            end
        end
        table.sort(out, function(a, b)
            if a.palier ~= b.palier then return a.palier < b.palier end
            local ca, cb2 = ARK_CRAFT.CATALOGUE[a.id], ARK_CRAFT.CATALOGUE[b.id]
            return ((ca and ca.nom) or a.id) < ((cb2 and cb2.nom) or b.id)
        end)
        return out
    end

    if f == "cat_materiaux" then
        for _, id in ipairs(D.RESOURCE_ORDER) do
            local r = ARK_CRAFT.RES[id]
            if r and r.cat ~= "brute" and (E.stock[id] or 0) > 0
               and ARK_CRAFT.PosteUtilise("atelier", id) then
                out[#out + 1] = { kind = "res", id = id }
            end
        end
        return out
    end

    -- Les catégories d'équipement.
    local famille = {
        cat_hauts       = { "Vêtement" },
        cat_bas         = { "Vêtement" },
        cat_bottesgants = { "Bottes", "Gants" },
        cat_bagues      = { "Bague" },
        cat_colliers    = { "Collier" },
    }
    if famille[f] then
        local possedes = Possedes()
        for id, c in pairs(L.EquipInfo) do
            if (possedes[ARK_CRAFT.EQUIP[id] or id] or 0) > 0 then
                for _, t in ipairs(famille[f]) do
                    if c.type == t or (c.nom and string.find(c.nom, t)) then
                        out[#out + 1] = { kind = "equip", id = id }
                        break
                    end
                end
            end
        end
        table.sort(out, function(a, b) return a.id < b.id end)
        return out
    end

    -- Par défaut : ce qu'on porte ET que CE POSTE sait utiliser.
    --
    -- Le second test manquait, et la colonne montrait les soixante-quatorze
    -- ressources du sac — du bronze renforcé compris, qui ne sert qu'à la
    -- Forge. La liste vient du serveur, déduite des recettes réelles : elle
    -- ne se fonde ni sur le nom ni sur la catégorie, deux critères que
    -- vingt-deux ressources partagées entre postes prendraient en défaut.
    for _, id in ipairs(D.RESOURCE_ORDER) do
        if (E.stock[id] or 0) > 0 and ARK_CRAFT.PosteUtilise("atelier", id) then
            out[#out + 1] = { kind = "res", id = id }
        end
    end
    return out
end

--- Remet l'écran à zéro. Ne touche à RIEN côté serveur : l'ancien `Reset`
--- rechargeait un stock de démo depuis un fichier local.
function L.Reset()
    L.ClearGrid()
    L.currentFilter = "ressources"
    L.scrollRow = 0
    L.matched, L.hint, L.crafting = nil, nil, false
end

