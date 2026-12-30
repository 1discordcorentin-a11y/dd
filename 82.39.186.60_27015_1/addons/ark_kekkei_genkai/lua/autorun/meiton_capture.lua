-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/meiton_capture.lua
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

if not SERVER then AddCSLuaFile() end

local JUTSU_ID = "meiton_capture"
local KG_NAME  = "Meiton"

if SERVER then include("ark_sv_blocs/autorun/meiton_capture.lua")(JUTSU_ID, KG_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/meiton_capture.lua, plus envoyee aux joueurs

if CLIENT then
    -- 19/12 : la capture ne pose aucune particule sur le joueur (ses effets sont des entites, retirees par le serveur) :
    -- le StopParticles() d'ici n'effacait chez lui que les particules de ses AUTRES techniques. Message garde, sans effet.
    net.Receive("Meiton_CaptureFX", function()
        net.ReadBool()
    end)
end

