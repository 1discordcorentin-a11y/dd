-- oink.industries
-- lua source: addons/marnal_base_tfa/lua/autorun/marnal_memory.lua
-- Lua frees its memory in cycles made of small steps, except for one stage that visits in one go every Vector, Angle and
-- matrix thrown away since the previous cycle. Left alone, the game waits for its memory to double before starting a
-- cycle: that stage then freezes the image. Here a cycle starts as soon as the previous one ends, and is paced to finish
-- before too much has been thrown away: how much is worked out from the length of that stage in the previous cycles.
-- A cycle also visits all the memory in use, however little was thrown away: when cycles this frequent would take too much
-- of the time, they get rarer and that stage longer.

if SERVER then AddCSLuaFile() end

local collect, SysTime = collectgarbage, SysTime
local min, max = math.min, math.max

local LONGEST_STAGE = SERVER and 0.008 or 0.010 -- seconds, what the pace aims at
local IMAGE_SHARE = 0.5 -- of an average image: a slow one hides a longer stage
local LONG_STAGE = 0.025 -- seconds, accepted for the cycles to stay under the first of these shares of the time
local LOW_COST, HIGH_COST = 0.03, 0.06 -- the second one is never exceeded
local MIN_GROWTH, MAX_GROWTH = SERVER and 0.15 or 0.05, 1 -- share of the memory in use a cycle may let through
local TIME_SHARE = 0.1 -- of the time between two calls, more only for a cycle that is late
local MAX_INTERVAL = 0.05 -- a frozen image does not give more time to the next one
local MIN_WORK_LEFT = 0.15 -- share of the previous cycle still expected when this one lasts longer
local STEP_SIZE = 1000 -- "setstepmul": about 10 microseconds per step; 200 is the value of the game

local active = false
local called = 0
local kept = 0 -- memory after the last call: nothing is freed between two calls
local grown, growth = 0, 8 * 1024 -- since the start of the cycle, and allowed
local spent, work = 0, 0.1 -- seconds, for this cycle and for the previous one
local started, longest, calls = 0, 0, 0
local state = {}

local function endCycle(now)
	local duration = now - started
	state.memory, state.duration, state.work, state.longest, state.grown = kept / 1024, duration, spent, longest, grown / 1024

	local perSecond = grown / max(longest, 0.0001) -- of that stage
	local wanted = perSecond * LONGEST_STAGE

	if CLIENT then
		local whole = grown * spent / duration -- for cycles taking all the time
		wanted = max(perSecond * max(LONGEST_STAGE, duration / calls * IMAGE_SHARE), min(perSecond * LONG_STAGE, whole / LOW_COST), whole / HIGH_COST)
	end

	-- one slow stage may come from something else than the memory: the pace only follows it halfway
	growth = min(max((growth + min(wanted, growth * 3)) / 2, kept * MIN_GROWTH), (kept - grown) * MAX_GROWTH)
	work = spent
	grown, spent, started, longest, calls = 0, 0, now, 0, 0
end

local function clean()
	local now = SysTime()
	local allocated = max(collect("count") - kept, 0)
	grown = grown + allocated
	calls = calls + 1

	local left = max(work - spent, work * MIN_WORK_LEFT)
	local budget = allocated * left / max(growth - grown, 1)
	local limit = now + min(budget, min(now - called, MAX_INTERVAL) * TIME_SHARE * max(1, grown / growth))
	called = now

	local done

	repeat
		done = collect("step", 0)

		-- A running collector counts what is allocated between its steps as a debt, and one later step pays it in one go.
		if done then collect("stop") end

		local time = SysTime()
		longest = max(longest, time - now)
		spent = spent + time - now
		now = time
	until done or now >= limit

	collect("stop")
	kept = collect("count")

	if done then endCycle(now) end
end

jit.off(clean)

local enabled

if SERVER then
	-- The CartmanLib module can clean the memory too. Its setting decides: two cleaners would undo each other.
	local module = GetConVar("cartman_luagc_budget_us")

	function enabled()
		return not module or module:GetInt() == 0
	end
else
	local setting = CreateClientConVar("cl_marnal_memory_cleanup", "1", true, false, "Spread the cleanup of the Lua memory over the images")

	function enabled()
		return setting:GetBool()
	end
end

hook.Add("Think", "Marnal.Memory", function()
	if enabled() then
		if not active then
			active, called, kept, started = true, SysTime(), collect("count"), SysTime()
			collect("setstepmul", STEP_SIZE)
		end

		clean()
	elseif active then
		active = false
		collect("setstepmul", 200)
		collect("restart")
	end
end)

concommand.Add(SERVER and "marnal_memory" or "cl_marnal_memory", function(ply)
	if SERVER and IsValid(ply) then return end

	if not active or not state.memory then
		print("Memory cleanup: off, " .. math.Round(collect("count") / 1024) .. " MB in use")
		return
	end

	print(string.format("Memory cleanup: %d MB in use, last cycle %.1f s and %.1f MB, %.0f ms of work, longest stage %.1f ms", state.memory, state.duration, state.grown, state.work * 1000, state.longest * 1000))
end)

