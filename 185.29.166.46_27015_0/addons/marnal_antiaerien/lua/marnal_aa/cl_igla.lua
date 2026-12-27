-- oink.industries
-- lua source: addons/marnal_antiaerien/lua/marnal_aa/cl_igla.lua
local green, amber, white = Color(120, 240, 175), Color(255, 195, 85), Color(230, 235, 240)
function SWEP:DrawHUD()
	weapons.GetStored("tfa_gun_base").DrawHUD(self)
	if not self:GetIronSights() or self:Clip1() < 1 then
		self.wasLocked = false
		return
	end

	local contact = self:GetNWEntity("mrpAAContact")
	local locked = IsValid(contact) and self:GetNWBool("mrpAALock")
	local x, y = ScrW() / 2, ScrH() / 2
	local c = locked and green or IsValid(contact) and amber or white
	local label = locked and "VERROUILLÉ" or IsValid(contact) and "ACQUISITION" or "RECHERCHE"
	surface.SetDrawColor(c)
	surface.DrawCircle(x, y, ScrH() * 0.055, c)
	if IsValid(contact) then
		local pos = contact:WorldSpaceCenter():ToScreen()
		if pos.visible then surface.DrawOutlinedRect(pos.x - 17, pos.y - 17, 34, 34, 2) end
		local t = math.Clamp(1 - (self:GetNWFloat("mrpAAReady") - CurTime()) / 1.25, 0, 1)
		surface.DrawRect(x - 64, y + ScrH() * 0.09, 128 * t, 3)
		if locked and not self.wasLocked then surface.PlaySound("sw/misc/lock.wav") end
	end

	self.wasLocked = locked
	draw.SimpleTextOutlined(label, "DermaDefaultBold", x, y + ScrH() * 0.072, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

