-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/shared/config.lua
Aeris.Chatbox.Config = Aeris.Chatbox.Config or {}

local CFG = Aeris.Chatbox.Config

CFG.LocalRadius = 500
CFG.Size = {default = 110, min = 80, max = 140}
CFG.SizePreviewCount = 5
CFG.ScreenMargin = 40
CFG.HudDuration = 5
CFG.HudFade = 0.5
CFG.PreviewBackgroundAlpha = 0.2
CFG.PreviewColorOverlay = 0.2
CFG.LightTextLuminance = 180
CFG.LightTextMinChannel = 210
CFG.LightTextMaxDelta = 60

CFG.ChatTextTypes = {
    joinleave = false,
    namechange = true,
    servermsg = true,
    teamchange = true,
    chat = false,
    none = true,
}

CFG.Materials = {
    pattern = "aeris/scoreboard/pattern.png",
}

CFG.Pattern = {
    sourceSize = 500,
    scale = 0.3,
}

CFG.Anim = {
    open = 0.2,
    close = 0.15,
    slide = 16,
    fade = 0.25,
    tabStagger = 0.03,
}

CFG.Roll = {
    DefaultMin = 1,
    DefaultMax = 100,
    LimitMin = 1,
    LimitMax = 1000000,
    Cooldown = 2,
    Duration = 1.7,
    Bits = 20,
}

CFG.Commands = {
    { name = "/me", args = "<action>", description = "Décrire une action de ton personnage" },
    { name = "//", args = "<message>", description = "Parler à tout le serveur (HRP)" },
    { name = "/roll", args = "[max]", description = "Lancer deux dés" },
    { name = "/give", args = "<montant>", description = "Donner de l'argent à la personne visée" },
    { name = "/dropmoney", args = "<montant>", description = "Poser de l'argent au sol" },
    { name = "!pm", args = "<joueur> <message>", description = "Envoyer un message privé" },
    { name = "!ticket", args = "[problème]", description = "Appeler le staff" },
    { name = "!groupe", description = "Voir ton groupe, le quitter ou exclure un membre" },
    { name = "!afk", description = "Passer en mode AFK et compter les moutons" },
    { name = "!nouveautes", description = "Voir les dernières nouveautés du serveur" },
    { name = "!tag", description = "Gagner des diamants avec le tag Aeris" },
    { name = "!rewards", description = "Ouvrir les récompenses du jour" },
    { name = "!missions", description = "Suivre tes 3 missions du jour et trouver un Ranger" },
    { name = "!tutoriel", description = "Faire ou refaire le tutoriel" },
    { name = "!ambiance", description = "Régler le volume de la météo et des sons de la map" },
    { name = "!animlevel", args = "<niveaux>", description = "Perso anim : ajouter des niveaux", anim = true },
    { name = "!animpokemonlevel", args = "<niveaux>", description = "Perso anim : ajouter des niveaux Pokémon", anim = true },
    { name = "!animsp", args = "<points>", description = "Perso anim : ajouter des points de compétence", anim = true },
    { name = "!animitem", args = "<classname> [nombre]", description = "Perso anim : se donner un item", anim = true },
    { name = "!animmoney", args = "<montant>", description = "Perso anim : se donner de l'argent", anim = true },
    { name = "!animpoke", args = "<pokemon_id>", description = "Perso anim : changer de Pokémon", anim = true },
}

CFG.Colors = {
    tagHRP = { 84, 84, 84 },
    tagRoll = { 22, 119, 242 },
    tagServer = { 237, 66, 60 },
    rank = { 219, 9, 9 },
    name = { 140, 140, 140 },
    content = { 100, 100, 100 },
    pattern = Color(255, 255, 255, 255 * 0.02),
    primary = Color(22, 119, 242),
}

CFG.Ranks = {
    ["superadmin"] = {
        name = "Directeur",
        color = { 255, 0, 0 },
    },
}

CFG.LocalRadiusSqr = CFG.LocalRadius ^ 2

