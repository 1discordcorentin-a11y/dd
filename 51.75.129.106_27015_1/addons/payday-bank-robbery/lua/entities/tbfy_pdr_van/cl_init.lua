-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_pdr_van/cl_init.lua
include('shared.lua')
function ENT:Think ()
	if ( !self.Window || !self.Window:IsValid() ) then		
		self.Window = ClientsideModel("models/props/cs_militia/van_glass.mdl", RENDERGROUP_OPAQUE);
		self.Window:PhysicsInit( SOLID_NONE )
		self.Window:SetMoveType( MOVETYPE_NONE )
		self.Window:SetSolid( SOLID_NONE )
	end
	
	if (IsValid(self.Window)) then
	    local ang = self.Entity:GetAngles()
		self.Window:SetAngles( ang )
		self.Window:SetPos( self.Entity:GetPos())
		self.Window:SetParent(self.Entity)	
	end	
end

function ENT:Draw()
	self:DrawModel()	
end

function ENT:OnRemove( )
	if (IsValid(self.Window)) then
		self.Window:Remove();
	end
end	

