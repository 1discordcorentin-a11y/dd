-- oink.industries
-- lua source: addons/guthscp-066/lua/guthscp/modules/guthscp066/main.lua
local guthscp = _G.guthscp
local spec = guthscp.require_file("guthscp/modules/guthscp066/definitions.lua", guthscp.REALMS.SHARED)
local MODULE = {name = spec.name, author = "LockDown", version = "2.0.0", description = "SCP-066 : CG abeille ; CD onde sonore ; R éric ?.",
    icon = "ld_content/icons/scp-foundation.png", dependencies = {base = "2.6.0"}, spec = spec, options = {}}
local form, section = {}, nil
for _, option in ipairs(spec.options) do
    if section ~= option.section then section = option.section form[#form + 1] = section end
    local meta = table.Copy(option)
    meta.id = meta.key
    MODULE.options[meta.key] = meta
    form[#form + 1] = meta
end
-- Migre les reglages v1 et maintient les bornes liees coherentes (table -> nil).
local function parse(config)
    for old, key in pairs({cooldown = "primary_cooldown", secondary_cooldown = "secondary_cooldown", damage = "damage", range = "range", heal = "heal", regen = "health_regen", keycard_level = "keycard_level", enabled = "enabled"}) do
        local value, meta = config[spec.id .. "_" .. old], MODULE.options[key]
        if value ~= nil and meta and config[key] == meta.default then config[key] = value end
    end
    if spec.id == "682" then
        config.max_size = math.max(config.min_size, config.max_size)
        config.regen_size_limit = math.Clamp(config.regen_size_limit, config.min_size, config.max_size)
    elseif spec.id == "149" then
        config.symptom_delay = math.min(config.symptom_delay, config.infection_duration - 0.2)
        config.severe_delay = math.Clamp(config.severe_delay, config.symptom_delay, config.infection_duration - 0.1)
    elseif spec.id == "1166" then config.revive_max_delay = math.max(config.revive_min_delay, config.revive_max_delay) end
    for key, oldPath in pairs({call_sounds = "eric.mp3", sting_sounds = "abeille.mp3", wave_sounds = "beth.mp3"}) do
        local choices = config[key]
        if istable(choices) and #choices == 1 and choices[1] == oldPath then
            config[key] = table.Copy(MODULE.options[key].default)
        end
    end
end
MODULE.menu = {config = {form = form, parse = parse}}
-- Charge les realms dans l'ordre afin d'enregistrer le runtime une seule fois (aucun retour).
function MODULE:init()
    local path = "guthscp/modules/" .. self.id .. "/"
    guthscp.require_file(path .. "shared.lua", guthscp.REALMS.SHARED)
    guthscp.require_file(path .. "sound.lua", guthscp.REALMS.SHARED)
    guthscp.require_file(path .. "server.lua", guthscp.REALMS.SERVER)
    guthscp.require_file(path .. "client.lua", guthscp.REALMS.CLIENT)
end
return MODULE

