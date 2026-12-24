-- oink.industries
-- lua source: addons/ld_identity/lua/ld_identity/client/cl_main.lua
-- LD_Identity - client router (open / ack / reject)
-- Defers while ld_homecoming or ld_hub owns the screen.
LD_Identity = LD_Identity or {}

LD_Identity._pending = nil
LD_Identity._lastOpen = nil

--[[ CloseFrame() — destroy active overlay (keeps pending/lastOpen). ]]
function LD_Identity.CloseFrame()
	timer.Remove("LD_Identity.SendTimeout")
	if LD_Identity.SFX and LD_Identity.SFX.StopFax then
		LD_Identity.SFX.StopFax(false)
	end
	if IsValid(LD_Identity._frame) then
		LD_Identity._frame:Remove()
	end
	LD_Identity._frame = nil
	LD_Identity._paper = nil
end

--[[ Dismiss() — failsafe close; clears pending so the paper does not reopen. ]]
function LD_Identity.Dismiss()
	LD_Identity._pending = nil
	LD_Identity._lastOpen = nil
	LD_Identity.CloseFrame()
end

--[[ ScreenBlocked() — true if homecoming or hub should block the paper. ]]
local function ScreenBlocked()
	if LD_Homecoming and LD_Homecoming._autoPending then
		return true
	end
	if LD_Homecoming and LD_Homecoming.IsUIOpen and LD_Homecoming.IsUIOpen() then
		return true
	end
	if LD_Hub and LD_Hub.IsOpen and LD_Hub.IsOpen() then
		return true
	end
	return false
end

--[[ ApplyOpen(payload) — show panel or stash if another UI owns the screen. ]]
local function ApplyOpen(payload)
	if not istable(payload) then return end
	LD_Identity._lastOpen = payload

	if ScreenBlocked() then
		LD_Identity._pending = payload
		return
	end

	LD_Identity._pending = nil
	LD_Identity.EnsureFonts()
	local group = payload.group
	if group == "classd" then
		LD_Identity.OpenClassD({ matricule = payload.prefill })
	elseif group == "dept" then
		LD_Identity.OpenDept({ prefill = payload.prefill, category = payload.category })
	elseif group == "scp" then
		LD_Identity.OpenScp({ scp = payload.scp, url = payload.url, brief = payload.brief })
	end
end

--[[ YieldForBlockingUI() — close identity and remember payload for resume. ]]
local function YieldForBlockingUI()
	if IsValid(LD_Identity._frame) and istable(LD_Identity._lastOpen) then
		LD_Identity._pending = LD_Identity._lastOpen
	end
	LD_Identity.CloseFrame()
end

function LD_Identity.YieldToHomecoming()
	YieldForBlockingUI()
end

function LD_Identity.YieldToHub()
	YieldForBlockingUI()
end

--[[ ResumePending() — reopen deferred paper once blockers are gone. ]]
local function ResumePending()
	local p = LD_Identity._pending
	if not istable(p) then return end
	if ScreenBlocked() then return end
	LD_Identity._pending = nil
	ApplyOpen(p)
end

--[[ ScheduleResume() — short delay so hub job-change reopen can settle. ]]
local function ScheduleResume()
	timer.Create("LD_Identity.ResumePending", 0.4, 1, function()
		ResumePending()
	end)
end

net.Receive(LD_Identity.Net.Open, function()
	local payload = {
		group = net.ReadString(),
		prefill = net.ReadString(),
		category = net.ReadString(),
		scp = net.ReadString(),
		url = net.ReadString(),
		brief = net.ReadString(),
	}
	ApplyOpen(payload)
end)

net.Receive(LD_Identity.Net.Ack, function()
	net.ReadString() -- final name
	LD_Identity._pending = nil
	LD_Identity._lastOpen = nil
	LD_Identity.CloseFrame()
end)

net.Receive(LD_Identity.Net.Reject, function()
	local reason = net.ReadString()
	if isfunction(LD_Identity._setError) then
		LD_Identity._setError(reason)
	end
	notification.AddLegacy(reason ~= "" and reason or "Refuse", NOTIFY_ERROR, 4)
	surface.PlaySound("buttons/button10.wav")
end)

hook.Add("LD_Homecoming.UIClosed", "LD_Identity.Resume", ScheduleResume)
hook.Add("LD_Homecoming.AutoSkipped", "LD_Identity.Resume", ScheduleResume)
hook.Add("LD_Hub.UIClosed", "LD_Identity.Resume", ScheduleResume)

-- Safety: close on team change; clear pending so we don't reopen wrong job paper
hook.Add("OnPlayerChangedTeam", "LD_Identity.CloseOnTeam", function(ply)
	if ply ~= LocalPlayer() then return end
	LD_Identity._pending = nil
	LD_Identity._lastOpen = nil
	LD_Identity.CloseFrame()
end)

concommand.Add("ld_identity_close", function()
	LD_Identity.CloseFrame()
end)

