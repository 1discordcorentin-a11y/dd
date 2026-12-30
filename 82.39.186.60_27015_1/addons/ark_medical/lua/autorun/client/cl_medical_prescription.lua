-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_prescription.lua
﻿-- ───────────────────────────────────────────────────────────────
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
--  ARK_MEDICAL — ORDONNANCE manuscrite (client)
--  Le soignant ÉCRIT À LA SOURIS sur une feuille à en-tête : plume (3 encres,
--  3 épaisseurs), gomme, annulation, signature, puis DÉLIVRER au patient.
--  À la lecture, l'encre se ré-écrit trait par trait sous les yeux du patient.
--
--  Le tracé vit en coordonnées 0..1023 RELATIVES à la feuille : il se réaffiche
--  identique quelle que soit la résolution de celui qui le lit.
--
--  RENDU : l'encre est CUITE dans une RenderTarget, en AJOUT (jamais de
--  re-rendu complet sauf gomme/annulation). Redessiner 4000 points par frame
--  au trait épais = des dizaines de milliers d'appels surface par frame :
--  injouable. Ici une frame ne dessine que les segments NOUVEAUX.
-- ============================================================================

if SERVER then return end

ARK_MEDICAL_RX = ARK_MEDICAL_RX or {}

local function S(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local function CreateFonts()
    local defs = {
        { "ARK_RX_Head",  "Chinese Rocks Rg",  32 },
        { "ARK_RX_Sub",   "Rajdhani SemiBold", 19 },
        { "ARK_RX_Small", "Rajdhani SemiBold", 16 },
        { "ARK_RX_Btn",   "Chinese Rocks Rg",  22 },
    }
    for _, d in ipairs(defs) do
        surface.CreateFont(d[1], {
            font = d[2], size = S(d[3]), weight = 600,
            antialias = true, extended = true,
        })
    end
    -- Encre TAPÉE : ces polices sont dessinées DANS la RenderTarget (repère
    -- 0..1023), pas à l'écran — leur taille ne doit donc PAS suivre la
    -- résolution, sinon le même texte changerait de taille d'un poste à l'autre.
    local inks = { 34, 48, 66 }
    for i, sz in ipairs(inks) do
        surface.CreateFont("ARK_RX_Ink" .. i, {
            font = "Chinese Rocks Rg", size = sz, weight = 600,
            antialias = true, extended = true,
        })
    end
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_RX_Fonts", CreateFonts)

local COL_PAPER   = Color(240, 237, 226)
local COL_PAPER_D = Color(226, 221, 206)
local COL_INK     = Color(28, 32, 36)
local COL_INK_DIM = Color(112, 116, 118)
local COL_RED     = Color(172, 44, 44)
local COL_GREEN   = Color(44, 132, 76)
local COL_GREY    = Color(150, 146, 136)
local COL_BLACK   = Color(0, 0, 0)
local COL_WHITE   = Color(255, 255, 255)

local INKS = {
    Color(26, 32, 60),    -- encre noire-bleutée
    Color(30, 76, 168),   -- bleue
    Color(168, 34, 34),   -- rouge
}
-- épaisseurs exprimées en unités FEUILLE (0..1023) : indépendantes de l'écran
local WIDTHS = { 3, 6, 10 }

local MAT_BLUR   = Material("pp/blurscreen")
local MAT_GRAD_D = Material("gui/gradient_down")
local MAT_GRAD_U = Material("gui/gradient_up")

local sc_a = Color(0, 0, 0, 0)
local function C(base, a)
    sc_a.r, sc_a.g, sc_a.b, sc_a.a = base.r, base.g, base.b, a or base.a
    return sc_a
end

-- Deuxieme teinte de brouillon : DEUX couleurs derivees peuvent etre vivantes en
-- meme temps dans un seul appel (le fond et la surbrillance d'un champ). Avec un
-- seul scratch, la seconde ecraserait la premiere avant qu'elle soit dessinee.
local sc_b = Color(0, 0, 0, 0)
local function C2(base, a)
    sc_b.r, sc_b.g, sc_b.b, sc_b.a = base.r, base.g, base.b, a or base.a
    return sc_b
end

local SEGS = 10
local UNIT, POLY = {}, {}
for i = 1, SEGS do
    local a = (i / SEGS) * math.pi * 2
    UNIT[i] = { math.cos(a), math.sin(a) }
    POLY[i] = { x = 0, y = 0 }
end
local function Dot(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, SEGS do
        POLY[i].x = cx + UNIT[i][1] * r
        POLY[i].y = cy + UNIT[i][2] * r
    end
    surface.DrawPoly(POLY)
end

local function Snd(path, pitch, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(path, 60, pitch or 100, vol or 0.4, CHAN_STATIC) end
end

local function easeOutCubic(t) local u = 1 - t return 1 - u * u * u end

-- F10 est sondé en NIVEAU par plusieurs panels (dossier, pad, lecture) : sans
-- verrou partagé, un seul appui les ferme TOUS en cascade (et coupe la
-- canalisation du praticien). Celui qui consomme la touche pose le verrou.
ARK_MEDICAL_RX.KeyLock = ARK_MEDICAL_RX.KeyLock or 0
local function F10Consumed()
    ARK_MEDICAL_RX.KeyLock = SysTime() + 0.4
end
local function F10Free()
    return SysTime() > (ARK_MEDICAL_RX.KeyLock or 0)
end

-- plafonds MIROIR du serveur
local MAX_STROKES = 400
local MAX_POINTS  = 4000

-- ----------------------------------------------------------------------------
-- RenderTargets : une pour l'écriture, une pour la lecture
-- ----------------------------------------------------------------------------

local RT_SIZE = 1024
-- 18/12 : créées à la première ouverture (OpenPad, OpenView), sous les mêmes noms et
-- réglages, et plus au chargement : un joueur qui n'écrit ni ne lit d'ordonnance ne
-- paie plus deux textures de 1024 x 1024 en mémoire vidéo.
local rtEdit, rtRead, matEdit, matRead
local function PretEdit()
    if rtEdit then return end
    rtEdit = GetRenderTarget("ark_rx_edit", RT_SIZE, RT_SIZE)
    matEdit = CreateMaterial("ark_rx_edit_mat", "UnlitGeneric", {
        ["$basetexture"] = "models/debug/debugwhite",
        ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1",
    })
    matEdit:SetTexture("$basetexture", rtEdit)
end
local function PretRead()
    if rtRead then return end
    rtRead = GetRenderTarget("ark_rx_read", RT_SIZE, RT_SIZE)
    matRead = CreateMaterial("ark_rx_read_mat", "UnlitGeneric", {
        ["$basetexture"] = "models/debug/debugwhite",
        ["$translucent"] = "1", ["$vertexalpha"] = "1", ["$vertexcolor"] = "1",
    })
    matRead:SetTexture("$basetexture", rtRead)
end

-- L'ENCRE DOIT ECRIRE SA TRANSPARENCE. La RT part transparente (alpha 0) et
-- se pose sur la feuille par un materiau $translucent. Sans
-- OverrideAlphaWriteEnable, le dessin 2D (lignes, texte) ecrit la couleur
-- mais laisse l'alpha a 0 : l'encre est bien la, mais invisible, et la feuille
-- reste blanche quoi qu'on ecrive (signale le 07/10/2026).
local function RTClear(rt)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0, true, true)
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
end

-- cuit des segments dans la RT, EN AJOUT (pas d'effacement)
--   iter(fn) : appelle fn(x1, y1, x2, y2, col, w) pour chaque segment à cuire
local function RTBake(rt, iter)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    cam.Start2D()
        iter(function(x1, y1, x2, y2, col, w)
            surface.SetDrawColor(col)
            local half = math.max(1, math.floor(w * 0.5))
            for o = -half, half do
                surface.DrawLine(x1, y1 + o, x2, y2 + o)
                surface.DrawLine(x1 + o, y1, x2 + o, y2)
            end
            Dot(x2, y2, w * 0.5, col)
        end)
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
end

-- cuit des TEXTES tapés dans la RT (repère 0..1023)
local function RTBakeTexts(rt, list, from, to)
    if to <= from then return end
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    cam.Start2D()
        for i = from + 1, to do
            local t = list[i]
            if t then
                local col = INKS[t.c or 1] or INKS[1]
                draw.SimpleText(t.txt or "", "ARK_RX_Ink" .. math.Clamp(t.s or 2, 1, 3),
                    t.x, t.y, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
end

local function DrawRT(mat, fx, fy, fw, fh)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(fx, fy, fw, fh)
end

-- ----------------------------------------------------------------------------
-- Feuille : géométrie + décor imprimé
-- ----------------------------------------------------------------------------

local function SheetRect(w, h)
    local sw = math.min(w * 0.52, S(760))
    local sh = math.min(h * 0.80, S(900))
    return (w - sw) * 0.5, (h - sh) * 0.5 - S(20), sw, sh
end

local function FieldRect(x, y, sw, sh)
    return x + S(38), y + S(150), sw - S(76), sh - S(150) - S(150)
end

local function DrawSheet(x, y, sw, sh, head, clock)
    surface.SetDrawColor(C(COL_BLACK, 150))
    surface.DrawRect(x + S(9), y + S(12), sw, sh)
    surface.SetDrawColor(C(COL_PAPER, 255))
    surface.DrawRect(x, y, sw, sh)
    surface.SetMaterial(MAT_GRAD_D)
    surface.SetDrawColor(C(COL_BLACK, 22))
    surface.DrawTexturedRect(x, y, sw, S(80))
    surface.SetMaterial(MAT_GRAD_U)
    surface.SetDrawColor(C(COL_BLACK, 30))
    surface.DrawTexturedRect(x, y + sh - S(120), sw, S(120))

    surface.SetDrawColor(C(COL_RED, 255))
    surface.DrawRect(x, y, sw, S(6))
    local cx2, cy2 = x + S(46), y + S(58)
    surface.SetDrawColor(C(COL_RED, 235))
    surface.DrawRect(cx2 - S(4), cy2 - S(16), S(8), S(32))
    surface.DrawRect(cx2 - S(16), cy2 - S(4), S(32), S(8))

    local hosp = head.hosp
    hosp = (hosp and hosp ~= "") and ("HOPITAL DE " .. string.upper(hosp)) or "HOPITAL CENTRAL"
    draw.SimpleText(hosp, "ARK_RX_Head", x + S(80), y + S(38), C(COL_INK, 255))
    draw.SimpleText("ORDONNANCE MEDICALE", "ARK_RX_Sub", x + S(82), y + S(74), C(COL_RED, 235))
    draw.SimpleText(head.date or "", "ARK_RX_Small", x + sw - S(28), y + S(40),
        C(COL_INK_DIM, 255), TEXT_ALIGN_RIGHT)

    surface.SetDrawColor(C(COL_INK, 60))
    surface.DrawRect(x + S(28), y + S(106), sw - S(56), 1)
    draw.SimpleText("PATIENT : " .. string.upper(head.patient or "?"),
        "ARK_RX_Sub", x + S(30), y + S(118), C(COL_INK, 255))
    draw.SimpleText("PRATICIEN : " .. string.upper(head.medic or "?"),
        "ARK_RX_Small", x + sw - S(30), y + S(124), C(COL_INK_DIM, 255), TEXT_ALIGN_RIGHT)

    local fx, fy, fw, fh = FieldRect(x, y, sw, sh)
    surface.SetDrawColor(C(COL_INK, 16))
    for ly = fy + S(34), fy + fh, S(34) do
        surface.DrawRect(fx, ly, fw, 1)
    end

    local sy = y + sh - S(130)
    surface.SetDrawColor(C(COL_INK, 50))
    surface.DrawRect(x + sw - S(300), sy, S(260), 1)
    draw.SimpleText("Signature et cachet du praticien", "ARK_RX_Small",
        x + sw - S(40), sy + S(8), C(COL_INK_DIM, 200), TEXT_ALIGN_RIGHT)

    local stx, sty = x + S(96), y + sh - S(78)
    local pulse = 200 + 30 * math.sin((clock or 0) * 2)
    surface.DrawCircle(stx, sty, S(40), C(COL_RED, pulse))
    surface.DrawCircle(stx, sty, S(36), C(COL_RED, pulse))
    draw.SimpleText("ARKAIA", "ARK_RX_Small", stx, sty - S(10),
        C(COL_RED, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("MEDICAL", "ARK_RX_Small", stx, sty + S(10),
        C(COL_RED, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    return fx, fy, fw, fh
end

-- ----------------------------------------------------------------------------
-- BLOC-ORDONNANCE : le soignant écrit
-- ----------------------------------------------------------------------------

function ARK_MEDICAL_RX.Close()
    if IsValid(ARK_MEDICAL_RX.Pad) then ARK_MEDICAL_RX.Pad:Remove() end
end

-- restore : le dossier est MASQUÉ pendant la rédaction (le détruire couperait
-- la canalisation du praticien) — on le rend visible à la fermeture
function ARK_MEDICAL_RX.OpenPad(patient, patientName, hosp, medicName, restore)
    PretEdit()
    ARK_MEDICAL_RX.Close()
    if not IsValid(patient) then
        if IsValid(restore) then restore:SetVisible(true) end
        return
    end

    local p = vgui.Create("EditablePanel")
    ARK_MEDICAL_RX.Pad = p
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false) -- le praticien continue de parler
    p:SetCursor("blank")

    p.Patient = patient
    -- l'hôpital est celui du PATIENT (c'est lui qui est pris en charge et
    -- c'est cette faction que le serveur archive)
    p.Head = { patient = patientName, medic = medicName,
        hosp = patient:GetNWString("CharacterFaction", hosp or ""),
        date = os.date("%d/%m/%Y  %H:%M") }
    p.Strokes = {}
    p.Texts = {}       -- encre TAPÉE : { x, y, s (taille 1..3), c (encre), txt }
    p.TextsBaked = 0
    p.History = {}     -- ordre des ajouts, pour que ANNULER retire le dernier
    p.Points = 0
    p.Ink = 1
    p.Width = 2
    p.Eraser = false
    p.TextMode = false
    p.Clock = 0
    p.LastReal = RealTime()
    p.Cur = nil
    p.Sent = false
    p.Restore = restore
    p.Baked = 0        -- tracés déjà cuits dans la RT
    p.LiveBaked = 0    -- points du tracé en cours déjà cuits
    p.Joints = {}      -- cases du sac jointes : { slot, nom, icone }
    RTClear(rtEdit)

    ARK_MEDICAL_RX.PadOpen = true

    function p:OnRemove()
        ARK_MEDICAL_RX.PadOpen = nil
        if ARK_MEDICAL_RX.Pad == self then ARK_MEDICAL_RX.Pad = nil end
        if IsValid(self.Restore) then
            self.Restore:SetVisible(true)
            self.Restore:MakePopup()
            self.Restore:SetKeyboardInputEnabled(false)
        end
    end

    function p:Full()
        return self.Points >= MAX_POINTS or #self.Strokes >= MAX_STROKES
    end

    function p:ToSheet(mx, my)
        local x, y, sw, sh = SheetRect(self:GetWide(), self:GetTall())
        local fx, fy, fw, fh = FieldRect(x, y, sw, sh)
        if mx < fx or mx > fx + fw or my < fy or my > fy + fh then return nil end
        return math.Clamp(math.Round((mx - fx) / fw * 1023), 0, 1023),
               math.Clamp(math.Round((my - fy) / fh * 1023), 0, 1023)
    end

    -- fige le tracé en cours (fin de trait, sortie de zone, feuille pleine)
    function p:CommitStroke()
        if not self.Cur then return end
        if #self.Cur.p >= 2 then
            self.Strokes[#self.Strokes + 1] = self.Cur
            self.History[#self.History + 1] = "s"
            self.Baked = #self.Strokes -- déjà cuit au fil de l'eau
        end
        self.Cur = nil
        self.LiveBaked = 0
    end

    -- Saisie d'un texte DIRECTEMENT sur la feuille (police Chinese Rocks,
    -- taille = le sélecteur d'épaisseur, couleur = l'encre courante).
    --
    -- Volontairement PAS de Derma_StringRequest : ce popup est réécrit par
    -- ark_core, s'ouvre par-dessus le bloc et lui prend souris et clavier —
    -- la saisie ne revenait jamais. Ici le champ vit SUR la feuille, à
    -- l'endroit cliqué, et le bloc ne reprend le clavier que le temps de
    -- l'écriture.
    function p:CloseEntry(commit)
        local e = self.Entry
        if not IsValid(e) then return end
        local txt = string.Trim(e:GetValue() or "")
        self.Entry = nil
        e:Remove()
        self:SetKeyboardInputEnabled(false)

        if not commit or txt == "" then return end
        if #self.Texts >= 40 then
            self.Warn = self.Clock
            self.WarnMsg = "Trop de lignes sur cette ordonnance."
            return
        end
        self.Texts[#self.Texts + 1] = {
            x = self.EntryX, y = self.EntryY,
            s = self.EntrySize, c = self.EntryInk,
            txt = string.sub(txt, 1, 120),
        }
        self.History[#self.History + 1] = "t"
        Snd("buttons/lightswitch2.wav", 130, 0.3)
    end

    function p:AskText(sx, sy, mx, my)
        self:CloseEntry(true) -- une ligne à la fois

        self.EntryX, self.EntryY = sx, sy
        self.EntrySize, self.EntryInk = self.Width, self.Ink

        -- Le clavier D'ABORD, le champ ENSUITE. Un enfant ne peut pas prendre le
        -- focus tant que son parent n'accepte pas le clavier : cree dans l'autre
        -- ordre, le champ naissait sans focus et la premiere touche partait au
        -- jeu au lieu d'aller dans la case.
        self:SetKeyboardInputEnabled(true)

        local e = vgui.Create("DTextEntry", self)
        self.Entry = e
        e:SetSize(S(420), S(40))
        e:SetPos(math.min(mx, self:GetWide() - S(440)), my - S(20))
        e:SetFont("ARK_RX_Sub")
        e:SetPlaceholderText("Texte a inscrire — ENTREE pour poser")
        local ink = INKS[self.EntryInk] or INKS[1]
        e.Paint = function(self2, w2, h2)
            draw.RoundedBox(S(4), 0, 0, w2, h2, C(COL_PAPER, 250))
            surface.SetDrawColor(C(ink, 255))
            surface.DrawOutlinedRect(0, 0, w2, h2, S(2))
            self2:DrawTextEntryText(ink, C2(ink, 90), ink)
        end

        e:RequestFocus()
        -- Filet : VGUI redistribue parfois le focus dans l'image qui suit la
        -- creation. On redemande une fois de plus au tour suivant, sinon le
        -- champ reste la sans jamais recevoir une seule lettre.
        timer.Simple(0, function()
            if IsValid(e) and IsValid(self) and self.Entry == e then e:RequestFocus() end
        end)

        e.OnEnter = function() if IsValid(self) then self:CloseEntry(true) end end

        -- ATTENTION : ne PAS refermer sur la premiere perte de focus. C'est
        -- exactement ce qui empechait d'ecrire — le champ naissait, VGUI lui
        -- reprenait le focus le temps d'une image, OnLoseFocus validait une
        -- chaine vide et le supprimait. Le praticien voyait sa case clignoter
        -- puis disparaitre sans avoir rien pu taper.
        --
        -- On n'accepte donc la fermeture par perte de focus qu'APRES que le
        -- champ l'ait reellement eu.
        e.OnGetFocus = function() e.ArkPret = true end
        e.OnLoseFocus = function()
            if not e.ArkPret then return end
            if IsValid(self) then self:CloseEntry(true) end
        end
    end

    -- gomme / annulation : la RT ne sait pas retirer, on la recuit
    function p:RebakeAll()
        RTClear(rtEdit)
        local strokes = self.Strokes
        RTBake(rtEdit, function(seg)
            for _, st in ipairs(strokes) do
                local col = INKS[st.c or 1] or INKS[1]
                local n = #st.p * 0.5
                local px, py
                for i = 1, n do
                    local sx, sy = st.p[i * 2 - 1], st.p[i * 2]
                    if px then seg(px, py, sx, sy, col, st.w or 3) end
                    px, py = sx, sy
                end
            end
        end)
        RTBakeTexts(rtEdit, self.Texts, 0, #self.Texts)
        self.Baked = #self.Strokes
        self.TextsBaked = #self.Texts
        self.LiveBaked = 0
    end

    function p:EraseAt(mx, my)
        local sx, sy = self:ToSheet(mx, my)
        if not sx then return end
        local removed = false
        for i = #self.Strokes, 1, -1 do
            local st = self.Strokes[i]
            for k = 1, #st.p * 0.5 do
                if math.Distance(sx, sy, st.p[k * 2 - 1], st.p[k * 2]) <= 26 then
                    self.Points = self.Points - #st.p * 0.5
                    table.remove(self.Strokes, i)
                    removed = true
                    break
                end
            end
        end
        -- la gomme efface aussi une ligne tapée (bloc généreux autour du texte)
        for i = #self.Texts, 1, -1 do
            local t = self.Texts[i]
            if math.abs(sy - t.y) <= 34 and sx >= t.x - 20 and sx <= t.x + 40 + #t.txt * 18 then
                table.remove(self.Texts, i)
                removed = true
            end
        end
        if removed then
            Snd("buttons/lightswitch2.wav", 90, 0.25)
            self:RebakeAll()
        end
    end

    function p:Think()
        local now = RealTime()
        self.Clock = self.Clock + math.min(now - self.LastReal, 0.1)
        self.LastReal = now

        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            self:Remove()
            return
        end
        -- pendant une saisie de texte, le clavier appartient au champ :
        -- ni F10 ni les raccourcis ne doivent y toucher
        if IsValid(self.Entry) then
            self.F10Was = input.IsKeyDown(KEY_F10)
            return
        end

        -- F10 sur FRONT montant, et verrou partagé : le dossier restauré
        -- derrière ne doit pas se fermer sur le même appui
        local f10 = input.IsKeyDown(KEY_F10)
        if f10 and not self.F10Was and F10Free() then
            F10Consumed()
            self:Remove()
            return
        end
        self.F10Was = f10
        if not IsValid(self.Patient) then self:Remove() return end

        if self.Cur and input.IsMouseDown(MOUSE_LEFT) then
            local mx, my = self:CursorPos()
            local sx, sy = self:ToSheet(mx, my)
            if not sx then
                -- curseur sorti de la feuille : on coupe le trait, sinon il
                -- se referme en corde droite au retour
                self:CommitStroke()
            else
                local n = #self.Cur.p
                local lx, ly = self.Cur.p[n - 1], self.Cur.p[n]
                if not lx or math.Distance(sx, sy, lx, ly) > 6 then
                    if self.Points >= MAX_POINTS then
                        self:CommitStroke() -- feuille pleine : on GARDE l'écrit
                    else
                        self.Cur.p[n + 1] = sx
                        self.Cur.p[n + 2] = sy
                        self.Points = self.Points + 1
                    end
                end
            end
        elseif self.Cur and not input.IsMouseDown(MOUSE_LEFT) then
            self:CommitStroke()
        end

        if self.Eraser and input.IsMouseDown(MOUSE_LEFT) then
            local mx, my = self:CursorPos()
            self:EraseAt(mx, my)
        end
    end

    function p:ToolRects()
        local x, y = SheetRect(self:GetWide(), self:GetTall())
        return x - S(96), y + S(40), S(72), S(56)
    end

    function p:HitTool(mx, my)
        local bx, by, bw, bh = self:ToolRects()
        for i = 1, 9 do
            local ty = by + (i - 1) * (bh + S(10))
            if mx >= bx and mx <= bx + bw and my >= ty and my <= ty + bh then return i end
        end
    end

    function p:BottomRects()
        local x, y, sw, sh = SheetRect(self:GetWide(), self:GetTall())
        local bw, bh = S(230), S(52)
        return x + sw - bw, y + sh + S(16), bw, bh,
               x, y + sh + S(16), S(160), bh
    end

    -- ------------------------------------------------------------------
    -- La sacoche : ce que le praticien a sur lui, et ce qu'il joint
    --
    --  Colonne à droite de la feuille. Un clic sur une ligne joint une boîte,
    --  un clic sur une boîte jointe la retire. Rien ne quitte le sac avant la
    --  signature — tant que la feuille n'est pas remise, c'est réversible.
    -- ------------------------------------------------------------------

    --- Les médicaments du sac, une entrée par CASE (c'est la case qui part au
    --- serveur), triés par nom pour que la colonne ne saute pas d'un dessin à
    --- l'autre.
    ---
    --- Le résultat est GARDÉ : cette liste se lit à chaque image, et refaire
    --- une table plus un tri soixante fois par seconde est exactement ce que
    --- OPTIMISATION.md interdit dans un chemin de rendu. Le sac client est
    --- remplacé en bloc à chaque synchro (ClientData.bag = table neuve) : il
    --- suffit donc de comparer la table elle-même pour savoir si elle a bougé.
    function p:Sacoche()
        local bag = ArkInventory and ArkInventory.ClientData
            and ArkInventory.ClientData.bag
        if bag == self.SacBag and self.SacCache then return self.SacCache end

        local out = {}
        local par = ARK_MEDICAL and ARK_MEDICAL.Pharmacie
            and ARK_MEDICAL.Pharmacie.Par

        if bag and par then
            for slot, entry in pairs(bag) do
                local m = entry and entry.item and par[entry.item]
                -- le bocal d'yeux ne se joint pas a une ordonnance : il se greffe
                if m and not m.greffe then
                    out[#out + 1] = { slot = slot, m = m, qty = entry.qty or 1 }
                end
            end
            table.sort(out, function(a, b) return a.m.nom < b.m.nom end)
        end

        self.SacBag, self.SacCache = bag, out
        return out
    end

    --- Combien de boîtes de CETTE case sont déjà jointes.
    function p:DejaJoint(slot)
        local n = 0
        for _, j in ipairs(self.Joints) do
            if j.slot == slot then n = n + 1 end
        end
        return n
    end

    --- La colonne se cale à droite de la feuille, mais elle RÉTRÉCIT plutôt que
    --- de sortir de l'écran : sur un 5:4, la feuille et la jauge d'encre ne
    --- laissent pas les 280 pixels d'un 16:9.
    function p:SacocheRect()
        local x, y, sw, sh = SheetRect(self:GetWide(), self:GetTall())
        local bx = x + sw + S(46)
        local bw = math.min(S(280), self:GetWide() - bx - S(12))
        return bx, y + S(40), bw, sh - S(80)
    end

    --- Rectangle de la i-ème ligne de la sacoche.
    function p:LigneSacoche(i)
        local bx, by, bw = self:SacocheRect()
        return bx, by + S(40) + (i - 1) * S(56), bw, S(50)
    end

    function p:ClicSacoche(mx, my)
        local _, cy, _, ch = self:SacocheRect()
        local bas = cy + ch

        for i, e in ipairs(self:Sacoche()) do
            local lx, ly, lw, lh = self:LigneSacoche(i)
            if ly + lh > bas then break end   -- même coupe qu'au dessin
            if mx >= lx and mx <= lx + lw and my >= ly and my <= ly + lh then
                local deja = self:DejaJoint(e.slot)
                -- Un clic AJOUTE tant qu'il reste de la place ; quand il n'y en
                -- a plus, il RETIRE ce que cette case avait joint. C'est la
                -- seule facon de defaire une pile de dix quand le plafond est a
                -- huit : sans ca, les huit boites restaient collees a la feuille.
                if deja < e.qty and #self.Joints < 8 then
                    self.Joints[#self.Joints + 1] = { slot = e.slot, nom = e.m.nom }
                    Snd("ui/buttonclickrelease.wav", 130, 0.4)
                elseif deja > 0 then
                    for k = #self.Joints, 1, -1 do
                        if self.Joints[k].slot == e.slot then table.remove(self.Joints, k) end
                    end
                    Snd("ui/buttonclickrelease.wav", 90, 0.35)
                else
                    self.Warn = self.Clock
                    self.WarnMsg = "Huit boites au maximum sur une ordonnance."
                    Snd("common/wpn_denyselect.wav", 100, 0.4)
                end
                return true
            end
        end
        return false
    end

    function p:Deliver()
        if self.Sent then return end
        self:CommitStroke()
        -- une feuille vide passe si elle emballe des boites : tendre une
        -- plaquette sans commentaire reste un geste valable
        if #self.Strokes == 0 and #self.Texts == 0 and #self.Joints == 0 then
            Snd("common/wpn_denyselect.wav", 100, 0.5)
            self.Warn = self.Clock
            self.WarnMsg = nil   -- sinon l'avertissement precedent est reaffiche
            return
        end
        local blob = util.Compress(util.TableToJSON({
            s = self.Strokes, t = self.Texts }) or "{}")
        if not blob or #blob > 32768 then
            Snd("common/wpn_denyselect.wav", 90, 0.6)
            self.Warn = self.Clock
            self.WarnMsg = "Ordonnance trop chargee : effacez une partie."
            return
        end
        -- envoi OPTIMISTE interdit : on attend l'accusé du serveur, sinon un
        -- refus (trop loin, plus staff) détruirait une ordonnance écrite à la
        -- main sans aucun recours
        self.Sent = true
        self.SentAt = self.Clock
        Snd("buttons/button14.wav", 110, 0.6)
        net.Start("ARK_MED_Rx_Deliver")
        net.WriteEntity(self.Patient)
        net.WriteUInt(#blob, 17)
        net.WriteData(blob, #blob)
        net.WriteUInt(#self.Joints, 4)
        for _, j in ipairs(self.Joints) do net.WriteUInt(j.slot, 16) end
        net.SendToServer()
    end

    -- accusé serveur : succès -> la feuille part ; échec -> elle reste
    function p:OnAck(ok, msg)
        if ok then
            self:Remove()
        else
            self.Sent = false
            self.Warn = self.Clock
            self.WarnMsg = msg
            Snd("common/wpn_denyselect.wav", 95, 0.6)
        end
    end

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT then return end
        local mx, my = self:CursorPos()

        local t = self:HitTool(mx, my)
        if t then
            if t <= 3 then
                self.Ink = t
            elseif t <= 6 then
                self.Width = t - 3
            elseif t == 7 then
                self.Eraser = not self.Eraser
                if self.Eraser then self.TextMode = false end
            elseif t == 8 then
                self.TextMode = not self.TextMode
                if self.TextMode then self.Eraser = false end
            else
                -- ANNULER retire le dernier ajout, tracé OU texte
                local last = table.remove(self.History)
                if last == "t" then
                    table.remove(self.Texts)
                    self:RebakeAll()
                elseif last == "s" then
                    local st = table.remove(self.Strokes)
                    if st then
                        self.Points = self.Points - #st.p * 0.5
                        self:RebakeAll()
                    end
                end
            end
            Snd("ui/buttonclickrelease.wav", 120, 0.35)
            return
        end

        -- la sacoche est HORS de la feuille : elle se teste avant l'encre
        if self:ClicSacoche(mx, my) then return end

        local dx, dy, dw, dh, ax, ay, aw, ah = self:BottomRects()
        if mx >= dx and mx <= dx + dw and my >= dy and my <= dy + dh then
            self:Deliver()
            return
        end
        if mx >= ax and mx <= ax + aw and my >= ay and my <= ay + ah then
            self:Remove()
            return
        end

        if self.Eraser then
            self:EraseAt(mx, my)
            return
        end

        local sx, sy = self:ToSheet(mx, my)
        if not sx then return end

        if self.TextMode then
            self:AskText(sx, sy, mx, my)
            return
        end

        if not self:Full() then
            self.Cur = { p = { sx, sy }, w = WIDTHS[self.Width], c = self.Ink }
            self.Points = self.Points + 1
            self.LiveBaked = 0
            Snd("buttons/lightswitch2.wav", 150, 0.15)
        end
    end

    -- cuisson incrémentale : uniquement les segments apparus depuis la frame
    -- précédente (tracés finis + trait en cours)
    function p:BakeNew()
        local strokes, cur = self.Strokes, self.Cur
        local from = self.Baked
        local liveFrom = self.LiveBaked
        if from >= #strokes and (not cur or liveFrom >= #cur.p * 0.5) then return end

        RTBake(rtEdit, function(seg)
            for i = from + 1, #strokes do
                local st = strokes[i]
                local col = INKS[st.c or 1] or INKS[1]
                local px, py
                for k = 1, #st.p * 0.5 do
                    local sx, sy = st.p[k * 2 - 1], st.p[k * 2]
                    if px then seg(px, py, sx, sy, col, st.w or 3) end
                    px, py = sx, sy
                end
            end
            if cur then
                local col = INKS[cur.c or 1] or INKS[1]
                local n = #cur.p * 0.5
                for k = math.max(2, liveFrom + 1), n do
                    seg(cur.p[(k - 1) * 2 - 1], cur.p[(k - 1) * 2],
                        cur.p[k * 2 - 1], cur.p[k * 2], col, cur.w or 3)
                end
            end
        end)
        self.Baked = #strokes
        self.LiveBaked = cur and (#cur.p * 0.5) or 0
    end

    -- textes ajoutés depuis la dernière frame (même logique d'ajout)
    function p:BakeNewTexts()
        if self.TextsBaked >= #self.Texts then return end
        RTBakeTexts(rtEdit, self.Texts, self.TextsBaked, #self.Texts)
        self.TextsBaked = #self.Texts
    end

    function p:Paint(w, h)
        local clock = self.Clock

        surface.SetMaterial(MAT_BLUR)
        surface.SetDrawColor(COL_WHITE)
        MAT_BLUR:SetFloat("$blur", 4)
        MAT_BLUR:Recompute()
        render.UpdateScreenEffectTexture()
        local bx2, by2 = self:LocalToScreen(0, 0)
        surface.DrawTexturedRect(-bx2, -by2, ScrW(), ScrH())
        surface.SetDrawColor(C(COL_BLACK, 190))
        surface.DrawRect(0, 0, w, h)

        local x, y, sw, sh = SheetRect(w, h)
        local fx, fy, fw, fh = DrawSheet(x, y, sw, sh, self.Head, clock)

        self:BakeNew()
        self:BakeNewTexts()
        DrawRT(matEdit, fx, fy, fw, fh)

        -- barre d'outils
        local bx, by, bw, bh = self:ToolRects()
        local mx, my = self:CursorPos()
        for i = 1, 9 do
            local ty = by + (i - 1) * (bh + S(10))
            local hov = mx >= bx and mx <= bx + bw and my >= ty and my <= ty + bh
            local on = (i <= 3 and self.Ink == i)
                or (i > 3 and i <= 6 and self.Width == i - 3)
                or (i == 7 and self.Eraser)
                or (i == 8 and self.TextMode)
            draw.RoundedBox(S(6), bx, ty, bw, bh,
                C(on and COL_PAPER or COL_BLACK, on and 255 or (hov and 190 or 150)))
            if i <= 3 then
                Dot(bx + bw * 0.5, ty + bh * 0.5, S(13), C(INKS[i], 255))
            elseif i <= 6 then
                surface.SetDrawColor(C(on and COL_INK or COL_PAPER, 255))
                local ww = S(WIDTHS[i - 3])
                surface.DrawRect(bx + S(14), ty + bh * 0.5 - ww * 0.5, bw - S(28), ww)
            elseif i == 7 then
                draw.SimpleText("GOMME", "ARK_RX_Small", bx + bw * 0.5, ty + bh * 0.5,
                    C(on and COL_INK or COL_PAPER, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            elseif i == 8 then
                draw.SimpleText("TEXTE", "ARK_RX_Btn", bx + bw * 0.5, ty + bh * 0.5,
                    C(on and COL_INK or COL_PAPER, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("ANNULER", "ARK_RX_Small", bx + bw * 0.5, ty + bh * 0.5,
                    C(COL_PAPER, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- ------------------------------------------------------------------
        -- La sacoche du praticien
        -- ------------------------------------------------------------------
        do
            local bx, by, _, bh = self:SacocheRect()
            local liste = self:Sacoche()

            draw.SimpleText("MEDICAMENTS SUR VOUS", "ARK_RX_Small", bx, by,
                C(COL_PAPER, 200))
            draw.SimpleText(#self.Joints > 0
                    and (#self.Joints .. " boite(s) jointe(s) — inscrites en bas de feuille")
                    or "Cliquez pour joindre une boite a l'ordonnance",
                "ARK_RX_Small", bx, by + S(16),
                C(#self.Joints > 0 and COL_GREEN or COL_PAPER, 150))

            if #liste == 0 then
                draw.SimpleText("Votre sac est vide.", "ARK_RX_Small",
                    bx, by + S(52), C(COL_PAPER, 110))
            end

            for i, e in ipairs(liste) do
                local lx, ly, lw, lh = self:LigneSacoche(i)
                if ly + lh > by + bh then break end

                local deja = self:DejaJoint(e.slot)
                local hov = mx >= lx and mx <= lx + lw and my >= ly and my <= ly + lh
                draw.RoundedBox(S(6), lx, ly, lw, lh,
                    C(deja > 0 and COL_GREEN or COL_BLACK, deja > 0 and 220 or (hov and 200 or 150)))

                draw.SimpleText(e.m.nom, "ARK_RX_Small", lx + S(12), ly + S(8),
                    C(deja > 0 and COL_INK or COL_PAPER, 245))
                draw.SimpleText(deja > 0 and (deja .. " / " .. e.qty .. " jointe(s)")
                        or ("x" .. e.qty .. " sur vous"),
                    "ARK_RX_Small", lx + S(12), ly + S(28),
                    C(deja > 0 and COL_INK or COL_PAPER, 160))
            end
        end

        -- jauge d'encre
        local frac = math.Clamp(self.Points / MAX_POINTS, 0, 1)
        local gx, gy2 = x + sw + S(24), y + S(40)
        surface.SetDrawColor(C(COL_BLACK, 150))
        surface.DrawRect(gx, gy2, S(10), S(260))
        surface.SetDrawColor(C(frac > 0.9 and COL_RED or COL_GREEN, 235))
        surface.DrawRect(gx, gy2 + S(260) * (1 - frac), S(10), S(260) * frac)
        draw.SimpleText("ENCRE", "ARK_RX_Small", gx + S(5), gy2 + S(272),
            C(COL_PAPER, 160), TEXT_ALIGN_CENTER)

        -- boutons bas
        local dx, dy, dw, dh, ax, ay, aw, ah = self:BottomRects()
        local hovD = mx >= dx and mx <= dx + dw and my >= dy and my <= dy + dh
        draw.RoundedBox(S(6), dx, dy, dw, dh,
            C(self.Sent and COL_GREY or (hovD and COL_GREEN or COL_INK), 245))
        draw.SimpleText(self.Sent and "REMISE EN COURS..." or "SIGNER ET DELIVRER",
            "ARK_RX_Btn", dx + dw * 0.5, dy + dh * 0.5,
            C(COL_PAPER, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local hovA = mx >= ax and mx <= ax + aw and my >= ay and my <= ay + ah
        draw.RoundedBox(S(6), ax, ay, aw, ah, C(hovA and COL_RED or COL_BLACK, 200))
        draw.SimpleText("ANNULER  (F10)", "ARK_RX_Btn", ax + aw * 0.5, ay + ah * 0.5,
            C(COL_PAPER, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- avertissement AU-DESSUS de la feuille (sous les boutons il tombait
        -- hors de l'écran)
        if self.Warn and clock - self.Warn < 3 then
            draw.SimpleText(self.WarnMsg or "La feuille est vide : ecrivez a la souris.",
                "ARK_RX_Sub", w * 0.5, y - S(30), C(COL_RED, 255), TEXT_ALIGN_CENTER)
        end

        -- curseur : plume ou gomme
        if self.Eraser then
            surface.SetDrawColor(C(COL_WHITE, 200))
            surface.DrawOutlinedRect(mx - S(13), my - S(13), S(26), S(26), 2)
        else
            Dot(mx, my, S(4), C(INKS[self.Ink], 255))
            surface.SetDrawColor(C(COL_WHITE, 120))
            surface.DrawLine(mx, my, mx + S(14), my - S(20))
        end
    end
end

-- ----------------------------------------------------------------------------
-- LECTURE : l'encre se ré-écrit sous les yeux du lecteur
-- ----------------------------------------------------------------------------

function ARK_MEDICAL_RX.OpenView(head, strokes, texts)
    PretRead()
    if IsValid(ARK_MEDICAL_RX.View) then ARK_MEDICAL_RX.View:Remove() end

    local p = vgui.Create("EditablePanel")
    ARK_MEDICAL_RX.View = p
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)

    p.Head = head
    p.Strokes = strokes
    p.Texts = texts or {}
    p.TextsShown = 0
    p.Clock = 0
    p.LastReal = RealTime()
    p.Idx = 0        -- points déjà révélés (et cuits)
    p.Total = 0
    for _, st in ipairs(strokes) do p.Total = p.Total + #st.p * 0.5 end
    RTClear(rtRead)

    function p:OnRemove()
        if ARK_MEDICAL_RX.View == self then ARK_MEDICAL_RX.View = nil end
    end

    function p:Think()
        local now = RealTime()
        self.Clock = self.Clock + math.min(now - self.LastReal, 0.1)
        self.LastReal = now
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            self:Remove()
            return
        end
        local f10 = input.IsKeyDown(KEY_F10)
        if f10 and not self.F10Was and F10Free() then
            F10Consumed()
            self:Remove()
            return
        end
        self.F10Was = f10
    end

    function p:OnMousePressed()
        if self.Idx < self.Total or self.TextsShown < #self.Texts then
            self.Clock = 99 -- tout révéler
        else
            self:Remove()
        end
    end

    Snd("physics/cardboard/cardboard_box_impact_soft3.wav", 100, 0.5)

    -- cuisson incrémentale du révélé
    function p:BakeUpTo(target)
        if target <= self.Idx then return end
        local strokes = self.Strokes
        local from, to = self.Idx, target
        RTBake(rtRead, function(seg)
            local idx = 0
            for _, st in ipairs(strokes) do
                local col = INKS[st.c or 1] or INKS[1]
                local n = #st.p * 0.5
                local px, py
                for k = 1, n do
                    idx = idx + 1
                    local sx, sy = st.p[k * 2 - 1], st.p[k * 2]
                    if idx > from and idx <= to and px then
                        seg(px, py, sx, sy, col, st.w or 3)
                    end
                    px, py = sx, sy
                    if idx >= to then return end
                end
            end
        end)
        self.Idx = target
    end

    function p:Paint(w, h)
        surface.SetMaterial(MAT_BLUR)
        surface.SetDrawColor(COL_WHITE)
        MAT_BLUR:SetFloat("$blur", 4)
        MAT_BLUR:Recompute()
        render.UpdateScreenEffectTexture()
        local bx2, by2 = self:LocalToScreen(0, 0)
        surface.DrawTexturedRect(-bx2, -by2, ScrW(), ScrH())
        surface.SetDrawColor(C(COL_BLACK, 190))
        surface.DrawRect(0, 0, w, h)

        local x, y, sw, sh = SheetRect(w, h)
        local fx, fy, fw, fh = DrawSheet(x, y, sw, sh, self.Head, self.Clock)

        local reveal = easeOutCubic(math.Clamp(self.Clock / 3, 0, 1))
        self:BakeUpTo(math.floor(self.Total * reveal))

        -- les lignes TAPÉES s'inscrivent après l'encre manuscrite, une par une
        if self.Idx >= self.Total and self.TextsShown < #self.Texts then
            local want = math.min(#self.Texts,
                math.floor((self.Clock - 3) / 0.25) + 1)
            if self.Clock > 50 then want = #self.Texts end -- clic : tout d'un coup
            if want > self.TextsShown then
                RTBakeTexts(rtRead, self.Texts, self.TextsShown, want)
                self.TextsShown = want
            end
        end

        DrawRT(matRead, fx, fy, fw, fh)

        local pending = self.Idx < self.Total or self.TextsShown < #self.Texts
        draw.SimpleText(pending and "..." or "Clic ou F10 pour refermer",
            "ARK_RX_Small", w * 0.5, y + sh + S(20), C(COL_PAPER, 150), TEXT_ALIGN_CENTER)
    end
end

-- ----------------------------------------------------------------------------
-- Liste des ordonnances archivées
-- ----------------------------------------------------------------------------

function ARK_MEDICAL_RX.OpenList(data, target)
    if IsValid(ARK_MEDICAL_RX.List) then ARK_MEDICAL_RX.List:Remove() end
    local rx = data.rx or {}

    -- taille bornée à l'écran : sur un petit écran le cadre sortait du viewport
    local pw = math.min(S(560), ScrW() * 0.5)
    local ph = math.min(S(520), ScrH() * 0.7)
    local p = vgui.Create("DFrame")
    ARK_MEDICAL_RX.List = p
    p:SetSize(pw, ph)
    p:Center()
    p:SetTitle("")
    p:MakePopup()
    p:SetKeyboardInputEnabled(false)
    -- la cible vient du MESSAGE, jamais d'un global qui a pu changer entre la
    -- demande et la réponse (bouton LIRE mort en silence sinon)
    p.Target = target
    p.Paint = function(_, w, h)
        draw.RoundedBox(S(8), 0, 0, w, h, C(COL_BLACK, 240))
        surface.SetDrawColor(C(COL_RED, 235))
        surface.DrawRect(0, 0, w, S(4))
        draw.SimpleText(data.who == "self" and "MES ORDONNANCES" or "ORDONNANCES DU PATIENT",
            "ARK_RX_Head", S(20), S(20), C(COL_PAPER, 255))
        if #rx == 0 then
            draw.SimpleText("Aucune ordonnance archivee.", "ARK_RX_Sub", w * 0.5, h * 0.5,
                C(COL_GREY, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local scroll = vgui.Create("DScrollPanel", p)
    scroll:SetPos(S(16), S(70))
    scroll:SetSize(pw - S(32), ph - S(90))

    for _, r in ipairs(rx) do
        local row = vgui.Create("DButton", scroll)
        -- hauteur calée sur les DEUX lignes de texte (date + praticien) :
        -- une hauteur fixe laissait la seconde ligne déborder du cadre
        row:SetTall(S(66))
        row:Dock(TOP)
        row:DockMargin(0, 0, S(6), S(8))
        row:SetText("")
        row.Paint = function(self2, w2, h2)
            draw.RoundedBox(S(4), 0, 0, w2, h2, C(self2:IsHovered() and COL_PAPER_D or COL_PAPER, 240))
            draw.SimpleText(os.date("%d/%m/%Y  %H:%M", r.ts or 0), "ARK_RX_Sub",
                S(14), S(12), C(COL_INK, 255))
            draw.SimpleText("Praticien : " .. (r.medic or "?"), "ARK_RX_Small",
                S(14), S(38), C(COL_INK_DIM, 255))
            draw.SimpleText("LIRE", "ARK_RX_Btn", w2 - S(18), h2 * 0.5,
                C(COL_RED, 235), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        row.DoClick = function()
            Snd("ui/buttonclickrelease.wav", 120, 0.4)
            net.Start("ARK_MED_Rx_Get")
            net.WriteUInt(r.id or 0, 32)
            net.WriteEntity(IsValid(p.Target) and p.Target or LocalPlayer())
            net.SendToServer()
        end
    end
end

-- ----------------------------------------------------------------------------
-- Réseau
-- ----------------------------------------------------------------------------

net.Receive("ARK_MED_Rx_Open", function()
    local head = util.JSONToTable(net.ReadString() or "") or {}
    local len = net.ReadUInt(17)
    if len <= 0 then return end
    local blob = net.ReadData(len)
    local json = util.Decompress(blob, 262144)
    local data = json and util.JSONToTable(json)
    if not data or (not data.s and not data.t) then return end
    head.date = os.date("%d/%m/%Y  %H:%M", head.ts or os.time())
    ARK_MEDICAL_RX.OpenView(head, data.s or {}, data.t or {})
end)

net.Receive("ARK_MED_Rx_List", function()
    local target = net.ReadEntity()
    local data = util.JSONToTable(net.ReadString() or "")
    if not data then return end
    ARK_MEDICAL_RX.OpenList(data, target)
end)

-- ouverture du bloc à vue (commande ark_medical_ordonnance) : le serveur a
-- déjà validé le statut de soignant et la cible visée
net.Receive("ARK_MED_Rx_Pad", function()
    local target = net.ReadEntity()
    local patientName = net.ReadString()
    local hosp = net.ReadString()
    local medicName = net.ReadString()
    if not IsValid(target) then return end
    ARK_MEDICAL_RX.OpenPad(target, patientName, hosp, medicName, nil)
end)

-- accusé de délivrance : le pad ne se ferme QUE sur un succès
net.Receive("ARK_MED_Rx_Ack", function()
    local ok = net.ReadBool()
    local msg = net.ReadString()
    local pad = ARK_MEDICAL_RX.Pad
    if IsValid(pad) and pad.OnAck then pad:OnAck(ok, msg) end
end)

