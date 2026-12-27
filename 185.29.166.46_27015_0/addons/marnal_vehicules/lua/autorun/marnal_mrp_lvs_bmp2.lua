-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_lvs_bmp2.lua
AddCSLuaFile()

local function Add( name, files, level, pitch, volume, channel )
	sound.Add( {
		name = name,
		channel = channel or CHAN_STATIC,
		volume = volume or 1,
		level = level,
		pitch = pitch or { 98, 102 },
		sound = files,
	} )
end

local function List( fmt, n, first )
	local t = {}

	for i = first or 1, n do
		t[ #t + 1 ] = string.format( fmt, i )
	end

	return t
end

local function AddSlots( name, files, level, base, count )
	for i = 1, count or 4 do
		Add( name.."."..i, files, level, nil, nil, CHAN_USER_BASE + base + i )
	end
end

local W = "lvs_bmp2/weapons/"

AddSlots( "BMP2.2A42.Shot", List( "^"..W.."2a42_shot%d.wav", 8 ), 125, 10, 6 )
AddSlots( "BMP2.2A42.First", List( "^"..W.."2a42_first%d.wav", 3 ), 125, 10, 6 )
Add( "BMP2.2A42.Last", List( "^"..W.."2a42_last%d.wav", 3 ), 125 )
AddSlots( "BMP2.2A42.Shot.Int", List( W.."2a42_shot_int%d.wav", 8 ), 75, 10, 6 )
AddSlots( "BMP2.2A42.First.Int", List( W.."2a42_first_int%d.wav", 3 ), 75, 10, 6 )
Add( "BMP2.2A42.Last.Int", List( W.."2a42_last_int%d.wav", 3 ), 75 )

AddSlots( "BMP2.PKT.Shot", List( "^"..W.."pkt_shot%d.wav", 12 ), 110, 20, 5 )
AddSlots( "BMP2.PKT.First", List( "^"..W.."pkt_first%d.wav", 3 ), 110, 20, 5 )
Add( "BMP2.PKT.Last", List( "^"..W.."pkt_last%d.wav", 3 ), 110 )
AddSlots( "BMP2.PKT.Shot.Int", List( W.."pkt_shot_int%d.wav", 12 ), 75, 20, 5 )
AddSlots( "BMP2.PKT.First.Int", List( W.."pkt_first_int%d.wav", 3 ), 75, 20, 5 )
Add( "BMP2.PKT.Last.Int", List( W.."pkt_last_int%d.wav", 3 ), 75 )

Add( "BMP2.ATGM.Launch", List( "^"..W.."atgm_launch%d.wav", 4 ), 130, { 97, 103 } )
Add( "BMP2.ATGM.Launch.Int", List( W.."atgm_launch_int%d.wav", 4 ), 80, { 97, 103 } )
Add( "BMP2.ATGM.Incoming", List( W.."atgm_incoming%d.wav", 6 ), 90 )
Add( "BMP2.ATGM.ReloadStart", List( W.."atgm_reload_start%d.wav", 3 ), 75 )
Add( "BMP2.ATGM.ReloadEnd", List( W.."atgm_reload_end%d.wav", 3 ), 75 )
Add( "BMP2.ATGM.Unlock", List( W.."atgm_unlock%d.wav", 3 ), 70, { 96, 104 } )
Add( "BMP2.ATGM.Slide", List( W.."atgm_slide%d.wav", 3 ), 68, { 95, 105 } )
Add( "BMP2.ATGM.Lock", List( W.."atgm_lock%d.wav", 3 ), 72, { 96, 104 } )
Add( "BMP2.ATGM.Handle", List( W.."atgm_handle%d.wav", 3 ), 66, { 94, 106 } )

Add( "BMP2.2A42.Reload", List( W.."2a42_reload%d.wav", 3 ), 75 )
Add( "BMP2.PKT.Reload", { W.."pkt_reload.wav" }, 75 )
Add( "BMP2.Casing", List( W.."casing%d.wav", 4 ), 70, { 90, 110 }, 0.6 )
Add( "BMP2.Smoke", List( W.."smoke%d.wav", 4 ), 100, { 96, 104 } )
Add( "BMP2.SmokeBurst", List( W.."smoke_burst%d.wav", 4 ), 90, { 95, 105 } )
Add( "BMP2.Overheat", { "lvs_bmp2/fx/overheat.wav" }, 75 )
Add( "BMP2.EjectFlap", List( W.."eject_flap%d.wav", 6 ), 62, { 96, 108 }, 0.7 )

local E = "lvs_bmp2/engine/"

Add( "BMP2.Engine.Start", { E.."start.wav" }, 88, 100 )
Add( "BMP2.Engine.Start.Int", { E.."start_int.wav" }, 75, 100 )
Add( "BMP2.Engine.Stop", { E.."stop.wav" }, 88, 100 )
Add( "BMP2.Engine.Stop.Int", { E.."stop_int.wav" }, 75, 100 )
Add( "BMP2.Engine.Blip", List( E.."blip%d.wav", 8 ), 85 )
Add( "BMP2.Engine.Blip.Int", List( E.."blip%d_int.wav", 8 ), 72 )
Add( "BMP2.Engine.Release", List( E.."release%d.wav", 4 ), 85 )
Add( "BMP2.Engine.Release.Int", List( E.."release%d_int.wav", 4 ), 72 )
Add( "BMP2.Engine.Revv", List( E.."revv%d.wav", 4 ), 88 )
Add( "BMP2.Engine.Revv.Int", List( E.."revv%d_int.wav", 4 ), 72 )
Add( "BMP2.Engine.Cool", List( E.."cool%d.wav", 8 ), 62, { 95, 105 }, 0.5 )

local F = "lvs_bmp2/fx/"

Add( "BMP2.Lever", List( F.."lever%d.wav", 4 ), 65 )
Add( "BMP2.Gears", List( F.."gears%d.wav", 5 ), 72 )
Add( "BMP2.CookOff", List( F.."crack%d.wav", 12 ), 110, { 92, 108 }, 0.8 )
Add( "BMP2.Crackers", List( F.."crackers_close%d.wav", 3 ), 95 )
Add( "BMP2.Destroyed", List( F.."destroyed%d.wav", 3 ), 140, { 95, 102 } )

local T = "lvs_bmp2/tracks/"
local S = "lvs_bmp2/suspension/"

Add( "BMP2.Track.Break", List( T.."break%d.wav", 3 ), 95, { 95, 103 } )
Add( "BMP2.Track.Rattle", List( T.."rattle%d.wav", 9 ), 78, { 94, 106 }, 0.7 )
Add( "BMP2.Susp.Soft", List( S.."hit_soft%d.wav", 4 ), 76, { 94, 106 } )
Add( "BMP2.Susp.Hard", List( S.."hit_hard%d.wav", 4 ), 82, { 94, 106 } )
Add( "BMP2.Susp.SkewSoft", List( S.."skew_soft%d.wav", 8 ), 74, { 94, 106 }, 0.8 )
Add( "BMP2.Susp.SkewHard", List( S.."skew_hard%d.wav", 8 ), 80, { 94, 106 } )
Add( "BMP2.Brake", { S.."brake.wav" }, 78, { 92, 104 }, 0.7 )

local R = "lvs_bmp2/turret/"

Add( "BMP2.Turret.Klank", List( R.."klank%d.wav", 11 ), 72, { 94, 106 }, 0.8 )
Add( "BMP2.Turret.Start", List( R.."trav_start%d.wav", 3 ), 66, { 96, 104 }, 0.6 )
Add( "BMP2.Turret.Stop", { R.."trav_stop1.wav" }, 66, { 95, 105 }, 0.6 )
Add( "BMP2.Turret.Broken", List( R.."broken%d.wav", 8 ), 75 )
Add( "BMP2.Turret.Fall", List( R.."fall%d.wav", 4 ), 100 )
Add( "BMP2.Stab.Start", List( R.."stab_start%d.wav", 4 ), 62 )
Add( "BMP2.Stab.Stop", List( R.."stab_stop%d.wav", 4 ), 62 )

local H = "lvs_bmp2/hatch/"

Add( "BMP2.Hatch.Open", List( H.."open_clang%d.wav", 4 ), 72, { 94, 104 } )
Add( "BMP2.Hatch.Close", List( H.."close_clang%d.wav", 4 ), 74, { 94, 104 } )
Add( "BMP2.Door.Open", { H.."open.wav" }, 74, { 92, 100 } )
Add( "BMP2.Door.Close", { H.."close.wav" }, 76, { 92, 100 } )
Add( "BMP2.Vane", { "lvs_bmp2/fx/vane.wav" }, 78, { 96, 104 } )

local A = "lvs_bmp2/water/"

Add( "BMP2.Water.Enter", List( A.."enter%d.wav", 3 ), 90 )
Add( "BMP2.Water.Exit", List( A.."exit%d.wav", 3 ), 85 )
Add( "BMP2.Water.Bubble", List( A.."bubble%d.wav", 6 ), 70, { 94, 106 }, 0.6 )

local C = "lvs_bmp2/crew/"

for key, n in pairs( { battle_ready = 4, breached = 4, engine_dead = 4, engine_ready = 3, fire_ctrl = 1, fire_engine = 4, gun_ready = 4, hit = 4, mg_ready = 3, smoke = 3, track_fixed = 4, track_l = 4, track_r = 4 } ) do
	Add( "BMP2.Crew."..key, List( C..key.."%d.wav", n ), 75, { 100, 100 }, 1, CHAN_VOICE )
end

local I = "lvs_bmp2/impacts/"

Add( "BMP2.Hit.Bullet", List( I.."bullet%d.wav", 6 ), 85, { 94, 106 } )
Add( "BMP2.Hit.Bullet.Int", List( I.."bullet_int%d.wav", 6 ), 75, { 94, 106 } )
Add( "BMP2.Hit.Small", List( I.."small%d.wav", 5 ), 95 )
Add( "BMP2.Hit.Small.Int", List( I.."small_int%d.wav", 5 ), 80 )
Add( "BMP2.Hit.Mid", List( I.."mid%d.wav", 5 ), 105 )
Add( "BMP2.Hit.Mid.Int", List( I.."mid_int%d.wav", 5 ), 85 )
Add( "BMP2.Hit.Big", List( I.."big%d.wav", 4 ), 115 )
Add( "BMP2.Hit.Big.Int", List( I.."big_int%d.wav", 4 ), 90 )
Add( "BMP2.Hit.Pierce", List( I.."pierce%d.wav", 4 ), 105 )
Add( "BMP2.Hit.PierceHeat", List( I.."pierce_heat%d.wav", 4 ), 115 )
Add( "BMP2.Hit.Rico", List( I.."rico%d.wav", 4 ), 95 )
Add( "BMP2.Hit.AtgmRico", List( I.."atgm_rico%d.wav", 6 ), 110 )

local LVS_SWAP = {
	["lvs/vehicles/generic/handbrake_on.wav"] = "lvs_bmp2/fx/lever1.wav",
	["lvs/vehicles/generic/handbrake_off.wav"] = "lvs_bmp2/fx/lever2.wav",
}

local function OwnerBMP( ent )
	if ent:GetClass() == "lvs_wheeldrive_bmp2" then return ent end

	local Base = ent.GetBase and ent:GetBase()

	if IsValid( Base ) and Base:GetClass() == "lvs_wheeldrive_bmp2" then return Base end
end

hook.Add( "EntityEmitSound", "lvs_bmp2_lvs_generic", function( data )
	local ent = data.Entity

	if not IsValid( ent ) then return end

	local snd = string.lower( data.SoundName or "" )

	if string.sub( snd, 1, 4 ) ~= "lvs/" or not OwnerBMP( ent ) then return end

	local swap = LVS_SWAP[ snd ]

	if not swap and string.find( snd, "lvs/physics/impact_", 1, true ) then
		local Owner = OwnerBMP( ent )
		local T = CurTime()

		if (Owner._bmpNextImpact or 0) > T then return false end

		Owner._bmpNextImpact = T + 0.3

		swap = string.find( snd, "hard", 1, true ) and ("lvs_bmp2/suspension/hit_hard"..math.random( 1, 4 )..".wav") or ("lvs_bmp2/suspension/hit_soft"..math.random( 1, 4 )..".wav")
	end

	if swap then
		data.SoundName = swap
		data.Volume = math.min( data.Volume or 1, 0.7 )

		return true
	end

	if string.find( snd, "generic/", 1, true ) or string.find( snd, "lvs/wheel_", 1, true ) then return false end
end )

if SERVER then
	BMP2_VEHICLES = BMP2_VEHICLES or {}

	hook.Add( "EntityEmitSound", "lvs_bmp2_wt_sounds", function( data )
		local ent = data.Entity

		if not IsValid( ent ) then return end

		local snd = string.lower( data.SoundName or "" )

		if ent._bmpSmoke then
			if string.find( snd, "flaregun", 1, true ) then
				data.SoundName = "lvs_bmp2/weapons/smoke_burst"..math.random( 1, 4 )..".wav"
				data.SoundLevel = 85
				data.Volume = 1

				return true
			end

			if string.find( snd, "grenade", 1, true ) then return false end

			return
		end

		if string.sub( snd, 1, 10 ) ~= "lvs/armor_" then return end

		local pos = ent:GetPos()

		for veh in pairs( BMP2_VEHICLES ) do
			if not IsValid( veh ) then
				BMP2_VEHICLES[ veh ] = nil
			elseif veh:GetPos():DistToSqr( pos ) < 62500 then
				return false
			end
		end
	end )

	return
end

matproxy.Add( {
	name = "BMP2Heat",
	init = function( self, mat, values )
		self.ResultVar = values.resultvar or "$detailblendfactor"
		self.Source = values.heatsource or "cannon"
	end,
	bind = function( self, mat, ent )
		if not IsValid( ent ) or not ent.GetBMPHeatGlow then
			mat:SetFloat( self.ResultVar, 0 )

			return
		end

		mat:SetFloat( self.ResultVar, ent:GetBMPHeatGlow( self.Source ) )
	end
} )

