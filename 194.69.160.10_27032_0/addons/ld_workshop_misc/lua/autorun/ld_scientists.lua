-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/autorun/ld_scientists.lua
local handsPath = "models/uif/scientists/uif_viewmodel.mdl"
local coatSets = {
    { suffix = "a", label = "Biologie, Chimie, Num?rique" },
    { suffix = "b", label = "Physique, Ing?nierie, Social" }
}

for scientist = 1, 9 do
    for _, coatSet in ipairs(coatSets) do
        local name = string.format("LockDown - Scientifique UIF %02d (%s)", scientist, coatSet.suffix:upper())
        local modelPath = string.format("models/lockdown/scientists/ld_scientist_uif_%02d_%s.mdl", scientist, coatSet.suffix)

        local displayName = string.format("UIF %02d - %s", scientist, coatSet.label)

        player_manager.AddValidModel(name, modelPath, displayName, "LockDown")
        player_manager.AddValidHands(name, handsPath, 0, "00000000")
        list.Set("PlayerOptionsModel", name, modelPath)
    end
end

