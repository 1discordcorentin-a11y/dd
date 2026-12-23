-- oink.industries
-- lua source: addons/winemaking_system/lua/autorun/sh_winemaking_system.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

--[[

    loadRealm funcs
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

]]--

local function loadSH( sPath )
    if SERVER then
        AddCSLuaFile( "winemaking_system/" .. sPath )
        include( "winemaking_system/" .. sPath )
    end
    if CLIENT then
        include( "winemaking_system/" .. sPath )
    end
end

local function loadSV( sPath )
    if SERVER then
        include( "winemaking_system/" .. sPath )
    end
end

local function loadCL( sPath )
    if SERVER then
        AddCSLuaFile( "winemaking_system/" .. sPath )
    end
    if CLIENT then
        include( "winemaking_system/" .. sPath )
    end
end

--[[

    OnGamemodeLoaded

]]--

hook.Add( "OnGamemodeLoaded", "Winemaking_OnGamemodeLoaded", function()
    if not TLib then
        if SERVER then
            MsgC( Color( 0, 255, 0 ), "[TLib] ", color_white, "Winemaking System ", Color( 255, 0, 0 ), "[Not loaded]\n" )
            MsgC( Color( 255, 0, 0 ), "TLib not found on this server!\nPlease install TLib and restart your server.\n" )
        end

        hook.Remove( "OnGamemodeLoaded", "Winemaking_OnGamemodeLoaded" )
        return
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

    local bSV = SERVER
    if bSV then MsgC( Color( 0, 255, 0 ), "[Winemaking System] ", color_white, "Initialization...\n" ) end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

    loadSH( "shared/init.lua" )
    loadSH( "sh_config.lua" )
    loadSH( "sh_types.lua" )

    if bSV then MsgC( Color( 0, 255, 0 ), "[Winemaking System] ", color_white, "Formatting config...\n" ) end
    loadSH( "shared/vars.lua" )

    loadSH( "shared/i18n/" .. ( Winemaking.Cfg.Language or "en" ) .. ".lua" )    
    if bSV then MsgC( Color( 0, 255, 0 ), "[Winemaking System] ", color_white, "Language set to \"" .. Winemaking.Cfg.Language .. "\"\n" ) end

    loadSV( "sv_config.lua" )

    loadSH( "shared/util.lua" )
    loadSH( "shared/functions.lua" )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914714

    loadSV( "server/init.lua" )
    loadSV( "server/util.lua" )
    loadSV( "server/functions.lua" )
    loadSV( "server/hooks.lua" )

    loadCL( "client/init.lua" )
    loadCL( "client/functions.lua" )
    loadCL( "client/hooks.lua" )
    loadCL( "client/libraries/derma.lua" )

    loadCL( "client/vgui/bucket.lua" )
    loadCL( "client/vgui/editor.lua" )
    loadCL( "client/vgui/inspector.lua" )
    loadCL( "client/vgui/leaderboard.lua" )
    loadCL( "client/vgui/crate.lua" )
    loadCL( "client/vgui/receiver.lua" )
    loadCL( "client/vgui/shop.lua" )    

    if bSV then
        MsgC( Color( 0, 255, 0 ), "[Winemaking System] ", color_white, "Successfully loaded!\n\n" )
    end

    loadSH, loadSV, loadCL = nil, nil, nil
    hook.Remove( "OnGamemodeLoaded", "Winemaking_OnGamemodeLoaded" )
end )

