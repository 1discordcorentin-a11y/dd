-- oink.industries
-- lua source: lua/autorun/meleeautorun.lua
--[[----------------Welcome to MELEE ART 2's code!----------------------------------------------------------
          __
     w  c(..)o   (
      \__(-)    __)
          /\   (
         /(_)___)
         w /|
          | \
          m  m  do whatever with my code, just give me credit.
--]]-----------------------------------------------------------------------------------------------------------------

local SV_FLAGS = { FCVAR_ARCHIVE, FCVAR_REPLICATED }
local CL_FLAGS = FCVAR_ARCHIVE

MA2_CV = {
	startwithfists      = CreateConVar("ma2_startwithfists", "0", SV_FLAGS, "Sets if the player starts with fists. Default disabled" ),
	togglethrowing      = CreateConVar("ma2_togglethrowing", "1", SV_FLAGS, "Sets if the player can throw weapons. Default enabled" ),
	togglestatuseffects = CreateConVar("ma2_togglestatuseffects", "1", SV_FLAGS, "Toggles weapon status effects. Default enabled" ),
	togglebleedkill     = CreateConVar("ma2_togglebleedkill", "0", SV_FLAGS, "Toggles if bleed from Blades can kill. Default disabled" ),
	toggledefaultfx     = CreateConVar("ma2_toggledefaultfx", "0", SV_FLAGS, "Sets the override for if MA2 weapons use the more generic BloodImpact effect for hits. Default disabled" ),
	togglebloodsplats   = CreateConVar("ma2_togglebloodsplats", "1", CL_FLAGS, "Sets if there will be blood decals for bleeding and certain weapons. Default enabled" ),

	togglechargeui      = CreateConVar("ma2_togglechargeui", "1", CL_FLAGS, "Sets if the player sees the attack charge bar. Default enabled" ),
	togglestaffcomboui  = CreateConVar("ma2_togglestaffcomboui", "1", CL_FLAGS, "Sets if the player sees the staff combo bar. Default enabled" ),
	damagemultiplier    = CreateConVar("ma2_damagemultiplier", "1", SV_FLAGS, "Sets the damage multiplier for all melee weapons. Default is 1" ),
	chargemultiplier    = CreateConVar("ma2_chargemultiplier", "1", SV_FLAGS, "Sets the charge multiplier for all melee weapons. Default is 1" ),
	toggleinfthrowing   = CreateConVar("ma2_toggleinfthrowing", "0", SV_FLAGS, "Sets if the player can throw weapons infinitely. Thrown weapons break on impact. Default disabled" ),

	stunspeedmodifier   = CreateConVar("ma2_stunspeedmodifier", "0.15", SV_FLAGS, "Sets the stunned player max speed modifier .Default is 0.15", 0, 2 ),
	blockspeedmodifier  = CreateConVar("ma2_blockspeedmodifier", "0.7", SV_FLAGS, "Sets the blocking player max speed modifier .Default is 0.7", 0, 2 ),
	attackspeedmodifier = CreateConVar("ma2_attackspeedmodifier", "1.4", SV_FLAGS, "Sets the attacking/throwing player max speed modifier .Default is 1.4", 0, 2 ),
}

if SERVER then
	MA2_DamageMult = MA2_CV.damagemultiplier:GetFloat()
	cvars.AddChangeCallback("ma2_damagemultiplier", function(_, _, new)
		MA2_DamageMult = tonumber(new) or 1
	end, "MA2_DamageMult")
end

local EXPOSE_MULTIPLIERS = {
    [1] = 1.25,
    [2] = 1.3,
    [3] = 1.4,
    [4] = 1.45,
    [5] = 1.55,
    [6] = 2.0
}

if SERVER then
	util.AddNetworkString( "ma2_blocked" )
	util.AddNetworkString( "ma2_throwcompat" )
end

net.Receive("ma2_throwcompat", function(_, ply)
	if MA2_CV.togglethrowing:GetFloat() == 0 then
		return
	end
	local bool = net.ReadBool()
	ply:SetNW2Bool("MA2ThrowCompat", bool)
end)

function MA2Settings( Panel )
	Panel:ControlHelp( "Weapons" )
    Panel:CheckBox( "Start with fists", "ma2_startwithfists")
	Panel:CheckBox( "Toggle Weapon Throwing", "ma2_togglethrowing")
	Panel:CheckBox( "Toggle Staff Combo UI", "ma2_togglestaffcomboui")
	Panel:CheckBox( "Toggle Charge UI", "ma2_togglechargeui")	
	Panel:NumSlider( "Damage Multiplier", "ma2_damagemultiplier", 0.5, 5, 1)
	Panel:NumSlider( "Charge Multiplier", "ma2_chargemultiplier", 0.1, 3, 1)
	Panel:CheckBox( "Toggle Infinite Throwing", "ma2_toggleinfthrowing")

	Panel:Help( " " )
	Panel:ControlHelp( "Weapon Status Effects" )
	Panel:CheckBox( "Toggle Weapon Status Effects", "ma2_togglestatuseffects")
	Panel:CheckBox( "Toggle bleed killing", "ma2_togglebleedkill")

	Panel:Help( " " )
	Panel:ControlHelp( "Speed modifiers are based on ClientMaxSpeed. Zero = No modifier" )
	Panel:NumSlider( "Stun Speed Modifier", "ma2_stunspeedmodifier", 0, 2, 2)
	Panel:NumSlider( "Block Speed Modifier", "ma2_blockspeedmodifier", 0, 2, 2)
	Panel:NumSlider( "Attack Speed Modifier", "ma2_attackspeedmodifier", 0, 2, 2)

	Panel:Help( " " )
	Panel:ControlHelp( "Effects" )
	Panel:CheckBox( "Toggle generic hit effects", "ma2_toggledefaultfx")	
	Panel:CheckBox( "Toggle blood decal splatter", "ma2_togglebloodsplats")	
end

function MeleeArt2Menu()
	spawnmenu.AddToolMenuOption( "Options",
	"Melee Arts 2",
	"meleearts2menu",
	"Settings",
	"custom_doitplease",
	"", -- Resource File( Probably shouldn't use )
	MA2Settings )
end

hook.Add( "PopulateToolMenu", "MeleeArts2MenuYe", MeleeArt2Menu )

MA2_Exposed = MA2_Exposed or {}

if SERVER then
	local MELEE_DMG = bit.bor(DMG_SLASH, DMG_CLUB, DMG_CRUSH)
	local BLEED_DMG = DMG_NERVEGAS
	local band = bit.band
	local Exposed = MA2_Exposed

	hook.Add("EntityTakeDamage", "MA2_Damage", function(target, dmginfo)
		local dmgtype = dmginfo:GetDamageType()
		if band(dmgtype, BLEED_DMG) ~= 0 then return end

		local scale = 1

		local level = Exposed[target]
		if level then
			Exposed[target] = nil
			if level > 0 then
				target:EmitSound("npc/zombie/claw_strike" .. math.random(1, 3) .. ".wav")
				scale = scale * EXPOSE_MULTIPLIERS[math.min(level, 6)]
			end
		end

		if target:IsPlayer() and target:Alive() then
			if target:GetNW2Bool("MeleeArtStunned") then
				local wep = target:GetActiveWeapon()
				if IsValid(wep) then wep.NextStun = 0 end
			end

			if band(dmgtype, MELEE_DMG) ~= 0 then
				if target:GetNW2Bool("MAGuardening") then
					net.Start("ma2_blocked")
					net.Send(target)
					local wep = target:GetActiveWeapon()
					if IsValid(wep) and wep.Impact1Sound then
						target:EmitSound(math.random(2) == 1 and wep.Impact1Sound or wep.Impact2Sound)
					end
					scale = scale * 0.1
				end
				if target:GetNW2Bool("MeleeArtShoving") then
					scale = scale * 1.5
				end
			end
		end

		if scale ~= 1 then dmginfo:ScaleDamage(scale) end
	end)
end

function MAMoveSetup(ply,mv,cmd)
	local cripple_end_time = ply:GetNW2Int('MA_CrippleTime')

	local modifier
	if ply:GetNW2Bool("MeleeArtStunned") then
        modifier = MA2_CV.stunspeedmodifier:GetFloat()
    elseif ply:GetNW2Bool("MeleeArtShieldening") or ply:GetNW2Bool("MAGuardening") then
        modifier = MA2_CV.blockspeedmodifier:GetFloat()
    elseif ply:GetNW2Bool("MeleeArtAttacking") or ply:GetNW2Bool("MeleeArtThrowing") then
        modifier = MA2_CV.attackspeedmodifier:GetFloat()
    end

	local crippled = cripple_end_time > 0 and CurTime() < cripple_end_time

	if not modifier and not crippled then return end

	local run_speed = ply:GetRunSpeed()
	local final_speed = modifier and ply:GetWalkSpeed() * modifier or run_speed
	
    if crippled then
		local cripple_level = ply:GetNW2Int('MA_CrippleLevel')
        local remaining_time = cripple_end_time - CurTime()
        local total_duration = ply:GetNW2Int('MA_LastCrippleDuration')

        local base_multiplier = 1 - (0.1 * cripple_level)
        local current_multiplier = base_multiplier + (1 - base_multiplier) * (1 - (remaining_time / total_duration))
        final_speed = final_speed * current_multiplier
	end

	if final_speed ~= run_speed then
		mv:SetMaxClientSpeed(final_speed)
	end
end
hook.Add("SetupMove", "MAMoveSetup", MAMoveSetup)

function DeathArts( ply )
	ply:SetNW2Bool("MeleeArtAttacking",false)
	ply:SetNW2Bool("MeleeArtAttacking2",false)
	ply:SetNW2Bool("MeleeArtStunned",false)
	ply:SetNW2Bool("MAGuardening",false)
	ply:SetNW2Bool("MeleeArtThrowing",false)
	ply:SetNW2Bool("MeleeArtShoving",false)
	ply:SetNW2Bool("MeleeArtShieldening",false)
	MA2_Exposed[ply] = nil
	ply:SetNW2Int( 'MA_CrippleLevel', 0 )
	ply:SetNW2Int( 'MA_CrippleTime', 0 )
	ply:SetNW2Bool("MA2ThrowCompat", false)
end
hook.Add("PlayerDeath", "DeathArtsMA",  DeathArts )

if SERVER then
	hook.Add("PlayerSpawn", "MA2_PlayerSpawn", function(ply)
		MA2_Exposed[ply] = nil
		if MA2_CV.startwithfists:GetFloat() == 1 then
			ply:Give("meleearts_fists")
		end
	end)
end
	
	

	


