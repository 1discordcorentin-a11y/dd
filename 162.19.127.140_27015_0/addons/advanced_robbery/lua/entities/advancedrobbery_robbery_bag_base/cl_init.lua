-- oink.industries
-- lua source: addons/advanced_robbery/lua/entities/advancedrobbery_robbery_bag_base/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.TakeInteraction = AdvancedRobbery.Interaction( self, { AddHalo = false } )
	self.TakeInteraction:SetHint( AdvancedRobbery.Language[ AdvancedRobbery.Lang ][ 14 ] )
	self.TakeInteraction:SetAction( KEY_E, 5, 'Take', function( ent )
		return AdvancedRobbery_IsRobber( LocalPlayer() )
	end)

	self.TakeInteractionPolice = AdvancedRobbery.Interaction( self, { AddHalo = false } )
	self.TakeInteractionPolice:SetHint( AdvancedRobbery.Language[ AdvancedRobbery.Lang ][ 15 ] )
	self.TakeInteractionPolice:SetAction( KEY_E, 5, 'PoliceTake', function( ent )
		return AdvancedRobbery_IsPolice( LocalPlayer() )
	end)
end

function ENT:Draw()
	self:DrawModel()
end

