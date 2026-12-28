-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/attacks.lua
local tTempAttacks = {}

local COLOR_BRAND = Color(28, 123, 236)
local COLOR_DARKEN = Color(0, 0, 0, 255 * 0.28)
local COLOR_WHITE_22 = Color(255, 255, 255, 255 * 0.22)
local COLOR_WHITE_35 = Color(255, 255, 255, 255 * 0.35)
local COLOR_WHITE_60 = Color(255, 255, 255, 255 * 0.6)
local COLOR_INK_45 = Color(11, 34, 82, 255 * 0.45)
local COLOR_INK_65 = Color(11, 34, 82, 255 * 0.65)
local COOLDOWN_ALPHA = 0.85

local mGradient = Material("vgui/gradient-r", "smooth noclamp")

local function GetSelectedAttackID()
    local pLocal = LocalPlayer()
    if not IsValid(pLocal) then return "" end
    return pLocal:GetFightSelectedAttack()
end

hook.Add("HUDPaint", "Aeris.HUD.Attacks", function()

    if not Aeris.HUD.ShouldDraw() then return end
    local pLocal = LocalPlayer()

    local eCurrentWep = pLocal:GetActiveWeapon()
    if not IsValid(eCurrentWep) then return end
    if eCurrentWep:GetClass() != "aeris_fight_base" then return end

    if IsValid(Aeris.NPC.vDialog) then return end
    if not Aeris.Fight then return end

    local RNDX = Argon.RNDX
    if not RNDX then return end

    local tAttacks = Aeris.Fight:GetHUDAttacks(pLocal)
    local sSelectedAttackID = GetSelectedAttackID()

    local iAttackW, iSelectedW, iAttackH = RY(280), RY(300), RY(60)
    local iRight = ScrW() - RY(40)
    local iAttackY = ScrH() - iAttackH - RY(40)
    local iRadius = iAttackH / 2
    local iKeySize, iIconSize = RY(32), RY(48)

    for _, tAttack in ipairs(tAttacks) do

        local sKey = tAttack.id ~= "" and tAttack.id or ("slot_" .. tAttack.slot)
        tTempAttacks[sKey] = tTempAttacks[sKey] or {}
        local tTempAttack = tTempAttacks[sKey]

        local bSelected = not tAttack.empty and sSelectedAttackID == tAttack.id
        tTempAttack.width = Lerp(FrameTime() * 8, tTempAttack.width or iAttackW, bSelected and iSelectedW or iAttackW)

        local tCooldown = not tAttack.empty and tAttack.id ~= "" and Aeris.Fight:GetAttackCooldown(tAttack.id)
        local iRowW = tTempAttack.width
        local iDrawX = iRight - iRowW
        local iCenterY = iAttackY + iAttackH / 2

        local tType = Aeris.Config.PokemonTypes[tAttack.type]
        local cTypeColor = tType and tType.color1 or COLOR_BRAND

        if tCooldown then surface.SetAlphaMultiplier(COOLDOWN_ALPHA) end

        RNDX.Draw(iRadius, iDrawX, iAttackY, iRowW, iAttackH, cTypeColor)
        RNDX.DrawMaterial(iRadius, iDrawX, iAttackY, iRowW, iAttackH, COLOR_DARKEN, mGradient)
        if bSelected then
            RNDX.DrawOutlined(iRadius, iDrawX, iAttackY, iRowW, iAttackH, color_white, RY(3))
        else
            RNDX.DrawOutlined(iRadius, iDrawX, iAttackY, iRowW, iAttackH, COLOR_WHITE_35, RY(1.5))
        end

        local iKeyX = iDrawX + RY(8)
        RNDX.Draw(RY(10), iKeyX, iCenterY - iKeySize / 2, iKeySize, iKeySize, COLOR_WHITE_22)

        local sFont = Aeris.HUD.Font(18, "Bold")
        local sBind = Aeris.Bind:GetBindValue(tAttack.bind_id):upper()
        draw.SimpleText(sBind, sFont, iKeyX + iKeySize / 2, iCenterY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local cNameColor = (tAttack.empty or tCooldown) and COLOR_WHITE_60 or color_white
        local iNameX = iKeyX + iKeySize + RY(12)
        local iIconCX = iDrawX + iRowW - RY(6) - iIconSize / 2
        local iNameWidth = Argon:GetTextWidth(tAttack.name, sFont)
        local iMaxWidth = iIconCX - iIconSize / 2 - RY(10) - iNameX
        local iTextOffsetX = 0
        if iNameWidth > iMaxWidth then
            local iXTo = -iNameWidth + iMaxWidth
            local fScrollSpeed = RY(40)
            local fScrollPause = 1

            if bSelected then
                tTempAttack.text_scroll_dir = tTempAttack.text_scroll_dir or -1
                tTempAttack.text_offset_x = tTempAttack.text_offset_x or 0

                if CurTime() >= (tTempAttack.text_scroll_pause or 0) then
                    tTempAttack.text_offset_x = tTempAttack.text_offset_x
                        + tTempAttack.text_scroll_dir * FrameTime() * fScrollSpeed

                    if tTempAttack.text_offset_x <= iXTo and tTempAttack.text_scroll_dir == -1 then
                        tTempAttack.text_offset_x = iXTo
                        tTempAttack.text_scroll_dir = 1
                        tTempAttack.text_scroll_pause = CurTime() + fScrollPause
                    elseif tTempAttack.text_offset_x >= 0 and tTempAttack.text_scroll_dir == 1 then
                        tTempAttack.text_offset_x = 0
                        tTempAttack.text_scroll_dir = -1
                        tTempAttack.text_scroll_pause = CurTime() + fScrollPause
                    end
                end
            else
                tTempAttack.text_offset_x = Lerp(FrameTime() * 8, tTempAttack.text_offset_x or 0, 0)
                tTempAttack.text_scroll_dir = -1
                tTempAttack.text_scroll_pause = nil
            end
            iTextOffsetX = tTempAttack.text_offset_x or 0

            Argon:StencilMask(function()
                RNDX.Draw(0, iNameX, iAttackY, iMaxWidth, iAttackH, color_white)
            end, function()
                draw.SimpleText(tAttack.name, sFont, iNameX + iTextOffsetX, iCenterY, cNameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end)
        else
            tTempAttack.text_offset_x = 0
            tTempAttack.text_scroll_dir = nil
            tTempAttack.text_scroll_pause = nil
            draw.SimpleText(tAttack.name, sFont, iNameX, iCenterY, cNameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local iIconCY = iCenterY

        if tAttack.icon then
            RNDX.DrawCircleMaterial(iIconCX, iIconCY, iIconSize, color_white, Argon:Material(tAttack.icon))
            if bSelected then
                RNDX.DrawCircleOutlined(iIconCX, iIconCY, iIconSize, color_white, RY(3))
            else
                RNDX.DrawCircleOutlined(iIconCX, iIconCY, iIconSize, COLOR_WHITE_60, RY(2))
            end
        end

        if not tAttack.empty and tAttack.id ~= "" then
            if tCooldown then
                local fTimeLeft = tCooldown.time_left
                local fRing = math.Clamp(fTimeLeft / tCooldown.duration, 0, 1)
                local iMaskR = iIconSize / 2
                local fStart = -math.pi * 0.5
                local fSweep = 2 * math.pi * fRing
                local iSegs = math.max(3, math.ceil(64 * fRing))

                Argon:StencilMask(function()
                    surface.SetDrawColor(color_white)
                    draw.NoTexture()
                    local tWedge = {{x = iIconCX, y = iIconCY}}
                    for i = 0, iSegs do
                        local fT = i / iSegs
                        local fA = fStart + fSweep * fT
                        tWedge[#tWedge + 1] = {
                            x = iIconCX + math.cos(fA) * iMaskR,
                            y = iIconCY + math.sin(fA) * iMaskR,
                        }
                    end
                    surface.DrawPoly(tWedge)
                end, function()
                    RNDX.DrawCircle(iIconCX, iIconCY, iIconSize, COLOR_INK_65)
                end)

                draw.SimpleText(math.ceil(fTimeLeft) .. "s", sFont, iIconCX, iIconCY, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                local tCharges = Aeris.Fight:GetAttackCharges(tAttack.id)
                if tCharges then
                    RNDX.DrawCircle(iIconCX, iIconCY, iIconSize, COLOR_INK_45)
                    draw.SimpleText(
                        tCharges.remaining .. "/" .. tCharges.max,
                        sFont,
                        iIconCX,
                        iIconCY,
                        color_white,
                        TEXT_ALIGN_CENTER,
                        TEXT_ALIGN_CENTER
                    )
                end
            end
        end

        surface.SetAlphaMultiplier(1)

        iAttackY = iAttackY - iAttackH - RY(10)

    end

end)

