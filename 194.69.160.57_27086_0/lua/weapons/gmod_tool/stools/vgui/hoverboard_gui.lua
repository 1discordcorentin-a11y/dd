-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/vgui/hoverboard_gui.lua

function PANEL:Init()
	--self.AttributePoints = 5
	self.Attributes = {}

	self.BoardSelect = vgui.Create("PropSelect", self)
	self.BoardSelect:SetConVar("hoverboard_model")
	self.BoardSelect:Dock(TOP)
	self.BoardSelect.Label:SetText("Select Model")

	--[[self.PointsText = vgui.Create( "DLabel", self )
	self.PointsText:SetText( "Attribute Points: 0" )
	self.PointsText:SetDark( true )
	self.PointsText:SizeToContents()]]

	self:AddAttribute("Speed", 1, 16)
	self:AddAttribute("Jump", 0, 16)
	self:AddAttribute("Turn", 1, 64)
	self:AddAttribute("Flip", 1, 16)
	self:AddAttribute("Twist", 1, 16)
end

function PANEL:PerformLayout()
	self:SizeToChildren(false, true)

	--self:UpdatePoints()
end

--[[local HoverPoints = 5
net.Receive( "rb655_hoverpoints", function()
	HoverPoints = tonumber( net.ReadString() )
end )]]

function PANEL:PopulateBoards(tbl)
	for _, board in pairs(tbl) do

		self.BoardSelect:AddModel(board["model"])

		self.BoardSelect.Controls[#self.BoardSelect.Controls]:SetTooltip(board["name"] or "Unknown")

	end
end

--[[function PANEL:UpdatePoints( )

	self.PointsText:SetText( ( "Attribute Points: %d/%s" ):format( self.AttributePoints - self:GetUsedPoints(), self.AttributePoints ) )
	self.PointsText:SizeToContents()

end]]

function PANEL:AddAttribute(name, min, max)
	local panel = vgui.Create("DNumSlider", self)
	panel:SetText(name)
	panel:SetMin(min or 0)
	panel:SetMax(max or 16)
	panel:Dock(TOP)
	panel:SetDark(true)
	panel:SetDecimals(0)
	--panel.Attribute = name:lower()

	local cvarName = ("hoverboard_%s"):format(name:lower())
	panel:SetConVar(cvarName)

	local cvar = GetConVar(cvarName)
	if cvar then
		panel:SetDefaultValue(cvar:GetDefault())
	end

	panel.OnValueChanged = function(slider, val)
		val = math.Clamp(tonumber(val), slider:GetMin(), slider:GetMax())
		slider:SetValue(val)

		--[[local count = self:GetUsedPoints( slider )

		if ( count + val > self.AttributePoints ) then

			val = self.AttributePoints - count

			val = math.Clamp( tonumber( val ), 0, 16 )
			slider:SetValue( val )
			slider:ValueChanged( val )
			slider:InvalidateLayout()

		end

		self:UpdatePoints()]]
	end

	self.Attributes[name] = panel
end

