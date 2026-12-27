-- oink.industries
-- lua source: addons/floridarp_accueil/lua/autorun/floridarp_accueil.lua
-- Chargeur de l'accueil Florida RP. Ne modifie pas ULX, les métiers ou la carte.
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("floridarp_accueil/sh_reglement.lua")
    AddCSLuaFile("floridarp_accueil/cl_menu.lua")

    resource.AddSingleFile("materials/floridarp_accueil/fond.png")
    resource.AddSingleFile("materials/floridarp_accueil/logo.png")

    util.AddNetworkString("FloridaRPAccueil_Ouvrir")

    hook.Add("PlayerSay", "FloridaRPAccueil_CommandeRegles", function(ply, text)
        local commande = string.Trim(string.lower(text))
        if commande ~= "!regles" and commande ~= "/regles" then return end
        net.Start("FloridaRPAccueil_Ouvrir")
        net.Send(ply)
        return ""
    end)

    print("[FloridaRP] Menu d'accueil charge.")
    return
end

include("floridarp_accueil/sh_reglement.lua")
include("floridarp_accueil/cl_menu.lua")

