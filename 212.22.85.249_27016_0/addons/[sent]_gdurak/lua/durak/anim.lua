-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/anim.lua
hook.Add("CalcMainActivity", "durak_act", function(ply, vel)
    if IsValid(ply:GetNWEntity("DurakTable", NULL)) then
        return ACT_HL2MP_IDLE, -1
    end
end)

