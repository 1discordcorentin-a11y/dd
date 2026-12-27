-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_lvs_btr80a.lua
AddCSLuaFile()

local function Add( name, files, level, pitch, volume )
	sound.Add( {
		name = name,
		channel = CHAN_STATIC,
		volume = volume or 1,
		level = level,
		pitch = pitch or { 98, 102 },
		sound = files,
	} )
end

local function List( fmt, n )
	local t = {}

	for i = 1, n do
		t[ i ] = string.format( fmt, i )
	end

	return t
end

Add( "BTR80A.2A72.Shot", List( "^lvs_btr80a/weapons/2a72_shot%d.wav", 8 ), 125 )
Add( "BTR80A.2A72.First", List( "^lvs_btr80a/weapons/2a72_first%d.wav", 3 ), 125 )
Add( "BTR80A.2A72.Last", List( "^lvs_btr80a/weapons/2a72_last%d.wav", 3 ), 125 )
Add( "BTR80A.2A72.Shot.Int", List( "lvs_btr80a/weapons/2a72_shot_int%d.wav", 8 ), 75 )
Add( "BTR80A.2A72.First.Int", List( "lvs_btr80a/weapons/2a72_first_int%d.wav", 3 ), 75 )
Add( "BTR80A.2A72.Last.Int", List( "lvs_btr80a/weapons/2a72_last_int%d.wav", 3 ), 75 )

Add( "BTR80A.PKT.Shot", List( "^lvs_btr80a/weapons/pkt_shot%d.wav", 12 ), 110 )
Add( "BTR80A.PKT.First", List( "^lvs_btr80a/weapons/pkt_first%d.wav", 3 ), 110 )
Add( "BTR80A.PKT.Last", List( "^lvs_btr80a/weapons/pkt_last%d.wav", 3 ), 110 )
Add( "BTR80A.PKT.Shot.Int", List( "lvs_btr80a/weapons/pkt_shot_int%d.wav", 12 ), 75 )
Add( "BTR80A.PKT.First.Int", List( "lvs_btr80a/weapons/pkt_first_int%d.wav", 3 ), 75 )
Add( "BTR80A.PKT.Last.Int", List( "lvs_btr80a/weapons/pkt_last_int%d.wav", 3 ), 75 )

Add( "BTR80A.2A72.Reload", List( "lvs_btr80a/weapons/2a72_reload%d.wav", 3 ), 75 )
Add( "BTR80A.PKT.Reload", { "lvs_btr80a/weapons/pkt_reload.wav" }, 75 )
Add( "BTR80A.CookOff", { "weapons/explode3.wav", "weapons/explode4.wav", "weapons/explode5.wav" }, 110, { 115, 150 }, 0.55 )
Add( "BTR80A.TurretBlow", { "ambient/explosions/explode_4.wav", "ambient/explosions/explode_1.wav" }, 140, { 85, 100 }, 1 )
Add( "BTR80A.2A72.Casing", List( "lvs_btr80a/weapons/casing%d.wav", 4 ), 70, { 90, 110 }, 0.6 )
Add( "BTR80A.Overheat", { "lvs/overheat.wav" }, 75 )
Add( "BTR80A.Smoke", List( "lvs_btr80a/weapons/smoke%d.wav", 4 ), 100, { 96, 104 } )

Add( "BTR80A.Hatch.Open", { "items/ammocrate_open.wav" }, 72, { 88, 96 } )
Add( "BTR80A.Hatch.Close", { "items/ammocrate_close.wav" }, 72, { 88, 96 } )

Add( "BTR80A.Suspension.Fall", List( "lvs_btr80a/suspension/fall%d.wav", 3 ), 85, { 94, 106 } )
Add( "BTR80A.Suspension.Hit", List( "lvs_btr80a/suspension/hit%d.wav", 8 ), 78, { 92, 108 } )
Add( "BTR80A.Vane", { "doors/door_metal_large_chamber_close1.wav" }, 80, { 85, 95 } )
Add( "BTR80A.Brake", { "lvs_btr80a/suspension/brake.wav" }, 80, { 92, 104 }, 0.8 )

Add( "BTR80A.Water.Enter", List( "lvs_btr80a/water/enter%d.wav", 3 ), 90 )
Add( "BTR80A.Water.Exit", List( "lvs_btr80a/water/exit%d.wav", 3 ), 85 )

Add( "BTR80A.Engine.Start", { "lvs_btr80a/engine/start.wav" }, 85, 100 )
Add( "BTR80A.Engine.Start.Int", { "lvs_btr80a/engine/start_int.wav" }, 75, 100 )
Add( "BTR80A.Engine.Stop", { "lvs_btr80a/engine/stop.wav" }, 85, 100 )
Add( "BTR80A.Engine.Stop.Int", { "lvs_btr80a/engine/stop_int.wav" }, 75, 100 )

if SERVER then return end

matproxy.Add( {
	name = "BTR80AHeat",
	init = function( self, mat, values )
		self.ResultVar = values.resultvar or "$detailblendfactor"
		self.Source = values.heatsource or "cannon"
	end,
	bind = function( self, mat, ent )
		if not IsValid( ent ) or not ent.GetBTRHeatGlow then
			mat:SetFloat( self.ResultVar, 0 )

			return
		end

		mat:SetFloat( self.ResultVar, ent:GetBTRHeatGlow( self.Source ) )
	end
} )
