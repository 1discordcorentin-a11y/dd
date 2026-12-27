-- oink.industries
-- lua source: @militaryrp/gamemode/modules/anticheat/cl_fingerprint.lua


local FILES = {
"sourceengine/content_cstrike_dir.vpk",
"sourceengine/hl2_sound_misc_dir.vpk",
"sourceengine/hl2_sound_vo_english_dir.vpk",
"sourceengine/hl2_textures_dir.vpk",
}

net.Receive("ParadoxMRP:InstallDates", function()
net.Start("ParadoxMRP:InstallDates")

for _, path in ipairs(FILES) do
net.WriteUInt(file.Time(path, "BASE_PATH"), 32)
end

net.SendToServer()
end)

