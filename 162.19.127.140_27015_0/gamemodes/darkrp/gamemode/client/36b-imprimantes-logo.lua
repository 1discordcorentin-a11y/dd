-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/36b-imprimantes-logo.lua



















KAVEN.ImprimantesLogo = KAVEN.ImprimantesLogo or {}
local IL = KAVEN.ImprimantesLogo

local MATERIAU = "models/ogl/ogl_oneprint"
local TEXTURE, RELIEF = "models/ogl/ogl_oneprint", "models/ogl/ogl_oneprint_nrm"
local LOGO = "kaven/logo.png"


local TAILLE = 1024

local REF = 2048



local ZONES = {


	{ copies = { { 167, 1079, 456, 1284, 167, 790 }, { 167, 1284, 456, 1489, 167, 1560 } },
		centre = { 343, 1266 }, diametre = 300, angle = 90 },

	{ copies = { { 1129, 104, 1261, 290, 1135, 320 }, { 1261, 104, 1392, 290, 1250, 320 } },
		centre = { 1260, 197 }, diametre = 184, angle = 180 },

	{ copies = { { 1488, 760, 1767, 952, 1488, 1000 } }, reliefSeul = true,
		centre = { 1627, 856 }, diametre = 176, angle = 180 },
}



local function cible(nom)



	return GetRenderTargetEx(nom, TAILLE, TAILLE, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE, 16, 2,
		IMAGE_FORMAT_BGRA8888)
end

local function source(nom, texture)
	return CreateMaterial(nom, "UnlitGeneric", { ["$basetexture"] = texture })
end



local function peindreCible(rt, src, logo, relief)
	local L, H = rt:Width(), rt:Height()
	local kx, ky = L / REF, H / REF


	render.PushRenderTarget(rt, 0, 0, L, H)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(src)
			surface.DrawTexturedRect(0, 0, L, H)
			for _, z in ipairs(ZONES) do
				if relief or not z.reliefSeul then
					surface.SetMaterial(src)
					for _, c in ipairs(z.copies) do
						local w, h = c[3] - c[1], c[4] - c[2]
						surface.DrawTexturedRectUV(c[1] * kx, c[2] * ky, w * kx, h * ky,
							c[5] / REF, c[6] / REF, (c[5] + w) / REF, (c[6] + h) / REF)
					end
				end
				if not relief then
					surface.SetMaterial(logo)
					surface.DrawTexturedRectRotated(z.centre[1] * kx, z.centre[2] * ky, z.diametre * kx, z.diametre * ky, z.angle)
				end
			end
		cam.End2D()
	render.PopRenderTarget()
end


function IL.Peindre()
	local logo = Material(LOGO, "smooth mips")
	local mat = Material(MATERIAU)
	if not logo or logo:IsError() or not mat or mat:IsError() then return false end
	if not IL.Base then
		IL.Base, IL.Relief = cible("kaven_imprimante_logo"), cible("kaven_imprimante_relief")
		IL.SourceBase = source("kaven_imprimante_source", TEXTURE)
		IL.SourceRelief = source("kaven_imprimante_source_relief", RELIEF)
	end
	peindreCible(IL.Base, IL.SourceBase, logo, false)
	peindreCible(IL.Relief, IL.SourceRelief, logo, true)
	mat:SetTexture("$basetexture", IL.Base)
	mat:SetTexture("$bumpmap", IL.Relief)
	IL.Pose, IL.Arret = true, nil
	return true
end


function IL.Retirer()
	local mat = Material(MATERIAU)
	if mat and not mat:IsError() then
		mat:SetTexture("$basetexture", TEXTURE)
		mat:SetTexture("$bumpmap", RELIEF)
	end
	IL.Pose, IL.Arret = false, true
end


local function imprimantePres()
	local moi = LocalPlayer()
	if not IsValid(moi) then return false end
	local p = moi:GetPos()
	for _, e in ipairs(ents.FindByClass("oneprint")) do
		if e:GetPos():DistToSqr(p) < 2500 * 2500 then return true end
	end
	return false
end





local prochaine = 0
hook.Add("PostRenderVGUI", "kaven_imprimantes_logo", function()
	local t = RealTime()
	if t < prochaine then return end
	if IL.Pose then
		prochaine = t + 10
		if not imprimantePres() then return end
	else
		prochaine = t + 2
		if IL.Arret then return end
	end
	IL.Peindre()
end)

