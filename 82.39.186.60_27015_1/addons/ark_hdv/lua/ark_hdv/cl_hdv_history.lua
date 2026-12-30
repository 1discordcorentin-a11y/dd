-- oink.industries
-- lua source: addons/ark_hdv/lua/ark_hdv/cl_hdv_history.lua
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

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(8, 12, 20, 150), Color(12, 18, 28, 220) }

ArkHDV = ArkHDV or {}

local COL_BG_DARK    = Color(8, 12, 20, 245)
local COL_BG_PANEL   = Color(16, 24, 36, 230)
local COL_BG_ROW     = Color(14, 20, 30, 220)
local COL_BG_ROW_H   = Color(22, 32, 48, 250)
local COL_GOLD       = Color(255, 200, 0)
local COL_GOLD_DIM   = Color(255, 200, 0, 100)
local COL_WHITE      = Color(255, 255, 255)
local COL_WHITE_DIM  = Color(255, 255, 255, 180)
local COL_GRAY       = Color(140, 145, 155)
local COL_GRAY_DARK  = Color(50, 55, 65)
local COL_GREEN      = Color(45, 200, 90)
local COL_RED        = Color(255, 70, 70)
local COL_BLUE       = Color(90, 170, 255)
local COL_BLUE_DIM   = Color(90, 170, 255, 60)

local mat_blur = Material("pp/blurscreen", "noclamp smooth")

local function CalcPos(x, y)
    return x * (ScrW() / 1920), y * (ScrH() / 1080)
end

local function CalcSize(w, h)
    return w * (ScrW() / 1920), h * (ScrH() / 1080)
end

local function Scale(v)
    return v * (ScrH() / 1080)
end

local function DrawBlurRect(x, y, w, h, amount)
    surface.SetMaterial(mat_blur)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 0.33, 1, 0.33 do
        mat_blur:SetFloat("$blur", (amount or 6) * i)
        mat_blur:Recompute()
        if render then render.UpdateScreenEffectTexture() end
        surface.DrawTexturedRect(x - (ScrW() / 2), y - (ScrH() / 2), ScrW(), ScrH())
    end
end

local function DrawGlow(x, y, w, h, col, radius)
    local r = radius or 2
    for i = r, 1, -1 do
        local a = (col.a or 60) * (1 - (i / (r + 1)))
        surface.SetDrawColor(col.r, col.g, col.b, a)
        surface.DrawRect(x - i, y - i, w + i * 2, h + i * 2)
    end
end

local function LerpColor(t, a, b)
    return Color(
        Lerp(t, a.r, b.r),
        Lerp(t, a.g, b.g),
        Lerp(t, a.b, b.b),
        Lerp(t, a.a or 255, b.a or 255)
    )
end

function ArkHDV.DrawHistoryView(parent)
    local ctrlX, ctrlY = CalcPos(149, 295)
    local ctrlW, ctrlH = CalcSize(1600, 40)

    local ctrlPanel = vgui.Create("DPanel", parent)
    ctrlPanel:SetPos(ctrlX, ctrlY)
    ctrlPanel:SetSize(ctrlW, ctrlH)
    ctrlPanel:SetZPos(10)
    ctrlPanel.Paint = function() end

    local filters = {
        { id = "all",    label = "Tout",   icon = "" },
        { id = "achat",  label = "Achats", icon = "" },
        { id = "vente",  label = "Ventes", icon = "" },
    }

    local filterX = 0
    local filterBtnW = CalcSize(130, 0)

    for _, f in ipairs(filters) do
        local btn = vgui.Create("DButton", ctrlPanel)
        btn:SetPos(filterX, 0)
        btn:SetSize(filterBtnW, ctrlH)
        btn:SetText("")
        btn.hoverLerp = 0
        btn.selectLerp = 0

        btn.Paint = function(self, w, h)
            local isSel = (ArkHDV.ClientData.HistoryFilter == f.id)
            local hover = self:IsHovered()

            self.hoverLerp = Lerp(FrameTime() * 10, self.hoverLerp, hover and 1 or 0)
            self.selectLerp = Lerp(FrameTime() * 8, self.selectLerp, isSel and 1 or 0)

            local bgCol = LerpColor(self.selectLerp,
                LerpColor(self.hoverLerp, Color(20, 28, 40, 200), Color(35, 45, 60, 230)),
                COL_GOLD
            )
            draw.RoundedBox(6, 0, 0, w, h, bgCol)

            if self.selectLerp > 0.05 then
                DrawGlow(0, 0, w, h, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, math.floor(25 * self.selectLerp)), 3)
            end

            local borderAlpha = math.floor(Lerp(self.selectLerp, 40, 0) + Lerp(self.hoverLerp, 0, 50))
            if borderAlpha > 5 then
                surface.SetDrawColor(255, 255, 255, borderAlpha)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end

            local textCol = LerpColor(self.selectLerp, Color(220, 225, 235), Color(15, 15, 15))
            draw.SimpleText(f.label, "ArkInventory_Trebuchet18", w / 2, h / 2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        btn.DoClick = function()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkHDV.ClientData.HistoryFilter = f.id
            ArkHDV.ClientData.HistoryPage = 1
            ArkHDV.RequestHistory()
        end

        filterX = filterX + filterBtnW + Scale(6)
    end

    local countPanel = vgui.Create("DPanel", ctrlPanel)
    countPanel:SetPos(filterX + Scale(25), 0)
    countPanel:SetSize(CalcSize(300, 0), ctrlH)
    countPanel.Paint = function(self, w, h)
        local total = ArkHDV.ClientData.HistoryTotal or 0
        draw.SimpleText(total .. " transactions", "ArkInventory_Trebuchet18",
            0, h / 2, COL_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local gridX, gridY = CalcPos(149, 350)
    local gridW, gridH = CalcSize(1600, 560)

    local scroll = vgui.Create("DScrollPanel", parent)
    scroll:SetPos(gridX, gridY)
    scroll:SetSize(gridW, gridH)
    scroll:SetZPos(5)

    local vbar = scroll:GetVBar()
    vbar:SetWide(Scale(5))
    function vbar:Paint(w, h)
        draw.RoundedBox(3, 0, 0, w, h, _CP[1])
    end
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    -- Les deux-points fournissent DEJA self : le parametre « _ » en trop
    -- decalait tout (w recevait h, h devenait nil) et RoundedBox plantait a
    -- chaque frame des que l'historique affichait sa barre de defilement.
    -- Latent depuis toujours — l'historique n'etait jamais assez rempli.
    function vbar.btnGrip:Paint(w, h)
        draw.RoundedBox(3, 1, 0, w - 2, h, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 80))
    end

    local entries = ArkHDV.ClientData.History or {}

    if #entries == 0 then

        local emptyPanel = vgui.Create("DPanel", scroll)
        emptyPanel:SetSize(gridW, gridH)
        emptyPanel:SetPos(0, 0)
        emptyPanel.fadeIn = 0

        emptyPanel.Paint = function(self, w, h)
            self.fadeIn = Lerp(FrameTime() * 4, self.fadeIn, 1)
            local alpha = math.floor(255 * self.fadeIn)

            draw.SimpleText("?", "ArkInventory_Trebuchet24", w / 2, h / 2 - Scale(30),
                Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, math.floor(60 * self.fadeIn)),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText("Aucune transaction trouvee", "ArkInventory_Trebuchet24",
                w / 2, h / 2 - Scale(5), Color(COL_GRAY.r, COL_GRAY.g, COL_GRAY.b, alpha),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            draw.SimpleText("Achetez ou vendez des items pour voir l'historique", "ArkInventory_Trebuchet18",
                w / 2, h / 2 + Scale(20), Color(90, 95, 105, math.floor(alpha * 0.7)),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    else

        local headerH = Scale(32)
        local header = vgui.Create("DPanel", scroll)
        header:SetSize(gridW - Scale(10), headerH)
        header:Dock(TOP)
        header:DockMargin(0, 0, 0, Scale(4))

        header.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, _CP[2])

            surface.SetDrawColor(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, 30)
            surface.DrawRect(Scale(8), h - 1, w - Scale(16), 1)

            local colW = w / 6
            local headerCol = COL_GOLD_DIM

            draw.SimpleText("TYPE",    "ArkInventory_Trebuchet18", Scale(12),     h / 2, headerCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("ITEM",    "ArkInventory_Trebuchet18", colW,          h / 2, headerCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("PRIX",    "ArkInventory_Trebuchet18", colW * 2.5,    h / 2, headerCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("QTE",     "ArkInventory_Trebuchet18", colW * 3.3,    h / 2, headerCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("AVEC",    "ArkInventory_Trebuchet18", colW * 3.8,    h / 2, headerCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("DATE",    "ArkInventory_Trebuchet18", colW * 5,      h / 2, headerCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        for idx, entry in ipairs(entries) do
            local cfg = ArkItemConfig and ArkItemConfig[entry.item_id]
            local itemName = cfg and cfg.name or entry.item_id
            local rarity = cfg and cfg.rarity or "commun"
            local rarityCol = ArkHDV.RarityColors[rarity] or COL_GRAY

            local isAchat = (entry.type == "achat")
            local typeLabel = isAchat and "ACHAT" or "VENTE"
            local typeCol = isAchat and COL_BLUE or COL_GREEN
            local otherName = isAchat and (entry.seller_name or "???") or (entry.buyer_name or "???")

            local rowH = Scale(38)
            local row = vgui.Create("DPanel", scroll)
            row:SetSize(gridW - Scale(10), rowH)
            row:Dock(TOP)
            row:DockMargin(0, 0, 0, Scale(2))

            row.hoverLerp = 0
            row.appearDelay = idx * 0.03
            row.appearLerp = 0

            row.Paint = function(self, w, h)

                if self.appearDelay > 0 then
                    self.appearDelay = self.appearDelay - FrameTime()
                    if self.appearDelay > 0 then
                        return
                    end
                end
                self.appearLerp = Lerp(FrameTime() * 6, self.appearLerp, 1)
                local alpha = self.appearLerp

                self.hoverLerp = Lerp(FrameTime() * 10, self.hoverLerp, self:IsHovered() and 1 or 0)

                local bgCol = LerpColor(self.hoverLerp, COL_BG_ROW, COL_BG_ROW_H)
                bgCol = Color(bgCol.r, bgCol.g, bgCol.b, math.floor((bgCol.a or 220) * alpha))
                draw.RoundedBox(5, 0, 0, w, h, bgCol)

                if self.hoverLerp > 0.05 then
                    DrawGlow(0, 0, w, h, Color(typeCol.r, typeCol.g, typeCol.b, math.floor(15 * self.hoverLerp * alpha)), 2)
                end

                local borderW = Scale(3)
                local borderAlpha = math.floor(Lerp(self.hoverLerp, 80, 200) * alpha)
                draw.RoundedBoxEx(3, 0, 0, borderW, h, Color(typeCol.r, typeCol.g, typeCol.b, borderAlpha), true, false, true, false)

                local colW = w / 6
                local textAlpha = math.floor(255 * alpha)

                local badgeW = Scale(58)
                local badgeH = Scale(22)
                local badgeY = (h - badgeH) / 2
                draw.RoundedBox(4, Scale(10), badgeY, badgeW, badgeH, Color(typeCol.r, typeCol.g, typeCol.b, math.floor(40 * alpha)))

                surface.SetDrawColor(typeCol.r, typeCol.g, typeCol.b, math.floor(60 * alpha))
                surface.DrawOutlinedRect(Scale(10), badgeY, badgeW, badgeH, 1)

                draw.SimpleText(typeLabel, "ArkInventory_Trebuchet18", Scale(10) + badgeW / 2, h / 2,
                    Color(typeCol.r, typeCol.g, typeCol.b, textAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                local displayName = itemName
                surface.SetFont("ArkInventory_Trebuchet18")
                local maxNameW = colW * 1.3
                if surface.GetTextSize(displayName) > maxNameW then
                    while surface.GetTextSize(displayName .. "...") > maxNameW and #displayName > 3 do
                        displayName = string.sub(displayName, 1, #displayName - 1)
                    end
                    displayName = displayName .. "..."
                end
                draw.SimpleText(displayName, "ArkInventory_Trebuchet18", colW, h / 2,
                    Color(rarityCol.r, rarityCol.g, rarityCol.b, textAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                local priceDisplay = ArkHDV.FormatPrice(entry.price) .. " ryos"
                local maxPriceW = colW * 0.8 - Scale(6)
                if surface.GetTextSize(priceDisplay) > maxPriceW then
                    while surface.GetTextSize(priceDisplay .. "...") > maxPriceW and #priceDisplay > 3 do
                        priceDisplay = string.sub(priceDisplay, 1, #priceDisplay - 1)
                    end
                    priceDisplay = priceDisplay .. "..."
                end
                draw.SimpleText(priceDisplay, "ArkInventory_Trebuchet18", colW * 2.5, h / 2,
                    Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, textAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                draw.SimpleText("x" .. entry.amount, "ArkInventory_Trebuchet18", colW * 3.3, h / 2,
                    Color(COL_WHITE.r, COL_WHITE.g, COL_WHITE.b, textAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                local otherDisplay = otherName
                if surface.GetTextSize(otherDisplay) > colW then
                    while surface.GetTextSize(otherDisplay .. "...") > colW and #otherDisplay > 3 do
                        otherDisplay = string.sub(otherDisplay, 1, #otherDisplay - 1)
                    end
                    otherDisplay = otherDisplay .. "..."
                end
                draw.SimpleText(otherDisplay, "ArkInventory_Trebuchet18", colW * 3.8, h / 2,
                    Color(COL_GRAY.r, COL_GRAY.g, COL_GRAY.b, textAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                local dateStr = ArkHDV.FormatDate(entry.sold_timestamp)
                draw.SimpleText(dateStr, "ArkInventory_Trebuchet18", colW * 5, h / 2,
                    Color(COL_GRAY.r, COL_GRAY.g, COL_GRAY.b, textAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            if ArkHDV.Config.TOOLTIP_ENABLED then
                row.OnCursorEntered = function(self)
                    local x, y = self:LocalToScreen(self:GetWide(), 0)
                    ArkHDV.ShowTooltip(self, entry.item_id, x, y)
                end
                row.OnCursorExited = function()
                    ArkHDV.HideTooltip()
                end
            end
        end
    end

    local totalPages = math.max(1, math.ceil((ArkHDV.ClientData.HistoryTotal or 0) / (ArkHDV.Config.HISTORY_PER_PAGE or 20)))
    local curPage = ArkHDV.ClientData.HistoryPage or 1

    local pagY = gridY + gridH + Scale(12)
    local pagPanel = vgui.Create("DPanel", parent)
    pagPanel:SetPos(gridX, pagY)
    pagPanel:SetSize(gridW, CalcSize(0, 38))
    pagPanel:SetZPos(10)
    pagPanel.Paint = function() end

    local pagBtnW, pagBtnH = CalcSize(90, 32)
    local centerX = gridW / 2

    local prevBtn = vgui.Create("DButton", pagPanel)
    prevBtn:SetPos(centerX - Scale(130), 0)
    prevBtn:SetSize(pagBtnW, pagBtnH)
    prevBtn:SetText("")
    prevBtn:SetEnabled(curPage > 1)
    prevBtn.hoverLerp = 0

    prevBtn.Paint = function(self, w, h)
        self.hoverLerp = Lerp(FrameTime() * 10, self.hoverLerp, (self:IsHovered() and self:IsEnabled()) and 1 or 0)

        local bgCol
        if self:IsEnabled() then
            bgCol = LerpColor(self.hoverLerp, Color(20, 28, 40, 200), Color(35, 48, 65, 240))
        else
            bgCol = Color(15, 18, 25, 100)
        end
        draw.RoundedBox(5, 0, 0, w, h, bgCol)

        if self.hoverLerp > 0.05 then
            DrawGlow(0, 0, w, h, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, math.floor(15 * self.hoverLerp)), 2)
        end

        if self:IsEnabled() then
            surface.SetDrawColor(255, 255, 255, math.floor(25 + 30 * self.hoverLerp))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local textCol = self:IsEnabled() and Color(COL_WHITE.r, COL_WHITE.g, COL_WHITE.b, math.floor(180 + 75 * self.hoverLerp)) or Color(60, 65, 75)
        draw.SimpleText("< Prev", "ArkInventory_Trebuchet18", w / 2, h / 2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    prevBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        if curPage > 1 then
            ArkHDV.ClientData.HistoryPage = curPage - 1
            ArkHDV.RequestHistory()
        end
    end

    local pageLabelPanel = vgui.Create("DPanel", pagPanel)
    pageLabelPanel:SetPos(centerX - Scale(35), 0)
    pageLabelPanel:SetSize(Scale(70), pagBtnH)
    pageLabelPanel.Paint = function(self, w, h)
        draw.SimpleText(curPage .. "/" .. totalPages, "ArkInventory_Trebuchet24",
            w / 2, h / 2, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local nextBtn = vgui.Create("DButton", pagPanel)
    nextBtn:SetPos(centerX + Scale(40), 0)
    nextBtn:SetSize(pagBtnW, pagBtnH)
    nextBtn:SetText("")
    nextBtn:SetEnabled(curPage < totalPages)
    nextBtn.hoverLerp = 0

    nextBtn.Paint = function(self, w, h)
        self.hoverLerp = Lerp(FrameTime() * 10, self.hoverLerp, (self:IsHovered() and self:IsEnabled()) and 1 or 0)

        local bgCol
        if self:IsEnabled() then
            bgCol = LerpColor(self.hoverLerp, Color(20, 28, 40, 200), Color(35, 48, 65, 240))
        else
            bgCol = Color(15, 18, 25, 100)
        end
        draw.RoundedBox(5, 0, 0, w, h, bgCol)

        if self.hoverLerp > 0.05 then
            DrawGlow(0, 0, w, h, Color(COL_GOLD.r, COL_GOLD.g, COL_GOLD.b, math.floor(15 * self.hoverLerp)), 2)
        end

        if self:IsEnabled() then
            surface.SetDrawColor(255, 255, 255, math.floor(25 + 30 * self.hoverLerp))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end

        local textCol = self:IsEnabled() and Color(COL_WHITE.r, COL_WHITE.g, COL_WHITE.b, math.floor(180 + 75 * self.hoverLerp)) or Color(60, 65, 75)
        draw.SimpleText("Next >", "ArkInventory_Trebuchet18", w / 2, h / 2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    nextBtn.DoClick = function()
        surface.PlaySound("ark_sound/ark_click.wav")
        if curPage < totalPages then
            ArkHDV.ClientData.HistoryPage = curPage + 1
            ArkHDV.RequestHistory()
        end
    end
end

