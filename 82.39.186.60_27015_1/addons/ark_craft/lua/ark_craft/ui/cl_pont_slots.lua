-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/ui/cl_pont_slots.lua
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
--  LE PONT DES POSTES À EMPLACEMENTS (forge et alchimie)
--
--  Les deux écrans sont le même écran. Entre les deux fichiers livrés, deux
--  cent quatre-vingt-seize lignes sont identiques au caractère près, et cent
--  quarante-quatre de plus entre les deux logiques : mêmes emplacements, même
--  grille d'inventaire, même barre d'expérience, même infobulle. La forge est
--  l'alchimie plus un équipement, un bonus et un taux d'échec.
--
--  On écrit donc le pont UNE fois, et chaque poste l'instancie avec ce qui le
--  distingue. Corriger un défaut d'affichage le corrige des deux côtés — c'est
--  tout l'intérêt, et c'est ce qui n'existait pas dans la livraison.
--
--  Comme pour l'atelier : rien n'est décidé ici. L'écran pose des choses sur des
--  emplacements, demande au serveur ce que ça donne, et affiche la réponse.
-- ============================================================================

if not CLIENT then return end

ARK_CRAFT = ARK_CRAFT or {}

--- Construit le pont d'un poste à emplacements.
---
---  `poste`   : "forge" ou "alchimie".
---  `G`       : la table globale que l'écran lit (`ArkForge`, `ArkAlchimie`).
---  `noms`    : les noms que CET écran donne à ses réglages, dans l'ordre du
---              poste. L'écran de la forge dit `L.temperature` et `L.work` ;
---              celui de l'alchimie dit `L.heat` et `L.duration`. Le protocole,
---              lui, n'en connaît qu'un seul jeu.
function ARK_CRAFT.MonterPontSlots(poste, G, noms)
    local P = ARK_CRAFT.POSTES[poste]
    if not P then return end

    G.Data  = G.Data or {}
    G.Logic = G.Logic or {}

    local D = G.Data
    local L = G.Logic
    local E = ARK_CRAFT.Etat

    -- ── Les listes de réglages, sous le nom qu'attend l'écran ───────────────
    for i, cle in ipairs(P.reglages_ordre or {}) do
        local vu = noms.listes and noms.listes[i]
        if vu then D[vu] = P.reglages[cle] end
    end

    if poste == "forge" then
        D.BOOSTER_ID    = P.bonus_res
        D.BOOSTER_BONUS = P.bonus_points
    end

    -- Les onglets, quand le poste en déclare. L'écran d'alchimie les lit dans
    -- ses données ; celui de la forge a les siens écrits dans son rendu.
    --
    -- Il faut les traduire : la livraison écrivait `icon` et `itemIds`, le
    -- catalogue dit `icone` et `objets`. Une seule table de vérité, et la
    -- traduction se fait ici plutôt que d'entretenir deux orthographes.
    local filtres = ARK_CRAFT.FILTRES and ARK_CRAFT.FILTRES[poste]
    if filtres then
        D.FILTERS = {}
        for i, f in ipairs(filtres) do
            D.FILTERS[i] = {
                id = f.id, label = f.label,
                icon = f.icone, itemIds = f.objets,
            }
        end
    end

    -- ── Le catalogue d'objets, sous la forme que l'écran connaît ────────────
    --
    --  L'écran lit `L.Items[id].label` et `.iconSrc`. On le construit une fois
    --  depuis le registre partagé, plutôt que d'embarquer une deuxième
    --  description des mêmes objets.
    L.Items = {}
    for id, r in pairs(ARK_CRAFT.RES) do
        L.Items[id] = {
            label = r.label, iconSrc = r.icone, rarity = r.rarete,
            type = r.util, util = r.util,
            kind = (r.cat == "brute") and "res" or r.cat,
        }
    end
    for id, c in pairs(ARK_CRAFT.CATALOGUE) do
        if c.palier and not L.Items[id] then
            L.Items[id] = { label = c.nom, iconSrc = c.icone,
                            rarity = c.rarete, kind = "equip" }
        end
    end

    -- `L.RecipeById` est posé plus bas, une fois `L.discovered` disponible :
    -- le nom d'une recette dépend de ce que le joueur a découvert.

    -- LES ÉCRANS LISENT `r.output.id` — l'icône du produit d'une recette
    -- connue, dans la colonne de gauche et dans l'aperçu. Le catalogue ne porte
    -- pas ce champ : on le pose ici, une fois.
    --
    -- `id` SUFFIT, ET CE N'EST PAS UN SECRET. Dans toute la donnée livrée,
    -- l'identifiant d'une recette EST celui de son produit — et le produit
    -- d'une recette découverte s'affiche de toute façon par son nom. Ce qui
    -- reste secret, c'est la COMBINAISON, et elle n'est pas ici.
    for id, c in pairs(ARK_CRAFT.CATALOGUE) do
        c.output = c.output or { id = id, qty = 1 }
    end

    -- ── L'état ─────────────────────────────────────────────────────────────

    L.slots         = {}
    L.currentFilter = "ressources"
    L.scrollRow     = 0
    L.matched       = nil
    L.crafting      = false
    L.hint          = nil

    L.resources = setmetatable({}, {
        __index = function(_, k) return E.stock[k] or 0 end,
    })

    L.discovered = setmetatable({}, {
        -- Toute recette du catalogue est « connue » (16 septembre 2026).
        __index = function(_, k) return ARK_CRAFT.Connue(k) or nil end,
    })

    -- ── Les recettes, DANS LA FORME QUE L'ECRAN LIT ────────────────────────
    --
    --  Le catalogue écrit `nom`, l'écran lit `name` : rendre le catalogue brut
    --  donnait le tooltip « nil » de la Forge. On adapte ici, au bord, parce
    --  que `sh_craft_catalogue.lua` est un fichier GENERE dont on ne touche
    --  pas le schéma.
    --
    --  Vue construite À LA DEMANDE et gardée en cache : ces tables sont lues
    --  dans des chemins de rendu (OPTIMISATION.md §2 — zéro allocation par
    --  frame).
    --
    --  Le cache se refait sur DEUX signaux. La découverte d'une recette par le
    --  joueur — et pour elle seule. Et la génération des noms, qui vide tout :
    --  `ArkItemConfig` se charge APRÈS `ark_craft`, donc une vue fabriquée
    --  avant lui garderait « Objet inconnu » pour le reste de la session.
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

    L.equipInv = setmetatable({}, {
        __index = function(_, k)
            if not ArkInventory or not ArkInventory.GetBag then return 0 end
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

    L.xp = setmetatable({}, {
        __index = function(_, k)
            local m = E.metiers[poste]
            if not m then return k == "level" and 1 or 0 end
            if k == "current"  then return m.xp end
            if k == "required" then return m.seuil end
            if k == "level"    then return m.niveau end
            return 0
        end,
    })

    -- ── Traduire la pose vers le protocole ─────────────────────────────────

    --- Assemble ce qui est posé dans la forme que la couche réseau écrit.
    ---
    --- L'écran range tout à plat dans `L.slots` ; le protocole distingue les
    --- emplacements fixes, les emplacements libres et l'équipement. La
    --- traduction est ici, une fois.
    local function Pose()
        local p = { slots = {}, libres = {}, reglages = {} }

        for _, nom in ipairs(P.slots or {}) do p.slots[nom] = L.slots[nom] end
        for _, nom in ipairs(P.libres or {}) do p.libres[nom] = L.slots[nom] end

        if P.slot_equip then
            local c = L.slots[P.slot_equip]
            p.equipement = c and c.equip or nil
        end
        if P.slot_bonus then
            p.bonus = L.slots[P.slot_bonus] ~= nil
        end

        for i, cle in ipairs(P.reglages_ordre or {}) do
            local vu = noms.champs and noms.champs[i]
            p.reglages[cle] = vu and L[vu] or nil
        end
        return p
    end

    L.Pose = Pose

    local function Reevaluer()
        L.matched, L.hint = nil, nil

        local vide = true
        for _ in pairs(L.slots) do vide = false break end
        if vide then return end

        ARK_CRAFT.DemanderApercu(poste, Pose())
    end

    L.Reevaluer = Reevaluer

    -- ── Poser et retirer ───────────────────────────────────────────────────

    function L.AvailableQty(resId)
        local n = E.stock[resId] or 0
        for _, c in pairs(L.slots) do
            if c and c.res == resId then n = n - (c.n or 1) end
        end
        return n
    end

    --- @return boolean, string  false et le motif a montrer au joueur
    function L.PlaceResource(slot, resId)
        if L.crafting then return false, "Une fabrication est déjà en cours." end
        if not slot then return false, "Cet emplacement n'existe pas." end

        local c = L.slots[slot]
        if c and c.equip then
            return false, "Cet emplacement porte un équipement."
        end
        if L.AvailableQty(resId) <= 0 then
            local info = ARK_CRAFT.RES[resId]
            return false, string.format("Tu n'as plus de %s disponible.",
                (info and info.label) or resId)
        end

        if c and c.res == resId then
            c.n = (c.n or 1) + 1
        else
            L.slots[slot] = { res = resId, n = 1 }
        end
        Reevaluer()
        return true
    end

    --- Ajoute ou retire des unités sur un emplacement déjà occupé.
    function L.AddSlotQty(slot, delta)
        if L.crafting then return false end
        local c = L.slots[slot]
        if not c or not c.res then return false end

        if delta > 0 and L.AvailableQty(c.res) <= 0 then return false end

        c.n = (c.n or 1) + delta
        if c.n <= 0 then L.slots[slot] = nil end
        Reevaluer()
        return true
    end

    function L.RemoveSlot(slot)
        if L.crafting then return false end
        if not L.slots[slot] then return false end
        L.slots[slot] = nil
        Reevaluer()
        return true
    end

    function L.ClearSlots()
        L.slots = {}
        Reevaluer()
    end

    --- Est-ce un équipement ? Sert à l'écran pour choisir l'emplacement.
    ---
    --- ON NE LIT PAS `palier`. Dans le catalogue, `palier` est le RANG d'une
    --- recette, pas une marque d'équipement : `manche_renforce` est un matériau
    --- de l'Atelier, et il porte `palier = 1` comme tout craft de rang 1. La
    --- Forge refusait donc de le laisser tomber dans l'Additif — sans un mot —
    --- et `katana_t1` devenait impossible. Sept recettes de Forge tombaient
    --- ainsi, sur quatre matériaux : `manche_renforce`, `pierre_taillee`,
    --- `tissu_renforce`, `plaque_osseuse`.
    ---
    --- L'AUTORITE, C'EST `ARK_CRAFT.EQUIP` : la table qui traduit une clé
    --- d'artisanat vers un objet du sac. Un identifiant qui n'y figure pas
    --- n'est pas un équipement. `NatureSortie`, dix lignes plus bas dans ce
    --- même fichier, s'y référait déjà correctement.
    function L.IsEquip(id)
        -- Une ressource déclarée n'est jamais un équipement.
        if ARK_CRAFT.RES and ARK_CRAFT.RES[id] then return false end
        return (ARK_CRAFT.EQUIP and ARK_CRAFT.EQUIP[id]) and true or false
    end

    function L.IsUpgrade()
        return P.slot_equip and L.slots[P.slot_equip] ~= nil or false
    end

    --- @return boolean, string  false et le motif a montrer au joueur
    function L.PlaceEquip(equipId)
        if L.crafting then return false, "Une fabrication est déjà en cours." end
        if not P.slot_equip then
            return false, "Ce poste n'améliore pas d'équipement."
        end
        if (L.equipInv[equipId] or 0) <= 0 then
            return false, "Tu n'as pas cet équipement."
        end

        L.slots[P.slot_equip] = { equip = ARK_CRAFT.EQUIP[equipId] or equipId,
                                  source = equipId }
        Reevaluer()
        return true
    end

    --- @return boolean, string  false et le motif a montrer au joueur
    function L.PlaceBooster()
        if L.crafting then return false, "Une fabrication est déjà en cours." end
        if not P.slot_bonus then return false, "Ce poste n'a pas de bonus." end
        if (E.stock[P.bonus_res] or 0) <= 0 then
            local info = ARK_CRAFT.RES[P.bonus_res]
            return false, string.format("Tu n'as pas de %s.",
                (info and info.label) or P.bonus_res)
        end

        L.slots[P.slot_bonus] = { res = P.bonus_res, n = 1 }
        Reevaluer()
        return true
    end

    -- ── LE DEPOT, EN UN SEUL ENDROIT ───────────────────────────────────────
    --
    --  Les ecrans decidaient eux-memes quoi accepter sur quel emplacement, et
    --  ils ne rendaient rien quand ils refusaient : le joueur voyait sa piece
    --  revenir dans le sac sans savoir pourquoi. C'est comme ca que le refus de
    --  `manche_renforce` sur l'Additif est reste invisible.
    --
    --  Un seul chemin, un motif a chaque refus.

    --- Depose ce qui est glisse sur l'emplacement `sn`.
    ---
    --- @param sn    string  la cle d'emplacement rendue par l'ecran
    --- @param objet table   { kind = "res"|"equip", id = <identifiant> }
    --- @return boolean, string  false et le motif a afficher
    function L.Deposer(sn, objet)
        if not sn then return false end          -- hors de tout emplacement
        if not istable(objet) or not objet.id then return false end

        local id = objet.id

        if sn == P.slot_equip then
            if not L.IsEquip(id) then
                return false, "Cet emplacement ne reçoit qu'un équipement à améliorer."
            end
            return L.PlaceEquip(id)
        end

        if sn == P.slot_bonus then
            if id ~= P.bonus_res then
                local info = ARK_CRAFT.RES[P.bonus_res]
                return false, string.format("Seule %s se pose ici.",
                    (info and info.label) or P.bonus_res)
            end
            return L.PlaceBooster()
        end

        -- Un emplacement de matiere.
        if L.IsEquip(id) then
            return false, "Un équipement ne se pose pas dans un emplacement de matière."
        end
        return L.PlaceResource(sn, id)
    end

    --- Remplit les emplacements depuis une recette connue. NE FABRIQUE PAS.
    -- TOUTE RECETTE DU CATALOGUE SE CONSULTE, verrouillee ou non : le clic
    -- remplit les emplacements et les reglages, le bouton dit ensuite s'il
    -- manque le niveau.
    function L.AutoPlace(r)
        local id = r and (r.id or r)
        if not id or not ARK_CRAFT.CATALOGUE[id] then return false end
        ARK_CRAFT.DemanderCombinaison(id)
        return true
    end

    hook.Add("ARK_Craft_Combinaison", "ArkCraft_Remplir_" .. poste,
        function(id, p, pose)
            if p ~= poste then return end

            L.slots = {}
            for _, nom in ipairs(P.slots or {}) do L.slots[nom] = pose.slots[nom] end
            for _, nom in ipairs(P.libres or {}) do L.slots[nom] = pose.libres[nom] end
            if P.slot_equip and pose.equipement then
                L.slots[P.slot_equip] = { equip = pose.equipement }
            end

            for i, cle in ipairs(P.reglages_ordre or {}) do
                local vu = noms.champs and noms.champs[i]
                if vu then L[vu] = pose.reglages[cle] end
            end

            Reevaluer()
        end)

    -- ── Ce que le serveur répond ───────────────────────────────────────────

    hook.Add("ARK_Craft_Apercu", "ArkCraft_Apercu_" .. poste, function(a)
        -- L'aperçu ne concerne QUE l'écran ouvert : deux ponts branchés sur le
        -- même signal écriraient l'un par-dessus l'autre.
        if E.poste ~= poste then return end

        if not a.trouve then
            L.matched, L.hint = nil, a.indice
            return
        end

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

    function L.FindMatch() return L.matched end

    function L.HasIngredients(r) return (r and r.assez) and true or false end

    function L.MissingIngredients(r)
        local out = {}
        for _, m in ipairs((r and r.manque) or {}) do
            local info = ARK_CRAFT.RES[m.res]
            out[#out + 1] = string.format("%s ×%d",
                (info and info.label) or m.res, m.n)
        end
        return out
    end

    --- La recette posee est-elle au-dessus du niveau du metier ?
    --- @return boolean verrouillee, number requis, number niveau
    function L.Verrouille()
        local m = L.matched
        if not m or not m.id then return false, 1, 1 end
        local v, requis = ARK_CRAFT.Verrouillee(m.id, poste)
        return v, requis or 1, ARK_CRAFT.NiveauMetier(poste)
    end

    --- Le texte du bouton : le geste, ou le verrou de niveau.
    function L.TexteBouton(geste)
        local v, requis, niveau = L.Verrouille()
        if v then return ARK_CRAFT.TexteVerrou(poste, requis, niveau) end
        return geste
    end

    -- LE NIVEAU VERROUILLE LE BOUTON. Le serveur refuse de toute facon, mais
    -- un bouton actif sur une recette hors de portee promet ce qu'il ne tient
    -- pas. Il se rouvre seul a la montee de niveau : `ARK_Craft_Metiers`
    -- arrive apres chaque fabrication, et cette fonction relit l'etat au dessin.
    function L.CanCraft()
        return L.matched ~= nil and L.matched.assez and not L.crafting
           and not L.Verrouille()
    end

    function L.CraftHint() return L.hint end

    -- ── Fabriquer ──────────────────────────────────────────────────────────
    --
    --  L'ECRAN N'EST PAS JUGE. Il ne connait pas les recettes, il ne connait
    --  pas le stock a l'instant du clic, et son apercu est une REPONSE du
    --  serveur a une pose passee. Le faire trancher, c'est lui faire refuser
    --  des poses que le serveur aurait acceptees.
    --
    --  C'est ce qui est arrive. Les boutons de reglage — temperature, travail,
    --  chaleur, duree — posaient leur valeur puis appelaient `checkRecipe`, qui
    --  ne demande RIEN au serveur. Une pose complete dont le dernier geste
    --  etait un reglage n'etait donc jamais soumise a l'appariement : l'apercu
    --  restait sur le refus d'avant, `matched` restait nil, et le bouton
    --  avalait le clic SANS UN MOT. `piece_or` — or, charbon, Faible, Piece —
    --  se pose exactement dans cet ordre.
    --
    --  On renverse : le client envoie des que la pose n'est pas vide, et c'est
    --  le serveur qui dit non. Il le disait deja — metier, poste, appariement,
    --  ressources — et il ne prend rien quand la combinaison est fausse.
    --
    --  IL RESTE TROIS REFUS LOCAUX, et ils ne recouvrent aucune regle de jeu :
    --  une fabrication deja en vol, une table vide, un clic trop rapproche pour
    --  le garde-fou reseau. Les trois se disent a voix haute.

    local rappel = nil

    local function PoseVide()
        for _, c in pairs(L.slots) do if c then return false end end
        return true
    end

    --- Pourquoi ce clic ne partira pas, ou nil s'il part.
    function L.RaisonRefus()
        if L.crafting then
            return "Une fabrication est déjà en cours."
        end
        if PoseVide() then
            return "Il n'y a rien sur la table."
        end
        do
            local v, requis, niveau = L.Verrouille()
            if v then return ARK_CRAFT.TexteVerrou(poste, requis, niveau) end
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
        ARK_CRAFT.Fabriquer(poste, Pose(), ARK_CRAFT.Lot(poste))
        return true
    end

    --- Ancien nom, garde pour les appels existants. Ne verifie plus `matched` :
    --- c'etait la porte qui se fermait en silence.
    function L.DoCraft(cb)
        return (L.TenterCraft(cb))
    end

    hook.Add("ARK_Craft_Resultat", "ArkCraft_Resultat_" .. poste, function(r)
        if E.poste ~= poste then return end

        L.crafting = false
        local cb = rappel
        rappel = nil
        if not cb then return end

        -- `VueRecette` porte `name` : le rendu concatène ce champ, et le
        -- catalogue brut n'en a pas — c'est le tooltip « nil » de la Forge.
        -- Une recette qu'on vient de produire est forcément connue.
        local rec = r.recette and ARK_CRAFT.VueRecette(r.recette, true) or nil

        -- LE REFUS POUR RESSOURCES N'A PAS DE TEXTE. Le serveur envoie la LISTE
        -- de ce qui manque plutot qu'une phrase — c'est ce qui permet de
        -- l'afficher traduit. Sans cette mise en mots, l'ecran affichait un
        -- message vide sur le seul refus que le joueur peut corriger lui-meme.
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
            local phrase = r.indice and ARK_CRAFT.TexteIndice(r.indice, r.charge, poste)
            if phrase then texte = phrase end
            if r.carnet_plein then
                texte = "Carnet plein. Abandonne une piste pour en ouvrir une autre."
            end
        end

        cb({
            -- L'ETAT BRUT. Sans lui, l'ecran ne sait pas distinguer une forge
            -- ratee — qui coute des ingredients — d'un refus qui ne prend rien,
            -- et affiche le panneau des pertes sur les deux.
            etat      = r.etat,
            manque    = r.manque,
            ok        = (r.etat == "reussi"),
            recipe    = rec,
            first     = r.premiere,
            upgrade   = (rec and rec.upgrade) or false,
            technique = (r.etat == "indisponible"),
            levelUp = r.niveau ~= nil,
            rp      = texte,
            lost    = {}, kept = {},
            unknown = (r.etat == "inconnu"),
            missing = (r.etat == "manque"),
            faits   = r.faits,
            demande = r.demande,
        })

        if r.etat == "reussi" then L.ClearSlots() end
    end)

    -- ── La colonne de gauche ───────────────────────────────────────────────

    -- ── LES DEUX SORTES DE FILTRE ───────────────────────────────────────
    --
    --  Un filtre d'INVENTAIRE montre ce que le joueur porte. Un filtre de
    --  RECETTES montre ce qu'il sait fabriquer. Les deux se ressemblent a
    --  l'ecran et n'ont rien a voir.
    --
    --  `L.InvList` n'avait que DEUX branches : « recettes connues », et un
    --  defaut qui rendait le stock. Les quatre autres onglets de la Forge —
    --  Alliages, Composants, Katanas, Armures — et les six de l'Alchimie
    --  tombaient donc tous dans ce defaut : cliquer sur « Katanas » affichait
    --  la meme colonne de minerais que « Ressources ». Aucune erreur, aucun
    --  message : un repli silencieux.
    --
    --  ON NE REVIENT JAMAIS AUX RESSOURCES depuis un filtre de recettes. Une
    --  categorie vide affiche qu'elle est vide.

    --- Ce que produit une recette : `res` + categorie, ou `equip` + emplacement.
    ---
    --- On lit la SORTIE REELLE — `sortie.res` pour une ressource, l'entree F4
    --- pour un equipement — et jamais le nom de la recette. « Katana » se
    --- reconnait a `equipable == "arme"`, pas a ses six lettres.
    local function NatureSortie(id)
        local c = ARK_CRAFT.CATALOGUE[id]
        if not c then return nil end

        -- Un equipement : le catalogue lui donne un palier, et la table de
        -- traduction un identifiant de sac.
        local f4 = ARK_CRAFT.EQUIP and ARK_CRAFT.EQUIP[id]
        if f4 then
            local cfg = istable(ArkItemConfig) and ArkItemConfig[f4]
            return "equip", cfg and cfg.equipable or nil
        end

        -- Sinon c'est une ressource : sa categorie vient du registre.
        local r = ARK_CRAFT.RES and ARK_CRAFT.RES[id]
        return "res", r and r.cat or nil
    end

    --- Les filtres de RECETTES de ce poste, et ce qu'ils retiennent.
    ---
    --- La Forge se deduit de la sortie ; l'Alchimie a ses listes ecrites dans
    --- le catalogue partage (`FILTRES.alchimie[].objets`), et on les respecte
    --- plutot que d'en inventer d'autres.
    local FILTRES_RECETTES = {}
    do
        if poste == "forge" then
            FILTRES_RECETTES = {
                katanas    = function(id) local k, d = NatureSortie(id)
                                          return k == "equip" and d == "arme" end,
                armures    = function(id) local k, d = NatureSortie(id)
                                          return k == "equip" and (d == "haut" or d == "bas") end,
                alliages   = function(id) local k, d = NatureSortie(id)
                                          return k == "res" and d == "alliage" end,
                composants = function(id) local k, d = NatureSortie(id)
                                          return k == "res" and d == "composant" end,
            }
        end

        -- Les onglets declares en donnees, quel que soit le poste.
        for _, f in ipairs((ARK_CRAFT.FILTRES and ARK_CRAFT.FILTRES[poste]) or {}) do
            if istable(f.objets) and #f.objets > 0 then
                local dedans = {}
                for _, id in ipairs(f.objets) do dedans[id] = true end
                FILTRES_RECETTES[f.id] = function(id) return dedans[id] == true end
            end
        end
    end

    L.FILTRES_RECETTES = FILTRES_RECETTES

    --- Ce filtre montre-t-il des recettes ?
    function L.EstFiltreRecettes(f)
        return FILTRES_RECETTES[f or L.currentFilter] ~= nil
    end

    --- Le message a afficher quand la colonne est vide, ou nil.
    -- liste : celle que l'ecran a deja construite pour cette image (frameData) ;
    -- sans elle, on la refait. Evite de trier deux fois la meme liste par image.
    function L.MessageListe(liste)
        if not L.EstFiltreRecettes() then return nil end
        if #(liste or L.InvList()) > 0 then return nil end
        return "Aucune recette dans cette catégorie"
    end

    --- Les recettes CONNUES de ce poste qui entrent dans un filtre.
    -- TOUTES LES RECETTES DU POSTE, des la premiere ouverture : les verrouillees
    -- aussi, marquees `verrou` avec le niveau requis. Triees par palier puis
    -- par nom, pour que ce qui est fabricable vienne d'abord.
    local function RecettesDuFiltre(garde)
        local out = {}
        for id, c in pairs(ARK_CRAFT.CATALOGUE) do
            if c.poste == poste and garde(id) then
                local v, requis = ARK_CRAFT.Verrouillee(id, poste)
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

    function L.InvList()
        local f = L.currentFilter

        if f == "recettes_connues" or f == "crafts_connus" then
            return RecettesDuFiltre(function() return true end)
        end

        -- UN FILTRE DE RECETTES REND DES RECETTES, ou rien. Jamais le stock.
        local garde = FILTRES_RECETTES[f]
        if garde then return RecettesDuFiltre(garde) end

        -- Filtre d'inventaire : ce que le joueur possede ET que CE POSTE sait
        -- utiliser. La liste vient du serveur, deduite des recettes reelles.
        local out = {}
        for id, q in pairs(E.stock) do
            if q > 0 and ARK_CRAFT.PosteUtilise(poste, id) then
                out[#out + 1] = { kind = "res", id = id }
            end
        end
        table.sort(out, function(a, b)
            local ra, rb = ARK_CRAFT.RES[a.id], ARK_CRAFT.RES[b.id]
            return ((ra and ra.label) or a.id) < ((rb and rb.label) or b.id)
        end)
        return out
    end

    function L.Reset()
        L.slots = {}
        L.currentFilter = "ressources"
        L.scrollRow = 0
        L.matched, L.hint, L.crafting = nil, nil, false
        for _, vu in ipairs(noms.champs or {}) do L[vu] = nil end
    end

    return L
end

