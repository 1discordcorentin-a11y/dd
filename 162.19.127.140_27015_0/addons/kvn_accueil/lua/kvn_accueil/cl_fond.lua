-- oink.industries
-- lua source: addons/kvn_accueil/lua/kvn_accueil/cl_fond.lua


















KvnAccueil = KvnAccueil or {}
local F = {}
KvnAccueil.Fond = F

F.ZOOM_DEBUT = 1.0
F.ZOOM_FIN = 1.06
F.RATIO = 16 / 9

local ENCRE = Color(10, 31, 38)
local cache = {}

function F.Theme()
	local cv = GetConVar("kvn_noel")
	return (cv and cv:GetBool()) and "noel" or "classique"
end


function F.Materiau(flou)
	local theme = F.Theme()
	local cle = theme .. (flou and "|flou" or "|net")
	local m = cache[cle]
	if m == nil then
		local chemin = "kaven/ecrans/" .. (flou and "flou_" or "fond_") .. theme .. ".jpg"
		m = false
		if file.Exists("materials/" .. chemin, "GAME") then


			local mat = Material(chemin, "smooth")
			if mat and not mat:IsError() then m = mat end
		end
		cache[cle] = m
	end
	return m or nil
end

function F.Pret(flou) return F.Materiau(flou) ~= nil end





function F.Dessiner(flou, zoom, alpha, W, H)
	W, H = W or ScrW(), H or ScrH()
	alpha = alpha or 1
	local mat = F.Materiau(flou)
	if not mat then
		surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255 * alpha)
		surface.DrawRect(0, 0, W, H)
		return false
	end
	local du, dv = 1, 1
	local ecran = W / H
	if ecran > F.RATIO then dv = F.RATIO / ecran else du = ecran / F.RATIO end
	local z = math.max(zoom or 1, 1)
	du, dv = du / z, dv / z
	local u0, v0 = 0.5 - du / 2, 0.5 - dv / 2
	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255 * alpha)
	surface.DrawTexturedRectUV(0, 0, W, H, u0, v0, u0 + du, v0 + dv)
	return true
end


function F.Zoom(u)
	u = math.Clamp(u or 0, 0, 1)
	return F.ZOOM_DEBUT + (F.ZOOM_FIN - F.ZOOM_DEBUT) * u
end




F.Materiau(false)
F.Materiau(true)
hook.Add("InitPostEntity", "KvnAccueil_Fond", function()
	F.Materiau(false)
	F.Materiau(true)
end)

