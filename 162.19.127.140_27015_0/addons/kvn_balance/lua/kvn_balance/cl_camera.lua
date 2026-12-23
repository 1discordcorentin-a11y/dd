-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/cl_camera.lua











KvnBalance = KvnBalance or {}
local K = KvnBalance
K.Camera = K.Camera or {}
local CAM = K.Camera

local GLISSE = 0.6
local FOV_SCENE = 58

local CADRES = {
	centre = { recul = 74, lacet = 0, hauteur = -12 },

	gauche = { recul = 82, lacet = -17, hauteur = -10 },
}

local pnj, cadre, cadrePrec = nil, "centre", nil
local etat = "coupee"
local t0, tCadre = 0, 0
local derniere = nil

local function lisse(x) x = math.Clamp(x, 0, 1) return x * x * (3 - 2 * x) end

local function tete(e)
	local b = e:LookupBone("ValveBiped.Bip01_Head1")
	if b then
		local m = e:GetBoneMatrix(b)
		if m then return m:GetTranslation() + Vector(0, 0, 2) end
	end
	return e:GetPos() + Vector(0, 0, 64)
end


local function vueScene(ply, c)
	local h = tete(pnj)

	local face = pnj:GetForward()
	local dir = ply:EyePos() - h
	dir.z = 0
	local lacet = dir:LengthSqr() > 1 and dir:Angle().y or face:Angle().y
	lacet = face:Angle().y + math.Clamp(math.NormalizeAngle(lacet - face:Angle().y), -40, 40)
	dir = Angle(0, lacet, 0):Forward()
	local p = CADRES[c] or CADRES.centre
	local origine = h + dir * p.recul + Vector(0, 0, -3)

	local tr = util.TraceLine({ start = h, endpos = origine, mask = MASK_SOLID_BRUSHONLY })
	if tr.Hit then origine = h + (origine - h) * math.max(0.35, tr.Fraction - 0.05) end
	local ang = ((h + Vector(0, 0, p.hauteur)) - origine):Angle()
	ang.y = ang.y + p.lacet
	return origine, ang
end

function CAM.Active() return etat ~= "coupee" end

function CAM.Demarrer(e, c)
	if not IsValid(e) then return end
	pnj = e
	if etat == "coupee" or etat == "sort" then
		etat, t0 = "entre", RealTime()
		cadre, cadrePrec = c or "centre", nil
	else
		CAM.Cadre(c)
	end
end

function CAM.Cadre(c)
	c = c or "centre"
	if c == cadre then return end
	cadrePrec, cadre, tCadre = cadre, c, RealTime()
end

function CAM.Arreter()
	if etat == "coupee" or etat == "sort" then return end
	etat, t0 = "sort", RealTime()
end

hook.Add("CalcView", "KvnBalance_Camera", function(ply, origin, angles, fov)
	if etat == "coupee" then return end
	if not IsValid(pnj) or not IsValid(ply) or not ply:Alive() or ply:InVehicle() then
		etat = "coupee"
		return
	end
	local o, a = vueScene(ply, cadre)

	if cadrePrec then
		local k = lisse((RealTime() - tCadre) / GLISSE)
		if k >= 1 then
			cadrePrec = nil
		else
			local o2, a2 = vueScene(ply, cadrePrec)
			o, a = LerpVector(k, o2, o), LerpAngle(k, a2, a)
		end
	end
	local k = 1
	if etat == "entre" then
		k = lisse((RealTime() - t0) / GLISSE)
		if k >= 1 then etat = "filme" end
	elseif etat == "sort" then
		k = 1 - lisse((RealTime() - t0) / GLISSE)
		if k <= 0 then etat = "coupee" return end
	end
	derniere = { origin = LerpVector(k, origin, o), angles = LerpAngle(k, angles, a), fov = Lerp(k, fov, FOV_SCENE),
		drawviewer = false }
	return derniere
end)


hook.Add("PreDrawViewModel", "KvnBalance_Camera", function()
	if etat ~= "coupee" then return true end
end)
hook.Add("HUDShouldDraw", "KvnBalance_Camera", function(nom)
	if etat ~= "coupee" and nom ~= "CHudChat" and nom ~= "CHudGMod" then return false end
end)

