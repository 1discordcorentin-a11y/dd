-- oink.industries
-- lua source: addons/opti_sunseteasyrp_casino/lua/entities/sunseteasyrp_plinko/cl_init.lua
--[[
    SunsetEasyRP Casino - Plinko
    Client-side Entity File - Style Stake v8 (partie individuelle)
]]--

include("shared.lua")

-- SUNSET PERF 22/12/2026 : couleurs et disques gardés d'une image à l'autre, comme la roulette (des centaines de tables
-- étaient créées à chaque image). Coul ne reçoit que des entiers de 0 à 255.
local tCoul = {}
local function Coul(r, g, b, a)
    local k = r + g * 256 + b * 65536 + (a or 255) * 16777216
    local c = tCoul[k]
    if not c then
        c = Color(r, g, b, a or 255)
        tCoul[k] = c
    end
    return c
end

-- Disque plein : un point tous les « pas » degrés, toujours les mêmes tables (DrawPoly les lit tout de suite)
local tDisques = {}
local function Disque(cx, cy, r, pas)
    local d = tDisques[pas]
    if not d then
        d = {}
        for i = 0, 360, pas do d[#d + 1] = { x = 0, y = 0, c = math.cos(math.rad(i)), s = math.sin(math.rad(i)) } end
        tDisques[pas] = d
    end
    for i = 1, #d do
        local p = d[i]
        p.x, p.y = cx + p.c * r, cy + p.s * r
    end
    surface.DrawPoly(d)
end

local FLASH = Color(255, 255, 255) -- case qui clignote, champs changés à chaque image
local CHIPS, CHIP_LABELS = {100, 500, 1000}, {"100", "500", "1K"}

-- Variables locales - UNIQUEMENT les boules du joueur local
local MyBalls = {}
local Leaderboard = {}
local PersonalHistory = {}
local SelectedBet = 100
local LastLandedIndex = nil
local LastLandedTime = 0

-- Couleurs des jetons selon mise
local CHIP_COLORS = {
    [100] = Color(200, 200, 210),
    [500] = Color(220, 180, 50),
    [1000] = Color(140, 80, 180),
}

-- Couleurs des multiplicateurs (jaunes plus sombres au centre)
local MULT_COLORS = {
    Color(220, 70, 70),     -- 110x rouge
    Color(230, 85, 75),     -- 41x
    Color(240, 110, 65),    -- 10x
    Color(245, 140, 55),    -- 5x
    Color(250, 165, 45),    -- 3x
    Color(230, 175, 40),    -- 1.5x (plus sombre)
    Color(200, 170, 45),    -- 1x (sombre)
    Color(175, 160, 50),    -- 0.5x (sombre)
    Color(155, 150, 55),    -- 0.3x centre (très sombre)
    Color(175, 160, 50),    -- 0.5x
    Color(200, 170, 45),    -- 1x
    Color(230, 175, 40),    -- 1.5x
    Color(250, 165, 45),    -- 3x
    Color(245, 140, 55),    -- 5x
    Color(240, 110, 65),    -- 10x
    Color(230, 85, 75),     -- 41x
    Color(220, 70, 70),     -- 110x
}

-- Fonts
surface.CreateFont("SunsetPlinko_Title", {
    font = "Roboto Bold",
    size = 24,
    weight = 700,
})

surface.CreateFont("SunsetPlinko_Medium", {
    font = "Roboto",
    size = 18,
    weight = 500,
})

surface.CreateFont("SunsetPlinko_Small", {
    font = "Roboto",
    size = 14,
    weight = 400,
})

surface.CreateFont("SunsetPlinko_Tiny", {
    font = "Roboto",
    size = 11,
    weight = 400,
})

surface.CreateFont("SunsetPlinko_Chip", {
    font = "Roboto Bold",
    size = 12,
    weight = 700,
})

surface.CreateFont("SunsetPlinko_Multiplier", {
    font = "Roboto Bold",
    size = 13,
    weight = 800,
})

surface.CreateFont("SunsetPlinko_HistoryMult", {
    font = "Roboto Bold",
    size = 15,
    weight = 700,
})

surface.CreateFont("SunsetPlinko_LeaderboardName", {
    font = "Roboto",
    size = 12,
    weight = 400,
})

-- Réception des données - UNIQUEMENT si c'est notre boule
net.Receive("SunsetPlinko_BallPath", function()
    local ent = net.ReadEntity()
    local ballId = net.ReadString()
    local betAmount = net.ReadInt(32)
    local isOwner = net.ReadBool()
    local spawnOffset = net.ReadFloat()
    local targetIndex = net.ReadInt(8) -- Case gagnante décidée par le serveur

    if not IsValid(ent) then return end

    -- IMPORTANT: Ne créer la boule QUE si c'est la nôtre
    if not isOwner then return end

    local ball = {
        id = ballId,
        betAmount = betAmount,
        spawnOffset = spawnOffset,
        targetIndex = math.Clamp(targetIndex, 1, 17),
        x = 0,
        y = 0,
        vx = 0,
        vy = 0,
        initialized = false,
        finished = false,
        finishedTime = 0,
        finalMultIndex = nil,
    }
    
    MyBalls[ballId] = ball
end)

net.Receive("SunsetPlinko_BallResult", function()
    local ent = net.ReadEntity()
    local ballId = net.ReadString()
    local multIndex = net.ReadInt(8)
    local multiplier = net.ReadFloat()
    local winAmount = net.ReadInt(32)
    local isOwner = net.ReadBool()
    
    if isOwner then
        local exactMult = PLINKO_MULTIPLIERS[multIndex] or multiplier
        
        table.insert(PersonalHistory, 1, {
            multiplier = exactMult,
            multIndex = multIndex,
            time = CurTime()
        })
        
        if #PersonalHistory > 20 then
            table.remove(PersonalHistory)
        end
    end
end)

net.Receive("SunsetPlinko_UpdateLeaderboard", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then
        Leaderboard[ent:EntIndex()] = net.ReadTable()
    end
end)

net.Receive("SunsetPlinko_Notification", function()
    local message = net.ReadString()
    local notifType = net.ReadString()
end)

function ENT:Initialize()
    self.Buttons = {}
    self.Clicking = false
    self.LastClickTime = 0
    self.LocalMouseX = nil
    self.LocalMouseY = nil
    self.BoardConfig = nil
end

function ENT:Draw()
    self:DrawModel()
    
    local ply = LocalPlayer()
    local dist = ply:GetPos():DistToSqr(self:GetPos())
    local maxDist = SunsetCasino.Config.MaxInteractDistance ^ 2
    
    if dist > maxDist * 4 then return end
    
    local pos = self:GetPos()
    local ang = self:GetAngles()
    
    local panelAng = Angle(0, ang.y, 90)
    pos = pos + ang:Forward() * 2
    
    local w = SunsetCasino.Config.PanelWidth
    local h = SunsetCasino.Config.PanelHeight
    local scale = 0.13
    
    cam.Start3D2D(pos, panelAng, scale)
        local success, err = pcall(self.DrawPanel, self, w, h)
        if not success then
            print("[Plinko] Draw error: " .. tostring(err))
        end
    cam.End3D2D()
end

function ENT:DrawPanel(w, h)
    local colors = SunsetCasino.Config.Colors
    
    draw.RoundedBox(12, -w/2, -h/2, w, h, colors.Background)
    surface.SetDrawColor(colors.Panel)
    surface.DrawOutlinedRect(-w/2, -h/2, w, h, 2)
    
    local startX = -w/2
    local startY = -h/2
    
    local leftWidth = w * 0.22
    local rightWidth = w * 0.08
    local centerWidth = w - leftWidth - rightWidth
    
    self:DrawControlPanel(startX + 10, startY + 10, leftWidth - 15, h - 20, colors)
    self:DrawPlinkoBoard(startX + leftWidth, startY + 10, centerWidth - 5, h - 20, colors)
    self:DrawPersonalHistory(startX + leftWidth + centerWidth, startY + 10, rightWidth - 5, h - 20, colors)
    
    self:HandleInput(w, h)
end

function ENT:DrawControlPanel(x, y, w, h, colors)
    local ply = LocalPlayer()
    
    draw.RoundedBox(10, x, y, w, h, colors.Panel)
    
    draw.SimpleText("PLINKO", "SunsetPlinko_Title", x + w/2, y + 20, colors.Text, TEXT_ALIGN_CENTER)
    
    surface.SetDrawColor(colors.PanelLight)
    surface.DrawRect(x + 15, y + 45, w - 30, 1)
    
    local betSectionY = y + 55
    draw.SimpleText("MISE", "SunsetPlinko_Small", x + w/2, betSectionY, colors.TextSecondary, TEXT_ALIGN_CENTER)
    
    local chipY = betSectionY + 25
    local chipSize = 45
    local totalChipsWidth = 3 * chipSize + 2 * 8
    local chipStartX = x + (w - totalChipsWidth) / 2
    
    for i, chipVal in ipairs(CHIPS) do
        local chipX = chipStartX + (i-1) * (chipSize + 8)
        local isSelected = SelectedBet == chipVal
        local isHovered = self:IsButtonHovered(chipX, chipY, chipSize, chipSize)
        
        if isSelected then
            draw.RoundedBox(chipSize/2 + 3, chipX - 3, chipY - 3, chipSize + 6, chipSize + 6, Coul(80, 200, 120))
        end
        
        local chipColor = CHIP_COLORS[chipVal]
        self:DrawChipButton(chipX, chipY, chipSize, chipColor, CHIP_LABELS[i], isHovered)
        self:RegisterButton("chip_" .. i, chipX, chipY, chipSize, chipSize)
    end
    
    local selectedY = chipY + chipSize + 12
    draw.SimpleText("Valeur: $" .. string.Comma(SelectedBet), "SunsetPlinko_Small", x + w/2, selectedY, colors.TextSecondary, TEXT_ALIGN_CENTER)
    
    local dropY = selectedY + 28
    local dropH = 45
    local isDropHovered = self:IsButtonHovered(x + 10, dropY, w - 20, dropH)
    local dropColor = isDropHovered and Coul(50, 200, 100) or Coul(40, 180, 90)
    
    draw.RoundedBox(6, x + 10, dropY, w - 20, dropH, dropColor)
    draw.SimpleText("DROP", "SunsetPlinko_Title", x + w/2, dropY + dropH/2, Coul(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    self:RegisterButton("drop", x + 10, dropY, w - 20, dropH)
    
    local balanceY = dropY + dropH + 12
    local playerMoney = 0
    if IsValid(ply) and ply.getDarkRPVar then
        playerMoney = ply:getDarkRPVar("money") or 0
    end
    
    draw.SimpleText("Solde: $" .. string.Comma(playerMoney), "SunsetPlinko_Small", x + w/2, balanceY, colors.Accent, TEXT_ALIGN_CENTER)
    
    surface.SetDrawColor(colors.PanelLight)
    surface.DrawRect(x + 15, balanceY + 22, w - 30, 1)
    
    local lbY = balanceY + 32
    draw.SimpleText("GROS GAINS", "SunsetPlinko_Small", x + w/2, lbY, colors.TextSecondary, TEXT_ALIGN_CENTER)
    
    local entLeaderboard = Leaderboard[self:EntIndex()] or {}
    local entryY = lbY + 20
    
    for i, entry in ipairs(entLeaderboard) do
        if i > 8 then break end
        if entryY + 18 > y + h - 10 then break end
        
        if i % 2 == 0 then
            draw.RoundedBox(3, x + 8, entryY, w - 16, 18, Coul(0, 0, 0, 30))
        end
        
        local name = string.sub(entry.name or "???", 1, 7)
        draw.SimpleText(name, "SunsetPlinko_LeaderboardName", x + 10, entryY + 9, Coul(200, 200, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        local multiColor = Coul(255, 180, 50)
        if entry.multiplier >= 41 then
            multiColor = Coul(255, 100, 100)
        elseif entry.multiplier >= 10 then
            multiColor = Coul(255, 140, 60)
        end
        draw.SimpleText("x" .. entry.multiplier, "SunsetPlinko_LeaderboardName", x + w - 10, entryY + 9, multiColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        
        entryY = entryY + 20
    end
end

function ENT:DrawPersonalHistory(x, y, w, h, colors)
    draw.RoundedBox(6, x, y, w, h, colors.Panel)
    
    local histY = y + 8
    local itemH = 34
    local itemW = w - 10
    
    for i, entry in ipairs(PersonalHistory) do
        if histY + itemH > y + h - 8 then break end
        
        local multColor = MULT_COLORS[entry.multIndex] or Coul(175, 160, 50)
        
        draw.RoundedBox(3, x + 5, histY, itemW, itemH - 3, multColor)
        
        local multText = tostring(entry.multiplier) .. "x"
        
        draw.SimpleText(multText, "SunsetPlinko_HistoryMult", x + w/2 + 1, histY + (itemH - 3)/2 + 1, 
            Coul(0, 0, 0, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(multText, "SunsetPlinko_HistoryMult", x + w/2, histY + (itemH - 3)/2, 
            Coul(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        histY = histY + itemH
    end
end

function ENT:DrawChipButton(x, y, size, color, label, isHovered)
    local radius = size / 2
    local cx = x + radius
    local cy = y + radius
    
    draw.NoTexture()
    surface.SetDrawColor(0, 0, 0, 80)
    Disque(cx + 2, cy + 2, radius, 15)
    
    local chipCol = isHovered and Coul(color.r + 25, color.g + 25, color.b + 25) or color
    surface.SetDrawColor(chipCol)
    Disque(cx, cy, radius, 15)
    
    surface.SetDrawColor(math.max(0, color.r - 30), math.max(0, color.g - 30), math.max(0, color.b - 30))
    Disque(cx, cy, radius * 0.6, 15)
    
    draw.SimpleText(label, "SunsetPlinko_Chip", cx, cy, Coul(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:DrawPlinkoBoard(x, y, w, h, colors)
    local rows = 16
    local pinSpacing = 36
    local pinRadius = 3
    
    local topPadding = 20
    local bottomPadding = 65
    local availableHeight = h - topPadding - bottomPadding
    local pinSpacingY = availableHeight / (rows + 1)
    
    local topRowPins = 3
    local topRowWidth = (topRowPins - 1) * pinSpacing
    
    -- SUNSET PERF 24/09/2026 : les 187 clous (positions + polygones) etaient recalcules
    -- a chaque frame (~2400 tables). Ils ne dependent que de x, y, w, h : on les calcule
    -- une fois et on garde BoardConfig tant que ces valeurs ne changent pas. Meme rendu.
    local cfg = self.BoardConfig
    if not (cfg and cfg.pinVerts and cfg.x == x and cfg.y == y and cfg.w == w and cfg.h == h) then
        cfg = {
            x = x,
            y = y,
            w = w,
            h = h,
            rows = rows,
            pinSpacing = pinSpacing,
            pinRadius = pinRadius,
            topPadding = topPadding,
            bottomPadding = bottomPadding,
            pinSpacingY = pinSpacingY,
            pinPositions = {},
            topRowWidth = topRowWidth,
            pinVerts = {},
        }

        for row = 0, rows do
            local pinsInRow = row + 3
            local rowWidth = (pinsInRow - 1) * pinSpacing
            local startPinX = x + w/2 - rowWidth/2
            local pinY = y + topPadding + (row + 0.5) * pinSpacingY

            cfg.pinPositions[row] = {}

            for pin = 0, pinsInRow - 1 do
                local pinX = startPinX + pin * pinSpacing

                cfg.pinPositions[row][pin] = {x = pinX, y = pinY}

                local pinVerts = {}
                for i = 0, 360, 30 do
                    table.insert(pinVerts, {
                        x = pinX + math.cos(math.rad(i)) * pinRadius,
                        y = pinY + math.sin(math.rad(i)) * pinRadius
                    })
                end
                cfg.pinVerts[#cfg.pinVerts + 1] = pinVerts
            end
        end

        self.BoardConfig = cfg
    end

    draw.NoTexture()
    surface.SetDrawColor(200, 210, 220)
    local tPinVerts = cfg.pinVerts
    for k = 1, #tPinVerts do
        surface.DrawPoly(tPinVerts[k])
    end
    
    local multY = y + h - bottomPadding + 8
    local multH = 48
    local numMults = 17
    
    local lastRowPins = rows + 3
    local lastRowWidth = (lastRowPins - 1) * pinSpacing
    local multTotalWidth = lastRowWidth + pinSpacing
    local multW = multTotalWidth / numMults
    local multStartX = x + w/2 - multTotalWidth/2
    
    -- Ne dépendent que de x et w : gardées avec BoardConfig
    local tMultPos = cfg.multPositions
    if not tMultPos then
        tMultPos = {}
        cfg.multPositions = tMultPos
    end
    
    for i = 1, numMults do
        local mult = PLINKO_MULTIPLIERS[i]
        local multColor = MULT_COLORS[i]
        local mx = multStartX + (i-1) * multW
        
        if not tMultPos[i] then
            tMultPos[i] = {
                x = mx,
                centerX = mx + multW/2,
                w = multW
            }
        end
        
        local isHighlighted = (LastLandedIndex == i and CurTime() - LastLandedTime < 0.8)
        if isHighlighted then
            local flash = math.sin((CurTime() - LastLandedTime) * 12) * 0.5 + 0.5
            FLASH.r = math.min(255, multColor.r + 40 * flash)
            FLASH.g = math.min(255, multColor.g + 40 * flash)
            FLASH.b = math.min(255, multColor.b + 40 * flash)
            multColor = FLASH
        end
        
        local gap = 2
        draw.RoundedBox(4, mx + gap, multY, multW - gap*2, multH, multColor)
        
        local multText
        if mult >= 100 then
            multText = tostring(math.floor(mult)) .. "x"
        elseif mult >= 10 then
            multText = tostring(math.floor(mult)) .. "x"
        else
            multText = tostring(mult) .. "x"
        end
        
        draw.SimpleText(multText, "SunsetPlinko_Multiplier", mx + multW/2 + 1, multY + multH/2 + 1, 
            Coul(0, 0, 0, 100), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(multText, "SunsetPlinko_Multiplier", mx + multW/2, multY + multH/2, 
            Coul(0, 0, 0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    
    self.BoardConfig.multY = multY
    self.BoardConfig.multH = multH
    self.BoardConfig.bottomY = y + topPadding + (rows + 1) * pinSpacingY
    
    self:UpdateAndDrawBalls()
end

function ENT:UpdateAndDrawBalls()
    if not self.BoardConfig or next(MyBalls) == nil then return end
    
    local cfg = self.BoardConfig
    local currentTime = CurTime()
    local dt = FrameTime()
    
    local plinkoConfig = SunsetCasino.Config.Plinko or {}
    local gravity = plinkoConfig.Gravity or 1200
    local bounceDamping = plinkoConfig.BounceDamping or 0.45
    local centerPull = plinkoConfig.CenterPull or 5
    local horizontalFriction = plinkoConfig.HorizontalFriction or 0.985
    local maxSpeed = plinkoConfig.MaxSpeed or 600
    local bounceRandomness = plinkoConfig.BounceRandomness or 20
    local initialSpeedX = plinkoConfig.InitialSpeedX or 10
    
    local ballRadius = 6
    
    local ballsToRemove = {}
    
    -- UNIQUEMENT mes boules
    for ballId, ball in pairs(MyBalls) do
        if not ball.initialized then
            local spawnOffset = ball.spawnOffset or 0
            local spawnRange = cfg.topRowWidth / 2
            ball.x = cfg.x + cfg.w/2 + (spawnOffset * spawnRange)
            ball.y = cfg.y + cfg.topPadding - 5
            ball.vx = math.Rand(-initialSpeedX, initialSpeedX)
            ball.vy = 50
            ball.initialized = true
            ball.startTime = currentTime

            -- Centre de la case décidée par le serveur : la bille y sera guidée
            if ball.targetIndex and cfg.multPositions and cfg.multPositions[ball.targetIndex] then
                ball.targetX = cfg.multPositions[ball.targetIndex].centerX
            end
        end
        
        if ball.finished then
            if currentTime - ball.finishedTime > 0.5 then
                table.insert(ballsToRemove, ballId)
            end
        else
            ball.vy = ball.vy + gravity * dt

            -- Attraction vers la case décidée par le serveur. Faible en haut du plateau
            -- (rebonds naturels), elle se renforce en descendant pour garantir la colonne.
            local targetX = ball.targetX or (cfg.x + cfg.w/2)
            local topY = cfg.y + cfg.topPadding
            local progress = math.Clamp((ball.y - topY) / (cfg.bottomY - topY), 0, 1)
            local guide = 3 + progress * progress * 16
            ball.vx = ball.vx + (targetX - ball.x) * guide * dt

            ball.vx = ball.vx * horizontalFriction
            
            local speed = math.sqrt(ball.vx * ball.vx + ball.vy * ball.vy)
            if speed > maxSpeed then
                ball.vx = ball.vx / speed * maxSpeed
                ball.vy = ball.vy / speed * maxSpeed
            end
            
            ball.x = ball.x + ball.vx * dt
            ball.y = ball.y + ball.vy * dt
            
            for row = 0, cfg.rows do
                if cfg.pinPositions[row] then
                    for pin, pinPos in pairs(cfg.pinPositions[row]) do
                        local dx = ball.x - pinPos.x
                        local dy = ball.y - pinPos.y
                        local dist = math.sqrt(dx * dx + dy * dy)
                        local minDist = ballRadius + cfg.pinRadius
                        
                        if dist < minDist and dist > 0.1 then
                            local nx = dx / dist
                            local ny = dy / dist
                            
                            local overlap = minDist - dist + 0.5
                            ball.x = ball.x + nx * overlap
                            ball.y = ball.y + ny * overlap
                            
                            local dotProduct = ball.vx * nx + ball.vy * ny
                            
                            if dotProduct < 0 then
                                ball.vx = ball.vx - 2 * dotProduct * nx
                                ball.vy = ball.vy - 2 * dotProduct * ny
                                
                                ball.vx = ball.vx * bounceDamping
                                ball.vy = ball.vy * bounceDamping
                                
                                ball.vx = ball.vx + math.Rand(-bounceRandomness, bounceRandomness)
                            end
                        end
                    end
                end
            end
            
            local leftLimit = cfg.x + 30
            local rightLimit = cfg.x + cfg.w - 30
            
            if ball.x < leftLimit then
                ball.x = leftLimit
                ball.vx = math.abs(ball.vx) * bounceDamping
            elseif ball.x > rightLimit then
                ball.x = rightLimit
                ball.vx = -math.abs(ball.vx) * bounceDamping
            end

            -- Sur les toutes dernières rangées, on rapproche doucement la bille du centre
            -- de la case serveur pour annuler un éventuel rebond parasite de dernière minute.
            if ball.targetX then
                local topY = cfg.y + cfg.topPadding
                local prog = math.Clamp((ball.y - topY) / (cfg.bottomY - topY), 0, 1)
                if prog > 0.8 then
                    local snap = (prog - 0.8) / 0.2
                    ball.x = Lerp(snap * 0.25, ball.x, ball.targetX)
                end
            end

            if ball.y >= cfg.bottomY then
                ball.y = cfg.bottomY
                ball.vy = 0
                ball.vx = ball.vx * 0.8
                
                if not ball.finished and cfg.multPositions then
                    ball.finished = true
                    ball.finishedTime = currentTime

                    -- La case est celle décidée par le serveur : l'animation a convergé dessus.
                    local multIndex = ball.targetIndex or 9

                    ball.finalMultIndex = multIndex
                    LastLandedIndex = multIndex
                    LastLandedTime = currentTime

                    -- Simple déclencheur visuel : le serveur ignore cette valeur et paie la sienne.
                    net.Start("SunsetPlinko_BallLanded")
                    net.WriteEntity(self)
                    net.WriteString(ballId)
                    net.WriteInt(multIndex, 8)
                    net.SendToServer()
                end
            end
        end
        
        if not ballsToRemove[ballId] then
            local ballColor = CHIP_COLORS[ball.betAmount] or CHIP_COLORS[100]
            
            draw.NoTexture()
            surface.SetDrawColor(0, 0, 0, 100)
            Disque(ball.x + 2, ball.y + 2, ballRadius, 20)
            
            surface.SetDrawColor(ballColor)
            Disque(ball.x, ball.y, ballRadius, 20)
            
            surface.SetDrawColor(255, 255, 255, 150)
            Disque(ball.x - 2, ball.y - 2, ballRadius * 0.35, 30)
        end
    end
    
    for _, ballId in ipairs(ballsToRemove) do
        MyBalls[ballId] = nil
    end
end

function ENT:RegisterButton(id, x, y, w, h)
    -- Les mêmes boutons sont enregistrés à chaque image : on garde leur table
    local b = self.Buttons[id]
    if not b then
        b = {}
        self.Buttons[id] = b
    end
    b.x, b.y, b.w, b.h = x, y, w, h
end

function ENT:IsButtonHovered(bx, by, bw, bh)
    if not self.LocalMouseX or not self.LocalMouseY then return false end
    
    return self.LocalMouseX >= bx and self.LocalMouseX <= bx + bw and
           self.LocalMouseY >= by and self.LocalMouseY <= by + bh
end

function ENT:HandleInput(panelW, panelH)
    local ply = LocalPlayer()
    local eyePos = ply:EyePos()
    local eyeNormal = ply:GetAimVector()
    
    local pos = self:GetPos()
    local ang = self:GetAngles()
    
    local panelAng = Angle(0, ang.y, 90)
    pos = pos + ang:Forward() * 2
    
    local scale = 0.13
    
    local planeNormal = panelAng:Up()
    local denom = planeNormal:Dot(eyeNormal)
    
    if math.abs(denom) > 0.0001 then
        local t = (pos - eyePos):Dot(planeNormal) / denom
        
        if t > 0 and t < SunsetCasino.Config.MaxInteractDistance then
            local hitPos = eyePos + eyeNormal * t
            local localPos = WorldToLocal(hitPos, Angle(0,0,0), pos, panelAng)
            
            self.LocalMouseX = localPos.x / scale
            self.LocalMouseY = -localPos.y / scale
            
            if self.LocalMouseX >= -panelW/2 and self.LocalMouseX <= panelW/2 and
               self.LocalMouseY >= -panelH/2 and self.LocalMouseY <= panelH/2 then
                
                surface.SetDrawColor(255, 255, 255, 200)
                draw.RoundedBox(3, self.LocalMouseX - 4, self.LocalMouseY - 4, 8, 8, Coul(255, 255, 255, 200))
                
                if input.IsMouseDown(MOUSE_LEFT) then
                    if not self.Clicking and CurTime() - self.LastClickTime > 0.1 then
                        self.Clicking = true
                        self.LastClickTime = CurTime()
                        self:OnClick()
                    end
                else
                    self.Clicking = false
                end
            else
                self.LocalMouseX = nil
                self.LocalMouseY = nil
            end
        else
            self.LocalMouseX = nil
            self.LocalMouseY = nil
        end
    end
end

function ENT:OnClick()
    for i, chipVal in ipairs(CHIPS) do
        local btn = self.Buttons["chip_" .. i]
        if btn and self:IsButtonHovered(btn.x, btn.y, btn.w, btn.h) then
            SelectedBet = chipVal
            surface.PlaySound("buttons/button14.wav")
            return
        end
    end
    
    local dropBtn = self.Buttons["drop"]
    if dropBtn and self:IsButtonHovered(dropBtn.x, dropBtn.y, dropBtn.w, dropBtn.h) then
        self:DropBall()
        return
    end
end

function ENT:DropBall()
    net.Start("SunsetPlinko_DropBall")
    net.WriteEntity(self)
    net.WriteInt(SelectedBet, 32)
    net.SendToServer()
    
    surface.PlaySound("buttons/button14.wav")
end

