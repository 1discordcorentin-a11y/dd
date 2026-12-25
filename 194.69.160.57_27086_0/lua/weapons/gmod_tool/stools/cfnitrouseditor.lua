-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/cfnitrouseditor.lua
TOOL.Category		=	"Glide"
TOOL.Name			=	"#tool.cfnitrouseditor.name"
TOOL.Command		=	nil
TOOL.ConfigName		=	""

TOOL.ClientConVar["enabled"] = 0
TOOL.ClientConVar["power"] = 2
TOOL.ClientConVar["depletionrate"] = 0.5
TOOL.ClientConVar["regenrate"] = 0.1
TOOL.ClientConVar["regendelay"] = 2
TOOL.ClientConVar["burst"] = 0
TOOL.ClientConVar["r"] = 35
TOOL.ClientConVar["g"] = 204
TOOL.ClientConVar["b"] = 255

local conVarsDefault = TOOL:BuildConVarList()

local ALLOWED_CLASSES = {
    'base_glide_car',
    'base_glide_bike',
    'base_glide_tank',
    'base_glide_motorcycle',
}

local SUBCLASSES_CLASSES = {
    'base_glide_motorcycle',
    'base_glide_tank',
}

if SERVER then
	--:thinking:
end

if CLIENT then

	TOOL.Information = {
		{ name = "info"},
		{ name = "left" },
		{ name = "right" },
	}

	function TOOL.BuildCPanel(CPanel)
        CPanel:AddControl( "ComboBox", {
			MenuButton = 1,
			Folder = "cfnitrous",
			Options = {
				["#preset.default"] = conVarsDefault
			},
			CVars = table.GetKeys(conVarsDefault)
		})

		CPanel:CheckBox( "#tool.cfnitrouseditor.settings.enabled", "cfnitrouseditor_enabled" )
		CPanel:Help( "#tool.cfnitrouseditor.settings.enabled.desc" )
		CPanel:Help( " " )

		CPanel:NumSlider( "#tool.cfnitrouseditor.settings.power", "cfnitrouseditor_power", 1, 10, 1 )
		CPanel:Help( "#tool.cfnitrouseditor.settings.power.desc" )
		CPanel:Help( " " )
		
		CPanel:NumSlider( "#tool.cfnitrouseditor.settings.depletionrate", "cfnitrouseditor_depletionrate", 0, 10, 1 )
		CPanel:Help( "#tool.cfnitrouseditor.settings.depletionrate.desc" )
		CPanel:Help( " " )
		
		CPanel:NumSlider( "#tool.cfnitrouseditor.settings.regenrate", "cfnitrouseditor_regenrate", 0, 10, 1 )
		CPanel:Help( "#tool.cfnitrouseditor.settings.regenrate.desc" )
		CPanel:Help( " " )
		
		CPanel:NumSlider( "#tool.cfnitrouseditor.settings.regendelay", "cfnitrouseditor_regendelay", 0, 10, 1 )
		CPanel:Help( "#tool.cfnitrouseditor.settings.regendelay.desc" )
		CPanel:Help( " " )
		
		CPanel:CheckBox( "#tool.cfnitrouseditor.settings.burst", "cfnitrouseditor_burst" )
		CPanel:Help( "#tool.cfnitrouseditor.settings.burst.desc" )
		CPanel:Help( " " )

        CPanel:ColorPicker( "#tool.cfnitrouseditor.settings.color", "cfnitrouseditor_r", "cfnitrouseditor_g", "cfnitrouseditor_b" )
		CPanel:Help( "#tool.cfnitrouseditor.settings.color.desc" )
		CPanel:Help( " " )
	end

end

-- function TOOL:RightClick(trace)
--     if CLIENT then return true end
	
--     --Remove nitrous
	
-- 	return true
-- end

function TOOL:LeftClick( trace )
	if CLIENT then return true end

	local ent = trace.Entity

    if not ent.IsGlideVehicle then return end
    if not table.HasValue( ALLOWED_CLASSES, ent.BaseClass.ClassName ) then return end

    ent.NitrousEnabled = tobool( self:GetClientNumber( "enabled" ) )
    ent:SetNWBool( 'NitrousEnabled', ent.NitrousEnabled )

    ent.NitrousPower = self:GetClientNumber( "power" )
    ent.NitrousDepletionRate = self:GetClientNumber( "depletionrate" )
    ent.NitrousRegenRate = self:GetClientNumber( "regenrate" )
    ent.NitrousRegenDelay = self:GetClientNumber( "regendelay" )
    ent.NitrousBurst = tobool( self:GetClientNumber( "burst" ) )

    local r = self:GetClientNumber( "r", 0 )
    local g = self:GetClientNumber( "g", 0 )
    local b = self:GetClientNumber( "b", 0 )

	ent.NitrousColor = Color( r, g, b )

    net.Start( "cfnitrouscolor" )
        net.WriteEntity(ent)
        net.WriteInt(r, 9)
        net.WriteInt(g, 9)
        net.WriteInt(b, 9)
		net.WriteBool(ent.NitrousBurst)
		net.WriteBool(ent.NitrousEnabled)
    net.Broadcast()

    return true 
end

