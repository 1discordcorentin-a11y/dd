-- oink.industries
-- lua source: lua/scp_513/modules/utils/cl_utils.lua
-- SCP-513, A representation of a paranormal object on a fictional series on the game Garry's Mod.
-- Copyright (C) 2025 MrMarrant.

-- This program is free software: you can redistribute it and/or modify
-- it under the terms of the GNU General Public License as published by
-- the Free Software Foundation, either version 3 of the License, or
-- (at your option) any later version.

-- This program is distributed in the hope that it will be useful,
-- but WITHOUT ANY WARRANTY; without even the implied warranty of
-- MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
-- GNU General Public License for more details.

-- You should have received a copy of the GNU General Public License
-- along with this program.  If not, see <https://www.gnu.org/licenses/>.

function scp_513.SetConvarInt(name, value, ply)
    if (ply:IsSuperAdmin() or game.SinglePlayer()) then --? Just for avoid to spam net message, we check server side to.
        net.Start(SCP_513_CONFIG.SetConvarInt)
            net.WriteString(name)
            net.WriteUInt(value, 14)
        net.SendToServer()
    end
end

hook.Add("PopulateToolMenu", "PopulateToolMenu.SCP513_MenuConfig", function()
    spawnmenu.AddToolMenuOption("Utilities", "SCP-513", "SCP513_MenuConfig", "Settings", "", "", function(panel)
        local ply = LocalPlayer()

        local SCP513_RadiusEffectBell = vgui.Create("DNumSlider")
        SCP513_RadiusEffectBell:SetPos( 5, 5 )
        SCP513_RadiusEffectBell:SetSize( 100, 20 )
        SCP513_RadiusEffectBell:SetMinMax( 0, 9999 )
        SCP513_RadiusEffectBell:SetDecimals( 0 )
        SCP513_RadiusEffectBell:SetValue( SCP_513_CONFIG.ClientRadiusEffectBell )
        SCP513_RadiusEffectBell.OnValueChanged = function(NumSlider, val)
            scp_513.SetConvarInt("RadiusEffectBell", val, ply)
        end

        local SCP513_IntervalPhase1 = vgui.Create("DNumSlider")
        SCP513_IntervalPhase1:SetPos( 5, 5 )
        SCP513_IntervalPhase1:SetSize( 100, 20 )
        SCP513_IntervalPhase1:SetMinMax( 10, 9999 )
        SCP513_IntervalPhase1:SetDecimals( 0 )
        SCP513_IntervalPhase1:SetValue( SCP_513_CONFIG.ClientIntervalPhase1 )
        SCP513_IntervalPhase1.OnValueChanged = function(NumSlider, val)
            scp_513.SetConvarInt("IntervalPhase1", val, ply)
        end

        local SCP513_IntervalPhase2 = vgui.Create("DNumSlider")
        SCP513_IntervalPhase2:SetPos( 5, 5 )
        SCP513_IntervalPhase2:SetSize( 100, 20 )
        SCP513_IntervalPhase2:SetMinMax( 10, 9999 )
        SCP513_IntervalPhase2:SetDecimals( 0 )
        SCP513_IntervalPhase2:SetValue( SCP_513_CONFIG.ClientIntervalPhase2 )
        SCP513_IntervalPhase2.OnValueChanged = function(NumSlider, val)
            scp_513.SetConvarInt("IntervalPhase2", val, ply)
        end

        local SCP513_IntervalPhase3 = vgui.Create("DNumSlider")
        SCP513_IntervalPhase3:SetPos( 5, 5 )
        SCP513_IntervalPhase3:SetSize( 100, 20 )
        SCP513_IntervalPhase3:SetMinMax( 10, 9999 )
        SCP513_IntervalPhase3:SetDecimals( 0 )
        SCP513_IntervalPhase3:SetValue( SCP_513_CONFIG.ClientIntervalPhase3 )
        SCP513_IntervalPhase3.OnValueChanged = function(NumSlider, val)
            scp_513.SetConvarInt("IntervalPhase3", val, ply)
        end

        panel:Clear()
        panel:ControlHelp(scp_513.GetTranslation("warningsettings"))
        panel:Help( scp_513.GetTranslation("radius_bell") )
        panel:AddItem(SCP513_RadiusEffectBell)
        panel:Help( scp_513.GetTranslation("interval_phase_1") )
        panel:AddItem(SCP513_IntervalPhase1)
        panel:Help( scp_513.GetTranslation("interval_phase_2") )
        panel:AddItem(SCP513_IntervalPhase2)
        panel:Help( scp_513.GetTranslation("interval_phase_3") )
        panel:AddItem(SCP513_IntervalPhase3)
    end)
end)
