-- oink.industries
-- lua source: addons/lp_glide_phares/lua/autorun/client/lp_glide_phares.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_glide_phares 1.0.0 (11/11/2026) — phares des véhicules Glide sans allumage automatique
    Glide (lua/glide/client/light_detector.lua) démarre, quand le joueur prend le volant, une minuterie
    « Glide.AutoToggleHeadlights » qui mesure la lumière toutes les secondes et allume / éteint les phares tout seul.
    Ce fichier retire ces deux hooks et la minuterie, chez chaque joueur. Glide n'est pas modifié.
    Les phares restent commandés à la main (touche des phares de Glide). Rien d'autre ne change.
    Retour arrière : supprimer ce dossier. Commande : lp_glide_phares_etat (console du joueur).
    Fichier dans lua/autorun/client : envoyé aux joueurs automatiquement, rien côté serveur.
---------------------------------------------------------------------------]]
local ID = "Glide.AutoToggleHeadlights"

local function couper()
    hook.Remove("Glide_OnLocalEnterVehicle", ID)
    hook.Remove("Glide_OnLocalExitVehicle", ID)
    timer.Remove(ID)
end

local function actif()
    local t = hook.GetTable()["Glide_OnLocalEnterVehicle"]
    return t ~= nil and t[ID] ~= nil
end

couper()
-- Glide peut se charger après ce fichier : on recoupe une fois tout chargé, puis 5 s plus tard par sécurité
hook.Add("Initialize", "LPGlidePhares.Couper", function()
    couper()
    timer.Simple(5, couper)
end)

concommand.Add("lp_glide_phares_etat", function()
    print("[LP Glide phares] allumage automatique de Glide : " .. (actif() and "ENCORE ACTIF" or "coupé"))
end)

