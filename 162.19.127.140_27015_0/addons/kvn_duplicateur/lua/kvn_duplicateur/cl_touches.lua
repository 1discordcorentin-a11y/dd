-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_touches.lua










local C = KvnDupe.Config
local F = KvnDupe.Format
local D = KvnDupe


function D.BasculerZone()
	local zone = not D.ModeZone()
	D.Regler("mode", zone and 1 or 0)
	surface.PlaySound(zone and "buttons/lightswitch2.wav" or "buttons/button16.wav")
end


function D.ChangerRayon(sens)
	local r = F.Rayon(D.Lire("rayon") + sens * C.RayonPas)
	D.Regler("rayon", r)
end


function D.TournerApercu(sens)
	local a = (math.Round(D.Lire("rotation") / 45) * 45 + sens * 45 + 180) % 360 - 180
	D.Regler("rotation", a)
	surface.PlaySound("buttons/lightswitch2.wav")
end

hook.Add("PlayerBindPress", "kvn_dupe_touches", function(ply, touche, appui)
	if not appui or not D.OutilActif() then return end
	touche = string.lower(touche)

	local maj = ply:KeyDown(IN_SPEED) or input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT)

	if string.find(touche, "+attack2", 1, true) then
		if not maj then return end
		D.BasculerZone()
		return true
	end
	if string.find(touche, "+reload", 1, true) then
		D.TournerApercu(maj and -1 or 1)
		return true
	end
	if D.ModeZone() then
		if touche == "invprev" then D.ChangerRayon(1) return true end
		if touche == "invnext" then D.ChangerRayon(-1) return true end
	end
end)

