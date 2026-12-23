-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/sh_pose.lua



local C = KvnDupe.Config
local F = KvnDupe.Format
local D = KvnDupe


function D.AOrigine(c)
	return c ~= nil and c.origine ~= nil and c.carte ~= "" and c.carte == string.lower(game.GetMap())
end





function D.PointDeCollage(c, vise, r)
	if r.origine and D.AOrigine(c) then
		return Vector(c.origine[1], c.origine[2], c.origine[3]), Angle(0, 0, 0), true
	end
	local h, rot, tan, rou = F.Reglages(r.hauteur, r.rotation, r.tangage, r.roulis)
	return Vector(vise.x, vise.y, vise.z + h), Angle(tan, rot, rou), false
end



function D.LireReglages(lire)
	return {
		hauteur = lire("hauteur"),
		rotation = lire("rotation"),
		tangage = lire("tangage"),
		roulis = lire("roulis"),
		origine = (tonumber(lire("origine")) or 0) ~= 0,
		liaisons = (tonumber(lire("liaisons")) or 1) ~= 0,
	}
end


function D.APortee(base, posJoueur)
	return base:DistToSqr(posJoueur) <= C.DistanceMax * C.DistanceMax
end

