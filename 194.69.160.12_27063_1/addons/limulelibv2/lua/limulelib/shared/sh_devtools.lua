-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_devtools.lua
--[[ LimuleLib v2 — outils de dev (console). PARTAGÉ.
     - limulelib_reload <id>       : recharge un module à chaud (les 2 réalms).
     - limulelib_debug_channels    : liste les canaux de debug connus + leur état.
     - limulelib_debug_channel <c> <0|1> : coupe/active un canal de debug.

     Le hot-reload relit le disque : utile en DEV local (jonction). Sur un serveur
     distant, le client relit sa version téléchargée (reconnexion pour du neuf).
     Réservé superadmin côté serveur. ]]

LimuleLib = LimuleLib or {}

local function doReload(id)
    if not (LimuleLib.Module and LimuleLib.Module.Reload) then return false, "modules indispo" end
    return LimuleLib.Module.Reload(id)
end

if SERVER then
    util.AddNetworkString("LimuleLib.Dev.ReloadReq") -- client -> demande au serveur
    util.AddNetworkString("LimuleLib.Dev.ReloadCl")  -- serveur -> dit aux clients

    local function serverReload(id, ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local ok, err = doReload(id)
        MsgN("[LimuleLib] Reload '" .. tostring(id) .. "' (SV) : " .. (ok and "ok" or tostring(err)))
        return ok
    end

    -- Console serveur : recharge SV/SH puis demande aux clients de recharger CL/SH.
    concommand.Add("limulelib_reload", function(ply, _, args)
        local id = args[1]
        if not id or id == "" then MsgN("Usage : limulelib_reload <id_module>") return end
        if serverReload(id, ply) then
            net.Start("LimuleLib.Dev.ReloadCl") net.WriteString(id) net.Broadcast()
        end
    end)

    -- Demande venue d'un client (superadmin) : recharge la part serveur.
    net.Receive("LimuleLib.Dev.ReloadReq", function(_, ply)
        serverReload(net.ReadString(), ply)
    end)
else
    -- Console client : recharge CL/SH localement puis demande au serveur (superadmin).
    concommand.Add("limulelib_reload", function(_, _, args)
        local id = args[1]
        if not id or id == "" then MsgN("Usage : limulelib_reload <id_module>") return end
        local ok, err = doReload(id)
        MsgN("[LimuleLib] Reload '" .. id .. "' (CL) : " .. (ok and "ok" or tostring(err)))
        net.Start("LimuleLib.Dev.ReloadReq") net.WriteString(id) net.SendToServer()
    end)

    -- Le serveur nous demande de recharger notre part.
    net.Receive("LimuleLib.Dev.ReloadCl", function()
        doReload(net.ReadString())
    end)
end

-- Debug : lister les canaux connus + leur état.
concommand.Add("limulelib_debug_channels", function()
    MsgN("[LimuleLib] Canaux de debug (" .. (SERVER and "SV" or "CL") .. ") :")
    local any = false
    for ch in pairs(LimuleLib.Debug and LimuleLib.Debug.Channels or {}) do
        any = true
        MsgN("  - " .. ch .. " : " .. (LimuleLib.Debug.On(ch) and "ON" or "off"))
    end
    if not any then MsgN("  (aucun canal encore enregistré)") end
end)

-- Debug : couper/activer un canal.  limulelib_debug_channel <canal> <0|1>
concommand.Add("limulelib_debug_channel", function(_, _, args)
    local ch, val = args[1], args[2]
    if not ch or ch == "" then MsgN("Usage : limulelib_debug_channel <canal> <0|1>") return end
    if not (LimuleLib.Debug and LimuleLib.Debug.SetChannel) then return end
    local on = val ~= "0"
    LimuleLib.Debug.SetChannel(ch, on)
    MsgN("[LimuleLib] Canal '" .. ch .. "' -> " .. (on and "ON" or "off"))
end)

