-- oink.industries
-- lua source: addons/kvn_interface/lua/autorun/client/kvn_interface.lua











local function kvn_retirer_hud_niveaux()
	hook.Remove("HUDPaint", "manolis:MVLevels:HUDPaintA")
end



hook.Add("InitPostEntity", "KVN_RetirerHUDNiveaux", kvn_retirer_hud_niveaux)


hook.Add("OnGamemodeLoaded", "KVN_RetirerHUDNiveaux2", kvn_retirer_hud_niveaux)
timer.Simple(15, kvn_retirer_hud_niveaux)

