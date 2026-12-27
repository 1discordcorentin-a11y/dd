-- oink.industries
-- lua source: addons/marnal_base_lvs/lua/effects/lvs_upgrade.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

function EFFECT:Init( data )
	self.Ent = data:GetEntity()
	self.Pos = data:GetOrigin()

	local T = CurTime()

	self.LifeTime = 1
	self.DieTime = T + self.LifeTime

	if IsValid( self.Ent ) then
		self.Model = ClientsideModel( MarnalPackChemins.Model(self.Ent:GetModel()), RENDERMODE_TRANSCOLOR )
		self.Model:SetMaterial("models/alyx/emptool_glow")
		self.Model:SetColor( Color(255,200,50,255) )
		self.Model:SetParent( self.Ent, 0 )
		self.Model:SetMoveType( MOVETYPE_NONE )
		self.Model:SetLocalPos( Vector( 0, 0, 0 ) )
		self.Model:SetLocalAngles( Angle( 0, 0, 0 ) )
		self.Model:AddEffects( EF_BONEMERGE )
		self.Model:SetModelScale( self.Ent:GetModelScale() )
	end
end

function EFFECT:Think()
	if not IsValid( self.Ent ) then
		if IsValid( self.Model ) then
			self.Model:Remove()
		end
	end

	if self.DieTime < CurTime() then 
		if IsValid( self.Model ) then
			self.Model:Remove()
		end

		return false
	end
	
	return true
end

function EFFECT:Render()
end

