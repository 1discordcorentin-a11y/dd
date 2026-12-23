-- oink.industries
-- lua source: addons/ld_collier049/lua/collier049/sh_config.lua
COL049 = COL049 or {}

COL049.Config = {
    ------------------------------------------------------------
    -- Rôles définis dans darkrpmodification/lua/darkrp_customthings/jobs.lua.
    ------------------------------------------------------------
    -- Constante du métier DarkRP ciblé par le collier.
    SubjectTeam = "TEAM_SCP049",
    -- Nom exact d'un métier ou d'une catégorie autorisée à utiliser le kit.
    SecurityJobs = {
        ["Sécurité"] = true,
    },
    -- Métiers ou catégories qui reçoivent aussi les alertes (en plus de la Sécurité).
    AlertJobs = {
        ["Administratif"] = true,
    },
    -- Grades staff : tous les droits + alertes
    StaffGroups = { ["superadmin"] = true, ["admin"] = true },

    ------------------------------------------------------------
    -- COLLIER
    ------------------------------------------------------------
    -- Qui reçoit les messages de routine (collier posé / retiré, longe, sédation) :
    --   "security" = Sécurité + AlertJobs + staff (par défaut)  |  "self" = seulement le joueur qui agit  |  "none" = personne
    -- Les alertes graves (longe cassée, tentative de forcer le collier, brèche) partent TOUJOURS vers la Sécurité.
    RoutineMessages = "security",
    AttachTime = 3,          -- secondes à maintenir pour poser le collier
    RemoveTime = 5,          -- secondes à maintenir pour le retirer
    UseRange = 90,           -- portée pour poser / retirer (unités)
    BlockAttacks = true,     -- le sujet ne peut plus attaquer (clic gauche / droit)
    BlockDamage = true,      -- le sujet ne peut plus infliger de dégâts (toucher mortel, etc.)
    BlockedWeapons = { scp049 = true }, -- SWEP attribué à TEAM_SCP049 dans jobs.lua

    ------------------------------------------------------------
    -- LONGE
    ------------------------------------------------------------
    LeashLength = 140,       -- longueur de la longe (unités, ~2,7 m)
    LeashBreak = 600,        -- au-delà, la longe casse et l'alerte part
    LeashRange = 150,        -- portée pour accrocher la longe

    ------------------------------------------------------------
    -- SÉDATION
    ------------------------------------------------------------
    SedateTime = 8,          -- durée de la sédation (s)
    SedateCooldown = 30,     -- délai entre deux injections (s)
    SedateSpeed = 0.35,      -- vitesse du sujet pendant la sédation (x)
    SedateRange = 400,       -- portée de la télécommande (si pas de longe)

    ------------------------------------------------------------
    -- BRÈCHE (le sujet force le collier en maintenant R)
    ------------------------------------------------------------
    AllowBreach = true,
    BreachTime = 25,         -- secondes de forçage continu pour briser le collier
    BreachAlertAt = 0.15,    -- alerte "tentative" à 15 % de progression

    ------------------------------------------------------------
    -- GPS
    ------------------------------------------------------------
    ShowGPS = true,          -- la Sécurité voit la position du sujet en direct

    ------------------------------------------------------------
    -- Réglage du collier sur le cou (si ton modèle de 049 est atypique)
    ------------------------------------------------------------
    NeckBone = "ValveBiped.Bip01_Neck1",
    CollarOffset = Vector(-1.5, 0.5, 0),   -- le long du cou (+ = vers la tête) / vers l'avant / sur le côté
    CollarAngle = Angle(0, 0, 0),
    CollarScale = 1.0,

    ------------------------------------------------------------
    -- MODE TEST : tout le monde est Sécurité, les bots sont des sujets,
    -- et "collier_soi" pose le collier sur soi. >>> false SUR UN VRAI SERVEUR <<<
    ------------------------------------------------------------
    DebugMode = false,

    ------------------------------------------------------------
    -- TEXTES
    ------------------------------------------------------------
    Language = "auto",        -- "auto" = langue du jeu de chaque joueur (FR/EN) | "fr" | "en" = forcée
    ServerLanguage = "fr",    -- langue du journal / de la console serveur en mode auto
}
-- TEXTES (fr / en) — modifiables ici
COL049.Langs = {
    fr = {
        Attached = "Collier de confinement verrouillé sur %s.",
        Removed = "Collier de %s retiré par %s.",
        LeashOn = "%s est tenu en longe par %s.",
        LeashOff = "Longe de %s détachée.",
        LeashBroke = "LONGE ROMPUE : %s s'est éloigné de son escorte !",
        Sedated = "Sédation injectée à %s.",
        SedateCooldown = "Injecteur en recharge : %d s.",
        BreachTry = "ALERTE : %s tente de forcer son collier !",
        Breach = "BRÈCHE : %s a brisé son collier !",
        NotAllowed = "Tu n'es pas autorisé à utiliser ce kit.",
        NotSubject = "Ce n'est pas un sujet compatible avec le collier.",
        YouCollared = "Ton collier est verrouillé : tes capacités sont inhibées. (Maintiens R pour tenter de le forcer)",
        YouFree = "Ton collier a été retiré.",
        YouSedated = "Une injection te fait vaciller...",
    },
    en = {
        Attached = "Containment collar locked on %s.",
        Removed = "%s's collar removed by %s.",
        LeashOn = "%s is on a leash held by %s.",
        LeashOff = "%s's leash detached.",
        LeashBroke = "LEASH BROKEN: %s got away from their escort!",
        Sedated = "Sedative injected into %s.",
        SedateCooldown = "Injector recharging: %d s.",
        BreachTry = "ALERT: %s is trying to force their collar!",
        Breach = "BREACH: %s broke their collar!",
        NotAllowed = "You are not allowed to use this kit.",
        NotSubject = "This is not a subject compatible with the collar.",
        YouCollared = "Your collar is locked: your abilities are inhibited. (Hold R to try to force it)",
        YouFree = "Your collar was removed.",
        YouSedated = "An injection makes you stagger...",
    },
}
-- Langue : Config.Language = "auto" -> chaque joueur voit la langue de SON jeu (gmod_language : fr -> français, sinon anglais)
--          "fr" ou "en" -> langue forcée pour tout le monde. Les messages du serveur voyagent sous forme de clé
--          et sont traduits chez chaque joueur.
-- choix du joueur : convar « thriller_langue » (fr / en, vide = langue du jeu), partagée par tous les addons de Thriller
local function GameLang()
    local cv = GetConVar("gmod_language"); local g = cv and cv:GetString() or "en"
    return string.sub(g, 1, 2) == "fr" and "fr" or "en"
end
if CLIENT then
    if not GetConVar("thriller_langue") then CreateClientConVar("thriller_langue", "", true, true, "Langue des addons de Thriller : fr / en (vide = langue du jeu)") end
    if not GetConVar("thriller_langue_jeu") then CreateClientConVar("thriller_langue_jeu", "", false, true) end
    hook.Add("InitPostEntity", "ThrillerLangue", function() RunConsoleCommand("thriller_langue_jeu", GameLang()) end)
end
local function PickLang(force)
    local c = force or COL049.Config.Language or "auto"
    if c ~= "auto" then return COL049.Langs[c] and c or "en" end
    if CLIENT then
        local v = GetConVar("thriller_langue"); v = v and v:GetString() or ""
        if COL049.Langs[v] then return v end
        return GameLang()
    end
    return COL049.Config.ServerLanguage or "fr"
end
COL049.PickLang = PickLang
-- langue d'un joueur précis, côté serveur (pour les textes qui ne passent pas par nos messages réseau)
function COL049.LangOf(ply)
    local c = COL049.Config.Language or "auto"
    if c ~= "auto" then return PickLang() end
    if not (IsValid(ply) and ply:IsPlayer()) then return PickLang() end
    local v = ply:GetInfo("thriller_langue")
    if COL049.Langs[v] then return v end
    v = ply:GetInfo("thriller_langue_jeu")
    return COL049.Langs[v] and v or PickLang()
end
-- « Cle#3 » = 3e élément d'une liste de textes (ex. goûts des bonbons)
local function Look(t, key)
    if not t then return nil end
    local v = t[key]
    if v ~= nil then return v end
    local b, i = string.match(key, "^(.-)#(%d+)$")
    if b and istable(t[b]) then return t[b][tonumber(i)] end
end
local function Fmt(lang, key, args)
    if key == "@bi" then return tostring((lang == "fr" and args[1] or args[2]) or args[1] or "") end
    if key == "@bif" then
        local f = tostring((lang == "fr" and args[1] or args[2]) or args[1] or "")
        local ok, r = pcall(string.format, f, unpack(args, 3, math.max(#args, 2)))
        return ok and r or f
    end
    local s = Look(COL049.Langs[lang] or COL049.Langs.en, key) or Look(COL049.Langs.en, key) or key
    if #args > 0 then local ok, r = pcall(string.format, s, unpack(args)) if ok then return r end end
    return s
end
-- décode un texte venu du serveur (peut contenir des clés imbriquées / concaténées) dans la langue voulue
function COL049.Tr(s, lang)
    if not isstring(s) or not string.find(s, "\1", 1, true) then return s end
    lang = lang or PickLang()
    return (string.gsub(s, "\1(.-)\3", function(j)
        local t = util.JSONToTable(j)
        if not istable(t) or not t.k then return "" end
        local args = {}
        for i = 1, tonumber(t.n) or 0 do
            local a = t.a and t.a[i]
            if isstring(a) then a = COL049.Tr(string.gsub(string.gsub(a, "\4", "\1"), "\5", "\3"), lang) end
            args[i] = a == nil and "" or a
        end
        return Fmt(lang, t.k, args)
    end))
end
function COL049.L(key, ...)
    local n, args = select("#", ...), { ... }
    if SERVER and (COL049.Config.Language or "auto") == "auto" then
        local enc = {}
        for i = 1, n do
            local a = args[i]
            if isstring(a) then a = string.gsub(string.gsub(a, "\1", "\4"), "\3", "\5") elseif a ~= nil and not isnumber(a) then a = tostring(a) end
            enc[i] = a
        end
        return "\1" .. util.TableToJSON({ k = key, n = n, a = enc }) .. "\3"
    end
    for i = 1, n do if isstring(args[i]) then args[i] = COL049.Tr(args[i]) end end
    return Fmt(PickLang(), key, args)
end
-- texte bilingue écrit directement dans le code : COL049.Bi("français", "english")
function COL049.Bi(fr, en) return COL049.L("@bi", fr, en) end
-- idem avec format : COL049.BiF("%d pièces", "%d parts", n)
function COL049.BiF(fr, en, ...) return COL049.L("@bif", fr, en, ...) end

