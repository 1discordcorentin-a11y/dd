-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/cfbackfireeditor.lua
TOOL.Category		=	"Glide"
TOOL.Name			=	"#tool.cfbackfireeditor.name"
TOOL.Command		=	nil
TOOL.ConfigName		=	""

TOOL.ClientConVar["minrpmfraction"] = 0.45
TOOL.ClientConVar["r"] = 255
TOOL.ClientConVar["g"] = 190
TOOL.ClientConVar["b"] = 100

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
	}

	function TOOL.BuildCPanel(CPanel)
        CPanel:AddControl( "ComboBox", {
			MenuButton = 1,
			Folder = "cfbackfire",
			Options = {
				["#preset.default"] = conVarsDefault
			},
			CVars = table.GetKeys(conVarsDefault)
		})
		
		CPanel:NumSlider( "#tool.cfbackfireeditor.settings.minrpmfraction", "cfbackfireeditor_minrpmfraction", 0, 1, 2 )
		CPanel:Help( "#tool.cfbackfireeditor.settings.minrpmfraction.desc" )
		CPanel:Help( " " )

        CPanel:ColorPicker( "#tool.cfbackfireeditor.settings.color", "cfbackfireeditor_r", "cfbackfireeditor_g", "cfbackfireeditor_b" )
		CPanel:Help( "#tool.cfbackfireeditor.settings.color.desc" )
		CPanel:Help( " " )
	end

end

function TOOL:LeftClick( trace )
	if CLIENT then return true end

	local ent = trace.Entity

    if not ent.IsGlideVehicle then return end
    if not table.HasValue( ALLOWED_CLASSES, ent.BaseClass.ClassName ) then return end

    local minRPMFraction = self:GetClientNumber( "minrpmfraction" )

    local r = self:GetClientNumber( "r", 0 )
    local g = self:GetClientNumber( "g", 0 )
    local b = self:GetClientNumber( "b", 0 )

	ent.BackfireMinRPMFraction = minRPMFraction
    ent.BackfireColor = Color(r, g, b)

    net.Start( "cfbackfire" )
        net.WriteEntity(ent)
		net.WriteFloat(minRPMFraction)
        net.WriteInt(r, 9)
        net.WriteInt(g, 9)
        net.WriteInt(b, 9)
    net.Broadcast()

    return true 
end

