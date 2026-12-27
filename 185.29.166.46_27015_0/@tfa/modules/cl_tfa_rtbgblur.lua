-- oink.industries
-- lua source: @tfa/modules/cl_tfa_rtbgblur.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local FT = FrameTime

local tfablurintensity = 0

local cv_3dscopes = GetConVar("cl_tfa_3dscope")

local cv_mode = CreateClientConVar("cl_tfa_fx_rtscopeblur_mode", "1", true, false)
local funcs = {}


CreateClientConVar("cl_tfa_fx_rtscopeblur_passes", "3", true, false)
local cv_blur_intensity = CreateClientConVar("cl_tfa_fx_rtscopeblur_intensity", "4", true, false)
local blurTex = Material("pp/blurscreen")
funcs[1] = function()
surface.SetDrawColor(color_white)
render.SetMaterial(MarnalPackChemins.Material(blurTex))
render.UpdateScreenEffectTexture()



blurTex:SetFloat("$blur", tfablurintensity * cv_blur_intensity:GetFloat())
blurTex:Recompute()

render.DrawScreenQuad()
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

render.SetMaterial(MarnalPackChemins.Material(blur_mat))
render.DrawScreenQuad()
end

local FrameNumber = FrameNumber
local blurWep, blurFrame, blurEligible

hook.Add("PostDrawTranslucentRenderables", "tfa_draw_rt_blur", function(bDrawingDepth, bDrawingSkybox)
if bDrawingDepth or bDrawingSkybox or TFA.DrawingRenderTarget then return end

if not cv_3dscopes:GetBool() then return end

local mode = cv_mode:GetInt()
if not isfunction(funcs[mode]) then return end

local ply = LocalPlayer()
if not IsValid(ply) or ply:ShouldDrawLocalPlayer() then return end

local wep = ply:GetActiveWeapon()
if not IsValid(wep) or not wep.IsTFAWeapon or not wep.GetStat then return end




local frame = FrameNumber()

if wep ~= blurWep or frame ~= blurFrame then
blurWep, blurFrame = wep, frame
blurEligible = (wep.RTCode or wep:GetStatL("RTDrawEnabled") or wep:GetStatL("RTMaterialOverride")) and wep:GetStatL("RTBGBlur")


if blurEligible and not (wep.GLDeployed and wep:GLDeployed()) then
local progress = math.Clamp(wep.CLIronSightsProgress or 0, 0, 1)
tfablurintensity = Lerp(FT() * 25, tfablurintensity, progress)
else
tfablurintensity = Lerp(FT() * 12.5, tfablurintensity, 0)
end
end

if blurEligible and tfablurintensity > 0.05 then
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
