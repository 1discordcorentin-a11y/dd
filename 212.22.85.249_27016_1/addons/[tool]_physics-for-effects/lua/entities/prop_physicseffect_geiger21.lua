-- oink.industries
-- lua source: addons/[tool]_physics-for-effects/lua/entities/prop_physicseffect_geiger21.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName = "prop_physicseffect"
ENT.Category = "Jakub Baku"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

if(SERVER) then
	function ENT:Initialize()
		local mins, maxs = self:GetModelBounds()

		local x0 = mins.x -- Define the min corner of the box
		local y0 = mins.y
		local z0 = mins.z

		local x1 = maxs.x-- Define the max corner of the box
		local y1 = maxs.y
		local z1 = maxs.z

		self:PhysicsInitConvex( {
			Vector( x0, y0, z0 ),
			Vector( x0, y0, z1 ),
			Vector( x0, y1, z0 ),
			Vector( x0, y1, z1 ),
			Vector( x1, y0, z0 ),
			Vector( x1, y0, z1 ),
			Vector( x1, y1, z0 ),
			Vector( x1, y1, z1 )
		} )

		self:EnableCustomCollisions( true )

		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )

		self:SetCollisionGroup(COLLISION_GROUP_PLAYER)

		local dist = mins:Distance(maxs)

	    local phys = self:GetPhysicsObject()
	    if(IsValid(phys)) then
	        phys:SetContents(CONTENTS_SOLID)
	        phys:SetMass(dist)
	        phys:Wake()
	    end
	end
else
	function ENT:Initialize()
		local mins, maxs = self:GetModelBounds()

		local x0 = mins.x -- Define the min corner of the box
		local y0 = mins.y
		local z0 = mins.z

		local x1 = maxs.x-- Define the max corner of the box
		local y1 = maxs.y
		local z1 = maxs.z

		self:PhysicsInitConvex( {
			Vector( x0, y0, z0 ),
			Vector( x0, y0, z1 ),
			Vector( x0, y1, z0 ),
			Vector( x0, y1, z1 ),
			Vector( x1, y0, z0 ),
			Vector( x1, y0, z1 ),
			Vector( x1, y1, z0 ),
			Vector( x1, y1, z1 )
		} )
		
		self:EnableCustomCollisions( true )

		self.Bounds = {}
		self.Bounds.mins = mins
		self.Bounds.maxs = maxs

		if(GetConVar("geiger21_drawbounds"):GetBool()) then
			self.DrawTranslucent = self.DrawWithBounds
		else
			self.DrawTranslucent = self.DrawWithoutBounds
		end
	end

	local wireframe = Material("editor/wireframe")

	function ENT:Think()
		local physobj = self:GetPhysicsObject()

		if ( IsValid( physobj ) ) then
			physobj:SetPos( self:GetPos() )
			physobj:SetAngles( self:GetAngles() )
		end
	end

	function ENT:DrawWithBounds()
		render.SetMaterial(wireframe)
		render.DrawBox(self:GetPos(), self:GetAngles(), self.Bounds.mins, self.Bounds.maxs, Color(0, 0, 255))
		self:DrawModel()
	end

	function ENT:DrawWithoutBounds()
		self:DrawModel()
	end
end
