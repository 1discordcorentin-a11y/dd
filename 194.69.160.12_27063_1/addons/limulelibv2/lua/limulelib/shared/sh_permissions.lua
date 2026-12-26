-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/shared/sh_permissions.lua
--[[ LimuleLib v2 — wrapper de permissions.
     Agnostique de l'admin mod : passe par CAMI (le standard), avec support
     explicite de SAM et fallback SuperAdmin. ]]

LimuleLib = LimuleLib or {}
LimuleLib.Permissions = LimuleLib.Permissions or {}

function LimuleLib.HasPermission(ply, permission)
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    -- Beaucoup d'admin mods ajoutent un ply:HasPermission()
    if ply.HasPermission and ply:HasPermission(permission) then return true end

    -- Support explicite de SAM
    if sam and sam.is_command_active then
        local has = false
        if sam.has_permission then
            has = sam.has_permission(ply, permission)
        elseif sam.ranks and sam.ranks.has_permission then
            local rank = ply.sam_get_rank and ply:sam_get_rank() or "user"
            has = sam.ranks.has_permission(rank, permission)
        end
        if has then return true end
    end

    -- CAMI : standard supporté par la grande majorité des admin mods
    if CAMI and CAMI.PlayerHasAccess then
        local access = false
        CAMI.PlayerHasAccess(ply, permission, function(b) access = b end)
        if access then return true end
    end

    return ply:IsSuperAdmin()
end

-- Déclare une permission pour que les admin mods (via CAMI) la voient dans leur config.
function LimuleLib.RegisterPermission(permission, helpText, defaultRank)
    defaultRank = defaultRank or "superadmin"
    helpText = helpText or ("Permission LimuleLib : " .. permission)

    LimuleLib.Permissions[permission] = { default = defaultRank, desc = helpText }

    if CAMI then
        CAMI.RegisterPrivilege({
            Name = permission,
            MinAccess = defaultRank,
            Description = helpText,
        })
    end
end

