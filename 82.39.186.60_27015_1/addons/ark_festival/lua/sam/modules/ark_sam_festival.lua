-- oink.industries
-- lua source: addons/ark_festival/lua/sam/modules/ark_sam_festival.lua
-- LE FESTIVAL D'HIVER : les commandes du staff (menu F11, catégorie « Festival »).
--
--   festival        : ouvre le panneau du MJ (stands, gérants, tout ouvrir ou fermer, sapin).
--   festival_actif  : allume (1) ou éteint (0) tous les stands ; éteindre ramène tout le monde.
--   festival_mj     : nomme ou retire un MJ du festival pour la soirée.

if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Festival")

command.new("festival")
    :SetPermission("ark_festival", "admin")
    :Help("Ouvre le panneau du festival : stands, gérants, sapin.")
    :OnExecute(function(ply)
        if SERVER and ARK_FESTIVAL and IsValid(ply) then ARK_FESTIVAL.OuvrirPanneau(ply) end
    end)
:End()

command.new("festival_actif")
    :SetPermission("ark_festival", "admin")
    :Help("Allume (1) ou éteint (0) les stands du festival.")
    :AddArg("dropdown", { hint = "etat", options = { "1", "0" } })
    :OnExecute(function(ply, etat)
        if not (SERVER and ARK_FESTIVAL) then return end
        local oui = tostring(etat or "") == "1"
        ARK_FESTIVAL.Regler(oui)
        sam.player.send_message(nil, "{A} a {V} le festival.", { A = ply, V = oui and "allumé" or "éteint" })
    end)
:End()

command.new("festival_mj")
    :SetPermission("ark_festival", "admin")
    :Help("Nomme ou retire un MJ du festival pour la soirée.")
    :AddArg("player", { single_target = true })
    :OnExecute(function(ply, cibles)
        if not (SERVER and ARK_FESTIVAL) then return end
        local p = cibles[1]
        if not IsValid(p) then return end
        local F = ARK_FESTIVAL
        local sid = p:SteamID64()
        F.MJ[sid] = not F.MJ[sid] and F.Nom(p) or nil
        F.Dire(p, F.MJ[sid] and "Tu es MJ du festival ce soir." or "Tu n'es plus MJ du festival.", "info", 6)
        F.SynchroMoi(p)
        F.Garder()
        sam.player.send_message(ply, "{T} : {V}", { T = cibles, V = F.MJ[sid] and "MJ du festival" or "plus MJ du festival" })
    end)
:End()

