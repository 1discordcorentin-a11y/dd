-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/lp_commandes/sh_commandes.lua
-- DarkRP enregistre certaines commandes même si leur option est désactivée.
-- Les retirer côté serveur et client après le chargement des entités.
local commandes = {
    "write", "type",
    "sleep", "wake", "wakeup",
    "switchjob", "switchjobs", "jobswitch",
    "cheque", "check",
    "credits", "pm", -- Les messages privés passent par lp_hud.
}

hook.Add("PostGamemodeLoaded", "LP.RetirerCommandes", function()
    for _, commande in ipairs(commandes) do
        DarkRP.removeChatCommand(commande)
    end
end)

