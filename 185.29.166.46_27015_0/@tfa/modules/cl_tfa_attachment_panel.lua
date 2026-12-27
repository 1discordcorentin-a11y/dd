-- oink.industries
-- lua source: @tfa/modules/cl_tfa_attachment_panel.lua
if SERVER then
AddCSLuaFile()
return
end

local dimensions, padding
local tooltip_mincount = 1

local PANEL = {}

PANEL.HasInitialized = false
PANEL.Wep = nil
PANEL.Att = nil
PANEL.x = -1
PANEL.y = -1
PANEL.AttachmentTable = {}
PANEL.AttachmentIcons = {}
PANEL.VAtt = 0

function PANEL:Init()
self.HasInitialized = false
self.Wep = nil
self.Att = nil
self.x = -1
self.y = -1
self.AttachmentTable = {}
self.AttachmentIcons = {}
self:SetMouseInputEnabled(true)
end

function PANEL:Initialize()
if not IsValid(self.Wep) then return false end

if not self.Att then return end

self.AttachmentTable = self.Wep.Attachments[ self.VAtt ]
self.VGUIAttachmentTable = self.Wep.VGUIAttachments[ self.VAtt ]

dimensions = math.Round(TFA.ScaleH(TFA.Attachments.IconSize))
padding = math.Round(TFA.ScaleH(TFA.Attachments.UIPadding))

local attCnt = #self.VGUIAttachmentTable.atts
local truewidth = dimensions * attCnt + padding * ( math.max(0,attCnt-1) + 2 )
local finalwidth = math.max( truewidth, dimensions * tooltip_mincount + padding * ( math.max(0,tooltip_mincount-1) + 2 ) )

self:SetSize( finalwidth, dimensions + padding * 2 )
self:DockPadding( 0, 0, 0, 0 )

local toppanel = self:Add("DPanel")




toppanel:SetWidth( finalwidth )
toppanel:SetHeight( self:GetTall() )
toppanel:DockPadding( padding,padding, padding, padding )
toppanel.Paint = function(myself,w,h)
if not IsValid(self.Wep) then return end
draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( TFA.Attachments.Colors["secondary"], ( self.Wep:GetInspectingProgress() or 0 ) * 128 ) )
end

self.FinalWidth = finalwidth
self.TopDockPanel = toppanel





















self.HasInitialized = true
return true
end

function PANEL:PopulateIcons()
dimensions = math.Round(TFA.ScaleH(TFA.Attachments.IconSize))
padding = math.Round(TFA.ScaleH(TFA.Attachments.UIPadding))

local i = 0

for k,v in ipairs( self.VGUIAttachmentTable.atts ) do
local p = self.TopDockPanel:Add("TFAAttachmentIcon")

p:SetWeapon( self.Wep )
p:SetGunAttachment( self.Att )
p:SetAttachment( v[1] )
p:SetID( v[2] )

p:SetName("Attachment Icon: " .. v[1])

p:SetSize(dimensions, dimensions)
p:SetPos(dimensions * i + padding * ( i + 1 ), padding)

i = i + 1



self.AttachmentIcons[k] = p
end

return self
end

function PANEL:InitializeTooltip()
local tooltip = vgui.Create("TFAAttachmentTip")
tooltip.Anchor = self
tooltip:SetWeapon(self.Wep)
tooltip:SetAttachment(self.Att)
tooltip:SetWidth(self.FinalWidth)
tooltip:SetPos(0, self.TopDockPanel:GetTall())
self.ToolTip = tooltip
tooltip.LastTouched = 0
tooltip.LastFrameAffectedImportant = 0

return tooltip
end

function PANEL:OnRemove()
if IsValid(self.ToolTip) then
self.ToolTip:Remove()
end
end

function PANEL:SetupTooltip(tooltip)
tooltip.Anchor = self
tooltip:SetWidth(math.max(self.FinalWidth, tooltip:GetWide()))
tooltip:SetPos(0, self.TopDockPanel:GetTall())
self.ToolTip = tooltip

return tooltip
end



























function PANEL:Think()
if not IsValid(self.ToolTip) then return end



local header
local texttable

for _,v in pairs( self.AttachmentIcons ) do
if v:IsHovered() then
header = TFA.Attachments.Atts[v.Attachment].Name
texttable = TFA.Attachments.Atts[v.Attachment].Description
break
end
end

if not header then
for _,v in pairs( self.AttachmentIcons ) do
if v:GetSelected() then
header = TFA.Attachments.Atts[v.Attachment].Name
texttable = {}
break
end
end
end

if header and header ~= "" or self.ToolTip.LastTouched < RealTime() then
if texttable and #texttable == 0 and self.ToolTip.LastFrameAffectedImportant > RealTime() then
return
end

self.ToolTip:SetHeader(header)
self.ToolTip:SetTextTable(texttable)
self.ToolTip:SetActive( texttable and #texttable > 0 )
self.ToolTip:SetContentPanel( self.ContentPanel )
self.ToolTip.LastTouched = RealTime() + 0.1

if texttable and #texttable ~= 0 then
self.ToolTip.LastFrameAffectedImportant = RealTime() + 0.1
end
end
end

function PANEL:SetContentPanel( p )
if IsValid(p) then
self.ContentPanel = p
else
self.ContentPanel = nil
end
end

function PANEL:SetWeapon( wepv )
if IsValid(wepv) then
self.Wep = wepv
end
end

function PANEL:SetAttachment( att )
if att ~= nil then
self.VAtt = att
end
end

function PANEL:SetCategory( att )
if att ~= nil then
self.Att = att
end
end

function PANEL:GetAnchoredH()
return true
end


function PANEL:Position()


end

function PANEL:Paint( w, h )
if not self.HasInitialized then return false end

if not IsValid(self.Wep)
or not IsValid(self.Wep:GetOwner())
or not self.Wep:GetOwner():IsPlayer()
or self.Wep:GetOwner():GetActiveWeapon() ~= self.Wep
or (self.Wep:GetInspectingProgress() or 0) < 0.01 then
if IsValid(self.ToolTip) then
self.ToolTip:Remove()
end

self:Remove()
end
end

vgui.Register( "TFAAttachmentPanel", PANEL, "Panel" )
