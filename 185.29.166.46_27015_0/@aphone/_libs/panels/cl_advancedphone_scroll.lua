-- oink.industries
-- lua source: @aphone/_libs/panels/cl_advancedphone_scroll.lua

local SCROLL = FindMetaTable("Panel")

local gripClr = Color(255, 255, 255, 255)

function SCROLL:aphone_PaintScroll()
if self:GetName() != "DScrollPanel" then return end

local vbar = self:GetVBar()
vbar:SetWide(4)

function vbar:Paint() end
function vbar.btnUp:Paint() end
function vbar.btnDown:Paint() end

local s = self.OnMouseWheeled

function self:OnMouseWheeled(delta)

local return_val = s(self, delta)

if return_val then
vbar.btnGrip.aphone_BarCD = CurTime()
end

return return_val
end

function vbar.btnGrip:Paint(w, h)
local a = CurTime() - (self.aphone_BarCD or 0) - 1
if a > 0.5 then return end

gripClr.a = a < 0 and 255 or (1 - a * 2) * 255
draw.RoundedBox(w / 2, 0, 0, w, h, gripClr)
end
self:aphone_RemoveCursor()
end

