-- oink.industries
-- lua source: lua/smokesystem_effects.lua
if SERVER then return end
include("smokesystem_config.lua")
local smokesystemmethsteps = {0, false}
local wearoffs = {}
local fakeparticles = {}
local nxtparticle = CurTime()
local smokecol = Color(225,225,225,100)
local smokemat = Material("trails/smoke")
local blurmat = Material("pp/blurscreen")
smokemat:SetInt("$nocull",1)
local actualfx =
{
	-- weed strains
	-- strain 1 - OG Kush
	{
		["blur"] = {.19, .99, .03},
		["bloom"] = {0, .28, 3, 3.1, 2, 7.75, 1, 1, .925},
		["sound"] = true
	},
	-- strain 2 - Luke Skywalker
	{
		["sobel"] = .68,
		["blur"] = {.09, .99, .03}
	},
	-- strain 3 - Bubba Kush
	{
		["blur"] = {.22, .99, .06},
		["color"] = {
			["$pp_colour_addr"] = 0,
			["$pp_colour_addg"] = 0,
			["$pp_colour_addb"] = 0,
			["$pp_colour_brightness"] = -.04,
			["$pp_colour_contrast"] = 1.15,
			["$pp_colour_colour"] = 4.38,
			["$pp_colour_mulr"] = 1.2,
			["$pp_colour_mulg"] = 1.2,
			["$pp_colour_mulb"] = 1.2 },
		["sound"] = true
	},
	-- strain 4 - Maui Wowie
	{
		["blur"] = {.15, .99, .02},
		["bloom"] = {0, .44, 3.8, 3.8, 2, 4.20, .941, 1, 1}
	},
	-- strain 5 - Pineapple express
	{
		["color"] = {
			["$pp_colour_addr"] = 0,
			["$pp_colour_addg"] = 0,
			["$pp_colour_addb"] = 0,
			["$pp_colour_brightness"] = 0,
			["$pp_colour_contrast"] = .88,
			["$pp_colour_colour"] = 3.82,
			["$pp_colour_mulr"] = 1.35,
			["$pp_colour_mulg"] = 1.35,
			["$pp_colour_mulb"] = 1.35 },
		["sobel"] = .14
	},
	-- cigs
	{
		["depth"] = {607.2, 241.65}
	},
	-- meth
	{
		["color"] = {
			["$pp_colour_addr"] = .035,
			["$pp_colour_addg"] = .035,
			["$pp_colour_addb"] = 0,
			["$pp_colour_brightness"] = 0,
			["$pp_colour_contrast"] = 1.03,
			["$pp_colour_colour"] = 1.42,
			["$pp_colour_mulr"] = 0,
			["$pp_colour_mulg"] = 0,
			["$pp_colour_mulb"] = 0 },
		["bloom"] = {0, .44, 4.2, 4.2, 2, 6.48, 1, .961, 1},
		["material"] = {"strider_pinch_dudv", -.78, .37},
		["sound"] = true
	}
}
local function AddSmokeChunk()
	local ply = LocalPlayer()
	local vm = ply:GetViewModel()
	if !IsValid(vm) or !IsValid(ply) then return end
	local p = {}
	local att1 = vm:GetAttachment(1)
	p.position = att1.Pos
	p.position = p.position + att1.Ang:Up()*-.5 + att1.Ang:Right()
	if ply:GetActiveWeapon():GetClass() == "dmod_cigarettes" then
		p.position = att1.Pos + att1.Ang:Right()*-5.92 + att1.Ang:Up()*-2.61
		if ply:GetActiveWeapon().CigHotFix2 then
			p.position = p.position + att1.Ang:Up()*-1.2 + att1.Ang:Forward()*-2
		end
		if ply:GetActiveWeapon().CigHotFix then
			p.position = p.position + att1.Ang:Up()*2.15 + att1.Ang:Right()*.9 + att1.Ang:Forward()*-.13
		end
	end
	if ply:GetActiveWeapon().CigHotFix and string.find(ply:GetActiveWeapon():GetClass(), "joint") then
		p.position = p.position + att1.Ang:Forward()*.38
	end
	if ply:GetActiveWeapon():GetHotFix() then
		p.position = p.position + att1.Ang:Right()*-.9
	end
	p.normal = att1.Ang:Right()
	p.velocity = p.normal * 2
	p.startlife = CurTime()
	p.lifetime = 1
	p.radius = 2
	if fakeparticles then
		table.insert(fakeparticles, #fakeparticles+1, p)
	end
end
local function ProcessSmoke()
	if fakeparticles then
		if CurTime() > nxtparticle then
			AddSmokeChunk()
			nxtparticle = CurTime() + 0.1
		end
		for k,v in ipairs(fakeparticles) do
			v.position = v.position + v.velocity * FrameTime()
			v.velocity = v.velocity + Vector(math.Rand(-4, 4), math.Rand(-4, 4), 10) * 0.005
			if CurTime() > v.startlife + v.lifetime then
				table.remove(fakeparticles, k)
			end
		end
	end
end
hook.Add("PostDrawOpaqueRenderables", "smokesystem_weaponeffects", function()
	local ply = LocalPlayer()
	local wep = LocalPlayer():GetActiveWeapon()
	if !ply:Alive() or ply:InVehicle() or ply:WaterLevel() > 2 or ply:GetViewEntity() != ply or !wep or !IsValid(wep) or wep.Category != "Smoke System" or !wep:GetLit() or wep.PrintName == "Meth Pipe" then return end
	local col = Color(255, 255, 255, 100)
	ProcessSmoke()
	render.SetMaterial(smokemat)
	render.StartBeam(#fakeparticles)
	for k,v in ipairs(fakeparticles) do
		local alphac = ColorAlpha(col, (1-(CurTime()-v.startlife)/v.lifetime) * 64)
		render.AddBeam(v.position, v.radius*(1-k/#fakeparticles), (k/#fakeparticles), alphac)
	end
	render.EndBeam()
end)
hook.Add("RenderScreenspaceEffects", "smokesystem_drugeffects", function()
	if table.Count(wearoffs) >= 1 then
		for k,v in pairs(wearoffs) do
			RenderEffects(actualfx[v[1]], v[2], (v[2]/v[3]) * (.6 + (((v[3]/100)-1)*.15)), true)
			wearoffs[k][2] = v[2] - 1
			if v[2] < 1 then
				wearoffs[k] = nil
			end
		end
	end
	local fx = LocalPlayer().SmokeSystemEffects
	if fx == nil or table.Count(fx) < 1 or !SmokeCFG.EnableClientsideEffects then return end
	for k,v in pairs(fx) do
		RenderEffects(actualfx[k], v[2], .6 + ((v[2]-1)*.15), false)
	end
end)
function GetNewColor(tbl, mul)
	local newtbl = table.Copy(tbl)
	newtbl["$pp_colour_colour"] = tbl["$pp_colour_colour"] * mul
	return newtbl
end
function RenderEffects(effect, k, mul, isTaper)
	if effect["blur"] then DrawMotionBlur(effect["blur"][1], effect["blur"][2], effect["blur"][3]) end
	if effect["bloom"] then DrawBloom(effect["bloom"][1], effect["bloom"][2], effect["bloom"][3], effect["bloom"][4], effect["bloom"][5], effect["bloom"][6]*mul, effect["bloom"][7], effect["bloom"][8], effect["bloom"][9]) end
	if effect["sobel"] then DrawSobel(effect["sobel"] * (math.Clamp(1 - (mul*.6), 0.02, 1))) end
	if effect["color"] then DrawColorModify(GetNewColor(effect["color"], mul)) end
	if effect["depth"] then
		surface.SetDrawColor(255, 255, 255)
		surface.SetMaterial(blurmat)
		blurmat:SetFloat("$blur", math.min(5, k))
		blurmat:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
	end
	if effect["material"] then
		local step = Either(smokesystemmethsteps[2], .005*mul, -.005*mul)
		smokesystemmethsteps[1] = smokesystemmethsteps[1] + step
		if smokesystemmethsteps[1] <= -.73*mul then
			smokesystemmethsteps[2] = true
		elseif smokesystemmethsteps[1] >= .37*mul then
			smokesystemmethsteps[2] = false
		end
		DrawMaterialOverlay("effects/strider_pinch_dudv", smokesystemmethsteps[1])
	end
	if effect["sound"] and !isTaper then
		LocalPlayer():SetDSP(6)
	end
end
function SmokeSystemClientEffect(weedtype, highLvl)
	table.insert(wearoffs, {weedtype, highLvl*100, highLvl*100})
end
