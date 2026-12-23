-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_convoi.lua





local H = KvnMairie.HUD

local PERIODE = 0.5
local ATTENTE = 2
local HAUTEUR = 50
local U_EN_M = 0.01905


local P = { avant = Vector(), apres = Vector(), ici = Vector(), vu = -math.huge, id = -1, enMains = true }
local VISEE = Vector()
local texte, metres, enMainsTexte = "", -1, nil

net.Receive("kvn_mairie_convoi", function()
	local id = net.ReadUInt(16)
	local pos = net.ReadVector()
	local enMains = net.ReadBool()
	local maintenant = RealTime()
	if id ~= P.id or maintenant - P.vu > ATTENTE then
		P.avant:Set(pos)
	else
		P.avant:Set(P.ici)
	end
	P.apres:Set(pos)
	P.id, P.vu, P.enMains = id, maintenant, enMains
end)

hook.Add("HUDPaint", "KvnMairie_Convoi", function()
	local maintenant = RealTime()
	if maintenant - P.vu > ATTENTE then return end


	local f = math.Clamp((maintenant - P.vu) / PERIODE, 0, 1)
	local a, b, ici = P.avant, P.apres, P.ici
	ici.x = a.x + (b.x - a.x) * f
	ici.y = a.y + (b.y - a.y) * f
	ici.z = a.z + (b.z - a.z) * f
	VISEE.x, VISEE.y, VISEE.z = ici.x, ici.y, ici.z + HAUTEUR

	local w, h = ScrW(), ScrH()
	local marge = H.S(48)
	local e = VISEE:ToScreen()
	local x, y = e.x, e.y
	if not (e.visible and x >= marge and x <= w - marge and y >= marge and y <= h - marge) then

		local cx, cy = w / 2, h / 2
		local vx, vy = x - cx, y - cy
		if not e.visible then vx, vy = -vx, -vy end
		if math.abs(vx) < 1 and math.abs(vy) < 1 then vy = 1 end
		local k = math.min((cx - marge) / math.max(math.abs(vx), 1e-3), (cy - marge) / math.max(math.abs(vy), 1e-3))
		x, y = cx + vx * k, cy + vy * k
	end


	local m = math.floor(EyePos():Distance(ici) * U_EN_M)
	if m ~= metres or P.enMains ~= enMainsTexte then
		metres, enMainsTexte = m, P.enMains
		texte = (P.enMains and "Sac du maire" or "Sac du maire au sol") .. " · " .. m .. " m"
	end


	local r = H.R(7)
	local onde = (maintenant * 1.6) % 1
	local ro = H.R(7 + 12 * onde)
	draw.RoundedBox(ro, x - ro, y - ro, ro * 2, ro * 2, H.A(H.Alerte, math.floor(150 * (1 - onde))))
	draw.RoundedBox(r + H.R(2), x - r - H.R(2), y - r - H.R(2), (r + H.R(2)) * 2, (r + H.R(2)) * 2, H.A(H.EncreProfond, 230))
	draw.RoundedBox(r, x - r, y - r, r * 2, r * 2, H.Alerte)

	local police = "KvnMairie.Fort13"
	local l = H.Largeur(texte, police)
	local ph, pl = H.R(22), l + H.R(16)
	local px, py = math.Clamp(x - pl / 2, H.R(6), w - pl - H.R(6)), y + r + H.R(8)
	if py + ph > h - H.R(6) then py = y - r - H.R(8) - ph end
	draw.RoundedBox(H.R(6), px, py, pl, ph, H.A(H.EncreProfond, 215))
	H.Texte(texte, police, px + pl / 2, py + (ph - H.R(16)) / 2, H.Craie, 1)
end)

