-- oink.industries
-- lua source: gamemodes/mangarp/gamemode/cl_init.lua
hook.Run("DarkRPStartedLoading")

GM.Version = "2.7.0"
GM.Name = "MangaRp"
GM.Author = "By FPtje Falco et al."

DeriveGamemode("sandbox")
DEFINE_BASECLASS("gamemode_sandbox")
GM.Sandbox = BaseClass

GM.Config = {} -- config table
GM.NoLicense = GM.NoLicense or {}

-- Bloque l'ouverture du menu de spawn via la touche F3 côté client.
function GM:ShowSpare2()
    return false
end
