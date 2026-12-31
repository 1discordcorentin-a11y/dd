-- oink.industries
-- lua source: addons/lp_moderation/lua/lp_moderation/sh_centre.lua
-- Droits complémentaires, bornés aux groupes de la configuration locale.
LPMod.Centre = {
    equipe = "lp_mod_equipe",
    plaintes = "lp_mod_plaintes",
    direction = "lp_mod_direction",
    priorites = { "Normale", "Importante", "Urgente" },
    -- Minutes de bannissement, -1 = avertissement, -2 = rappel.
    bareme = {
        ["Freekill"] = {-1,1440,4320},
        ["No Fear RP"] = {-2,-1,720},
        ["Déconnexion en action"] = {720,1440,4320},
        ["Insulte HRP"] = {-1,720,1440}
    },
    seuils = { service=3, teleportations=8, bans=3, remboursements=3, noclip=600 }
}
local F = LPMod.Centre
F.groupes = { [F.equipe]=LPMod.Config.Responsables, [F.plaintes]=LPMod.Config.Direction, [F.direction]=LPMod.Config.Direction }
if SERVER then
    local function inscrire()
        if not (ULib and ULib.ucl and ULib.ucl.registerAccess) then return end
        for droit, groupes in pairs(F.groupes) do
            ULib.ucl.registerAccess(droit, groupes, "Centre staff · " .. droit, "LP Modération")
        end
    end
    hook.Add("Initialize", "LPMod.Centre", inscrire)
    inscrire()
end
