-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/lp_advert/sh_disable_advert.lua
-- DarkRP enregistre /advert au chargement de l'entite darkrp_billboard.
hook.Add("PostGamemodeLoaded", "LP.DisableAdvertBillboard", function()
    DarkRP.removeChatCommand("advert")
end)

