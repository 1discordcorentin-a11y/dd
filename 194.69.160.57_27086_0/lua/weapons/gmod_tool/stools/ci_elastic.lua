-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/ci_elastic.lua

TOOL.Category = "Constraints"
TOOL.Name = "ElasticSuspension"

if CLIENT then

	language.Add( "tool.ci_elastic.name", "ElasticSuspension" )
	language.Add( "tool.ci_elastic.desc", "Creates an elastic in the center of the first entity selected attached to the second" )
	language.Add( "tool.ci_elastic.help", "Creates an elastic in the center of the first entity selected attached to the second" )
	language.Add( "tool.ci_elastic.left", "Left Click: Select the entity in which the elastic will affect")
	language.Add( "tool.ci_elastic.left_1", "Left Click: Select the entity in which the second elastic point will attach to")
	language.Add( "tool.ci_elastic.reload", "Reload: Removes all elastic constraints from entity")

	language.Add( "tool.ci_elastic.stretchonly", "StretchOnly: " )
	language.Add( "tool.ci_elastic.stretchonly.help", "if enabled, the elastics will not act as a spring, If you're making a car with suspension, you want this disabled!")
	language.Add( "tool.ci_elastic.xoffset", "X Offset:" )
	language.Add( "tool.ci_elastic.yoffset", "Y Offset:" )
	language.Add( "tool.ci_elastic.zoffset", "Z Offset:" )
	language.Add( "tool.ci_elastic.credits", "Made by AquaRex" )
	
end

TOOL.ClientConVar[ "constant" ] = "500"
TOOL.ClientConVar[ "damping" ] = "3"
TOOL.ClientConVar[ "rdamping" ] = "0.01"
TOOL.ClientConVar[ "material" ] = "cable/cable"
TOOL.ClientConVar[ "width" ] = "1"
TOOL.ClientConVar[ "stretch_only" ] = "0"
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
		local width = self:GetClientNumber( "width" )
		local material = self:GetClientInfo( "material" )
		local damping = self:GetClientNumber( "damping" )
		local rdamping = self:GetClientNumber( "rdamping" )
		local constant = self:GetClientNumber( "constant" )
		local stretchonly = self:GetClientNumber( "stretch_only" )
		local xo =  self:GetClientNumber( "xoffset" )
		local yo =  self:GetClientNumber( "yoffset" )
		local zo =  self:GetClientNumber( "zoffset" )

		-- Get information we're about to use
		local Ent1, Ent2 = self:GetEnt( 1 ), self:GetEnt( 2 )
		local Bone1, Bone2 = self:GetBone( 1 ), self:GetBone( 2 )
		local Phys1, Phys2 = self:GetPhys( 1 ), self:GetPhys( 2 )
		local MC1 = Phys1:GetMassCenter()
		local LPos1 = Phys1:LocalToWorld( MC1 )
		local WPos1 = Phys2:WorldToLocal( LPos1 ) 
		
		local constraint, rope = constraint.Elastic( Ent1, Ent2, 0, 0, Vector( 0, 0, 0 ), WPos1 +Vector( xo, yo, zo ), constant, damping, rdamping, material, width, stretchonly )

		-- Add The constraint to the players undo table

		undo.Create( "ElasticSuspension" )
			undo.AddEntity( constraint )
			if ( IsValid( rope ) ) then undo.AddEntity( rope ) end
			undo.SetPlayer( self:GetOwner() )
		undo.Finish()

		self:GetOwner():AddCleanup( "ropeconstraints", constraint )
		if ( IsValid( rope ) ) then self:GetOwner():AddCleanup( "ropeconstraints", rope ) end

		-- Clear the objects so we're ready to go again
		self:ClearObjects()

	else

		self:SetStage( iNum + 1 )

	end

	return true

end

function TOOL:Reload( trace )

	if ( !IsValid( trace.Entity ) || trace.Entity:IsPlayer() ) then return false end
	if ( CLIENT ) then return true end

	return constraint.RemoveConstraints( trace.Entity, "Elastic" )

end

function TOOL:Holster()

	self:ClearObjects()

end

local ConVarsDefault = TOOL:BuildConVarList()

function TOOL.BuildCPanel( CPanel )

	CPanel:AddControl( "Header", { Description = "#tool.ci_elastic.help" } )

	CPanel:AddControl( "ComboBox", { MenuButton = 1, Folder = "ci_elastic", Options = { [ "#preset.default" ] = ConVarsDefault }, CVars = table.GetKeys( ConVarsDefault ) } )

	CPanel:AddControl( "Slider", { Label = "#tool.elastic.constant", Command = "ci_elastic_constant", Type = "Float", Min = 0, Max = 4000, Help = true } )
	CPanel:AddControl( "Slider", { Label = "#tool.elastic.damping", Command = "ci_elastic_damping", Type = "Float", Min = 0, Max = 50, Help = true } )
	CPanel:AddControl( "Slider", { Label = "#tool.elastic.rdamping", Command = "ci_elastic_rdamping", Type = "Float", Min = 0, Max = 1, Help = true } )
	CPanel:AddControl( "CheckBox", { Label = "#tool.ci_elastic.stretchonly", Command = "ci_elastic_stretch_only", Help = true } )

	CPanel:AddControl( "Slider", { Label = "#tool.elastic.width", Command = "ci_elastic_width", Type = "Float", Min = 0, Max = 20 } )
	CPanel:AddControl( "RopeMaterial", { Label = "#tool.elastic.material", ConVar = "ci_elastic_material" } )
	
	CPanel:AddControl( "Slider", { Label = "#tool.ci_elastic.xoffset", Command = "ci_elastic_xoffset", Type = "Float", Min = -500, Max = 500 } )
	CPanel:AddControl( "Slider", { Label = "#tool.ci_elastic.yoffset", Command = "ci_elastic_yoffset", Type = "Float", Min = -500, Max = 500 } )
	CPanel:AddControl( "Slider", { Label = "#tool.ci_elastic.zoffset", Command = "ci_elastic_zoffset", Type = "Float", Min = -500, Max = 500 } )
	
	CPanel:AddControl( "Header", { Description = "#tool.ci_elastic.credits" } )

end

