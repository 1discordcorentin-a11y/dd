-- oink.industries
-- lua source: addons/sinistrevoice/lua/autorun/sv_sinistre_hide_voice.lua
if not SERVER then return end

local function Sinistre_DisableVoiceIcons()
    RunConsoleCommand("mp_show_voice_icons", "0")
end

hook.Add("Initialize", "Sinistre_DisableVoiceIcons_Initialize", Sinistre_DisableVoiceIcons)

hook.Add("PlayerInitialSpawn", "Sinistre_DisableVoiceIcons_PlayerInitialSpawn", function()
    Sinistre_DisableVoiceIcons()
end)

AddCSLuaFile("autorun/client/cl_sinistre_hide_voice.lua")

