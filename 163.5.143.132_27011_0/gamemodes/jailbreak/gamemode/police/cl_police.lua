-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/police/cl_police.lua
-- Tased: short blue flash and blur while frozen
JailBreak.AddHook("RenderScreenspaceEffects", function()
    local ply = LocalPlayer()
    local untilT = ply:GetNW2Float("jb_stunned_until", 0)
    if CurTime() >= untilT then return end
    local f = math.Clamp((untilT - CurTime()) / JailBreak.PoliceConfig.stunTime, 0, 1)
    DrawColorModify({
        ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0.02 * f, ["$pp_colour_addb"] = 0.12 * f,
        ["$pp_colour_brightness"] = 0.05 * f, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1 - 0.6 * f,
        ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
    })
    DrawMotionBlur(0.2, 0.6 * f, 0.01)
end, "Police_StunEffect")

