-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_chat_hrp.lua
if SAM_LOADED then return end

-- CHAT HRP (« // »), FERME PAR DEFAUT (ark_core/commandc/sv_chat.lua). Le staff
-- le rouvre ou le referme d'un clic dans le menu SAM ; il se referme a chaque
-- redemarrage. Le staff y ecrit dans les deux cas.

local sam, command = sam, sam.command

command.set_category("Arkaia")

command.new("chathrp")
    :Aliases("hrp", "arkchathrp")
    :SetPermission("ark_chat_hrp", "admin")
    :Help("Ouvre ou ferme le chat HRP (//) pour les joueurs, jusqu'au prochain redemarrage.")
    :OnExecute(function(ply)
        if not SERVER then return end
        if not (ARK_CHAT_HRP and ARK_CHAT_HRP.Basculer) then
            sam.player.send_message(ply, "[ARK] Chat indisponible.")
            return
        end

        ARK_CHAT_HRP.Basculer(not ARK_CHAT_HRP.ouvert)
        local etat = ARK_CHAT_HRP.ouvert and "ouvert" or "ferme"
        if ARK_STAFF_SV and ARK_STAFF_SV.LogAction then
            ARK_STAFF_SV.LogAction(ply, "CHAT_HRP", "chat HRP " .. etat, {})
        end
        sam.player.send_message(ply, "[ARK] Chat HRP " .. etat .. ".")
    end)
:End()

