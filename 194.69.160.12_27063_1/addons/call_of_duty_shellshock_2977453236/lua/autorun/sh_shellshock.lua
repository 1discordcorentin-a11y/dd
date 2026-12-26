-- oink.industries
-- lua source: addons/call_of_duty_shellshock_2977453236/lua/autorun/sh_shellshock.lua
local shellshock_enabled = CreateConVar("shellshock_enabled", 1, FCVAR_ARCHIVE + FCVAR_REPLICATED, "Enables shell shocking", 0, 1)
local shellshock_speedmp = CreateConVar("shellshock_speedmp", 0.25, FCVAR_ARCHIVE + FCVAR_REPLICATED, "Speed multiplier when shellshocked", 0, 1)

local meta = FindMetaTable("Player")

function meta:GetShellShocked()
    return self.m_bShellShocked
end

if SERVER then
    util.AddNetworkString("shellshock_status")
end

function meta:SetShellShocked(status)
    status = tobool(status)
    if status == self.m_bShellShocked then return end

    self.m_bShellShocked = status

    hook.Run("PlayerShellShocked", self, status)

    if SERVER then
        net.Start("shellshock_status")
        net.WriteEntity(self)
        net.WriteBool(status)
        net.Broadcast()
    end
end

if SERVER then
	function meta:AddShellShock(duration)
		if not self.SetShellShocked then return end
		
		duration = duration or 4.5
		
		-- Always set true (refresh effect)
		self:SetShellShocked(true)
		
		-- Unique timer per player to handle duration
		-- timer.Create overwrites existing timer of same name, preventing "stacking" of multiple off-calls
		-- It effectively refreshes the duration to the new value from *now*.
		local timerName = "gred_shellshock_reset_" .. self:SteamID64()
		timer.Create(timerName, duration, 1, function()
			if IsValid(self) and self.SetShellShocked then
				self:SetShellShocked(false)
			end
		end)
	end
end

if CLIENT then
    net.Receive("shellshock_status", function()
        local ply = net.ReadEntity()
        local status = net.ReadBool()

        if not (IsValid(ply) and ply:IsPlayer()) then return end

        ply:SetShellShocked(status)
    end)
end

hook.Add("SetupMove", "shellshock_shank", function(ply, mv)
    if not IsValid(ply) then return end
    if ply:GetShellShocked() and mv:GetMaxClientSpeed() ~= 100 then
        ply.OldClientSpeed = mv:GetMaxClientSpeed()
        mv:SetMaxClientSpeed(100)
    elseif not ply:GetShellShocked() and mv:GetMaxClientSpeed() == 100 then
        if ply.OldClientSpeed then
            mv:SetMaxClientSpeed(ply.OldClientSpeed)
        end
    end
end)

-- Old CoD sounds removed
-- sound.Add({
-- 	name = "shellshock.exit1",
-- 	channel = CHAN_STATIC,
-- 	volume = 1.0,
-- 	level = 80,
-- 	sound = "cod2/shellshock_exit.wav"
-- })
-- sound.Add({
-- 	name = "shellshock.exit2",
-- 	channel = CHAN_STATIC,
-- 	volume = 1.0,
-- 	level = 80,
-- 	sound = "mw2/shellshock_exit_v5.wav"
-- })

sound.Add({
	name = "shellshock.loop",
	channel = CHAN_STATIC,
	volume = 1.0,
	level = 80,
	sound = "shell_shock.wav" 
})
