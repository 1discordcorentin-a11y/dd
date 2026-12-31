-- oink.industries
-- lua source: addons/lp_drones/lua/lp_drones/cl_drones.lua
--[[-------------------------------------------------------------------------
    lp_drones 1.0.2 : client — le joueur sait toujours quel drone est relié à sa tablette

    Défaut corrigé (1.0.0 / 1.0.1) : à l'achat, le serveur relie la tablette au drone dans le tick même où le drone
    est créé. AVDrones prévient le joueur par un message qui transporte l'ENTITÉ ; or, à cet instant, le drone
    n'existe pas encore chez le joueur : il lit une entité vide et la garde. Chez lui, le drone n'est donc jamais
    « relié » : pas de caméra de pilotage (la vue suit le corps du drone au lieu de la souris), son personnage n'est
    pas bloqué dans sa prédiction (saccades), pas d'affichage du drone. Relié à la main (clic droit), tout va bien,
    ce qui explique que l'addon d'origine se pilote correctement.

    Correction : le serveur envoie le NUMÉRO du drone (sv_drones.lua) ; ici on attend que l'entité existe, on la
    donne à AVDrones, et on revérifie 4 fois par seconde tant que la tablette est reliée (le drone peut être
    recréé chez le joueur après un long éloignement). Aucun fichier d'AVDrones n'est modifié.
---------------------------------------------------------------------------]]
if not AVDrones or not AVDrones.LinkDrone then return end

local numero = 0

local function resoudre()
    if numero == 0 then return false end
    local e = Entity(numero)
    if not IsValid(e) or not string.find(e:GetClass(), "^entity_drone") then return false end
    if AVDrones.GetDrone() ~= e then AVDrones.LinkDrone(e) end
    return true
end

net.Receive("LPDrones.Lien", function()
    numero = net.ReadUInt(13)
    if numero == 0 then
        timer.Remove("LPDrones.Lien")
        return
    end
    resoudre()
    timer.Create("LPDrones.Lien", 0.25, 0, function()
        if numero == 0 then timer.Remove("LPDrones.Lien") return end
        resoudre()
    end)
end)

-- diagnostic, côté joueur : lp_drones_lien dans la console
concommand.Add("lp_drones_lien", function()
    local d = AVDrones.GetDrone()
    print(string.format("[lp_drones] drone annoncé par le serveur : n° %d · connu d'AVDrones : %s · en pilotage : %s",
        numero, IsValid(d) and ("oui (n° " .. d:EntIndex() .. ")") or "NON", AVDrones.IsDroneActive() and "oui" or "non"))
end)

