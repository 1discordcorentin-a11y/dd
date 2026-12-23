-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/weapons/tfa_gun_base/common/events.lua
-- SUNSET PERF 22/12/2026 : acces directs a la table de l'arme (self2) et aux fonctions du moteur, au lieu de repasser a chaque
-- fois par Weapon.__index (recherche dans deux metatables, puis appel au moteur pour rendre la table). Meme comportement.
local WEAPON = FindMetaTable("Weapon")

local lshift = bit.lshift
local band = bit.band
local bor = bit.bor

local sp = game.SinglePlayer()
local l_CT = CurTime

-- SUNSET PERF 22/12/2026 : table de l'arme et fonctions du moteur sans passer par le __index Lua
local ENTITY = FindMetaTable("Entity")
local GetTable = ENTITY.GetTable

--[[
Function Name:  ResetEvents
Syntax: self:ResetEvents()
Returns:  Nothing.
Purpose:  Cleans up events table.
]]--
-- SUNSET PERF 29/10/2026 : appels directs depuis la table de l'arme. Voir PlayerThink dans shared.lua.
-- SUNSET PERF 22/12/2026 : appelee a chaque animation (donc a chaque balle). Seuls les mots d'etat utilises par l'arme sont
-- remis a zero (les autres y sont toujours), et seulement s'ils ne le sont pas deja. Le champ « called » des evenements
-- n'est lu que quand l'arme en a plus de 256 : on ne parcourt plus tous les evenements de l'arme pour rien.
function SWEP:ResetEvents()
	local self2 = GetTable(self)
	local lire, ecrire = self2.get_event_status_lut, self2.set_event_status_lut

	for i = 1, self2.event_table_built and self2._EventSlotCount or 8 do
		if lire[i] and lire[i](self) ~= 0 then
			ecrire[i](self, 0x00000000)
		end
	end

	self2.SetEventTimer(self, l_CT())
	-- self:SetFirstDeployEvent(false)

	if self2.event_table_overflow then
		local editcts = self2.EventTableEdict

		if editcts[0] then
			editcts[0].called = false

			for i = 1, #editcts do
				editcts[i].called = false
			end
		end
	end

	if sp then
		WEAPON.CallOnClient(self, "ResetEvents", "")
	end
end

function SWEP:GetEventPlayed(event_slot)
	local self2 = GetTable(self)

	if self2.event_table_overflow then
		return assert(self2.EventTableEdict[event_slot], string.format("Unknown event %d", event_slot)).called
	end

	local inner_index = event_slot % 32
	local outer_index = (event_slot - inner_index) / 32 + 1
	local lindex = lshift(1, inner_index)
	return band(self2.get_event_status_lut[outer_index](self), lindex) ~= 0, inner_index, outer_index, lindex
end

function SWEP:SetEventPlayed(event_slot)
	local self2 = GetTable(self)

	if self2.event_table_overflow then
		assert(self2.EventTableEdict[event_slot], string.format("Unknown event %d", event_slot)).called = true
		return
	end

	local inner_index = event_slot % 32
	local outer_index = (event_slot - inner_index) / 32 + 1
	local lindex = lshift(1, inner_index)

	self2.set_event_status_lut[outer_index](self, bor(self2.get_event_status_lut[outer_index](self), lindex))
	return inner_index, outer_index, lindex
end

--[[
Function Name:  ProcessEvents
Syntax: self:ProcessEvents().
Returns:  Nothing.
Notes: Critical for the event table to function.
Purpose:  Main SWEP function
]]--

SWEP._EventSlotCount = 0
SWEP.EventTableEdict = {}

function SWEP:DispatchLuaEvent(arg)
	local self2 = GetTable(self)
	if not self2.event_table_built then
		self2.RebuildEventEdictTable(self)
	end

	local fn = assert(assert(self2.EventTableEdict[tonumber(arg)], "No such event with edict " .. arg).value, "Event is missing a function to call")
	assert(isfunction(fn), "Event " .. arg .. " is not a Lua event")
	fn(self, self2.VMIV(self), true)
end

function SWEP:DispatchBodygroupEvent(arg)
	local self2 = GetTable(self)
	if not self2.event_table_built then
		self2.RebuildEventEdictTable(self)
	end

	local event = assert(self2.EventTableEdict[tonumber(arg)], "No such event with edict " .. arg)
	assert(isstring(event.name), "Event " .. arg .. " is missing bodygroup name to set")
	assert(isstring(event.value), "Event " .. arg .. " is missing bodygroup value to set")

	if event.view then
		self2.ViewModelBodygroups[event.name] = event.value
	end

	if event.world then
		self2.WorldModelBodygroups[event.name] = event.value
	end
end

local isstring = isstring

local function eventtablesorter(a, b)
	local sa, sb = isstring(a), isstring(b)

	if sa and not sb or not sa and sb then
		if sa then
			return false
		end

		return true
	end

	return a < b
end

function SWEP:RebuildEventEdictTable()
	local self2 = GetTable(self)
	local slot = 0

	for i = #self2.EventTableEdict, 0, -1 do
		self2.EventTableEdict[i] = nil
	end

	self2.ResetEvents(self)

	local eventtable = self2.EventTable
	eventtable.BaseClass = nil

	local keys = table.GetKeys(eventtable)
	table.sort(keys, eventtablesorter)

	for _, key in ipairs(keys) do
		local value = eventtable[key]

		if istable(value) then
			for _, event in SortedPairs(value) do
				if istable(event) then
					event.slot = slot
					slot = slot + 1

					if not event.autodetect then
						if event.type == "lua" then
							if event.server == nil then
								event.server = true
							end
						elseif event.type == "snd" or event.type == "sound" then
							if event.server == nil then
								event.server = false
							end
						elseif event.type == "bg" or event.type == "bodygroup" then
							if event.server == nil then event.server = true end
							if event.view == nil then event.view = true end
							if event.world == nil then event.world = true end
						end

						if event.client == nil then
							event.client = true
						end

						event.autodetect = true
					end

					event.called = false

					if slot > 256 and not self2.event_table_warning then
						ErrorNoHalt("[TFA Base] Weapon " .. ENTITY.GetClass(self) .. " got too many events! 256 is maximum! Event table would NOT be properly predicted this time!\n")
						self2.event_table_warning = true
					end

					self2.EventTableEdict[event.slot] = event
				end
			end
		end
	end

	self2.event_table_overflow = slot > 256
	self2._built_event_debug_string_fn = nil

	self2._EventSlotCount = math.ceil(slot / 32)
	self2._EventSlotNum = slot - 1
	self2.event_table_built = true

	-- SUNSET PERF 22/12/2026 : pour chaque animation, les bits de ses evenements dans les mots d'etat (1 ou 2 mots).
	-- ProcessEvents compare le mot a ce masque : tout est joue, rien a faire. Avant, chaque evenement de l'animation en
	-- cours etait reverifie un par un a chaque tick, meme arme au repos.
	local masques, texte = {}, false

	for key, value in pairs(eventtable) do
		if istable(value) then
			if isstring(key) then texte = true end

			local m, bon = {mot = 1, masque = 0}, slot <= 256

			for i = 1, #value do
				local event = value[i]
				if not istable(event) or not event.slot then bon = false break end

				local bit_mot = event.slot % 32
				local mot = (event.slot - bit_mot) / 32 + 1
				local un = lshift(1, bit_mot)

				if i == 1 then m.mot = mot end

				if mot == m.mot then
					m.masque = bor(m.masque, un)
				elseif not m.mot2 or m.mot2 == mot then
					m.mot2 = mot
					m.masque2 = bor(m.masque2 or 0, un)
				else
					bon = false
					break
				end
			end

			if bon then masques[value] = m end
		end
	end

	self2.SunsetEvMasques = masques
	self2.SunsetEvTexte = texte -- des animations designees par leur nom : il faut alors lire la sequence en cours
end

function SWEP:ProcessEvents(firstprediction)
	local self2 = GetTable(self)

	-- SUNSET PERF 22/12/2026 : sortie immediate quand l'animation en cours n'a pas d'evenement, ou qu'ils sont tous joues
	-- (arme au repos : presque toujours). Voir RebuildEventEdictTable.
	local masques = self2.SunsetEvMasques

	if masques and self2.event_table_built and not sp then
		local evtbl = self2.EventTable[self2.GetLastActivity(self) or -1]

		if evtbl then
			local m = masques[evtbl]

			if m and band(self2.get_event_status_lut[m.mot](self), m.masque) == m.masque
				and (not m.mot2 or band(self2.get_event_status_lut[m.mot2](self), m.masque2) == m.masque2) then
				return
			end
		elseif not self2.SunsetEvTexte then
			return
		end
	end

	local viewmodel = self2.VMIVNPC(self)
	if not viewmodel then return end

	if not self2.event_table_built then
		self2.RebuildEventEdictTable(self)
	end

	if sp and CLIENT then return end
	if sp and SERVER then return self2.ProcessEventsSP(self) end

	local ply = ENTITY.GetOwner(self)
	local isplayer = ply:IsPlayer()

	local evtbl = self2.EventTable[self2.GetLastActivity(self) or -1] or self2.EventTable[viewmodel:GetSequenceName(viewmodel:GetSequence())]
	if not evtbl then return end

	local curtime = l_CT()
	local eventtimer = self2.GetEventTimer(self)
	local is_local = CLIENT and ply == LocalPlayer()
	-- SUNSET PERF 28/10/2026 : calculee au premier evenement pas encore joue
	-- seulement (avant : a chaque tick, meme quand tous etaient joues ; 4 GetStatL,
	-- 2 chaines et un hook.Run par appel)
	local animrate

	self2.current_event_iftp = firstprediction
	self2.processing_events = true

	for i = 1, #evtbl do
		local event = evtbl[i]
		if self2.GetEventPlayed(self, event.slot) then goto CONTINUE end
		animrate = animrate or self2.GetAnimationRate(self, self2.GetLastActivity(self) or -1)
		if curtime < eventtimer + event.time / animrate then goto CONTINUE end
		self2.SetEventPlayed(self, event.slot)
		event.called = true

		if not event.autodetect then
			if event.type == "lua" then
				if event.server == nil then
					event.server = true
				end
			elseif event.type == "snd" or event.type == "sound" then
				if event.server == nil then
					event.server = false
				end
			elseif event.type == "bg" or event.type == "bodygroup" then
				if event.server == nil then event.server = true end
				if event.view == nil then event.view = true end
				if event.world == nil then event.world = true end
			end

			if event.client == nil then
				event.client = true
			end

			event.autodetect = true
		end

		if event.type == "lua" then
			if ((event.client and CLIENT and (not event.client_predictedonly or is_local)) or (event.server and SERVER)) and event.value then
				event.value(self, viewmodel, firstprediction)
			end
		elseif event.type == "snd" or event.type == "sound" then
			if SERVER then
				if event.client then
					if not isplayer and player.GetCount() ~= 0 then
						net.Start("tfaSoundEvent", true)
						net.WriteEntity(self)
						net.WriteString(event.value or "")
						net.WriteBool(event.shouldpause or false)
						net.SendPVS(ENTITY.GetPos(self))
					elseif isplayer then
						net.Start("tfaSoundEvent", true)
						net.WriteEntity(self)
						net.WriteString(event.value or "")
						net.WriteBool(event.shouldpause or false)
						-- Les sons d'anim (recharge, verrou, foley) sont RARES (pas
						-- par tir) -> on les renvoie largement comme l'origine, sinon
						-- les autres joueurs n'entendaient plus les recharges. (Le gros
						-- gain reseau reste le muzzle/douilles par tir, en PVS.)
						net.SendOmit(ply)
					end
				elseif event.server and event.value and event.value ~= "" then
					ENTITY.EmitSound(self, event.value)
				end
			elseif event.client and is_local and not sp and event.value and event.value ~= "" then
				if firstprediction or firstprediction == nil then
					if event.time <= 0.01 then
						self2.EmitSoundSafe(self, event.value)
					else
						ENTITY.EmitSound(self, event.value)
					end
				end
			end
		elseif event.type == "bg" or event.type == "bodygroup" then
			if ((event.client and CLIENT and (not event.client_predictedonly or is_local)) or
				(event.server and SERVER)) and (event.name and event.value and event.value ~= "") then

				if event.view then
					self2.ViewModelBodygroups[event.name] = event.value
				end

				if event.world then
					self2.WorldModelBodygroups[event.name] = event.value
				end
			end
		end

		::CONTINUE::
	end

	self2.processing_events = false
	self2.current_event_iftp = nil
end

-- This function is exclusively targeting singleplayer
function SWEP:ProcessEventsSP(firstprediction)
	local self2 = GetTable(self)
	local viewmodel = self2.VMIVNPC(self)
	if not viewmodel then return end

	local evtbl = self2.EventTable[self2.GetLastActivity(self) or -1] or self2.EventTable[viewmodel:GetSequenceName(viewmodel:GetSequence())]
	if not evtbl then return end

	local curtime = l_CT()
	local eventtimer = self2.GetEventTimer(self)
	local is_local = ENTITY.GetOwner(self) == Entity(1)
	local animrate = self2.GetAnimationRate(self, self2.GetLastActivity(self) or -1)

	self2.processing_events = true

	for i = 1, #evtbl do
		local event = evtbl[i]
		if self2.GetEventPlayed(self, event.slot) or curtime < eventtimer + event.time / animrate then goto CONTINUE end
		self2.SetEventPlayed(self, event.slot)
		event.called = true

		if not event.autodetect then
			if event.type == "lua" then
				if event.server == nil then
					event.server = true
				end
			elseif event.type == "snd" or event.type == "sound" then
				if event.server == nil then
					event.server = false
				end
			elseif event.type == "bg" or event.type == "bodygroup" then
				if event.server == nil then event.server = true end
				if event.view == nil then event.view = true end
				if event.world == nil then event.world = true end
			end

			if event.client == nil then
				event.client = true
			end

			event.autodetect = true
		end

		if event.type == "lua" then
			if event.value then
				if event.server then
					event.value(self, viewmodel, true)
				end

				if event.client and (not event.client_predictedonly or is_local) then
					WEAPON.CallOnClient(self, "DispatchLuaEvent", tostring(event.slot))
				end
			end
		elseif event.type == "snd" or event.type == "sound" then
			if event.client then
				net.Start("tfaSoundEvent", true)
				net.WriteEntity(self)
				net.WriteString(event.value or "")
				net.WriteBool(event.shouldpause or false)
				net.Broadcast()
			elseif event.server and event.value and event.value ~= "" then
				ENTITY.EmitSound(self, event.value)
			end
		elseif event.type == "bg" or event.type == "bodygroup" then
			if event.name and event.value and event.value ~= "" then
				if event.server then
					if event.view then
						self2.ViewModelBodygroups[event.name] = event.value
					end

					if event.world then
						self2.WorldModelBodygroups[event.name] = event.value
					end
				end

				if event.client and (not event.client_predictedonly or is_local) then
					WEAPON.CallOnClient(self, "DispatchBodygroupEvent", tostring(event.slot))
				end
			end
		end

		::CONTINUE::
	end

	self2.processing_events = false
end

function SWEP:EmitSoundSafe(snd)
	timer.Simple(0, function()
		if IsValid(self) and snd then self:EmitSound(snd) end
	end)
end

local ct, stat, statend, finalstat, waittime, lact
local STATUS_IDLE, STATUS_FIDGET = TFA.Enum.STATUS_IDLE, TFA.Enum.STATUS_FIDGET

-- SUNSET PERF 22/12/2026 : arme au repos : une lecture d'etat et c'est fini. La touche de visee qui coupe l'animation
-- d'inspection regarde maintenant l'etat de CETTE arme : avant, c'etait celui de la derniere arme traitee, donc celle d'un
-- autre joueur sur le serveur (l'inspection etait coupee chez le joueur mais pas sur le serveur, et les reglages d'une
-- autre arme etaient recalcules pour rien).
function SWEP:ProcessStatus()
	local self2 = GetTable(self)

	stat = self2.GetStatus(self)

	if stat == STATUS_IDLE then
		if not self2.GetReloadLoopCancel(self) then return end

		if self2.GetStatL(self, "PumpAction") then
			if l_CT() > WEAPON.GetNextPrimaryFire(self) and not self2.KeyDown(self, IN_ATTACK) then
				self2.DoPump(self)
			end
		else
			self2.SetReloadLoopCancel(self, false)
		end

		return
	end

	local is = self2.GetIronSightsRaw(self)
	local spr = self2.GetSprinting(self)
	local wlk = self2.GetWalking(self)
	local cst = self2.GetCustomizing(self)

	if stat == STATUS_FIDGET and is then
		self2.SetStatusEnd(self, 0)

		self2.Idle_Mode_Old = self2.Idle_Mode
		self2.Idle_Mode = TFA.Enum.IDLE_BOTH
		self2.ClearStatCache(self, "Idle_Mode")
		self2.ChooseIdleAnim(self)

		if sp then
			WEAPON.CallOnClient(self, "ChooseIdleAnim", "")
		end

		self2.Idle_Mode = self2.Idle_Mode_Old
		self2.ClearStatCache(self, "Idle_Mode")
		self2.Idle_Mode_Old = nil
		statend = -1
	end

	-- SUNSET PERF 29/10/2026 : appels directs dans la table de l'arme (voir PlayerThink dans
	-- shared.lua)
	is = self2.GetIronSights(self)
	stat = self2.GetStatus(self)
	statend = self2.GetStatusEnd(self)

	ct = l_CT()

	if stat ~= TFA.Enum.STATUS_IDLE and ct > statend then
		self2.SetFirstDeployEvent(self, false)
		finalstat = TFA.Enum.STATUS_IDLE

		--Holstering
		if stat == TFA.Enum.STATUS_HOLSTER then
			finalstat = TFA.Enum.STATUS_HOLSTER_READY
			self2.SetStatusEnd(self, ct)
		elseif stat == TFA.Enum.STATUS_HOLSTER_READY then
			self2.FinishHolster(self)
			finalstat = TFA.Enum.STATUS_HOLSTER_FINAL
			self2.SetStatusEnd(self, ct + 0.6)
		elseif stat == TFA.Enum.STATUS_RELOADING_LOOP_START_EMPTY then
			--Shotgun Reloading from empty
			if not self2.IsJammed(self) then
				self2.InsertPrimaryAmmo(self, self2.GetStatL(self, "LoopedReloadInsertAmount", 1))
			end

			if self2.Ammo1(self) <= 0 or WEAPON.Clip1(self) >= self2.GetPrimaryClipSize(self) or self2.GetReloadLoopCancel(self) then
				finalstat = TFA.Enum.STATUS_RELOADING_LOOP_END
				local _, tanim, ttype = self2.ChooseShotgunPumpAnim(self)
				self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
				self2.SetReloadLoopCancel(self, false)

				if not self2.GetReloadLoopCancel(self) then
					self2.SetJammed(self, false)
				end
			else
				lact = self2.GetLastActivity(self)
				waittime = self2.GetActivityLength(self, lact, false) - self2.GetActivityLength(self, lact, true)

				if waittime > 0.01 then
					finalstat = TFA.Enum.STATUS_RELOADING_WAIT
					self2.SetStatusEnd(self, ct + waittime)
				else
					finalstat = self2.LoadShell(self)
				end

				self2.SetJammed(self, false)
				--finalstat = self:LoadShell()
				--self:SetStatusEnd( self:GetNextPrimaryFire() )
			end
		elseif stat == TFA.Enum.STATUS_RELOADING_LOOP_START then
			--Shotgun Reloading
			finalstat = self2.LoadShell(self)
		elseif stat == TFA.Enum.STATUS_RELOADING_LOOP then
			self2.InsertPrimaryAmmo(self, self2.GetStatL(self, "LoopedReloadInsertAmount", 1))
			lact = self2.GetLastActivity(self)

			if self2.GetActivityLength(self, lact, true) < self2.GetActivityLength(self, lact, false) - 0.01 then
				local sht = self2.GetStatL(self, "LoopedReloadInsertTime")

				if sht then
					sht = sht / self2.GetAnimationRate(self, ACT_VM_RELOAD)
				end

				waittime = (sht or self2.GetActivityLength(self, lact, false)) - self2.GetActivityLength(self, lact, true)
			else
				waittime = 0
			end

			if waittime > 0.01 then
				finalstat = TFA.Enum.STATUS_RELOADING_WAIT
				self2.SetStatusEnd(self, ct + waittime)
			else
				if self2.Ammo1(self) <= 0 or WEAPON.Clip1(self) >= self2.GetPrimaryClipSize(self) or self2.GetReloadLoopCancel(self) then
					finalstat = TFA.Enum.STATUS_RELOADING_LOOP_END
					local _, tanim, ttype = self2.ChooseShotgunPumpAnim(self)
					self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
					self2.SetReloadLoopCancel(self, false)
				else
					finalstat = self2.LoadShell(self)
				end
			end
		elseif stat == TFA.Enum.STATUS_RELOADING then
			self2.CompleteReload(self)
			lact = self2.GetLastActivity(self)
			waittime = self2.GetActivityLength(self, lact, false) - self2.GetActivityLength(self, lact, true)

			if waittime > 0.01 then
				finalstat = TFA.Enum.STATUS_RELOADING_WAIT
				self2.SetStatusEnd(self, ct + waittime)
			end
		elseif stat == TFA.Enum.STATUS_SILENCER_TOGGLE then
			--self:SetStatusEnd( self:GetNextPrimaryFire() )
			self2.SetSilenced(self, not self2.GetSilenced(self))
			self2.Silenced = self2.GetSilenced(self)
		elseif stat == TFA.Enum.STATUS_RELOADING_WAIT and self2.GetStatL(self, "LoopedReload") then
			if self2.Ammo1(self) <= 0 or WEAPON.Clip1(self) >= self2.GetPrimaryClipSize(self) or self2.GetReloadLoopCancel(self) then
				finalstat = TFA.Enum.STATUS_RELOADING_LOOP_END
				local _, tanim, ttype = self2.ChooseShotgunPumpAnim(self)
				self2.SetStatusEnd(self, ct + self2.GetActivityLength(self, tanim, false, ttype))
				--self:SetReloadLoopCancel( false )
			else
				finalstat = self2.LoadShell(self)
			end
		elseif stat == TFA.Enum.STATUS_RELOADING_LOOP_END and self2.GetStatL(self, "LoopedReload") then
			self2.SetReloadLoopCancel(self, false)
		elseif self2.GetStatL(self, "PumpAction") and stat == TFA.Enum.STATUS_PUMP then
			self2.SetReloadLoopCancel(self, false)
		elseif stat == TFA.Enum.STATUS_SHOOTING and self2.GetStatL(self, "PumpAction") then
			if WEAPON.Clip1(self) == 0 and self2.GetStatL(self, "PumpAction").value_empty then
				--finalstat = TFA.Enum.STATUS_PUMP_READY
				self2.SetReloadLoopCancel(self, true)
			elseif (self2.GetStatL(self, "Primary.ClipSize") < 0 or WEAPON.Clip1(self) > 0) and self2.GetStatL(self, "PumpAction").value then
				--finalstat = TFA.Enum.STATUS_PUMP_READY
				self2.SetReloadLoopCancel(self, true)
			end
		end

		--self:SetStatusEnd( math.huge )
		self2.SetStatus(self, finalstat)

		local sightsMode = self2.GetStatL(self, "Sights_Mode")
		local sprintMode = self2.GetStatL(self, "Sprint_Mode")
		local walkMode = self2.GetStatL(self, "Walk_Mode")
		local customizeMode = self2.GetStatL(self, "Customize_Mode")

		local smi = sightsMode ~= TFA.Enum.LOCOMOTION_LUA
		local spi = sprintMode ~= TFA.Enum.LOCOMOTION_LUA
		local wmi = walkMode ~= TFA.Enum.LOCOMOTION_LUA
		local cmi = customizeMode ~= TFA.Enum.LOCOMOTION_LUA

		if
			not TFA.Enum.ReadyStatus[stat] and
			stat ~= TFA.Enum.STATUS_SHOOTING and
			stat ~= TFA.Enum.STATUS_PUMP and
			finalstat == TFA.Enum.STATUS_IDLE and
			((smi or spi) or (cst and cmi))
		then
			is = self2.GetIronSights(self, true)

			if (is and smi) or (spr and spi) or (wlk and wmi) or (cst and cmi) then
				local success, _ = self2.Locomote(self, is and smi, is, spr and spi, spr, wlk and wmi, wlk, cst and cmi, cst)

				if success == false then
					self2.SetNextIdleAnim(self, -1)
				else
					self2.SetNextIdleAnim(self, math.max(self2.GetNextIdleAnim(self), ct + 0.1))
				end
			end
		end

		self2.LastBoltShoot = nil

		if self2.GetBurstCount(self) > 0 then
			if finalstat ~= TFA.Enum.STATUS_SHOOTING and finalstat ~= TFA.Enum.STATUS_IDLE then
				self2.SetBurstCount(self, 0)
			elseif self2.GetBurstCount(self) < self2.GetMaxBurst(self) and WEAPON.Clip1(self) > 0 then
				self2.PrimaryAttack(self)
			else
				self2.SetBurstCount(self, 0)
				WEAPON.SetNextPrimaryFire(self, self2.GetNextCorrectedPrimaryFire(self, self2.GetBurstDelay(self)))
			end
		end
	end

	-- (le cas STATUS_IDLE avec une pompe a finir est traite en haut)
	if stat == STATUS_IDLE and self2.GetReloadLoopCancel(self) then
		if self2.GetStatL(self, "PumpAction") then
			if ct > WEAPON.GetNextPrimaryFire(self) and not self2.KeyDown(self, IN_ATTACK) then
				self2.DoPump(self)
			end
		else
			self2.SetReloadLoopCancel(self, false)
		end
	end
end

