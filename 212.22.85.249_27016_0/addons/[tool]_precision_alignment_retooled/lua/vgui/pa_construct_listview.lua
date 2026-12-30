-- oink.industries
-- lua source: addons/[tool]_precision_alignment_retooled/lua/vgui/pa_construct_listview.lua
local CONSTRUCT_LISTVIEW = {}
function CONSTRUCT_LISTVIEW:Init()
	self:SetSize(110, 169)
end

function CONSTRUCT_LISTVIEW:Text( title, construct )
	self.construct_type = construct
	self:AddColumn( "" .. title)
	for i = 1, 9 do
		local line = self:AddLine(PrecisionAlign.GetConstructName(construct) .. " " .. tostring(i))
		line.indicator = vgui.Create( "PA_Indicator", line )
	end

	-- Format header
	local Header = self.Columns[1].Header
	Header:SetFont("DermaDefaultBold")
	Header:SetContentAlignment( 5 )
end

function CONSTRUCT_LISTVIEW:SetIndicators()
	for i = 1, 9 do
		local line = self:GetLine(i)
		line.indicator = vgui.Create( "PA_Indicator", line )
	end
end

function CONSTRUCT_LISTVIEW:SetIndicatorOffset( offset )
	for i = 1, 9 do
		local indicator = self:GetLine(i).indicator
		indicator.offset = offset
	end
end

vgui.Register("PA_Construct_ListView", CONSTRUCT_LISTVIEW, "DListView")
