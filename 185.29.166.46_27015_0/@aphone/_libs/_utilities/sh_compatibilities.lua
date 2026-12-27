-- oink.industries
-- lua source: @aphone/_libs/_utilities/sh_compatibilities.lua

hook.Add("aphone_PostLoad", "Load_Compatibilities", function()
if not CLIENT then return end

aphone.RegisterNumber({
name = aphone.L("Police"),
icon = "akulla/aphone/specialcall_police.png",
func = function()
EmergencyResponse:CreateVictimInterface(false, "")
end,
desc = aphone.L("Police_Desc"),
showcondition = function() return tobool(EmergencyResponse) end,
clr = Color(55, 79, 107)
})

aphone.RegisterNumber({
name = aphone.L("Services"),
icon = "akulla/aphone/specialcall_services.png",
func = function()
RunConsoleCommand("fleodon_services")
end,
desc = aphone.L("Services_Desc"),
showcondition = function() return tobool(FleodonServices) end,
clr = Color(55, 79, 107)
})

for k, v in pairs(aphone.SpecialCalls) do
local hasFilter = isfunction(v.filter)
local hasTeams = istable(v.teams) and not table.IsEmpty(v.teams)

if not v.name or not v.icon or (not hasFilter and not hasTeams) then continue end

aphone.RegisterNumber({
name = v.name,
icon = v.icon,
func = function()
net.Start("aphone_SpecialCall")
net.WriteUInt(k, 8)
net.SendToServer()
end,
desc = v.desc,
clr = Color(85, 130, 175)
})
end
end)

