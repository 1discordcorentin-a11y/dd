-- oink.industries
-- lua source: addons/ld_workshop_misc/lua/weapons/animation_swep_base/shared.lua
--[[
Only allowed to use in Addons by
​Mattis 'Mattzimann' Krämer
]]--

SWEP.Author					= "Mattzimann & Oninoni"
SWEP.Purpose				= "Classe de base pour les animations"
SWEP.Instructions 			= "Clic pour jouer l'animation"
SWEP.Category 				= "Animations"

SWEP.PrintName				= "Animation"
SWEP.Slot					= 4
SWEP.SlotPos				= 5
SWEP.DrawAmmo				= false

SWEP.Spawnable				= false

SWEP.DefaultHoldType = "normal"

SWEP.ViewModel 				= "models/weapons/v_357.mdl"
SWEP.WorldModel 			= "models/weapons/w_357.mdl"

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.Weight					= 1
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false
SWEP.deactivateOnMove		= 0

function SWEP:DrawWorldModel()
end

function SWEP:PreDrawViewModel()
    render.SetBlend(0)
end

function SWEP:PostDrawViewModel()
    render.SetBlend(1)
end

function SWEP:Initialize()
	self:SetHoldType(self.DefaultHoldType)

	if CLIENT then
		AnimationSWEP.GestureAngles[self:GetClass()] = self:GetGesture()
	end

	if SERVER then

		if PlayerConfig and PlayerConfig.NoDropWeapons then
			table.insert(PlayerConfig.NoDropWeapons, self:GetClass())
		end
	end
end

if CLIENT then
	local animationStatusText = "Animation en cours"
	local animationStatusFont = "LD.Body"

	-- Affiche l'état de la pose du joueur local en première personne. Aucun retour.
	function SWEP:DrawHUD()
		local owner = self:GetOwner()
		if not IsValid(owner) or owner ~= LocalPlayer() or not owner:Alive() then return end
		if GetViewEntity() ~= owner or owner:ShouldDrawLocalPlayer() then return end
		if not owner:GetNWBool("animationStatus") or owner:GetNWString("animationClass") ~= self:GetClass() then return end
		local ui = _G.LDUI
		if not ui or not ui.PaintBevel then return end

		local scale, colors = ui.S, ui.C
		surface.SetFont(animationStatusFont)
		local textWidth, textHeight = surface.GetTextSize(animationStatusText)
		local width = textWidth + scale(32)
		local height = textHeight + scale(14)
		local centerX = math.floor(ScrW() / 2)
		local x = centerX - math.floor(width / 2)
		local y = ScrH() - scale(64) - height

		ui.PaintBevel(x, y, width, height, scale(5), colors.surface, colors.border)
		draw.SimpleText(animationStatusText, animationStatusFont, centerX, y + height / 2,
			colors.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	-- Should be overidden in child file.
	function SWEP:GetGesture()
		return {}
	end

	function SWEP:PrimaryAttack()
	end
	function SWEP:SecondaryAttack()
	end
end

if SERVER then
	function SWEP:PrimaryAttack()
		ply = self.Owner

		if not ply:GetNWBool("animationStatus") then
			if not ply:Crouching() and ply:GetVelocity():Length() < 5 and not ply:InVehicle() then
				AnimationSWEP:Toggle(ply, true, self:GetClass(), self.deactivateOnMove)
			end
		else
			AnimationSWEP:Toggle(ply, false)
		end
	end

	function SWEP:SecondaryAttack()
		ply = self.Owner
		
		if not ply:GetNWBool("animationStatus") then
			if not ply:Crouching() and ply:GetVelocity():Length() < 5 and not ply:InVehicle() then
				AnimationSWEP:Toggle(ply, true, self:GetClass(), self.deactivateOnMove)
			end
		else
			AnimationSWEP:Toggle(ply, false)
		end
	end

	function SWEP:OnRemove()
		local ply = self.Owner
		AnimationSWEP:Toggle(ply, false)
	end

	function SWEP:OnDrop()
		local ply = self.Owner
		AnimationSWEP:Toggle(ply, false)
	end

	function SWEP:Holster()
		local ply = self.Owner
		AnimationSWEP:Toggle(ply, false)
		return true
	end
end

