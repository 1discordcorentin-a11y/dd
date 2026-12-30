-- oink.industries
-- lua source: addons/ark_natures_v2/lua/autorun/!sh_ark_natures_v2.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES DE CHAKRA V2 : L'INTERRUPTEUR (04/12/2026).
--
-- Le rework des cinq natures (Katon, Futon, Raiton, Doton, Suiton), fait par
-- Toshi, arrive A COTE de la V1 : de nouveaux identifiants `nv2_<nature>_<nom>`,
-- ranges dans les cinq arbres de JUTSU_SKILL_TREES. Les 45 techniques V1 restent
-- declarees dans TOUS les modes : sans leur cout, une remise a zero les
-- rembourserait a 1 point par niveau (sv_skills_reset.lua, ComputeRefund), et
-- les gemmes de nature ne sauraient plus de quel element elles sont.
--
-- TROIS POSITIONS (Slayn, 04/12/2026) :
--   0  eteint     rien de la V2 n'est charge ni declare.
--   1  dev        V1 pour tout le monde. La V2 est declaree mais reservee aux
--                 personnages d'equilibrage (ark_equilibreur) et aux comptes de
--                 la LISTE BLANCHE (commandes SAM !nv2ajouter / !nv2retirer /
--                 !nv2liste, ark_nv2/sv_liste_blanche.lua), qui ont V1 + V2,
--                 a tous les niveaux : Slayn et le staff les essaient en jeu,
--                 les joueurs restent sur la V1. Rien n'est remis a zero.
--   2  classique  V2 pour tout le monde, V1 retiree du jeu. Au premier demarrage
--                 dans ce mode, TOUS les personnages joueurs passent par une
--                 remise a zero generale, celle du reset all SAM (tout sauf
--                 sub-jutsus, Portes, sabres experts, inventaire KG et clan),
--                 points rendus (ark_nv2/sv_bascule.lua) ; chacun choisit
--                 ensuite sa nature selon son grade, par le menu habituel.
--
-- LE MODE SE DECIDE ICI, DANS LE CODE, ET PAS PAR UNE CONVAR :
--   · server.cfg s'execute APRES le chargement des addons : une convar lue au
--     chargement vaudrait toujours son defaut (sv_observability.lua l'a paye) ;
--   · une convar archivee dans cfg/server.vdf ecrase le code en silence
--     (sv_anim.lua : « troisieme fois que ce piege coute cher ») ;
--   · le client lit ce meme fichier : serveur et client sont d'accord des le
--     chargement, sans message reseau.
-- Changer de mode = changer ce chiffre, pousser, redemarrer (le rechargement Lua
-- a chaud est coupe sur le serveur). Le passage a 2 ne se fait que sur ordre de
-- Slayn.

ARK_NV2 = ARK_NV2 or {}
local N = ARK_NV2

N.MODE = 2      -- 06/12/2026 : bascule ordonnée par Slayn (« bascule ») ; avant : 1, mode dev du 04/12

N.NATURES = { "Katon", "Futon", "Raiton", "Doton", "Suiton" }

-- Natures dont l'arbre V2 est raccorde : leur fichier `ark_nv2/arbres/sh_<nature>.lua`
-- renvoie les entrees V2. Rempli nature par nature, dans l'ordre d'integration
-- (Raiton, Doton, Suiton, Futon, Katon). Une nature absente d'ici n'a rien en V2.
N.ARBRES = { "Raiton", "Doton", "Suiton", "Futon", "Katon" }

-- Le ou les kits de chaque nature raccordee (moteur, signes, rendu de Toshi),
-- charges des deux cotes en modes 1 et 2 seulement, puis son raccord serveur
-- `ark_nv2/raccords/sv_<nature>.lua` (cibles, degats, chakra, recharge, barre).
N.KITS = {
    Raiton = { "ark_raiton/sh_ark_raiton.lua", "ark_ntc/sh_ark_ntc_init.lua" },          -- 12/12 : + Hiden (cage de foudre)
    Doton  = { "ark_doton/sh_ark_doton.lua" },
    Suiton = { "ark_suiton/sh_ark_suiton.lua", "ark_suitonb/sh_ark_suitonb.lua" },      -- 12/12 : + rang B (Requins en orbite)
    Futon  = { "ark_futon_yu/sh_ark_futon_yu.lua" },
    Katon  = { "ark_katon_kt/sh_ark_katon_kt.lua", "ark_katon_hiden/sh_ark_katon_hiden.lua", "ark_katon_s/sh_ark_katon_s.lua" },   -- 12/12 : + rang S
}

-- Kits communs, charges avant ceux des natures (modes 1 et 2) : les signes
-- La reference de Toshi (ARK_MUDRAS_NV2), utilises par Katon, Futon et les Hiden.
-- ark_nv2/sh_portee_sons.lua (06/12) : portee des sons selon le rang de la technique.
N.COMMUNS = { "ark_mudras/sh_ark_mudras.lua", "ark_nv2/sh_portee_sons.lua" }

-- Les deux articles Workshop des kits (modeles, particules, sons, icones),
-- publics depuis le 04/12/2026 :
--   3850656169  « V1-13 Arkaia Natures V2 #1 »  les cinq natures, sans le Hiden Suiton ;
--   3850665681  « V1-14 Arkaia Natures V2 #2 »  le Hiden Suiton.
-- Telecharges par les clients en modes 1 et 2 seulement : en mode 0, personne
-- ne recoit ces 2,8 Go. Le serveur n'en a pas besoin (entites sans collision).
N.ARTICLES = { "3850656169", "3850665681" }

-- Les cles V1 des cinq arbres, photographiees avant tout ajout (N.Declarer).
N.CLES_V1 = N.CLES_V1 or {}

local PAR_PREFIXE = { katon = "Katon", futon = "Futon", raiton = "Raiton", doton = "Doton", suiton = "Suiton" }

function N.Mode() return N.MODE end

--- Une cle de la V2 ? (prefixe `nv2_`, le seul critere : il ne depend d'aucun chargement)
function N.EstV2(cle)
    return isstring(cle) and string.sub(cle, 1, 4) == "nv2_"
end

--- Une cle de la V1 ? (une des 45 entrees d'origine des cinq arbres)
function N.EstV1(cle)
    return N.CLES_V1[cle] == true
end

--- La nature (cle de JUTSU_SKILL_TREES) d'une technique V2, lue dans son identifiant.
function N.NatureDe(cle)
    if not N.EstV2(cle) then return nil end
    return PAR_PREFIXE[string.match(cle, "^nv2_(%l+)_") or ""]
end

--- Cette technique est-elle hors jeu pour un VRAI personnage dans ce mode ?
---   modes 0 et 1 : toute cle V2 (en mode 1, seuls les personnages d'equilibrage l'ont) ;
---   mode 2       : toute cle V1.
function N.HorsJeu(cle)
    if N.MODE == 2 then return N.EstV1(cle) end
    return N.EstV2(cle)
end

--- Reservee aux personnages d'equilibrage ? (mode dev, cle V2)
function N.ReserveeEquilibrage(cle)
    return N.MODE == 1 and N.EstV2(cle)
end

--- Range les techniques V2 dans les cinq arbres. Appelee par
--- ark_jutsu_nature/lua/config/sh_jutsu_config.lua, des deux cotes, AVANT
--- l'enregistrement ARK_EQ des arbres : une technique declaree ici parait d'elle-meme
--- dans le panel d'equilibrage (« A configurer ») et dans le registre des
--- personnages d'equilibrage.
function N.Declarer(arbres)
    if not istable(arbres) then return end

    for _, nature in ipairs(N.NATURES) do
        for cle in pairs(arbres[nature] or {}) do
            if not N.EstV2(cle) then N.CLES_V1[cle] = true end
        end
    end

    if N.MODE < 1 then return end

    for _, nature in ipairs(N.ARBRES) do
        local chemin = "ark_nv2/arbres/sh_" .. string.lower(nature) .. ".lua"
        if SERVER then AddCSLuaFile(chemin) end
        local entrees = include(chemin)
        local arbre = arbres[nature]
        if istable(entrees) and istable(arbre) then
            for cle, e in pairs(entrees) do
                if N.NatureDe(cle) ~= nature then
                    print("[Natures V2] identifiant refuse (nv2_" .. string.lower(nature) .. "_<nom> attendu) : " .. tostring(cle))
                elseif arbre[cle] ~= nil then
                    print("[Natures V2] identifiant deja pris, ignore : " .. cle)
                elseif istable(e) then
                    e.nv2 = true
                    -- Mode dev : `dev` refuse l'achat (Ark_UpgradeJutsu) et cache la
                    -- technique des arbres ; l'equilibreur, lui, ne lit pas ce drapeau
                    -- et la donne a ses personnages.
                    if N.MODE == 1 then e.dev = true end
                    arbre[cle] = e
                end
            end
        else
            print("[Natures V2] arbre illisible : " .. chemin)
        end
    end

    -- Mode classique : la V1 sort du jeu par le chemin des techniques retirees
    -- (ark_core/sh_ark_retirees.lua) : refusee au combat et a l'achat, cachee des
    -- menus, absente de l'equilibreur. Les entrees restent declarees.
    if N.MODE == 2 then
        for _, nature in ipairs(N.NATURES) do
            for cle, e in pairs(arbres[nature] or {}) do
                if N.CLES_V1[cle] and istable(e) then e.hide_from_inventory = true ; e.retiree = true end   -- 08/12 : retiree = hors du panel
            end
        end
    end
end

if SERVER then
    -- Toujours : la commande de verification `ark_natures_v2_reset` sert aussi a
    -- compter, AVANT de basculer, ce que la remise a zero rendra.
    include("ark_nv2/sv_bascule.lua")
    -- 12/12 : points d'une nature rendus une fois quand son arbre change (Suiton : Requins en B, Furie du Dragon en Hiden)
    if N.MODE == 2 then include("ark_nv2/sv_remise_nature.lua") end
    if N.MODE >= 1 then
        include("ark_nv2/sv_garde.lua")
        include("ark_nv2/sv_lancement.lua")
        for _, article in ipairs(N.ARTICLES) do resource.AddWorkshop(article) end
    end
    -- Toujours : la liste se tient des le mode 0 ; ses effets, en mode 1 seulement.
    include("ark_nv2/sv_liste_blanche.lua")
end
if N.MODE == 1 then
    if SERVER then AddCSLuaFile("ark_nv2/cl_liste_blanche.lua") else include("ark_nv2/cl_liste_blanche.lua") end
end
-- 04/12 (optimisation) : sons precharges a la connexion, matieres et modeles d'une technique charges pendant ses signes.
-- 06/12 : prechargement de toutes les techniques peu apres l'arrivee en jeu (cl_prechauffe.lua, N.Precharger).
if N.MODE >= 1 then
    if SERVER then
        include("ark_nv2/sv_prechauffe.lua")
        include("ark_nv2/sv_fx_loin.lua")        -- 09/12 : releve des compteurs clients des effets lointains (ark_nv2_fx_loin_releve)
        AddCSLuaFile("ark_nv2/cl_prechauffe.lua")
        AddCSLuaFile("ark_nv2/cl_prechauffe_liste.lua")
        AddCSLuaFile("ark_nv2/cl_prechargement_liste.lua")
        AddCSLuaFile("ark_nv2/cl_vue.lua")
    else
        include("ark_nv2/cl_prechauffe.lua")
        include("ark_nv2/cl_vue.lua")          -- 08/12 : rejet hors champ prudent des dessins faits a la main (ARK_NV2_VUE)
    end
end

-- Mode 0 : aucun kit charge (ni effet, ni son, ni reseau, ni commande). Les
-- entites des kits (lua/entities, chargees par le jeu dans tous les modes) ne
-- sont ni spawnables ni actives sans leur kit.
if N.MODE >= 1 then
    for _, commun in ipairs(N.COMMUNS) do
        if SERVER then AddCSLuaFile(commun) end
        include(commun)
    end
    for _, nature in ipairs(N.ARBRES) do
        local kits = N.KITS[nature]
        if kits then
            for _, kit in ipairs(kits) do
                if SERVER then AddCSLuaFile(kit) end
                include(kit)
            end
            if SERVER then include("ark_nv2/raccords/sv_" .. string.lower(nature) .. ".lua") end
        end
    end
end

