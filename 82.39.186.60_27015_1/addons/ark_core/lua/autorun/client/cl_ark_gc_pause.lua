-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_gc_pause.lua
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

if not CLIENT then return end

-- PAUSE DU GC CLIENT (07/12/2026) : des cycles plus courts, donc des a-coups plus petits.
--
-- L'a-coup du GC cote client (~20 ms toutes les ~20 s au repos, sonde au banc) est la phase ATOMIQUE de LuaJIT,
-- qui ne se decoupe pas : elle reparcourt la liste de TOUS les userdata, y compris les Vector et Angle jetes
-- depuis le debut du cycle (lj_gc_separateudata). Au repos, le client en cree ~120 par image. Juste apres un
-- cycle, l'atomique vaut ~5 ms ; 20 s plus tard, ~20 ms. Le nombre de userdata a reparcourir depend de la
-- quantite de dechets permise par cycle, donc de la pause : avec la pause par defaut (200 %), un cycle part a
-- 2 fois la memoire vivante (~77 Mo de dechets). Avec une pause plus basse, les cycles sont plus frequents et
-- chaque atomique est plus courte. Le prix : un peu plus de GC en moyenne (le marquage du tas vivant revient
-- plus souvent). L'image ne change pas.
--
-- Banc leger, au repos, 90 s par reglage, machine calme (262 i/s) :
--   pause 200 : 7 cycles, chacun donne une image de plus de 30 ms (max 36 ms) ; tas 86-173 Mo ; image moyenne 3,81 ms
--   pause 150 : 12 cycles, a-coups de 20 a 26 ms, aucune image de plus de 30 ms ; tas 83-137 Mo ; image moyenne 3,85 ms
-- 120 a l'air encore mieux sur un 2e tour bruite (machine chargee), a remesurer avant de descendre.
--
-- A l'inverse du serveur (sv_gc_tuning.lua, pause 180), ou l'atomique tenait surtout au tas vivant.
-- Convar NON archivee : la valeur du code s'applique a tous ; ark_gc_pause_cl sert aux essais, le temps d'une session.
local cv = CreateClientConVar("ark_gc_pause_cl", "150", false, false,
    "Pause du GC Lua client en % (200 = defaut LuaJIT). Plus bas = a-coups du GC plus courts, un peu plus de GC en moyenne.",
    110, 400)

local function Appliquer()
    collectgarbage("setpause", math.Clamp(cv:GetInt(), 110, 400))
end

Appliquer()
cvars.AddChangeCallback("ark_gc_pause_cl", Appliquer, "ARK_GCPauseCL")

