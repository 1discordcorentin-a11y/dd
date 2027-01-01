-- oink.industries
-- lua source: addons/lp_afk/lua/darkrp_modules/lp_afk/sh_afk.lua
DarkRP.registerDarkRPVar("AFK", net.WriteBit, fn.Compose{tobool, net.ReadBit})
DarkRP.declareChatCommand{
    command = "afk",
    description = "Passer en mode AFK ou reprendre la partie",
    delay = 1
}

-- Après les métiers RP pour conserver leurs identifiants. La commande interne
-- doit être distincte de /afk, qui ouvre et ferme la pause.
hook.Add("postLoadCustomDarkRPItems", "LPAFK.Metier", function()
    TEAM_LP_AFK = DarkRP.createJob("AFK", {
        color = Color(198, 163, 94),
        model = RPExtraTeams[GAMEMODE.DefaultTeam].model,
        modelePersonnage = true,
        description = "En pause",
        weapons = {},
        command = "lpafkinterne",
        max = 0, salary = 0, admin = 0,
        vote = false, hasLicense = false, candemote = false,
        category = "Civils", lp_cacheF4 = true,
        customCheck = function(p) return SERVER and p.LPAFKCible == TEAM_LP_AFK end,
        CustomCheckFailMsg = "Utilise /afk pour te mettre en pause.",
    })
end)

