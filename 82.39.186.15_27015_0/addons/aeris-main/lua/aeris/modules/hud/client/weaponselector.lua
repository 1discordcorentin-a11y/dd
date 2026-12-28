-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hud/client/weaponselector.lua
local cGrey = Color(255, 255, 255, 255 * 0.2)

local alphaWep = 0
local timeWep = 0

local cacheIcon = {
    ["fight"] = Material("aeris/weaponselector/fight.png", "noclamp smooth"),
    ["keys"] = Material("aeris/weaponselector/main.png", "noclamp smooth"),
    ["evoice_megaphone"] = Material("aeris/weaponselector/megaphone.png", "noclamp smooth"),
    ["aeris_menottes"] = Material("aeris/interaction/cuff.png", "noclamp smooth"),
    ["hand"] = Material("aeris/weaponselector/main.png", "noclamp smooth"),
    ["kojin_camera"] = Material("aeris/weaponselector/camera.png", "noclamp smooth"),   
}

local renameWeapon = {
    ["keys"] = "Mains",
    ["aeris_fight_base"] = "Combat",
}

function RenderSelector()
    local nRate = 10/(1/FrameTime())

    alphaWep = Lerp(nRate, alphaWep, timeWep > CurTime() and 1 or 0)
    Aeris.HUD.flSelectorAlpha = alphaWep

    if (alphaWep <= 0.05 and timeWep < CurTime()) then
        actualWep = nil
        return
    end

    if not actualWep or not LocalPlayer():Alive() then return end

    surface.SetAlphaMultiplier(alphaWep)

    local nX, nY, nW, nH = ScrW() - RY(20), RY(500), 2, RY(180)

    local tWeapons = LocalPlayer():GetWeapons()
    local nWeapons = #tWeapons
    for weaponId, eWeapon in ipairs(tWeapons) do
        eWeapon.weaponId = weaponId
        eWeapon.scrollColor = eWeapon.scrollColor or (LocalPlayer():GetActiveWeapon() == eWeapon and 1 or 0.2)
    end

    fakeActualWep = Lerp(FrameTime()*7, fakeActualWep, actualWep)

    local iBGW, iBGH = RY(392)/2, RY(635)/2
    local RNDX = Argon.RNDX
    RNDX.DrawShadows(0,ScrW()-(iBGW)/1.8,nY-iBGH/2,iBGW,iBGH, ColorAlpha(color_black,180), 500, 500*2)

    Argon:StencilMask(function()
        surface.DrawRect(nX - RY(680), nY - nH/2, RY(680), nH)
    end, function()
        for nWeapon, eWeapon in ipairs(tWeapons) do
            do
                local mapped = cacheIcon[eWeapon.ClassName]
                if mapped then
                    if eWeapon.sIcon ~= mapped then
                        eWeapon.sIcon = mapped
                    end
                elseif eWeapon.AerisWep then
                    if eWeapon.sIcon ~= cacheIcon["fight"] then
                        eWeapon.sIcon = cacheIcon["fight"]
                    end
                end
            end
            local sPrintName = renameWeapon[eWeapon.ClassName] or eWeapon:GetPrintName()
            local nW = draw.SimpleText(sPrintName, Aeris:Font(30, "Medium"), nX - RY(50), nY + (((nWeapon - 1) - (fakeActualWep - 1)) * RY(60)), Color(255, 255, 255, eWeapon.scrollColor*255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, color_black)
            if eWeapon.sIcon then
                RNDX.DrawMaterial(0, nX - RY(40), nY + (((nWeapon - 1) - (fakeActualWep - 1)) * RY(60)) - RY(9), RY(24), RY(24), Color(255, 255, 255, eWeapon.scrollColor*255), eWeapon.sIcon)
            end
            if actualWep == nWeapon then
                eWeapon.scrollColor = Lerp(nRate, eWeapon.scrollColor, 1)
            else
                eWeapon.scrollColor = Lerp(nRate, eWeapon.scrollColor, 0.2)
            end
        end
    end)

    surface.SetAlphaMultiplier(1)
end


hook.Add("PlayerBindPress", "GM::PlayerBindPress::RenderSelector", function(pPlayer, sBind, bPressed)
    if not LocalPlayer():Alive() then
        timeWep = 0
        actualWep = nil
        return
    end

    if not bPressed then return end

    local tFurniture = Aeris.Houses and Aeris.Houses.Furniture
    if tFurniture and tFurniture.IsPlacing and tFurniture.IsPlacing() then
        timeWep = 0
        return sBind:StartsWith("slot") or nil
    end

    if Aeris.Phone.Camera:IsOpen() then
        timeWep = 0
        return sBind:StartsWith("slot") or nil
    end

    if sBind == "invnext" or sBind == "invprev" then
        timeWep = CurTime() + 2

        local tWeapons = LocalPlayer():GetWeapons()
        local nWeapons = #tWeapons

        if not actualWep then
            for nWeapon, eWeapon in ipairs(tWeapons) do
                eWeapon.weaponId = nWeapon
                eWeapon.scrollColor = eWeapon.scrollColor or (LocalPlayer():GetActiveWeapon() == eWeapon and 1 or 0.2)
                eWeapon.scrollOffset = LocalPlayer():GetActiveWeapon() == eWeapon and 1 or 0
            end
        
            actualWep = LocalPlayer():GetActiveWeapon().weaponId or 1
            fakeActualWep = actualWep
        end

        if sBind == "invnext" then
            actualWep = actualWep + 1 > nWeapons and 1 or actualWep + 1
        elseif sBind == "invprev" then
            actualWep = actualWep - 1 < 1 and nWeapons or actualWep - 1
        end

        return true
    elseif sBind == "+attack" and timeWep > CurTime() then
        if IsValid(LocalPlayer():GetWeapons()[actualWep]) then
            input.SelectWeapon(LocalPlayer():GetWeapons()[actualWep])
        end

        timeWep = 0
        return true
    end

    if sBind:StartsWith("slot") then
        return true
    end
end)

hook.Add("HUDPaint", "Aeris.HUD.Paint.WeaponSelector", function()
    if not Aeris.HUD.ShouldDraw() then return end
    RenderSelector()
end)
