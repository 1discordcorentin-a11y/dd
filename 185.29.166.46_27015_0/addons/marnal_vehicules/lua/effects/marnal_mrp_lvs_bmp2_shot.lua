-- oink.industries
-- lua source: addons/marnal_vehicules/lua/effects/marnal_mrp_lvs_bmp2_shot.lua
function EFFECT:Init( data )
	local ent = data:GetEntity()
	local pos = data:GetOrigin()
	local dir = data:GetNormal()

	local fx = EffectData()
	fx:SetOrigin( pos )
	fx:SetNormal( dir )
	fx:SetEntity( ent )
	util.Effect( "lvs_muzzle", fx )

	if not IsValid( ent ) or not ent.OnBMPShot then return end

	ent:OnBMPShot( data:GetFlags(), pos, dir )
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

