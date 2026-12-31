-- oink.industries
-- lua source: lua/autorun/client/glide_tuning_cl_sync.lua
local tracked = {}
local singlePlayer = game.SinglePlayer()

local function Track( prop )
    if not IsValid( prop ) or prop:GetClass() ~= "prop_dynamic" then return end
    if not prop:GetNWBool( "GlideTuning_Attached", false ) then return end

    local veh = prop:GetParent()
    if not IsValid( veh ) or not veh.IsGlideVehicle then return end
    veh.TuningProp = prop
    tracked[prop] = veh
    prop:SetNoDraw( true )
end

-- The broadcast is only a fast path. Parent and network state can arrive later.
net.Receive( "GlideTuning_PropAttached", function()
    local veh = net.ReadEntity()
    local prop = net.ReadEntity()
    if singlePlayer and IsValid( veh ) and IsValid( prop ) then
        veh.TuningProp = prop
        tracked[prop] = veh
        prop:SetNoDraw( true )
        return
    end
    Track( prop )
end )

hook.Add( "NotifyShouldTransmit", "GlideTuning_Resume", function( ent, transmit )
    if not singlePlayer and transmit then Track( ent ) end
end )

-- Recover late joins, missed broadcasts and out-of-order entity creation.
timer.Create( "GlideTuning_Reconcile", 1, 0, function()
    if singlePlayer then return end
    for _, prop in ipairs( ents.FindByClass( "prop_dynamic" ) ) do
        if not tracked[prop] then Track( prop ) end
    end
end )

local function Untrack( prop, veh )
    tracked[prop] = nil
    if IsValid( veh ) and veh.TuningProp == prop then veh.TuningProp = nil end
    if IsValid( prop ) then prop:SetNoDraw( false ) end
end

hook.Add( "EntityRemoved", "GlideTuning_CleanupSync", function( ent )
    if tracked[ent] then Untrack( ent, tracked[ent] ) end
end )

hook.Add( "Think", "GlideTuning_SyncVisuals", function()
    for prop, veh in pairs( tracked ) do
        if not IsValid( prop ) or not IsValid( veh ) or ( not singlePlayer and prop:GetParent() ~= veh ) then
            Untrack( prop, veh )
        elseif not singlePlayer and not prop:GetNoDraw() then
            prop:SetNoDraw( true )
        end
    end
end )

hook.Add( "PostDrawOpaqueRenderables", "GlideTuning_DrawAttachedProps", function( depth, skybox )
    if depth or skybox then return end

    for prop, veh in pairs( tracked ) do
        -- SetNoDraw suppresses normal rendering. Draw the merged model explicitly.
        if IsValid( veh ) and IsValid( prop ) and ( singlePlayer or not veh:IsDormant() ) then
            prop:SetupBones()
            local color = veh:GetColor()
            render.SetColorModulation( color.r / 255, color.g / 255, color.b / 255 )
            render.SetBlend( color.a / 255 )
            prop:DrawModel()
            -- Manual draws need the additive projected-light pass as well.
            if render.RenderFlashlights then
                render.RenderFlashlights( function()
                    prop:DrawModel()
                end )
            end
            render.SetBlend( 1 )
            render.SetColorModulation( 1, 1, 1 )
        end
    end
end )


