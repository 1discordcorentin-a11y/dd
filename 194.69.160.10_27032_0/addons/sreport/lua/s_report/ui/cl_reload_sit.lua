-- oink.industries
-- lua source: addons/sreport/lua/s_report/ui/cl_reload_sit.lua
local slib = _G.slib
local reload_font, gap = slib.createFont("Roboto", 18), slib.getTheme("margin")
local add_ico, remove_ico = Material("sreport/plus.png", "smooth noclamp"), Material("sreport/return.png", "smooth noclamp")
local ico_size = slib.getScaledSize(22, "y")
local green_col, red_col = Color(40,200,40), Color(200,40,40)

local y_offset = ico_size

local pressed

hook.Add("HUDPaint", "sR:ReloadToSit", function()
    local lply = LocalPlayer()

    if !GetGlobalBool("sReport.CanCreateSits", false) or !IsValid(lply) or !sReport.HasPermission(lply, "sReport_Sit") then return end

    local activeWep = lply:GetActiveWeapon()

    if !IsValid(activeWep) or activeWep:GetClass() != "weapon_physgun" then return end

    local down = lply:KeyDown(IN_RELOAD)
    local justPressed = down and !pressed
    pressed = down

    local holdPly = activeWep:GetNWEntity("sR:PickedupPly")

    if !IsValid(holdPly) or !holdPly:IsPlayer() then return end

    local ownSit, targetSit = sReport.GetNetVar(lply, "sit"), sReport.GetNetVar(holdPly, "sit")
    local add_to_sit = !ownSit and !targetSit
    local remove = ownSit and ownSit == targetSit and sReport.hasSitPerms(lply, ownSit)
    if justPressed and (add_to_sit or remove or (targetSit and targetSit != ownSit)) then
        net.Start("sReport:Networking")
        net.WriteUInt(4, 3)
        net.WriteEntity(holdPly)
        net.SendToServer()
    end
    if !add_to_sit and !remove then return end

    local w, h = ScrW(), ScrH()
    surface.SetDrawColor(add_to_sit and green_col or red_col)
    surface.SetMaterial(add_to_sit and add_ico or remove_ico)
    surface.DrawTexturedRect(w * .5 - ico_size * .5, h * .5 + y_offset, ico_size, ico_size)

    draw.SimpleText(add_to_sit and slib.getLang("sreport", sReport.config.language, "add_to_sit") or slib.getLang("sreport", sReport.config.language, "remove_from_sit"), reload_font, w * .5, h * .5 + gap * 3 + ico_size + y_offset, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)
