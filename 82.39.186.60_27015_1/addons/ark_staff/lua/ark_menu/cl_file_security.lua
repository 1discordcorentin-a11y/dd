-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/cl_file_security.lua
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

if not CLIENT then return end

net.Receive("ARK_SECURE_Heartbeat", function()
    local token = net.ReadString()
    local funcName = net.ReadString()

    local parts = string.Split(funcName, ".")
    local current = _G

    for _, part in ipairs(parts) do
        if current[part] then
            current = current[part]
        else
            current = nil
            break
        end
    end

    if isfunction(current) then
        local info = debug.getinfo(current, "S")
        local source = info and info.source or "unknown"

        net.Start("ARK_SECURE_IntegrityCheck")
            net.WriteString(token)
            net.WriteString(funcName)
            net.WriteString(source)
        net.SendToServer()
    else
        net.Start("ARK_SECURE_IntegrityCheck")
            net.WriteString(token)
            net.WriteString(funcName)
            net.WriteString("nil")
        net.SendToServer()
    end
end)

print("[ARKAIA SECURITY] Client-side file monitor v2 active.")

