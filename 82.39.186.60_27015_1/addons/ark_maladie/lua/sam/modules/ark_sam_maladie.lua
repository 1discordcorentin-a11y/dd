-- oink.industries
-- lua source: addons/ark_maladie/lua/sam/modules/ark_sam_maladie.lua
-- Commandes staff de la maladie. La logique vit dans sv_maladie.lua : ici, seulement
-- les arguments et les droits. Depuis la console, `ply` n'est pas un joueur.
if SAM_LOADED then return end
local command = sam.command
command.set_category("Arkaia Maladie")

local function Repondre(ply, texte)
    if IsValid(ply) and ply:IsPlayer() then
        for ligne in string.gmatch(texte, "[^\n]+") do sam.player.send_message(ply, ligne) end
    else
        print(texte)
    end
end

local function Executer(ply, action, ...)
    if not SERVER then return end
    if not ARK_MALADIE or not ARK_MALADIE.Cmd then
        Repondre(ply, "La maladie est indisponible : redemarre le serveur apres installation.")
        return
    end
    Repondre(ply, ARK_MALADIE.Cmd[action](ply, ...))
end

command.new("maladie_contaminer")
    :SetPermission("ark_maladie", "admin")
    :Help("Contamine un joueur : variante (chakra, respiratoire, sensorielle) et stade.")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "variante" })
    :AddArg("number", { hint = "stade", round = true, min = 1, max = 9, optional = true, default = 1 })
    :OnExecute(function(ply, cibles, variante, stade) Executer(ply, "Contaminer", cibles[1], variante, stade) end)
:End()

command.new("maladie_soigner")
    :SetPermission("ark_maladie", "admin")
    :Help("Guerit un joueur.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, cibles) Executer(ply, "Soigner", cibles[1]) end)
:End()

command.new("maladie_regler")
    :SetPermission("ark_maladie", "admin")
    :Help("Change un reglage jusqu'au redemarrage, dans ses bornes. Une cle inconnue affiche la liste.")
    :AddArg("text", { hint = "cle" })
    :AddArg("number", { hint = "valeur" })
    :OnExecute(function(ply, cle, valeur) Executer(ply, "Regler", cle, valeur) end)
:End()

command.new("maladie_donner_bonbonne")
    :SetPermission("ark_maladie", "admin")
    :Help("Donne une bonbonne a poser. Variante et rayon (en metres) facultatifs.")
    :AddArg("player", { single_target = true })
    :AddArg("text", { hint = "variante", optional = true, default = "" })
    :AddArg("number", { hint = "rayon (m)", round = true, min = 0, max = 416, optional = true, default = 0 })
    :OnExecute(function(ply, cibles, variante, rayon) Executer(ply, "DonnerBonbonne", cibles[1], variante, rayon) end)
:End()

command.new("maladie_stopper_gaz")
    :SetPermission("ark_maladie", "admin")
    :Help("Retire la bonbonne la plus proche, ou toutes avec « tout ». Ne guerit personne.")
    :AddArg("text", { hint = "tout", optional = true, default = "" })
    :OnExecute(function(ply, quoi) Executer(ply, "StopperGaz", quoi == "tout") end)
:End()

command.new("maladie_reset")
    :SetPermission("ark_maladie_reset", "superadmin")
    :Help("Arrete le gaz et guerit tous les personnages, hors ligne compris. A relancer pour confirmer.")
    :OnExecute(function(ply) Executer(ply, "Reset") end)
:End()

command.new("maladie_etat")
    :SetPermission("ark_maladie", "admin")
    :Help("Bonbonnes, vagues, malades par stade et variante.")
    :OnExecute(function(ply) Executer(ply, "Etat") end)
:End()

