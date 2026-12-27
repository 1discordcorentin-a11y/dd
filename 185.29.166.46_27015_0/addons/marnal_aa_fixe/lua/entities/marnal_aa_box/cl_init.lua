-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/entities/marnal_aa_box/cl_init.lua
include("shared.lua")
local red = Color(255, 130, 80)
function ENT:Draw()
	local me = LocalPlayer()
	local distance = me:GetPos():DistToSqr(self:GetPos())
	-- Modèle très détaillé, sans version allégée : au-delà de 75 m il ne se voit plus, autant ne pas le dessiner.
	if distance > 4000 ^ 2 then return end
	self:DrawModel()
	if distance > 450 ^ 2 then return end
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	cam.Start3D2D(self:LocalToWorld(Vector(8.1, 0, 25)), ang, .065)
	local faction = self:GetFaction()
	local health = self:GetBoxHealth()
	draw.SimpleText("AA · " .. (faction == "france" and "FR" or "RU"), "DermaDefaultBold", 0, 0, color_white, TEXT_ALIGN_CENTER)
	local seen = me:GetEyeTrace().Entity
	if seen == self or (IsValid(seen) and seen.GetControlBox and seen:GetControlBox() == self) then
		local char = me.GetChar and me:GetChar()
		local mine = char and char.GetFaction and char:GetFaction() == faction
		local ammo, capacity = self:GetAmmoCount(), self:GetCapacity()
		local open = self:GetOpen()
		local remaining = self:GetWorkEnd() - CurTime()
		local text = open and "[E] Fermer" or "[E] Ouvrir"
		if remaining > 0 then
			text = (self:GetRepairing() and "Réparation : " or "Recharge : ") .. math.ceil(remaining) .. " s · restez à proximité"
		elseif health < 250 and mine then
			local price = self:GetRepairPrice()
			text = "[E] Réparer · " .. (price > 0 and ParadoxMRP.FormatMoney(price, faction) or "gratuit")
		elseif health <= 0 then
			text = "HORS SERVICE"
		elseif open and ammo < capacity and mine then
			text = "[E] Recharger · [Alt+E] Fermer"
		end

		draw.SimpleText(text, "DermaDefault", 0, 24, health <= 0 and red or color_white, TEXT_ALIGN_CENTER)
		draw.SimpleText("Missiles : " .. ammo .. " / " .. capacity, "DermaDefault", 0, 45, color_white, TEXT_ALIGN_CENTER)
	end

	cam.End3D2D()
end

