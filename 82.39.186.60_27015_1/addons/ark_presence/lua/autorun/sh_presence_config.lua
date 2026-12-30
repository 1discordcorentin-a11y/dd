-- oink.industries
-- lua source: addons/ark_presence/lua/autorun/sh_presence_config.lua
-- ============================================================================
--  RECOMPENSE DE PRESENCE — la configuration
--
--  Rester connecte sans interruption pendant un cycle rapporte des gemmes. Le
--  cycle repart aussitot, aussi longtemps que le joueur reste la.
--
--  CE N'EST PAS UNE RECOMPENSE QUOTIDIENNE. Rien n'est garde d'une session a
--  l'autre : un joueur qui se deconnecte a 89 minutes perd ses 89 minutes et
--  repart de zero. Les gemmes deja gagnees, elles, sont acquises — elles sont
--  ecrites en base a la seconde ou elles sont versees.
--
--  ─────────────────────────────────────────────────────────────────────────
--  L'EQUILIBRE VOULU
--
--  Un reroll coute 200 gemmes. A 30 gemmes l'heure, une session de huit heures
--  en rapporte 240, soit un reroll et un cinquieme.
--
--  HISTORIQUE DES REGLAGES. D'abord 30 gemmes pour 90 minutes (150 sur la meme
--  session, pas meme un reroll). Slayn a tranche pour 60/60 le 7 septembre
--  (480 par session), puis l'a ramene a 30 gemmes l'heure le 25 octobre. C'est
--  ecrit ici parce que la valeur seule ne dit pas d'ou elle vient, et que celui
--  qui la relira dans six mois doit le savoir avant d'y toucher.
-- ============================================================================

ARK_PRESENCE = ARK_PRESENCE or {}

ARK_PRESENCE.Config = {
    --- Le systeme tourne-t-il. La ConVar `ark_presence_actif` peut l'eteindre
    --- en direct sans toucher a ce fichier.
    actif = true,

    --- La duree d'un cycle, en minutes de connexion CONTINUE.
    cycle_minutes = 60,

    --- Ce que rapporte un cycle complet (30 depuis le 25/10, voir plus haut).
    gemmes = 30,

    --- Cycles payes au plus par compte (SteamID) et par jour.
    ---
    --- UN COMPTE LAISSE CONNECTE TOURNAIT SANS FIN. L'anti-AFK accepte un
    --- signal envoye par le client : un script qui l'envoie toutes les cinq
    --- minutes gardait la session ouverte et touchait 60 gemmes l'heure, soit
    --- 1 440 par jour et par compte. Dix cycles couvrent largement une longue
    --- journee de jeu reelle et bornent ce que rapporte un compte oublie.
    cycles_par_jour = 10,

    --- Le pas de verification, en secondes.
    ---
    --- ON NE COMPTE PAS PAR FRAME. Un cycle dure une heure et demie : le
    --- verifier toutes les cinq secondes suffit largement, et coute une boucle
    --- sur les joueurs connectes douze fois par minute. Une recompense peut
    --- donc arriver jusqu'a cinq secondes apres l'heure exacte, ce qui n'a
    --- aucune importance a cette echelle.
    pas_secondes = 5,
}

-- ============================================================================
--  LE PANEL D'EQUILIBRAGE
--
--  Les deux valeurs qui comptent se reglent en direct, comme le reste du jeu :
--  pas de redemarrage, pas de fichier a rouvrir. ARK_EQ ecrit sa valeur dans
--  `ARK_EQ.Values`, et `E()` la rend a la place du defaut.
--
--  ON S'ENREGISTRE DEPUIS ICI, sans toucher a `ark_core`. Sa table de
--  categories est publique et ce fichier se charge apres lui : ajouter une
--  ligne de notre cote evite de modifier un fichier partage avec les autres
--  chantiers.
-- ============================================================================
--- Declare les deux valeurs au panel.
---
--- UNE FONCTION PLUTOT QU'UN BLOC EN LIGNE : c'est le seul moyen de verifier
--- qu'elle lit bien `Config` et non un chiffre recopie. Un bloc qui ne
--- s'execute qu'au chargement ne se laisse eprouver qu'en rechargeant tout le
--- fichier — ce qui remet justement `Config` a sa valeur d'origine, donc ne
--- prouve rien.
function ARK_PRESENCE.EnregistrerPanel()
if ARK_EQ and ARK_EQ.Categories and ARK_EQ.Definitions then
    local existe = false
    for _, c in ipairs(ARK_EQ.Categories) do
        if c.id == "presence" then existe = true break end
    end
    if not existe then
        ARK_EQ.Categories[#ARK_EQ.Categories + 1] = {
            id = "presence", name = "Recompense de presence",
            icon = "icon16/time.png", color = Color(120, 200, 160),
        }
    end

    -- { defaut, categorie, libelle, min, max, pas }
    --
    --  LE DEFAUT VIENT DE `Config`, JUSTE AU-DESSUS. Le recopier en dur ici
    --  ferait DEUX endroits ou lire la meme valeur — et celui qu'on ouvre
    --  naturellement, la table de configuration, serait celui qui ne fait
    --  rien : ARK_EQ rendrait toujours SON chiffre. Une seule verite, que le
    --  panel se contente de surcharger en direct.
    --
    --  LE MINIMUM DU CYCLE EST A CINQ MINUTES, pas a zero. Un curseur qu'on
    --  peut tirer jusqu'a zero est une fuite d'economie a portee de souris :
    --  le cycle serait atteint a chaque passage de la boucle.
    ARK_EQ.Definitions["presence_cycle_minutes"] = ARK_EQ.Definitions["presence_cycle_minutes"]
        or { tonumber(ARK_PRESENCE.Config.cycle_minutes) or 60,
             "presence", "Duree d'un cycle (minutes)", 5, 480, 5 }
    ARK_EQ.Definitions["presence_gemmes"] = ARK_EQ.Definitions["presence_gemmes"]
        or { tonumber(ARK_PRESENCE.Config.gemmes) or 30,
             "presence", "Gemmes par cycle", 0, 500, 5 }

    if ARK_EQ.RegisterStaticGroup then
        ARK_EQ.RegisterStaticGroup("presence", "Recompense de presence")
    end
end
end

ARK_PRESENCE.EnregistrerPanel()

--- La duree d'un cycle en secondes, lue partout ailleurs.
---
--- LE PANEL A LE DERNIER MOT. `E()` rend la valeur reglee en direct si elle
--- existe, la table de ce fichier sinon.
function ARK_PRESENCE.Cycle()
    local m = (E and E("presence_cycle_minutes"))
        or tonumber(ARK_PRESENCE.Config.cycle_minutes) or 60
    -- UNE BORNE BASSE. Un cycle a zero ferait verser des gemmes a chaque pas de
    -- la boucle : une faute de frappe dans ce fichier deviendrait une fuite
    -- d'economie, pas un bug visible.
    return math.max(60, m * 60)
end

--- Ce que rapporte un cycle, borne de la meme facon.
function ARK_PRESENCE.Gemmes()
    local g = (E and E("presence_gemmes"))
        or tonumber(ARK_PRESENCE.Config.gemmes) or 30
    return math.Clamp(math.floor(g), 0, 10000)
end

--- Le nombre de cycles payes par compte et par jour, au moins un.
function ARK_PRESENCE.CyclesParJour()
    return math.max(1, math.floor(tonumber(ARK_PRESENCE.Config.cycles_par_jour) or 10))
end

