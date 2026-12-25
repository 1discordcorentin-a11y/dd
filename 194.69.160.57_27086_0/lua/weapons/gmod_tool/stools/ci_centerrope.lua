-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ci_centerrope.lua

TOOL.Category = "Constraints"
TOOL.Name = "Rope - Center"

if CLIENT then

	language.Add( "tool.ci_centerrope.name", "Rope - Center" )
	language.Add( "tool.ci_centerrope.desc", "Creates a rope in the center of the first entity, attaching it to the second point" )
	language.Add( "tool.ci_centerrope.help", "Creates a rope in the center of the first entity, attaching it to the second point" )
	language.Add( "tool.ci_centerrope.left", "Left Click: Select the entity in which the rope will center")
	language.Add( "tool.ci_centerrope.left_1", "Left Click: Select the point where the other end of the rope should connect to")
	language.Add( "tool.ci_centerrope.reload", "Reload: Removes all elastic constraints from entity")

	language.Add( "tool.ci_centerrope.xoffset", "X Offset:" )
	language.Add( "tool.ci_centerrope.yoffset", "Y Offset:" )
	language.Add( "tool.ci_centerrope.zoffset", "Z Offset:" )
	language.Add( "tool.ci_centerrope.credits", "Made by AquaRex" )
	
end

TOOL.ClientConVar[ "forcelimit" ] = "0"
TOOL.ClientConVar[ "addlength" ] = "0"
TOOL.ClientConVar[ "material" ] = "cable/cable"
TOOL.ClientConVar[ "width" ] = "1"
TOOL.ClientConVar[ "rigid" ] = "1"
TOOL.ClientConVar[ "xoffset" ] = "0"
TOOL.ClientConVar[ "yoffset" ] = "0"
TOOL.ClientConVar[ "zoffset" ] = "0"

TOOL.Information = {
	{ name = "left", stage = 0 },
	{ name = "left_1", stage = 1 },
	{ name = "reload" }
}

function TOOL:LeftClick( trace )

	if ( IsValid( trace.Entity ) && trace.Entity:IsPlayer() ) then return end
	
	if ( IsValid( trace.Entity ) && trace.Entity:IsWorld() ) then return end

	-- If there's no physics object then we can't constraint it!
	if ( SERVER && !util.IsValidPhysicsObject( trace.Entity, trace.PhysicsBone ) ) then return false end

	local iNum = self:NumObjects()

	local Phys = trace.Entity:GetPhysicsObjectNum( trace.PhysicsBone )
	self:SetObject( iNum + 1, trace.Entity, trace.HitPos, Phys, trace.PhysicsBone, trace.HitNormal )

	if ( iNum > 0 ) then

		if ( CLIENT ) then

			self:ClearObjects()
			return true

		end

		-- Get client's CVars
		local forcelimit = self:GetClientNumber( "forcelimit" )
		local addlength = self:GetClientNumber( "addlength" )
		local material = self:GetClientInfo( "material" )
		local width = self:GetClientNumber( "width" )
		local rigid = self:GetClientNumber( "rigid" ) == 1
		local xo = self:GetClientNumber( "xoffset" )
		local yo = self:GetClientNumber( "yoffset" )
		local zo = self:GetClientNumber( "zoffset" )

		-- Get information we're about to use
		local Ent1, Ent2 = self:GetEnt( 1 ), self:GetEnt( 2 )
		local Bone1, Bone2 = self:GetBone( 1 ), self:GetBone( 2 )
		local WPos1, WPos2 = self:GetPos( 1 ), self:GetPos( 2 )
		local LPos1, LPos2 = self:GetLocalPos( 1 ), self:GetLocalPos( 2 )
		local length = ( WPos1 - WPos2 ):Length()

		local constraint, rope = constraint.Rope( Ent1, Ent2, 0, 0, Vector(xo, yo, zo), LPos2, 0, addlength, forcelimit, width, material, rigid )

		-- Clear the objects so we're ready to go again
		self:ClearObjects()

		-- Add The constraint to the players undo table

		undo.Create( "Rope" )
			undo.AddEntity( constraint )
			undo.AddEntity( rope )
			undo.SetPlayer( self:GetOwner() )
		undo.Finish()

		self:GetOwner():AddCleanup( "ropeconstraints", constraint )
		self:GetOwner():AddCleanup( "ropeconstraints", rope )

	else

		self:SetStage( iNum + 1 )

	end

	return true

end


function TOOL:Reload( trace )

	if ( !IsValid( trace.Entity ) || trace.Entity:IsPlayer() ) then return false end
	if ( CLIENT ) then return true end

	return constraint.RemoveConstraints( trace.Entity, "Rope" )

end

function TOOL:Holster()

	self:ClearObjects()

end

local ConVarsDefault = TOOL:BuildConVarList()

function TOOL.BuildCPanel( CPanel )

	CPanel:AddControl( "Header", { Description = "#tool.ci_centerrope.help" } )

	CPanel:AddControl( "ComboBox", { MenuButton = 1, Folder = "rope", Options = { [ "#preset.default" ] = ConVarsDefault }, CVars = table.GetKeys( ConVarsDefault ) } )

	CPanel:AddControl( "Slider", { Label = "#tool.forcelimit", Command = "ci_centerrope_forcelimit", Type = "Float", Min = 0, Max = 1000, Help = true } )
	CPanel:AddControl( "Slider", { Label = "#tool.rope.addlength", Command = "ci_centerrope_addlength", Type = "Float", Min = -500, Max = 500, Help = true } )

	CPanel:AddControl( "CheckBox", { Label = "#tool.rope.rigid", Command = "ci_centerrope_rigid", Help = true } )

	CPanel:AddControl( "Slider", { Label = "#tool.rope.width", Command = "ci_centerrope_width", Type = "Float", Min = 0, Max = 10 } )
	CPanel:AddControl( "RopeMaterial", { Label = "#tool.rope.material", ConVar = "ci_centerrope_material" } )
	
	CPanel:AddControl( "Slider", { Label = "#tool.ci_centerrope.xoffset", Command = "ci_centerrope_xoffset", Type = "Float", Min = -500, Max = 500 } )
	CPanel:AddControl( "Slider", { Label = "#tool.ci_centerrope.yoffset", Command = "ci_centerrope_yoffset", Type = "Float", Min = -500, Max = 500 } )
	CPanel:AddControl( "Slider", { Label = "#tool.ci_centerrope.zoffset", Command = "ci_centerrope_zoffset", Type = "Float", Min = -500, Max = 500 } )
	
	CPanel:AddControl( "Header", { Description = "#tool.ci_centerrope.credits" } )

end

