-- oink.industries
-- lua source: addons/ark_core/lua/autorun/!!!!!_sh_ark_chrono_chargement.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CHRONO DU CHARGEMENT, COTE JOUEUR (16/12/2026). Mesure seule : rien n'est modifie en jeu.
--
-- Nom en « !!!!! » : c'est le premier fichier Lua du projet lu par le client. Instants releves :
--   lua      ce fichier est lu : debut de notre Lua ;
--   mode     OnGamemodeLoaded : nos addons et nos entites sont lus ;
--   init     Initialize ;
--   entites  InitPostEntity. Garry's Mod relit tous les materiaux et toutes les textures entre « mode » et ici,
--            a chaque connexion (LuaGameSystem::LevelInitPreEntity), sans que notre code y puisse rien ;
--   image    premiere image dessinee apres InitPostEntity.
-- Un seul envoi d'une dizaine d'octets, 3 s apres la premiere image. Lecture : sv_mesure_connexion.lua (journal connexion_duree).

local NOM = "Ark_ChronoChargement"

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(NOM)
    return
end

if ARK_ChronoChargement then return end   -- fichier relu a chaud : la mesure est deja faite
local T = { lua = SysTime() }
ARK_ChronoChargement = T

local function Marquer(quoi)
    if not T[quoi] then T[quoi] = SysTime() end
end

hook.Add("OnGamemodeLoaded", NOM, function() Marquer("mode") end)
hook.Add("Initialize", NOM, function() Marquer("init") end)

-- Dixiemes de seconde, bornes a 16 bits ; 65535 = instant jamais vu.
local function Dixiemes(a, b)
    if not (a and b) then return 65535 end
    return math.Clamp(math.Round((b - a) * 10), 0, 65534)
end

-- Meme lancement du jeu que la connexion precedente : map et modeles etaient deja en memoire.
local function DejaLance()
    local depart = math.floor(os.time() - SysTime())
    local avant = tonumber(file.Read("ark_chrono_lancement.txt", "DATA") or "") or 0
    file.Write("ark_chrono_lancement.txt", tostring(depart))
    return math.abs(depart - avant) <= 5
end

local function Envoyer()
    local deja = DejaLance()
    net.Start(NOM)
    net.WriteUInt(math.Clamp(math.Round(T.lua), 0, 65535), 16)   -- secondes depuis le lancement du jeu
    net.WriteUInt(Dixiemes(T.lua, T.mode), 16)
    net.WriteUInt(Dixiemes(T.mode, T.init), 16)
    net.WriteUInt(Dixiemes(T.mode, T.entites), 16)
    net.WriteUInt(Dixiemes(T.entites, T.image), 16)
    net.WriteBool(deja)
    net.WriteBool(jit.arch == "x64")
    net.SendToServer()
end

hook.Add("InitPostEntity", NOM, function()
    Marquer("entites")
    hook.Add("PostRender", NOM, function()
        Marquer("image")
        hook.Remove("PostRender", NOM)
        timer.Simple(3, Envoyer)
    end)
end)

