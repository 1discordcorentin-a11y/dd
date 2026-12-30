-- oink.industries
-- lua source: addons/ark_fpsboost/lua/autorun/client/cl_fps_etat.lua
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

-- LE MODE DU JOUEUR, LU PAR LE SERVEUR SANS AUCUN MESSAGE : ply:GetInfoNum("ark_fps_etat", -1). Le jeu transmet lui-meme ce
-- reglage (FCVAR_USERINFO), seulement quand il change. Pour compter les modes et comparer les coupures ; un joueur peut y
-- ecrire n'importe quoi : jamais une decision de jeu dessus.
--   unites    mode en vigueur : 0 jamais choisi (Qualite par defaut), 1 Qualite, 2 Performance, 3 Ultra
--   dizaines  1 = multicoeur vraiment allume
--   centaines 1 = reglages changes un par un par-dessus ce mode (« personnalise »)
--   milliers  numero de la derniere question a laquelle il a repondu (cl_fps_choix.lua)
-- Exemple : 2012 = a repondu a la question 2, Performance, multicoeur allume. -1 = pas encore arrive.

if SERVER then return end

ARK_FPS = ARK_FPS or {}
local F = ARK_FPS

-- pas archive : une valeur d'une autre soiree ne doit jamais partir a la connexion
local CV = CreateClientConVar("ark_fps_etat", "-1", false, true, "Mode FPS lu par le serveur, pour les comptes (aucun effet)")
local MODES = { quality = 1, boost = 2, ultra = 3 }

local function Dire()
    if not (F.Choix and F.Mode) then return end
    local mc = GetConVar("gmod_mcore_test")
    local question = math.Clamp(math.floor(tonumber(file.Read("ark_fps_question.txt", "DATA") or "") or 0), 0, 99)
    local v = (MODES[F.Choix() or ""] or 0) + (mc and mc:GetString() == "1" and 10 or 0)
        + (F.Mode() == "perso" and 100 or 0) + question * 1000
    if CV:GetString() ~= tostring(v) then RunConsoleCommand("ark_fps_etat", tostring(v)) end
end

hook.Add("ARK_FPS_Change", "ARK_FPS_Etat", function() timer.Simple(0, Dire) end)
hook.Add("InitPostEntity", "ARK_FPS_Etat", function()
    Dire()
    timer.Create("ARK_FPS_Etat", 60, 0, Dire)   -- filet : le multicoeur change aussi a la main, dans la console
end)

