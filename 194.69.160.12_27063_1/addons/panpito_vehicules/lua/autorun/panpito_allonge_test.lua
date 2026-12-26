-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/panpito_allonge_test.lua
-- Reglage a chaud de la pose « allonge » (brancards), 31/10, A RETIRER quand les angles sont fixes dans
-- lbdh_vehicules_poses_panpito.lua : lbdh_allonge <hanche> <genou> [ecart] depuis un siege de brancard (superadmin).
-- hanche : rotation des cuisses (pitch, axe lateral de l'os), genou : rotation des tibias ; ecart : yaw des cuisses.
if CLIENT then return end
concommand.Add("lbdh_allonge", function(ply, _, args)
	if not (IsValid(ply) and ply:IsSuperAdmin() and ply:InVehicle()) then return end
	local h, g, e = tonumber(args[1]) or -85, tonumber(args[2]) or 85, tonumber(args[3]) or 0
	for _, c in ipairs({ "R", "L" }) do
		local t = ply:LookupBone("ValveBiped.Bip01_" .. c .. "_Thigh")
		local k = ply:LookupBone("ValveBiped.Bip01_" .. c .. "_Calf")
		if t then ply:ManipulateBoneAngles(t, Angle(h, e, 0)) end
		if k then ply:ManipulateBoneAngles(k, Angle(g, 0, 0)) end
	end
	ply:ChatPrint(string.format("[allonge] hanche %d, genou %d, ecart %d", h, g, e))
end)

