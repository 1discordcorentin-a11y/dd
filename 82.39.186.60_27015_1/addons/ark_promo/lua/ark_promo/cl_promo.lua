-- oink.industries
-- lua source: addons/ark_promo/lua/ark_promo/cl_promo.lua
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

if not CLIENT then return end

-- 09/12/2026 (FPS) : materiaux resolus une fois par chemin (Material() etait refait a chaque image) ;
-- un materiau en erreur est redemande a chaque image, comme avant. Couleurs des Paint sans objet neuf.
local ARK_MATS_UI = {}
local cvMatUI   -- coupe-circuit serveur ark_hud_menus_materiaux (sh_ark_hud_reglages.lua) : 0 = Material() a chaque image
local function MatUI(path, flags)
    cvMatUI = cvMatUI or GetConVar("ark_hud_menus_materiaux")
    if cvMatUI and not cvMatUI:GetBool() then return Material(path, flags) end
    local parFlags = ARK_MATS_UI[flags]
    if not parFlags then parFlags = {} ARK_MATS_UI[flags] = parFlags end
    local m = parFlags[path]
    if m then return m end
    m = Material(path, flags)
    if m and not m:IsError() then parFlags[path] = m end
    return m
end
local COL_CONTOUR = Color(0, 0, 0, 50)
local colBouton = Color(255, 255, 255, 255)

local function ShowPromoPopup()
    local cfg = ARK_PROMO.Config

    surface.PlaySound(cfg.OpenSound)

    local sw, sh = ScrW(), ScrH()
    local scale = math.min(sw / cfg.ScreenW, sh / cfg.ScreenH)

    local offsetX = (sw - (cfg.ScreenW * scale)) / 2
    local offsetY = (sh - (cfg.ScreenH * scale)) / 2

    local function GS(val) return val * scale end
    local function GP(pos) return offsetX + (pos.x * scale), offsetY + (pos.y * scale) end

    local frame = vgui.Create("DFrame")
    frame:SetSize(sw, sh)
    frame:SetPos(0, 0)
    frame:SetTitle("")
    frame:ShowCloseButton(false)
    frame:SetDraggable(false)
    frame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(frame, function(p) p:Remove() end)
    end
    frame:SetAlpha(0)

    frame:AlphaTo(255, cfg.AnimationDuration, 0)

    local function DrawAbsolute(mat, x, y, w, h)
        local px, py = GP({x = x, y = y})
        surface.SetMaterial(MatUI(mat, "noclamp smooth"))
        surface.DrawTexturedRect(px, py, GS(w), GS(h))
    end

    surface.CreateFont("ArkPromo_Arkaia", { font = "Outfit", size = GS(cfg.TextSizes.Arkaia), weight = 650, antialias = true })
    surface.CreateFont("ArkPromo_Sub", { font = "Outfit", size = GS(cfg.TextSizes.Sub), weight = 700, antialias = true })
    surface.CreateFont("ArkPromo_Exclu", { font = "Outfit", size = GS(cfg.TextSizes.Exclu), weight = 800, antialias = true })
    surface.CreateFont("ArkPromo_Body", { font = "Outfit", size = GS(cfg.TextSizes.Body), weight = 500, antialias = true })
    surface.CreateFont("ArkPromo_Coupon", { font = "Outfit", size = GS(cfg.TextSizes.Coupon), weight = 800, antialias = true })
    surface.CreateFont("ArkPromo_Button", { font = "Outfit", size = GS(cfg.TextSizes.Button), weight = 800, antialias = true })

    local colGold = Color(255, 212, 60)
    local colGrey = Color(80, 80, 80)
    local colGreyLight = Color(140, 140, 140)

    frame.Paint = function(self, w, h)
        local alpha = self:GetAlpha()
        surface.SetDrawColor(255, 255, 255, alpha)

        DrawAbsolute(cfg.Materials.Behind.path, cfg.Positions.Behind.x, cfg.Positions.Behind.y, cfg.Materials.Behind.w, cfg.Materials.Behind.h)

        DrawAbsolute(cfg.Materials.Mid.path, cfg.Positions.Mid.x, cfg.Positions.Mid.y, cfg.Materials.Mid.w, cfg.Materials.Mid.h)

        local cx = sw / 2
        local baseRowY = sh / 2 - GS(100)
        local offsets = cfg.TextOffsets

        draw.SimpleTextOutlined("ARKAIA", "ArkPromo_Arkaia", cx + GS(offsets.Arkaia.x), baseRowY + GS(offsets.Arkaia.y), colGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL_CONTOUR)

        draw.SimpleText("Les Nouveaux Shinobi", "ArkPromo_Sub", cx + GS(offsets.Sub.x), baseRowY + GS(offsets.Sub.y), colGrey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText("OFFRE EXCLUSIF !", "ArkPromo_Exclu", cx + GS(offsets.Exclu.x), baseRowY + GS(offsets.Exclu.y), colGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local bodyY = baseRowY + GS(offsets.Body.y)
        local bodyX = cx + GS(offsets.Body.x)

        surface.SetFont("ArkPromo_Body")
        local txt1 = "B\195\169n\195\169ficiez de "
        local w1 = surface.GetTextSize(txt1)
        draw.SimpleText(txt1, "ArkPromo_Body", bodyX, bodyY, colGreyLight, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local txt2 = "-20% "
        local w2 = surface.GetTextSize(txt2)
        draw.SimpleText(txt2, "ArkPromo_Body", bodyX + w1, bodyY, colGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        draw.SimpleText("sur toute la", "ArkPromo_Body", bodyX + w1 + w2, bodyY, colGreyLight, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local txt3 = "boutique avec le coupon : "
        local w3 = surface.GetTextSize(txt3)
        draw.SimpleText(txt3, "ArkPromo_Body", bodyX, bodyY + GS(25), colGreyLight, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText("Ouverture", "ArkPromo_Body", bodyX + w3, bodyY + GS(25), colGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local dateLabel = "Valide jusqu'au "
        local dateVal = "18/02/26"
        surface.SetFont("ArkPromo_Body")
        local lw = surface.GetTextSize(dateLabel)
        local vw = surface.GetTextSize(dateVal)
        local totalW = lw + vw
        local startX = cx + GS(offsets.Date.x) - (totalW / 2)

        draw.SimpleText(dateLabel, "ArkPromo_Body", startX, baseRowY + GS(offsets.Date.y), colGreyLight, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(dateVal, "ArkPromo_Body", startX + lw, baseRowY + GS(offsets.Date.y), colGold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        local couponX = cx + GS(offsets.CouponSide.x)
        local couponY = baseRowY + GS(offsets.CouponSide.y)
        draw.SimpleText("Coupon", "ArkPromo_Coupon", couponX, couponY, colGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("-20%", "ArkPromo_Coupon", couponX, couponY + GS(32), colGold, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local function CreateStaticButton(matCfg, x, y, btnText)
        local baseW, baseH = GS(matCfg.w), GS(matCfg.h)
        local px, py = GP({x = x, y = y})

        local btn = vgui.Create("DButton", frame)
        btn:SetSize(baseW, baseH)
        btn:SetPos(px, py)
        btn:SetText("")

        btn.Paint = function(self, w, h)
            local alpha = self:GetParent():GetAlpha()
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(MatUI(matCfg.path, "noclamp smooth"))
            surface.DrawTexturedRect(0, 0, w, h)

            if btnText then
                colBouton.r, colBouton.g, colBouton.b = colGold.r, colGold.g, colGold.b
                colBouton.a = math.min(tonumber(alpha) or 255, 255)
                draw.SimpleText(
                    btnText,
                    "ArkPromo_Button",
                    w / 2, h / 2,
                    colBouton,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
                )
            end
        end
        return btn
    end

    local closeBtn = CreateStaticButton(cfg.Materials.Close, cfg.Positions.Close.x, cfg.Positions.Close.y)
    closeBtn.DoClick = function()
        frame:AlphaTo(0, 0.3, 0, function()
            if IsValid(frame) then frame:Remove() end
        end)
    end

    local useBtn = CreateStaticButton(cfg.Materials.Use, cfg.Positions.Use.x, cfg.Positions.Use.y, "Utiliser")
    useBtn.DoClick = function()
        gui.OpenURL(cfg.ShopURL)
    end
end

net.Receive("Ark_Promo_Show", function()
    print("[ArkPromo] Received Ark_Promo_Show network message")
    ShowPromoPopup()
end)

