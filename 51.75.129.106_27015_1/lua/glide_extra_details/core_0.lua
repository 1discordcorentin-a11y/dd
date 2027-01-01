-- oink.industries
-- lua source: lua/glide_extra_details/core.lua
Glide.ExtraDetails = Glide.ExtraDetails or {}

local ED = Glide.ExtraDetails

-- server cvars, changed from the menu through a net message so it works on dedicated servers too
ED.settable = ED.settable or {}

function ED.ServerConVar( name, default, help, min, max, notify )
    local flags = FCVAR_ARCHIVE + FCVAR_REPLICATED

    if notify then
        flags = flags + FCVAR_NOTIFY
    end

    ED.settable[name] = true

    return CreateConVar( name, default, flags, help, min, max )
end

local NET_SET = "glide_extra_details.set_cvar"

if SERVER then
    util.AddNetworkString( NET_SET )

    net.Receive( NET_SET, function( _, ply )
        if not IsValid( ply ) or not ply:IsSuperAdmin() then return end

        local name = net.ReadString()
        local value = net.ReadString()

        if not ED.settable[name] then return end

        local cvar = GetConVar( name )

        if cvar then
            cvar:SetString( value:sub( 1, 32 ) )
        end
    end )
end

if CLIENT then
    function ED.SetServerConVar( name, value )
        -- sliders fire constantly, only send the last value
        timer.Create( "GlideExtraDetails.Set." .. name, 0.25, 1, function()
            net.Start( NET_SET )
            net.WriteString( name )
            net.WriteString( tostring( value ) )
            net.SendToServer()
        end )
    end

    function ED.IsAdmin()
        local ply = LocalPlayer()
        return IsValid( ply ) and ply:IsSuperAdmin()
    end

    function ED.Toggle( config, panel, label, cvar )
        return config.CreateToggle( panel, label, cvar:GetBool(), function( value )
            ED.SetServerConVar( cvar:GetName(), value and "1" or "0" )
        end )
    end

    function ED.Slider( config, panel, label, cvar, min, max, decimals )
        local slider = config.CreateSlider( panel, label, cvar:GetFloat(), min, max, decimals or 0, function( value )
            ED.SetServerConVar( cvar:GetName(), value )
        end )

        return slider
    end

    function ED.AdminOnly( panel )
        if ED.IsAdmin() then return true end

        local label = StyledTheme.CreateFormLabel( panel, Glide.GetLanguageText( "extra_details.admin_only" ) )
        label:SetContentAlignment( 5 )

        return false
    end
end

function ED.IsGlideVehicle( ent )
    return IsValid( ent ) and ent.IsGlideVehicle == true
end

-- the vehicle itself or one of its parts
function ED.VehicleOf( ent )
    for _ = 1, 3 do
        if not IsValid( ent ) then return end
        if ent.IsGlideVehicle then return ent end

        ent = ent:GetParent()
    end
end

function ED.IsCar( ent )
    return ED.IsGlideVehicle( ent ) and ent.VehicleType == Glide.VEHICLE_TYPE.CAR
end

function ED.IsEmpty( vehicle )
    if vehicle.GetAllPlayers then
        return #vehicle:GetAllPlayers() == 0
    end

    return not IsValid( vehicle:GetDriver() )
end

-- partial repairs go through Glide.PartialRepair, full ones through vehicle:Repair()
ED.repairCallbacks = ED.repairCallbacks or {}

function ED.OnRepair( id, fn )
    ED.repairCallbacks[id] = fn
end

function ED.RunRepair( vehicle, full, points )
    for _, fn in pairs( ED.repairCallbacks ) do
        fn( vehicle, full, points )
    end
end

if SERVER then
    local function WrapPartialRepair()
        if not isfunction( Glide.PartialRepair ) or Glide.PartialRepair == ED.wrappedPartialRepair then return end

        local original = ED.originalPartialRepair or Glide.PartialRepair
        ED.originalPartialRepair = original

        ED.wrappedPartialRepair = function( vehicle, ... )
            local valid = ED.IsGlideVehicle( vehicle )
            local beforeChassis = valid and vehicle.GetChassisHealth and vehicle:GetChassisHealth()
            local beforeEngine = valid and vehicle.GetEngineHealth and vehicle:GetEngineHealth()

            local wasHealthIncreased, hasFinished = original( vehicle, ... )

            if valid and wasHealthIncreased and isnumber( beforeChassis ) and isnumber( beforeEngine ) then
                local chassis = math.max( vehicle:GetChassisHealth() - beforeChassis, 0 )
                local engine = math.max( vehicle:GetEngineHealth() - beforeEngine, 0 )
                local points = chassis + engine * ( vehicle.MaxChassisHealth or 1000 )

                if points > 0 then
                    ED.RunRepair( vehicle, false, points )
                end
            end

            return wasHealthIncreased, hasFinished
        end

        Glide.PartialRepair = ED.wrappedPartialRepair
    end

    WrapPartialRepair()
    hook.Add( "InitPostEntity", "GlideExtraDetails.WrapPartialRepair", WrapPartialRepair )

    local function WrapRepair( ent )
        if not ED.IsGlideVehicle( ent ) or ent.GlideEDRepairWrapped then return end
        if not isfunction( ent.Repair ) then return end

        ent.GlideEDRepairWrapped = true

        local original = ent.Repair

        ent.Repair = function( self, ... )
            local a, b, c = original( self, ... )
            ED.RunRepair( self, true )
            return a, b, c
        end
    end

    hook.Add( "OnEntityCreated", "GlideExtraDetails.WrapRepair", function( ent )
        timer.Simple( 0, function() WrapRepair( ent ) end )
    end )

    for _, ent in ipairs( ents.GetAll() ) do
        WrapRepair( ent )
    end

    -- broken glass, lights etc. survive dupes and saves
    ED.dupeHandlers = ED.dupeHandlers or {}

    function ED.OnDupe( id, store, restore )
        ED.dupeHandlers[id] = { store = store, restore = restore }
    end

    function ED.StoreDupe( vehicle )
        local data = {}

        for id, h in pairs( ED.dupeHandlers ) do
            data[id] = h.store( vehicle )
        end

        duplicator.StoreEntityModifier( vehicle, "glide_extra_details", data )
    end

    duplicator.RegisterEntityModifier( "glide_extra_details", function( _, ent, data )
        if not istable( data ) then return end

        timer.Simple( 0.1, function()
            if not IsValid( ent ) then return end

            for id, h in pairs( ED.dupeHandlers ) do
                if data[id] ~= nil then h.restore( ent, data[id] ) end
            end
        end )
    end )
end

function ED.RandomFile( base, count, ext )
    return base .. math.random( 1, count ) .. ( ext or ".wav" )
end

