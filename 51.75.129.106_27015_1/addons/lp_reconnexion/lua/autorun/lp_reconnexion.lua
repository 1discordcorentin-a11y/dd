-- oink.industries
-- lua source: addons/lp_reconnexion/lua/autorun/lp_reconnexion.lua
-- Liberty Paris RP • surveillance de la connexion
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("lp_reconnexion/cl_connexion.lua")
    AddCSLuaFile("lp_reconnexion/cl_affichage.lua")

    -- Échéance répliquée, y compris aux joueurs qui arrivent pendant le préavis.
    -- Cette annonce ne déclenche jamais l'arrêt du serveur.
    local cle = "LPReconnexion.Reboot"
    local function annoncer(secondes)
        if secondes == 0 then
            SetGlobalFloat(cle, 0)
            return
        end
        SetGlobalFloat(cle, CurTime() + secondes)
    end
    hook.Add("LPReconnexion_Annonce", "LPReconnexion.Preavis", function(secondes)
        if isnumber(secondes) and secondes >= 0 and secondes <= 86400 then annoncer(secondes) end
    end)
    concommand.Add("lp_reconnexion_reboot", function(ply, _, args)
        if IsValid(ply) then return end
        local secondes = tonumber(args[1])
        if not secondes or secondes < 0 or secondes > 86400 or secondes % 1 ~= 0 then
            print("[Liberty Paris] lp_reconnexion_reboot <secondes de 1 à 86400, ou 0 pour annuler>")
            return
        end
        annoncer(secondes)
        print(secondes == 0 and "[Liberty Paris] Annonce annulée." or
            "[Liberty Paris] Redémarrage annoncé dans " .. secondes .. " s. Aucun arrêt programmé par cette commande.")
    end)
    return
end

local config = {
    detection = 5,       -- secondes sans réponse avant l’alerte
    attente = 90,        -- secondes depuis la dernière réponse, détection comprise
    preavis = 15,        -- bandeau pendant les dernières secondes avant un arrêt annoncé
    tolerance = 20       -- validité de l’annonce après l’heure prévue
}
include("lp_reconnexion/cl_connexion.lua")(config, include("lp_reconnexion/cl_affichage.lua"))

