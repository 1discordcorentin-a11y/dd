-- oink.industries
-- lua source: lua/weapons/dmod_base/cl_init.lua
include("shared.lua")
include("smokesystem_config.lua")
SWEP.DrawAmmo = false
local scrX, scrY = ScrW(), ScrH()
local weedpic = Material("legendofrobbo/weedicon.png", "smooth")
local drugnames = {"OG Kush", "Luke Skywalker", "Bubba Kush", "Maui Wowie", "Pineapple Express", "Cigs", "Meth"}
local drugfx = {"Blurred vision\nColorful\nSound Echoes",
Either(SmokeCFG.EnableServersideEffects, "Higher Jump\n", "").."Edges Visible\nVision Blurred",
"Cartoon World\nBlurred Vision\nSound Echoes",
Either(SmokeCFG.EnableServersideEffects, tostring(SmokeCFG.MauiWowieHealthIncrement).." Extra Health\n", "").."Colorful\nBlurred Vision",
"Colorful\nEdges Visible",
"Hazy Vision",
"Yellow Vision\nColors Distorted\nCrazy Vision\nSound Echoes"..Either(SmokeCFG.EnableServersideEffects, "\nBuffed Damage", "")}
function SWEP:DrawHUD()
	if !IsValid(self) or !self:GetLit() or !SmokeCFG.EnableDrugInformation or GetViewEntity() != LocalPlayer() then return end
	local ply = LocalPlayer()
	local hudpos = ply:GetViewModel():GetAttachment("1").Pos:ToScreen()
	if self:GetWeedType() == 6 then
		hudpos.y = hudpos.y + self:UnifyY(200)
	end
	local bounce = math.sin(CurTime()) * 15
	surface.SetMaterial(weedpic)
	surface.SetDrawColor(Color(50, 50, 50, 100))
	surface.DrawTexturedRect(hudpos.x -self:UnifyX(150), (hudpos.y-self:UnifyY(15)) + bounce, 100, 100)
	surface.SetDrawColor(Color(255, 255, 255))
	local coef = 1 - (self:GetWeedAmount()/100)
	surface.DrawTexturedRectUV(hudpos.x-self:UnifyX(150), ((hudpos.y-self:UnifyY(15)) + bounce) + (coef*100), 100, 100 - (coef*100), 0, coef, 1, 1)
	draw.DrawText(drugnames[self:GetWeedType()], "HudSelectionText", hudpos.x - self:UnifyX(100), (hudpos.y+self:UnifyY(85)) + bounce, Color(205, 255, 205), 1)
	draw.DrawText(drugfx[self:GetWeedType()], "HudSelectionText", hudpos.x - self:UnifyX(100), (hudpos.y + self:UnifyY(105)) + bounce, Color(155, 155, 155), 1)
end
function SWEP:UnifyX(num)
	return scrX * (num / scrX)
end
function SWEP:UnifyY(num)
	return scrY * (num / scrY)
end
