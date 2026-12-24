-- oink.industries
-- lua source: addons/bodygroupr-master/lua/entities/bodyman_closet/cl_init.lua
include("shared.lua")

-- Dessine le modele et sa plaque d'acces, avec le rendu partage de l'armurerie.
-- Aucun parametre ni valeur de retour.
function ENT:Draw()
	self:DrawModel()
	local LDArmory = _G.LDArmory
	if not LDUI or not LDArmory or not LDArmory.PaintWorldLabel then return end
	if not IsValid(LocalPlayer()) then return end

	local alpha = 255
	local viewdist = BODYMAN.ClosetViewDistance

	-- calculate alpha
	local max = viewdist
	local min = viewdist*0.75

	local dist = LocalPlayer():EyePos():Distance( self:GetPos() )

	if dist > min and dist < max then
		local frac = InverseLerp( dist, max, min )
		alpha = alpha * frac
	elseif dist > max then
		alpha = 0
	end

	local oang = self:GetAngles()

	local ang = self:GetAngles()
	local pos = self:GetPos()

	ang:RotateAroundAxis( oang:Up(), 90 )
	ang:RotateAroundAxis( oang:Right(), -90 )

	-- Place le texte devant la face du modele, avec une marge de 2 unites.
	local frontOffset = self:OBBMaxs().x + 2
	pos = pos + oang:Forward() * frontOffset + oang:Up() * 52

	if alpha > 0 then
		cam.Start3D2D( pos, ang, 0.065 )
			surface.SetAlphaMultiplier(alpha / 255)
			LDArmory.PaintWorldLabel("VESTIAIRE", "ARMOIRE", LDUI.C.red, "[E]  PERSONNALISER")
			surface.SetAlphaMultiplier(1)
		cam.End3D2D()
	end

end

