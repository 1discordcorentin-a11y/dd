-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/cl_tfa_rtbgblur.lua
local FT = FrameTime

local tfablurintensity = 0

local cv_3dscopes = GetConVar("cl_tfa_3dscope")

local cv_mode = CreateClientConVar("cl_tfa_fx_rtscopeblur_mode", "1", true, false)
local funcs = {}

local cv_blur_passes = CreateClientConVar("cl_tfa_fx_rtscopeblur_passes", "3", true, false)
local cv_blur_intensity = CreateClientConVar("cl_tfa_fx_rtscopeblur_intensity", "4", true, false)
local blurTex = Material("pp/blurscreen")
funcs[1] = function()
	surface.SetDrawColor(color_white)
	render.SetMaterial(blurTex)
	local passes = cv_blur_passes:GetInt()

	for _ = 1, passes do
		render.UpdateScreenEffectTexture()

		blurTex:SetFloat("$blur", tfablurintensity * cv_blur_intensity:GetFloat() / math.sqrt(passes) )
		blurTex:Recompute()

		render.DrawScreenQuad()
	end
end

local blur_mat = Material("pp/bokehblur")
funcs[2] = function()
	render.UpdateScreenEffectTexture()
	render.UpdateFullScreenDepthTexture()

	blur_mat:SetTexture("$BASETEXTURE", render.GetScreenEffectTexture())
	blur_mat:SetTexture("$DEPTHTEXTURE", render.GetResolvedFullFrameDepth())

	blur_mat:SetFloat("$size", tfablurintensity * cv_blur_intensity:GetFloat() * 1.5 )
	blur_mat:SetFloat("$focus", 0)
	blur_mat:SetFloat("$focusradius", 0.25)

	render.SetMaterial(blur_mat)
	render.DrawScreenQuad()
end

-- SUNSET PERF 22/12/2026 : ce crochet passe deux fois par image (le monde, et le ciel 3D). L'arme d'abord : sans lunette a ecran,
-- plus rien d'autre n'est lu. Hors visee et flou retombe, sortie tout de suite. Le flou n'est plus dessine au passage du ciel 3D : il
-- l'etait une premiere fois avant le monde, puis encore une fois par-dessus toute l'image.
local GetTable = FindMetaTable("Entity").GetTable
local GetActiveWeapon = FindMetaTable("Player").GetActiveWeapon

hook.Add("PostDrawTranslucentRenderables", "tfa_draw_rt_blur", function(_, _, ciel)
	if TFA.DrawingRenderTarget then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local wep = GetActiveWeapon(ply)
	if not IsValid(wep) then return end

	local wep2 = GetTable(wep)
	if not wep2.IsTFAWeapon or not wep2.GetStat then return end
	if not wep2.GetStatL(wep, "RTDrawEnabled") and not wep2.RTCode and not wep2.GetStatL(wep, "RTMaterialOverride") then return end

	local progress = math.Clamp(wep2.CLIronSightsProgress or 0, 0, 1)

	if progress == 0 and tfablurintensity < 0.001 then
		tfablurintensity = 0
		return
	end

	if not cv_3dscopes:GetBool() then return end

	local mode = cv_mode:GetInt()
	if not isfunction(funcs[mode]) then return end
	if ply:ShouldDrawLocalPlayer() then return end
	if not wep2.GetStatL(wep, "RTBGBlur") then return end

	if wep2.GLDeployed and wep2.GLDeployed(wep) then
		tfablurintensity = Lerp(FT() * 12.5, tfablurintensity, 0)
	else
		tfablurintensity = Lerp(FT() * 25, tfablurintensity, progress)
	end

	if not ciel and tfablurintensity > 0.05 then
		funcs[mode]()
	end
end)

hook.Add("NeedsDepthPass", "aaaaaaaaaaaaaaaaaaNeedsDepthPass_TJA_IronSight", function()
	if tfablurintensity > 0.05 and cv_mode:GetInt() == 2 then
		if not cv_3dscopes:GetBool() then return end

		DOFModeHack(true)

		return true
	end
end)
