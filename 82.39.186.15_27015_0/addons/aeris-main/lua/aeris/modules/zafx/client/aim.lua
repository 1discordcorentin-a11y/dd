-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zafx/client/aim.lua
local CIRCLE = Material("aeris/fight/circle_zone.png", "smooth noclamp vertexalpha nocull")
local CIRCLE_LIFT = 2

local function DrawAim(bDepth, bSkybox)
	if bDepth or bSkybox then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) or not pLocal:Alive() then return end

	local eWeapon = pLocal:GetActiveWeapon()
	if not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_fight_base" then return end

	local tAttack = Aeris.Fight.Attacks[pLocal:GetFightSelectedAttack()]
	if not tAttack or tAttack.Shot ~= "target" then return end

	local vPos = Aeris.ZaFx.GetGround(Aeris.ZaFx.GetTargetPoint(pLocal, tAttack.Range), pLocal)
	local nSize = tAttack.HitRadius * 2
	render.SetMaterial(CIRCLE)
	render.DrawQuadEasy(vPos + vector_up * CIRCLE_LIFT, vector_up, nSize, nSize, color_white)
end

hook.Add("PostDrawTranslucentRenderables", "Aeris.ZaFx:Aim", DrawAim)

