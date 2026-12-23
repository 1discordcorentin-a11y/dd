-- oink.industries
-- lua source: addons/guthscp-106/lua/guthscp/modules/guthscp106/shared.lua
local guthscp = _G.guthscp
local guthscp106 = guthscp.modules.guthscp106
local config = guthscp.configs.guthscp106

--  scps filter
guthscp106.filter = guthscp.players_filter:new( "guthscp106" )
if SERVER then
	guthscp106.filter:listen_disconnect()
	guthscp106.filter:listen_weapon_users( "guthscp_106" )  --  being SCP-106 just mean a player having the weapon 

	guthscp106.filter.event_added:add_listener( "guthscp106:setup", function( ply )
		-- Memorise les vitesses avant l'equipement pour un retrait sans respawn.
        if not ply.LD106BaseSpeeds then
            ply.LD106BaseSpeeds = {walk = ply:GetWalkSpeed(), run = ply:GetRunSpeed(), slow = ply:GetSlowWalkSpeed(), teamID = ply:Team()}
        end
        --  speeds
		ply:SetSlowWalkSpeed( config.walk_speed )
		ply:SetWalkSpeed( config.walk_speed )
		ply:SetRunSpeed( config.run_speed )

		--  collision
		ply:SetCustomCollisionCheck( true )

		--  sound
		guthscp.sound.play( ply, config.sound_idle, config.sound_hear_distance, true, config.sound_idle_volume )
	end )
	guthscp106.filter.event_removed:add_listener( "guthscp106:reset", function( ply )
		--  delete sinkholes
		if guthscp106.cancel_transition then guthscp106.cancel_transition(ply, true) end
		ply:SetNWBool("guthscp106:is_containing", false)
        ply.LD106ContainToken = nil
        ply.LD106Return = nil
        ply:SetNWBool("LD106InDimension", false)
        local speeds = ply.LD106BaseSpeeds
        ply.LD106BaseSpeeds = nil
        if speeds and ply:Team() == speeds.teamID then
            ply:SetSlowWalkSpeed(speeds.slow)
            ply:SetWalkSpeed(speeds.walk)
            ply:SetRunSpeed(speeds.run)
        end
		for _, slot in pairs( guthscp106.SINKHOLE_SLOTS ) do
			local sinkhole = guthscp106.get_sinkhole( ply, slot )
			if IsValid( sinkhole ) then
				sinkhole:QueueRemove()
			end
		end

		--  collision
		ply:SetCustomCollisionCheck( false )

		--  sound
		guthscp.sound.stop( ply, config.sound_idle )
	end )
end

-- Utilise la sequence murale du modele si disponible, sinon une marche lente (Player, Vector -> number?, number?).
hook.Add("CalcMainActivity", "LD106.WallAnimation", function(ply)
    if ply:GetNWFloat("LD106TrailCastUntil", 0) > CurTime() then return ACT_HL2MP_IDLE_CROUCH, -1 end
    if not ply:GetNWBool("LD106WallPhase", false) then return end
    if ply.LD106WallModel ~= ply:GetModel() then
        ply.LD106WallModel = ply:GetModel()
        ply.LD106WallSequence = -1
        for _, name in ipairs({"wall_spawn", "wallspawn", "teleportwall", "teleport_wall", "wallteleport", "wall_teleport"}) do
            local sequence = ply:LookupSequence(name)
            if sequence >= 0 then ply.LD106WallSequence = sequence break end
        end
    end
    if ply.LD106WallSequence >= 0 then return ACT_MP_JUMP, ply.LD106WallSequence end
    return ACT_HL2MP_WALK, -1
end)

-- Anime le pas meme lorsque le mouvement est pilote par le serveur (Player, Vector, number -> boolean?).
hook.Add("UpdateAnimation", "LD106.WallAnimation", function(ply)
    local castUntil = ply:GetNWFloat("LD106TrailCastUntil", 0)
    if castUntil > CurTime() then
        if ply.LD106TrailGesture ~= castUntil then
            ply.LD106TrailGesture = castUntil
            ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true)
        end
        return true
    end
    if not ply:GetNWBool("LD106WallPhase", false) then return end
    local duration = math.max(0.1, ply:GetNWFloat("LD106WallDuration", 3))
    local elapsed = CurTime() - ply:GetNWFloat("LD106WallStart", CurTime())
    local exitDuration = math.max(0.1, ply:GetNWFloat("LD106WallExitDuration", 5))
    local progress = elapsed < duration and elapsed / duration or (1 + (elapsed - duration) / exitDuration)
    if (ply.LD106WallSequence or -1) >= 0 then
        -- La sortie du NPC se joue a l'envers pour entrer, puis a l'endroit pour ressortir.
        ply:SetCycle(math.Clamp(progress < 1 and (1 - progress) or (progress - 1), 0, 1))
        ply:SetPlaybackRate(0)
    else
        ply:SetCycle(math.Clamp(progress % 1, 0, 1))
        ply:SetPlaybackRate(0.7)
    end
    return true
end)

--  functions
function guthscp106.get_scps_106()
	return guthscp106.filter:get_entities()
end

function guthscp106.is_scp_106( ply )
	if CLIENT and ply == nil then
		ply = LocalPlayer()
	end

	return guthscp106.filter:is_in( ply )
end

function guthscp106.is_valid_sinkhole_position( pos )
	--  check it's grounded
	if not guthscp.world.is_ground( pos ) then
		return false, "not_grounded"
	end

	--  check distance from others sinkholes
	local dist_sqr = config.sinkhole_placement_distance * config.sinkhole_placement_distance
	if dist_sqr > 0.0 then
		for i, sinkhole in ipairs( ents.FindByClass( "guthscp106_sinkhole" ) ) do
			if pos:DistToSqr( sinkhole:GetPos() ) <= dist_sqr then
				return false, "too_close"
			end
		end
	end

	return true
end

function guthscp106.is_sinking( ply )
	return ply:GetNWBool( "guthscp106:is_sinking", false )
end

function guthscp106.is_containing( ply )
	return ply:GetNWBool( "guthscp106:is_containing", false )
end

function guthscp106.get_sinkhole( ply, slot )
	return ply:GetNWEntity( "guthscp106:" .. slot, NULL )
end

function guthscp106.get_walking_sinkhole( ply )
	return ply:GetNWEntity( "guthscp106:sinkhole", nil )
end

function guthscp106.is_in_pocket_dimension( ent )
	if IsValid(ent) and ent:IsPlayer() and ent:GetNWBool("LD106InDimension", false) then return true end
	return guthscp106.pocket_dimension_zone:is_in( ent )
end

function guthscp106.is_in_containment_cell( ent )
	return guthscp106.containment_cell_zone:is_in( ent )
end

function guthscp106.play_corrosion_sound( ent )
	guthscp.sound.play( ent, config.sounds_corrosion, config.sound_hear_distance, false, config.sound_corrosion_volume )
end

--  pass-through entities
hook.Add( "ShouldCollide", "guthscp106:nocollide", function( scp106, target )
	if not scp106:IsPlayer() or not guthscp106.is_scp_106( scp106 ) then return end

	--  pass-through living entity
	if config.passthrough_living_entities and guthscp.world.is_living_entity( target ) then
		return false
	end

	if not config.passthrough_entity_classes[target:GetClass()] then return end  --  check not a traversable class
	if guthscp106.passthrough_filter:is_in( target ) then return end  --  check filter blacklist

	return false
end )

if SERVER then
	util.AddNetworkString( "guthscp106:ability" )

	net.Receive( "guthscp106:ability", function( len, ply )
		if not IsValid(ply) or not ply:Alive() then return end
        if (ply.LD106NetTime or 0) > CurTime() then return end
        ply.LD106NetTime = CurTime() + 0.2
        if len < guthscp106._ability_ubits or len > guthscp106._ability_ubits + 7 then return end
        local ability = net.ReadUInt( guthscp106._ability_ubits )
		guthscp106.use_ability( ply, ability )
	end )

	function guthscp106.use_sinkhole_ability( ply, slot )
		--	delete temporary sinkhole whenever we use another one
		local temp_sinkhole = guthscp106.get_sinkhole( ply, guthscp106.SINKHOLE_SLOTS.TEMP )
		if IsValid( temp_sinkhole ) then
			timer.Simple( config.sinkhole_anim_spawn_time, function()
				if not IsValid( temp_sinkhole ) then return end
				temp_sinkhole:QueueRemove()
			end )
		end

		--	sink to the sinkhole if inside the pocket dimension
		local last_sinkhole = guthscp106.get_sinkhole( ply, slot )
		if guthscp106.is_in_pocket_dimension( ply ) then
			if not IsValid( last_sinkhole ) then return end

			guthscp106.sink_to( ply, last_sinkhole:GetPos(), false, true )
			return
		end

		local sinkhole_pos = ply:GetPos()
		local can_place, reason = guthscp106.is_valid_sinkhole_position( sinkhole_pos )
		if not can_place then
			guthscp.player_message( ply, config["translation_sinkhole_" .. reason] )
			return
		end

		--  delete previous sinkhole
		if IsValid( last_sinkhole ) then
			last_sinkhole:QueueRemove()
		end

		--  create new sinkhole
		local created = guthscp106.create_sinkhole(sinkhole_pos, ply)
		if IsValid(created) then guthscp106.set_sinkhole(ply, created, slot) end
	end

	local abilities = {
		[guthscp106.ABILITIES.SINKHOLE_A] = function( ply )
			guthscp106.use_sinkhole_ability( ply, guthscp106.SINKHOLE_SLOTS.A )
		end,
		[guthscp106.ABILITIES.SINKHOLE_B] = function( ply )
			guthscp106.use_sinkhole_ability( ply, guthscp106.SINKHOLE_SLOTS.B )
		end,
		[guthscp106.ABILITIES.ENTER_DIMENSION] = function( ply )
			-- Le retour est memorise sur le joueur, sans dependance a une entite portail.
			if guthscp106.is_in_pocket_dimension( ply ) then
				guthscp106.return_from_dimension(ply)
				return
			end
			guthscp106.sink_to_dimension(ply)
		end,
	}

	function guthscp106.use_ability(ply, ability)
        if not IsValid(ply) or not ply:Alive() or not guthscp106.is_scp_106(ply) then return end
        if ply:GetNWFloat("LD106TrailCastUntil", 0) > CurTime() then return end
        local weapon = ply:GetActiveWeapon()
        if not IsValid(weapon) or weapon:GetClass() ~= "guthscp_106" then return end
        if guthscp106.is_sinking(ply) or ply.LD106Preparing then return end
        if (ply.LD106AbilityTime or 0) > CurTime() then return end
		if guthscp106.is_containing( ply ) then return end  --  avoid containing SCPs (in femur breaker event)
		if config.auto_disable_abilities and guthscp106.is_in_containment_cell( ply ) then return end  --  forbid abilities inside cell

		if not abilities[ability] then return end
		ply.LD106AbilityTime = CurTime() + 0.75
		abilities[ability]( ply )
	end
else
	function guthscp106.use_ability( ability )
		net.Start( "guthscp106:ability" )
			net.WriteUInt( ability, guthscp106._ability_ubits )
		net.SendToServer()
	end
end

