-- oink.industries
-- lua source: addons/ark_auction/lua/entities/ark_auction_board/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- Titres en "Chinese Rocks", corps en Poppins. Tailles augmentées.
surface.CreateFont("ArkAuction3D_Title",  { font = "Chinese Rocks",    size = 120, weight = 700, antialias = true })
surface.CreateFont("ArkAuction3D_Item",   { font = "Chinese Rocks",    size = 84,  weight = 700, antialias = true })
surface.CreateFont("ArkAuction3D_Label",  { font = "Poppins SemiBold", size = 40,  weight = 600, antialias = true })
surface.CreateFont("ArkAuction3D_Bid",    { font = "Chinese Rocks",    size = 150, weight = 800, antialias = true })
surface.CreateFont("ArkAuction3D_Clock",  { font = "Chinese Rocks",    size = 92,  weight = 700, antialias = true })
surface.CreateFont("ArkAuction3D_Sub",    { font = "Poppins SemiBold", size = 48,  weight = 600, antialias = true })
surface.CreateFont("ArkAuction3D_Prompt", { font = "Chinese Rocks",    size = 64,  weight = 700, antialias = true })

-- Matériau 2D de l'objet (icône vmt -> png -> placeholder). Caché.
local ITEM_MAT = {}
local function GetItemMat(itemID)
    if not itemID or itemID == "" then return nil end
    local cached = ITEM_MAT[itemID]
    if cached then return cached end

    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local stem
    if ArkItem_GetIconStem then
        stem = ArkItem_GetIconStem(itemID)
    else
        stem = (cfg and cfg.icon and cfg.icon ~= "") and cfg.icon or ("ark_entities/" .. itemID)
    end

    local m = Material(stem .. ".vmt", "smooth")
    if m:IsError() then m = Material(stem .. ".png", "smooth") end
    if m:IsError() then m = Material("ark_inventory/ark_bag/ark_rempli_slot.png", "smooth") end
    ITEM_MAT[itemID] = m
    return m
end

local function DrawItemImage(itemID, cx, cy, size)
    local m = GetItemMat(itemID)
    if not m then return end
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(m)
    surface.DrawTexturedRect(cx - size / 2, cy - size / 2, size, size)
end

local C = {
    glass   = Color(12, 14, 18, 240),
    border  = Color(255, 185, 50),
    accent  = Color(255, 185, 50),
    accent2 = Color(255, 210, 110),
    text    = Color(248, 250, 252),
    dim     = Color(160, 172, 190),
    good    = Color(120, 225, 150),
    bad     = Color(240, 100, 100),
    barbg   = Color(30, 34, 42, 220),
}

local BLACK = Color(0, 0, 0, 235)

function ENT:Initialize()
    if ARK_AUCTION then ARK_AUCTION._tableauxPossibles = true end
    self.SmoothBid    = 0
    self.MaxRemaining = 1
    self._lastItem    = ""
    self._flash       = 0
    self:DrawShadow(false)
end

function ENT:GetDisplayRemaining()
    return math.max(0, (self:GetEndsAt() or 0) - CurTime())
end

function ENT:Think()
    local target = self:GetCurrentBid() or 0
    self.SmoothBid = Lerp(FrameTime() * 8, self.SmoothBid or 0, target)

    local item = self:GetItemID() or ""
    if item ~= self._lastItem then
        self._lastItem = item
        self.MaxRemaining = math.max(1, self:GetDisplayRemaining())
        self.SmoothBid = target
    end

    if self:GetState() == ARK_AUCTION.STATE_LIVE then
        local rem = self:GetDisplayRemaining()
        if rem > (self.MaxRemaining or 1) then self.MaxRemaining = rem end
    end

    self:SetNextClientThink(CurTime() + 0.05)
    return true
end

-- Déclenché par le net client quand une nouvelle mise est acceptée sur ce tableau.
function ENT:PulseBid()
    self._flash = CurTime() + 0.6
end

-- Modèle physique invisible : on ne dessine QUE le tableau 3D2D. La collision
-- reste (physgun + regard/[E]). Ne pas utiliser SetNoDraw (ça couperait aussi
-- DrawTranslucent).
function ENT:Draw()
end

local function panel(x, y, w, h, col)
    draw.RoundedBox(16, x, y, w, h, col)
end

function ENT:DrawTranslucent()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local dsq = self:GetPos():DistToSqr(lp:GetPos())
    local viewDist = (ARK_AUCTION.Config.VIEW_DISTANCE or 4500)
    if dsq > viewDist * viewDist then return end

    -- Prompt [E] basé sur la visée (cône qui grandit avec le tableau), à portée.
    local state = self:GetState() or ARK_AUCTION.STATE_IDLE
    local looking = ARK_AUCTION.IsAimingAt(self)

    -- Le tableau 3D2D suit la taille du modèle (redimensionnable au slider) et
    -- est dessiné pile au centre de la boîte de collision.
    local pos, sc = ARK_AUCTION.BoardCenter(self)
    local ang = lp:EyeAngles()
    ang:RotateAroundAxis(ang:Forward(), 90)
    ang:RotateAroundAxis(ang:Right(), 90)

    cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.1 * sc)
        -- Largeur dynamique (suit le titre de l'hôte) ; hauteur fixe.
        local W = self:GetBoardWidth()
        if not W or W <= 0 then W = ARK_AUCTION.ComputeBoardWidth(self:GetTitle()) end
        local H = ARK_AUCTION.Config.BOARD_HEIGHT or 860
        local x, y = -W / 2, -H / 2

        local flashing = (self._flash or 0) > CurTime()
        local borderCol = flashing and C.accent2 or C.border
        panel(x - 7, y - 7, W + 14, H + 14, Color(borderCol.r, borderCol.g, borderCol.b, flashing and 255 or 90))
        panel(x, y, W, H, C.glass)

        if state == ARK_AUCTION.STATE_REGISTER then
            self:DrawRegister(x, y, W, H, looking)
        elseif state == ARK_AUCTION.STATE_LIVE then
            self:DrawLive(x, y, W, H, looking)
        elseif state == ARK_AUCTION.STATE_RESULT then
            self:DrawResult(x, y, W, H)
        else
            self:DrawIdle(x, y, W, H, looking)
        end
    cam.End3D2D()
end

-- Carte + image de l'objet.
local function DrawItemCard(itemID, cx, cy, size)
    draw.RoundedBox(24, cx - size / 2 - 14, cy - size / 2 - 14, size + 28, size + 28, C.barbg)
    DrawItemImage(itemID, cx, cy, size)
end

-- Titre ajusté : compressé horizontalement s'il dépasserait maxW (jamais hors-cadre).
local function DrawTitleFit(title, cy, col, maxW)
    surface.SetFont("ArkAuction3D_Title")
    local tw = surface.GetTextSize(title)
    local sx = (tw > 0) and math.min(1, maxW / tw) or 1
    if sx >= 0.999 then
        draw.SimpleText(title, "ArkAuction3D_Title", 0, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        local m = Matrix()
        m:Translate(Vector(0, cy, 0))
        m:Scale(Vector(sx, 1, 1))
        cam.PushModelMatrix(m, true)
            draw.SimpleText(title, "ArkAuction3D_Title", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
    end
end

-- Avatars Steam (rendus en 3D2D via PaintAt).
local AVA, AVA_N = {}, 0
local function GetAvatar(sid64, size)
    local key = sid64 .. "_" .. size
    if IsValid(AVA[key]) then return AVA[key] end
    -- Cache borné : purge si trop d'avatars distincts sur la session.
    if AVA_N > 64 then
        for k, pnl in pairs(AVA) do
            if IsValid(pnl) then pnl:Remove() end
            AVA[k] = nil
        end
        AVA_N = 0
    end
    local p = vgui.Create("AvatarImage")
    if not IsValid(p) then return nil end
    AVA_N = AVA_N + 1
    p:SetSize(size, size)
    p:SetSteamID(sid64, math.Clamp(size, 32, 184))
    p:SetPaintedManually(true)
    p:SetVisible(false)
    AVA[key] = p
    return p
end

-- Rangée d'avatars des inscrits, centrée, sans déborder de W.
local function DrawAvatarsRow(board, cy, W)
    local list = board.Participants
    if not list or #list == 0 then
        draw.SimpleText("Aucun inscrit pour l'instant", "ArkAuction3D_Sub", 0, cy + 40, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local n = #list
    local av, gap = 100, 28
    local maxRow = math.max(1, math.floor((W - 120 + gap) / (av + gap)))
    local shown = math.min(n, maxRow)
    local totalW = shown * av + (shown - 1) * gap
    local startX = -totalW / 2
    for i = 1, shown do
        local p = list[i]
        local ax = startX + (i - 1) * (av + gap)
        draw.RoundedBox(14, ax - 5, cy - 5, av + 10, av + 10, C.barbg)
        local a = GetAvatar(p.sid, av)
        if IsValid(a) then
            a:SetSize(av, av)
            a:PaintAt(ax, cy)
        end
        draw.SimpleText(p.name or "?", "ArkAuction3D_Label", ax + av / 2, cy + av + 14, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end
    if n > shown then
        draw.SimpleText("+" .. (n - shown), "ArkAuction3D_Sub", startX + totalW + 36, cy + av / 2, C.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

function ENT:DrawIdle(x, y, W, H, looking)
    DrawTitleFit(ARK_AUCTION.DisplayTitle(self:GetTitle()), y + 200, C.accent, W - 120)
    draw.SimpleText("Tableau d'enchères", "ArkAuction3D_Sub", 0, y + 320, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local owner = self:GetOwnerName()
    if owner ~= "" then
        draw.SimpleText("Hôte : " .. owner, "ArkAuction3D_Sub", 0, y + 500, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    draw.SimpleText("En attente d'une mise en jeu", "ArkAuction3D_Sub", 0, y + 590, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if looking then
        self:DrawPrompt(y + H + 60, "[E] Ouvrir")
    end
end

function ENT:DrawRegister(x, y, W, H, looking)
    local itemID = self:GetItemID()
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local itemName = (cfg and cfg.name) or itemID
    local amount = self:GetAmount() or 1

    DrawTitleFit(ARK_AUCTION.DisplayTitle(self:GetTitle()), y + 110, C.accent, W - 120)

    DrawItemCard(itemID, 0, y + 300, 220)
    local nameStr = amount > 1 and (itemName .. "  x" .. amount) or itemName
    draw.SimpleText(nameStr, "ArkAuction3D_Item", 0, y + 460, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local rem = self:GetDisplayRemaining()
    draw.SimpleText("INSCRIPTIONS — " .. ARK_AUCTION.FormatClock(rem), "ArkAuction3D_Clock", 0, y + 545, rem <= 5 and C.bad or C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    DrawAvatarsRow(self, y + 630, W)

    if looking then
        self:DrawPrompt(y + H + 62, "[E] S'inscrire")
    end
end

function ENT:DrawLive(x, y, W, H, looking)
    local itemID = self:GetItemID()
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local itemName = (cfg and cfg.name) or itemID
    local amount = self:GetAmount() or 1

    DrawTitleFit(ARK_AUCTION.DisplayTitle(self:GetTitle()), y + 80, C.accent, W - 120)

    DrawItemCard(itemID, 0, y + 290, 240)

    local nameStr = amount > 1 and (itemName .. "  x" .. amount) or itemName
    draw.SimpleText(nameStr, "ArkAuction3D_Item", 0, y + 450, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    draw.SimpleText("MISE ACTUELLE", "ArkAuction3D_Label", 0, y + 530, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    local bidStr = ARK_AUCTION.FormatPrice(math.Round(self.SmoothBid or 0)) .. " ₽"
    draw.SimpleText(bidStr, "ArkAuction3D_Bid", 0, y + 620, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local leader = self:GetTopBidderName()
    if leader ~= "" and (self:GetBidCount() or 0) > 0 then
        draw.SimpleText("Meneur : " .. leader, "ArkAuction3D_Sub", 0, y + 720, C.good, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText("Aucune mise — départ " .. ARK_AUCTION.FormatPrice(self:GetStartPrice()) .. " ₽", "ArkAuction3D_Sub", 0, y + 720, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local rem = self:GetDisplayRemaining()
    local frac = math.Clamp(rem / math.max(1, self.MaxRemaining or 1), 0, 1)
    local barH = 60
    local barX, barY, barW = x + 70, y + H - 78, W - 140
    panel(barX, barY, barW, barH, C.barbg)
    local urgent = rem <= (ARK_AUCTION.Config.ANTI_SNIPE_WINDOW or 12)
    local fillCol = urgent and C.bad or C.accent
    if frac > 0 then
        draw.RoundedBox(18, barX, barY, math.max(barH, barW * frac), barH, fillCol)
    end
    draw.SimpleText(ARK_AUCTION.FormatClock(rem), "ArkAuction3D_Clock", 0, barY + barH / 2, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if looking then
        self:DrawPrompt(y + H + 62, "[E] Enchérir")
    end
end

function ENT:DrawResult(x, y, W, H)
    local itemID = self:GetItemID()
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local itemName = (cfg and cfg.name) or itemID
    local winner = self:GetTopBidderName()
    local sold = winner ~= "" and (self:GetBidCount() or 0) > 0

    draw.SimpleText(sold and "ADJUGÉ !" or "INVENDU", "ArkAuction3D_Title", 0, y + 150, sold and C.good or C.bad, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    DrawItemCard(itemID, 0, y + 400, 280)

    draw.SimpleText(itemName, "ArkAuction3D_Item", 0, y + 600, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if sold then
        draw.SimpleText(winner, "ArkAuction3D_Sub", 0, y + 690, C.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(ARK_AUCTION.FormatPrice(self:GetCurrentBid()) .. " ₽", "ArkAuction3D_Bid", 0, y + 780, C.accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText("Aucune mise reçue", "ArkAuction3D_Sub", 0, y + 700, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function ENT:DrawPrompt(yy, txt)
    local pulse = (math.sin(CurTime() * 4) + 1) * 0.5
    local col = Color(255, 185 + pulse * 60, 50 + pulse * 60)
    draw.SimpleTextOutlined(txt, "ArkAuction3D_Prompt", 0, yy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, BLACK)
end

