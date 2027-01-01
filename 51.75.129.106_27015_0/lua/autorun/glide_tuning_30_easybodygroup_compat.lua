-- oink.industries
-- lua source: lua/autorun/glide_tuning_30_easybodygroup_compat.lua

local MaxBodyGroups = 72

hook.Add( "Initialize", "GlideTuning_PatchEasyBodygroupTool", function()
    local stored = weapons.GetStored( "gmod_tool" )
    if not stored or not stored.Tool then return end

    local TOOL = stored.Tool[ "rb655_easy_bodygroup" ]
    if not TOOL then return end 

    TOOL.ClientConVar[ "gt_skin" ] = "0"
    for i = 0, MaxBodyGroups do
        TOOL.ClientConVar[ "gt_group" .. i ] = "1"
    end

    if CLIENT then
        for cvar, default in pairs( TOOL.ClientConVar ) do
            if not TOOL.ClientConVars[ cvar ] then
                TOOL.ClientConVars[ cvar ] = CreateClientConVar( TOOL.Mode .. "_" .. cvar, default, true, true, "Tool specific client setting (" .. TOOL.Mode .. ")" )
            end
        end
    else
        util.AddNetworkString( "GlideTuning_EasyBGReady" )

        net.Receive( "GlideTuning_EasyBGReady", function( len, ply )
            local tool = ply:GetTool( "rb655_easy_bodygroup" )
            if tool and net.ReadEntity() == tool:GetSelecetedEntity() then
                tool.GTReady = 1
            end
        end )
    end

    local originalLeftClick = TOOL.LeftClick
    TOOL.LeftClick = function( self, trace )
        if SERVER and trace.Entity ~= self:GetSelecetedEntity() then
            self.GTReady = 0
        end
        return originalLeftClick( self, trace )
    end

    local originalReload = TOOL.Reload
    TOOL.Reload = function( self )
        if SERVER then self.GTReady = 0 end
        return originalReload( self )
    end

    local originalThink = TOOL.Think
    TOOL.Think = function( self )
        originalThink( self )

        if CLIENT then return end

        local ent = self:GetSelecetedEntity()
        if not IsValid( ent ) then return end

        local target = GlideTuning.FindTuningProp( ent )
        if not IsValid( target ) then return end

        self.GTReady = self.GTReady or 0
        if self.GTReady == 0 then return end
        if self.GTReady > 0 and self.GTReady < 50 then
            self.GTReady = self.GTReady + 1
            return
        end

        if target:SkinCount() > 1 then
            local skin = self:GetClientNumber( "gt_skin" )
            if target:GetSkin() ~= skin then target:SetSkin( skin ) end
        end

        for i = 0, target:GetNumBodyGroups() - 1 do
            if target:GetBodygroupCount( i ) <= 1 then continue end
            local want = self:GetClientNumber( "gt_group" .. i )
            if target:GetBodygroup( i ) ~= want then
                target:SetBodygroup( i, want )
            end
        end
    end

    if SERVER then return end

    local originalBuildCPanel = TOOL.BuildCPanel
    TOOL.BuildCPanel = function( panel, ent )
        originalBuildCPanel( panel, ent )

        if not IsValid( ent ) then return end

        local target = GlideTuning.FindTuningProp( ent )
        if not IsValid( target ) then return end

        local hasAny = target:SkinCount() > 1

        if not hasAny then
            for k = 0, target:GetNumBodyGroups() - 1 do
                if target:GetBodygroupCount( k ) > 1 then
                    hasAny = true
                    break
                end
            end
        end

        if not hasAny then return end

        panel:AddControl( "Label", { Text = "#glide_tuning.additional_bodygroups" } )

        if target:SkinCount() > 1 then
            LocalPlayer():ConCommand( "rb655_easy_bodygroup_gt_skin " .. target:GetSkin() )
            panel:AddControl( "Slider", { Label = "#glide_tuning.tuning_skin", Max = target:SkinCount() - 1, Command = "rb655_easy_bodygroup_gt_skin" } )
        end

        for k = 0, target:GetNumBodyGroups() - 1 do
            if target:GetBodygroupCount( k ) <= 1 then continue end
            LocalPlayer():ConCommand( "rb655_easy_bodygroup_gt_group" .. k .. " " .. target:GetBodygroup( k ) )
            panel:AddControl( "Slider", { Label = string.NiceName( target:GetBodygroupName( k ) ), Max = target:GetBodygroupCount( k ) - 1, Command = "rb655_easy_bodygroup_gt_group" .. k } )
        end

        net.Start( "GlideTuning_EasyBGReady" )
            net.WriteEntity( ent )
        net.SendToServer()
    end
end )

