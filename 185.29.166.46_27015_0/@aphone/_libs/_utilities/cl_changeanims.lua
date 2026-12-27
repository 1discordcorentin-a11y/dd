-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl_changeanims.lua

function aphone.RequestAnim(id)
if aphone.Horizontal and id == 2 then return end

if not aphone.Horizontal and id == 1 then return end

if id == 2 and aphone.Call and aphone.Call.Infos then return end

local canRotate = id == 1 or aphone.Force_AllowHorizontal or not aphone.Running_App
or (aphone.Running_App and aphone.Running_App.Open2D ~= nil)

if not canRotate then return end

aphone.Horizontal = (id == 2)

if not aphone:Is2D() then
net.Start("aphone_AskAnim")
net.WriteUInt(id, 4)
net.SendToServer()
aphone.asking_changestate = true
elseif IsValid(aphone.MainDerma) and aphone.MainDerma.ApplyOrientation2D then
aphone.MainDerma:ApplyOrientation2D()
end
end

