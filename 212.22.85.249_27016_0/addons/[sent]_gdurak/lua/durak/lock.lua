-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/lock.lua
hook.Add("StartCommand", "durak_cmd", function(ply, cmd)
    if not IsValid(ply:GetNWEntity("DurakTable", NULL)) then return end

    cmd:SetViewAngles(ply:GetNWAngle("DurakAngle", cmd:GetViewAngles()))
    cmd:ClearMovement()
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_DUCK)
end)

