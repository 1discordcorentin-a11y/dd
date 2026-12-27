-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/chat/sh_chat.lua
-- Chat settings, shared by server and client.
JailBreak.ChatConfig = {
    maxLength = 120, -- characters: the engine cuts "say" at about 126 bytes
    rate = 1,        -- seconds between two messages of one player (anti spam)
    history = 100,   -- messages kept in the chat window
    fade = 8,        -- seconds before a message fades out while the chat is closed
}

-- Slash commands proposed while typing "/" and listed by /aide. The code of each one is in sv_chat.lua.
-- arg: "player" = proposes the connected players, a list = proposes these choices, "text" = free text, nil = nothing to add
-- after: choices proposed after the player. perm: SAM permission, super: superadmins only (the others don't see it).
JailBreak.ChatCommands = {
    { cmd = "aide",     desc = "liste des commandes" },
    { cmd = "me",       desc = "action", arg = "text" },
    { cmd = "mp",       desc = "message privé", arg = "player" },
    { cmd = "coins",    desc = "voir tes coins" },
    { cmd = "vote",     desc = "voter pour le serveur et gagner des coins" },
    { cmd = "merci",    desc = "remercier pour un cadeau" },
    { cmd = "report",   desc = "signaler un joueur", arg = "player" },
    { cmd = "ticket",   desc = "appeler le staff", arg = "text" },
    { cmd = "jb",       desc = "menu admin", perm = "jb_menu" },
    { cmd = "service",  desc = "service de modération", perm = "jb_duty" },
    { cmd = "jbedit",   desc = "éditeur de carte", super = true },
    { cmd = "jbcoins",  desc = "donner des coins", arg = "player", after = { "100", "500", "1000" }, perm = "jb_coins" },
    { cmd = "jbcadeau", desc = "lancer un cadeau gratuit", arg = { "round", "radio", "xp" }, perm = "jb_coins" },
    { cmd = "jbstop",   desc = "arrêter un cadeau", arg = { "round", "radio", "xp" }, perm = "jb_coins" },
    { cmd = "jbbilan",  desc = "bilan des coins", perm = "jb_coins" },
}

-- Commands this player may use
function JailBreak:ChatCommandsOf(ply)
    local out = {}
    for _, c in ipairs(self.ChatCommands) do
        if (not c.super or ply:IsSuperAdmin()) and (not c.perm or self:AdminCan(ply, c.perm)) then out[#out + 1] = c end
    end
    return out
end

-- "p" for prisoners and escaped (they share the team channel), "g" for guards
function JailBreak:ChatSide(ply)
    if not IsValid(ply) then return nil end
    if ply:Team() == TEAM_GUARD then return "g" end
    if ply:Team() == TEAM_PRISONER or ply:Team() == TEAM_ESCAPED then return "p" end
    return "s"
end

