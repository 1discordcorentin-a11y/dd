-- oink.industries
-- lua source: addons/[ui]_hl2hud_42e865b/lua/autorun/hl2hud/vgui/dlistline.lua

if SERVER then return end

local PANEL = {}

Derma_Hook( PANEL, 'Paint', 'Paint', 'ListViewLine' )

--[[------------------------------------------------------------------
  Draw a plain background.
]]--------------------------------------------------------------------
--[[function PANEL:Paint()
  local skin = self:GetSkin()
  if self.m_bAlt then
    skin.tex.Input.ListBox.EvenLine(0, 0, self:GetWide(), self:GetTall())
  else
    skin.tex.Input.ListBox.OddLine(0, 0, self:GetWide(), self:GetTall())
  end
end]]

vgui.Register('HL2HUD_PanelList_Line', PANEL, 'DPanel')

