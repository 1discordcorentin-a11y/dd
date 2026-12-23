-- oink.industries
-- lua source: addons/ld_server_rules/lua/autorun/client/cl_ld_reset.lua
-- Desactive la vue tierce personne au spawn ; aucun retour.
local function ResetThirdPerson()
    if GetConVar("modernthirdperson_enabled") then
        RunConsoleCommand("modernthirdperson_enabled", "0")
    end
end

net.Receive("LDReset.Respawn", ResetThirdPerson)

-- Ferme l'intranet au changement de metier local ; ply (Player), aucun retour.
local function CloseIntranetOnJobChange(ply)
    if ply ~= LocalPlayer() then return end

    if LD_Intranet and isfunction(LD_Intranet.Close) then
        LD_Intranet.Close()
    end
end

hook.Add("OnPlayerChangedTeam", "LDReset.CloseIntranet", CloseIntranetOnJobChange)

