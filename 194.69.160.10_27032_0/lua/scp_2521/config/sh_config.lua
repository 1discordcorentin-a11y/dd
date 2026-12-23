-- oink.industries
-- lua source: lua/scp_2521/config/sh_config.lua
-- Configuration partagée : uniquement les valeurs dont le client a besoin pour le rendu.
-- Les règles de détection et les réglages de l'entité sont dans sv_config.lua (jamais envoyés au client).
SCP_2521 = SCP_2521 or {}
SCP_2521.Config = SCP_2521.Config or {}

-- Durée de chaque phase d'un enlèvement, en secondes (dans l'ordre).
SCP_2521.Config.Durations = {
    Appear = 0.8, -- fondu d'apparition de SCP-2521
    Grab = 1.7,   -- les membres saisissent la cible et l'attirent
    Vanish = 1.0, -- fondu de disparition de la cible
    Leave = 0.8,  -- fondu de disparition de SCP-2521
}

-- Effet d'écran de la victime. Les largeurs sont des fractions de la hauteur d'écran.
SCP_2521.Config.Screen = {
    TendrilCount = 14,
    TendrilSegments = 10,
    TendrilMinWidth = 0.05,
    TendrilMaxWidth = 0.11,
    TendrilWobble = 0.03,
    TendrilBackOffset = 0.12, -- recul de la base hors de l'écran, doit dépasser TendrilMaxWidth / 2
    BlackHoldDuration = 1.0,  -- maintien du noir complet avant le retour à l'image normale
    RecoverDuration = 1.2,    -- retour progressif du noir vers l'image normale
}

-- Effet d'écran des témoins proches de l'apparition : flou sombre qui s'estompe (la victime n'est pas concernée).
SCP_2521.Config.Witness = {
    Duration = 4,     -- durée totale de l'effet, en secondes, fondu de disparition compris
    Blur = 10,         -- intensité maximale du flou
    BlurPasses = 3,   -- passes de flou par image (plus = plus doux, plus coûteux)
    Darkness = 0.9,   -- opacité maximale du voile noir, entre 0 et 1
}

-- Notes (feuille et livre) : limites partagées, le client s'en sert pour afficher la place restante.
-- Le serveur revérifie toujours chaque limite : les modifier côté client n'a aucun effet.
SCP_2521.Config.Notes = {
    MaxAppendLength = 500, -- caractères par ajout
    MaxNewlines = 15,      -- retours à la ligne par ajout
    AppendCooldown = 1,    -- secondes minimum entre deux ajouts d'un même joueur
    UseDistance = 120,     -- distance maximale (unités Source) pour écrire
    Kinds = {
        note = {
            Model = "models/props_c17/paper01.mdl",
            MaxTotalLength = 1000, -- caractères au total
            TitleKey = "scp_2521.notes.menu.title_note",
        },
        book = {
            Model = "models/props_lab/binderblue.mdl",
            MaxTotalLength = 8000,
            TitleKey = "scp_2521.notes.menu.title_book",
        },
    },
}

