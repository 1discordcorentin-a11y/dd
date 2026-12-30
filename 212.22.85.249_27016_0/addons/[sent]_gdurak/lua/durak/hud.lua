-- oink.industries
-- lua source: addons/[sent]_gdurak/lua/durak/hud.lua
surface.CreateFont("DurakCounter", {
    font = "Roboto",
    size = 56,
    weight = 800,
})

local hide = {
    CHudHealth = true,
    CHudBattery = true,
    CHudAmmo = true,
    CHudSecondaryAmmo = true,
    CHudWeaponSelection = true,
    CHudCrosshair = true,
    CHudDamageIndicator = true,
    CHudPoisonDamageIndicator = true,
    CHudZoom = true,
}

hook.Add("HUDShouldDraw", "durak_hide", function(name)
    if hide[name] and IsValid(durak.MyTable()) then return false end
end)

hook.Add("PreDrawViewModel", "durak_vm", function()
    if IsValid(durak.MyTable()) then return true end
end)

hook.Add("HUDPaint", "durak_count", function()
    local tbl = durak.MyTable()
    if not IsValid(tbl) or tbl.state.phase == "playing" then return end

    local text = tbl:GetNWInt("Seated", 0) .. "/" .. durak.Seats
    draw.SimpleTextOutlined(text, "DurakCounter", ScrW() - 20, 20, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 2, color_black)
end)

