-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/cl_staff_access.lua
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

ARK_STAFF = ARK_STAFF or {}
ARK_STAFF.Access = ARK_STAFF.Access or {}

net.Receive("ARK_StaffAccess_Sync", function()
    local len = net.ReadUInt(32)
    if not len or len <= 0 then return end
    local data = net.ReadData(len)
    local json = util.Decompress(data)
    local payload = util.JSONToTable(json or "{}") or {}
    ARK_STAFF.Access.Overrides = payload.overrides or {}
end)

net.Receive("ARK_StaffAccess_SyncGrades", function()
    local len = net.ReadUInt(32)
    if not len or len <= 0 then return end
    local data = net.ReadData(len)
    local json = util.Decompress(data)
    local payload = util.JSONToTable(json or "{}") or {}

    if payload.grades then
        ARK_STAFF.Access.GradeOrder = payload.grades
    end
    if payload.labels then
        ARK_STAFF.Access.GradeLabels = payload.labels
    end

    if ARK_STAFF.Access.GradeOrder then
        ARK_STAFF.Ranks = ARK_STAFF.Ranks or {}
        for _, g in ipairs(ARK_STAFF.Access.GradeOrder) do
            ARK_STAFF.Ranks[g] = g
        end
    end
end)

-- L'editeur de la grille (onglet « Gestion Acces » de l'ancien menu F12) est retire le 18/12/2026 avec ce menu.
-- Restent les deux receptions : F11 lit ces permissions (tickets, HDV staff).
print("[ARK Staff Access] Client loaded")

