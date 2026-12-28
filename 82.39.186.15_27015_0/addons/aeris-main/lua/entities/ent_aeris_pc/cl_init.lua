-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_pc/cl_init.lua
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Draw()
    self:DrawModel()
end

local mPattern = Material("aeris/scoreboard/pattern.png")
local tPattern = {
    sourceSize = 500,
    scale = 1.5,
}

local function DrawFigmaPatternFill(RNDX, iX, iY, iW, iH, mMaterial, cColor, tOptions)
    tOptions = tOptions or {}

    local iSourceSize = tOptions.sourceSize or tPattern.sourceSize or 500
    local flScale = tOptions.scale or tPattern.scale or 0.5
    local iCorner = tOptions.corner or 0

    local iTile = RY(iSourceSize * flScale)
    if iTile <= 0 then return end

    local iCenterX = iX + iW / 2
    local iCenterY = iY + iH / 2
    local iBaseX = iCenterX - iTile / 2
    local iBaseY = iCenterY - iTile / 2

    local iMinCol = math.floor((iX - iBaseX) / iTile)
    local iMaxCol = math.ceil((iX + iW - iBaseX) / iTile) - 1
    local iMinRow = math.floor((iY - iBaseY) / iTile)
    local iMaxRow = math.ceil((iY + iH - iBaseY) / iTile) - 1

    local function PaintTiles()
        for iCol = iMinCol, iMaxCol do
            for iRow = iMinRow, iMaxRow do
                RNDX.DrawMaterial(
                    0,
                    iBaseX + iCol * iTile,
                    iBaseY + iRow * iTile,
                    iTile,
                    iTile,
                    cColor,
                    mMaterial
                )
            end
        end
    end

    if iCorner > 0 then
        Argon:StencilMask(function()
            RNDX.Draw(iCorner, iX, iY, iW, iH, color_white)
        end, PaintTiles)
    else
        PaintTiles()
    end
end

local function ButtonPress(ePC, iX, iY, iW, iH)
    local imgui = Aeris.PC.IMGUI
    if not imgui then return false end

    if CurTime() < (ePC._pcPressCooldown or 0) then return false end

    if imgui.IsHovering(iX, iY, iW, iH) and imgui.IsPressing() then
        ePC._pcPressCooldown = CurTime() + 0.5
        return true
    end

    return false
end

local function DrawBackground(iW, iH)
    local RNDX = Argon.RNDX
    if not RNDX then return end
    RNDX.Draw(0, 0, 0, iW, iH, Aeris:Color(33, 114, 241))
    local iPadding = RY(40)
    RNDX.Draw(RY(30), iPadding, iPadding, iW-iPadding*2, iH-iPadding*2, Aeris:Color(231, 234, 249))

    Argon:StencilMask(function()
        RNDX.Draw(RY(30), iPadding, iPadding, iW-iPadding*2, iH-iPadding*2, color_white)
    end, function()
        DrawFigmaPatternFill(RNDX, 0, 0, iW, iH, mPattern, Aeris:Color(255, 255, 255, 255 * 0.14), tPattern)
    end)
end

local iSize = RY(50)
local function DrawCursor(mx, my)
    if not mx or not my then return end
    local RNDX = Argon.RNDX
    if not RNDX then return end

    local imgui = Aeris.PC.IMGUI
    if not imgui then return end

    if imgui.IsPressing() then
        iSize = Lerp(FrameTime()*10, iSize, RY(60))
    else
        iSize = Lerp(FrameTime()*10, iSize, RY(50))
    end
    
    RNDX.DrawCircle(mx, my, iSize, color_black)
end

local function DrawStartScreen(ePC, iW, iH)
    local imgui = Aeris.PC.IMGUI
    if not imgui then return "start" end

    local RNDX = Argon.RNDX
    if not RNDX then return "start" end

    local sKey = input.LookupBinding("+use") or "e"
    draw.SimpleText("Appuyez sur "..sKey:upper().." pour commencer", Aeris:Font(RY(130), "ExtraBold"), iW/2, iH/2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if ButtonPress(ePC, 0, 0, iW, iH) then
        if LocalPlayer():GetCharacterType() == "trainer" then
            Aeris:PlaySound("error", 1)
            Aeris.Modals:CreateModal({
                title = "ERREUR",
                content = "Vous n'avez pas l'autorisation d'accéder à ce PC.",
                confirm = "OK",
                callback = function() end,
            })
            return "start"
        end

        Aeris:PlaySound("pc/enter", 2)
        return "main"
    end

    return "start"
end

local function GetVisiblePokemonIds(ePC)
    local iBoxIndex = ePC._pcBoxIndex or 1
    local tIds = {}
    local tList = Aeris.PC.GetSortedUnlockedPokemons()
    local iStartPokemonIndex = 15 * (iBoxIndex - 1) + 1

    for i = iStartPokemonIndex, iStartPokemonIndex + 14 do
        local sPokemon = tList[i]
        if not sPokemon then continue end
        if not Aeris.Config.Pokemons[sPokemon] then continue end

        tIds[#tIds + 1] = sPokemon
    end

    return tIds
end

local function RequestPokemonChange(ePC, sPokemon)
    if not IsValid(ePC) or not sPokemon or sPokemon == "" then return end

    local iUid = Aeris.PC.GetPokemonUid(sPokemon)
    if not iUid then return end

    local function send()
        net.Start("Aeris.PC:ChangePokemon")
        net.WriteEntity(ePC)
        net.WriteUInt(iUid, 32)
        net.SendToServer()
    end

    if Aeris.Shiny and Aeris.Shiny:CanChoose(sPokemon) then
        Aeris.Shiny:OpenInterface(sPokemon, send)
        return
    end

    send()
end

local function DrawMainScreen(ePC, iW, iH)
    local RNDX = Argon.RNDX
    if not RNDX then return "main" end

    local imgui = Aeris.PC.IMGUI
    if not imgui then return "main" end

    ePC._pcBoxIndex = ePC._pcBoxIndex or 1
    local iBoxIndex = ePC._pcBoxIndex

    local iBarW, iBarH = RY(1100), RY(150)
    local iBarX, iBarY = iW/2 - iBarW/2, RY(100)

    RNDX.Draw(RY(10000), iBarX, iBarY, iBarW, iBarH, Aeris:Color(252, 254, 251))
    RNDX.DrawOutlined(RY(10000), iBarX, iBarY, iBarW, iBarH, Aeris:Color(0, 0, 0, 255*0.3), RY(16))
    draw.SimpleText("Boîte "..iBoxIndex, Aeris:Font(RY(80), "Bold"), iBarX+iBarW/2, iBarY+iBarH/2, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local iButtonSize = RY(60)

    local iButton1X, iButton1Y = iBarX + RY(45), iBarY + iBarH/2 - iButtonSize/2
    RNDX.DrawMaterial(0, iButton1X, iButton1Y, iButtonSize, iButtonSize, color_black, Argon:Material("aeris/pc/left.png"))
    if ButtonPress(ePC, iButton1X, iButton1Y, iButtonSize, iButtonSize) then
        Aeris:PlaySound("pc/click", 2)
        ePC._pcBoxIndex = math.max(1, iBoxIndex - 1)
    end

    local iButton2X, iButton2Y = iBarX + iBarW - iButtonSize - RY(45), iBarY + iBarH/2 - iButtonSize/2
    RNDX.DrawMaterial(0, iButton2X, iButton2Y, iButtonSize, iButtonSize, color_black, Argon:Material("aeris/pc/right.png"))
    if ButtonPress(ePC, iButton2X, iButton2Y, iButtonSize, iButtonSize) then
        Aeris:PlaySound("pc/click", 2)
        local tList = Aeris.PC.GetSortedUnlockedPokemons()
        local iIndex = 15 * iBoxIndex + 1
        if tList[iIndex] then
            ePC._pcBoxIndex = iBoxIndex + 1
        end
    end

    -- Nombre de boîtes illimité : borné par la liste débloquée
    local tList = Aeris.PC.GetSortedUnlockedPokemons()
    ePC._pcBoxIndex = math.Clamp(ePC._pcBoxIndex, 1, math.max(1, math.ceil(#tList / 15)))
    iBoxIndex = ePC._pcBoxIndex
    local iX, iY = RY(170), RY(324)
    local iTileSize = RY(250)
    local iTileGap = RY(100)

    local iStartPokemonIndex = 15 * (iBoxIndex - 1) + 1

    for i = iStartPokemonIndex, iStartPokemonIndex + 14 do
        local sPokemon = tList[i]
        if not sPokemon then continue end

        local tPokemon = Aeris.Config.Pokemons[sPokemon]
        if not tPokemon then continue end

        local cOutline = Aeris:Color(0, 0, 0, 255*0.3)
        if imgui.IsHovering(iX, iY, iTileSize, iTileSize) then
            cOutline = Aeris:Color(33, 114, 241, 255*0.5)
        end

        RNDX.Draw(RY(30), iX, iY, iTileSize, iTileSize, Aeris:Color(252, 254, 251))
        RNDX.DrawOutlined(RY(30), iX, iY, iTileSize, iTileSize, cOutline, RY(16))

        if Aeris.PokemonIcon then
            Argon:StencilMask(function()
                RNDX.Draw(RY(30), iX+RY(16), iY+RY(16), iTileSize-RY(32), iTileSize-RY(32), color_white)
            end, function()
                surface.SetAlphaMultiplier(1)
                Aeris.PokemonIcon:Draw(RNDX, sPokemon, iX, iY, iTileSize, iTileSize)
            end)
        elseif Aeris.PC.ModelRT then
            Argon:StencilMask(function()
                RNDX.Draw(RY(30), iX+RY(16), iY+RY(16), iTileSize-RY(32), iTileSize-RY(32), color_white)
            end, function()
                surface.SetAlphaMultiplier(1)
                Aeris.PC.ModelRT:Draw(sPokemon, iX, iY, iTileSize, iTileSize)
            end)
        end

        if ButtonPress(ePC, iX, iY, iTileSize, iTileSize) then
            Aeris:PlaySound("pc/click", 2)
            local sSelectedPokemon = sPokemon

            Aeris.Modals:CreateModal({
                title = "CONFIRMER LE CHANGEMENT",
                content = "Voulez-vous vraiment changer de pokemon ?",
                confirm = "Confirmer",
                callback = function()
                    RequestPokemonChange(ePC, sSelectedPokemon)
                end,
                type = "two-choices",
                second_choice_callback = function() end,
                second_choice_text = "Annuler",
            })
        end

        iX = iX + iTileSize + iTileGap
        if iX > ((iTileSize + iTileGap) * 5) then
            iX = RY(170)
            iY = iY + iTileSize + iTileGap
        end
    end

    return "main"
end

function ENT:DrawTranslucent()
    local imgui = Aeris.PC.IMGUI
    if not imgui then return end

    local RNDX = Argon.RNDX
    if not RNDX then return end

    local iInteractDist = (Aeris.PC.Config and Aeris.PC.Config.InteractDistance) or 150
    local iDistance = LocalPlayer():GetPos():Distance(self:GetPos())

    -- Hors portée : reset uniquement CET entité, sans toucher aux autres PC
    if iDistance > iInteractDist then
        self._pcState = nil
        return
    end

    local iW, iH = 2000, 1400
    local sState = self._pcState or "start"

    if Aeris.PC.ModelRT and (sState == "main" or sState == "start") then
        Aeris.PC.ModelRT:UpdateList(GetVisiblePokemonIds(self))
    end

    if not imgui.Entity3D2D(self, Vector(-12.1, 7, 70), Angle(0, 0, 90 - 13.5), 0.0121) then
        return
    end

    self._pcState = sState
    self._pcBoxIndex = self._pcBoxIndex or 1

    DrawBackground(iW, iH)

    if self._pcState == "start" then
        self._pcState = DrawStartScreen(self, iW, iH)
    elseif self._pcState == "main" then
        self._pcState = DrawMainScreen(self, iW, iH)
    end

    local mx, my = imgui.CursorPos()
    if imgui.IsHovering(0, 0, iW, iH) then
        DrawCursor(mx, my)
    end

    imgui.End3D2D()
end
