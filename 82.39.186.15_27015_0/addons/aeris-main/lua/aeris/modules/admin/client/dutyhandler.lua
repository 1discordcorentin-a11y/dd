-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/admin/client/dutyhandler.lua
Aeris.Admin.OnDuty = Aeris.Admin.OnDuty or {}

net.Receive("Aeris.Admin:OnDuty", function()
    local pPlayer = net.ReadPlayer()
    local bOnDuty = net.ReadBool()
    Aeris.Admin.OnDuty[pPlayer] = bOnDuty

    if pPlayer == LocalPlayer() then
        if bOnDuty then
            Aeris.Admin:OpenMenu()
            LocalPlayer():ConCommand("sam cloak")
            LocalPlayer():ConCommand("noclip")
            LocalPlayer():ConCommand("sam god")
        else
            if IsValid(Aeris.Admin.vMainMenu) then
                Aeris.Admin.vMainMenu:Remove()
            end
            LocalPlayer():ConCommand("sam uncloak")
            if not Aeris.Admin.Config.DutyNoclipRanks[LocalPlayer():GetUserGroup()] then
                LocalPlayer():ConCommand("noclip")
            end
            LocalPlayer():ConCommand("sam ungod")
        end
    end
end)

function Aeris.Admin:IsOnDuty(pPlayer)
    return Aeris.Admin.OnDuty[pPlayer]
end

function Aeris.Admin:GetStaffCount()
    local iOnDuty = 0
    local iTotal = 0

    for _, pPlayer in player.Iterator() do
        local bExcluded = Aeris.Admin.Config.StaffCountExcludedRanks[pPlayer:GetUserGroup()]
        if not bExcluded and Aeris:IsStaff(pPlayer) then
            iTotal = iTotal + 1
            if Aeris.Admin:IsOnDuty(pPlayer) then
                iOnDuty = iOnDuty + 1
            end
        end
    end

    return iOnDuty, iTotal
end

function Aeris.Admin:ToggleDuty()
	local pLocal = LocalPlayer()
	if not Aeris:IsStaff(pLocal) then return end

	net.Start("Aeris.Admin:OnDuty")
	net.WriteBool(not self:IsOnDuty(pLocal))
	net.SendToServer()
end

list.Set("DesktopWindows", "AerisAdmin", {
	title = "Mode Staff",
	icon = "aeris/admin/mode_staff.png",
	init = function(_, window)
		window:Remove()
		Aeris.Admin:ToggleDuty()
	end,
})

