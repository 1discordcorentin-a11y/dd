-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_conducteurs_caches.lua
-- Conducteurs enfermes dans la caisse des automitrailleuses (04/11 soir, retour du serveur de test : « Sd.Kfz. 222 /
-- 231 : le conducteur a des membres qui passent en dehors du cockpit »). Le poste de conduite est sous le blindage, sans
-- ouverture : on ne dessine pas le joueur (sa vue reste celle du siege), comme le Flakpanzer 38(t) le 14/10.
if SERVER then return end

local CLASSES = { panpito_sdkfz222a = true, panpito_sdkfz231 = true }

hook.Add("PrePlayerDraw", "panpito_conducteurs_caches", function(ply)
	local siege = ply:GetVehicle()
	if not IsValid(siege) then return end
	local v = siege:GetParent()
	if IsValid(v) and v.GetSpawn_List and CLASSES[v:GetSpawn_List()] and v.GetDriverSeat and v:GetDriverSeat() == siege then
		return true
	end
end)

