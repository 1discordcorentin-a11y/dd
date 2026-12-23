-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/75-zones.lua
































KAVEN.Zones = KAVEN.Zones or {}
local Z = KAVEN.Zones

Z.Zones = Z.Zones or {}
Z.Vie = 0.3
Z.BandeauRegard = Z.BandeauRegard or 0
Z.BandeauVu = Z.BandeauVu or false


Z.RANG = {
	tirage = 5,
	fixe = 10,
	zone_sure = 12,
	bandeaux = 14,
	braquage = 16,
	staff = 18,
	notifs = 20,
	voix_liste = 25,
	annonce = 30,
}





function Z.Poser(nom, x, y, w, h, rang)
	local z = Z.Zones[nom]
	if not z then z = {} Z.Zones[nom] = z end
	z.x, z.y, z.w, z.h, z.rang, z.t = x, y, w, h, rang or 50, RealTime()
end

function Z.Retirer(nom) Z.Zones[nom] = nil end




function Z.Sous(nom, x, y, w, h, rang, ecart)
	ecart = ecart or 8
	rang = rang or 50
	local t = RealTime()
	for _ = 1, 8 do
		local bouge = false
		for n, z in pairs(Z.Zones) do
			if n ~= nom and z.rang < rang and t - z.t <= Z.Vie
				and x < z.x + z.w and x + w > z.x
				and y < z.y + z.h + ecart and y + h + ecart > z.y then
				y = z.y + z.h + ecart
				bouge = true
			end
		end
		if not bouge then break end
	end
	return y
end


function Z.Libre(nom, x, y, w, h, rang)
	return Z.Sous(nom, x, y, w, h, rang, 0) == y
end





local function echelleS(v) return math.floor(v * ScrH() / 1080 + 0.5) end

local function zonesDesAutres()
	local W, H = ScrW(), ScrH()






	local Tg = KAVEN.Tirages
	if Tg and IsValid(Tg.Panneau) and Tg.Panneau:IsVisible() and Tg.Etat and Tg.Etat.show then
		local u = math.Clamp(H / 1080, 0.6, 1.6)
		local l = math.floor(1180 * u + 0.5)
		Z.Poser("tirage", math.floor((W - l) / 2), math.floor(26 * u), l, math.floor(330 * u), Z.RANG.tirage)
	end


	if KvnFx and KvnFx.MaCouverture then
		local k = math.max(0.8, H / 1080)
		Z.Poser("faussaire", math.floor(W / 2 - 210 * k), math.floor(10 * k), math.floor(420 * k), math.floor(30 * k), Z.RANG.fixe)
	end


	if KvnTel and KvnTel.Etat and KvnTel.Etat.dest then
		local k = math.max(0.8, H / 1080)
		Z.Poser("gps", math.floor(W / 2 - 260 * k), math.floor(48 * k), math.floor(520 * k), math.floor(40 * k), Z.RANG.fixe)
	end















	local telPose = KvnTel and (KvnTel.PoseSaZone or KvnTel.Bandeau)
	if not telPose and RealTime() >= Z.BandeauRegard then
		Z.BandeauRegard = RealTime() + 0.25
		local crochets = hook.GetTable().HUDPaint
		Z.BandeauVu = crochets ~= nil and crochets.KvnTel_Bandeau ~= nil
	end
	if Z.BandeauVu and not telPose then
		local K = math.max(0.75, H / 1080)
		local haut = 18 * K
		if KvnFx and KvnFx.MaCouverture then haut = haut + 36 * K end
		if KvnTel and KvnTel.Etat and KvnTel.Etat.dest then haut = haut + 46 * K end
		local w = math.floor(430 * K)
		Z.Poser("tel_bandeau", math.floor(W / 2 - w / 2), math.floor(haut), w, math.floor(90 * K), Z.RANG.fixe)
	end






	local An = KAVEN.Annonces
	if An and An.MairieJusqua and RealTime() < An.MairieJusqua then
		local e = H / 1080
		Z.Poser("mairie_annonce", math.floor(W / 2 - 380 * e), math.floor(26 * e), math.floor(760 * e), math.floor(110 * e), Z.RANG.fixe)
	end



	local moi = LocalPlayer()
	if IsValid(moi) and moi.DRPIsTalking == true then
		local r = 42 * H / 1080 * 1.45
		local cx = W - 32 * H / 1080 - 42 * H / 1080
		Z.Poser("voix", math.floor(cx - r), math.floor(H / 2 - r), math.ceil(2 * r), math.ceil(2 * r), Z.RANG.fixe)
	end




	local KCap = KavenCapital
	if KCap and (KCap.MissionClient or (KCap.ChargeClient and (KCap.ChargeClient.n or 0) > 0)) then
		local w, h = echelleS(380), echelleS(150)
		Z.Poser("capital_mission", W - w - echelleS(24), math.floor(H * 0.42), w, h, Z.RANG.fixe)
	end
	if KCap and istable(KCap.Annonces) and #KCap.Annonces > 0 then
		local w = math.min(echelleS(900), W - echelleS(80))
		Z.Poser("capital_annonce", math.floor(W / 2 - w / 2), echelleS(24), w, echelleS(28) + 2 * echelleS(22), Z.RANG.fixe)
	end
end


hook.Add("HUDPaint", "kaven_zones", function() zonesDesAutres() end)



Z.Origines = Z.Origines or {}
local O = Z.Origines


local function pileActive()
	if not (KvnNotif and isfunction(KvnNotif.Ajouter)) then return false end
	local cv = GetConVar("kvn_notifs")
	return cv == nil or cv:GetBool()
end
Z.PileActive = pileActive

local function nettoyer(texte)
	texte = tostring(texte or "")

	texte = string.gsub(texte, "<b><color=[^>]*>(.-)</color></b>", "[%1]")
	texte = string.gsub(texte, "<[^>]+>", "")
	return string.Trim(texte)
end




local function envelopperRcd()
	if not (RCD and isfunction(RCD.Notification)) then return false end
	if RCD.Notification == Z.RcdNotif then return true end
	O.Rcd = RCD.Notification
	Z.RcdNotif = function(duree, msg, ...)
		if not pileActive() then return O.Rcd(duree, msg, ...) end
		notification.AddLegacy(nettoyer(msg), NOTIFY_GENERIC, tonumber(duree) or 5)
	end
	RCD.Notification = Z.RcdNotif
	return true
end


local function envelopperVoid()
	if not (VoidLib and isfunction(VoidLib.Notify)) then return false end
	if VoidLib.Notify == Z.VoidNotif then return true end
	O.Void = VoidLib.Notify
	Z.VoidNotif = function(titre, texte, couleur, duree, ...)
		if not pileActive() then return O.Void(titre, texte, couleur, duree, ...) end
		KvnNotif.Ajouter({ genre = "info", label = nettoyer(titre), texte = nettoyer(texte), duree = tonumber(duree) or 5 })
	end
	VoidLib.Notify = Z.VoidNotif
	return true
end


local function envelopperGlide()
	if not (Glide and isfunction(Glide.Notify)) then return false end
	if Glide.Notify == Z.GlideNotif then return true end
	O.Glide = Glide.Notify
	Z.GlideNotif = function(p, ...)
		if not (pileActive() and istable(p)) then return O.Glide(p, ...) end
		local texte = nettoyer(p.text)
		if texte == "" then return end
		KvnNotif.Ajouter({ genre = "info", label = "Véhicule", texte = texte,
			duree = tonumber(p.lifetime) or math.Clamp(math.floor(5 + #texte * 0.05), 5, 12) })
	end
	Glide.Notify = Z.GlideNotif
	return true
end





local function bijouterie()
	local t = NotificationTable_Venatuss
	if not istable(t) or next(t) == nil then return end
	if not pileActive() then
		if O.Bijou then O.Bijou() end
		return
	end
	for k, v in pairs(t) do
		if istable(v) and v.text then
			local duree = (tonumber(v.timeremove) or 0) - (tonumber(v.apptime) or 0)
			KvnNotif.Ajouter({ genre = "info", label = "Bijouterie", texte = nettoyer(v.text), duree = math.Clamp(duree, 4, 12) })
		end
		t[k] = nil
	end
end

local function remplacerBijouterie()
	local crochets = hook.GetTable().HUDPaint
	local f = crochets and crochets["Jewelry.HUDNotifications"]
	if not isfunction(f) then return false end
	if f == Z.Bijou then return true end
	O.Bijou = f
	Z.Bijou = function() bijouterie() end
	hook.Add("HUDPaint", "Jewelry.HUDNotifications", Z.Bijou)
	return true
end


local function poserPile()
	local a = envelopperRcd()
	local b = envelopperVoid()
	local c = envelopperGlide()
	local d = remplacerBijouterie()
	return a and b and c and d
end

poserPile()



hook.Add("InitPostEntity", "kaven_zones_pile", function()
	poserPile()
	timer.Create("kaven_zones_pile", 5, 6, function()
		if poserPile() then timer.Remove("kaven_zones_pile") end
	end)
end)



concommand.Add("kaven_zones", function()
	local t = RealTime()
	print(string.format("[KAVEN] zones vivantes (ecran %dx%d) :", ScrW(), ScrH()))
	for nom, z in pairs(Z.Zones) do
		if t - z.t <= Z.Vie then
			print(string.format("  %-18s rang %2d  x %4d  y %4d  %4d x %4d", nom, z.rang, z.x, z.y, z.w, z.h))
		end
	end
	print(string.format("  pile KAVEN : %s · RCD %s · VoidLib %s · Glide %s · bijouterie %s",
		pileActive() and "allumee" or "coupee",
		RCD and RCD.Notification == Z.RcdNotif and "oui" or "non",
		VoidLib and VoidLib.Notify == Z.VoidNotif and "oui" or "non",
		Glide and Glide.Notify == Z.GlideNotif and "oui" or "non",
		Z.Bijou and "oui" or "non"))
end)

local voirJusqua = 0
local CADRE = Color(240, 106, 90, 220)
concommand.Add("kaven_zones_voir", function() voirJusqua = RealTime() + 15 end)
hook.Add("PostRenderVGUI", "kaven_zones_voir", function()
	if RealTime() > voirJusqua then return end
	local t = RealTime()
	surface.SetDrawColor(CADRE)
	for nom, z in pairs(Z.Zones) do
		if t - z.t <= Z.Vie then
			surface.DrawOutlinedRect(z.x, z.y, z.w, z.h, 2)
			draw.SimpleText(nom, "DermaDefault", z.x + 4, z.y + 2, CADRE)
		end
	end
end)

