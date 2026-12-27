-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/tfa/modules/tfa_hooks.lua
-- Server: this code runs for every weapon on every tick, and no two weapon tables look the same to LuaJIT. It compiled one
-- version after another until its code cache (shared with all the other addons) was full, dropped everything and started
-- again, several times a second: that alone cost more than the code itself. Interpreted, the cost is lower and never moves.
if SERVER then jit.off(true, true) end

local TFA = TFA

TFA.INSPECTION_IMPULSE = 148
TFA.BASH_IMPULSE = 149
TFA.CYCLE_FIREMODE_IMPULSE = 150
TFA.CYCLE_SAFETY_IMPULSE = 151

TFA.INSPECTION_IMPULSE_STRING = "148"
TFA.BASH_IMPULSE_STRING = "149"
TFA.CYCLE_FIREMODE_IMPULSE_STRING = "150"
TFA.CYCLE_SAFETY_IMPULSE_STRING = "151"

local sp = game.SinglePlayer()
local CurTime = CurTime

local ENTITY = FindMetaTable("Entity")
local PLAYER = FindMetaTable("Player")
local GetTable = ENTITY.GetTable
local GetActiveWeapon = PLAYER.GetActiveWeapon

--[[
Function Name:  TFA.GetActiveWeapon
Syntax: TFA.GetActiveWeapon(ply)
Returns:  The weapon in the hands of a player and its table, or nothing when it is not one of ours.
Notes:  Four hooks ask for it on every tick, for every player.  The server remembers the tables until the weapons are removed.
Purpose:  Performance
]]
--
local weaponTables = {}

if SERVER then
	hook.Add("EntityRemoved", "TFA_WeaponTables", function(ent) weaponTables[ent] = nil end)
end

function TFA.GetActiveWeapon(ply)
	local wep = GetActiveWeapon(ply)
	local wep2 = weaponTables[wep]

	if wep2 then return wep, wep2 end
	if not ENTITY.IsValid(wep) then return end

	wep2 = GetTable(wep)
	if not wep2.IsTFAWeapon then return end

	if SERVER then weaponTables[wep] = wep2 end

	return wep, wep2
end

local GetActiveTFAWeapon = TFA.GetActiveWeapon

--[[
Hook: PlayerPostThink
Function: Weapon Logic
Used For: Main weapon "think" logic
]]
--
if CLIENT and sp then
	local engine_TickCount = engine.TickCount

	hook.Add("PlayerPostThink", "PlayerTickTFA", function(plyv)
		local wepv = PLAYER.GetActiveWeapon(plyv)
		if not IsValid(wepv) then return end
		local wep2 = ENTITY.GetTable(wepv)

		if wep2.IsTFAWeapon then
			local ply2 = PLAYER.GetTable(plyv)

			local tickCount = engine_TickCount()
			wep2.PlayerThink(wepv, plyv, ply2.last_tfa_think == tickCount)
			ply2.last_tfa_think = tickCount
		end
	end)
end

-- There are two FinishMove hooks. When the first one finds out that nothing is happening to a weapon, the second one has nothing to look at
local skippedPlayer, skippedWeapon, skippedTime

local function skip(ply, wep2)
	skippedPlayer, skippedWeapon, skippedTime = ply, wep2, CurTime()
end

local function hasBeenSkipped(ply)
	if not rawequal(skippedPlayer, ply) then return false end

	skippedPlayer = nil
	if skippedTime ~= CurTime() then return false end

	skippedWeapon.SteadyAsked = false

	return true
end

if SERVER or not sp then
	local IsFirstTimePredicted = IsFirstTimePredicted

	hook.Add("FinishMove", "PlayerTickTFA", function(plyv, movedata)
		if SERVER and hasBeenSkipped(plyv) then return end

		local wepv, wep2 = GetActiveTFAWeapon(plyv)
		if not wepv then return end

		-- nothing happens to most weapons on most ticks
		if SERVER then
			local isStock = wep2.Think2 == TFA.StockThink2

			if wep2.IsSteady(wepv, plyv, movedata, wep2) then
				if isStock then
					skip(plyv, wep2)

					return
				end
			elseif isStock and wep2.GlideTime == CurTime() and wep2.StateStamp == wep2.TickStamp and wep2.StatGeneration == wep2.TickStats then
				return
			end
		end

		wep2.PlayerThink(wepv, plyv, not IsFirstTimePredicted())

		-- weapons do not think in most vehicles: this was the whole tick
		if SERVER and wep2.SteadyTime ~= wep2.SteadyChecked and wep2.TickStamp == wep2.StateStamp and wep2.TickStats == wep2.StatGeneration
			and plyv:InVehicle() and not plyv:GetAllowWeaponsInVehicle() then
			wep2.SettleDown(wepv, plyv, true)
		end
	end)
end

--[[
Hook: Think
Function: Weapon Logic for NPC
User For: Calling SWEP:Think for NPCs manually
]]
--
if SERVER then
	local hadNPCs = true
	hook.Add("Think", "NPCTickTFA", function()
		local active = not TFA.HasNPCs or TFA.HasNPCs()

		-- One last dispatch lets weapons unregister after their NPC disappears.
		if not active and not hadNPCs then return end

		hadNPCs = active
		hook.Run("TFA_NPCWeaponThink")
	end)
end

--[[
Hook: Tick
Function: Inspection mouse support
Used For: Enables and disables screen clicker
]]
--
if CLIENT then
	local tfablurintensity
	local its_old = 0
	local ScreenClicker = false
	local cl_tfa_inspect_hide = GetConVar("cl_tfa_inspect_hide")
	local cl_drawhud = GetConVar("cl_drawhud")

	hook.Add("Tick", "TFAInspectionScreenClicker", function()
		tfablurintensity = 0

		local ply = LocalPlayer()

		if ply:IsValid() then
			local w = ply:GetActiveWeapon()

			if w:IsValid() and w.IsTFAWeapon then
				tfablurintensity = w:GetCustomizing() and 1 or 0
			end
		end

		if tfablurintensity > its_old and not ScreenClicker and not cl_tfa_inspect_hide:GetBool() and cl_drawhud:GetBool() then
			gui.EnableScreenClicker(true)
			ScreenClicker = true
		elseif tfablurintensity < its_old and ScreenClicker then
			gui.EnableScreenClicker(false)
			ScreenClicker = false
		end

		its_old = tfablurintensity
	end)

	local engine_TickCount = engine.TickCount
	local tickInterval = engine.TickInterval()
	local FrameTime = FrameTime
	local math_Clamp = math.Clamp

	TFA.TickDeltaLastTick = TFA.TickDeltaLastTick or engine_TickCount() - 1
	TFA.TickDelta = 0

	hook.Add("Think", "TFABase_PlayerThinkCL", function()
		TFA.TickDelta = math_Clamp(TFA.TickDelta + FrameTime() / tickInterval, 0, 1)

		local tcount = engine_TickCount()
		if TFA.TickDeltaLastTick ~= tcount then
			TFA.TickDeltaLastTick = tcount
			TFA.TickDelta = 0
		end

		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local weapon = ply:GetActiveWeapon()

		if IsValid(weapon) and weapon.IsTFAWeapon and weapon.PlayerThinkCL then
			weapon:PlayerThinkCL(ply)
		end
	end)
end

if CLIENT and sp then
	local lastSDLP

	local function SyncSDLP()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local SDLP = ply:ShouldDrawLocalPlayer()
		if lastSDLP == nil or lastSDLP ~= SDLP then
			net.Start("tfaSDLP", true)
			net.WriteBool(SDLP)
			net.SendToServer()

			lastSDLP = SDLP
		end
	end

	hook.Add("Think", "TFABase_ShouldDrawLocalPlayer", SyncSDLP)
end

--[[
Hook: AllowPlayerPickup
Function: Prop holding
Used For: Records last held object
]]
--
hook.Add("AllowPlayerPickup", "TFAPickupDisable", function(plyv, ent)
	plyv:SetNW2Entity("LastHeldEntity", ent)
end)

--[[
Hook: PlayerBindPress
Function: Intercept Keybinds
Used For:  Alternate attack, inspection, shotgun interrupts, and more
]]
--
local cv_cm = GetConVar("sv_tfa_cmenu")
local cv_cm_key = GetConVar("sv_tfa_cmenu_key")
local keyv

local function GetInspectionKey()
	local cmKey = cv_cm_key and cv_cm_key:GetInt()

	if cmKey and cmKey >= 0 then
		keyv = cmKey
	else
		keyv = TFA.BindToKey(input.LookupBinding("+menu_context", true) or "c", KEY_C)
	end

	return keyv
end

local function TFAContextBlock()
	local plyv = LocalPlayer()

	if not plyv:IsValid() or GetViewEntity() ~= plyv then return end

	if plyv:InVehicle() and not plyv:GetAllowWeaponsInVehicle() then return end

	local wepv = plyv:GetActiveWeapon()
	if not IsValid(wepv) then return end

	if plyv:GetInfoNum("cl_tfa_keys_customize", 0) > 0 then return end

	if GetInspectionKey() == TFA.BindToKey(input.LookupBinding("+menu_context", true) or "c", KEY_C) and wepv.ToggleInspect and cv_cm:GetBool() and not plyv:KeyDown(IN_USE) then return false end
end

hook.Add("ContextMenuOpen", "TFAContextBlock", TFAContextBlock)

if CLIENT then
	local kd_old = false

	local cl_tfa_keys_customize

	local function TFAKPThink()
		local plyv = LocalPlayer()
		if not plyv:IsValid() then return end
		local wepv = plyv:GetActiveWeapon()
		if not IsValid(wepv) then return end

		if not cl_tfa_keys_customize then
			cl_tfa_keys_customize = GetConVar("cl_tfa_keys_customize")
		end

		if cl_tfa_keys_customize:GetBool() then return end

		local key = GetInspectionKey()
		local kd = input.IsKeyDown(key)

		if kd and IsValid(vgui.GetKeyboardFocus()) then
			kd = false
		end

		if kd ~= kd_old and kd and cv_cm:GetBool() and not plyv:KeyDown(IN_USE) then
			RunConsoleCommand("impulse", tostring(TFA.INSPECTION_IMPULSE))
		end

		kd_old = kd
	end

	hook.Add("Think", "TFAInspectionMenu", TFAKPThink)
end

local cv_lr = GetConVar("sv_tfa_reloads_legacy")
local reload_threshold = 0.3

local sv_cheats = GetConVar("sv_cheats")
local host_timescale = GetConVar("host_timescale")

local band = bit.band
local bxor = bit.bxor
local bnot = bit.bnot
local GetTimeScale = game.GetTimeScale
local IN_ATTACK2 = IN_ATTACK2
local IN_RELOAD = IN_RELOAD

local useLegacyReloads = cv_lr:GetBool()
local cheatScale = sv_cheats:GetBool() and host_timescale:GetFloat() or 1

local function refreshScale()
	cheatScale = sv_cheats:GetBool() and host_timescale:GetFloat() or 1
end

if SERVER then
	-- changes with the settings the weapons at rest rely on (see SWEP:IsSteady)
	TFA.SettingsStamp = TFA.SettingsStamp or 0

	for _, name in ipairs({"sv_tfa_sprint_enabled", "sv_tfa_weapon_weight", "sv_tfa_holdtype_dynamic", "sv_tfa_recoil_legacy", "sv_tfa_reloads_enabled",
		"sv_tfa_reloads_legacy", "sv_tfa_ironsights_enabled", "sv_cheats", "host_timescale"}) do
		cvars.AddChangeCallback(name, function() TFA.SettingsStamp = TFA.SettingsStamp + 1 end, "TFA_SettingsStamp")
	end

	cvars.AddChangeCallback("sv_cheats", refreshScale, "TFA_FinishMove")
	cvars.AddChangeCallback("host_timescale", refreshScale, "TFA_FinishMove")
	cvars.AddChangeCallback("sv_tfa_reloads_legacy", function()
		useLegacyReloads = cv_lr:GetBool()
	end, "TFA_FinishMove")
end

local function updateSights(ply, wep, wep2, changed, pressed, time, scale)
	local changedADS = band(changed, IN_ATTACK2) ~= 0
	local aiming = wep2.GetIronSightsRaw(wep)

	if not changedADS and not aiming then return end
	if not wep2.GetStatL(wep, "Secondary.IronSightsEnabled", false) or wep2.IsSafety(wep) then return end

	if not changedADS then
		if TFA.Enum.IronStatus[wep2.GetStatus(wep)] and not wep2.GetSprinting(wep) then return end
		if (ply:GetInfoNum("cl_tfa_ironsights_resight", 0) or 0) >= 1 then return end
	else
		local down = band(pressed, IN_ATTACK2) ~= 0

		if not aiming then
			if not down then return end

			wep2.SetIronSightsRaw(wep, true)
			wep2.SetLastIronSightsPressed(wep, time)

			return
		end

		local toggle = (ply:GetInfoNum("cl_tfa_ironsights_toggle", 0) or 0) >= 1
		local responsive = (ply:GetInfoNum("cl_tfa_ironsights_responsive", 0) or 0) >= 1

		if down and not (toggle or responsive) then return end

		if not down and (toggle or responsive) then
			if not responsive then return end

			local limit = ply:GetInfoNum("cl_tfa_ironsights_responsive_timer", 0.175) or 0.175

			if not ((time - wep2.GetLastIronSightsPressed(wep)) / scale > limit) then return end
		end
	end

	wep2.SetIronSightsRaw(wep, false)
	wep2.SetLastIronSightsPressed(wep, -1)
end

local function FinishMove(ply, cmovedata)
	if SERVER and hasBeenSkipped(ply) then return end

	local wepv, wep2 = GetActiveTFAWeapon(ply)
	if not wepv then return end

	if SERVER then
		if wep2.IsSteady(wepv, ply, cmovedata, wep2) then
			if wep2.Think2 == TFA.StockThink2 then skip(ply, wep2) end

			return
		end

		if wep2.GlideTime == CurTime() then
			wep2.Glide(wepv, ply, cmovedata)

			-- a sprint that starts here can take the weapon out of its sights
			if wep2.StateStamp ~= wep2.TickStamp then updateSights(ply, wepv, wep2, 0, 0, 0, 1) end

			return
		end
	end

	if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return end

	wep2.TFAFinishMove(wepv, ply, cmovedata:GetVelocity(), cmovedata)

	local impulse = cmovedata:GetImpulseCommand()

	if impulse == TFA.INSPECTION_IMPULSE then
		wep2.ToggleInspect(wepv)
	elseif impulse == TFA.CYCLE_FIREMODE_IMPULSE and wep2.GetStatus(wepv) == TFA.Enum.STATUS_IDLE and wep2.GetStatL(wepv, "SelectiveFire") then
		wep2.CycleFireMode(wepv)
	elseif impulse == TFA.CYCLE_SAFETY_IMPULSE and wep2.GetStatus(wepv) == TFA.Enum.STATUS_IDLE then
		wep2.CycleSafety(wepv)
	end

	local BashImpulse = impulse == TFA.BASH_IMPULSE

	if CLIENT then
		ply:TFA_SetZoomKeyDown(BashImpulse) -- this may or may not work
	else
		local ply2 = GetTable(ply)

		-- only set from here: nothing to network again while it does not change
		if ply2.TFA_LastZoomKeyDown ~= BashImpulse then
			ply2.TFA_LastZoomKeyDown = BashImpulse
			ply:TFA_SetZoomKeyDown(BashImpulse)
		end
	end

	if wep2.SetBashImpulse then
		wep2.SetBashImpulse(wepv, BashImpulse)
	end

	if impulse == 100 and (wep2.GetStatL(wepv, "FlashlightAttachmentName") ~= nil
		or wep2.GetStatL(wepv, "FlashlightAttachment", 0) > 0) then
		wep2.ToggleFlashlight(wepv)
	end

	local lastButtons = wep2.GetDownButtons(wepv)
	local buttons = cmovedata:GetButtons()
	local changed = bxor(lastButtons, buttons)
	local pressed = band(changed, bnot(lastButtons), buttons)
	local depressed = band(changed, lastButtons, bnot(buttons))

	if changed ~= 0 then wep2.SetDownButtons(wepv, buttons) end

	if changed ~= 0 or wep2.GetLastPressedButtons(wepv) ~= 0 then
		local stamp = wep2.StateStamp
		wep2.SetLastPressedButtons(wepv, pressed)
		-- the end of a key press does not start anything
		if SERVER and pressed == 0 then wep2.StateStamp = stamp end
	end

	-- no key moved, not reloading nor aiming: nothing left to look at
	if SERVER and changed == 0 and not BashImpulse and band(buttons, IN_RELOAD) == 0 and not wep2.GetIronSightsRaw(wepv) then return end

	local time = CurTime()
	local scale = cheatScale

	if CLIENT then scale = sv_cheats:GetBool() and host_timescale:GetFloat() or 1 end

	local scaleDivider = GetTimeScale() * scale
	updateSights(ply, wepv, wep2, changed, pressed, time, scaleDivider)

	if band(depressed, IN_RELOAD) == IN_RELOAD
		and not ((SERVER and useLegacyReloads) or (CLIENT and cv_lr:GetBool()))
		and band(buttons, IN_USE) == 0
		and time <= (wep2.GetLastReloadPressed(wepv) + reload_threshold * scaleDivider)
	then
		wep2.SetLastReloadPressed(wepv, -1)
		wep2.Reload(wepv, true)
	elseif band(pressed, IN_RELOAD) == IN_RELOAD then
		wep2.SetLastReloadPressed(wepv, time)
	elseif band(buttons, IN_RELOAD) ~= 0 and band(buttons, IN_USE) == 0
		and time > wep2.GetLastReloadPressed(wepv) + reload_threshold * scaleDivider then
		wep2.CheckAmmo(wepv)
	end

	if BashImpulse then
		if wep2.AltAttack then
			wep2.AltAttack(wepv)
		end
	end
end

hook.Add("FinishMove", "TFAFinishMove", FinishMove)

local function TFABashZoom(plyv, cusercmd)
	local zoom = cusercmd:KeyDown(IN_ZOOM)

	if SERVER and not sp and not zoom then return end
	if plyv:InVehicle() and not plyv:GetAllowWeaponsInVehicle() then return end

	if plyv:GetInfoNum("cl_tfa_keys_bash", 0) ~= 0 then
		if (sp or CLIENT) and plyv.tfa_bash_hack then
			cusercmd:SetImpulse(TFA.BASH_IMPULSE)
		end

		return
	end

	if zoom then
		local wepv = plyv:GetActiveWeapon()

		if IsValid(wepv) and wepv.IsTFAWeapon and wepv.AltAttack then
			cusercmd:RemoveKey(IN_ZOOM)
			cusercmd:SetImpulse(TFA.BASH_IMPULSE)
		end
	end
end

hook.Add("StartCommand", "TFABashZoom", TFABashZoom)

--[[
Hook: PlayerSpawn
Function: Extinguishes players, zoom cleanup
Used For:  Fixes incendiary bullets post-respawn
]]
--
hook.Add("PlayerSpawn", "TFAExtinguishQOL", function(plyv)
	if IsValid(plyv) and plyv:IsOnFire() then
		plyv:Extinguish()
	end
end)

local sv_tfa_weapon_weight = GetConVar("sv_tfa_weapon_weight")
local useWeight = sv_tfa_weapon_weight:GetBool()

if SERVER then
	cvars.AddChangeCallback("sv_tfa_weapon_weight", function()
		useWeight = sv_tfa_weapon_weight:GetBool()
	end, "TFA_SetupMove")
end

--[[
Hook: SetupMove
Function: Modify movement speed
Used For:  Weapon slowdown, ironsights slowdown
]]
--
hook.Add("SetupMove", "tfa_setupmove", function(plyv, movedata, commanddata)
	local wepv, wep2 = GetActiveTFAWeapon(plyv)
	if not wepv then return end
	if SERVER and not useWeight or CLIENT and not sv_tfa_weapon_weight:GetBool() then return end

	local progress = wep2.GetIronSightsProgress(wepv)
	local speedmult = wep2.StatFinalL.RegularMoveSpeedMultiplier or wep2.GetStatL(wepv, "RegularMoveSpeedMultiplier", 1)

	if progress > 0 then
		speedmult = Lerp(progress, speedmult, wep2.GetStatL(wepv, "AimingDownSightsSpeedMultiplier", 1))
	end

	if speedmult == 1 then return end

	movedata:SetMaxClientSpeed(movedata:GetMaxClientSpeed() * speedmult)

	local forward, side = commanddata:GetForwardMove(), commanddata:GetSideMove()
	if forward ~= 0 then commanddata:SetForwardMove(forward * speedmult) end
	if side ~= 0 then commanddata:SetSideMove(side * speedmult) end
end)

--[[
Hook: InitPostEntity
Function: Patches or removes other hooks that breaking or changing behavior of our weapons in a negative way
Used For: Fixing our stuff
]]
--

local function FixInvalidPMHook()
	if not CLIENT then return end

	local hookTable = hook.GetTable()

	if hookTable["PostDrawViewModel"] and hookTable["PostDrawViewModel"]["Set player hand skin"] then
		local targetFunc = hookTable["PostDrawViewModel"]["Set player hand skin"]
		if not targetFunc then return end

		local cv_shouldfix = GetConVar("cl_tfa_fix_pmhands_hook") or CreateClientConVar("cl_tfa_fix_pmhands_hook", "1", true, false, "Fix hands skin hook for CaptainBigButt's (and others) playermodels (Change requires map restart)")

		if not cv_shouldfix:GetBool() then return end

		print("[TFA Base] The playermodels you have installed breaks the automatic rig parenting for Insurgency and CS:GO weapons. The fix is applied but it's more of a band-aid, the solution would be to either fix this properly on author's side or to uninstall the addon.")

		if CLIENT and debug and debug.getinfo then
			local funcPath = debug.getinfo(targetFunc).short_src

			print("Type whereis " .. funcPath .. " in console to see the conflicting addon.")
		end

		hook.Remove("PostDrawViewModel", "Set player hand skin")
		hook.Add("PreDrawPlayerHands", "Set player hand skin BUT FIXED", function(hands, vm, ply, weapon, flags)
			if hands:SkinCount() == ply:SkinCount() then
				hands:SetSkin(ply:GetSkin())
			end
		end)
	end
end

local function PatchSiminovSniperHook()
	if not CLIENT then return end -- that hook is clientside only

	local hookTable = hook.GetTable()

	if hookTable["CreateMove"] and hookTable["CreateMove"]["SniperCreateMove"] then
		local SniperCreateMove = hookTable["CreateMove"]["SniperCreateMove"] -- getting the original function
		if not SniperCreateMove then return end

		local cv_shouldfix = GetConVar("cl_tfa_fix_siminov_scopes") or CreateClientConVar("cl_tfa_fix_siminov_scopes", "1", true, false, "Patch Siminov's sniper overlay hook with weapon base check (Change requires map restart)")

		if not cv_shouldfix:GetBool() then return end

		local PatchedSniperCreateMove = function(cmd) -- wrapping their function with our check
			local ply = LocalPlayer()

			if IsValid(ply) and IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon().IsTFAWeapon then
				return
			end

			SniperCreateMove(cmd)
		end

		hook.Remove("CreateMove", "SniperCreateMove") -- removing original hook
		hook.Add("CreateMove", "SniperCreateMove_PatchedByTFABase", PatchedSniperCreateMove) -- creating new hook with wrap
	end
end

hook.Add("InitPostEntity", "tfa_unfuckeverything", function()
	FixInvalidPMHook()
	PatchSiminovSniperHook()
end)

--[[
Hook: PlayerSwitchFlashlight
Function: Flashlight toggle
Used For: Switching flashlight on weapon and blocking HEV flashlight
]]
--
hook.Add("PlayerSwitchFlashlight", "tfa_toggleflashlight", function(plyv, toEnable)
	if CLIENT then return end -- this is serverside hook GO AWAY
	-- fuck you source
	-- where is fucking prediction??!??!?!?/

	if not IsValid(plyv) or not toEnable then return end -- allow disabling HEV flashlight

	local wepv = plyv:GetActiveWeapon()

	if IsValid(wepv) and wepv.IsTFAWeapon and (wepv:GetStatL("FlashlightAttachmentName") ~= nil or wepv:GetStatL("FlashlightAttachment", 0) > 0) then
		-- wepv:ToggleFlashlight()

		return false
	end
end)

--[[
Hook: SetupMove
Function: Update players NW2 variable
Used For: Walking animation NW2 var
]]
--
local isWalking = setmetatable({}, {__mode = "k"})

hook.Add("SetupMove", "tfa_checkforplayerwalking", function(plyv, mvdatav, cmdv)
	if SERVER then
		local walking = mvdatav:GetForwardSpeed() ~= 0 or mvdatav:GetSideSpeed() ~= 0

		-- only set from here: nothing to ask the engine while it does not change
		if isWalking[plyv] ~= walking then
			isWalking[plyv] = walking
			GetTable(plyv).TFA_LastIsWalking = walking

			if plyv:GetNW2Bool("TFA_IsWalking") ~= walking then
				plyv:SetNW2Bool("TFA_IsWalking", walking)
			end
		end

		return
	end

	if not ENTITY.IsValid(plyv) or not mvdatav then return end

	if mvdatav:GetForwardSpeed() ~= 0 or mvdatav:GetSideSpeed() ~= 0 then
		if not plyv:GetNW2Bool("TFA_IsWalking") then
			plyv:SetNW2Bool("TFA_IsWalking", true)
		end
	elseif plyv:GetNW2Bool("TFA_IsWalking") then
		plyv:SetNW2Bool("TFA_IsWalking", false)
	end
end)

--[[
Hook: PreDrawOpaqueRenderables
Function: Calls SWEP:PreDrawOpaqueRenderables()
Used For: whatever draw stuff you need lol
]]
--
hook.Add("PreDrawOpaqueRenderables", "tfaweaponspredrawopaque", function()
	-- player.Iterator reuses a cached list; player.GetAll allocated a table per render pass
	for _, v in player.Iterator() do
		local wepv = v:GetActiveWeapon()

		if IsValid(wepv) and wepv.IsTFAWeapon and wepv.PreDrawOpaqueRenderables then
			wepv:PreDrawOpaqueRenderables()
		end
	end
end)

--[[
Hook: EntityTakeDamage
Function: Applies physics damage to Combine Turrets
Used For: Knocking up Combine Turrets with TFA Base weapons
]]
--
hook.Add("EntityTakeDamage", "TFA_TurretPhysics", function(entv, dmg)
	if entv:GetClass() == "npc_turret_floor" then
		entv:TakePhysicsDamage(dmg)
	end
end)

--[[
Hook: HUDPaint
Function: Calls another hook
Used For: Hook that notifies when player is fully loaded.
]]
--
hook.Add("HUDPaint", "TFA_TRIGGERCLIENTLOAD", function()
	if LocalPlayer():IsValid() then
		hook.Remove("HUDPaint", "TFA_TRIGGERCLIENTLOAD")

		hook.Run("TFA_ClientLoad")
	end
end)

--[[
Hook: InitPostEntity
Function: Wraps SWEP:Think functions
Used For: Patching old, broken weapons that override SWEP:Think without calling baseclass
]]
--
local PatchClassBlacklisted = {
	tfa_gun_base = true,
	tfa_melee_base = true,
	tfa_bash_base = true,
	tfa_bow_base = true,
	tfa_knife_base = true,
	tfa_nade_base = true,
	tfa_sword_advanced_base = true,
	tfa_cssnade_base = true,
	tfa_shotty_base = true,
	tfa_akimbo_base = true,
	tfa_3dbash_base = true,
	tfa_3dscoped_base = true,
	tfa_scoped_base = true,
}

local PatchEnsureFunctions = {
	"Think",
	"PreDrawViewModel",
	-- "PostDrawViewModel", -- no override in the base, yet
}

local cv_shouldpatchthink = GetConVar("sv_tfa_backcompat_patchswepthink") or CreateConVar("sv_tfa_backcompat_patchswepthink", "1", CLIENT and {FCVAR_REPLICATED} or {FCVAR_REPLICATED, FCVAR_ARCHIVE, FCVAR_NOTIFY}, "Enable patching of old weapons that override SWEP:Think function to work with newer version of the base?\n\tDISABLING THIS IS NOT RECOMMENDED AND MAY LEAD TO NON-FUNCTIONING WEAPONS!")

hook.Add("InitPostEntity", "TFA_PatchThinkOverride", function()
	if not cv_shouldpatchthink:GetBool() then return end
	if not debug or not debug.getinfo then return end

	for _, wepRefTable in ipairs(weapons.GetList()) do
		local class = wepRefTable.ClassName

		if PatchClassBlacklisted[class] or not weapons.IsBasedOn(class, "tfa_gun_base") then continue end

		local wepRealTbl = weapons.GetStored(class)

		for _, funcName in ipairs(PatchEnsureFunctions) do
			local func = wepRealTbl[funcName]
			if not func then continue end

			local info = debug.getinfo(func, "S")
			if not info or not info.linedefined or not info.lastlinedefined then continue end

			local src = info.short_src

			if src:StartsWith("addons/") then
				src = src:gsub("^addons/[^%0:/]+/", "")
			end

			local luafile = file.Read(src:sub(5), "LUA")
			if not luafile or luafile == "" then continue end

			local lua = luafile:gsub("\r\n","\n"):gsub("\r","\n"):Split("\n")

			local pattern1 = "BaseClass%s*%.%s*" .. funcName .. "%s*%(" -- BaseClass.Think(
			local pattern2 = "BaseClass%s*%[%s*['\"]%s*" .. funcName .. "%s*['\"]%s*%]%s*%(" -- BaseClass["Think"]( or BaseClass['Think'](
			for i = info.linedefined, info.lastlinedefined do
				local line = lua[i]

				if not line or line:find(pattern1) or line:find(pattern2) then goto FUNCFOUND end
			end

			print(("[TFA Base] Weapon %s (%s) is overriding SWEP:%s() function without calling baseclass!"):format(wepRefTable.ClassName, info.short_src, funcName))

			local BaseClass = baseclass.Get(wepRealTbl.Base)
			local baseFunc = BaseClass[funcName]

			wepRealTbl[funcName .. "FuncUnwrapped"] = wepRealTbl[funcName .. "FuncUnwrapped"] or func
			wepRealTbl[funcName] = function(self, ...)
				local result = baseFunc(self, ...)
				local result2 = wepRealTbl[funcName .. "FuncUnwrapped"](self, ...)

				return result2 ~= nil and result2 or result
			end

			::FUNCFOUND::
		end
	end
end)
