-- oink.industries
-- lua source: addons/ld_site_ai/lua/sam/modules/sh_ld_astra.lua
-- Remet le cœur en place et confirme le résultat à l'auteur (Player ou console).
local function executeReset(ply)
    if CLIENT then return end
    local success = LD_Astra and LD_Astra.Reset(ply)
    if IsValid(ply) then
        ply:ChatPrint(success and "ASTRA · Cœur remis sur le socle."
            or "ASTRA · Impossible de rétablir le socle sur cette carte.")
    else
        MsgN(success and "[Astra] Coeur remis sur le socle."
            or "[Astra] Impossible de retablir le socle sur cette carte.")
    end
end

-- Sauvegarde le socle actuel sur la carte (Player ou console).
local function executeSavePosition(ply)
    if CLIENT then return end
    local success, reason
    if LD_Astra and LD_Astra.SavePosition then success, reason = LD_Astra.SavePosition(ply) end
    if IsValid(ply) then
        ply:ChatPrint(success and "ASTRA · Position et orientation du socle enregistrées."
            or "ASTRA · " .. (reason or "Le socle est indisponible."))
    else
        MsgN(success and "[Astra] Position et orientation du socle enregistrees."
            or "[Astra] Impossible d'enregistrer la position du socle.")
    end
end

local commands = {
    { name = "astra_reset", permission = "LD_Astra_Reset", execute = executeReset,
        help = "Remet le cœur d’ASTRA sur le socle et réinitialise la procédure." },
    { name = "astra_savepos", permission = "LD_Astra_SavePosition", execute = executeSavePosition,
        help = "Enregistre la position et l’orientation du socle d’ASTRA sur cette carte." }
}

-- Enregistre la commande SAM sur le realm courant (-> booléen).
local function register()
    local command = sam and sam.command
    if not command or not command.new then return false end

    command.set_category("SCP")
    for _, entry in ipairs(commands) do
        if not command.get_command(entry.name) then
            command.new(entry.name)
                :SetPermission(entry.permission, "admin")
                :Help(entry.help)
                :DisableNotify()
                :OnExecute(entry.execute)
            :End()
        end
    end
    return true
end

if SERVER then
    -- Identifie les rangs de modération, y compris les héritiers d'admin (nom -> booléen).
    local function isStaff(ranks, rankName)
        local ancestor, seen = rankName, {}
        while ancestor and not seen[ancestor] do
            if ancestor == "admin" or ancestor == "superadmin" then return true end
            seen[ancestor] = true
            local rank = ranks.get_rank(ancestor)
            ancestor = rank and rank.inherit
        end
        if ancestor then return false end
        return ranks.has_permission(rankName, "ban")
            or ranks.has_permission(rankName, "manage_players")
            or ranks.has_permission(rankName, "goto")
    end

    -- Attribue le droit par défaut aux rangs staff sans écraser un choix explicite.
    local function grantStaff()
        local ranks = sam and sam.ranks
        if not ranks or not ranks.ranks_loaded or not ranks.ranks_loaded() or not register() then return end
        for rankName, rank in pairs(ranks.get_ranks()) do
            if rankName ~= "superadmin" and isStaff(ranks, rankName) then
                for _, entry in ipairs(commands) do
                    if rank.data.permissions[entry.permission] == nil then
                        ranks.give_permission(rankName, entry.permission)
                    end
                end
            end
        end
    end

    hook.Add("SAM.LoadedRanks", "LD.Astra.SAM", grantStaff)
    if register() then grantStaff() end
    return function()
        if not register() then return false end
        grantStaff()
        return true
    end
end

register()
return register

