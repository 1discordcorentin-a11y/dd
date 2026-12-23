-- oink.industries
-- lua source: addons/kvn_impact/lua/kvn_impact/cl_recu.lua











local I = KvnImpact
local C = I.Config
local CO = C.Couleurs
local R = I.R
local D = I.D

local flash = { t = -10, force = 0, tete = false, pos = nil }


local function angleVers(pos)
	local oeil = EyePos()
	local d = pos - oeil
	local lacet = math.deg(math.atan2(d.y, d.x))
	return math.NormalizeAngle(EyeAngles().y - lacet)
end

net.Receive("kvn_impact_d", function()
	local n = net.ReadUInt(3)
	local total, tete, pire = 0, false, nil
	for _ = 1, n do
		local idx = net.ReadUInt(13)
		local dmg = net.ReadUInt(10)
		local t = net.ReadBool()
		local pos = Vector(net.ReadInt(16), net.ReadInt(16), net.ReadInt(16))
		local source = Entity(idx)
		if IsValid(source) and not source:IsDormant() then pos = source:EyePos() end
		total = total + dmg
		tete = tete or t
		if not pire or dmg > pire.dmg then pire = { dmg = dmg, pos = pos } end
	end
	if not R.actif or total <= 0 then return end
	if R.recu then
		flash.t, flash.force, flash.tete = RealTime(), math.Clamp(total / 60, 0.25, 1), tete
		flash.pos = pire and pire.pos
	end
	if R.secousse then
		util.ScreenShake(EyePos(), math.Clamp(total / 20, 0.8, 3), 30, 0.18, 64)
	end
end)



local GRAD_G = Material("gui/gradient")
local GRAD_H = Material("gui/gradient_down")
local GRAD_B = Material("gui/gradient_up")


local function bords(g, d, h, b, coul, epais)
	local W, H = ScrW(), ScrH()
	surface.SetMaterial(GRAD_G)
	if g > 0.01 then surface.SetDrawColor(coul.r, coul.g, coul.b, 255 * g) surface.DrawTexturedRect(0, 0, epais, H) end
	if d > 0.01 then surface.SetDrawColor(coul.r, coul.g, coul.b, 255 * d) surface.DrawTexturedRectUV(W - epais, 0, epais, H, 1, 0, 0, 1) end
	if h > 0.01 then surface.SetMaterial(GRAD_H) surface.SetDrawColor(coul.r, coul.g, coul.b, 255 * h) surface.DrawTexturedRect(0, 0, W, epais * 0.7) end
	if b > 0.01 then surface.SetMaterial(GRAD_B) surface.SetDrawColor(coul.r, coul.g, coul.b, 255 * b) surface.DrawTexturedRect(0, H - epais * 0.7, W, epais * 0.7) end
end

local coeur = { prochain = 0 }

I.Couche("recu", 20, function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local vivant = moi:Alive()
	local maintenant = RealTime()


	local seuil = C.Coeur.seuil
	local vie = vivant and moi:Health() or 100
	if R.coeur and R.sons and vivant and vie > 0 and vie < seuil then
		if maintenant >= coeur.prochain then
			coeur.prochain = maintenant + 0.62 + 0.55 * (vie / seuil)
			I.Son("coeur", 0.7 + 0.3 * (1 - vie / seuil))
		end
	end

	if not R.recu then return end
	if not vivant then flash.t = -10 return end


	local duree = C.Recu.duree
	local af = maintenant - flash.t
	if af >= duree then return end
	local k = (1 - af / duree) ^ 1.6 * flash.force
	local g, d, h, b = 0.35, 0.35, 0.25, 0.25
	if flash.pos then
		local ang = math.rad(angleVers(flash.pos))
		local sx, sy = math.sin(ang), -math.cos(ang)
		g, d = 0.3 + 0.7 * math.max(0, -sx), 0.3 + 0.7 * math.max(0, sx)
		h, b = 0.25 + 0.6 * math.max(0, -sy), 0.25 + 0.6 * math.max(0, sy)
	end
	bords(g * k * 0.55, d * k * 0.55, h * k * 0.45, b * k * 0.45, flash.tete and CO["or"] or CO.feu, C.Recu.epaisseur * D.s)
end)



hook.Add("HUDShouldDraw", "kvn_impact", function(nom)
	if nom == "CHudDamageIndicator" and R.actif and R.recu then return false end
end)

