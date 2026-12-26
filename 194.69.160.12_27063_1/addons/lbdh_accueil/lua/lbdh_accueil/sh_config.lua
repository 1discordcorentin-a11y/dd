-- oink.industries
-- lua source: addons/lbdh_accueil/lua/lbdh_accueil/sh_config.lua
--[[ LBDH Accueil — réglages (défauts + Réglages LBDH en jeu). PARTAGÉ.

     Lecture partout : LBDH_Accueil.Cfg() (valeurs du serveur, ou défauts tant
     que LimuleLib n'a rien reçu). ]]

local A = LBDH_Accueil

A.Defaults = {
    Actif = true,             -- tout le guide
    Accueil = true,           -- fenêtre d'arrivée
    Liste = true,             -- liste « Premiers pas » à l'écran
    GuideF4 = true,           -- le F4 montre où cliquer
    Conseils = true,          -- conseils au bon moment
    AlerteRecrues = true,     -- gradés prévenus quand une recrue attend
    AlerteApres = 1,          -- minutes de recrue avant la 1re alerte
    AlerteRepeter = 10,       -- minutes entre deux alertes pour la même recrue
    AlerteMax = 3,            -- alertes au plus par recrue et par session
    EtiquetteRecrue = true,   -- « RECRUE » au-dessus de la tête (son camp seulement)
    PuceNouveau = true,       -- « NOUVEAU » dans le TAB
    HeuresNouveau = 5,        -- durée de la puce, en heures de jeu
    Rattrapage = 3,           -- heures de jeu sous lesquelles un joueur déjà venu reçoit aussi le guide (0 = non)

    PostesRecrue = { "usrecruit", "anwarter" },        -- commandes DarkRP des postes de recrue
    PostesFormateur = { "us_formateur", "all_formateur" },

    ReglementURL = "https://docs.google.com/document/d/1hDsvGtCaJf7BfEkOjXFGk7kxmhYSXqTWygHtqaWUAf0/edit?usp=sharing",
    DiscordURL = "https://discord.com/invite/cdVQXRgfG2",
    CollectionURL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3744631576",

    TitreAccueil = "Bienvenue, soldat.",
    ChapoAccueil = "Ici, on joue la guerre en RP sérieux : ton personnage vit, obéit et a peur comme un vrai soldat.",
    -- {F4} = la vraie touche du joueur pour le menu des postes
    PointsAccueil = {
        { titre = "Deux camps", texte = "Les Alliés (américains) contre l'Axe (allemands)." },
        { titre = "Ton poste", texte = "Appuie sur {F4}, choisis ton camp, puis prends le poste de Recrue." },
        { titre = "Ta formation", texte = "Un gradé de ton camp viendra te former : c'est là que tout commence." },
    },
    LigneAnglaise = "New here? Press {F4}, pick a side, then take the Recruit job. Type !guide for help.",

    Regles = {
        { texte = "Ne tue pas, ne tire pas, ne frappe pas sans raison valable. Jamais sur ton propre camp.", ref = "1:1 – 1:4" },
        { texte = "Blessé, joue tes blessures : sous 30 PV arme de poing seulement, sous 15 PV ni course ni saut, sous 10 PV tu rampes.", ref = "1:9" },
        { texte = "Arme pointée sur toi, menace, capture : ton personnage a peur et réagit en conséquence.", ref = "1:10" },
        { texte = "Après ta mort, attends la fin du compteur NLR avant de retourner au front, et oublie ce que tu savais.", ref = "1:12" },
        { texte = "N'utilise aucune info hors jeu (nom au-dessus de la tête, Discord, stream) pour avoir un avantage.", ref = "1:13 · 1:18" },
        { texte = "Un prénom et un nom de ton camp : allemand pour l'Axe, américain pour les Alliés. Pas de surnom, pas de jeu de mots.", ref = "5:1" },
        { texte = "Ne sors jamais seul de ta base : 3 minimum, dont un caporal ou un sous-officier.", ref = "1:20" },
        { texte = "En trêve, pas d'attaque : tu restes dans ton secteur. Si tu croises l'ennemi, tu tires pour te replier.", ref = "3:2" },
        { texte = "Pas d'insultes ni de propos discriminatoires, pas de vocal hors RP. Un bug se signale, il ne s'exploite pas.", ref = "1:16 · 1:11 · 1:15" },
        { texte = "Le physgun sert à construire : ne te promène pas avec et ne vise personne avec son laser.", ref = "1:17" },
    },
    Sanctions = "3 avertissements : ban 24 h · 6 : 1 semaine · 9 : 1 mois · au-delà : 6 mois. Tu as une semaine pour contester, par ticket (!ticket).",
}

function A.Cfg()
    return A.Config or A.Defaults
end

--[[---------------------------------------------------------------------------
    Réglages en jeu (LimuleLib.ServerConfig) — même schéma que lbdh_activite
-----------------------------------------------------------------------------]]

local D = A.Defaults

local function register()
    if not (LimuleLib and LimuleLib.ServerConfig and LimuleLib.ServerConfig.Register) then return false end

    LimuleLib.ServerConfig.Register({
        id = "accueil",
        name = "Accueil des nouveaux",
        group = "reglages_lbdh",
        groupName = "Réglages LBDH",
        order = 6,
        fields = {
            { key = "Actif", name = "Guide des nouveaux", type = "bool", header = "Ce qui est affiché",
              default = D.Actif,
              help = "Décoché : plus rien (fenêtre, liste, F4 guidé, conseils, alertes). !guide reste ouvert à tous." },
            { key = "Accueil", name = "Fenêtre d'arrivée", type = "bool", default = D.Accueil,
              help = "Une seule fois, à la toute première arrivée du joueur." },
            { key = "Liste", name = "Liste « Premiers pas »", type = "bool", default = D.Liste,
              help = "Petite liste à gauche de l'écran, cochée par le serveur : camp, nom, armes, règlement, formation." },
            { key = "GuideF4", name = "F4 guidé", type = "bool", default = D.GuideF4,
              help = "Tant que le nouveau n'a pas de camp, le F4 montre où cliquer (camp, régiment, poste de recrue)." },
            { key = "Conseils", name = "Conseils au bon moment", type = "bool", default = D.Conseils,
              help = "Une phrase, une seule fois : première mort (NLR), mise à terre, vote, hostilité, trêve." },

            { key = "AlerteRecrues", name = "Prévenir les gradés", type = "bool", header = "Recrues",
              default = D.AlerteRecrues,
              help = "Quand un joueur attend au poste de recrue, les sous-officiers, officiers et formateurs de son camp, "
                  .. "et le staff en service, reçoivent une notification." },
            { key = "AlerteApres", name = "Première alerte après (minutes)", type = "int",
              default = D.AlerteApres, min = 1, max = 60 },
            { key = "AlerteRepeter", name = "Rappel toutes les (minutes)", type = "int",
              default = D.AlerteRepeter, min = 2, max = 120 },
            { key = "AlerteMax", name = "Alertes au plus par recrue", type = "int",
              default = D.AlerteMax, min = 1, max = 20 },
            { key = "EtiquetteRecrue", name = "« RECRUE » au-dessus de la tête", type = "bool",
              default = D.EtiquetteRecrue, help = "Visible seulement par les joueurs du même camp." },
            { key = "PuceNouveau", name = "« NOUVEAU » dans le TAB", type = "bool", default = D.PuceNouveau },
            { key = "HeuresNouveau", name = "Puce « NOUVEAU » pendant (heures de jeu)", type = "int",
              default = D.HeuresNouveau, min = 1, max = 100 },
            { key = "Rattrapage", name = "Guide aussi sous (heures de jeu)", type = "int",
              default = D.Rattrapage, min = 0, max = 50,
              help = "Un joueur déjà venu avant l'installation du guide le reçoit aussi s'il a moins de ces heures de jeu "
                  .. "(temps compté par SAM). 0 = seulement les vraies premières connexions." },
            { key = "PostesRecrue", name = "Postes de recrue (commande DarkRP)", type = "strlist",
              default = D.PostesRecrue, help = "Ex. usrecruit, anwarter." },
            { key = "PostesFormateur", name = "Postes de formateur (commande DarkRP)", type = "strlist",
              default = D.PostesFormateur },

            { key = "ReglementURL", name = "Règlement complet (lien)", type = "string", header = "Liens",
              default = D.ReglementURL, max = 300 },
            { key = "DiscordURL", name = "Discord (lien)", type = "string", default = D.DiscordURL, max = 300 },
            { key = "CollectionURL", name = "Collection Workshop (lien)", type = "string", default = D.CollectionURL, max = 300 },

            { key = "TitreAccueil", name = "Titre de la fenêtre d'arrivée", type = "string", header = "Textes",
              default = D.TitreAccueil, max = 120 },
            { key = "ChapoAccueil", name = "Phrase d'introduction", type = "text", default = D.ChapoAccueil },
            { key = "PointsAccueil", name = "Les trois points de l'arrivée", type = "list", default = D.PointsAccueil, max = 3,
              help = "{F4} est remplacé par la touche du joueur.",
              entry = {
                  { key = "titre", name = "Titre", type = "string", max = 60 },
                  { key = "texte", name = "Texte", type = "string", max = 300 },
              } },
            { key = "LigneAnglaise", name = "Ligne en anglais (vide = aucune)", type = "string",
              default = D.LigneAnglaise, max = 300 },
            { key = "Regles", name = "L'essentiel du règlement", type = "list", default = D.Regles, max = 12,
              help = "Page « Règlement » du guide. Garder des phrases courtes ; la référence renvoie au Google Doc.",
              entry = {
                  { key = "texte", name = "Règle", type = "string", max = 400 },
                  { key = "ref", name = "Article", type = "string", max = 40 },
              } },
            { key = "Sanctions", name = "Encart « Sanctions »", type = "text", default = D.Sanctions },
        },
        onApply = function(cfg)
            A.Config = cfg
            if A.ConfigAppliquee then A.ConfigAppliquee(cfg) end
        end,
    })
    return true
end

if not register() then
    -- Même filet que lbdh_activite : jamais `register` branché tel quel sur un
    -- hook (il renvoie true et couperait hook.Call).
    timer.Simple(0, function()
        if A.Config == nil then register() end
    end)
    hook.Add("Initialize", "LBDH_Accueil_Config", function()
        if A.Config == nil then register() end
    end)
end

