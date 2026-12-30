-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_invoice.lua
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

-- ============================================================================
--  ARK_MEDICAL — FACTURE DE SOINS (client)
--  Ticket papier présenté au patient à la fin de sa prise en charge : entête
--  de l'hôpital, détail des actes (praticien + montant), total qui s'écrit,
--  RÉGLER / PLUS TARD (dette), tampon "PAYÉE" à l'encaissement.
--  Même recette que ark_qte : horloge locale, easings, pools, sons partout.
-- ============================================================================

if SERVER then return end

ARK_MEDICAL_INVOICE = ARK_MEDICAL_INVOICE or {}

-- ----------------------------------------------------------------------------
-- Fonts
-- ----------------------------------------------------------------------------

local function S(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local function CreateFonts()
    local defs = {
        { "ARK_INV_Head",  "Chinese Rocks Rg",  34 },
        { "ARK_INV_Sub",   "Rajdhani SemiBold", 19 },
        { "ARK_INV_Line",  "Rajdhani SemiBold", 22 },
        { "ARK_INV_Small", "Rajdhani SemiBold", 16 },
        { "ARK_INV_Num",   "Chakra Petch",      24 },
        { "ARK_INV_Total", "Chakra Petch",      46 },
        { "ARK_INV_Btn",   "Chinese Rocks Rg",  26 },
        { "ARK_INV_Stamp", "Chinese Rocks Rg",  64 },
    }
    for _, d in ipairs(defs) do
        surface.CreateFont(d[1], {
            font = d[2], size = S(d[3]), weight = 600,
            antialias = true, extended = true,
        })
    end
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_INV_Fonts", CreateFonts)

-- ----------------------------------------------------------------------------
-- Palette papier
-- ----------------------------------------------------------------------------

local COL_PAPER   = Color(236, 232, 220)
local COL_PAPER_D = Color(222, 217, 202)
local COL_INK     = Color(28, 32, 36)
local COL_INK_DIM = Color(104, 108, 110)
local COL_RED     = Color(172, 44, 44)
local COL_RED_D   = Color(128, 28, 28)
local COL_GREEN   = Color(44, 132, 76)
local COL_GREY    = Color(150, 146, 136)
local COL_WHITE   = Color(255, 255, 255)
local COL_BLACK   = Color(0, 0, 0)

local MAT_GRAD_D = Material("gui/gradient_down")
local MAT_GRAD_U = Material("gui/gradient_up")
local MAT_GLOW   = Material("sprites/light_glow02_add")

-- couleurs de travail (aucune allocation par frame)
-- scratch du tampon (aucune allocation dans le chemin de rendu)
local MTX_POS   = Vector(0, 0, 0)
local MTX_SCALE = Vector(1, 1, 1)
local MTX_ANG   = Angle(0, -13, 0)

local sc_a = Color(0, 0, 0, 0)
local sc_b = Color(0, 0, 0, 0)

local function C(base, a)
    sc_a.r, sc_a.g, sc_a.b, sc_a.a = base.r, base.g, base.b, a or base.a
    return sc_a
end
local function C2(base, a)
    sc_b.r, sc_b.g, sc_b.b, sc_b.a = base.r, base.g, base.b, a or base.a
    return sc_b
end

local sc_shadow = Color(0, 0, 0, 0)
local function TextS(text, font, x, y, col, ax, ay, shadowA)
    sc_shadow.a = math.min(150, (shadowA or 90) * ((col.a or 255) / 255))
    draw.SimpleText(text, font, x + S(2), y + S(2), sc_shadow, ax, ay)
    draw.SimpleText(text, font, x, y, col, ax, ay)
end

-- ----------------------------------------------------------------------------
-- Primitives (cercles / anneaux en stencil — pools réutilisés)
-- ----------------------------------------------------------------------------

local SEGS = 36
local UNIT, POLY = {}, {}
for i = 1, SEGS do
    local a = (i / SEGS) * math.pi * 2
    UNIT[i] = { math.cos(a), math.sin(a) }
    POLY[i] = { x = 0, y = 0 }
end

local function FilledCircle(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, SEGS do
        POLY[i].x = cx + UNIT[i][1] * r
        POLY[i].y = cy + UNIT[i][2] * r
    end
    surface.DrawPoly(POLY)
end

local function Ring(cx, cy, r, thick, col)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255)
    render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    FilledCircle(cx, cy, math.max(0, r - thick), COL_WHITE)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    FilledCircle(cx, cy, r, col)
    render.SetStencilEnable(false)
end

local function Glow(cx, cy, size, col)
    surface.SetMaterial(MAT_GLOW)
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(cx - size, cy - size, size * 2, size * 2)
end

-- pointillés de conduite (acte ......... montant)
local function Leader(x1, x2, y, col)
    surface.SetDrawColor(col)
    local dot = S(3)
    local step = S(9)
    local x = x1
    while x < x2 do
        surface.DrawRect(x, y, dot, S(2))
        x = x + step
    end
end

local function easeOutCubic(t) local u = 1 - t return 1 - u * u * u end
local function easeOutBack(t)
    local c1, c3 = 1.70158, 2.70158
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

local function Snd(path, pitch, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(path, 60, pitch or 100, vol or 0.5, CHAN_STATIC) end
end

-- générateur déterministe (fibres du papier, code-barres) : même facture =
-- même papier, aucun scintillement d'une frame à l'autre
local function LCG(seed)
    local s = (seed or 1) % 2147483647
    if s <= 0 then s = s + 2147483646 end
    return function()
        s = (s * 16807) % 2147483647
        return s / 2147483647
    end
end

-- ----------------------------------------------------------------------------
-- Panel
-- ----------------------------------------------------------------------------

function ARK_MEDICAL_INVOICE.Close()
    if IsValid(ARK_MEDICAL_INVOICE.Panel) then
        ARK_MEDICAL_INVOICE.Panel:Remove()
    end
end

function ARK_MEDICAL_INVOICE.Open(data)
    if not data or (tonumber(data.total) or 0) <= 0 then return end

    -- déjà ouverte : on met à jour au lieu d'empiler un second ticket
    if IsValid(ARK_MEDICAL_INVOICE.Panel) then
        ARK_MEDICAL_INVOICE.Panel:Refresh(data)
        return
    end

    local p = vgui.Create("EditablePanel")
    ARK_MEDICAL_INVOICE.Panel = p
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(p, function(p) p:Remove() end)
    end
    p:SetKeyboardInputEnabled(true)
    p:RequestFocus()

    p.Data     = data
    p.Clock    = 0
    p.LastReal = RealTime()
    p.Shake    = 0
    p.TotalShown = 0
    p.Stamped  = nil
    p.Dust     = {}
    p.PayRect  = { 0, 0, 0, 0 }
    p.LaterRect = { 0, 0, 0, 0 }
    p.OtherRect = { 0, 0, 0, 0 }
    p.Denied   = 0
    -- le menu ESC peut être DÉJÀ ouvert quand le ticket arrive : ne pas le
    -- fermer de force ni s'auto-détruire au premier Think — on attend qu'il
    -- se referme, seule une OUVERTURE pendant le ticket vaut "plus tard"
    p.GameUIAtOpen = gui.IsGameUIVisible()

    -- fibres du papier (posées une fois)
    p.Fibers = {}
    do
        local rnd = LCG((tonumber(data.num) or 1) * 7919 + 13)
        for i = 1, 90 do
            p.Fibers[i] = { rnd(), rnd(), 0.4 + rnd() * 1.6, 10 + rnd() * 16 }
        end
    end

    -- code-barres précalculé (offsets/largeurs en px) : le régénérer via LCG
    -- à chaque frame dans Paint = closure + boucle inutiles par frame
    p.Bars = {}
    do
        local rnd = LCG((tonumber(data.num) or 1) * 31 + 7)
        local off = 0
        for i = 1, 60 do
            local bw = S(1) + math.floor(rnd() * S(4))
            p.Bars[i] = { off, bw }
            off = off + bw + S(2) + math.floor(rnd() * S(3))
        end
        p.BarsSpan = off
    end

    -- mise en page (unités écran)
    local lines = data.lines or {}
    local nLines = math.min(#lines, 9)
    p.NLines = nLines
    p.W = math.min(ScrW() * 0.46, S(700))
    p.H = S(178) + S(30) + nLines * S(46) + ((data.more or 0) > 0 and S(28) or 0)
        + S(150) + S(96) + S(70)
    -- X0 et Y0, jamais X et Y : sur un panneau, ecrire p.X ou p.Y le deplace vraiment
    p.X0 = (ScrW() - p.W) * 0.5
    p.Y0 = (ScrH() - p.H) * 0.5

    function p:Refresh(d)
        local wasPaid = self.Data.paid
        self.Data = d
        -- la facture a pu changer entre-temps (nouvel acte) : on remesure
        self.NLines = math.min(#(d.lines or {}), 9)
        self.H = S(178) + S(30) + self.NLines * S(46)
            + ((d.more or 0) > 0 and S(28) or 0) + S(150) + S(96) + S(70)
        self.Y0 = (ScrH() - self.H) * 0.5
        if d.paid and not wasPaid and not self.Stamped then
            self:Stamp()
        end
    end

    -- tampon "PAYÉE" : slam + poussière + secousse
    function p:Stamp()
        self.Stamped = SysTime()
        self.Shake = S(14)
        Snd("physics/wood/wood_crate_impact_hard2.wav", 90, 0.75)
        Snd("items/suitchargeok1.wav", 130, 0.55)
        local rnd = LCG(4242)
        for i = 1, 22 do
            local a = rnd() * math.pi * 2
            local sp = S(60) + rnd() * S(220)
            self.Dust[i] = {
                x = 0, y = 0,
                vx = math.cos(a) * sp, vy = math.sin(a) * sp - S(40),
                life = 0.5 + rnd() * 0.5, t = 0, sz = S(2) + rnd() * S(4),
            }
        end
    end

    -- solde LIVE (NWInt locale) : le snapshot serveur ne sert que de secours —
    -- un joueur qui gagne l'argent pendant que le ticket est ouvert doit
    -- pouvoir régler sans le rouvrir
    function p:Money()
        local lp = LocalPlayer()
        if IsValid(lp) then return lp:GetNWInt("CharacterMoney", tonumber(self.Data.money) or 0) end
        return tonumber(self.Data.money) or 0
    end

    function p:CanAfford()
        return self:Money() >= (tonumber(self.Data.total) or 0)
    end

    function p:DoPay()
        if self.Data.paid or self.Stamped then return end
        -- armement : jamais un débit sur l'ENTREE (ou le clic) de la frame
        -- d'apparition — le joueur doit avoir VU la facture
        if self.Clock < 0.5 then return end
        if not self:CanAfford() then
            self.Denied = SysTime()
            self.Shake = S(9)
            Snd("common/wpn_denyselect.wav", 100, 0.5)
            return
        end
        Snd("buttons/button14.wav", 110, 0.6)
        net.Start("ARK_MED_Pay")
        net.WriteUInt(math.Clamp(tonumber(self.Data.total) or 0, 0, 4294967295), 32)
        net.SendToServer()
    end

    -- FAIRE PAYER : tendre la note a un joueur proche, qui acceptera (ou non)
    -- de la regler. Le serveur reverifie tout : distance, dette, montant.
    function p:DoAskOther()
        if self.Data.paid or self.Stamped or self.Data.r == "copy" then return end
        if self.Clock < 0.5 then return end
        local lp = LocalPlayer()
        local proches = {}
        for _, pl in ipairs(player.GetAll()) do
            if pl ~= lp and pl:Alive() and ARK_MenuPeutMontrer(pl)
                and pl:GetPos():DistToSqr(lp:GetPos()) < 300 * 300 then
                proches[#proches + 1] = pl
            end
        end
        if #proches == 0 then
            self.Denied = SysTime()
            self.Shake = S(9)
            Snd("common/wpn_denyselect.wav", 100, 0.5)
            chat.AddText(COL_RED, "[Facture] ", COL_WHITE,
                "Personne a proximite pour regler votre facture.")
            return
        end
        local menu = DermaMenu()
        for _, pl in ipairs(proches) do
            local nom = KL_DisplayName(lp, pl, true)   -- le nom de la plaque, visage emprunte compris
            menu:AddOption("Demander a " .. nom, function()
                if not IsValid(pl) then return end
                if not ARK_MenuPeutMontrer(pl) then
                    ARK_SendNotification("Facture", nom .. " est trop loin.", "error", 4)
                    return
                end
                net.Start("ARK_MED_PayReq")
                net.WriteEntity(pl)
                net.SendToServer()
                Snd("buttons/button14.wav", 110, 0.6)
            end)
        end
        menu:Open()
    end

    function p:DoLater()
        Snd("physics/cardboard/cardboard_box_impact_soft2.wav", 110, 0.45)
        self:Remove()
    end

    function p:Think()
        -- mort/respawn : le ticket ne survit pas à l'écran de mort
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then
            self:Remove()
            return
        end
        -- ESC : le moteur ne route pas la touche jusqu'au panel. Seule une
        -- OUVERTURE du menu pendant le ticket vaut "plus tard" — s'il était
        -- déjà ouvert à l'arrivée, on le laisse tranquille
        if gui.IsGameUIVisible() then
            if not self.GameUIAtOpen then
                gui.HideGameUI()
                self:DoLater()
                return
            end
        else
            self.GameUIAtOpen = false
        end
        local now = RealTime()
        local dt = math.min(now - self.LastReal, 0.1)
        self.LastReal = now
        self.Clock = self.Clock + dt

        self.Shake = math.max(0, self.Shake - dt * S(60))

        -- total qui s'incrémente (démarre après le défilé des lignes)
        local total = tonumber(self.Data.total) or 0
        local startAt = 0.35 + self.NLines * 0.055 + 0.12
        if self.Clock > startAt then
            self.TotalShown = math.Approach(self.TotalShown, total, dt * math.max(total, 40) * 2.2)
        end

        for _, d in pairs(self.Dust) do
            d.t = d.t + dt
            d.x = d.x + d.vx * dt
            d.y = d.y + d.vy * dt
            d.vy = d.vy + S(700) * dt
        end

        if self.Stamped and SysTime() - self.Stamped > 2.4 then
            self:Remove()
        end
    end

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()
        local function hit(r)
            return mx >= r[1] and mx <= r[1] + r[3] and my >= r[2] and my <= r[2] + r[4]
        end
        if self.Data.paid or self.Stamped then
            self:Remove()
            return
        end
        if hit(self.PayRect) then self:DoPay() return end
        if hit(self.OtherRect) then self:DoAskOther() return end
        if hit(self.LaterRect) then self:DoLater() return end
    end

    function p:OnKeyCodePressed(key)
        if key == KEY_F10 or key == KEY_ESCAPE then
            self:DoLater()
        elseif key == KEY_ENTER or key == KEY_PAD_ENTER then
            self:DoPay()
        end
    end

    function p:OnRemove()
        if ARK_MEDICAL_INVOICE.Panel == self then ARK_MEDICAL_INVOICE.Panel = nil end
    end

    -- bouton (hors Paint : aucune closure allouée par frame)
    function p:Button(bx2, by2, bw, bh, label, col, enabled, rect, dim)
        rect[1], rect[2], rect[3], rect[4] = bx2, by2, bw, bh
        local mx, my = self:CursorPos()
        local hov = enabled and not dim
            and mx >= bx2 and mx <= bx2 + bw and my >= by2 and my <= by2 + bh
        local base = enabled and col or COL_GREY
        if hov then
            Glow(bx2 + bw * 0.5, by2 + bh * 0.5, bw * 0.42, C2(base, 70))
        end
        surface.SetDrawColor(C(base, dim and 90 or 255))
        surface.DrawRect(bx2, by2, bw, bh)
        surface.SetDrawColor(C(COL_BLACK, hov and 120 or 60))
        surface.DrawOutlinedRect(bx2, by2, bw, bh, S(2))
        draw.SimpleText(label, "ARK_INV_Btn", bx2 + bw * 0.5,
            by2 + bh * 0.5 + (hov and S(1) or 0),
            C(COL_PAPER, dim and 140 or 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    Snd("physics/cardboard/cardboard_box_impact_soft3.wav", 95, 0.6)
    Snd("buttons/lightswitch2.wav", 130, 0.35)

    -- ------------------------------------------------------------------------
    -- Rendu
    -- ------------------------------------------------------------------------
    function p:Paint(w, h)
        local d = self.Data
        local clock = self.Clock
        local intro = math.min(clock / 0.42, 1)
        local k = easeOutCubic(intro)
        local cur = d.cur or "ryos"

        -- AUCUN voile ni flou plein écran : la feuille se pose sur le jeu, on
        -- ne noircit pas la moitié de l'écran derrière elle. Seule l'ombre
        -- portée du papier (plus bas) le détache du décor.

        -- le ticket tombe du haut avec un léger rebond + secousse résiduelle
        local drop = easeOutBack(math.min(clock / 0.55, 1))
        local shx = (self.Shake > 0) and math.Rand(-self.Shake, self.Shake) or 0
        local shy = (self.Shake > 0) and math.Rand(-self.Shake, self.Shake) or 0
        local x = self.X0 + shx
        local y = self.Y0 - (1 - drop) * S(260) + shy
        local tw, th = self.W, self.H

        -- ombre portée franche (le halo noir qui bavait autour a sauté)
        surface.SetDrawColor(C(COL_BLACK, 130 * k))
        surface.DrawRect(x + S(10), y + S(14), tw, th)

        -- papier
        surface.SetDrawColor(C(COL_PAPER, 255))
        surface.DrawRect(x, y, tw, th)
        surface.SetMaterial(MAT_GRAD_D)
        surface.SetDrawColor(C(COL_BLACK, 26))
        surface.DrawTexturedRect(x, y, tw, S(90))
        surface.SetMaterial(MAT_GRAD_U)
        surface.SetDrawColor(C(COL_BLACK, 34))
        surface.DrawTexturedRect(x, y + th - S(120), tw, S(120))

        -- fibres du papier
        surface.SetDrawColor(C(COL_INK, 14))
        for i = 1, #self.Fibers do
            local f = self.Fibers[i]
            surface.DrawRect(x + f[1] * tw, y + f[2] * th, f[4], f[3])
        end

        -- ------------------------------------------------------------------
        -- Entête rouge : sceau + hôpital
        -- ------------------------------------------------------------------
        local hh = S(92)
        surface.SetDrawColor(C(COL_RED, 255))
        surface.DrawRect(x, y, tw, hh)
        surface.SetDrawColor(C(COL_RED_D, 255))
        surface.DrawRect(x, y + hh, tw, S(3))

        -- sceau : anneau + croix médicale
        local sx, sy = x + S(56), y + hh * 0.5
        local pulse = 0.85 + 0.15 * math.sin(clock * 3)
        Ring(sx, sy, S(30), S(3), C(COL_PAPER, 255))
        Ring(sx, sy, S(36), S(1), C(COL_PAPER, 110 * pulse))
        surface.SetDrawColor(C(COL_PAPER, 255))
        surface.DrawRect(sx - S(4), sy - S(16), S(8), S(32))
        surface.DrawRect(sx - S(16), sy - S(4), S(32), S(8))

        local hosp = d.hosp
        hosp = (hosp and hosp ~= "") and ("HOPITAL DE " .. string.upper(hosp)) or "HOPITAL CENTRAL"
        TextS(hosp, "ARK_INV_Head", x + S(102), y + S(26), C(COL_PAPER, 255), 0, 0, 120)
        draw.SimpleText("FACTURE DE SOINS", "ARK_INV_Sub", x + S(104), y + S(62),
            C(COL_PAPER, 205))

        draw.SimpleText(string.format("N° %06d", tonumber(d.num) or 0), "ARK_INV_Small",
            x + tw - S(24), y + S(26), C(COL_PAPER, 235), TEXT_ALIGN_RIGHT)
        draw.SimpleText(d.dt or "", "ARK_INV_Small",
            x + tw - S(24), y + S(48), C(COL_PAPER, 180), TEXT_ALIGN_RIGHT)

        -- ------------------------------------------------------------------
        -- Patient + entêtes de colonnes
        -- ------------------------------------------------------------------
        local cy = y + hh + S(24)
        draw.SimpleText("PATIENT", "ARK_INV_Small", x + S(28), cy, C(COL_INK_DIM, 255))
        draw.SimpleText(string.upper(d.n or "?"), "ARK_INV_Line", x + S(28), cy + S(18),
            C(COL_INK, 255))

        if d.ata then
            local pu = 0.65 + 0.35 * math.sin(clock * 5)
            draw.SimpleText("ATA ENCORE ACTIF", "ARK_INV_Small", x + tw - S(28), cy + S(20),
                C(COL_RED, 255 * pu), TEXT_ALIGN_RIGHT)
        else
            draw.SimpleText("SOINS TERMINES", "ARK_INV_Small", x + tw - S(28), cy + S(20),
                C(COL_GREEN, 235), TEXT_ALIGN_RIGHT)
        end

        cy = cy + S(56)
        surface.SetDrawColor(C(COL_INK, 70))
        surface.DrawRect(x + S(26), cy, tw - S(52), 1)
        draw.SimpleText("ACTE", "ARK_INV_Small", x + S(28), cy + S(6), C(COL_INK_DIM, 255))
        draw.SimpleText("MONTANT", "ARK_INV_Small", x + tw - S(28), cy + S(6),
            C(COL_INK_DIM, 255), TEXT_ALIGN_RIGHT)
        cy = cy + S(28)

        -- ------------------------------------------------------------------
        -- Lignes (défilé décalé)
        -- ------------------------------------------------------------------
        local lines = d.lines or {}
        for i = 1, self.NLines do
            local l = lines[i]
            if l then
                local t = math.Clamp((clock - 0.35 - (i - 1) * 0.055) / 0.24, 0, 1)
                if t > 0 then
                    local e = easeOutCubic(t)
                    local ly = cy + (i - 1) * S(46)
                    local off = (1 - e) * S(26)
                    local a = 255 * e

                    if i % 2 == 0 then
                        surface.SetDrawColor(C(COL_PAPER_D, 150 * e))
                        surface.DrawRect(x + S(26), ly - S(4), tw - S(52), S(42))
                    end

                    draw.SimpleText(l.l or "?", "ARK_INV_Line", x + S(28) + off, ly,
                        C(COL_INK, a))
                    draw.SimpleText("Praticien : " .. (l.mn or "?"), "ARK_INV_Small",
                        x + S(28) + off, ly + S(22), C(COL_INK_DIM, a))

                    local price = string.format("%d %s", tonumber(l.p) or 0, cur)
                    surface.SetFont("ARK_INV_Num")
                    local pwd = surface.GetTextSize(price)
                    Leader(x + S(28) + off + S(300), x + tw - S(34) - pwd, ly + S(14),
                        C(COL_INK, 60 * e))
                    draw.SimpleText(price, "ARK_INV_Num", x + tw - S(28) - off, ly + S(2),
                        C(COL_INK, a), TEXT_ALIGN_RIGHT)
                end
            end
        end
        cy = cy + self.NLines * S(46)

        if (d.more or 0) > 0 then
            draw.SimpleText(string.format("+ %d autre(s) acte(s)", d.more), "ARK_INV_Small",
                x + S(28), cy, C(COL_INK_DIM, 235))
            cy = cy + S(28)
        end

        -- ------------------------------------------------------------------
        -- Perforation + total
        -- ------------------------------------------------------------------
        cy = cy + S(16)
        Leader(x + S(26), x + tw - S(26), cy, C(COL_INK, 90))
        FilledCircle(x, cy + S(1), S(9), C(COL_BLACK, 120 * k))
        FilledCircle(x + tw, cy + S(1), S(9), C(COL_BLACK, 120 * k))
        cy = cy + S(26)

        draw.SimpleText("TOTAL A REGLER", "ARK_INV_Sub", x + S(28), cy + S(18),
            C(COL_INK, 255))
        local totalTxt = string.format("%d", math.Round(self.TotalShown))
        TextS(totalTxt, "ARK_INV_Total", x + tw - S(28) - S(64), cy,
            C(COL_INK, 255), TEXT_ALIGN_RIGHT, 0, 110)
        draw.SimpleText(string.upper(cur), "ARK_INV_Sub", x + tw - S(28), cy + S(26),
            C(COL_RED, 255), TEXT_ALIGN_RIGHT)

        cy = cy + S(62)
        local money = self:Money()
        local afford = self:CanAfford()
        draw.SimpleText("Sur vous", "ARK_INV_Small", x + S(28), cy, C(COL_INK_DIM, 255))
        draw.SimpleText(string.format("%d %s", money, cur), "ARK_INV_Num",
            x + S(28) + S(70), cy - S(4), C(afford and COL_GREEN or COL_RED, 255))

        if not afford then
            local pu = 0.6 + 0.4 * math.sin(clock * 4)
            draw.SimpleText("Fonds insuffisants — prelevee sur vos gains",
                "ARK_INV_Small", x + tw - S(28), cy, C(COL_RED, 255 * pu), TEXT_ALIGN_RIGHT)
        end

        -- ------------------------------------------------------------------
        -- Boutons
        -- ------------------------------------------------------------------
        cy = cy + S(34)
        local gap = S(12)
        local bw, bh = (tw - S(56) - gap * 2) / 3, S(52)
        -- Une COPIE (la feuille qu'on relit dans son sac) n'est pas une demande
        -- de paiement : ses boutons sont morts, comme sur une note deja reglee.
        local paid = d.paid or self.Stamped or d.r == "copy" 

        local dx = 0
        if self.Denied and SysTime() - self.Denied < 0.35 then
            dx = math.sin((SysTime() - self.Denied) * 60) * S(6)
        end
        self:Button(x + S(28) + dx, cy, bw, bh,
            afford and "REGLER" or "SANS FONDS",
            COL_GREEN, afford, self.PayRect, paid)
        self:Button(x + S(28) + bw + gap, cy, bw, bh, "FAIRE PAYER",
            COL_RED, true, self.OtherRect, paid)
        self:Button(x + S(28) + (bw + gap) * 2, cy, bw, bh, "PLUS TARD",
            COL_INK, true, self.LaterRect, paid)

        -- ------------------------------------------------------------------
        -- Talon : code-barres + mention
        -- ------------------------------------------------------------------
        local sy2 = y + th - S(46)
        local bx0 = x + S(28)
        local bMax = tw - S(228)
        surface.SetDrawColor(C(COL_INK, 200))
        for i = 1, #self.Bars do
            local b = self.Bars[i]
            if b[1] > bMax then break end
            surface.DrawRect(bx0 + b[1], sy2, b[2], S(22))
        end
        draw.SimpleText("Merci de votre visite — reglement a l'accueil",
            "ARK_INV_Small", x + tw - S(28), sy2 + S(4), C(COL_INK_DIM, 235), TEXT_ALIGN_RIGHT)

        draw.SimpleText("ECHAP / F10 : plus tard      ENTREE : regler",
            "ARK_INV_Small", x + tw * 0.5, y + th + S(14), C(COL_PAPER, 150 * k),
            TEXT_ALIGN_CENTER)

        -- ------------------------------------------------------------------
        -- Tampon PAYÉE
        -- ------------------------------------------------------------------
        if self.Stamped then
            local st = SysTime() - self.Stamped
            local sc = st < 0.28 and (3.2 - 2.2 * easeOutCubic(st / 0.28)) or
                (1 + 0.05 * math.max(0, 1 - (st - 0.28) / 0.25))
            local a = math.min(st / 0.12, 1) * 255
            local cx2, cy2 = x + tw * 0.5, y + th * 0.56

            -- matrice réutilisée : en allouer une par frame pendant le tampon
            -- viole la règle "aucune allocation dans un chemin de rendu"
            local m = self.StampMtx
            if not m then
                m = Matrix()
                self.StampMtx = m
            end
            m:Identity() -- Rotate/Scale MULTIPLIENT : sans reset elles s'accumulent
            MTX_POS.x, MTX_POS.y = cx2, cy2
            m:Translate(MTX_POS)
            m:Rotate(MTX_ANG)
            MTX_SCALE.x, MTX_SCALE.y = sc, sc
            m:Scale(MTX_SCALE)
            MTX_POS.x, MTX_POS.y = -cx2, -cy2
            m:Translate(MTX_POS)
            cam.PushModelMatrix(m)
                local sw, sh2 = S(300), S(96)
                surface.SetDrawColor(C(COL_RED, a * 0.85))
                surface.DrawOutlinedRect(cx2 - sw * 0.5, cy2 - sh2 * 0.5, sw, sh2, S(5))
                surface.DrawOutlinedRect(cx2 - sw * 0.5 + S(9), cy2 - sh2 * 0.5 + S(9),
                    sw - S(18), sh2 - S(18), S(2))
                draw.SimpleText("PAYEE", "ARK_INV_Stamp", cx2, cy2, C(COL_RED, a),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.PopModelMatrix()

            -- poussière de papier
            for _, du in pairs(self.Dust) do
                local lt = 1 - math.Clamp(du.t / du.life, 0, 1)
                if lt > 0 then
                    surface.SetDrawColor(C(COL_INK, 180 * lt))
                    surface.DrawRect(cx2 + du.x, cy2 + du.y, du.sz, du.sz)
                end
            end
        end
    end
end

-- ----------------------------------------------------------------------------
-- Réception
-- ----------------------------------------------------------------------------

net.Receive("ARK_MED_Invoice", function()
    local raw = net.ReadString()
    local data = util.JSONToTable(raw or "")
    if not data then return end

    -- reçu de paiement : on tamponne le ticket ouvert, mais on n'ouvre JAMAIS
    -- un popup de plein écran non demandé (prélèvement de dette en plein combat)
    if data.r == "paid" then
        if IsValid(ARK_MEDICAL_INVOICE.Panel) then
            ARK_MEDICAL_INVOICE.Panel:Refresh(data)
        end
        return
    end

    -- jamais par-dessus un QTE, une opération, le dossier ou le bureau en
    -- cours (vol de focus/souris) — le joueur peut la rouvrir via le dossier
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if ARK_MEDICAL_OP and IsValid(ARK_MEDICAL_OP.Panel) then return end
    if data.r ~= "copy" then
        if ARK_MEDICAL_UI and IsValid(ARK_MEDICAL_UI.Panel) then return end
        if ARK_MEDICAL_OFFICE and IsValid(ARK_MEDICAL_OFFICE.Panel) then return end
    end

    ARK_MEDICAL_INVOICE.Open(data)
end)

-- un joueur proche nous tend sa note : on accepte de la regler, ou pas
net.Receive("ARK_MED_PayAsk", function()
    local debiteur = net.ReadEntity()
    local nom = net.ReadString()
    local total = net.ReadUInt(32)
    local cur = (ARK_MEDICAL and ARK_MEDICAL.Config and ARK_MEDICAL.Config.billing
        and ARK_MEDICAL.Config.billing.currency_label) or "ryos"
    local function Repondre(ok)
        net.Start("ARK_MED_PayFor")
        net.WriteEntity(debiteur)
        net.WriteUInt(total, 32)
        net.WriteBool(ok)
        net.SendToServer()
    end
    Snd("physics/cardboard/cardboard_box_impact_soft3.wav", 105, 0.5)
    Derma_Query(string.format("%s vous demande de regler sa facture d'hopital : %s %s.",
            nom, string.Comma(total), cur),
        "Facture d'hopital",
        "Payer " .. string.Comma(total) .. " " .. cur, function() Repondre(true) end,
        "Refuser", function() Repondre(false) end)
end)

-- ouvrir sa facture à la demande (bouton du dossier, ou à la main)
concommand.Add("ark_medical_facture", function()
    net.Start("ARK_MED_InvoiceReq")
    net.SendToServer()
end)

