-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/sh_playermodels.lua
-- Playermodels used by the teams (user 2026-12-19/20). Registered here because the autorun file of a model
-- addon does not run from inside the gamemode: without this, the hands (c_arms) would be the default ones.
-- The files live in the gamemode's content/ folder (only the models used, 4K textures cut to 2K), which the
-- server mounts and which goes to the clients with the gamemode's own Workshop content addon.
-- Bodygroups of each model: JailBreak.GameplayConfig.bodygroups.models (gameplay/sh_gameplay_config.lua).
JailBreak.PlayerModels = {
    { name = "Prisoner 106", model = "models/trepang/playerm/prisoner106.mdl", hands = "models/trepang/playerm/prisoner106arms.mdl" },
    { name = "UA Marcus",    model = "models/urbanassault/ua_marcus.mdl",      hands = "models/urbanassault/c_arms_marcus.mdl" },
    -- Guards (user 2026-12-23). Files in garrysmod/addons/jailbreak_content (not in the gamemode content/ folder)
    { name = "IGB 106",      model = "models/tpang/playerm/igb106.mdl",        hands = "models/tpang/playerm/igb106arms.mdl" },
}

-- Bodygroups { [name] = submodel } a model shows for a given state, from GameplayConfig.bodygroups.models.
-- has = { helmet = true, kevlar = true, heavy = true, heals = true, ammo = true } (missing = false).
-- Used by the 3D menus (F4) to show a team as it spawns; in game sv_bodygroups.lua does the same live.
function JailBreak:BodygroupLook(model, has)
    local c = self.GameplayConfig.bodygroups
    local m = c and c.models and c.models[string.lower(model or "")]
    local out = {}
    if not m then return out end
    for _, key in ipairs({ "always", "helmet", "kevlar", "heavy", "heals", "ammo" }) do
        local on = key == "always" or (has and has[key]) or false
        for name, values in pairs(m[key] or {}) do
            out[name] = istable(values) and (on and values[1] or values[2]) or values
        end
    end
    return out
end

-- Kevlar a team spawns with (given in GM:PlayerLoadout, players/sv_players.lua)
function JailBreak:SpawnKevlar(teamId)
    return teamId == TEAM_GUARD and self.GameplayConfig.guardKevlar or 0
end

-- What a team wears when it spawns, for BodygroupLook: the 3D menus show it (F4, classes)
function JailBreak:SpawnLook(teamId)
    local kevlar, heavyAt = self:SpawnKevlar(teamId), self.GameplayConfig.bodygroups.heavyKevlarAt
    return { helmet = teamId == TEAM_GUARD, kevlar = kevlar > 0, heavy = heavyAt ~= nil and kevlar >= heavyAt }
end

for _, m in ipairs(JailBreak.PlayerModels) do
    player_manager.AddValidModel(m.name, m.model)
    if m.hands then player_manager.AddValidHands(m.name, m.hands, 0, "00000000") end
    util.PrecacheModel(m.model)
end

