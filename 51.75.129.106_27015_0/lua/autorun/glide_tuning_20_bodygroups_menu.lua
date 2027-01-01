-- oink.industries
-- lua source: lua/autorun/glide_tuning_20_bodygroups_menu.lua

AddCSLuaFile()

properties.Add( "glide_tuning_bodygroups", {

    MenuLabel = "#glide_tuning.additional_bodygroups",
    Order = 601,
    MenuIcon = "icon16/link_add.png",

    Filter = function( self, ent, ply )
        if not IsValid( ent ) then return false end

        local target = GlideTuning.FindTuningProp( ent )
        if not IsValid( target ) then return false end
        if not gamemode.Call( "CanProperty", ply, "glide_tuning_bodygroups", ent ) then return false end

        local options = target:GetBodyGroups()
        if not options then return false end

        for _, v in pairs( options ) do
            if v.num > 1 then return true end
        end

        return false
    end,

    MenuOpen = function( self, option, ent, tr )
        local target = GlideTuning.FindTuningProp( ent )
        if not IsValid( target ) then return end

        local options = target:GetBodyGroups()
        local submenu = option:AddSubMenu()

        for _, v in pairs( options ) do
            if v.num <= 1 then continue end

            if v.num == 2 then
                local current = target:GetBodygroup( v.id )
                local opt = submenu:AddOption( string.NiceName( v.name ) )

                opt:SetChecked( current == 1 )
                opt:SetIsCheckable( true )
                opt.OnChecked = function( s, checked )
                    self:SetBodyGroup( ent, v.id, checked and 1 or 0 )
                end
            else
                local groups = submenu:AddSubMenu( string.NiceName( v.name ) )

                for i = 1, v.num do
                    local modelname = "Model #" .. i

                    if v.submodels and v.submodels[i - 1] ~= "" then
                        modelname = v.submodels[i - 1]
                    end

                    modelname = string.Trim( modelname, "." )
                    modelname = string.Trim( modelname, "/" )
                    modelname = string.Trim( modelname, "\\" )
                    modelname = string.StripExtension( modelname )
                    modelname = string.GetFileFromFilename( modelname )

                    local opt = groups:AddOption( string.NiceName( modelname ) )

                    opt:SetRadio( true )
                    opt:SetChecked( target:GetBodygroup( v.id ) == i - 1 )
                    opt:SetIsCheckable( true )
                    opt.OnChecked = function( s, checked )
                        if checked then self:SetBodyGroup( ent, v.id, i - 1 ) end
                    end
                end
            end
        end
    end,

    Action = function( self, ent )

    end,

    SetBodyGroup = function( self, ent, body, id )
        self:MsgStart()
            net.WriteEntity( ent )
            net.WriteUInt( body, 8 )
            net.WriteUInt( id, 8 )
        self:MsgEnd()
    end,

    Receive = function( self, length, ply )
        local ent = net.ReadEntity()
        local body = net.ReadUInt( 8 )
        local id = net.ReadUInt( 8 )

        if not properties.CanBeTargeted( ent, ply ) then return end
        if not self:Filter( ent, ply ) then return end

        local target = GlideTuning.FindTuningProp( ent )
        if not IsValid( target ) then return end

        target:SetBodygroup( body, id )
    end
} )

