-- oink.industries
-- lua source: lua/entities/sent_she_roulette.lua
if CLIENT then
	killicon.AddFont( "sent_she_roulette", "xdeshe_Font11", "s", Color( 255, 80, 0, 255 ) )
	xdebr_note = false
end

local xdebr_reslot 	= { 4, 2, 3, 1 } -- Let's slightly rearrange the seating arrangement.
local xdebr_ipos 	= { -- Coordinates to button
	[ "-1_4" ] = "P1I1", [ "0_4" ] = "P1I2", [ "1_4" ] = "P1I3", [ "2_4" ] = "P1I4",
	[ "-1_3" ] = "P1I5", [ "0_3" ] = "P1I6", [ "1_3" ] = "P1I7", [ "2_3" ] = "P1I8",
	[ "2_5" ] = "P1S", [ "1_5" ] = "P1S", [ "0_5" ] = "P1S", [ "-1_5" ] = "P1S",

	[ "-3_-1" ] = "P2I1", [ "-3_0" ] = "P2I2", [ "-3_1" ] = "P2I3", [ "-3_2" ] = "P2I4",
	[ "-2_-1" ] = "P2I5", [ "-2_0" ] = "P2I6", [ "-2_1" ] = "P2I7", [ "-2_2" ] = "P2I8",
	[ "-4_2" ] = "P2S", [ "-4_1" ] = "P2S", [ "-4_0" ] = "P2S", [ "-4_-1" ] = "P2S",

	[ "2_-3" ] = "P3I1", [ "1_-3" ] = "P3I2", [ "0_-3" ] = "P3I3", [ "-1_-3" ] = "P3I4",
	[ "2_-2" ] = "P3I5", [ "1_-2" ] = "P3I6", [ "0_-2" ] = "P3I7", [ "-1_-2" ] = "P3I8",
	[ "-1_-4" ] = "P3S", [ "0_-4" ] = "P3S", [ "1_-4" ] = "P3S", [ "2_-4" ] = "P3S",

	[ "4_2" ] = "P4I1", [ "4_1" ] = "P4I2", [ "4_0" ] = "P4I3", [ "4_-1" ] = "P4I4",
	[ "3_2" ] = "P4I5", [ "3_1" ] = "P4I6", [ "3_0" ] = "P4I7", [ "3_-1" ] = "P4I8",
	[ "5_-1" ] = "P4S", [ "5_0" ] = "P4S", [ "5_1" ] = "P4S", [ "5_2" ] = "P4S",
}
local xdebr_spoi 	= { -- Button to coordinates
	[ "P1I1" ] = { -1, 4 }, [ "P1I2" ] = { 0, 4 }, [ "P1I3" ] = { 1, 4 }, [ "P1I4" ] = { 2, 4 },
	[ "P1I5" ] = { -1, 3 }, [ "P1I6" ] = { 0, 3 }, [ "P1I7" ] = { 1, 3 }, [ "P1I8" ] = { 2, 3 },

	[ "P2I1" ] = { -3, -1 }, [ "P2I2" ] = { -3, 0 }, [ "P2I3" ] = { -3, 1 }, [ "P2I4" ] = { -3, 2 },
	[ "P2I5" ] = { -2, -1 }, [ "P2I6" ] = { -2, 0 }, [ "P2I7" ] = { -2, 1 }, [ "P2I8" ] = { -2, 2 },

	[ "P3I1" ] = { 2, -3 }, [ "P3I2" ] = { 1, -3 }, [ "P3I3" ] = { 0, -3 }, [ "P3I4" ] = { -1, -3 },
	[ "P3I5" ] = { 2, -2 }, [ "P3I6" ] = { 1, -2 }, [ "P3I7" ] = { 0, -2 }, [ "P3I8" ] = { -1, -2 },

	[ "P4I1" ] = { 4, 2 }, [ "P4I2" ] = { 4, 1 }, [ "P4I3" ] = { 4, 0 }, [ "P4I4" ] = { 4, -1 },
	[ "P4I5" ] = { 3, 2 }, [ "P4I6" ] = { 3, 1 }, [ "P4I7" ] = { 3, 0 }, [ "P4I8" ] = { 3, -1 },
}
local xdebr_items 	= { -- Item List
	[ "adrenaline" ] = {
		[ "Name" ] = "Adrenaline",
		[ "Info" ] = "Steal an item from the opponent and use it instantly",
		[ "Model" ] = "models/Items/battery.mdl",
		[ "Scale" ] = 0.7,
		[ "FixPos" ] = Vector( 2.5, 2.5, 0.5 ),
		[ "FixAng" ] = Angle( 90, 135, 0 ),
		[ "Sound" ] = "weapons/ar2/ar2_reload_rotate.wav",
	},
	[ "beer" ] = {
		[ "Name" ] = "Beer",
		[ "Info" ] = "Eject the current shell",
		[ "Model" ] = "models/props_junk/garbage_glassbottle003a.mdl",
		[ "Scale" ] = 0.7,
		[ "FixPos" ] = Vector( 0, 0, 3 ),
		[ "Sound" ] = "npc/barnacle/barnacle_gulp2.wav",
	},
	[ "phone" ] = {
		[ "Name" ] = "Telephone",
		[ "Info" ] = "Phone a friend to see if a random shell is live or blank",
		[ "Model" ] = "models/props/electronics/oldphone01.mdl",
		[ "Scale" ] = 0.7,
		[ "FixPos" ] = Vector( -1, -1, -1 ),
		[ "FixAng" ] = Angle( 0, 180, 0 ),
		[ "Sound" ] = "npc/metropolice/vo/off3.wav",
	},
	[ "health" ] = {
		[ "Name" ] = "Health Vial",
		[ "Info" ] = "Gain a heart",
		[ "Model" ] = "models/healthvial.mdl",
		[ "Scale" ] = 0.8,
		[ "FixPos" ] = Vector( 3, -3, 0.5 ),
		[ "FixAng" ] = Angle( -90, 45, 0 ),
		[ "Sound" ] = "items/medshot4.wav",
	},
	[ "knife" ] = {
		[ "Name" ] = "Knife",
		[ "Info" ] = "Makes the shotgun deal double damage",
		[ "Model" ] = "models/weapons/w_knife_t.mdl",
		[ "Scale" ] = 0.9,
		[ "FixAng" ] = Angle( 0, 45, 90 ),
		[ "FixPos" ] = Vector( -6, -4, -0.5 ),
		[ "Sound" ] = "physics/metal/metal_sheet_impact_bullet1.wav",
	},
	[ "padlock" ] = {
		[ "Name" ] = "Lock",
		[ "Info" ] = "Lock someone to stop them from moving next turn",
		[ "Model" ] = "models/props_wasteland/prison_padlock001a.mdl",
		[ "Scale" ] = 0.7,
		[ "FixAng" ] = Angle( 90, 180, 0 ),
		[ "FixPos" ] = Vector( 0, 0, 0 ),
		[ "Sound" ] = "npc/turret_floor/deploy.wav",
	},
	[ "wrench" ] = {
		[ "Name" ] = "Wrench",
		[ "Info" ] = "Reverse the state of the current shell (live -> blank OR blank -> live)",
		[ "Model" ] = "models/props_c17/tools_wrench01a.mdl",
		[ "Scale" ] = 0.7,
		[ "FixAng" ] = Angle( 0, -45, 0 ),
		[ "FixPos" ] = Vector( -1, 1, -0.5 ),
		[ "Sound" ] = "weapons/357/357_spin1.wav",
	},
	[ "scanner" ] = {
		[ "Name" ] = "Scanner",
		[ "Info" ] = "Check whether the current shell is live or blank",
		[ "Model" ] = "models/maxofs2d/camera.mdl",
		[ "Scale" ] = 0.7,
		[ "FixAng" ] = Angle( 0, 135, 0 ),
		[ "FixPos" ] = Vector( 0, 0, -1 ),
		[ "Sound" ] = "npc/scanner/scanner_photo1.wav",
	},
	[ "remote" ] = {
		[ "Name" ] = "Remote",
		[ "Info" ] = "Reverse the current table order",
		[ "Model" ] = "models/props_lab/reciever01c.mdl",
		[ "Scale" ] = 0.5,
		[ "FixAng" ] = Angle( 0, 0, 0 ),
		[ "FixPos" ] = Vector( 0, 0, 0.25 ),
		[ "Sound" ] = "npc/roller/remote_yes.wav",
	},
}
local xdebr_pool 	= { "adrenaline", "adrenaline", "beer", "beer", "phone", "health", "knife", "padlock", "wrench", "wrench", "scanner", "scanner", "remote" } -- Random chance table , Some items are restricted

AddCSLuaFile()

ENT.PrintName 		= "Buckshot Roulette Mini-game"
ENT.Category 		= "Fun + Games"
ENT.Author 			= "LemonCola3424 (Translated by Tony Dosk Enginooy)"
ENT.Spawnable 		= true
ENT.Editable 		= true
ENT.Base 			= "base_gmodentity"
ENT.RenderGroup 	= RENDERGROUP_BOTH

if SERVER then
	ENT.SV_Delay 	= 0 -- Delayed event
	ENT.SV_Cool 	= 0 -- Delay player actions
	ENT.SV_Gun 		= nil -- Gun model
	ENT.SV_Seats 	= {} -- Four seats
	ENT.SV_Bots 	= {} -- Four bots
	ENT.SV_Shells 	= {} -- Shotgun shells remaining in the current round.
	ENT.SV_Deads 	= {} -- Players who have died
	ENT.SV_Items 	= nil -- Items for the four players
	ENT.SV_ImFine 	= false -- He shot himself but didn't die; the round restarts.
	ENT.SV_Locks 	= { 0, 0, 0, 0 } -- Is the player locked out?
else
	ENT.CL_Message 	= "" -- Using item information
	ENT.CL_Items 	= nil -- Items for the four players
	ENT.CL_Locks 	= { 0, 0, 0, 0 } -- Is the player locked out?
end

function ENT:SetupDataTables()
	self:NetworkVar( "String", 0, "Event" ) -- Current game event
	self:NetworkVar( "String", 1, "Using" ) -- Currently used item
	self:NetworkVar( "Float", 0, "ELerp" ) -- Event transition value
	self:NetworkVar( "Float", 1, "ETimer" ) -- Event transition upper limit

	self:NetworkVar( "Entity", 0, "Player1" ) -- Player 1
	self:NetworkVar( "Entity", 1, "Player2" ) -- Player 2
	self:NetworkVar( "Entity", 2, "Player3" ) -- Player 3
	self:NetworkVar( "Entity", 3, "Player4" ) -- Player 4
	self:NetworkVar( "Entity", 4, "XDE_OW" ) -- For giving hints, usually not needed.

	self:NetworkVar( "Int", 0, "MaxPlayers", { KeyName = "xdemaxplayers", Edit = { title = "MaxPlayers", category = "Configs", type = "Int", min = 2, max = 4, order = 0 } } )
	self:NetworkVar( "Int", 1, "MaxItems", { KeyName = "xdemaxitems", Edit = { title = "MaxItems", category = "Configs", type = "Int", min = 0, max = 8, order = 1 } } )
	self:NetworkVar( "Int", 2, "MaxShells", { KeyName = "xdemaxshells", Edit = { title = "MaxShells", category = "Configs", type = "Int", min = 3, max = 13, order = 2 } } )
	self:NetworkVar( "Int", 3, "RoundItems", { KeyName = "xderounditems", Edit = { title = "RoundItems", category = "Configs", type = "Int", min = 0, max = 8, order = 3 } } )
	self:NetworkVar( "Int", 4, "StartItems", { KeyName = "xdestartitems", Edit = { title = "StartItems", category = "Configs", type = "Int", min = 0, max = 8, order = 4 } } )
	self:NetworkVar( "Int", 5, "TotalHealth", { KeyName = "xdetotalhealth", Edit = { title = "TotalHealth", category = "Configs", type = "Int", min = 1, max = 10, order = 5 } } )
	self:NetworkVar( "Bool", 2, "AltModel", { KeyName = "xdealtmodel", Edit = { title = "AltModel", category = "Configs", type = "Boolean", order = 6 } } )
	
	self:NetworkVar( "Int", 6, "ShellLive" ) -- Live ammunition count, for display and bot interaction.
	self:NetworkVar( "Int", 7, "ShellDead" ) -- Number of empty cartridges, for display and bot interaction purposes.
	self:NetworkVar( "Int", 8, "TurnP" ) -- Whose turn is it?
	self:NetworkVar( "Int", 9, "Round" ) -- Number of rounds

	self:NetworkVar( "Bool", 0, "TurnD" ) -- Is it clockwise?
	self:NetworkVar( "Bool", 1, "Shot" ) -- Has the firing started?
	
	if CLIENT then
		self:NetworkVarNotify( "Event", function( self, name, old, new )
			if old == new then return end
			if new == "starting" then
				self.CL_Items = { {}, {}, {}, {} }
				for i=1, 4 do for x=1, 8 do self.CL_Items[ i ][ x ] = nil end end
			end
			self.CL_Message = ""
		end )
		return
	end
	self:NetworkVarNotify( "AltModel", function( self, name, old, new )
		if old == new or !IsValid( self.Gun ) then return end
		self.Gun:SetModel( new and "models/w_models/weapons/w_shotgun.mdl" or "models/w_models/weapons/w_pumpshotgun_a.mdl" )
	end )
	self:NetworkVarNotify( "MaxPlayers", function( self, name, old, new )
		if old == new or new < 2 or new > 4 then return end
		for k, v in pairs( self.SV_Seats ) do
			local i = xdebr_reslot[ k ]
			if !IsValid( v ) then continue end
			v:SetNoDraw( i > new )
			v:SetNotSolid( i > new )
			if IsValid( v.XDE_Seat ) then
				v.XDE_Seat:SetNotSolid( i > new )
			end
		end
	end )
	self:NetworkVarNotify( "ETimer", function( self, name, old, new )
		self:SetELerp( new == 0 and 0 or CurTime() +new )
	end )
	self:NetworkVarNotify( "Event", function( self, name, old, new )
		if new == "starting" then
			self:SetETimer( 0.5 )
			for k, v in pairs( self.SV_Bots ) do
				if IsValid( v ) then v:Remove() end
			end
			self.SV_Items = { {}, {}, {}, {} }
			for i=1, 4 do for x=1, 8 do self.SV_Items[ i ][ x ] = "" end end
			self.SV_Locks = { 0, 0, 0, 0 }
		elseif new == "loading" then
			if self:CheckEnd() > 0 then return end

			self:SetETimer( 3 ) self.SV_Delay = CurTime() +0.5
			self:MoveGun( Vector( 0, 0, 42 ), Angle( 0, 135, 0 ), 0.5 )
			local liv, blk = 0, 0  self.SV_Shells = {}
			for i=1, math.random( 3, self:GetMaxShells() ) do -- Randomly insert 3 to 6 bullets:
				if math.random( 1, 2 ) == 1 then
					liv = liv +1
					table.insert( self.SV_Shells, 1 ) -- 1: Live bullet
				else
					blk = blk +1
					table.insert( self.SV_Shells, 0 ) -- 0: Empty chamber
				end
			end
			if liv == 0 or blk == 0 then
				for k, v in RandomPairs( self.SV_Shells ) do
					if ( liv == 0 and v == 0 ) or ( blk == 0 and v == 1 ) then
						self.SV_Shells[ k ] = ( liv == 0 and 1 or 0 )
						break
					end
				end
				if liv == 0 then liv, blk = liv+1, blk-1 else blk, liv = blk+1, liv-1 end
			end
			self:SetShellLive( liv ) self:SetShellDead( blk )
			self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_deploy_1.wav", 75, math.random( 100, 105 ), 0.6, CHAN_WEAPON )
			timer.Simple( 2.5, function()
				if IsValid( self ) and self:GetEvent() == "loading" then
					self:EmitSound( "weapons/auto_shotgun/gunother/auto_shotgun_load_shell_"..( math.random( 0, 1 ) == 1 and "2" or "4" )..".wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
				end
			end )

			local maxloc, maxadr, maxrem = 1, ( self:GetMaxItems()*4 -1 ), math.max( 0, self:GetMaxPlayers() -2 )
			local hasloc, hasadr, hasrem = 0, 0, 0 -- Limit the number of locks, adrenaline boosts, and reversal devices on the field.
			for i=1, 4 do
				for k, v in pairs( self.SV_Items[ i ] ) do
					if v == "padlock" then hasloc = hasloc +1 elseif v == "adrenaline" then hasadr = hasadr +1 elseif v == "remote" then hasrem = hasrem +1 end
				end
			end
			maxloc, maxadr, maxrem = math.max( maxloc -hasloc, 0 ), math.max( maxadr -hasadr, 0 ), math.max( maxrem -hasrem, 0 )

			for i=1, 4 do
				local a = xdebr_reslot[ i ]
				if !IsValid( self:GetPlayer( a ) ) or self:GetPlayer( a ):GetNWInt( "XDEBR_Health" ) <= 0 then continue end

				if IsValid( self.SV_Bots[ a ] ) then
					self.SV_Bots[ a ].SV_Knowns = {}
					for x=1, liv +blk do self.SV_Bots[ a ].SV_Knowns[ x ] = -1 end
				end

				local rit, tim = self:GetRound() <= 1 and self:GetStartItems() or self:GetRoundItems(), 0
				for k, v in pairs( self.SV_Items[ i ] ) do
					if k > self:GetMaxItems() then break end
					if v == "" and rit > 0 then
						rit, tim = rit-1, tim+1  local ite = ""
						for m, n in RandomPairs( xdebr_pool ) do
							if n == "padlock" then if maxloc > 0 then maxloc = maxloc -1 else continue end end
							if n == "adrenaline" then if maxadr > 0 then maxadr = maxadr -1 else continue end end
							if n == "remote" then if maxrem > 0 then maxrem = maxrem -1 else continue end end
							ite = n break
						end
						local dat = xdebr_items[ ite ]

						if dat then
							self.SV_Items[ i ][ k ] = ite
							timer.Create( "["..self:EntIndex().."]xdebr_item_P"..i.."I"..k, 0.3*tim, 1, function()
								if !IsValid( self ) then return end local tim = math.Rand( 0.15, 0.3 )
								local ang = self:LocalToWorldAngles( Angle( 0, 90*i, 0 ) +( dat.FixAng or Angle() ) )

								local item = ents.Create( "sent_xdebr" )
								item:SetPos( self:LocalToWorld( Vector( 0, 0, 38 ) +( dat.FixPos or Vector() ) ) )
								item:SetAngles( self:LocalToWorldAngles( Angle( 0, 90*i, 0 ) +( dat.FixAng or Angle() ) ) )
								item:SetModel( dat.Model )
								item:SetParent( self ) item:SetOwner( self )
								item:Spawn() self:DeleteOnRemove( item )
								if ite == "wrench" then item:SetMaterial( "phoenix_storms/gear" ) end

								local a1 = Angle( 0, 90*i, 0 ) +( dat.FixAng or Angle() )
								local p1 = self:GetItemPos( i, k )
								if dat.FixPos then
									local a2 = Angle( 0, 90*i, 0 )
									p1 = p1 +a2:Forward()*dat.FixPos.x +a2:Right()*dat.FixPos.y +a2:Up()*dat.FixPos.z
								end
								p1, a1 = self:LocalToWorld( p1 ), self:LocalToWorldAngles( a1 )

								item:MoveTo( p1, a1, tim )
								item:SetSlotP( i ) item:SetSlotI( k ) item:SetIClass( ite )
								item:SetModelScale( 0 ) item:SetModelScale( dat.Scale or 1, tim )

								timer.Simple( tim, function() if IsValid( item ) then
									item:EmitSound( "physics/metal/weapon_impact_soft"..math.random( 1, 3 )..".wav", 60, math.random( 100, 120 ), 0.5, CHAN_ITEM )
								end end )
							end )
						end
					end
				end
			end
		elseif new == "action" then
			if self:CheckEnd() > 0 then return end
			self:SetUsing( "" ) self:SetShot( false )
			self.SV_Delay = CurTime() +0.5
			self.SV_Cool = CurTime() +0.55
		elseif new == "shoot" then
			self.SV_Delay = CurTime() +0.3
			self.SV_Cool = CurTime() +0.31
			local i = xdebr_reslot[ self:GetTurnP() ]
			self:MoveGun( Vector( 0, 0, 36 ) -Angle( 0, -90 +i*90, 0 ):Right()*52, Angle( -30, -90 +i*90, 0 ), 0.25 )
			self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_boltforward.wav", 75, math.random( 100, 105 ), 0.6, CHAN_WEAPON )
			self:SetShot( false ) self:SetETimer( 0 )
		elseif new == "finish" then
			for i=1, 4 do
				if IsValid( self.SV_Seats[ i ] ) and IsValid( self.SV_Seats[ i ].XDE_Seat ) then
					self.SV_Seats[ i ].XDE_Seat:SetNotSolid( true )
				end
				for i=1, self:GetMaxPlayers() do
					if IsValid( self.SV_Bots[ i ] ) and self:GetPlayer( i ) != self.SV_Bots[ i ] then
						self.SV_Bots[ i ]:Remove()
					end
				end
			end

			self:MoveGun( Vector( 0, 0, 38 ), Angle( 0, 135, -90 ), 0.5 )
			self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_deploy_1.wav", 75, math.random( 100, 105 ), 0.6, CHAN_WEAPON )
			self:SetETimer( 5 )
			self:EmitSound( "garrysmod/save_load"..math.random( 1, 4 )..".wav", 75, 100, 0.8, CHAN_AUTO )

			timer.Create( "["..self:EntIndex().."]xdebr_congrats", 0.2, self:GetMaxPlayers()*4, function()
				if !IsValid( self ) or self:GetEvent() != "finish" then return end
				local vel = VectorRand():GetNormalized()*32
				xdeshe_BroadEffect( "xdeshe_congrats", {
					Origin = self:LocalToWorld( Vector( vel.x, vel.y, 64 +vel.z/2 ) ),
				} )
			end )

			for k, v in ipairs( ents.FindByClass( "sent_xdebr" ) ) do
				if v:GetParent() != self or v:GetSlotP() <= 0 or v:GetSlotI() <= 0 or v:GetIClass() == "gun" or v:GetIClass() == "" then
					continue
				end
				local pp, aa = v:GetPos(), v:GetAngles()
				v:MoveTo( pp +Vector( 0, 0, 16 ), aa, 0.3 )
				v:SetModelScale( 0.001, 0.3 )
				SafeRemoveEntityDelayed( v, 0.31 )
				v:SetSlotI( 0 ) v:SetSlotP( 0 ) v:SetIClass( "" )
			end
		end
	end )
end

function ENT:SpawnFunction( ply, tr, ClassName )
	if !tr.Hit then return end
	
	if ply:GetCount("sent_she_roulette") >= 2 then ULib.tsayError(ply, "You have reached the allowed limit of sent_she_roulette.") return end
	
	local ent = ents.Create( ClassName )
	ent:SetPos( tr.HitPos -Vector( 0, 0, 1 ) )
	ent:SetAngles( Angle( 0, ply:EyeAngles().yaw +180, 0 ) )
	ent:Spawn()
	ent:Activate()
	ent:SetXDE_OW( ply )
	ply:AddCount("sent_she_roulette", ent)
	return ent
end

function ENT:Initialize()
	if CLIENT then return end
	self:SetModel( "models/props/interior/table_large_round.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_IMPACT_DMG )
	self:GetPhysicsObject():AddGameFlag( FVPHYSICS_NO_NPC_IMPACT_DMG )
	self:GetPhysicsObject():EnableMotion( false )
	self:GetPhysicsObject():SetMass( 256 )
	self:SetRenderMode( RENDERMODE_TRANSCOLOR )
	
	self:SetMaxPlayers( 4 )
	self:SetMaxItems( 8 )
	self:SetMaxShells( 6 )
	self:SetStartItems( 4 )
	self:SetRoundItems( 2 )
	self:SetTotalHealth( 5 )

	self:SetupData()
end

function ENT:CheckEnd()
	if self:GetEvent() != "action" and self:GetEvent() != "loading" and self:GetEvent() != "shoot" then return 0 end
	local sur, ply = 0, 0
	for i=1, 4 do
		if IsValid( self:GetPlayer( i ) ) and self:GetPlayer( i ):GetNWInt( "XDEBR_Health" ) > 0 then
			sur, ply = sur +1, i
		end
	end
	if sur > 0 and sur <= 1 then
		self:SetUsing( self:GetPlayer( ply ):Nick() )
		self:SetEvent( "finish" )
		return ply
	elseif sur <= 0 then return 5 else return 0 end
end

function ENT:SetupData( reset )
	if CLIENT then return end
	if !reset then self.SV_Seats = {}
	elseif self.SV_Seats then
		if self.SV_Bots then for k, v in pairs( self.SV_Bots ) do if IsValid( v ) then v:Remove() end end end
		for k, v in pairs( self.SV_Seats ) do
			if !IsValid( v ) then continue end local seat = v.XDE_Seat
			if IsValid( seat ) then
				if IsValid( seat:GetDriver() ) then seat:GetDriver():ExitVehicle() end
				seat:SetNotSolid( false )
			end
			v:SetColor( Color( 255, 255, 255 ) )
		end
	end
	
	self.SV_Deads = {}  self.SV_Cool = 0
	self.SV_Delay = 0  self.SV_Shells = {}
	self.SV_Bots = {}  self.SV_Gun = nil
	self.SV_Items = nil  self.SV_Locks = nil
	self.SV_ImFine = false

	self:MoveGun( nil, nil, 0 ) -- Place a gun here in advance.
	self:SetEvent( "lobby" ) self:SetUsing( "" )
	self:SetETimer( 0 ) self:SetELerp( 0 )
	self:SetPlayer1( Entity( 0 ) ) self:SetPlayer2( Entity( 0 ) )
	self:SetPlayer3( Entity( 0 ) ) self:SetPlayer4( Entity( 0 ) )
	self:SetShellLive( 0 ) self:SetShellDead( 0 )
	self:SetTurnD( false ) self:SetTurnP( 0 )
	self:SetShot( false ) self:SetRound( 0 )

	self:NextThink( CurTime() )
end

function ENT:OnDuplicated() self:SetupData() end
function ENT:OnRestore() self:SetupData() end

function ENT:PhysicsCollide( dat, phy )
	if dat.Speed >= 60 and dat.DeltaTime > 0.2 then
		self:EmitSound( dat.Speed >= 300 and "Wood_Box.ImpactHard" or "Wood_Box.ImpactSoft" )
	end
end

function ENT:SeatOnSit( ent, bol ) -- Prevent players from being stuck in chairs.
	ent:EmitSound( bol and "items/ammocrate_open.wav" or "doors/default_move.wav", 70, math.random( 100, 105 ), 0.6, CHAN_ITEM )
	ent:SetNotSolid( true )
	if !bol and self:GetEvent() != "finish" then
		timer.Create( "["..ent:EntIndex().."]xdebr_seatcool", 0.5, 1, function()
			if IsValid( ent ) then ent:SetNotSolid( false ) end
		end )
	end
end

function ENT:MoveGun( pos, ang, time )
	if !IsValid( self.Gun ) then
		local gun = ents.Create( "sent_xdebr" )
		gun:SetPos( self:LocalToWorld( Vector( 0, 0, 38 ) ) )
		gun:SetAngles( self:LocalToWorldAngles( Angle( 0, 135, -90 ) ) )
		gun:SetModel( self:GetAltModel() and "models/w_models/weapons/w_shotgun.mdl" or "models/w_models/weapons/w_pumpshotgun_a.mdl" )
		gun:SetParent( self ) gun:SetOwner( self )
		gun:Spawn() gun:Activate() gun:SetIClass( "gun" )
		self.Gun = gun
	end
	if time <= 0 then
		if isvector( pos ) then gun:SetPos( self:LocalToWorld( pos ) ) end
		if isangle( ang ) then gun:SetAngles( self:LocalToWorldAngles( ang ) ) end
	else
		self.Gun:MoveTo( isvector( pos ) and self:LocalToWorld( pos ) or nil, isangle( ang ) and self:LocalToWorldAngles( ang ) or nil, time )
	end
end

function ENT:GetNext( inv ) -- The next player's number, "inv" indicates whether to reverse the order.
	if self:GetEvent() != "action" and self:GetEvent() != "shoot" then return 0 end -- Game not started , Return to No
	local cur, tot, way = self:GetTurnP(), { 2, 3, 1, 4 }, self:GetTurnD()  if inv then way = !way end
	for k, v in ipairs( tot ) do if v > self:GetMaxPlayers() then table.remove( tot, k ) end end
	for k, v in ipairs( tot ) do
		if v == cur then
			for i=1, 4 do
				local amo = ( !way and k+i or k-i )  if amo > 4 then amo = amo -4 elseif amo < 1 then amo = 4 +amo end
				if !tot[ amo ] or !IsValid( self:GetPlayer( tot[ amo ] ) ) or self:GetPlayer( tot[ amo ] ):GetNWInt( "XDEBR_Health" ) <= 0 then
					continue
				end
				return tot[ amo ]
			end
		end
	end
	return 0 -- Error, no return value.
end

function ENT:Think()
	self:NextThink( CurTime() +0.1 )
	if SERVER then
		local plys = { self:GetPlayer1(), self:GetPlayer2(), self:GetPlayer3(), self:GetPlayer4() }
		for i=1, 4 do
			local a = xdebr_reslot[ i ]
			if !IsValid( self.SV_Seats[ a ] ) then -- Generated a chair.
				local prop = ents.Create( "base_anim" )
				prop:SetModel( "models/props/rpd/wooden_chair.mdl" )
				local pp, aa = LocalToWorld( Vector( 0, 0, 23 ) +Angle( 0, a*90, 0 ):Forward()*64, Angle( 0, 90 +90*a, 0 ), self:GetPos(), self:GetAngles() )
				prop:SetOwner( self ) prop:SetParent( self )
				prop:SetPos( pp ) prop:SetAngles( aa )
				prop:Spawn() prop:Activate()
				xdeshe_NoTool( prop )
				prop:SetCollisionGroup( COLLISION_GROUP_WORLD ) prop:SetRenderMode( RENDERMODE_TRANSCOLOR )
				self:DeleteOnRemove( prop )
				prop:SetNoDraw( i > self:GetMaxPlayers() )
				prop:SetNotSolid( i > self:GetMaxPlayers() )

				local seat = ents.Create( "prop_vehicle_prisoner_pod" )
				seat:SetModel( "models/nova/airboat_seat.mdl" )
				local pp, aa = LocalToWorld( Vector( 0, 0, 21 ) +Angle( 0, a*90, 0 ):Forward()*60, Angle( 0, 90 +90*a, 0 ), self:GetPos(), self:GetAngles() )
				seat:SetOwner( self ) seat:SetParent( prop )
				seat:SetPos( pp ) seat:SetAngles( aa )
				seat:SetVehicleClass( "Seat_Airboat" ) seat:SetKeyValue( "limitview", 0 )
				seat:Spawn() seat:Activate()
				seat:SetRenderMode( RENDERMODE_TRANSALPHA ) seat:SetColor( Color( 0, 0, 0, 0 ) ) seat:DrawShadow( false )
				seat:GetPhysicsObject():EnableMotion( false ) xdeshe_NoTool( seat ) seat:SetCollisionGroup( COLLISION_GROUP_WORLD )
				seat:DeleteOnRemove( prop ) self:DeleteOnRemove( seat )
				prop.XDE_Seat = seat  seat.XDE_Prop = prop

				self.SV_Seats[ a ] = prop
			else
				local seat = self.SV_Seats[ a ].XDE_Seat
				if IsValid( seat ) then -- It's cool, but I don't want to clean it up.
					local user = seat:GetDriver()
					local usr, ded = plys[ i ], ( self.SV_Deads[ i ] and self.SV_Deads[ i ] == 1 )
					if ded or ( !IsValid( usr ) and self:GetEvent() == "finish" ) then
						if IsValid( user ) then user:ExitVehicle() end
						continue
					end
					local function fillbot()
						local bot = IsValid( self.SV_Bots[ i ] ) and self.SV_Bots[ i ] or Entity( 0 )
						if bot != Entity( 0 ) then bot:SetNoDraw( false ) end self.SV_Cool = CurTime() +0.1
						if i == 1 then self:SetPlayer1( bot ) elseif i == 2 then self:SetPlayer2( bot )
						elseif i == 3 then self:SetPlayer3( bot ) elseif i == 4 then self:SetPlayer4( bot ) end
						self:SeatOnSit( seat, false )
					end
					if !IsValid( usr ) or !usr:IsPlayer() or !usr:Alive() then
						if IsValid( user ) and user:IsPlayer() and user:Alive() then
							if IsValid( self.SV_Bots[ i ] ) then
								self.SV_Bots[ i ]:SetNoDraw( true )
								user:SetNWInt( "XDEBR_Health", self.SV_Bots[ i ]:GetNWInt( "XDEBR_Health" ) )
							end
							if i == 1 then self:SetPlayer1( user ) elseif i == 2 then self:SetPlayer2( user )
							elseif i == 3 then self:SetPlayer3( user ) elseif i == 4 then self:SetPlayer4( user ) end
							self:SeatOnSit( seat, true )
							user:SetNWBool( "XDEBR_Ready", false ) self.SV_Cool = CurTime() +0.1
						elseif ( self:GetEvent() == "action" or self:GetEvent() == "shoot" or self:GetEvent() == "starting" )
						and ( !IsValid( usr ) or usr:GetClass() != "sent_xdebr" ) and IsValid( self.SV_Bots[ i ] ) then fillbot() end
					elseif IsValid( user ) and self:GetMaxPlayers() < i then
						user:ExitVehicle()
					elseif user != usr then fillbot() end
				else
					if IsValid( self:GetPlayer1() ) and self:GetPlayer1():IsPlayer() then self:SetPlayer1( Entity( 0 ) ) end
					if IsValid( self:GetPlayer2() ) and self:GetPlayer2():IsPlayer() then self:SetPlayer2( Entity( 0 ) ) end
					if IsValid( self:GetPlayer3() ) and self:GetPlayer3():IsPlayer() then self:SetPlayer3( Entity( 0 ) ) end
					if IsValid( self:GetPlayer4() ) and self:GetPlayer4():IsPlayer() then self:SetPlayer4( Entity( 0 ) ) end
				end
			end
		end

		if self.SV_Delay > CurTime() then return true end -- The following are game events:
		local eve = self:GetEvent()

		if eve == "lobby" then -- Players are waiting in the lobby.
			local al1, al2 = 0, false
			for i=1, self:GetMaxPlayers() do
				local a = xdebr_reslot[ i ]  local seat = self.SV_Seats[ a ].XDE_Seat
				if !IsValid( seat ) then break end local user = seat:GetDriver()
				if !IsValid( user ) or ( self:IsInGame( user ) and user:GetNWBool( "XDEBR_Ready" ) ) then
					if IsValid( user ) and !al2 then al2 = true end -- At least one human player must be ready for the game to start.
					al1 = al1 +1
				end
			end
			if al1 >= self:GetMaxPlayers() and al2 and self.SV_Cool <= CurTime() then
				self:SetEvent( "starting" )
				self:SetTurnD( math.random( 1, 2 ) == 1 )
				self:SetTurnP( 0 )
			end
		elseif eve == "starting" then -- The game is about to start, the bots are taking their positions, and the "ready" status is being canceled.
			if self:GetTimer() == 1 then
				local al1, al2 = 0, false
				for i=1, self:GetMaxPlayers() do
					local user = self:GetPlayer( i )
					if IsValid( user ) then
						if !al2 then al2 = true end
						user:SetNWBool( "XDEBR_Ready", false )
						user:SetNWInt( "XDEBR_Health", self:GetTotalHealth() )
					end
					local a = xdebr_reslot[ i ]  local seat = self.SV_Seats[ a ].XDE_Seat
					if IsValid( seat ) then
						local bot = ents.Create( "sent_xdebr" )
						if IsValid( user ) then
							bot:SetModel( user:GetModel() )
						else
							for k, v in RandomPairs( player_manager.AllValidModels() ) do bot:SetModel( v ) break end
						end
						bot:SetPos( seat:LocalToWorld( Vector( 0, 0, 2 ) ) )
						bot:SetAngles( seat:LocalToWorldAngles( Angle( 0, 90, 0 ) ) )
						bot:SetOwner( seat ) bot:SetParent( seat )
						bot:Spawn() bot:Activate() seat:DeleteOnRemove( bot )
						bot:ResetSequence( "sit" ) bot:SetPlaybackRate( 1 )
						bot:SetPlayerColor( Vector( math.Rand( 0, 1 ), math.Rand( 0, 1 ), math.Rand( 0, 1 ) ) )
						bot:SetNick( "Bot "..i )
						bot:SetNWInt( "XDEBR_Health", self:GetTotalHealth() )
						self.SV_Bots[ i ] = bot

						if !IsValid( self:GetPlayer( i ) ) then
							self:SetPlayer( i, bot )
						else
							bot:SetNoDraw( true )
						end
					end
					al1 = al1 +1
				end
				self:SetRound( 1 )
				self:SetEvent( "loading" )
			end
		elseif eve == "loading" then
			if self:GetTimer() == 1 then
				local tp = self:GetTurnP()
				if tp == 0 then
					self:SetTurnP( math.random( 1, self:GetMaxPlayers() ) )
				elseif !self.SV_ImFine then
					local nxt = self:GetNext()
					if nxt != 0 and nxt != 5 then
						self:SetTurnP( nxt )
					end
				else self.SV_ImFine = nil end

				if self:CheckEnd() > 0 then return end
				local i = xdebr_reslot[ self:GetTurnP() ]
				self:MoveGun( Vector( 0, 0, 38 ) -Angle( 0, -90 +i*90, 0 ):Right()*49, Angle( 0, -90 +i*90, 90 ), 0.25 )
				self:SetEvent( "action" )
				--self:EmitSound( "weapons/rifle/gunother/rifle_clip_in_1.wav", 75, math.random( 100, 105 ), 0.6, CHAN_WEAPON )
			end
		elseif eve == "shoot" then
			if self:GetTimer() == 1 and self:GetETimer() > 0 then -- After shooting, check the player's status.
				local tp = self:GetTurnP()
				if tp == 0 then
					self:SetTurnP( math.random( 1, self:GetMaxPlayers() ) )
				elseif !self.SV_ImFine then
					local nxt = self:GetNext()
					if nxt != 0 and nxt != 5 then
						self:SetTurnP( nxt )
					end
				else self.SV_ImFine = nil end

				if self:CheckEnd() > 0 then return end
				if #self.SV_Shells > 0 then
					local i = xdebr_reslot[ self:GetTurnP() ]
					self:MoveGun( Vector( 0, 0, 38 ) -Angle( 0, -90 +i*90, 0 ):Right()*49, Angle( 0, -90 +i*90, 90 ), 0.25 )
					--self:EmitSound( "weapons/rifle/gunother/rifle_clip_in_1.wav", 75, math.random( 100, 105 ), 0.6, CHAN_WEAPON )
					self:SetEvent( "action" )
				else
					self:SetRound( math.min( 99, self:GetRound() +1 ) )
					self:SetEvent( "loading" )
				end
			end
		elseif eve == "action" then
			local tp = self:GetTurnP()
			if self.SV_Locks[ tp ] == 1 then
				self.SV_Locks[ tp ] = 0
				self:SetTurnP( self:GetNext() ) tp = self:GetTurnP()
				self:MoveGun( Vector( 0, 0, 38 ) -Angle( 0, -90 +xdebr_reslot[ tp ]*90, 0 ):Right()*49, Angle( 0, -90 +xdebr_reslot[ tp ]*90, 90 ), 0.25 )
				self:EmitSound( "npc/roller/mine/rmine_blip3.wav", 75, math.random( 100, 105 ), 0.6, CHAN_WEAPON )
				self:SetEvent( "action" )
			end
		elseif eve == "finish" then
			if self:GetTimer() == 1 then
				self:SetupData( true )
				self:SetEvent( "lobby" )
			end
		end

		if ( eve == "action" or eve == "shoot" ) and self.SV_Cool <= CurTime() then
			self:BotAction()
		end
	else
		local eve = self:GetEvent()
		if ( eve == "action" or eve == "shoot" or eve == "loading" ) and self.CL_Items != nil then
			for k, v in ipairs( ents.FindByClass( "sent_xdebr" ) ) do
				if v:GetParent() != self or v:GetSlotP() <= 0 or v:GetSlotI() <= 0 then
					if v:GetParent() == self and v:GetIClass() == "gun" then
						self.CL_Sawed = v:GetSawed()
					end
					continue
				end
				local i, x = v:GetSlotP(), v:GetSlotI()
				if i >= 1 and i <= 4 and x >= 1 and x <= 8 then
					if self.CL_Items[ i ][ x ] != v then
						self.CL_Items[ i ][ x ] = v
					end
				end
			end
		end

		if !xdebr_note and LocalPlayer() == self:GetXDE_OW() then
			xdeshe_ChatMessage( LocalPlayer(), "You can edit the items in the C (context) menu before starting the game.", "ui/hint.wav" )
			xdeshe_ChatMessage( LocalPlayer(), "Even if you are alone or the group is too small, preparations will still be made.,The game will start, and bots will fill any empty slots." )
			xdebr_note = true
		end
	end

	return true
end

function ENT:GetTimer() -- Get timer points
	return 1 -math.Clamp( ( self:GetELerp() -CurTime() )/self:GetETimer(), 0, 1 )
end

function ENT:GetButton( ply ) -- Detect if the player is aiming at the button on the table
	if CLIENT then ply = LocalPlayer() end
	if !IsValid( ply ) or !ply:Alive() or
	( ( SERVER and ( ply:GetEyeTrace().Entity != self or ply:GetEyeTrace().HitPos:Distance( ply:GetShootPos() ) > 128 ) ) or ( CLIENT and !self:BeingLookedAtByLocalPlayer() ) )
	then return nil end
	if !self:IsInGame( ply ) then return nil end

	local pos = self:WorldToLocal( ply:GetEyeTrace().HitPos )
	if pos.z > 37 and pos.z < 37.5 then
		local blx, bly = math.ceil( pos.x/10 ), math.ceil( pos.y/10 )
		if blx == -0 then blx = math.abs( blx ) end if bly == -0 then bly = math.abs( bly ) end
		local but = xdebr_ipos[ blx.."_"..bly ]
		return but, pos.x, pos.y
	end
	return nil
end

function ENT:GetItemPos( i, n ) -- Detect button position
	local pos = xdebr_spoi[ "P"..i.."I"..n ]  if !pos then return nil end
	return Vector( ( pos[ 1 ] -0.5 )*10, ( pos[ 2 ] -0.5 )*10, 38 )
end

function ENT:SetPlayer( i, ply ) -- Set player number "i"
	if !IsValid( ply ) or ( !ply:IsPlayer() and ply:GetClass() != "sent_xdebr" ) then ply = nil
	elseif self.SV_Deads[ i ] and self.SV_Deads[ i ] == 1 then ply = nil end

	if i == 1 then self:SetPlayer1( ply ) elseif i == 2 then ply = self:SetPlayer2( ply )
	elseif i == 3 then self:SetPlayer3( ply ) elseif i == 4 then self:SetPlayer4( ply ) end
end

function ENT:GetPlayer( i ) -- Detect player at position "i"
	local ent = nil
	if i == 1 then ent = self:GetPlayer1() elseif i == 2 then ent = self:GetPlayer2()
	elseif i == 3 then ent = self:GetPlayer3() elseif i == 4 then ent = self:GetPlayer4() end
	if IsValid( ent ) and ( ent:IsPlayer() or ent:GetClass() == "sent_xdebr" ) then
		return ent
	end
	return nil
end

function ENT:BotHate( bo1, bo2, var ) -- Bot hostility signal
	local bot1, bot2 = self.SV_Bots[ bo1 ], self.SV_Bots[ bo2 ]
	if !IsValid( bot1 ) or !IsValid( bot2 ) then return end

	if !bot1.SV_Hates then bot1.SV_Hates = { 0, 0, 0, 0 } end
	if !bot2.SV_Hates then bot2.SV_Hates = { 0, 0, 0, 0 } end

	bot1.SV_Hates[ bo2 ] = math.Clamp( bot1.SV_Hates[ bo2 ] +var, 0, 999 )
end

function ENT:BotAction() -- Bot interaction
	local bot = self:GetPlayer( self:GetTurnP() )
	if !IsValid( bot ) or bot:GetClass() != "sent_xdebr" or self.SV_Cool > CurTime() or self:GetUsing() == "beer"
	or #self.SV_Shells <= 0 or !self.SV_Items[ self:GetTurnP() ] or self.SV_Delay > CurTime() or self:GetShot() then return end
	self.SV_Cool = CurTime() +math.Rand( 0, 0.5 )

	if bot.SV_BRTarget and bot.SV_BRTarget > 0 then
		local ply = self:GetPlayer( bot.SV_BRTarget )
		if !IsValid( ply ) or ply:GetNWInt( "XDEBR_Health" ) <= 0 or ply == bot then
			if self:GetEvent() == "shoot" then bot.SV_BRAction = false
			else bot.SV_BRTarget = nil end
		end
	end
	if self:GetUsing() != "adrenaline" and bot.SV_BRMust then bot.SV_BRMust = nil end

	local w_blanks, w_lives = self:GetShellDead(), self:GetShellLive()
	if w_lives <= 0 or bot.SV_Knowns[ 1 ] == 0 then
		bot.SV_BRWeight = 0 -- 100% chance of shooting oneself
	elseif w_blanks <= 0 or bot.SV_Knowns[ 1 ] == 1 then
		bot.SV_BRWeight = 1 -- 100% chance of shooting others
	else
		local chn = 0
		local kli, kde = self:GetShellLive(), self:GetShellDead()
		for i=1, w_blanks +w_lives do
			local kno = bot.SV_Knowns[ i ]
			if isnumber( kno ) and kno != -1 then
				if kno == 1 and kli > 0 then kli = kli -1
				elseif kno == 0 and kde > 0 then kde = kde -1 end
				chn = chn +kno
			else chn = chn +math.Rand( 0, 1 ) end
		end
		if kli <= 0 then bot.SV_BRWeight = 0 elseif kde <= 0 then bot.SV_BRWeight = 1 -- Current value determined based on previous phone call
		else bot.SV_BRWeight = math.Clamp( chn/( w_blanks +w_lives ), 0, 1 ) end -- Uncertain value, Randomly shoot oneself or others
	end

	local alive = 0
	if bot.SV_BRTarget == nil or bot.SV_BRTarget == 0 then -- Select a target to frame
		local w_targs = { 1, 1, 1, 1 } -- Base weight value is 1
		for i=1, 4 do
			if !IsValid( self:GetPlayer( i ) ) then continue end
			if i == self:GetTurnP() then w_targs[ i ] = 0 continue end -- Ensure not to shoot oneself
			if self:GetPlayer( i ):GetNWInt( "XDEBR_Health" ) > 0 then alive = alive +1 end
			if bot.SV_Hates and bot.SV_Hates[ i ] then
				w_targs[ i ] = w_targs[ i ] +bot.SV_Hates[ i ] -- Add "hate" value
			end

			if self:GetNext() == i then -- The probability of shooting at the next target is reduced, To prevent retaliation
				w_targs[ i ] = w_targs[ i ] -math.Rand( 0, 0.5 )
			elseif self:GetNext( true ) == i then -- The probability of shooting at the previous target is increased, Because it will take a long time to turn around
				w_targs[ i ] = w_targs[ i ] +math.Rand( 0, 0.5 )
			end
			w_targs[ i ] = math.ceil( math.max( 0.1, w_targs[ i ] )*10 ) -- The judgment value is not less than 0.1
		end
		local w_chance = math.Rand( 0, w_targs[ 1 ] +w_targs[ 2 ] +w_targs[ 3 ] +w_targs[ 4 ] )
		local w_target = 0
		for i=1, 4 do
			if w_chance >= w_targs[ i ] and w_targs[ i ] != 0 then
				w_target = i
				w_chance = w_chance -w_targs[ i ]
			elseif w_targs[ i ] != 0 then w_target = i break end
		end
		if w_target > 0 then
			bot.SV_BRTarget = w_target
		end
	end

	if bot.SV_BRMust == nil and bot.SV_BRAction != nil then
		if self:GetEvent() == "action" then self:SetEvent( "shoot" ) return end
		if bot.SV_BRAction == true and bot.SV_BRTarget and bot.SV_BRTarget != 0 then
			self:StartShoot( bot, self:GetPlayer( bot.SV_BRTarget ) )
		else
			self:StartShoot( bot, bot )
		end
		bot.SV_BRWrenched = nil
		bot.SV_BRTarget = nil
		bot.SV_BRAction = nil
		bot.SV_BRWeight = nil
		return
	end

	if self:GetEvent() == "shoot" then
		if bot.SV_BRAction == nil then
			bot.SV_BRAction = bot.SV_BRWeight >= 0.4
		end
		return
	end

	local i_mine, i_other, i_allm = nil, nil, 0
	for i=1, 4 do
		if !istable( self.SV_Items[ i ] ) then continue end
		for k, v in RandomPairs( self.SV_Items[ i ] ) do
			if !v or v == "" or !xdebr_items[ v ] then continue end

			if xdebr_reslot[ i ] == self:GetTurnP() then
				if !istable( i_mine ) then i_mine = {} end
				if !istable( i_mine[ v ] ) then i_mine[ v ] = {} end
				table.insert( i_mine[ v ], { i, k } )
				i_allm = i_allm +1
			else
				if !istable( i_other ) then i_other = {} end
				if !istable( i_other[ v ] ) then i_other[ v ] = {} end
				table.insert( i_other[ v ], { i, k } )
			end
		end
	end
	local full = i_allm >= self:GetMaxItems() -- Inventory is full. , Force item usage.

	local function lookfor( cls, adr )
		if self:GetUsing() == "adrenaline" then
			if bot.SV_BRMust then cls = bot.SV_BRMust end
			if istable( i_other ) and istable( i_other[ cls ] ) then
				for k, v in RandomPairs( i_other[ cls ] ) do
					self:UseItem( v[ 1 ], v[ 2 ] )
					bot.SV_BRMust = nil
					return true
				end
			end
		elseif istable( i_mine ) then
			if adr and istable( i_mine[ "adrenaline" ] ) and istable( i_other ) and istable( i_other[ cls ] ) then
				for k, v in RandomPairs( i_mine[ "adrenaline" ] ) do
					self:UseItem( v[ 1 ], v[ 2 ] )
					bot.SV_BRMust = cls
					return true
				end
			end
			if istable( i_mine[ cls ] ) then
				for k, v in RandomPairs( i_mine[ cls ] ) do
					self:UseItem( v[ 1 ], v[ 2 ] )
					return true
				end
			end
		end
		return false
	end

	if self:GetUsing() == "padlock" then -- Lock is currently in use.
		if IsValid( self:GetPlayer( bot.SV_BRTarget ) ) then
			if self.SV_Locks[ bot.SV_BRTarget ] == 1 then
				for i=1, 4 do
					if i != self:GetTurnP() and self.SV_Locks[ i ] != 1 then
						self:LockPlayer( i )
					end
				end
			else
				self:LockPlayer( bot.SV_BRTarget )
			end
			bot.SV_BRTarget = nil
		end
		return
	end
	
	-- All items: Adrenaline, Beer, Phone, Blood Vial, Blade, Lock, Wrench, Camera, Reversal
	if true then -- Items after using Adrenaline:
		if bot.SV_BRMust then lookfor( bot.SV_BRMust, true ) return end
	end
	if true then -- Prioritize restoring health.
		if bot:GetNWInt( "XDEBR_Health" ) < self:GetTotalHealth() then
			if lookfor( "health", math.random( 1, 5 ) != 1 ) then return end
		end
	end
	if true then -- Use Reversal based on aggro.
		local pre, nex = self:GetNext( true ), self:GetNext( false )
		if alive == 1 and lookfor( "remote", fce ) then return end -- Reversal is ineffective in two-person combat. , Use it immediately to save space.
		if pre and nex and pre != nex and bot.SV_Hates then
			local hap, han = bot.SV_Hates[ pre ], bot.SV_Hates[ nex ]	
			local del = math.abs( hap -han )
			if full or ( hap <= han and ( ( del <= 1 and math.random( 1, 5 ) == 1 ) or del > 1 ) ) then
				local fce = math.random( 1, math.Clamp( math.Round( 5 -del ), 1, 5 ) ) == 1
				if lookfor( "remote", fce ) then return end
			end
		end
	end
	if true then -- Take and use the lock.
		local alo = false
		for k, v in ipairs( self.SV_Locks ) do
			if k != self:GetTurnP() and v == 0 and IsValid( self:GetPlayer( k ) ) then alo = true break end
		end
		if alo and lookfor( "padlock", math.random( 1, 4 ) != 1 ) then return end
	end
	if #self.SV_Shells > 1 and w_lives > 0 and bot.SV_BRWeight != 1 and bot.SV_BRWeight != 0 then local alo = false -- 有电话用电话
		if bot.SV_Knowns then
			for k, v in pairs( bot.SV_Knowns ) do if k != 1 and v == -1 then alo = true break end end
			if alo and bot.SV_Knowns[ 1 ] != -1 and ( self:GetShellLive() >= #self.SV_Shells -1 or self:GetShellDead() >= #self.SV_Shells -1 ) then
				alo = false
			end
		end
		if alo and lookfor( "phone", math.random( 1, 4 ) == 1 ) then return end
	end
	if true then -- Adjust probability and shoot
		if bot.SV_BRWeight > 0.7 or w_blanks <= 0 then
			lookfor( "knife", math.random( 1, 4 ) != 1 ) -- Find a knife, High probability of using adrenaline
			if bot.SV_BRTarget and bot.SV_BRTarget != 0 then
				bot.SV_BRAction = true
			end return
		elseif !bot.SV_BRWrenched and ( bot.SV_BRWeight <= 0 or w_lives <= 0 ) then
			if lookfor( "wrench", math.random( 1, 4 ) != 1 ) then bot.SV_BRAction = nil bot.SV_BRWrenched = true return end -- Determine if the wrench is useful, Use the wrench if available
		end
		-- Prioritize using beer if available, Low probability of using adrenaline
		if w_lives > 0 and bot.SV_BRWeight != 0 and bot.SV_BRWeight != 1 and ( full or bot.SV_BRWeight <= 0.5 ) and lookfor( "beer", math.random( 1, 4 ) == 1 ) then return end
		-- No beer available, Use the camera, Obtain specific bullet type
		if w_lives > 0 and bot.SV_BRWeight != 0 and bot.SV_BRWeight != 1 and ( full or bot.SV_BRWeight <= 0.7 ) and !self.SV_BRWrenched then
			if lookfor( "scanner", math.random( 1, 4 ) == 1 ) or lookfor( "scanner", math.random( 1, 4 ) != 1 ) then return end
		end
		-- Slightly lower probability of hitting the target,Reverse with the wrench,But 1/8 chance of wasting adrenaline
		if !bot.SV_BRWrenched and w_blanks > 0 and ( full or bot.SV_BRWeight < 0.4 ) and lookfor( "wrench", math.random( 1, 8 ) == 1 ) then
			bot.SV_BRWrenched = true  bot.SV_BRAction = true return
		end
		if bot.SV_BRWeight > 0.4 then -- Still uncertain,Randomly shoot others and yourself without using a knife
			if bot.SV_BRTarget and bot.SV_BRTarget != 0 then
				if bot.SV_BRWeight >= 0.5 and ( full or math.random( 1, 3 ) == 1 ) then lookfor( "knife" ) end -- Low probability of gambling with the knife, Misses may occur
				bot.SV_BRAction = true return
			end
		else
			bot.SV_BRAction = false return
		end
	end
end

function ENT:GetTarget( ply ) -- Detect shooting target
	if !IsValid( ply ) or !ply:IsPlayer() then return nil, 0 end
	local dis, tar, aip = -1, 0, ply:GetEyeTrace().HitPos
	for i=1, 4 do
		local pp, _ = LocalToWorld( Vector( 0, 0, 23 ) +self:LocalToWorldAngles( Angle( 0, i*90, 0 ) ):Forward()*64, Angle(), self:GetPos(), Angle() )
		local di2 = pp:Distance( aip )
		if ( dis == -1 or dis > di2 ) then
			tar, dis = i, di2
		end
	end
	return self:GetPlayer( xdebr_reslot[ tar ] ), xdebr_reslot[ tar ]
end

function ENT:IsInGame( ply ) -- Check if the player is in the game. , Returns the player's position if they are in the game, otherwise returns nil.
	for i=1, 4 do
		if self:GetPlayer( i ) != ply or ( ply:GetClass() != "sent_xdebr" and ( !ply:InVehicle() or !ply:Alive() ) ) then continue end
		return i
	end
	return nil
end

function ENT:DealDamage( bo1, bo2, dou ) -- Inflict damage on the target player.
	local ply, tar = self:GetPlayer( bo1 ), self:GetPlayer( bo2 )
	if !IsValid( ply ) or ( !ply:IsPlayer() and ply:GetClass() != "sent_xdebr" ) then return end
	if !IsValid( tar ) or ( !tar:IsPlayer() and tar:GetClass() != "sent_xdebr" ) then return end
	
	local thp = tar:GetNWInt( "XDEBR_Health" )
	tar:SetNWInt( "XDEBR_Health", math.max( 0, thp -1*( dou and 2 or 1 ) ) )
	if IsValid( self.SV_Bots[ bo2 ] ) and self.SV_Bots[ bo2 ] != tar then
		self.SV_Bots[ bo2 ]:SetNWInt( "XDEBR_Health", tar:GetNWInt( "XDEBR_Health" ) )
	end
	if tar:GetNWInt( "XDEBR_Health" ) <= 0 then self:KillPlayer( bo2, dou and 2 or 1, ply:IsPlayer() and ply or nil )
	else tar:EmitSound( "player/damage"..math.random( 1, 3 )..".wav", 75, math.random( 95, 105 ), 0.8, CHAN_VOICE ) end
end

function ENT:KillPlayer( i, dmg, atk ) -- Kill the player.
	local ply, bot = self:GetPlayer( i ), self.SV_Bots[ i ]
	local hum = IsValid( ply ) and ply != bot and ply:IsPlayer()

	if !self.SV_Deads[ i ] then self.SV_Deads[ i ] = { 0, 0, 0, 0 } end
	self.SV_Deads[ i ] = 1  local a = xdebr_reslot[ i ]
	if IsValid( self.SV_Seats[ a ] ) then
		self.SV_Seats[ a ]:SetColor( Color( 255, 64, 64 ) )
		if IsValid( self.SV_Seats[ a ] ) then
			local seat = self.SV_Seats[ a ].XDE_Seat
			if IsValid( seat ) then seat:SetNotSolid( true ) end
		end
	end
	
	local rag = xdeshe_BecomeRagdoll( hum and ply or bot )
	if IsValid( rag ) then
		rag:EmitSound( "ambient/voices/citizen_beaten"..math.random( 1, 5 )..".wav", 75, math.random( 95, 105 ), 0.8, CHAN_VOICE )
		if hum then
			ply:ExitVehicle()
			hook.Run( "PlayerDeath", ply, self, ( IsValid( atk ) and atk != ply ) and atk or self )
			if IsValid( self.Gun ) then ply:SpectateEntity( self.Gun ) end
		end
		if IsValid( self.Gun ) then
			local tak = DamageInfo()
			tak:SetDamage( 1000*dmg )
			tak:SetDamagePosition( self:LocalToWorld( Vector( 0, 0, 52 ) +Angle( 0, i*90 +90, 0 ):Right()*64 ) )
			tak:SetDamageForce( self.Gun:GetForward()*8192 ) -- If you keep showing off, I'll make you die flying.
			tak:SetDamageType( DMG_BUCKSHOT )
			tak:SetAttacker( ( IsValid( atk ) and atk != ply ) and atk or self )
			tak:SetInflictor( self )
			rag:TakeDamageInfo( tak )
			rag:GetPhysicsObject():AddVelocity( ( rag:WorldSpaceCenter() -self.Gun:WorldSpaceCenter() ):GetNormalized()*512*dmg )
		end
		self:DeleteOnRemove( rag ) timer.Simple( 10, function() if IsValid( rag ) then rag:Fire( "FadeAndRemove" ) end end )
	end
	if IsValid( bot ) then bot:Remove() end self:SetPlayer( i, nil )
end

function ENT:StartShoot( ply, tar ) -- The player fires a shot.
	if self:GetEvent() != "shoot" or self:GetShot() or !IsValid( tar ) or !IsValid( ply ) then return end
	local slp, slt = xdebr_reslot[ self:IsInGame( ply ) ], xdebr_reslot[ self:IsInGame( tar ) ]
	local bo1, bo2 = self:IsInGame( ply ), self:IsInGame( tar )
	if !slp or !slt then return end
	ply.SV_BRTarget = nil ply.SV_BRAction = nil ply.SV_BRWeight = nil
	self:SetShot( true )
	local pp = ( Vector( 0, 0, 40 ) -Angle( 0, -90 +slp*90, 0 ):Right()*36 )
	local p1 = self:LocalToWorld( pp )
	local p2 = self:LocalToWorld( Vector( 0, 0, 48 ) +Angle( 0, slt*90 +90, 0 ):Right()*64 )
	local aa = ( p2 -p1 ):Angle()

	self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_boltback.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
	self:MoveGun( pp, self:WorldToLocalAngles( aa ), 0.3 )
	self:SetETimer( 3 )
	local shot = self.SV_Shells[ 1 ]

	for i=1, 4 do
		if IsValid( self.SV_Bots[ i ] ) and istable( self.SV_Bots[ i ].SV_Knowns ) then
			table.remove( self.SV_Bots[ i ].SV_Knowns, 1 )
		end
	end

	timer.Create( "["..self:EntIndex().."]xdebr_shoot", 1, 1, function()
		if IsValid( self ) and IsValid( self.Gun ) and isnumber( shot ) then
			local ply, tar, dou = self:GetPlayer( bo1 ), self:GetPlayer( bo2 ), self.Gun:GetSawed()

			if shot == 1 then
				local att = self.Gun:GetAttachment( 1 )  local Mag = dou and 2 or 1
				xdeshe_BroadEffect( "xdeshe_shotgun", {
					Origin = att.Pos,
					Normal = self.Gun:GetForward(),
					Start = p2,
					Magnitude = Mag,
				} )
				sound.Play( self:GetAltModel() and "weapons/shotgun/gunfire/shotgun_fire_1.wav" or "weapons/shotgun_chrome/gunfire/shotgun_fire_1.wav", att.Pos, 75, 100 -Mag*( self:GetAltModel() and 10 or 20 ), 0.9 )
				util.ScreenShake( att.Pos, 4*Mag, 4*Mag, 0.5*Mag, 128 ) self:DealDamage( bo1, bo2, dou )
				if IsValid( tar ) and tar:IsPlayer() and tar:GetNWInt( "XDEBR_Health" ) > 0 then
					tar:ScreenFade( SCREENFADE.IN, Color( 192*( dou and 1 or 0.5 ), 0, 0, 192 ), 0.5, 0.5*( dou and 2 or 1 ) )
				end
				self:MoveGun( pp +VectorRand():GetNormalized()*2, self:WorldToLocalAngles( aa -Angle( 0, math.Rand( -3, 3 ), math.Rand( -3, 3 ) ) ), 0.1 )
				self:SetShellLive( math.max( 0, self:GetShellLive() -1 ) )

				if bo1 != bo2 then
					self:BotHate( bo1, bo2, math.Rand( -1, 0 )*( dou and 1.5 or 1 ) ) -- Hit , Shooter's aggro decreases
					self:BotHate( bo2, bo1, math.Rand( 0.5, 1 )*( dou and 2 or 1 ) ) -- Hit , Target's aggro increases
				end
			else
				self:EmitSound( "weapons/shotgun/shotgun_empty.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
				if IsValid( tar ) and ply == tar then
					self.SV_ImFine = true
				end
				self:MoveGun( pp -VectorRand():GetNormalized()/2, self:WorldToLocalAngles( aa ), 0.1 )
				self:SetShellDead( math.max( 0, self:GetShellDead() -1 ) )

				if bo1 != bo2 then
					self:BotHate( bo1, bo2, math.Rand( 0, 1 )*( dou and 1.5 or 1 ) ) -- Miss , Shooter's aggro increases
					self:BotHate( bo2, bo1, math.Rand( 0, 0.5 )*( dou and 1.5 or 1 ) ) -- Miss , Target's aggro increases
				end
			end

			timer.Simple( 0.1, function()
				if IsValid( self ) and IsValid( self.Gun ) then
					self:MoveGun( pp, self:WorldToLocalAngles( aa ), 0.2 )
				end
			end )

			local sht = shot == 1
			timer.Simple( 0.9, function()
				if IsValid( self ) and IsValid( self.Gun ) then
					self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_boltback.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
					local att = self.Gun:GetAttachment( 2 )
					xdeshe_BroadEffect( "xdeshe_shell", {
						Origin = att.Pos +att.Ang:Right() -att.Ang:Up()*4,
						Normal = att.Ang:Right(),
						Angles = self.Gun:GetAngles(),
						Magnitude = sht and 1 or 2,
					} )
					self:MoveGun( pp +Vector( 8, 0, 0 ), self:WorldToLocalAngles( aa +Angle( 16, math.Rand( -4, 4 ), 0 ) ), 0.2 )
				end
			end )
			timer.Simple( 1.2, function()
				if IsValid( self ) and IsValid( self.Gun ) then
					self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_boltforward.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
					self:MoveGun( pp, self:WorldToLocalAngles( aa ), 0.3 )
					self.Gun:SetSawed( false )
				end
			end )

			table.remove( self.SV_Shells, 1 )
		end
	end )
end

function ENT:UseItem( tur, ite ) -- Use an item.
	local item = self.SV_Items[ tur ][ ite ]
	if !tur or !item or item == "" or self.SV_Delay > CurTime() then return end
	if ( self:GetUsing() == "" and xdebr_reslot[ self:GetTurnP() ] != tur ) or ( self:GetUsing() == "adrenaline" and ( item == "adrenaline" or xdebr_reslot[ self:GetTurnP() ] == tur ) ) then
		if IsValid( self:GetPlayer( self:GetTurnP() ) ) then
			self:GetPlayer( self:GetTurnP() ):EmitSound( "common/wpn_denyselect.wav", 60, 100, 0.6, CHAN_AUTO )
		end
		return
	end
	if item == "knife" and ( !IsValid( self.Gun ) or self.Gun:GetSawed() ) then return end
	local slot = xdebr_reslot[ self:GetTurnP() ]
	if self:GetUsing() == "adrenaline" then -- Steal my stuff. , Add hatred
		self:BotHate( tur, xdebr_reslot[ self:GetTurnP() ], math.Rand( 0, 1 ) )
	end
	self:SetUsing( "" )

	for k, v in ipairs( ents.FindByClass( "sent_xdebr" ) ) do
		if v:GetParent() != self or v:GetSlotP() != tur or v:GetSlotI() != ite then
			continue
		end
		--v:EmitSound( "weapons/adrenaline/adrenaline_deploy_1.wav", 70, math.random( 95, 105 ), 0.6, CHAN_ITEM )

		local pp = ( Vector( 0, 0, 44 ) -Angle( 0, -90 +slot*90, 0 ):Right()*49 )
		v:MoveTo( self:LocalToWorld( pp ), v:GetAngles(), 0.3 )
		timer.Simple( 0.5, function()
			if IsValid( self ) and IsValid( v ) and IsValid( self.Gun ) then
				local dat, uni, cur, bot = xdebr_items[ item ], nil, self:GetPlayer( self:GetTurnP() ), self.SV_Bots[ self:GetTurnP() ]
				if istable( dat ) then
					if dat.Sound then
						v:EmitSound( dat.Sound, 70, math.random( 95, 105 ), 0.6, CHAN_ITEM )
					end

					if item == "knife" then
						self.Gun:SetSawed( true )
					elseif item == "remote" then
						local pre, nex = self:GetNext( true ), self:GetNext( false )
						if pre and nex and pre != nex then
							self:BotHate( pre, self:GetTurnP(), math.Rand( -1, -0.5 ) ) -- Turning towards me: , Hate decreases
							self:BotHate( nex, self:GetTurnP(), math.Rand( 0.5, 2 ) ) -- Turning away from me: , Hate increases
						end
						self:SetTurnD( !self:GetTurnD() )
					elseif item == "wrench" then
						local shot = self.SV_Shells[ 1 ]
						if isnumber( shot ) then
							for k, v in pairs( self.SV_Bots ) do
								if IsValid( v ) and v.SV_Knowns and isnumber( v.SV_Knowns[ 1 ] ) and v.SV_Knowns[ 1 ] != -1 then
									if self:GetShellDead() <= 0 then v.SV_Knowns[ 1 ] = 1
									elseif self:GetShellLive() <= 0 then v.SV_Knowns[ 1 ] = 0
									elseif v.SV_Knowns[ 1 ] == 1 then v.SV_Knowns[ 1 ] = 0
									elseif v.SV_Knowns[ 1 ] == 0 then v.SV_Knowns[ 1 ] = 1 end
								end
							end
							if shot == 1 then
								self:SetShellDead( math.max( 0, self:GetShellDead() +1 ) )
								self:SetShellLive( math.max( 0, self:GetShellLive() -1 ) )
								self.SV_Shells[ 1 ] = 0
							else
								self:SetShellDead( math.max( 0, self:GetShellDead() -1 ) )
								self:SetShellLive( math.max( 0, self:GetShellLive() +1 ) )
								self.SV_Shells[ 1 ] = 1
							end
						end
					elseif item == "scanner" then
						local shot = self.SV_Shells[ 1 ]
						if isnumber( shot ) then
							uni = "The current shell is a: "..( self.SV_Shells[ 1 ] == 1 and "Live round!" or "Blank round!" )
						end
						if IsValid( bot ) and bot.SV_Knowns then
							bot.SV_Knowns[ 1 ] = shot
						end
					elseif item == "health" then
						if IsValid( cur ) then
							cur:SetNWInt( "XDEBR_Health", math.min( self:GetTotalHealth(), cur:GetNWInt( "XDEBR_Health" ) +1 ) )
							if IsValid( bot ) and bot != cur then
								bot:SetNWInt( "XDEBR_Health", cur:GetNWInt( "XDEBR_Health" ) )
							end
						end
					elseif item == "phone" then
						if #self.SV_Shells <= 1 then
							uni = "Simply unbelievable..."
						else
							local num, typ, ist = 0, false, ""
							for k, v in RandomPairs( self.SV_Shells ) do
								if IsValid( bot ) and bot.SV_Knowns and bot.SV_Knowns[ k ] and bot.SV_Knowns[ k ] != -1 then continue end
								if k != 1 then num, typ = k, v == 1 break end
							end

							if num == 0 then
								uni = "This is incredible..."
							else
								if num == 2 then ist = "Second shell" elseif num == 3 then ist = "Third shell" else ist = num.." Shot" end
								uni = "The "..ist.." is "..( typ and "Live!" or "Blank!" )

								if IsValid( bot ) and bot.SV_Knowns then bot.SV_Knowns[ num ] = typ and 1 or 0 end
							end
						end
					elseif item == "adrenaline" then
						local alo = false
						if self.SV_Items then
							for k, v in pairs( self.SV_Items ) do
								if k == self:GetTurnP() or alo then continue end
								for i=1, 8 do
									if self.SV_Items[ k ][ i ] != "" and self.SV_Items[ k ][ i ] != "adrenaline" then
										if self.SV_Items[ k ][ i ] == "knife" and IsValid( self.Gun ) and self.Gun:GetSawed() then
											continue
										end
										self:SetUsing( "adrenaline" )
										alo = true
										break
									end
								end
							end
						end
						uni = alo and "Taking an item from someone else and using it." or "There's nothing here for you to steal."
					elseif item == "beer" then
						self:SetUsing( "beer" ) self.SV_Delay = CurTime() +1
						local i = xdebr_reslot[ self:GetTurnP() ]
						local pp = Vector( 0, 0, 38 ) -Angle( 0, -90 +i*90, 0 ):Right()*52
						local aa = Angle( 0, -90 +i*90, 90 )
						self:MoveGun( Vector( 0, 0, 36 ) -Angle( 0, -90 +i*90, 0 ):Right()*52, Angle( -30, -90 +i*90, 0 ), 0.25 )

						local sht = self.SV_Shells[ 1 ]
						timer.Simple( 0.3, function()
							if IsValid( self ) and IsValid( self.Gun ) then
								self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_boltback.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
								if isnumber( sht ) then
									local att = self.Gun:GetAttachment( 2 )
									xdeshe_BroadEffect( "xdeshe_shell", {
										Origin = att.Pos +att.Ang:Right() -att.Ang:Up()*4,
										Normal = att.Ang:Right(),
										Angles = self.Gun:GetAngles(),
										Magnitude = sht == 1 and 1 or 2,
									} )
									if sht == 1 then
										self:SetShellLive( math.max( 0, self:GetShellLive() -1 ) )
									else
										self:SetShellDead( math.max( 0, self:GetShellDead() -1 ) )
									end
									table.remove( self.SV_Shells, 1 )
								end
								self:MoveGun( pp +Vector( 4, 0, 0 ), Angle( -30, -90 +i*90, 0 ) +Angle( 8, math.Rand( -2, 2 ), 0 ), 0.2 )
							end
						end )
						timer.Simple( 0.6, function()
							if IsValid( self ) and IsValid( self.Gun ) then
								self:EmitSound( "weapons/auto_shotgun/gunother/autoshotgun_boltforward.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
								self:MoveGun( pp, aa, 0.3 )
							end
						end )
						timer.Simple( 0.9, function()
							if IsValid( self ) then
								self:SetUsing( "" )
								if #self.SV_Shells <= 0 then
									self:SetEvent( "loading" )
								end
							end
						end )
					elseif item == "padlock" then
						local alo = false
						for k, v in ipairs( self.SV_Locks ) do
							if k != self:GetTurnP() and v == 0 and IsValid( self:GetPlayer( k ) ) then alo = true break end
						end
						if alo then
							self:SetUsing( "padlock" ) self.SV_Delay = CurTime() +0.5
							uni = "Choose a player and handcuff him."
							if cur != bot then
								net.Start( "xdeshe_S2C_BRLock" )
								net.WriteEntity( self )
								net.WriteString( table.concat( self.SV_Locks, "" ) )
								net.Send( cur )
							end
						else uni = "This spot is empty, man!" end
					end

					local nick = IsValid( cur ) and cur:Nick() or "Someone"
					for m, n in ipairs( player.GetAll() ) do
						if !IsValid( n ) or n:IsBot() or n:GetPos():Distance( self:GetPos() ) > 128 then
							continue
						end
						net.Start( "xdeshe_S2C_BRMessage" )
						net.WriteEntity( self )
						if n == cur then
							net.WriteString( uni or "Used "..( xdebr_items[ item ].Name ) )
						else
							net.WriteString( nick.." Used "..( xdebr_items[ item ].Name ) )
						end
						net.Send( n )
					end
				end
				v:Remove()
			end
		end )
		break
	end
	self.SV_Delay = CurTime() +0.51
	self.SV_Items[ tur ][ ite ] = ""
end

function ENT:LockPlayer( i )
	if self:GetUsing() != "padlock" or self.SV_Delay > CurTime() then return end
	local ply, tar = self:GetPlayer( self:GetTurnP() ), self:GetPlayer( i )
	if !IsValid( ply ) or !IsValid( tar ) then return end
	self:BotHate( i, self:GetTurnP(), math.Rand( 0.5, 2 ) ) -- The person who was locked up will harbor resentment. , They'll find out sooner or later anyway.

	if !isnumber( self.SV_Locks[ i ] ) or self.SV_Locks[ i ] == 1 or ply == tar then
		ply:EmitSound( "common/wpn_denyselect.wav", 60, 100, 0.6, CHAN_AUTO )
	else
		ply:EmitSound( "npc/turret_floor/click1.wav", 75, math.random( 95, 105 ), 0.6, CHAN_WEAPON )
		self:SetUsing( "" )
		self.SV_Locks[ i ] = 1

		if ply:IsPlayer() and !ply:IsBot() then
			net.Start( "xdeshe_S2C_BRMessage" )
			net.WriteEntity( self )
			net.WriteString( "locked "..tar:Nick() )
			net.Send( ply )
		end
	end
end

if true then -- Entity "sent_xdebr"
    local SENT          = {}
    SENT.PrintName 		= ""
    SENT.Base 			= "base_gmodentity"
    SENT.Spawnable 		= false
    SENT.RenderGroup 	= RENDERGROUP_OPAQUE
	SENT.AutomaticFrameAdvance = true

	SENT.PosFrom 		= nil
	SENT.PosTo 			= nil
	SENT.AngFrom 		= nil
	SENT.AngTo 			= nil
	SENT.MoveSpeed 		= 0
	SENT.MoveTimer 		= 0

    function SENT:Initialize()
        self:SetMoveType( MOVETYPE_NONE )
		self:SetNotSolid( true )
    end

	function SENT:SetupDataTables()
		self:NetworkVar( "Vector", 0, "PlayerColor" )
		self:NetworkVar( "String", 0, "Nick" )
		self:NetworkVar( "String", 1, "IClass" )
		self:NetworkVar( "Int", 0, "SlotP" )
		self:NetworkVar( "Int", 1, "SlotI" )
		self:NetworkVar( "Bool", 0, "Sawed" )
	end

	function SENT:GetPlayerColor() return self:GetPlayerColor() end
	function SENT:Nick() return self:GetNick() end

	function SENT:MoveTo( pos, ang, spd )
		self:NextThink( CurTime() )
		self.PosFrom, self.AngFrom = self:GetPos(), self:GetAngles()
		self.PosTo, self.AngTo = pos, ang
		self.MoveTimer, self.MoveSpeed = CurTime() +spd, spd
	end

	function SENT:StopMove()
		self:NextThink( CurTime() )
		self.PosTo, self.AngTo, self.MoveSpeed, self.MoveTimer = nil, nil, 0, 0
	end

	function SENT:Think()
		if CLIENT then return end

		if self.MoveSpeed > 0 and self.MoveTimer > 0 and ( self.PosTo or self.AngTo ) then
			local per = 1 -math.Clamp( ( self.MoveTimer -CurTime() )/self.MoveSpeed, 0, 1 )
			if per >= 1 then
				if self.PosTo then self:SetPos( self.PosTo ) end
				if self.AngTo then self:SetAngles( self.AngTo ) end
				self:StopMove()
			else
				if self.PosTo then self:SetPos( LerpVector( per, self.PosFrom, self.PosTo ) ) end
				if self.AngTo then self:SetAngles( LerpAngle( per, self.AngFrom, self.AngTo ) ) end
			end
			self:NextThink( CurTime() )
		else
			self:NextThink( CurTime() +1 )
		end

		return true
	end

    function SENT:OnDuplicated() SafeRemoveEntity( self ) end
    function SENT:OnRestore() if SERVER then SafeRemoveEntity( self ) end end

	function SENT:Draw()
		if self:GetSawed() then
			local clf, clb = self:GetForward(), -self:GetForward()
			local alt = self:GetModel() == "models/w_models/weapons/w_shotgun.mdl" and 12.5 or 13
			local cl1 = clb:Dot( self:LocalToWorld( Vector( alt, 0, 0 ) ) )
			local cl2 = clf:Dot( self:LocalToWorld( Vector( alt, 0, 0 ) ) )

			local clipping = render.EnableClipping( true )
			render.PushCustomClipPlane( clb, cl1 )
			self:DrawModel()

			render.CullMode( MATERIAL_CULLMODE_CW )
			self:DrawModel()
			render.CullMode( MATERIAL_CULLMODE_CCW )

			render.PopCustomClipPlane()
			render.EnableClipping( clipping )
		else
			self:DrawModel()
		end
	end

    scripted_ents.Register( SENT, "sent_xdebr" )
end

if SERVER then
	hook.Add( "KeyPress", "xdebr_kp", function( ply, key )
		local veh = ply:GetVehicle()
		if ply:Alive() and IsValid( veh ) and veh:GetClass() == "prop_vehicle_prisoner_pod"
		and IsValid( veh:GetParent() ) and IsValid( veh:GetParent():GetParent() ) and veh:GetParent():GetParent():GetClass() == "sent_she_roulette" then
			local self = veh:GetParent():GetParent()  local slot = xdebr_reslot[ self:IsInGame( ply ) ]
			if self.SV_Delay <= CurTime() and self.SV_Cool <= CurTime() and slot and key == IN_ATTACK then
				local aa, bb, cc = self:GetButton( ply )
				
				if self:GetUsing() != "padlock" then
					if ( self:GetUsing() == "" or self:GetUsing() == "adrenaline" ) then
						if aa and self:GetEvent() == "lobby" and aa == "P"..slot.."S" then
							ply:EmitSound( ply:GetNWBool( "XDEBR_Ready" ) and "buttons/button16.wav" or "buttons/button15.wav", 70, 100, 0.6, CHAN_AUTO )
							ply:SetNWBool( "XDEBR_Ready", !ply:GetNWBool( "XDEBR_Ready" ) )
							self.SV_Cool = CurTime() +0.2
						elseif self:GetEvent() == "action" then
							if aa == "P"..slot.."S" and self:GetUsing() != "adrenaline" then
								if xdebr_reslot[ self:GetTurnP() ] == slot then
									self:SetEvent( "shoot" )
									self.SV_Cool = CurTime() +0.5
								end
							elseif aa then
								local str = string.Explode( "", aa )
								self:UseItem( tonumber( str[ 2 ] ), tonumber( str[ 4 ] ), slot )
							end
						elseif self:GetEvent() == "shoot" and xdebr_reslot[ self:GetTurnP() ] == slot then
							local tar, slo = self:GetTarget( ply )
							if IsValid( tar ) and !self:GetShot() then
								self:StartShoot( ply, tar )
							end
						end
					end
				else
					local tar, slo = self:GetTarget( ply )
					if IsValid( tar ) then self:LockPlayer( slo ) end
				end
			end
		end
	end )
	hook.Add( "CanEditVariable", "xdebr_cev", function( ent, ply )
		if IsValid( ent ) and ent:GetClass() == "sent_she_roulette" and ent:GetEvent() != "lobby" then
			return false
		end
	end )

	util.AddNetworkString( "xdeshe_S2C_BRMessage" ) util.AddNetworkString( "xdeshe_S2C_BRLock" )
	return
end

hook.Add( "EntityEmitSound", "xdebr_ems", function( t )
	if IsValid( t.Entity ) and t.Entity.XDEBR_Shell then -- Fixes the issue of the endless friction sound playing when the bullet casings fall to the ground.
		if t.OriginalSoundName and ( t.OriginalSoundName == "physics/plastic/plastic_box_scrape_smooth_loop1.wav"
		or t.OriginalSoundName == "physics/plastic/plastic_box_scrape_rough_loop1.wav" ) then
			return false
		end
	end
end )

net.Receive( "xdeshe_S2C_BRMessage", function()
	local ent, mes = net.ReadEntity(), net.ReadString()
	if IsValid( ent ) then
		ent.CL_Message = mes
		ent.CL_Locks = {}
	end
end )
net.Receive( "xdeshe_S2C_BRLock", function()
	local ent, mes = net.ReadEntity(), net.ReadString()
	if IsValid( ent ) then
		ent.CL_Locks = {}
		local str = string.Explode( "", mes )
		for i=1, 4 do
			ent.CL_Locks[ i ] = ( str[ i ] and str[ i ] == "0" ) and 0 or 1
		end
	end
end )

local Mat_Ring, Mat_Arrow, Mat_Shiny = xdeshe_OnceMat( "xdeedited/wheel_ring" ), xdeshe_OnceMat( "widgets/arrow.png" ), xdeshe_OnceMat( "models/shiny" )
local Places = { { 0, 0 }, { 10, 0 }, { 20, 0 }, { 30, 0 }, { 0, 10 }, { 10, 10 }, { 20, 10 }, { 30, 10 } }

function ENT:Draw()
	self:DrawModel()
	local pos, ang = LocalToWorld( Vector( 0, 0, 37.5 ), Angle( 0, 0, 0 ), self:GetPos(), self:GetAngles() )
	local scale, eve = 0.025, self:GetEvent()
	local cps, cpa = EyePos(), EyeAngles()
	local alp = math.Clamp( 1 -( EyePos():Distance( pos ) -96 )/144, 0, 1 )
	if alp <= 0 then return end
	local bol = LocalPlayer():GetNWBool( "XDEBR_Ready" )

	local function MyTurn( i )
		return self:IsInGame( LocalPlayer() ) == self:GetTurnP() and ( !i or self:IsInGame( LocalPlayer() ) == i )
	end

	if eve != "finish" then -- All the labels and buttons on the table
		local aa, bb, cc = self:GetButton()

		cam.Start3D2D( pos, ang, scale )
			for i=4, 7 do
				if i -3 > self:GetMaxPlayers() then continue end
				local a, alo = xdebr_reslot[ i-3 ] +3, false
				local px, py = math.sin( math.rad( 90*a ) ), math.cos( math.rad( 90*a ) )
				if eve != "lobby" then

					for x=1, 8 do -- Prop buttons
						if x > self:GetMaxItems() then break end
						local pps, bus = Places[ x ], "P"..( a-3 ).."I"..tostring( x )
						local al4 = istable( self.CL_Items ) and IsValid( self.CL_Items[ a-3 ][ x ] )
						local als = al4 and self.CL_Items[ a-3 ][ x ]:GetIClass() == "knife" and self.CL_Sawed

						if eve == "starting" then
							surface.SetDrawColor( 255, 64, 0 )
						elseif eve == "action" and self:GetUsing() == "adrenaline" then
							if self:IsInGame( LocalPlayer() ) == self:GetTurnP() then -- Your own props will be blacked out first.
								if self:IsInGame( LocalPlayer() ) == i-3 or ( al4 and self.CL_Items[ a-3 ][ x ]:GetIClass() == "adrenaline" ) or als then
									surface.SetDrawColor( al4 and Color( 255, 255, 0 ) or Color( 255, 64, 0 ) )
								else
									surface.SetDrawColor( al4 and ( aa == bus and Color( 0, 192, 255 ) or Color( 255, 255, 255 ) ) or Color( 255, 64, 0 ) )
								end
							else
								surface.SetDrawColor( al4 and Color( 255, 255, 0 ) or Color( 255, 64, 0 ) )
							end
						elseif eve == "loading" or eve == "shoot" or !MyTurn( i-3 ) or als then
							surface.SetDrawColor( al4 and Color( 255, 255, 0 ) or Color( 255, 64, 0 ) )
						elseif eve == "action" then
							surface.SetDrawColor( al4 and ( aa == bus and Color( 0, 192, 255 ) or Color( 255, 255, 255 ) ) or Color( 255, 64, 0 ) )
						end
						
						if a%2 == 0 then
							local col = surface.GetDrawColor()
							surface.SetDrawColor( col.r, col.g, col.b, 255*alp )
							surface.DrawOutlinedRect( ( -20 -px*30 +( a == 6 and 30-pps[ 1 ] or pps[ 1 ] ) )/scale, ( -10 -py*30 +( a == 6 and 10-pps[ 2 ] or pps[ 2 ] ) )/scale, 10/scale, 10/scale, 4 )
							
							surface.SetDrawColor( col.r, col.g, col.b, 32*alp )
							surface.DrawRect( ( -19.5 -px*30 +( a == 6 and 30-pps[ 1 ] or pps[ 1 ] ) )/scale, ( -9.5 -py*30 +( a == 6 and 10-pps[ 2 ] or pps[ 2 ] ) )/scale, 9/scale, 9/scale )
						else
							local col = surface.GetDrawColor()
							surface.SetDrawColor( col.r, col.g, col.b, 255*alp )
							surface.DrawOutlinedRect( ( -10 -px*30 +( a == 7 and 10-pps[ 2 ] or pps[ 2 ] ) )/scale, ( 10 -py*30 -( a == 7 and 30-pps[ 1 ] or pps[ 1 ] ) )/scale, 10/scale, 10/scale, 4 )
							
							surface.SetDrawColor( col.r, col.g, col.b, 32*alp )
							surface.DrawRect( ( -9.5 -px*30 +( a == 7 and 10-pps[ 2 ] or pps[ 2 ] ) )/scale, ( 10.5 -py*30 -( a == 7 and 30-pps[ 1 ] or pps[ 1 ] ) )/scale, 9/scale, 9/scale )
						end
					end
				end

				if self:GetPlayer( i -3 ) == LocalPlayer() and eve != "starting" and eve != "loading" and eve != "shoot" then -- Shoot button
					surface.SetDrawColor( Color( 255, 255, 255, 255*alp ) ) local alo = true
					if eve == "action" and !MyTurn( i-3 ) then alo = false end
					if alo and self:GetUsing() == "" then
						if aa == "P"..( a-3 ).."S" then
							if eve == "lobby" then
								surface.SetDrawColor( !bol and Color( 0, 255, 0, 255*alp ) or Color( 255, 0, 0, 255*alp ) )
							elseif eve == "action" and MyTurn( i -3 ) then
								surface.SetDrawColor( Color( 0, 128, 255, 255*alp ) )
							end
						end
						if a%2 == 0 then
							surface.DrawOutlinedRect( ( -12.5 -px*30 )/scale, ( -py*45 -2.5 )/scale, 25/scale, 5/scale, 8 )
						else
							surface.DrawOutlinedRect( ( -2.5 -px*45 )/scale, ( -py*45 -12.5 )/scale, 5/scale, 25/scale, 8 )
						end
					end
				end
			end
			if eve != "starting" and eve != "loading" then
				for i=1, 4 do
					local a = xdebr_reslot[ i ]
					if self:GetMaxPlayers() < a or LocalPlayer() != self:GetPlayer( a ) then continue end
					local pos, ang = LocalToWorld( Vector( 0, 0, 37.5 ) +Angle( 0, i*90, 0 ):Forward()*45, Angle( 0, 90 +i*90, 0 ), self:GetPos(), self:GetAngles() )
					local tx, cl = "", Color( 255, 255, 255 )

					if eve == "lobby" then
						tx, cl = bol and "Ready" or "Not Ready", bol and Color( 0, 255, 0 ) or Color( 255, 0, 0 )
					elseif eve == "action" and MyTurn( a ) and self:GetUsing() == "" then
						tx, cl = "Shoot", Color( 255, 255, 255 )
					end

					cam.Start3D2D( pos, ang, scale )
						draw.SimpleTextOutlined( tx, "xdeshe_Font7", 0, 0, Color( cl.r, cl.g, cl.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )
					cam.End3D2D()
				end
			end

			if self:IsInGame( LocalPlayer() ) then -- Cursor button
				local pos = self:WorldToLocal( LocalPlayer():GetEyeTrace().HitPos )
				if pos.z > 37 and pos.z < 37.5 then
					surface.DrawCircle( pos.x/scale, -pos.y/scale, 48, 255, 255, 255, alp*255 )
					surface.DrawCircle( pos.x/scale, -pos.y/scale, 24, 255, 255, 255, alp*255 )
				end
			end

			local col = ( self:GetPlayer( self:GetTurnP() ) == LocalPlayer() and Color( 0, 192, 255 ) or Color( 255, 192, 0 ) )
			surface.SetMaterial( Mat_Ring ) -- Spin the wheel
			surface.SetDrawColor( col.r, col.g, col.b, 192*alp*( eve == "shoot" and 0.5 or 1 ) )
			if eve == "loading" or eve == "action" or eve == "shoot" then
				surface.DrawTexturedRectRotated( 0, 0, 42/scale, 42/scale, ( self:GetTurnD() and -1 or 1 )*SysTime()*10 )
			end

			if ( self:GetUsing() == "padlock" or ( eve == "shoot" and self:GetETimer() <= 0 ) ) and IsValid( self:GetPlayer( self:GetTurnP() ) ) then
				local ply = self:GetPlayer( self:GetTurnP() )
				local tar, slo = self:GetTarget( ply )
				if ply:IsPlayer() and IsValid( tar ) and slo then
					local tar, slo = self:GetTarget( ply )
					if self:GetUsing() == "padlock" then
						if self.CL_Locks[ slo ] and self.CL_Locks[ slo ] == 1 then col = Color( 255, 192, 0 ) end
						self.CL_Message = "Choose a person and handcuff them: "..tar:Nick()
					end
					local tab = { 3, 1, 2, 4 }  slo = tab[ slo ]

					surface.SetMaterial( Mat_Arrow ) -- Aiming arrow
					surface.SetDrawColor( col.r, col.g, col.b, 192*alp )
					surface.DrawTexturedRectRotated( 0, 0, 8/scale, 32/scale, slo*90 )
				end
			end
		cam.End3D2D()

		if eve == "action" and self.CL_Items != nil then local info = true
			for i=1, 4 do
				if !info then continue end
				for x=1, 8 do
					if IsValid( self.CL_Items[ i ][ x ] ) then
						local item = self.CL_Items[ i ][ x ]
						if aa != "P"..item:GetSlotP().."I"..item:GetSlotI() then continue end
						local icls = item:GetIClass()
						local col = ( !MyTurn( xdebr_reslot[ i ] ) and Color( 255, 128, 0 ) or Color( 0, 192, 255 ) )
						if self:GetUsing() == "adrenaline" then
							if self:IsInGame( LocalPlayer() ) == self:GetTurnP() then
								if self:IsInGame( LocalPlayer() ) != xdebr_reslot[ i ] and item:GetIClass() != "adrenaline" then
									col = Color( 0, 192, 255 )
								else
									col = Color( 255, 128, 0 )
								end
							else
								col = Color( 255, 128, 0 )
							end
						end
						if self.CL_Sawed and item:GetIClass() == "knife" then col = Color( 255, 128, 0 ) end

						render.SuppressEngineLighting( true )
						render.SetBlend( 0.2 +0.2*math.sin( SysTime()*4 ) ) render.SetColorModulation( col.r/255, col.g/255, col.b/255 )
						render.MaterialOverride( Mat_Shiny )
						item:DrawModel()
						render.SetBlend( 1 ) render.MaterialOverride() render.SetColorModulation( 1, 1, 1 )
						render.SuppressEngineLighting( false )

						cam.Start2D()
							local dat = xdebr_items[ icls ]
							local pos = ( self:LocalToWorld( self:GetItemPos( i, x ) ) ):ToScreen()

							surface.SetFont( "xdeshe_Font3" )
							local w1, h1 = surface.GetTextSize( dat.Name )
							w1, h1 = w1 +16, h1 +6
							draw.RoundedBox( 0, pos.x -w1/2,pos.y -32 -h1/2, w1 +4, h1, Color( 0, 0, 0, 128 ) )
							draw.SimpleTextOutlined( dat.Name, "xdeshe_Font3", pos.x, pos.y -32, Color( col.r, col.g, col.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 64, 64, 64, alp*255 ) )
							
							surface.SetFont( "xdeshe_Font2" )
							w1, h1 = surface.GetTextSize( dat.Info )
							w1, h1 = w1 +16, h1 +6
							draw.RoundedBox( 0, pos.x -w1/2,pos.y +4 -h1/2, w1 +4, h1, Color( 0, 0, 0, 128 ) )
							draw.SimpleTextOutlined( dat.Info, "xdeshe_Font2", pos.x, pos.y +4, Color( 192, 192, 192, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 64, 64, 64, alp*255 ) )
						cam.End2D()

						info = false break
					end
				end
			end
		end
	end

	if true then -- The following text is displayed in the center of the screen.
		local pos, _ = LocalToWorld( Vector( 0, 0, 60 ), Angle(), self:GetPos(), Angle() )
		local ang = Angle( 0, ( pos -cps ):Angle().yaw +270, 90 )
		local scale, total = 0.03, 0
		if eve == "lobby" then
			for i=1, 4 do if self:GetPlayer( i ) != nil then total = total +1 end end
			
			cam.Start3D2D( pos, ang, scale )
				draw.SimpleTextOutlined( "Buckshot Roulette", "xdeshe_Font8", 0, -100, Color( 255, 255, 255, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
				draw.SimpleTextOutlined( "In Lobby [ "..total.." / "..self:GetMaxPlayers().." ]", "xdeshe_Font7", 0, 125, Color( 255, 255, 255, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
			cam.End3D2D()
		elseif eve == "starting" then
			pos, _ = LocalToWorld( Vector( 0, 0, 60 +4*self:GetTimer() ), Angle(), self:GetPos(), Angle() )
			local al2 = alp*( 1-self:GetTimer() )
			cam.Start3D2D( pos, ang, scale )
				draw.SimpleTextOutlined( "Buckshot Roulette", "xdeshe_Font8", 0, -100, Color( 255, 255, 255, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, al2*255 ) )
				draw.SimpleTextOutlined( "The game begins!", "xdeshe_Font7", 0, 125, Color( 255, 255, 255, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, al2*255 ) )
			cam.End3D2D()
		elseif eve == "loading" then
			local an1, an2 = math.min( 1, self:GetTimer()/0.2 ), math.Clamp( ( self:GetTimer() -0.8 )/0.2, 0, 1 )
			local al2 = alp*an1*( an2 != 1 and 1-an2 or an2 )
			
			cam.Start3D2D( pos, ang, scale )
				draw.SimpleTextOutlined( "- Round "..self:GetRound().." -", "xdeshe_Font7", 0, -100, Color( 255, 255, 255, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, al2*255 ) )
				if self:GetShellDead() > 0 and self:GetShellLive() > 0 then
					local ded, liv = self:GetShellDead(), self:GetShellLive()
					draw.SimpleTextOutlined( liv.." Live Shells, "..ded.." Blank Shells", "xdeshe_Font7", 0, 50, Color( 255, 255, 255, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, al2*255 ) )
				
					surface.SetFont( "xdeshe_Font8" ) -- Pay attention to the key points!
					local x1, _ = surface.GetTextSize( "●" )  local tot, txt = ded +liv, ""
					for i=1, tot do txt = txt.."●" end local x2, _ = surface.GetTextSize( txt )
					for i=1, liv do
						draw.SimpleTextOutlined( "●", "xdeshe_Font8", -x2/2 +x1*( i-1 ) -x2/2*( 1-an1 ), 175 +200*an2, Color( 255, 0, 0, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 8, Color( 128, 0, 0, al2*255 ) )
					end
					for i=1, ded do
						draw.SimpleTextOutlined( "●", "xdeshe_Font8", -x2/2 +x1*( liv +( i -1 ) ) +x2/2*( 1-an1 ), 175 +200*an2, Color( 0, 128, 255, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 8, Color( 0, 64, 128, al2*255 ) )
					end
				end
			cam.End3D2D()
		elseif eve == "action" then
			pos, _ = LocalToWorld( Vector( 0, 0, 60 ), Angle(), self:GetPos(), Angle() )
			local ply = self:GetPlayer( self:GetTurnP() )
			local tx, cl, t2 = "", Color( 255, 255, 255 ), self.CL_Message
			if IsValid( ply ) then
				if ply != LocalPlayer() then
					tx, cl = ( ply:Nick().." Opponent's turn" ), Color( 255, 128, 0 )
				else
					tx, cl = "Your turn", Color( 0, 128, 255 )
				end
			end
			cam.Start3D2D( pos, ang, scale )
				draw.SimpleTextOutlined( tx, "xdeshe_Font7", 0, -100, Color( cl.r, cl.g, cl.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
				draw.SimpleTextOutlined( t2, "xdeshe_Font7", 0, 40, Color( 255, 255, 255, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
			cam.End3D2D()
		elseif eve == "shoot" and !self:GetShot() then
			pos, _ = LocalToWorld( Vector( 0, 0, 60 ), Angle(), self:GetPos(), Angle() )
			local ply = self:GetPlayer( self:GetTurnP() )
			local tx, cl = "Choose the lucky person you want to shoot.", Color( 0, 128, 255 )
			local t2, c2 = "", Color( 255, 255, 255 )
			if ply != LocalPlayer() then
				tx, cl = ( ply:Nick().." Choosing the lucky person to shoot." ), Color( 255, 128, 0 )
			else
				local tar = self:GetTarget( ply )
				if IsValid( tar ) then
					t2, c2 = tar:Nick(), tar == ply and Color( 255, 128, 0 ) or Color( 255, 255, 255 )
				end
			end

			cam.Start3D2D( pos, ang, scale )
				draw.SimpleTextOutlined( tx, "xdeshe_Font7", 0, -100, Color( cl.r, cl.g, cl.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
				draw.SimpleTextOutlined( t2, "xdeshe_Font7", 0, 40, Color( c2.r, c2.g, c2.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, alp*255 ) )
			cam.End3D2D()
		elseif eve == "finish" then
			local an1, an2 = math.min( 1, self:GetTimer()/0.2 ), math.Clamp( ( self:GetTimer() -0.8 )/0.2, 0, 1 )
			local al1, al2 = alp*an1, alp*an1*( an2 != 1 and 1-an2 or an2 )
			
			cam.Start3D2D( pos, ang, scale )
				draw.SimpleTextOutlined( "Buckshot Roulette", "xdeshe_Font8", 0, -100, Color( 255, 255, 255, al1*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 0, 0, 0, al1*255 ) )
				if self:GetUsing() != "" then
					local shi = 0.5*math.sin( SysTime()*6 ) +0.5
					draw.SimpleTextOutlined( "Winner: "..self:GetUsing(), "xdeshe_Font8", 0, 175 +200*an2, Color( 255, 255, 0, al2*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color( 255*shi, 128*shi, 0, al2*255 ) )
				end
			cam.End3D2D()
		end
	end

	if eve != "finish" then -- This "if statement" shows the status of the four players:
		cam.IgnoreZ( true )
		for i=1, 4 do
			local a = xdebr_reslot[ i ]
			if self:GetMaxPlayers() < a then continue end
			local pos, _ = LocalToWorld( Vector( 0, 0, 44 ) +self:LocalToWorldAngles( Angle( 0, i*90, 0 ) ):Forward()*64, Angle(), self:GetPos(), Angle() )
			local ang = Angle( 0, ( pos -cps ):Angle().yaw +270, 90 )
			if LocalPlayer() == self:GetPlayer( a ) then
				pos, ang = pos +LocalPlayer():GetForward()*10, Angle( 0, LocalPlayer():GetAngles().yaw -90, 60 )
				scale = scale/2
			end

			local t1, t2, c1, c2, fo = "", "", Color( 255, 128, 0 ), Color( 0, 0, 0 ), "xdeshe_Font9"
			cam.Start3D2D( pos, ang, scale )
				local ply = self:GetPlayer( a )
				if eve == "lobby" then
					if IsValid( ply ) then
						t1, c1, fo = ply:Nick(), Color( 255, 255, 255 ), "xdeshe_Font8"
						if ply != LocalPlayer() then t2 = ( ply:GetNWBool( "XDEBR_Ready" ) and "Ready" or "Not Ready" ) end
						c2 = ( ply:GetNWBool( "XDEBR_Ready" ) and Color( 0, 255, 0 ) or Color( 255, 0, 0 ) )
					end
				else
					local def = false
					if eve == "action" then def = true
					elseif eve == "shoot" then
						local pl2 = self:GetPlayer( self:GetTurnP() )
						if !self:GetShot() and IsValid( pl2 ) and pl2:IsPlayer() and self:GetTarget( pl2 ) == ply then
							if IsValid( ply ) and ply:GetNWInt( "XDEBR_Health" ) > 0 then
								t2, c2, fo = "❤ "..ply:GetNWInt( "XDEBR_Health" ).." / "..self:GetTotalHealth(), Color( 0, 255, 255 ), "xdeshe_Font8"
							else t1, t2 = "", "" end
						else def = true end
					end
					if def then
						if IsValid( ply ) then
							t1, c1 = ply:Nick(), self:GetTurnP() == a and Color( 255, 255, 0 ) or Color( 255, 255, 255 )
							if ply:GetNWInt( "XDEBR_Health" ) > 0 then
								t2, c2, fo = "❤ "..ply:GetNWInt( "XDEBR_Health" ).." / "..self:GetTotalHealth(), Color( 0, 255, 255 ), "xdeshe_Font7"
							else t1, t2, c1 = "", "", Color( 255, 0, 0 ) end
						end
					end
				end
				draw.SimpleTextOutlined( t1, "xdeshe_Font7", 0, 0, Color( c1.r, c1.g, c1.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )
				draw.SimpleTextOutlined( t2, fo, 0, 120, Color( c2.r, c2.g, c2.b, alp*255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color( 0, 0, 0, alp*255 ) )
			cam.End3D2D()
		end
		cam.IgnoreZ( false )
	end
end

if true then local eff = "xdeshe_shotgun"
	local EFFECT = {}
	function EFFECT:Init( data )
		local Ori, Nor, Sta, Mag = data:GetOrigin(), data:GetNormal(), data:GetStart(), math.min( 3, math.Round( data:GetMagnitude() ) )
		local emitter = ParticleEmitter( Ori )
		if emitter:IsValid() then
			for i=1, 16 do
				local particle = emitter:Add( "particle/particle_noisesphere", Ori +VectorRand():GetNormalized()*8 +Nor*math.random( 0, 8 ) )
				local Size = math.Rand( 6, 12 )
				particle:SetVelocity( VectorRand():GetNormalized()*16 +Vector( 0, 0, 16 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 192 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size )
				particle:SetEndSize( Size*2 )
				particle:SetAirResistance( 16 )
				particle:SetGravity( Vector( 0, 0, -16 ) )
                particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( 36, 36, 36 )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			for i=1, 24 do
				local particle = emitter:Add( "sprites/flamelet"..math.random( 1, 5 ), Ori )
				local Size = math.Rand( 16, 24 )
				particle:SetVelocity( Nor*math.random( 0, 128 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.15, 0.3 ) )
				particle:SetStartAlpha( 32 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size )
				particle:SetEndSize( 0 )
				particle:SetAirResistance( 16 )
				particle:SetGravity( Vector( 0, 0, -16 ) )
                particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			for i=1, math.random( 2, 4 ) do
				local particle = emitter:Add( "particles/fire_glow", Ori )
				local Size = math.Rand( 12, 16 )*Mag
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.2, 0.4 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size )
				particle:SetEndSize( Size*2 )
				particle:SetAirResistance( 16 )
				particle:SetGravity( Vector( 0, 0, 0 ) )
                particle:SetRollDelta( math.Rand( -2, 2 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( 255, 255, 192 )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			for i=1, 1 do
				local particle = emitter:Add( "particle/warp5_warp", Ori )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.2, 0.4 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 0 )
				particle:SetEndSize( math.Rand( 12, 16 )*Mag )
				particle:SetAirResistance( 16 )
				particle:SetGravity( Vector( 0, 0, 0 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			for i=1, 8*Mag do
				local particle = emitter:Add( "effects/spark", Ori )
				local Size = math.Rand( 16, 24 )
				particle:SetVelocity( VectorRand():GetNormalized()*16*Mag +Nor*128 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.15, 0.3 ) )
				particle:SetStartAlpha( 32 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size/2 )
				particle:SetEndSize( 0 )
				particle:SetStartLength( Size*4 )
				particle:SetEndLength( Size*4 )
				particle:SetAirResistance( 16 )
                particle:SetRollDelta( math.Rand( -1, 1 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			for i=1, 16*Mag do
				local particle = emitter:Add( "particle/fire", Ori )
				local Size = math.Rand( 8, 12 )
				particle:SetVelocity( VectorRand():GetNormalized()*128 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.15, 0.3 ) )
				particle:SetStartAlpha( 32 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size )
				particle:SetEndSize( 0 )
				particle:SetAirResistance( 16 )
				particle:SetGravity( Vector( 0, 0, -128 ) )
                particle:SetRollDelta( math.Rand( -3, 3 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( 255, 192, 64 )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end

			for x=1, Mag do
				local rps = VectorRand():GetNormalized()*math.Rand( -8, 8 )
				for i=1, 8 do
					local particle = emitter:Add( "effects/splash2", Sta +rps +VectorRand():GetNormalized()*4 )
					particle:SetVelocity( VectorRand():GetNormalized()*8 )
					local Size = math.Rand( 4, 8 )
					particle:SetLifeTime( 0 )
					particle:SetDieTime( math.Rand( 0.5, 1 ) )
					particle:SetStartAlpha( 255 )
					particle:SetEndAlpha( 0 )
					particle:SetStartSize( Size )
					particle:SetEndSize( Size*2 )
					particle:SetAirResistance( 16 )
					particle:SetRollDelta( math.Rand( -1, 1 ) )
					particle:SetGravity( Vector( 0, 0, -8 ) +VectorRand():GetNormalized()*4 )
					particle:SetColor( 64, 0, 0 )
					particle:SetCollide( true )
					particle:SetBounce( 0.1 )
					particle:SetLighting( false )
				end
				for i=1, 16 do
					local particle = emitter:Add( "effects/splash1", Sta +rps )
					particle:SetVelocity( VectorRand():GetNormalized()*32 +Vector( 0, 0, 16 ) )
					local Size = math.Rand( 3, 6 )
					particle:SetLifeTime( 0 )
					particle:SetDieTime( math.Rand( 1, 2 ) )
					particle:SetStartAlpha( 255 )
					particle:SetEndAlpha( 0 )
					particle:SetStartSize( Size/2 )
					particle:SetEndSize( 0 )
					particle:SetStartLength( Size*2 )
					particle:SetEndLength( Size )
					particle:SetAirResistance( 16 )
					particle:SetRollDelta( math.Rand( -1, 1 ) )
					particle:SetGravity( Vector( 0, 0, -32 ) )
					particle:SetColor( 64, 0, 0 )
					particle:SetCollide( true )
					particle:SetBounce( 0.5 )
					particle:SetLighting( false )
				end
			end

			local lit = DynamicLight( self:EntIndex() )
			if lit then
				lit.pos = Ori
				lit.r = 255
				lit.g = 192
				lit.b = 64
				lit.brightness = 2
				lit.Decay = 2048
				lit.Size = 512*Mag
				lit.DieTime = CurTime() +1
			end

			emitter:Finish()
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register( EFFECT, eff )
end

if true then local nam = "xdeshe_shell"
	local EFFECT = {}
	function EFFECT:Init( data )
		local Ori, Blk, Ang, Nor = data:GetOrigin(), data:GetMagnitude() == 2, data:GetAngles(), data:GetNormal()
		self.Entity:SetPos( Ori ) self.Entity:SetAngles( Ang )
		self.Entity:SetModel( "models/xdeedited/br_shell.mdl" )
		self.Entity:PhysicsInitBox( self.Entity:OBBMins()*0.5, self.Entity:OBBMaxs()*0.5 )
		self.Entity:SetRenderMode( RENDERMODE_TRANSALPHA )
		self.Entity:SetCollisionBounds( self.Entity:OBBMins()*0.5, self.Entity:OBBMaxs()*0.5 )
		self.Entity:SetCollisionGroup( COLLISION_GROUP_WEAPON )
		self.Entity:SetModelScale( 0.5 ) self.Entity.XDEBR_Shell = true
		if Blk then self.Entity:SetSkin( 1 ) end self.Entity.XDEBR_Blank = Blk

		local phys = self.Entity:GetPhysicsObject()
		if IsValid( phys ) then
			phys:SetMaterial( "gmod_silent" )
			phys:SetMass( 10 )
			phys:Wake()
			phys:EnableMotion( true )
			phys:SetAngles( Ang )
			phys:SetVelocity( Nor*64 +VectorRand():GetNormalized()*16 +Vector( 0, 0, 128 ) )
		end
		self.LifeTime = CurTime() +math.Rand( 4, 6 )
		self.LifeAlp = 255
		self.XDE_Allow = true

		local col = Blk and Color( 0, 128, 255 ) or Color( 255, 64, 0 )
		local emitter = ParticleEmitter( Ori )
		if emitter:IsValid() then
			for i=1, 1 do
				local particle = emitter:Add( "particles/fire_glow", Ori )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.25, 0.5 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 6 )
				particle:SetEndSize( 24 )
				particle:SetRollDelta( math.Rand( -2, 2 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( col.r, col.g, col.b )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			emitter:Finish()
		end
	end
	function EFFECT:PhysicsCollide( data )
		if data.Speed > 60 and data.DeltaTime > 0.2 then
			sound.Play( "Bounce.ShotgunShell", data.HitPos, 75, math.random( 95, 105 ), 0.6 )
		end

		local phys = self.Entity:GetPhysicsObject()
		local LastSpeed = math.max( data.OurOldVelocity:Length(), data.Speed )
		local NewVelocity = phys:GetVelocity():GetNormalized()
		LastSpeed = math.max( NewVelocity:Length(), LastSpeed )
		local TargetVelocity = NewVelocity * LastSpeed * 0.9
		timer.Simple( 0, function()
			if IsValid( self ) and IsValid( phys ) then
				phys:SetVelocity( TargetVelocity )
			end
		end )
	end
	function EFFECT:Think()
		if !self.XDE_Allow then return false end local own = self.Entity
		if self.LifeTime < CurTime() then
			self.LifeAlp = Lerp( 0.05, self.LifeAlp, 0 )
			self.Entity:SetColor( Color( own:GetColor().r, own:GetColor().g, own:GetColor().b, self.LifeAlp ) )
			if self.LifeAlp <= 1 then
				if self.Emitter then self.Emitter:Finish() end
				return false
			end
		end
		return true
	end
	function EFFECT:Render()
		if self.XDE_Allow then self.Entity:DrawModel() end
	end
	effects.Register( EFFECT, nam )
end

if true then local eff = "xdeshe_congrats"
	local EFFECT = {}
	function EFFECT:Init( data )
		local Ori = data:GetOrigin()
        sound.Play( "garrysmod/balloon_pop_cute.wav", Ori, 70, math.random( 180, 220 ), 0.2 )
		local col = HSVToColor( ( CurTime()*100 )%360, 1, 1 )

		local emitter = ParticleEmitter( Ori )
		if emitter:IsValid() then
			for i=1, math.random( 2, 4 ) do
				local particle = emitter:Add( "particles/fire_glow", Ori )
				local Size = math.Rand( 8, 16 )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.25, 0.5 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size )
				particle:SetEndSize( Size*3 )
				particle:SetAirResistance( 16 )
				particle:SetGravity( Vector( 0, 0, 0 ) )
                particle:SetRollDelta( math.Rand( -2, 2 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetColor( col.r, col.g, col.b )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end
			for i=1, 32 do
				local col = HSVToColor( ( CurTime()*100 +i*5 )%360, 1, 1 )
				local particle = emitter:Add( "effects/spark", Ori )
				local Size = math.Rand( 8, 16 )
				particle:SetVelocity( VectorRand():GetNormalized()*math.random( 16, 48 ) +Vector( 0, 0, 16 ) )
				particle:SetLifeTime( 0 )
				particle:SetDieTime( math.Rand( 0.5, 2 ) )
				particle:SetStartAlpha( 32 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( Size/2 )
				particle:SetEndSize( 0 )
				particle:SetAirResistance( 16 )
                particle:SetRollDelta( math.Rand( -2, 2 ) )
				particle:SetRoll( math.Rand( 0, 360 ) )
				particle:SetGravity( Vector( 0, 0, -32 ) )
				particle:SetColor( col.r, col.g, col.b )
				particle:SetCollide( true )
				particle:SetBounce( 0.1 )
				particle:SetLighting( false )
			end

			local lit = DynamicLight( self:EntIndex() )
			if lit then
				lit.pos = Ori
				lit.r = col.r
				lit.g = col.g
				lit.b = col.b
				lit.brightness = 2
				lit.Decay = 2048
				lit.Size = 512
				lit.DieTime = CurTime() +1
			end

			emitter:Finish()
		end
	end
	function EFFECT:Think() return false end
	function EFFECT:Render() end
	effects.Register( EFFECT, eff )
end
