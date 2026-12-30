-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_netupdate.lua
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

local cooldown = 0
hook.Add( "InitPostEntity", "RequestFullPlayerUpdate", function()
    gameevent.Listen( "OnRequestFullUpdate" )
    hook.Add( "OnRequestFullUpdate", "RequestFullPlayerUpdate", function( data )
        if data.userid != LocalPlayer():UserID() then return end
        if cooldown > CurTime() then return end

        net.Start( "RequestFullPlayerUpdate" )
        net.SendToServer()

        cooldown = CurTime() + 5
    end)

    net.Start( "RequestFullPlayerUpdate" )
    net.SendToServer()
end)

