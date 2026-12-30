-- oink.industries
-- lua source: addons/ark_recolte/lua/ark_recolte/sh_recolte_balance.lua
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
--  ARK_RECOLTE — LES REGLAGES
--
--  Ce qui decide du rendement d'un point de recolte se regle depuis le panneau
--  d'equilibrage, sans rouvrir un fichier ni redemarrer.
--
--  LES FICHIERS LUA RESTENT LA VALEUR PAR DEFAUT. On ne fait ici que PRESENTER
--  ces valeurs au panneau, avec leurs bornes et leur unite. La surcharge vit
--  ailleurs, dans `ARK_EQ.Values`, et la valeur effective est « surcharge si
--  elle existe, sinon Lua ».
--
--  CE QUI N'EST PAS REGLABLE, ET NE DOIT PAS L'ETRE : l'identifiant d'un point,
--  son modele, son action, ce qu'il produit, sa classe d'entite. Ce ne sont pas
--  des reglages d'equilibre — ce sont des decisions de contenu, et les rendre
--  modifiables depuis un panneau, c'est offrir de casser un point en le
--  reglant. Le panneau ne les recoit donc jamais.
-- ============================================================================

ARK_RECOLTE = ARK_RECOLTE or {}

-- ── LES BORNES, PAR CHAMP ───────────────────────────────────────────────────
--
--  min, max, pas, unite, libelle. L'unite voyage jusqu'au panneau : « 3 s » et
--  « 3 » ne se relisent pas de la meme facon six mois plus tard.

local CHAMPS = {
    min      = {  0,   50, 1,   "quantite",  "Quantite minimale par recolte" },
    max      = {  0,   50, 1,   "quantite",  "Quantite maximale par recolte" },
    charges  = {  1,   99, 1,   "quantite",  "Charges avant epuisement" },
    duree    = {  0.5, 30, 0.5, "secondes",  "Duree d'une recolte" },
    repousse = {  0, 3600, 5,   "secondes",  "Repousse apres epuisement" },
}

local CHAMPS_BONUS = {
    chance = { 0, 100, 1,  "pourcentage", "Recompense secondaire — chance" },
    min    = { 0,  50, 1,  "quantite",    "Recompense secondaire — minimum" },
    max    = { 0,  50, 1,  "quantite",    "Recompense secondaire — maximum" },
}

--- Le libelle affiche pour un point : son nom lisible s'il en a un.
local function Nom(id, g)
    return g.nom or (ARK_CRAFT and ARK_CRAFT.RES and ARK_CRAFT.RES[id]
                     and ARK_CRAFT.RES[id].label) or id
end

local function Declarer()
    if not ARK_EQ or not ARK_EQ.Definitions or not ARK_EQ.Categories then return end
    if not ARK_RECOLTE.Gisements then return end
    if ARK_RECOLTE.__reglagesDeclares then return end
    ARK_RECOLTE.__reglagesDeclares = true

    -- L'onglet, s'il n'existe pas deja.
    local trouve = false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == "recolte" then trouve = true break end
    end
    if not trouve then
        table.insert(ARK_EQ.Categories, {
            id = "recolte", name = "Recolte",
            icon = "icon16/basket.png", color = Color(150, 200, 120),
        })
    end

    --- Pose une definition et sa reference d'application.
    ---
    --- `ref` dit au moteur OU reecrire la valeur quand elle change. C'est ce
    --- qui permet a une surcharge d'agir sans redemarrage.
    local function Poser(cle, defaut, borne, ref, libelle)
        if ARK_EQ.Definitions[cle] then return end
        ARK_EQ.Definitions[cle] = {
            defaut, "recolte", libelle or borne[5], borne[1], borne[2], borne[3],
        }
        ARK_EQ.Unites = ARK_EQ.Unites or {}
        ARK_EQ.Unites[cle] = borne[4]
        ARK_RECOLTE.EQ_REFS[cle] = ref
    end

    ARK_RECOLTE.EQ_REFS = ARK_RECOLTE.EQ_REFS or {}

    -- ── LES POINTS, UN PAR UN ───────────────────────────────────────────
    for id, g in pairs(ARK_RECOLTE.Gisements) do
        local nom = Nom(id, g)

        for champ, borne in pairs(CHAMPS) do
            -- ON NE DECLARE QUE CE QUE LA FICHE PORTE VRAIMENT.
            --
            --  Un puits inepuisable n'a pas de charges, et lui en donner par le
            --  panneau lui en ferait pousser : le champ n'apparait donc pas.
            --  Une duree absente veut dire « celle du decor » — la regler ici
            --  creerait une seconde verite pour ce point.
            local valeur = g[champ]
            if isnumber(valeur) then
                Poser("recolte_" .. id .. "_" .. champ .. "_lv1", valeur, borne,
                    { gisement = id, champ = champ },
                    nom .. " — " .. borne[5]:lower())
            end
        end

        -- La recompense secondaire, quand le point en a une.
        if istable(g.bonus) then
            for champ, borne in pairs(CHAMPS_BONUS) do
                local valeur = g.bonus[champ]
                if isnumber(valeur) then
                    -- LA CHANCE SE REGLE EN POURCENTAGE, ET SE STOCKE EN
                    -- FRACTION. Un panneau qui demande « 0,60 » pour dire
                    -- soixante pour cent se fait taper a cote une fois sur
                    -- deux ; la conversion se fait ici, une fois.
                    local aff = (champ == "chance") and (valeur * 100) or valeur
                    Poser("recolte_" .. id .. "_bonus_" .. champ .. "_lv1", aff, borne,
                        { gisement = id, champ = champ, bonus = true },
                        nom .. " — " .. borne[5]:lower())
                end
            end
        end
    end

    -- ── LES DECORS : la duree par defaut de chaque famille ───────────────
    for id, d in pairs(ARK_RECOLTE.Decors or {}) do
        if isnumber(d.duree) then
            Poser("recolte_decor_" .. id .. "_duree_lv1", d.duree, CHAMPS.duree,
                { decor = id, champ = "duree" },
                "Decor " .. id .. " — duree d'une recolte")
        end
    end

    -- ── LES REGLAGES COMMUNS ────────────────────────────────────────────
    local COMMUNS = {
        { "coups",     ARK_RECOLTE.Coups,        1,  10, 1, "quantite",
          "Gestes par recolte (coups de pioche)" },
        { "cadence",   ARK_RECOLTE.CadenceMax,   0.2, 5, 0.1, "secondes",
          "Delai maximal entre deux gestes" },
        { "portee",    ARK_RECOLTE.Portee,       50, 500, 10, "quantite",
          "Portee de recolte (unites Hammer)" },
        { "repousse",  ARK_RECOLTE.RepousseDefaut or 300, 0, 3600, 5, "secondes",
          "Repousse par defaut d'un point epuise" },
    }

    for _, c in ipairs(COMMUNS) do
        if isnumber(c[2]) then
            Poser("recolte_global_" .. c[1] .. "_lv1", c[2],
                { c[3], c[4], c[5], c[6], c[7] },
                { global = c[1] })
        end
    end
end

-- Le panneau se construit apres les addons : on declare au chargement si tout
-- est deja la, et sinon des qu'il se manifeste.
Declarer()
hook.Add("Initialize",     "ARK_Recolte_Reglages", Declarer)
hook.Add("InitPostEntity", "ARK_Recolte_Reglages", Declarer)

