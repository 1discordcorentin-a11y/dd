-- oink.industries
-- lua source: lua/entities/monopoly_board/cl_init.lua
include("shared.lua")
include("monopoly/sh_config.lua")

local BoardMat = Material("monopoly/board_texture.jpg", "smooth noclamp")

local ClientTokenModels = {}
local ClientTokenFloatPos = {}
local BuildingModels = {}

local IsRollingDice = false
local DiceRollEndTime = 0
local DiceVisual1, DiceVisual2 = 1, 1

local function GetSpaceCenter(posIndex)
    local cornerPos = 252  -- Midpoint of the 93-unit corner squares
    local trackCenter = 252 -- Centerline of property tiles along the track
    local step = 46

    if posIndex == 1 then return Vector(cornerPos, cornerPos, 0) end
    if posIndex == 11 then return Vector(-cornerPos, cornerPos, 0) end
    if posIndex == 21 then return Vector(-cornerPos, -cornerPos, 0) end
    if posIndex == 31 then return Vector(cornerPos, -cornerPos, 0) end

    if posIndex > 1 and posIndex < 11 then
        return Vector(207 - 23 - ((posIndex - 2) * step), trackCenter, 0)
    elseif posIndex > 11 and posIndex < 21 then
        return Vector(-trackCenter, 207 - 23 - ((posIndex - 12) * step), 0)
    elseif posIndex > 21 and posIndex < 31 then
        return Vector(-207 + 23 + ((posIndex - 22) * step), -trackCenter, 0)
    elseif posIndex > 31 and posIndex <= 40 then
        return Vector(trackCenter, -207 + 23 + ((posIndex - 32) * step), 0)
    end
    return Vector(cornerPos, cornerPos, 0)
end

local function GetLerpedSpaceCenter(fracPos)
    local idx1 = math.floor(fracPos)
    local frac = fracPos - idx1
    idx1 = ((idx1 - 1) % 40) + 1
    local idx2 = (idx1 % 40) + 1
    local p1 = GetSpaceCenter(idx1)
    local p2 = GetSpaceCenter(idx2)
    return LerpVector(frac, p1, p2)
end

local function GetTokenOffset(fracPos)
    local cfg = Monopoly.Config.TokenPositioning or {}
    local edgeDist = cfg.EdgeDistance or 0
    local fwdOff = cfg.ForwardOffset or 0
    local rtOff = cfg.RightOffset or 0

    local idx1 = math.floor(fracPos)
    local frac = fracPos - idx1
    idx1 = ((idx1 - 1) % 40) + 1
    local idx2 = (idx1 % 40) + 1

    local function getOffsetForIndex(nIdx)
        if nIdx == 1 or nIdx == 11 or nIdx == 21 or nIdx == 31 then
            return Vector(fwdOff, rtOff, 0)
        end

        if nIdx > 1 and nIdx < 11 then
            return Vector(fwdOff, edgeDist + rtOff, 0)
        elseif nIdx > 11 and nIdx < 21 then
            return Vector(-edgeDist + fwdOff, rtOff, 0)
        elseif nIdx > 21 and nIdx < 31 then
            return Vector(fwdOff, -edgeDist + rtOff, 0)
        elseif nIdx > 31 and nIdx <= 40 then
            return Vector(edgeDist + fwdOff, rtOff, 0)
        end
        return Vector(fwdOff, rtOff, 0)
    end

    local o1 = getOffsetForIndex(idx1)
    local o2 = getOffsetForIndex(idx2)
    return LerpVector(frac, o1, o2)
end

function ENT:OnRemove()
    for _, prop in pairs(ClientTokenModels) do if IsValid(prop) then prop:Remove() end end
    for _, props in pairs(BuildingModels) do
        if istable(props) then
            for _, p in pairs(props) do if IsValid(p) then p:Remove() end end
        elseif IsValid(props) then
            props:Remove()
        end
    end
    ClientTokenModels = {}
    ClientTokenFloatPos = {}
    BuildingModels = {}
end

net.Receive("Monopoly_TriggerDiceAnim", function()
    IsRollingDice = true
    DiceRollEndTime = CurTime() + 1.2
end)

function ENT:Draw()
    self:DrawModel()

    local state = self.LocalState or {}
    local boardPos = self:GetPos()
    local boardUp = self:GetUp()
    local boardForward = self:GetForward()
    local boardRight = self:GetRight()
    local scale3D = 0.08

    for sid, pData in pairs(state.Players or {}) do
        if pData.tokenIndex then
            local tokenInfo = Monopoly.Tokens[pData.tokenIndex]
            if tokenInfo then
                if not IsValid(ClientTokenModels[sid]) or ClientTokenModels[sid]:GetModel() ~= tokenInfo.model then
                    if IsValid(ClientTokenModels[sid]) then ClientTokenModels[sid]:Remove() end
                    ClientTokenModels[sid] = ClientsideModel(tokenInfo.model, RENDERGROUP_OPAQUE)
                    ClientTokenModels[sid]:SetNoDraw(true)
                end

                local tokenProp = ClientTokenModels[sid]
                if IsValid(tokenProp) then
                    local targetPos = pData.position
                    ClientTokenFloatPos[sid] = ClientTokenFloatPos[sid] or targetPos
                    
                    local diff = targetPos - ClientTokenFloatPos[sid]
                    if diff > 20 then diff = diff - 40 elseif diff < -20 then diff = diff + 40 end
                    
                    if CurTime() > (DiceRollEndTime + 1.0) and math.abs(diff) > 0.01 then
                        ClientTokenFloatPos[sid] = ClientTokenFloatPos[sid] + diff * FrameTime() * 1.8
                        ClientTokenFloatPos[sid] = (ClientTokenFloatPos[sid] - 1) % 40 + 1
                    else
                        ClientTokenFloatPos[sid] = targetPos
                    end

                    local pos2D = GetLerpedSpaceCenter(ClientTokenFloatPos[sid])
                    local offsetVec = GetTokenOffset(ClientTokenFloatPos[sid])
                    pos2D = pos2D + offsetVec

                    local tokenWorldPos = boardPos + (boardForward * (pos2D.x * scale3D)) + (boardRight * (pos2D.y * scale3D)) + (boardUp * 21.5)

                    tokenProp:SetPos(tokenWorldPos)
                    tokenProp:SetAngles(self:GetAngles())

                    tokenProp:SetMaterial("models/debug/debugwhite")
                    
                    local c = pData.color or {r = 255, g = 255, b = 255}
                    tokenProp:SetColor(Color(c.r, c.g, c.b))

                    local scale = tokenInfo.scale or 0.015
                    local mat = Matrix()
                    mat:Scale(Vector(scale, scale, scale))
                    tokenProp:EnableMatrix("RenderMultiply", mat)

                    render.SetColorModulation(c.r / 255, c.g / 255, c.b / 255)
                    tokenProp:DrawModel()
                    render.SetColorModulation(1, 1, 1)
                end
            end
        end
    end

    local bCfg = (Monopoly and Monopoly.Config and Monopoly.Config.BuildingPositioning) or {}
    local bSpacing = bCfg.HouseSpacing or 12

    for spaceIdx, houseLevel in pairs(state.Houses or {}) do
        local numIdx = tonumber(spaceIdx)
        if numIdx and houseLevel > 0 then
            local isHotel = houseLevel >= 5
            local mdlName = isHotel and Monopoly.Config.Models.Hotel or Monopoly.Config.Models.House
            local count = isHotel and 1 or houseLevel

            local cfgType = isHotel and (bCfg.Hotel or {}) or (bCfg.House or {})
            local bHeight = cfgType.HeightOffset or 22
            local bDepth = cfgType.DepthOffset or 0
            local bShift = cfgType.ShiftOffset or 0
            local bRot = cfgType.RotationOffset or 0
            local bScale = cfgType.Scale or (isHotel and 0.015 or 0.008)

            BuildingModels[numIdx] = BuildingModels[numIdx] or {}
            for i = 1, count do
                if not IsValid(BuildingModels[numIdx][i]) or BuildingModels[numIdx][i]:GetModel() ~= mdlName then
                    if IsValid(BuildingModels[numIdx][i]) then BuildingModels[numIdx][i]:Remove() end
                    BuildingModels[numIdx][i] = ClientsideModel(mdlName, RENDERGROUP_OPAQUE)
                    BuildingModels[numIdx][i]:SetNoDraw(true)
                end

                local bProp = BuildingModels[numIdx][i]
                if IsValid(bProp) then
                    local pos2D = GetSpaceCenter(numIdx)
                    local offsetF = isHotel and 0 or ((i - (count + 1) / 2) * bSpacing) 
                    local lateral = offsetF + bShift
                    local depth = bDepth

                    local xOff, yOff = 0, 0

                    if numIdx > 1 and numIdx < 11 then
                        xOff = -lateral
                        yOff = -depth
                    elseif numIdx > 11 and numIdx < 21 then
                        xOff = depth
                        yOff = -lateral
                    elseif numIdx > 21 and numIdx < 31 then
                        xOff = lateral
                        yOff = depth
                    elseif numIdx > 31 and numIdx <= 40 then
                        xOff = -depth
                        yOff = lateral
                    end
                    
                    local bWorldPos = boardPos + (boardForward * ((pos2D.x + xOff) * scale3D)) + (boardRight * ((pos2D.y + yOff) * scale3D)) + (boardUp * bHeight)
                    bProp:SetPos(bWorldPos)
                    
                    local targetAng = (boardPos - bWorldPos):Angle()
                    targetAng.p = 0 targetAng.r = 0
                    targetAng.y = targetAng.y + bRot
                    bProp:SetAngles(targetAng)

                    bProp:SetMaterial("models/debug/debugwhite")
                    
                    local bCol = isHotel and Color(220, 40, 40) or Color(40, 200, 60)
                    bProp:SetColor(bCol)

                    local mat = Matrix()
                    mat:Scale(Vector(bScale, bScale, bScale))
                    bProp:EnableMatrix("RenderMultiply", mat)

                    render.SetColorModulation(bCol.r / 255, bCol.g / 255, bCol.b / 255)
                    bProp:DrawModel()
                    render.SetColorModulation(1, 1, 1)
                end
            end
            for i = count + 1, 5 do
                if IsValid(BuildingModels[numIdx][i]) then BuildingModels[numIdx][i]:Remove() end
            end
        end
    end

    cam.Start3D2D(boardPos + (boardUp * 21.2), self:GetAngles(), scale3D)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(BoardMat)
        surface.DrawTexturedRect(-300, -300, 600, 600)

        local iCfg = (Monopoly and Monopoly.Config and Monopoly.Config.IndicatorPositioning) or {}
        local iDepth = iCfg.DepthOffset or 0
        local iShift = iCfg.ShiftOffset or 0
        local push = (iCfg.BasePush or 24) + iDepth
        local cfgWidth = iCfg.Width or 22
        local cfgHeight = iCfg.Height or 10

        if state.Properties then
            for sIdx, ownerSid in pairs(state.Properties) do
                local nIdx = tonumber(sIdx)
                local ownerData = state.Players[ownerSid]
                local spaceData = Monopoly.Board[nIdx]
                if nIdx and ownerData and spaceData then
                    local p2d = GetSpaceCenter(nIdx)
                    local offset = Vector(0,0,0)
                    
                    if nIdx == 1 then offset = Vector(-push + iShift, -push + iShift, 0)
                    elseif nIdx > 1 and nIdx < 11 then offset = Vector(-iShift, -push, 0)
                    elseif nIdx == 11 then offset = Vector(push - iShift, -push + iShift, 0)
                    elseif nIdx > 11 and nIdx < 21 then offset = Vector(push, -iShift, 0)
                    elseif nIdx == 21 then offset = Vector(push - iShift, push - iShift, 0)
                    elseif nIdx > 21 and nIdx < 31 then offset = Vector(iShift, push, 0)
                    elseif nIdx == 31 then offset = Vector(-push + iShift, push - iShift, 0)
                    elseif nIdx > 31 and nIdx <= 40 then offset = Vector(-push, iShift, 0)
                    end
                    
                    local dotPos = p2d + offset
                    local col = ownerData.color or {r=255, g=255, b=255}
                    local strokeColor = Monopoly.Config.GroupColors[spaceData.group] or Color(100, 100, 100)
                    
                    local dWidth, dHeight = cfgWidth, cfgHeight
                    if (nIdx > 1 and nIdx < 11) or (nIdx > 21 and nIdx < 31) then
                        dWidth, dHeight = cfgWidth, cfgHeight
                    elseif (nIdx > 11 and nIdx < 21) or (nIdx > 31 and nIdx <= 40) then
                        dWidth, dHeight = cfgHeight, cfgWidth
                    else
                        dWidth, dHeight = 14, 14
                    end

                    draw.RoundedBox(3, dotPos.x - (dWidth/2), dotPos.y - (dHeight/2), dWidth, dHeight, strokeColor)
                    draw.RoundedBox(2, dotPos.x - (dWidth/2) + 2, dotPos.y - (dHeight/2) + 2, dWidth - 4, dHeight - 4, Color(col.r, col.g, col.b, 255))
                end
            end
        end

        if IsRollingDice and CurTime() < DiceRollEndTime then
            DiceVisual1, DiceVisual2 = math.random(1, 6), math.random(1, 6)
        else
            IsRollingDice = false
            DiceVisual1, DiceVisual2 = state.LastRollD1 or 1, state.LastRollD2 or 1
        end

        draw.RoundedBox(6, -45, -20, 40, 40, Color(40, 40, 40, 255))
        draw.SimpleText(DiceVisual1, "DermaLarge", -25, 0, Color(240, 240, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.RoundedBox(6, 5, -20, 40, 40, Color(40, 40, 40, 255))
        draw.SimpleText(DiceVisual2, "DermaLarge", 25, 0, Color(240, 240, 240), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
