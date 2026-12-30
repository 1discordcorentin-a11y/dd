-- oink.industries
-- lua source: addons/ark_personnage/lua/ark_personnage/sh_perso_arbres.lua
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

-- ARK_ARBRES — l'ordre des noeuds, et rien d'autre.
--
-- POURQUOI CE FICHIER EXISTE
-- ==========================
-- Le nouveau menu parle en EMPLACEMENTS : « nature, rangee 1, colonne 0 ». Les
-- configs, elles, ne parlent qu'en CLES : « katon_boule_feu ». Rien, dans tout
-- le depot, ne relie les deux — et rien ne dit non plus dans quel ORDRE poser
-- les techniques d'un arbre.
--
-- Ce qui en tenait lieu jusqu'ici : les cinq menus rangeaient les noeuds par
-- RANG, avec des ancres de position codees en dur, et quatre des six triaient
-- SANS DEPARTAGE. La source etant un `pairs()`, deux techniques de meme rang
-- pouvaient echanger de place d'une session a l'autre : on ameliorait un noeud
-- et c'est un autre qui montait au rechargement.
--
-- Un ordre STABLE est donc le prealable a tout le reste : le serveur ne peut
-- valider un emplacement que s'il le resout vers la meme cle que le client.
--
-- LA REGLE
-- ========
-- On ne trie pas des techniques : on trie des CHAINES. Chaque arbre est un
-- graphe de prerequis (prereq_jutsu), et une chaine est un parcours de ce
-- graphe depuis une racine. Les chaines se rangent par :
--
--   1. le RANG de leur racine      (E avant D avant C...) — l'entree de l'arbre
--   2. la LONGUEUR, decroissante   — la voie principale avant ses branches
--   3. le NOM de la racine         — le departage final, qui rend l'ordre TOTAL
--
-- et a l'interieur d'une chaine, par profondeur. Aucun pairs() ne subsiste dans
-- le resultat : deux chargements rendent la meme liste, sur le serveur comme
-- sur le client.
--
-- Mesure faite sur les six arbres avant d'ecrire la regle : nature rend bien
-- 5 + 4 (la voie E-D-C-B-S puis sa branche), classe rend le passif puis la
-- chaine D-C-B-S, kekkei genkai une seule chaine de 5. C'est exactement la
-- lecture de la maquette.
--
-- CE QU'IL NE FAIT PAS
-- ====================
-- Il ne place rien a l'ecran. La grille est l'affaire du menu, qui la genere
-- depuis le nombre d'entrees ; ici on ne rend qu'une LISTE.
ARK_ARBRES = ARK_ARBRES or {}
local M = ARK_ARBRES

-- Le rang A existe (Jikuton, Fuma, Yamanaka, deux taijutsu) et se place entre B
-- et S. SS et SSS aussi : uchiha_susano_parfait, et une technique cachee de
-- Shinobu. Un rang inconnu part en fin de liste plutot que de tout casser.
local RANG = { E = 1, D = 2, C = 3, B = 4, A = 5, S = 6, SS = 7, SSS = 8 }
local RANG_INCONNU = 99

-- LES SIX SOURCES.
--
-- On les designe par le NOM de leur globale et pas par une reference : ce
-- fichier peut se charger avant elles, et une reference prise trop tot serait
-- figee a nil. Tout est resolu a la demande (voir Entrees).
local SOURCES = {
    nature   = { globale = "JUTSU_SKILL_TREES" },
    kg       = { globale = "ARK_KEKKEI_GENKAI_TREES" },
    clan     = { globale = "ARK_CLANS", champ = "jutsu_tree" },
    classe   = { globale = "CLASS_SKILL_TREES", champ = "jutsus" },
    taijutsu = { globale = "TAIJUTSU_TREE", plat = true },
    kenjutsu = { globale = "KENJUTSU_TREE", plat = true, aussi = "KENJUTSU_EXPERT_TREE" },
    -- 12/12/2026 : troisieme art (ark_bukijutsu). Ses niveaux vivent dans la table du kenjutsu.
    bukijutsu = { globale = "BUKIJUTSU_TREE", plat = true },
    -- Les heritages (ark_heritages) : un arbre au format clan, bati a la demande
    -- depuis SUB_JUTSU_TREE. Il s'affiche dans l'onglet Clan d'un porteur sans clan.
    heritage = { globale = "ARK_HERITAGES", champ = "jutsu_tree" },
}

-- CE QUI NE S'AFFICHE PAS, ET POURQUOI CHAQUE EXCLUSION EST LEGITIME.
--
--  · clan `hidden` : les huit techniques de Shinobu sont cachees ET refusees
--    par le serveur avec un score d'exploit. L'intention est nette, on la suit.
--  · taijutsu categorie « Portes » : les huit Portes sont une progression a
--    part — le reset d'arbre les epargne explicitement, elles ne sont donc pas
--    dans l'arbre.
--
-- EN REVANCHE ON N'EXCLUT PLUS :
--  · les sept taijutsu masques par une liste en dur du menu : le serveur les
--    accepte, l'interdiction n'etait QUE graphique. Les cacher n'a jamais rien
--    protege, et la grille generee n'a plus la contrainte des cinq ancres qui
--    avait motive cette liste.
-- ET ON EXCLUT AUSSI, POUR UNE RAISON MESUREE :
--  · les kenjutsu marques hide_from_inventory. Je les avais rentres en pensant
--    que leur exclusion etait graphique, comme celle des taijutsu masques. Elle
--    ne l'est pas : le serveur les REFUSE (sv_kenjutsu_handler), donc les
--    proposer ne produisait qu'un noeud qui monte puis retombe six secondes plus
--    tard. Un bouton qui ne peut pas aboutir n'a rien a faire a l'ecran.
--    (Les trois kenjutsu experts ne portent plus ce drapeau : ils sont marques
--    `expert` et suivent la regle de la voie, ci-dessous.)
-- CE QUI N'EST PAS A SOI NE SE MONTRE PAS.
--
-- Les Portes s'octroient par l'admin, les techniques de clan cachees n'existent
-- que pour certains clans — et les techniques d'expert, taijutsu comme
-- kenjutsu, ne s'affichent que pour ceux qui ont la voie.
--
-- POURQUOI LES CACHER PLUTOT QUE LES VERROUILLER : un noeud grise au milieu de
-- l'arbre laisse croire a une progression bloquee, et invite a demander comment
-- l'ouvrir. Une branche qu'on ne voit pas ne pose pas la question.

-- UNE VOIE PAR ARBRE. Le champ `expert` existe dans le taijutsu ET dans le
-- kenjutsu, mais ce ne sont pas les memes voies : un expert en taijutsu ne doit
-- pas voir s'ouvrir la branche experte du kenjutsu. Resolu a la demande par le
-- NOM de la globale, pour la meme raison que SOURCES.
local VOIES = {
    taijutsu = "ARK_TAI_EXPERT",
    kenjutsu = "ARK_KEN_EXPERT",
}

local function Retenue(vue, e, cle)
    if not istable(e) then return false end
    if vue == "clan" and e.hidden then return false end
    if vue == "taijutsu" and e.category == "Portes" then return false end
    -- `hide_from_inventory` RETIRE une technique du jeu, quel que soit l'arbre.
    -- Le test etait borne au kenjutsu ; l'ancienne Voie du Fer des sub-jutsus
    -- passait donc au travers (28 septembre). Rien d'autre ne porte ce drapeau,
    -- generaliser ne cache donc rien qui etait visible hier.
    if e.hide_from_inventory then return false end
    -- `dev` sur un arbre de nature : technique en essai, que le serveur refuse a
    -- l'achat (Ark_UpgradeJutsu). C'est le mode dev des natures V2 (ark_natures_v2),
    -- ou seuls les personnages d'equilibrage les ont. Aucune technique de nature ne
    -- portait ce drapeau avant le 04/12 : rien de visible hier ne disparait.
    if vue == "nature" and e.dev then return false end
    if e.expert and CLIENT then
        local module = VOIES[vue] and _G[VOIES[vue]]
        local voie = istable(module) and module.Autorise(LocalPlayer())
        -- CE QU'ON POSSEDE RESTE VISIBLE, meme si la voie est refermee. Sans
        -- ca, retirer la voie a quelqu'un ferait disparaitre de son arbre des
        -- techniques qu'il garde et qu'il lance encore en combat : il les
        -- verrait dans sa barre sans les trouver nulle part.
        local acquise = ARK_PERSO and ARK_PERSO.Etat
            and (ARK_PERSO.Etat.Niveau(vue, cle) or 0) > 0
        if not voie and not acquise then return false end
    end
    return true
end

local cacheEntrees = {}

-- Les entrees brutes d'un arbre. `sous` est l'element, la famille, le clan ou
-- la classe ; nil pour les arbres plats (taijutsu, kenjutsu).
--
-- LE RESULTAT SE GARDE. Cette fonction batit une table et une fermeture, puis
-- parcourt l'arbre entier ; l'ecran l'appelle une fois PAR NOEUD et PAR IMAGE.
-- Sur l'arbre taijutsu (12 noeuds, 20 entrees) cela faisait 12 tables, 12
-- fermetures et 240 iterations a chaque image — de quoi nourrir le ramasse-
-- miettes pour rien. Les configs ne bougent pas en cours de partie.
function M.Entrees(vue, sous)
    local ck = tostring(vue) .. "\1" .. tostring(sous)
    local garde = cacheEntrees[ck]
    if garde ~= nil then
        if garde == false then return nil end
        return garde
    end
    local calcule = M.Calculer(vue, sous)
    -- `false` memorise l'ABSENCE : sans ca, un arbre inexistant serait recalcule
    -- a chaque image, ce qui est justement le cas d'un joueur sans clan.
    -- SAUF pour un heritage : son arbre se bati depuis SUB_JUTSU_TREE, qui peut ne
    -- pas encore etre charge a la toute premiere lecture. Memoriser l'absence le
    -- ferait disparaitre jusqu'a la reconnexion.
    if not calcule and vue == "heritage" then return nil end
    cacheEntrees[ck] = calcule or false
    return calcule
end

function M.Calculer(vue, sous)
    local src = SOURCES[vue]
    if not src then return nil end
    local racine = _G[src.globale]
    if not istable(racine) then return nil end

    local out, vide = {}, true
    local function verser(t)
        if not istable(t) then return end
        for cle, e in pairs(t) do
            if Retenue(vue, e, cle) then out[cle] = e vide = false end
        end
    end

    if src.plat then
        verser(racine)
        if src.aussi then verser(_G[src.aussi]) end
    else
        local branche = racine[sous]
        if not istable(branche) then return nil end
        verser(src.champ and branche[src.champ] or branche)
    end
    if vide then return nil end
    return out
end

local function RangDe(e)
    return RANG[tostring(e and e.rank or "")] or RANG_INCONNU
end

-- Decoupe l'arbre en chaines de prerequis.
--
-- Un noeud dont le prerequis n'est pas dans CE sous-arbre compte comme une
-- racine : les experts du kenjutsu dependent d'une technique de l'arbre de
-- base, et une technique de clan peut pointer vers un sub-jutsu.
local function Chaines(es)
    local enfants, racines = {}, {}
    for cle, e in pairs(es) do
        local p = e.prereq_jutsu
        if p and es[p] then
            enfants[p] = enfants[p] or {}
            table.insert(enfants[p], cle)
        else
            table.insert(racines, cle)
        end
    end
    for _, liste in pairs(enfants) do table.sort(liste) end
    table.sort(racines)

    local vues, chaines = {}, {}
    local i = 1
    while i <= #racines do
        local depart = racines[i]
        i = i + 1
        if not vues[depart] then
            local ch = { depart }
            vues[depart] = true
            while true do
                local suite = enfants[ch[#ch]]
                if not suite then break end
                local suivant
                for _, c in ipairs(suite) do
                    if not vues[c] then
                        if suivant then
                            -- Un embranchement : les autres enfants repartent
                            -- comme des chaines a part entiere.
                            table.insert(racines, c)
                        else
                            suivant = c
                        end
                    end
                end
                if not suivant then break end
                ch[#ch + 1] = suivant
                vues[suivant] = true
            end
            chaines[#chaines + 1] = ch
        end
    end
    return chaines
end

local cache = {}

-- L'ordre d'un arbre : une liste plate de cles, stable d'un chargement a l'autre.
function M.Ordre(vue, sous)
    local ck = tostring(vue) .. "\1" .. tostring(sous)
    local hit = cache[ck]
    if hit then return hit end

    local es = M.Entrees(vue, sous)
    if not es then return nil end

    local chaines = Chaines(es)
    table.sort(chaines, function(a, b)
        local ra, rb = RangDe(es[a[1]]), RangDe(es[b[1]])
        if ra ~= rb then return ra < rb end
        if #a ~= #b then return #a > #b end
        return a[1] < b[1]
    end)

    local ordre = {}
    for _, ch in ipairs(chaines) do
        for _, cle in ipairs(ch) do ordre[#ordre + 1] = cle end
    end
    cache[ck] = ordre
    return ordre
end

-- La position d'une cle dans son arbre, et l'inverse. Les deux cotes du fil en
-- ont besoin : le client pour dessiner, le serveur pour resoudre ce qu'on lui
-- demande sans jamais croire l'emplacement envoye par le client.
function M.Position(vue, sous, cle)
    local ordre = M.Ordre(vue, sous)
    if not ordre then return nil end
    for i, k in ipairs(ordre) do
        if k == cle then return i end
    end
end

function M.CleA(vue, sous, position)
    local ordre = M.Ordre(vue, sous)
    return ordre and ordre[tonumber(position) or 0] or nil
end

-- Les configs ne bougent qu'au chargement et par le panneau d'equilibrage. Ce
-- dernier n'ajoute ni ne retire de technique, mais on garde la porte ouverte.
function M.Oublier() cache = {} cacheEntrees = {} end

