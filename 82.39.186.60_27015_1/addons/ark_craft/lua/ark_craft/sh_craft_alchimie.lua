-- oink.industries
-- lua source: addons/ark_craft/lua/ark_craft/sh_craft_alchimie.lua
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
--  LES EFFETS D'ALCHIMIE — UNE SEULE SOURCE DE VERITE
-- ============================================================================
--
--  TOUTE VALEUR CHIFFREE VIT ICI, ET NULLE PART AILLEURS : puissance, duree,
--  charges, cumul, rafraichissement, purifiabilite. Le panneau d'equilibrage
--  viendra se brancher sur cette table sans avoir a chercher un nombre dans le
--  code d'un effet.
--
--  ET LES DESCRIPTIONS EN DECOULENT. Une fiche ecrite a la main finit toujours
--  par mentir : on ajuste la valeur, on oublie le texte, et le joueur lit 8 %
--  pendant qu'il en recoit 15. Les phrases sont donc FABRIQUEES a partir des
--  memes nombres — le contrat affiche ne peut plus diverger de l'effet reel.
--
--  Fichier PARTAGE : le client lit ces phrases pour les afficher et connait les
--  libelles du HUD, le serveur lit ces valeurs pour les appliquer.

ARK_CRAFT = ARK_CRAFT or {}
ARK_CRAFT.ALCHIMIE = ARK_CRAFT.ALCHIMIE or {}

local A = ARK_CRAFT.ALCHIMIE

-- ── LES CONSOMMABLES ────────────────────────────────────────────────────────
--
--  `cumul = false` partout : boire deux fois ne double rien et ne prolonge
--  rien. La seconde gorgee est REFUSEE et la bouteille reste au sac.
--
--  `purifiable` dit si la potion purificatrice emporte l'effet. Les trois buffs
--  du buveur valent `false` : une potion qui nettoierait ses propres bienfaits
--  serait un piege. Seul le mauvais sort d'un autre se purifie.

A.Effets = {

    -- ── Tonique de celerite ────────────────────────────────────────────────
    --
    --  Passe par la couche de vitesse du moteur, sous un nom a lui. On ne
    --  touche JAMAIS `SetWalkSpeed`/`SetRunSpeed` : deux effets qui ecrivent la
    --  vitesse en direct se marchent dessus, et le dernier a expirer rend au
    --  joueur la vitesse qu'il avait au moment ou l'autre etait actif.
    ark_tonique_de_celerite = {
        cle             = "alch_celerite",
        source          = "alch_celerite",   -- nom de la couche de vitesse
        duree           = 60,
        bonus_vitesse   = 15,                -- %
        cumul           = false,
        rafraichissement = false,
        purifiable      = false,
        nw              = "ArkAlch_CeleriteEnd",
        hud             = { code = "VIT",  libelle = "Tonique de célérité" },
    },

    -- ── Elixir de fortification ────────────────────────────────────────────
    --
    --  La reduction est posee dans les COUCHES DE RESISTANCE que le resolveur
    --  central de degats lit deja. C'est ce qui la limite au combat sans un
    --  seul test de plus : une chute, une noyade ou un `SetHealth` administratif
    --  ne passent pas par ce resolveur, donc l'elixir ne les voit jamais.
    ark_elixir_de_fortification = {
        cle              = "alch_fortification",
        source           = "alch_fortification",
        duree            = 60,
        reduction_degats = 15,               -- %, physique ET jutsu
        cumul            = false,
        rafraichissement = false,
        purifiable       = false,
        nw               = "ArkAlch_FortificationEnd",
        hud              = { code = "FORT", libelle = "Élixir de fortification" },
    },

    -- ── Potion de vision nocturne ──────────────────────────────────────────
    --
    --  Le seul effet purement visuel du lot. Le serveur decide et publie
    --  l'echeance ; le client se contente d'eclaircir SON image. Aucune
    --  information nouvelle ne lui est donnee : ni murs traverses, ni fumee
    --  levee, ni illusion percee.
    ark_potion_de_vision_nocturne = {
        cle              = "alch_vision",
        duree            = 300,
        luminosite       = 1.35,
        cumul            = false,
        rafraichissement = false,
        purifiable       = false,
        nw               = "ArkAlch_VisionEnd",
        hud              = { code = "NUIT", libelle = "Potion de vision nocturne" },
    },

    -- ── Les quatre potions de soin et de chakra ────────────────────────────
    --
    --  LEURS NOMBRES VIVAIENT DANS L'APPEL DE LEUR EFFET — `Soin(0.15, 5)`.
    --  Ecrits la, ils etaient invisibles du panneau et introuvables a la
    --  relecture. Ils rejoignent les autres, et l'effet les lit au moment ou le
    --  joueur boit : regler la valeur agit donc a la prochaine gorgee, jamais
    --  sur un soin deja en cours.
    ark_potion_soin_mineure = {
        cle           = "soin_mineure",
        soin_pourcent = 15,     -- % des PV max
        duree         = 5,      -- secondes de soin progressif
        cumul         = false,
        rafraichissement = false,
        purifiable    = false,
    },
    ark_potion_soin_superieure = {
        cle           = "soin_superieure",
        soin_pourcent = 35,
        duree         = 8,
        cumul         = false,
        rafraichissement = false,
        purifiable    = false,
    },
    ark_potion_chakra_mineure = {
        cle             = "chakra_mineure",
        chakra_pourcent = 20,   -- % du chakra max, rendu d'un bloc
        duree           = 0,
        cumul           = false,
        rafraichissement = false,
        purifiable      = false,
    },
    ark_potion_chakra_superieure = {
        cle             = "chakra_superieure",
        chakra_pourcent = 45,
        duree           = 0,
        cumul           = false,
        rafraichissement = false,
        purifiable      = false,
    },

    -- ── Potion purificatrice ───────────────────────────────────────────────
    --
    --  EFFET INSTANTANE, SANS DUREE. Elle balaie les effets temporaires marques
    --  `purifiable` dans ce registre, et rien d'autre : ni blessure medicale
    --  (l'antidote et les neuf jutsus de soin restent necessaires), ni K.O., ni
    --  etourdissement, ni sceau, ni temps de recharge.
    --
    --  ELLE NE LIT PAS UNE LISTE D'IDENTIFIANTS ECRITE DANS SON EFFET. Elle
    --  parcourt le registre et emporte ce qui s'y declare purifiable : le jour
    --  ou un dixieme effet arrive, il suffit de le marquer.
    ark_potion_purificatrice = {
        cle              = "alch_purification",
        instantane       = true,
        duree            = 0,
        cumul            = false,
        rafraichissement = false,
        purifiable       = false,
    },
}

-- ── LES ENDUITS DE LAME ─────────────────────────────────────────────────────
--
--  Deux poisons de lame, et ils ne se melangent pas : une lame n'a qu'un
--  tranchant. Appliquer l'un sur une lame qui porte deja l'autre est refuse,
--  sans consommer la fiole.

A.Enduits = {
    -- La fiole d'origine. Ses valeurs vivaient en dur dans `sv_craft_enduit` ;
    -- elles remontent ici sans changer d'un iota.
    ark_fiole_empoisonnee = {
        cle              = "poison",
        nom              = "Poison",
        charges          = 5,
        cumul            = false,
        rafraichissement = false,
        purifiable       = false,
        teinte           = { 150, 120, 235 },   -- UI.VIOLET, le violet des toxines
    },

    -- ── Poison nocturne ────────────────────────────────────────────────────
    --
    --  Il n'inflige AUCUN degat propre : il affaiblit les soins de sa victime.
    --  La toxine, elle, reste celle du systeme medical — l'unique autorite.
    --
    --  `rafraichissement = true` : une nouvelle frappe consomme une charge ET
    --  remet le compteur a douze secondes. C'est la difference avec la toxine
    --  medicale, qui elle ne se rafraichit jamais.
    ark_poison_nocturne = {
        cle              = "nocturne",
        nom              = "Poison nocturne",
        charges          = 5,
        reduction_soins  = 20,               -- %
        duree            = 12,               -- secondes, sur la victime
        cumul            = false,
        rafraichissement = true,
        purifiable       = true,             -- la potion purificatrice l'emporte
        nw               = "ArkAlch_SoinsReduitsEnd",
        -- LE CODE PORTE LE CHIFFRE, ET IL EST FABRIQUE : `-20%` vient de
        -- `reduction_soins`, comme les descriptions. Regler la valeur au
        -- panneau d'equilibrage changera la tuile du meme geste.
        hud              = { libelle = "Poison nocturne" },
        teinte           = { 90, 180, 235 },    -- bleu nuit, distinct du violet
    },
}

-- ── LES CODES DU HUD ────────────────────────────────────────────────────────

--- Le code court affiche sous le glyphe d'une tuile de buff.
---
--- LA RANGEE DE BUFFS NE PORTE PAS DE PHRASE, et ce n'est pas un oubli : ses
--- tuiles font 46 pixels de cote. Le nom complet et la valeur se disent dans la
--- notification, au moment ou le joueur boit.
function A.CodeHUD(id)
    local e = A.Effets[id] or A.Enduits[id]
    if not e then return nil end
    if e.hud and e.hud.code then return e.hud.code end
    if e.reduction_soins then return ("-%d%%"):format(e.reduction_soins) end
end

-- ── LE REGISTRE DES PURIFIABLES ─────────────────────────────────────────────

--- Rend la liste des effets temporaires que la potion purificatrice emporte.
---
--- ON LA CALCULE, ON NE LA RECOPIE PAS. Une seconde liste ecrite a la main
--- dans l'effet de la potion aurait divergé au premier ajout.
function A.Purifiables()
    local liste = {}
    for _, tables in ipairs({ A.Effets, A.Enduits }) do
        for id, e in pairs(tables) do
            if e.purifiable and e.nw then
                liste[#liste + 1] = { id = id, nw = e.nw, cle = e.cle }
            end
        end
    end
    return liste
end

-- ── LES PHRASES ─────────────────────────────────────────────────────────────

--- Rend le nombre tel qu'un joueur l'ecrirait : 15 et non 15.0 ; 1,35 et non 1.35.
local function N(v)
    if v == math.floor(v) then return string.format("%d", v) end
    return (string.format("%.2f", v):gsub("0$", ""):gsub("%.", ","))
end

--- La description affichee d'un objet d'alchimie, fabriquee depuis ses valeurs.
---
--- Rend nil pour tout objet que ce fichier ne connait pas : l'appelant garde
--- alors la sienne, et aucun texte existant n'est ecrase par accident.
function A.Description(id)
    local e = A.Effets[id]
    local d = A.Enduits[id]

    if id == "ark_tonique_de_celerite" then
        return ("Augmente la vitesse de %s %% pendant %s secondes, non cumulable.")
            :format(N(e.bonus_vitesse), N(e.duree))

    elseif id == "ark_elixir_de_fortification" then
        return ("Réduit les dégâts de combat reçus de %s %% pendant %s secondes.")
            :format(N(e.reduction_degats), N(e.duree))

    elseif id == "ark_potion_de_vision_nocturne" then
        return ("Accorde la vision nocturne pendant %s secondes.")
            :format(N(e.duree))

    elseif id == "ark_potion_soin_mineure" or id == "ark_potion_soin_superieure" then
        return ("Rend %s %% des points de vie maximum, étalés sur %s secondes.")
            :format(N(e.soin_pourcent), N(e.duree))

    elseif id == "ark_potion_chakra_mineure" or id == "ark_potion_chakra_superieure" then
        return ("Rend %s %% du chakra maximum."):format(N(e.chakra_pourcent))

    elseif id == "ark_potion_purificatrice" then
        return "Retire les effets temporaires purifiables, dont le poison nocturne."

    elseif id == "ark_poison_nocturne" then
        return ("Enduit le katana pour %s impacts : réduit les soins reçus de %s %% pendant %s secondes.")
            :format(N(d.charges), N(d.reduction_soins), N(d.duree))

    elseif id == "ark_fiole_empoisonnee" then
        return ("Enduit l'arme pour les %s prochains impacts."):format(N(d.charges))
    end
end

-- ── ON REECRIT LES FICHES DEJA CHARGEES ─────────────────────────────────────
--
--  Trois registres presentent ces objets au joueur : l'inventaire F4, la fiche
--  d'atelier et la recette. On les reecrit ici plutot que d'aller poser un
--  appel dans chacun : un seul endroit a relire pour savoir d'ou vient un
--  texte, et ces trois fichiers restent tels qu'ils sont.

--- Applique les descriptions generees aux registres presents en memoire.
---
--- Appelable plusieurs fois : le serveur la rappelle apres le chargement des
--- recettes, qui arrivent apres ce fichier.
function A.AppliquerDescriptions()
    local function poser(id)
        local texte = A.Description(id)
        if not texte then return end

        if ArkItemConfig and ArkItemConfig[id] then
            ArkItemConfig[id].description = texte
        end

        -- Les identifiants d'artisanat n'ont pas le prefixe `ark_`.
        local court = id:gsub("^ark_", "")

        if ARK_CRAFT.RES and ARK_CRAFT.RES[court] then
            ARK_CRAFT.RES[court].util = texte
        end

        if ARK_CRAFT.RECETTES then
            for _, r in ipairs(ARK_CRAFT.RECETTES) do
                if r.id == court then r.effet = texte end
            end
        end
    end

    for id in pairs(A.Effets)  do poser(id) end
    for id in pairs(A.Enduits) do poser(id) end
end

A.AppliquerDescriptions()

-- ── LE PANEL A LE DERNIER MOT, CHEZ LE JOUEUR AUSSI (11/11/2026) ─────────────
--
--  Le serveur recopie les cles `alch_*` du panel dans ces fiches
--  (sv_craft_alchimie_balance.lua) : le soin bu suit donc le panel. Le client,
--  lui, gardait les valeurs du code, et la fiche affichait toujours « 15 % »
--  quand le panel disait 30 (« la potion soigne toujours pareil »).
--
--  PAS DE MESSAGE A NOUS. Les valeurs du panel arrivent deja chez chaque client
--  par ARK_EQ_SyncValues, a la connexion puis a chaque changement (un seul
--  envoi, regroupe) ; ARK_EQ_ValuesSynced le signale. On y relit nos cles, sur
--  le meme nom que le serveur (`alch_<objet sans ark_>_<champ>_lv1`), et on
--  regenere les phrases. Seuls les nombres et les drapeaux sont concernes ; une
--  cle absente rend la valeur du code.
if CLIENT then
    local ORIGINE = {}

    function A.AppliquerPanelClient(valeurs)
        valeurs = istable(valeurs) and valeurs or ((ARK_EQ and ARK_EQ.Values) or {})
        for _, fiches in ipairs({ A.Effets, A.Enduits }) do
            for id, f in pairs(fiches) do
                local court = id:gsub("^ark_", "")
                for champ, actuel in pairs(f) do
                    local t = type(actuel)
                    if t == "number" or t == "boolean" then
                        local cle = ("alch_%s_%s_lv1"):format(court, champ)
                        if ORIGINE[cle] == nil then ORIGINE[cle] = actuel end
                        local v = tonumber(valeurs[cle])
                        if v == nil then
                            f[champ] = ORIGINE[cle]
                        elseif t == "boolean" then
                            f[champ] = (v ~= 0)
                        else
                            f[champ] = v
                        end
                    end
                end
            end
        end
        A.AppliquerDescriptions()
    end

    hook.Add("ARK_EQ_ValuesSynced", "ARK_Craft_AlchimieFiches", A.AppliquerPanelClient)
end

