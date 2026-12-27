-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/admin/sh_admin_sam.lua
-- SAM integration: permissions (rank defaults, editable in the SAM menu) and chat commands.
-- The commands call the same server code as the menu. Chat: !jb, !jbteam, !jbrefund, !jbgive, !jbrepair, !jbround, !warn, !warns

local ROLES = { prisonnier = "prisoner", prisoner = "prisoner", gardien = "guard", guard = "guard",
    evade = "escaped", ["évadé"] = "escaped", escaped = "escaped" }
local WARN_LEVELS = { mineur = "minor", minor = "minor", majeur = "major", major = "major", grave = "severe", severe = "severe" }
local ROUND = { prisonniers = "end_prisoners", gardiens = "end_guards", relancer = "restart", plus5 = "add_time" }

local function Register()
    if not sam or not sam.command or not sam.command.new then return end
    if sam.permissions and sam.permissions.add then
        for _, p in ipairs(JailBreak.AdminPerms) do sam.permissions.add(p[1], "Jailbreak", p[2]) end
    end

    -- SAM lets everybody open its own menu (!menu, or "sam menu" in the console): staff only (user rule 2026-12-25).
    -- The permission can be given to another rank in the SAM menu. No SAM file is changed.
    local menu = sam.command.get_command and sam.command.get_command("menu")
    if menu then
        menu.permission = "menu"
        if sam.permissions and sam.permissions.add then sam.permissions.add("menu", "Jailbreak", "admin") end
    end

    -- SAM sends "X did Y to Z" to every player after each command. Keep that message for the admin who ran
    -- the command only (user rule 2026-12-15). Broadcasts outside a command (map change...) are left alone.
    if SERVER and sam.player and sam.player.send_message and not JailBreak.SAMSendMessage then
        local caller
        hook.Add("SAM.CanRunCommand", "JailBreak:SAMQuiet", function(ply)
            caller = ply
            timer.Simple(0, function() caller = nil end)
        end)
        hook.Add("SAM.RanCommand", "JailBreak:SAMQuiet", function() caller = nil end)
        local original = sam.player.send_message
        JailBreak.SAMSendMessage = original
        sam.player.send_message = function(ply, msg, tbl)
            if ply == nil and caller ~= nil and not JailBreak.AdminConfig.samBroadcast then
                if not IsValid(caller) then return end -- the console ran it: nobody needs the message
                return original(caller, msg, tbl)
            end
            return original(ply, msg, tbl)
        end
    end

    sam.command.set_category("Jailbreak")

    sam.command.new("jb")
        :SetPermission("jb_menu", "admin")
        :Help("Ouvre le menu admin Jailbreak")
        :OnExecute(function(ply) if SERVER and IsValid(ply) then JailBreak:AdminOpen(ply) end end)
    :End()

    -- Staff duty mode (gamemode/moderation/sv_duty.lua)
    sam.command.new("service")
        :SetPermission("jb_duty", "admin")
        :Help("Prend ou quitte le service de modération")
        :OnExecute(function(ply) if SERVER and IsValid(ply) then JailBreak:AdminDo(ply, { a = "duty_toggle" }) end end)
    :End()

    sam.command.new("jbteam")
        :SetPermission("jb_setteam", "admin")
        :AddArg("player", { single_target = true })
        :AddArg("text", { hint = "prisonnier | gardien | evade" })
        :Help("Change le rôle d'un joueur")
        :OnExecute(function(ply, targets, role)
            if not SERVER then return end
            role = ROLES[string.lower(role or "")]
            if not role then return JailBreak:AdminReply(ply, "Rôle : prisonnier, gardien ou evade") end
            JailBreak:AdminDo(ply, { a = "setteam", uid = targets[1]:UserID(), team = role })
        end)
    :End()

    sam.command.new("jbrefund")
        :SetPermission("jb_refund", "admin")
        :AddArg("player", { single_target = true })
        :Help("Rembourse la dernière mort non remboursée du round")
        :OnExecute(function(ply, targets)
            if SERVER then JailBreak:AdminDo(ply, { a = "refund_last", uid = targets[1]:UserID() }) end
        end)
    :End()

    sam.command.new("jbgive")
        :SetPermission("jb_give", "admin")
        :AddArg("player", { single_target = true })
        :AddArg("text", { hint = "wood | metal | gunpowder ..." })
        :AddArg("number", { hint = "quantité", min = 1, max = 100, round = true, optional = true, default = 1 })
        :Help("Donne des matériaux")
        :OnExecute(function(ply, targets, res, amount)
            if SERVER then JailBreak:AdminDo(ply, { a = "give_mats", uid = targets[1]:UserID(), mats = { [string.lower(res or "")] = amount or 1 } }) end
        end)
    :End()

    sam.command.new("jbrepair")
        :SetPermission("jb_world", "admin")
        :Help("Répare tous les obstacles cassés")
        :OnExecute(function(ply) if SERVER then JailBreak:AdminDo(ply, { a = "repair_all" }) end end)
    :End()

    -- Warnings (sv_admin_warns.lua). !warn <joueur> <mineur|majeur|grave> <motif>, !warns = his own warnings
    sam.command.new("warn")
        :SetPermission("jb_warn", "admin")
        :AddArg("player", { single_target = true })
        :AddArg("text", { hint = "mineur | majeur | grave" })
        :AddArg("text", { hint = "motif" })
        :Help("Avertit un joueur (points, kick et ban automatiques)")
        :OnExecute(function(ply, targets, level, reason)
            if not SERVER then return end
            level = WARN_LEVELS[string.lower(level or "")]
            if not level then return JailBreak:AdminReply(ply, "Gravité : mineur, majeur ou grave", false) end
            local t = targets[1]
            local ok, msg = JailBreak:WarnAdd(ply, JailBreak:WarnKey(t), t:Nick(), level, reason, "")
            JailBreak:AdminReply(ply, msg, ok)
        end)
    :End()

    sam.command.new("warns")
        :SetPermission("jb_warns_self", "user")
        :Help("Affiche tes avertissements")
        :OnExecute(function(ply) if SERVER and IsValid(ply) then JailBreak:WarnShowOwn(ply) end end)
    :End()

    sam.command.new("jbround")
        :SetPermission("jb_round", "superadmin")
        :AddArg("text", { hint = "prisonniers | gardiens | relancer | plus5" })
        :Help("Finit, relance ou rallonge le round")
        :OnExecute(function(ply, _, what)
            if not SERVER then return end
            local a = ROUND[string.lower(what or "")]
            if not a then return JailBreak:AdminReply(ply, "jbround prisonniers | gardiens | relancer | plus5") end
            JailBreak:AdminDo(ply, { a = a })
        end)
    :End()
end

-- SAM (an addon) loads after the gamemode: register once everything is loaded
if sam and sam.command then
    Register()
else
    hook.Add("Initialize", "JailBreak:AdminSAM", function()
        local ok, err = pcall(Register)
        if not ok then MsgC(Color(255, 90, 95), "[JailBreak admin] SAM registration failed: ", color_white, tostring(err), "\n") end
    end)
end

