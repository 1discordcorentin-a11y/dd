-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_minigames.lua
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
--  ARK_MEDICAL — MINIJEUX MÉDICAUX (client)
--  Cinq gestes jouables, plus longs et plus techniques qu'un QTE de réflexe :
--  le geste compte, pas la vitesse.
--    cardio      massage cardiaque (rythme tenu)
--    perfusion   veine à suivre puis main immobile
--    scan        diagnostic au chakra (chaud / froid)
--    extraction  éclats à la pince sans toucher les nerfs
--    antidote    dosage à trouver par déduction
--
--  Le serveur les demande via ARK_MED_MG_Start (sv_medical_minigame) et reçoit
--  le verdict par ARK_MED_MG_Result. Pour brancher un acte : `minigame = "<id>"`
--  et `mg = { ... }` dans sh_medical_config.
--
--  Recette de rendu : horloge locale, easings, couleurs scratch (aucune
--  allocation par frame), pools, sons sur chaque événement. Voir UI_AVANCEE.md.
-- ============================================================================

if SERVER then return end

ARK_MED_MG = ARK_MED_MG or {}
ARK_MED_MG.Games = ARK_MED_MG.Games or {}

local function S(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local function CreateFonts()
    local defs = {
        { "ARK_MG_Title", "Chinese Rocks Rg",  40 },
        { "ARK_MG_Big",   "Chakra Petch",      52 },
        { "ARK_MG_Sub",   "Rajdhani SemiBold", 22 },
        { "ARK_MG_Small", "Rajdhani SemiBold", 17 },
        { "ARK_MG_Num",   "Chakra Petch",      26 },
        { "ARK_MG_Banner","Chinese Rocks Rg",  72 },
    }
    for _, d in ipairs(defs) do
        surface.CreateFont(d[1], { font = d[2], size = S(d[3]), weight = 600,
            antialias = true, extended = true })
    end
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_MG_Fonts", CreateFonts)

local COL_BG      = Color(6, 14, 20, 245)
local COL_PANEL   = Color(10, 24, 34, 240)
local COL_EDGE    = Color(34, 78, 86)
local COL_ACCENT  = Color(62, 205, 210)
local COL_GREEN   = Color(96, 214, 130)
local COL_AMBER   = Color(238, 178, 62)
local COL_RED     = Color(232, 84, 84)
local COL_FLESH   = Color(196, 138, 118)
local COL_BLOOD   = Color(150, 32, 32)
local COL_TEXT    = Color(228, 238, 240)
local COL_DIM     = Color(130, 156, 164)
local COL_BLACK   = Color(0, 0, 0)
local COL_WHITE   = Color(255, 255, 255)

local MAT_BLUR = Material("pp/blurscreen")
local MAT_GLOW = Material("sprites/light_glow02_add")

local sc_a, sc_b = Color(0, 0, 0, 0), Color(0, 0, 0, 0)
local function C(base, a)
    sc_a.r, sc_a.g, sc_a.b, sc_a.a = base.r, base.g, base.b, a or base.a
    return sc_a
end
local function C2(base, a)
    sc_b.r, sc_b.g, sc_b.b, sc_b.a = base.r, base.g, base.b, a or base.a
    return sc_b
end

local SEGS = 24
local UNIT, POLY = {}, {}
for i = 1, SEGS do
    local a = (i / SEGS) * math.pi * 2
    UNIT[i] = { math.cos(a), math.sin(a) }
    POLY[i] = { x = 0, y = 0 }
end
local function Disc(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, SEGS do
        POLY[i].x = cx + UNIT[i][1] * r
        POLY[i].y = cy + UNIT[i][2] * r
    end
    surface.DrawPoly(POLY)
end
local function Glow(cx, cy, size, col)
    surface.SetMaterial(MAT_GLOW)
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(cx - size, cy - size, size * 2, size * 2)
end
local function Ring(cx, cy, r, thick, col)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(255) render.SetStencilTestMask(255)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    Disc(cx, cy, math.max(0, r - thick), COL_WHITE)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    Disc(cx, cy, r, col)
    render.SetStencilEnable(false)
end
local function Bar(x, y, w, h, frac, col, bg)
    draw.RoundedBox(S(4), x, y, w, h, C(bg or COL_BLACK, 170))
    draw.RoundedBox(S(4), x, y, w * math.Clamp(frac, 0, 1), h, C2(col, 245))
end

local function Snd(path, pitch, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(path, 60, pitch or 100, vol or 0.5, CHAN_STATIC) end
end

local function easeOutCubic(t) local u = 1 - t return 1 - u * u * u end
local function easeOutBack(t)
    local c1, c3 = 1.70158, 2.70158
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

-- ----------------------------------------------------------------------------
-- Cadre commun : blur, entête, chrono, secousse, verdict, sorties
-- ----------------------------------------------------------------------------

function ARK_MED_MG.Register(id, def)
    def.id = id
    ARK_MED_MG.Games[id] = def
end

function ARK_MED_MG.Close()
    if IsValid(ARK_MED_MG.Panel) then ARK_MED_MG.Panel:Remove() end
end

-- cb(outcome, score) : "success" | "fail" | "aborted"
function ARK_MED_MG.Open(id, cfg, cb)
    local def = ARK_MED_MG.Games[id]
    if not def then
        chat.AddText(Color(232, 84, 84), "[ARK MED] Minijeu inconnu : " .. tostring(id))
        return
    end
    ARK_MED_MG.Close()

    local p = vgui.Create("EditablePanel")
    ARK_MED_MG.Panel = p
    p:SetSize(ScrW(), ScrH())
    p:SetPos(0, 0)
    p:MakePopup()
    p:SetKeyboardInputEnabled(false) -- le praticien peut parler pendant le geste
    p:SetCursor("blank")

    p.Def = def
    p.Cfg = cfg or {}
    p.Cb = cb
    p.Clock = 0
    p.LastReal = RealTime()
    p.Shake = 0
    p.Errors = 0
    p.MaxErr = p.Cfg.maxErr or def.maxErr or 3
    p.Limit = p.Cfg.limit or def.limit or 90
    p.Done = nil
    p.Msg, p.MsgClock = nil, -9
    p.F10Was = false
    -- ECHAP deja tenu a l'ouverture ne ferme rien : il faut un nouvel appui
    p.EscWas = input.IsKeyDown(KEY_ESCAPE)

    function p:Fail(msg)
        if self.Done then return end
        self.Done = "fail"
        self.DoneAt = self.Clock
        self.Msg = msg
        Snd("buttons/button10.wav", 60, 0.8)
        if self.Cb then self.Cb("fail", self.Score or 0) end
        timer.Simple(2.6, function() if IsValid(self) then self:Remove() end end)
    end

    function p:Win(score)
        if self.Done then return end
        self.Done = "success"
        self.DoneAt = self.Clock
        self.Score = score or 1
        Snd("slayn/arkaia/arkaia_medical/heal_3.wav", 105, 1)
        if self.Cb then self.Cb("success", self.Score) end
        timer.Simple(2.6, function() if IsValid(self) then self:Remove() end end)
    end

    function p:Warn(msg, weight, shake)
        self.Msg = msg
        self.MsgClock = self.Clock
        self.Shake = S(shake or 8)
        self.Errors = self.Errors + (weight or 1)
        Snd("buttons/button10.wav", 95, 0.55)
        if self.Errors >= self.MaxErr then
            self:Fail("GESTE MANQUE")
        end
    end

    function p:OnRemove()
        if ARK_MED_MG.Panel == self then ARK_MED_MG.Panel = nil end
        if self.Def and self.Def.Quitter then self.Def.Quitter(self) end   -- sons en boucle
        if not self.Done and self.Cb then self.Cb("aborted", 0) end
    end

    function p:Think()
        local now = RealTime()
        local dt = math.min(now - self.LastReal, 0.1)
        self.LastReal = now
        self.Clock = self.Clock + dt
        self.Shake = math.max(0, self.Shake - self.Shake * dt * 9)

        -- Abandon quand le joueur ouvre le menu — mais SEULEMENT une fois que
        -- l'interface de jeu a été vue fermée au moins une image.
        --
        -- Lancé depuis la console, celle-ci EST l'interface de jeu : au premier
        -- Think elle est encore ouverte, et retirer le panneau tout de suite
        -- terminait le geste avant qu'il ne s'affiche (« aborted, score 0,
        -- durée 0s » sur les cinq gestes). On la referme, on attend qu'elle le
        -- soit vraiment, et seulement ensuite on arme l'abandon.
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            if self.UIArmee then
                self:Remove()
                return
            end
            return
        end
        self.UIArmee = true

        local f10 = input.IsKeyDown(KEY_F10)
        if f10 and not self.F10Was then
            self.F10Was = true
            self:Remove()
            return
        end
        self.F10Was = f10

        -- ECHAP lu en direct, en filet des crochets plus bas : si un addon
        -- coupe la chaine du menu echap, la touche quitte quand meme le geste
        local esc = input.IsKeyDown(KEY_ESCAPE)
        if esc and not self.EscWas then
            self.EscWas = true
            ARK_MED_ECHAP_T = RealTime()
            self:Remove()
            return
        end
        self.EscWas = esc

        if not self.Done then
            if self.Clock > self.Limit then
                self:Fail("TEMPS ECOULE")
                return
            end
            if self.Def.Update then self.Def.Update(self, dt) end
        end
    end

    function p:OnMousePressed(mc)
        if self.Done then return end
        local mx, my = self:CursorPos()
        if self.Def.Click then self.Def.Click(self, mx, my, mc) end
    end

    function p:OnMouseReleased(mc)
        if self.Done then return end
        if self.Def.Release then self.Def.Release(self, mc) end
    end

    -- la molette : la chirurgie oculaire s'en sert pour tourner l'oeil
    function p:OnMouseWheeled(delta)
        if self.Done then return end
        if self.Def.Wheel then self.Def.Wheel(self, delta) end
    end

    function p:Paint(w, h)
        local ox = self.Shake > 0.4 and math.Rand(-1, 1) * self.Shake or 0
        local oy = self.Shake > 0.4 and math.Rand(-1, 1) * self.Shake or 0

        -- fond
        surface.SetMaterial(MAT_BLUR)
        surface.SetDrawColor(COL_WHITE)
        MAT_BLUR:SetFloat("$blur", 4)
        MAT_BLUR:Recompute()
        render.UpdateScreenEffectTexture()
        local bx, by = self:LocalToScreen(0, 0)
        surface.DrawTexturedRect(-bx, -by, ScrW(), ScrH())
        surface.SetDrawColor(C(COL_BG, 235))
        surface.DrawRect(0, 0, w, h)

        -- grille discrète
        surface.SetDrawColor(C(COL_ACCENT, 10))
        local g = S(56)
        for x = 0, w, g do surface.DrawRect(x, 0, 1, h) end
        for y = 0, h, g do surface.DrawRect(0, y, w, 1) end

        -- entête
        -- un geste en plusieurs temps change de titre et de consigne en route :
        -- il les pose sur le panneau (Titre, Hint), le cadre les lit ici
        draw.SimpleText(self.Titre or self.Def.name or "GESTE MEDICAL", "ARK_MG_Title",
            w * 0.5, S(24), C(COL_TEXT, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(self.Hint or self.Def.hint or "", "ARK_MG_Sub", w * 0.5, S(76),
            C(COL_DIM, 235), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        -- chrono + erreurs
        local tf = 1 - math.Clamp(self.Clock / self.Limit, 0, 1)
        Bar(w * 0.5 - S(220), S(112), S(440), S(8), tf,
            tf < 0.25 and COL_RED or COL_ACCENT)
        -- (un geste qui tient sa propre jauge de dommages la dessine lui-meme)
        if not self.Def.SansErreurs then
            draw.SimpleText(string.format("ERREURS %.1f / %d", self.Errors, self.MaxErr),
                "ARK_MG_Small", w - S(30), S(30),
                C(self.Errors > 0 and COL_RED or COL_DIM, 255), TEXT_ALIGN_RIGHT)
        end

        -- corps du minijeu
        if self.Def.Paint then self.Def.Paint(self, w, h, ox, oy) end

        -- message flottant
        if self.Msg and not self.Done and self.Clock - self.MsgClock < 1.6 then
            draw.SimpleText(self.Msg, "ARK_MG_Sub", w * 0.5, h - S(96),
                C(COL_RED, 255), TEXT_ALIGN_CENTER)
        end

        -- verdict
        if self.Done then
            local t = math.Clamp((self.Clock - self.DoneAt) / 0.35, 0, 1)
            local sc = 0.6 + 0.4 * easeOutBack(t)
            surface.SetDrawColor(C(COL_BLACK, 170 * t))
            surface.DrawRect(0, h * 0.36, w, S(160))
            -- une issue heureuse qui n'est pas une reussite ordinaire (poche
            -- ecartee au controle, transfusion arretee a temps) s'affiche en vert
            local col = (self.Done == "success" or self.DoneVert) and COL_GREEN or COL_RED
            Glow(w * 0.5, h * 0.36 + S(80), S(300) * sc, C2(col, 60))
            draw.SimpleText(self.Done == "success" and "GESTE REUSSI" or (self.Msg or "ECHEC"),
                "ARK_MG_Banner", w * 0.5, h * 0.36 + S(80), C(col, 255 * t),
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            if self.Done == "success" and self.Score then
                draw.SimpleText(string.format("PRECISION  %d%%", math.Round(self.Score * 100)),
                    "ARK_MG_Sub", w * 0.5, h * 0.36 + S(132), C(COL_TEXT, 235 * t),
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        -- pied
        draw.SimpleText("F10 / ECHAP pour abandonner", "ARK_MG_Small", w * 0.5, h - S(34),
            C(COL_DIM, 170), TEXT_ALIGN_CENTER)

        -- curseur
        local mx, my = self:CursorPos()
        if self.Def.Cursor then
            self.Def.Cursor(self, mx, my)
        else
            Disc(mx, my, S(4), C(COL_ACCENT, 255))
            surface.SetDrawColor(C(COL_WHITE, 120))
            surface.DrawOutlinedRect(mx - S(10), my - S(10), S(20), S(20), 1)
        end
    end

    if def.Init then def.Init(p, p.Cfg) end
    Snd("buttons/lightswitch2.wav", 130, 0.4)
    return p
end

-- ============================================================================
--  1. MASSAGE CARDIAQUE — rythme tenu, pas un clic vite fait
-- ============================================================================

ARK_MED_MG.Register("cardio", {
    name = "REANIMATION — MASSAGE CARDIAQUE",
    hint = "Comprimez EN RYTHME sur le battement. Ni trop tot, ni trop tard.",
    limit = 80, maxErr = 6,

    Init = function(p, cfg)
        p.Beats = cfg.beats or 24        -- compressions à réussir
        p.Period = cfg.period or 0.62    -- ~96 compressions/min
        p.Window = cfg.window or 0.16    -- tolérance (s)
        p.Idx = 0
        p.Good = 0
        p.NextBeat = 1.6                 -- laisse le temps de se placer
        p.Judged = false
        p.ECG = {}
        for i = 1, 90 do p.ECG[i] = 0 end
        p.ECGHead = 1
        p.Vitals = 0.18                  -- état du patient (0..1)
        p.Flash = -9
    end,

    Update = function(p, dt)
        -- battement manqué : la fenêtre est passée sans compression
        if not p.Judged and p.Clock > p.NextBeat + p.Window then
            p.Judged = true
            p.Idx = p.Idx + 1
            p.Vitals = math.max(0, p.Vitals - 0.05)
            p:Warn("Compression manquee", 1, 6)
        end
        if p.Clock > p.NextBeat + p.Period * 0.5 then
            p.NextBeat = p.NextBeat + p.Period
            p.Judged = false
        end

        -- tracé ECG : amplitude pilotée par l'état du patient
        p.ECGT = (p.ECGT or 0) + dt
        while p.ECGT > 0.02 do
            p.ECGT = p.ECGT - 0.02
            local phase = ((p.Clock - p.NextBeat) % p.Period) / p.Period
            local amp = 0
            if phase > 0.90 then amp = math.sin((phase - 0.90) / 0.10 * math.pi) end
            p.ECGHead = (p.ECGHead % #p.ECG) + 1
            p.ECG[p.ECGHead] = amp * (0.25 + p.Vitals * 0.75)
                + math.sin(p.Clock * 11) * 0.02
        end

        if p.Idx >= p.Beats then
            local ratio = p.Good / p.Beats
            if ratio >= 0.7 then p:Win(ratio) else p:Fail("COEUR NON REPARTI") end
        end
    end,

    Click = function(p, mx, my, mc)
        if mc ~= MOUSE_LEFT then return end
        local d = math.abs(p.Clock - p.NextBeat)
        if p.Judged then
            p:Warn("Deja comprime sur ce battement", 0.5, 5)
            return
        end
        p.Judged = true
        p.Idx = p.Idx + 1
        if d <= p.Window * 0.45 then
            p.Good = p.Good + 1
            p.Vitals = math.min(1, p.Vitals + 0.045)
            p.Flash = p.Clock
            Snd("slayn/arkaia/arkaia_medical/heal_1.wav", 120, 0.7)
        elseif d <= p.Window then
            p.Good = p.Good + 1
            p.Vitals = math.min(1, p.Vitals + 0.02)
            p.Flash = p.Clock
            Snd("slayn/arkaia/arkaia_medical/heal_1.wav", 95, 0.65)
        else
            p.Vitals = math.max(0, p.Vitals - 0.04)
            p:Warn(p.Clock < p.NextBeat and "Trop tot" or "Trop tard", 1, 7)
        end
    end,

    Paint = function(p, w, h, ox, oy)
        local cx, cy = w * 0.5 + ox, h * 0.52 + oy

        -- torse stylisé
        draw.RoundedBox(S(18), cx - S(150), cy - S(150), S(300), S(300),
            C(COL_FLESH, 40))

        -- cœur + halo qui suit l'état du patient
        local beat = math.Clamp(1 - math.abs(p.Clock - p.NextBeat) / p.Period, 0, 1)
        local pulse = 1 + 0.10 * beat * beat
        Glow(cx, cy, S(150) * pulse, C2(COL_RED, 30 + 60 * p.Vitals))
        Disc(cx, cy, S(64) * pulse, C(COL_BLOOD, 200))
        Disc(cx, cy, S(48) * pulse, C(COL_RED, 220))

        -- anneau de tempo : il se referme sur le battement
        local prog = 1 - math.Clamp((p.NextBeat - p.Clock) / p.Period, 0, 1)
        Ring(cx, cy, S(120), S(4), C(COL_EDGE, 200))
        Ring(cx, cy, S(120) - (1 - prog) * S(56), S(3),
            C(math.abs(p.Clock - p.NextBeat) <= p.Window and COL_GREEN or COL_ACCENT, 235))

        -- éclair de compression réussie
        if p.Clock - p.Flash < 0.2 then
            local t = 1 - (p.Clock - p.Flash) / 0.2
            Ring(cx, cy, S(120) + (1 - t) * S(60), S(3), C(COL_GREEN, 220 * t))
        end

        -- ECG
        local ex, ey, ew = w * 0.5 - S(330), h * 0.86, S(660)
        surface.SetDrawColor(C(COL_GREEN, 210))
        local prevX, prevY
        for i = 1, #p.ECG do
            local idx = ((p.ECGHead + i - 1) % #p.ECG) + 1
            local px = ex + (i / #p.ECG) * ew
            local py = ey - p.ECG[idx] * S(70)
            if prevX then surface.DrawLine(prevX, prevY, px, py) end
            prevX, prevY = px, py
        end

        -- jauges
        draw.SimpleText("CONSTANTES", "ARK_MG_Small", S(40), h * 0.30, C(COL_DIM, 235))
        Bar(S(40), h * 0.30 + S(24), S(220), S(14), p.Vitals,
            p.Vitals > 0.6 and COL_GREEN or (p.Vitals > 0.3 and COL_AMBER or COL_RED))
        draw.SimpleText(string.format("COMPRESSIONS  %d / %d", p.Idx, p.Beats),
            "ARK_MG_Num", S(40), h * 0.30 + S(52), C(COL_TEXT, 255))
        draw.SimpleText(string.format("EFFICACES  %d", p.Good), "ARK_MG_Small",
            S(40), h * 0.30 + S(86), C(COL_GREEN, 235))
    end,
})

-- ============================================================================
--  2. POSE DE PERFUSION — main sûre le long de la veine, puis immobilité
-- ============================================================================

ARK_MED_MG.Register("perfusion", {
    name = "POSE DE PERFUSION",
    hint = "Suivez la veine SANS toucher les parois, puis gardez la main immobile.",
    limit = 90, maxErr = 4,

    Init = function(p, cfg)
        p.Phase = "approach"   -- approach -> hold -> done
        p.Prog = 0             -- avancée le long de la veine (0..1)
        p.HoldT = 0
        p.HoldNeed = cfg.hold or 4.5
        p.Out = 0
        p.Pts = {}             -- veine (spline échantillonnée), en fractions
        local rnd = 0.35
        for i = 0, 60 do
            local t = i / 60
            p.Pts[i + 1] = {
                x = 0.22 + t * 0.56,
                y = 0.55 + math.sin(t * math.pi * 1.6) * 0.10
                    + math.sin(t * math.pi * 4.2 + 1.3) * 0.035 * rnd,
            }
        end
        p.Width = cfg.width or 26 -- demi-largeur de la veine (px @1080)
    end,

    -- point de la veine à l'avancée t
    Sample = function(p, t, w, h)
        local n = #p.Pts
        local f = math.Clamp(t, 0, 1) * (n - 1) + 1
        local i = math.floor(f)
        local a = p.Pts[math.Clamp(i, 1, n)]
        local b = p.Pts[math.Clamp(i + 1, 1, n)]
        local k = f - i
        return (a.x + (b.x - a.x) * k) * w, (a.y + (b.y - a.y) * k) * h
    end,

    Update = function(p, dt)
        local w, h = p:GetWide(), p:GetTall()
        local mx, my = p:CursorPos()
        local def = ARK_MED_MG.Games.perfusion

        if p.Phase == "approach" then
            -- l'aiguille avance si le curseur est devant, dans le conduit
            local nx, ny = def.Sample(p, math.min(1, p.Prog + 0.02), w, h)
            local d = math.Distance(mx, my, nx, ny)
            if d < S(p.Width) then
                p.Prog = math.min(1, p.Prog + dt * 0.16)
                p.Out = math.max(0, p.Out - dt)
            else
                local cxp, cyp = def.Sample(p, p.Prog, w, h)
                local dd = math.Distance(mx, my, cxp, cyp)
                if dd > S(p.Width) * 1.6 then
                    p.Out = p.Out + dt
                    if p.Out > 0.45 then
                        p.Out = 0
                        p:Warn("Aiguille hors de la veine", 1, 9)
                    end
                end
            end
            if p.Prog >= 1 then
                p.Phase = "hold"
                p.HoldX, p.HoldY = def.Sample(p, 1, w, h)
                Snd("slayn/arkaia/arkaia_medical/heal_2.wav", 110, 0.85)
            end
        elseif p.Phase == "hold" then
            -- le point de maintien dérive : il faut suivre en douceur
            p.HoldX = p.HoldX + math.sin(p.Clock * 0.9) * S(22) * dt
            p.HoldY = p.HoldY + math.cos(p.Clock * 1.27) * S(18) * dt
            local d = math.Distance(mx, my, p.HoldX, p.HoldY)
            if d <= S(30) then
                p.HoldT = p.HoldT + dt
                if p.HoldT >= p.HoldNeed then
                    p:Win(math.Clamp(1 - p.Errors / p.MaxErr, 0.35, 1))
                end
            else
                p.HoldT = math.max(0, p.HoldT - dt * 1.4)
                p.Drift = (p.Drift or 0) + dt
                if p.Drift > 0.7 then
                    p.Drift = 0
                    p:Warn("Main instable : la perfusion glisse", 0.5, 6)
                end
            end
        end
    end,

    Paint = function(p, w, h, ox, oy)
        local def = ARK_MED_MG.Games.perfusion
        local mx, my = p:CursorPos()

        -- bras
        draw.RoundedBox(S(40), w * 0.14, h * 0.40, w * 0.72, h * 0.28,
            C(COL_FLESH, 55))

        -- veine : conduit large puis trait
        surface.SetDrawColor(C(COL_ACCENT, 40))
        local px, py
        for i = 0, 60 do
            local x, y = def.Sample(p, i / 60, w, h)
            if px then
                for o = -S(p.Width), S(p.Width), 2 do
                    surface.DrawLine(px, py + o, x, y + o)
                end
            end
            px, py = x, y
        end
        surface.SetDrawColor(C(COL_BLOOD, 220))
        px, py = nil, nil
        for i = 0, 60 do
            local x, y = def.Sample(p, i / 60, w, h)
            if px then
                for o = -2, 2 do surface.DrawLine(px, py + o, x, y + o) end
            end
            px, py = x, y
        end

        -- portion parcourue
        surface.SetDrawColor(C(COL_GREEN, 235))
        px, py = nil, nil
        for i = 0, math.floor(p.Prog * 60) do
            local x, y = def.Sample(p, i / 60, w, h)
            if px then
                for o = -3, 3 do surface.DrawLine(px, py + o, x, y + o) end
            end
            px, py = x, y
        end

        if p.Phase == "approach" then
            local nx, ny = def.Sample(p, math.min(1, p.Prog + 0.02), w, h)
            Ring(nx + ox, ny + oy, S(20) + math.sin(p.Clock * 6) * S(2), S(2),
                C(COL_ACCENT, 235))
            Glow(nx, ny, S(40), C2(COL_ACCENT, 60))
            draw.SimpleText("AVANCEE", "ARK_MG_Small", S(40), h * 0.30, C(COL_DIM, 235))
            Bar(S(40), h * 0.30 + S(24), S(220), S(14), p.Prog, COL_ACCENT)
        else
            -- phase d'immobilité : cible qui dérive + jauge de remplissage
            local ok = math.Distance(mx, my, p.HoldX, p.HoldY) <= S(30)
            Ring(p.HoldX + ox, p.HoldY + oy, S(30), S(3),
                C(ok and COL_GREEN or COL_RED, 235))
            Glow(p.HoldX, p.HoldY, S(60), C2(ok and COL_GREEN or COL_RED, 50))
            draw.SimpleText("PERFUSION", "ARK_MG_Small", S(40), h * 0.30, C(COL_DIM, 235))
            Bar(S(40), h * 0.30 + S(24), S(220), S(14), p.HoldT / p.HoldNeed, COL_GREEN)
            draw.SimpleText(ok and "MAIN STABLE" or "REPRENEZ LA CIBLE", "ARK_MG_Sub",
                w * 0.5, h * 0.80, C(ok and COL_GREEN or COL_RED, 245), TEXT_ALIGN_CENTER)
        end
    end,

    Cursor = function(p, mx, my)
        -- seringue stylisée
        surface.SetDrawColor(C(COL_WHITE, 220))
        surface.DrawLine(mx, my, mx + S(26), my - S(34))
        surface.DrawLine(mx + 1, my, mx + S(27), my - S(34))
        draw.RoundedBox(S(3), mx + S(24), my - S(58), S(14), S(26), C(COL_ACCENT, 200))
        Disc(mx, my, S(3), C(COL_WHITE, 255))
    end,
})

-- ============================================================================
--  3. DIAGNOSTIC AU CHAKRA — sonde chaud/froid, on cherche les lésions
-- ============================================================================

ARK_MED_MG.Register("scan", {
    name = "DIAGNOSTIC AU CHAKRA",
    hint = "Balayez le corps : la sonde chauffe pres d'une lesion. Clic pour marquer.",
    limit = 100, maxErr = 3,

    -- La silhouette a une largeur FIXE (S(300)) alors que l'écran est large :
    -- tirer les lésions en fractions d'écran les faisait tomber à côté du
    -- corps. Tout est désormais relatif à CE rectangle.
    Body = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local bw = S(300)
        local bh = h * 0.62
        return w * 0.5 - bw * 0.5, h * 0.20, bw, bh
    end,

    Init = function(p, cfg)
        p.Need = cfg.targets or 3
        p.Found = 0
        p.Spots = {}
        for i = 1, p.Need do
            -- marges : jamais collée au bord du corps
            p.Spots[i] = {
                fx = math.Rand(0.16, 0.84), fy = math.Rand(0.10, 0.88),
                found = false, t = 0,
            }
        end
        p.Heat = 0
        p.LastPing = 0
    end,

    -- position écran d'une lésion
    SpotPos = function(p, s)
        local bx, by, bw, bh = ARK_MED_MG.Games.scan.Body(p)
        return bx + s.fx * bw, by + s.fy * bh
    end,

    Update = function(p, dt)
        local mx, my = p:CursorPos()
        local def = ARK_MED_MG.Games.scan
        -- chaleur = proximité de la lésion la plus proche encore cachée
        local best = 0
        for _, s in ipairs(p.Spots) do
            if not s.found then
                local sx, sy = def.SpotPos(p, s)
                local d = math.Distance(mx, my, sx, sy)
                local heat = math.Clamp(1 - d / S(260), 0, 1)
                best = math.max(best, heat * heat)
            end
        end
        p.Heat = p.Heat + (best - p.Heat) * math.min(1, dt * 6)

        -- bip de proximité : plus c'est chaud, plus c'est rapide
        if p.Heat > 0.08 then
            local period = 0.85 - p.Heat * 0.66
            if p.Clock - p.LastPing > period then
                p.LastPing = p.Clock
                Snd("buttons/lightswitch2.wav", 90 + p.Heat * 140, 0.22)
            end
        end
        for _, s in ipairs(p.Spots) do
            if s.found then s.t = s.t + dt end
        end
    end,

    Click = function(p, mx, my, mc)
        if mc ~= MOUSE_LEFT then return end
        local def = ARK_MED_MG.Games.scan
        for _, s in ipairs(p.Spots) do
            local sx, sy = def.SpotPos(p, s)
            if not s.found and math.Distance(mx, my, sx, sy) <= S(46) then
                s.found = true
                p.Found = p.Found + 1
                Snd("slayn/arkaia/arkaia_medical/heal_2.wav", 120, 0.85)
                if p.Found >= p.Need then
                    p:Win(math.Clamp(1 - p.Errors / p.MaxErr, 0.4, 1))
                end
                return
            end
        end
        p:Warn("Rien a cet endroit", 1, 7)
    end,

    Paint = function(p, w, h, ox, oy)
        local mx, my = p:CursorPos()
        local def = ARK_MED_MG.Games.scan
        local bx, by, bw, bh = def.Body(p)

        -- silhouette (les lésions vivent DANS ce rectangle)
        draw.RoundedBox(S(60), bx, by, bw, bh, C(COL_FLESH, 45))
        Disc(bx + bw * 0.5, by - S(40), S(56), C(COL_FLESH, 45))
        surface.SetDrawColor(C(COL_ACCENT, 40))
        surface.DrawOutlinedRect(bx, by, bw, bh, 1)

        -- lésions trouvées
        for _, s in ipairs(p.Spots) do
            if s.found then
                local sx, sy = def.SpotPos(p, s)
                local t = math.min(1, s.t / 0.4)
                Glow(sx, sy, S(60) * t, C2(COL_RED, 70))
                Ring(sx, sy, S(26) * easeOutCubic(t), S(3), C(COL_RED, 245))
                draw.SimpleText("LESION", "ARK_MG_Small", sx, sy - S(38),
                    C(COL_RED, 235 * t), TEXT_ALIGN_CENTER)
            end
        end

        -- halo de sonde
        local hc = p.Heat
        Glow(mx + ox, my + oy, S(90) + hc * S(60),
            C2(hc > 0.66 and COL_RED or (hc > 0.33 and COL_AMBER or COL_ACCENT),
                40 + hc * 120))
        Ring(mx, my, S(40) + math.sin(p.Clock * (3 + hc * 12)) * S(3), S(2),
            C(COL_ACCENT, 180))

        -- thermomètre de proximité
        draw.SimpleText("RESONANCE", "ARK_MG_Small", S(40), h * 0.32, C(COL_DIM, 235))
        Bar(S(40), h * 0.32 + S(24), S(240), S(16), hc,
            hc > 0.66 and COL_RED or (hc > 0.33 and COL_AMBER or COL_ACCENT))
        draw.SimpleText(hc > 0.66 and "TRES PROCHE" or (hc > 0.33 and "PROCHE" or "FAIBLE"),
            "ARK_MG_Sub", S(40), h * 0.32 + S(48),
            C(hc > 0.66 and COL_RED or COL_DIM, 245))
        draw.SimpleText(string.format("LESIONS  %d / %d", p.Found, p.Need),
            "ARK_MG_Num", S(40), h * 0.32 + S(84), C(COL_TEXT, 255))
    end,
})

-- ============================================================================
--  4. EXTRACTION D'ECLATS — pince, couloir sûr, nerfs à ne pas frôler
-- ============================================================================

-- Geometrie de l'extraction, ecrite UNE fois. Le dessin et les collisions la
-- lisent tous les deux : c'est la lecon des boutons +/- de l'antidote, calcules
-- deux fois et donc jamais au meme endroit.
local EXT = { x = 0.22, w = 0.52, y = 0.24, h = 0.56 }

--- Ordonnee du nerf `n` a l'abscisse `x` (en pixels), ou nil hors de la chair.
--- Le nil est le coeur du correctif : la sinusoide se prolonge a l'infini, pas
--- la plaie. Sans lui, un nerf invisible se faisait toucher a l'autre bout de
--- l'ecran — et la meme formule doit servir au trace, sinon le nerf ressenti
--- n'est pas le nerf vu.
local function NerfY(n, x, w, h)
    local t = (x - w * EXT.x) / (w * EXT.w)
    if t < 0 or t > 1 then return nil end
    return (n.y + math.sin(t * 8 + n.ph) * n.amp) * h
end

--- Rectangle du plateau, en pixels.
local function PlateauRect(w, h)
    return w - S(250), S(150), S(210), S(140)
end

ARK_MED_MG.Register("extraction", {
    name = "EXTRACTION DE CORPS ETRANGERS",
    hint = "Saisissez l'eclat et ramenez-le au plateau sans toucher les nerfs.",
    limit = 110, maxErr = 3,

    Init = function(p, cfg)
        p.Need = cfg.shards or 3
        p.Done_ = 0
        p.Held = nil
        p.Shards = {}
        for i = 1, p.Need do
            p.Shards[i] = { x = math.Rand(0.34, 0.62), y = math.Rand(0.34, 0.70),
                a = math.Rand(0, math.pi), out = false }
        end
        p.Nerves = {}
        for i = 1, 4 do
            p.Nerves[i] = { y = 0.30 + i * 0.11, amp = math.Rand(0.02, 0.05),
                ph = math.Rand(0, 6) }
        end
        p.LastX, p.LastY = 0, 0
        p.Speed = 0
    end,

    Update = function(p, dt)
        local w, h = p:GetWide(), p:GetTall()
        local mx, my = p:CursorPos()
        -- vitesse de la main : trop vif = tremblement, et le nerf se frôle
        local d = math.Distance(mx, my, p.LastX, p.LastY)
        p.Speed = p.Speed + (d / math.max(dt, 0.001) - p.Speed) * math.min(1, dt * 8)
        p.LastX, p.LastY = mx, my

        if p.Held then
            local s = p.Shards[p.Held]
            s.x, s.y = mx / w, my / h
            -- contact nerveux : la meme sinusoide que celle qu'on voit, et
            -- seulement la ou elle est dessinee
            for _, n in ipairs(p.Nerves) do
                local ny = NerfY(n, mx, w, h)
                if ny and math.abs(my - ny) < S(10) then
                    p.NerveT = (p.NerveT or 0) + dt
                    if p.NerveT > 0.15 then
                        p.NerveT = 0
                        p:Warn("Nerf touche !", 1, 11)
                        Snd("physics/flesh/flesh_squishy_impact_hard1.wav", 105, 0.5)
                    end
                end
            end
            -- geste trop brusque
            if p.Speed > S(1500) then
                p.FastT = (p.FastT or 0) + dt
                if p.FastT > 0.5 then
                    p.FastT = 0
                    p:Warn("Geste trop brusque", 0.5, 8)
                end
            end
            -- plateau atteint : le rectangle dessine, pas une bande qui montait
            -- jusqu'en haut de l'ecran
            local px, py, pw2, ph2 = PlateauRect(w, h)
            if mx >= px and mx <= px + pw2 and my >= py and my <= py + ph2 then
                s.out = true
                p.Held = nil
                p.Done_ = p.Done_ + 1
                Snd("slayn/arkaia/arkaia_medical/heal_2.wav", 115, 0.85)
                if p.Done_ >= p.Need then
                    p:Win(math.Clamp(1 - p.Errors / p.MaxErr, 0.4, 1))
                end
            end
        end
    end,

    Click = function(p, mx, my, mc)
        if mc ~= MOUSE_LEFT then return end
        local w, h = p:GetWide(), p:GetTall()
        for i, s in ipairs(p.Shards) do
            if not s.out and math.Distance(mx, my, s.x * w, s.y * h) <= S(26) then
                p.Held = i
                Snd("buttons/lightswitch2.wav", 140, 0.3)
                return
            end
        end
        p:Warn("Pince dans le vide", 0.5, 5)
    end,

    Release = function(p)
        if p.Held then
            p.Held = nil
            Snd("buttons/lightswitch2.wav", 80, 0.25)
        end
    end,

    Paint = function(p, w, h, ox, oy)
        local mx, my = p:CursorPos()

        draw.RoundedBox(S(30), w * EXT.x, h * EXT.y, w * EXT.w, h * EXT.h, C(COL_FLESH, 45))

        -- nerfs (à éviter)
        for _, n in ipairs(p.Nerves) do
            surface.SetDrawColor(C(COL_AMBER, 120))
            local px, py
            for i = 0, 40 do
                local x = w * EXT.x + (i / 40) * w * EXT.w
                local y = NerfY(n, x, w, h)
                if px and y then
                    surface.DrawLine(px, py, x, y)
                    surface.DrawLine(px, py + 1, x, y + 1)
                end
                px, py = x, y
            end
        end

        -- plateau
        local plx, ply2, plw, plh = PlateauRect(w, h)
        draw.RoundedBox(S(8), plx, ply2, plw, plh, C(COL_PANEL, 235))
        surface.SetDrawColor(C(COL_ACCENT, 200))
        surface.DrawOutlinedRect(plx, ply2, plw, plh, S(2))
        draw.SimpleText("PLATEAU", "ARK_MG_Sub", plx + plw * 0.5, ply2 + S(20),
            C(COL_ACCENT, 235), TEXT_ALIGN_CENTER)
        draw.SimpleText(p.Done_ .. " / " .. p.Need, "ARK_MG_Big",
            plx + plw * 0.5, ply2 + plh * 0.62,
            C(COL_TEXT, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- éclats
        for i, s in ipairs(p.Shards) do
            if not s.out then
                local x, y = s.x * w, s.y * h
                local held = p.Held == i
                if held then
                    Glow(x, y, S(50), C2(COL_ACCENT, 70))
                end
                surface.SetDrawColor(C(held and COL_WHITE or COL_DIM, 245))
                local r = S(14)
                for k = 0, 2 do
                    local a1 = s.a + k * 2.09
                    local a2 = s.a + (k + 1) * 2.09
                    surface.DrawLine(x + math.cos(a1) * r, y + math.sin(a1) * r,
                        x + math.cos(a2) * r, y + math.sin(a2) * r)
                end
                if not held then
                    Ring(x, y, S(24) + math.sin(p.Clock * 4 + i) * S(2), S(1),
                        C(COL_BLOOD, 180))
                end
            end
        end

        -- tremblement de la main
        local trem = math.Clamp(p.Speed / S(2000), 0, 1)
        draw.SimpleText("STABILITE", "ARK_MG_Small", S(40), h * 0.32, C(COL_DIM, 235))
        Bar(S(40), h * 0.32 + S(24), S(220), S(14), 1 - trem,
            trem > 0.6 and COL_RED or COL_GREEN)
    end,

    Cursor = function(p, mx, my)
        -- pince : deux mors qui se referment quand on tient un éclat
        local open = p.Held and S(4) or S(12)
        surface.SetDrawColor(C(COL_WHITE, 235))
        surface.DrawLine(mx - open, my - S(26), mx, my)
        surface.DrawLine(mx + open, my - S(26), mx, my)
        surface.DrawLine(mx - open - 1, my - S(26), mx - 1, my)
        surface.DrawLine(mx + open + 1, my - S(26), mx + 1, my)
    end,
})

-- ============================================================================
--  5. SYNTHESE D'ANTIDOTE — déduction : trouver le dosage juste
-- ============================================================================

ARK_MED_MG.Register("antidote", {
    name = "SYNTHESE D'ANTIDOTE",
    hint = "Trouvez le dosage exact. Chaque essai vous dit combien de doses sont justes.",
    limit = 210, maxErr = 9,

    Init = function(p, cfg)
        -- TROIS réactifs, pas quatre. À quatre, l'espace de recherche montait à
        -- 256 combinaisons pour six essais et un indice qui ne dit que « combien
        -- sont justes » : c'était une devinette, pas un geste médical. À trois,
        -- 64 combinaisons pour neuf essais — ça se déduit.
        p.N = 3                       -- réactifs
        p.Max = 3                     -- doses par réactif (0..3)
        p.Tries = cfg.tries or 9
        p.Used = 0
        p.Cur = {}
        p.Target = {}
        for i = 1, p.N do
            p.Cur[i] = 0
            p.Target[i] = math.random(0, p.Max)
        end
        p.Log = {}
        p.Names = { "Extrait de fleur", "Sel mineral", "Chakra distille" }
        p.Cols = { Color(120, 220, 140), Color(220, 220, 240), Color(96, 190, 235) }
    end,

    -- géométrie UNIQUE : le dessin ET le clic lisent cette fonction. Les
    -- avoir calculées deux fois avait décalé les boutons de leur zone
    -- cliquable — le + et le - ne répondaient plus.
    Rects = function(p)
        local w, h = p:GetWide(), p:GetTall()
        local bw = S(150)
        local x0 = w * 0.5 - (p.N * (bw + S(16)) - S(16)) * 0.5
        local y0 = h * 0.52
        return {
            bw = bw, x0 = x0, y0 = y0,
            plusY = y0 - S(256), plusH = S(44),   -- au-dessus des fioles
            minusY = y0 + S(58), minusH = S(44),  -- sous les étiquettes
            sx = w * 0.5 - S(150), sy = h * 0.74, sw = S(300), sh = S(56),
        }
    end,

    Click = function(p, mx, my, mc)
        local R = ARK_MED_MG.Games.antidote.Rects(p)

        -- +/- sur chaque réactif
        for i = 1, p.N do
            local bx = R.x0 + (i - 1) * (R.bw + S(16))
            if mx >= bx and mx <= bx + R.bw then
                if my >= R.plusY and my <= R.plusY + R.plusH then
                    p.Cur[i] = math.min(p.Max, p.Cur[i] + 1)
                    Snd("buttons/lightswitch2.wav", 140, 0.3)
                    return
                elseif my >= R.minusY and my <= R.minusY + R.minusH then
                    p.Cur[i] = math.max(0, p.Cur[i] - 1)
                    Snd("buttons/lightswitch2.wav", 100, 0.3)
                    return
                end
            end
        end

        -- bouton SYNTHETISER
        local sbx, sby, sbw, sbh = R.sx, R.sy, R.sw, R.sh
        if mx >= sbx and mx <= sbx + sbw and my >= sby and my <= sby + sbh then
            p.Used = p.Used + 1
            local exact, close = 0, 0
            for i = 1, p.N do
                if p.Cur[i] == p.Target[i] then
                    exact = exact + 1
                elseif math.abs(p.Cur[i] - p.Target[i]) == 1 then
                    close = close + 1
                end
            end
            local dose = {}
            for i = 1, p.N do dose[i] = p.Cur[i] end
            table.insert(p.Log, 1, { d = dose, e = exact, c = close })
            if exact == p.N then
                Snd("slayn/arkaia/arkaia_medical/heal_3.wav", 110, 1)
                p:Win(math.Clamp(1 - (p.Used - 1) / p.Tries, 0.4, 1))
            elseif p.Used >= p.Tries then
                p:Fail("ANTIDOTE MANQUE")
            else
                Snd("buttons/button10.wav", 110, 0.4)
                p:Warn(string.format("%d dose(s) juste(s), %d tout pres", exact, close), 0, 5)
            end
            return
        end
    end,

    Paint = function(p, w, h, ox, oy)
        local mx, my = p:CursorPos()
        local R = ARK_MED_MG.Games.antidote.Rects(p)
        local bw = R.bw
        local x0 = R.x0
        local y0 = R.y0 + oy

        -- fioles
        for i = 1, p.N do
            local bx = x0 + (i - 1) * (bw + S(16)) + ox
            local col = p.Cols[i]
            -- corps de fiole
            draw.RoundedBox(S(6), bx, y0 - S(200), bw, S(200), C(COL_PANEL, 220))
            local fill = p.Cur[i] / p.Max
            draw.RoundedBox(S(6), bx, y0 - S(200) + S(200) * (1 - fill), bw, S(200) * fill,
                C(col, 200))
            surface.SetDrawColor(C(COL_EDGE, 220))
            surface.DrawOutlinedRect(bx, y0 - S(200), bw, S(200), S(2))

            draw.SimpleText(p.Names[i], "ARK_MG_Small", bx + bw * 0.5, y0 + S(8),
                C(COL_DIM, 235), TEXT_ALIGN_CENTER)
            draw.SimpleText(tostring(p.Cur[i]), "ARK_MG_Big", bx + bw * 0.5, y0 - S(100),
                C(COL_WHITE, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            -- boutons + / - (mêmes rects que le clic, via Rects)
            local hovU = mx >= bx and mx <= bx + bw
                and my >= R.plusY and my <= R.plusY + R.plusH
            draw.RoundedBox(S(4), bx, R.plusY, bw, R.plusH,
                C(hovU and COL_ACCENT or COL_EDGE, 235))
            draw.SimpleText("+", "ARK_MG_Num", bx + bw * 0.5, R.plusY + R.plusH * 0.5,
                C(hovU and COL_BLACK or COL_TEXT, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local hovD = mx >= bx and mx <= bx + bw
                and my >= R.minusY and my <= R.minusY + R.minusH
            draw.RoundedBox(S(4), bx, R.minusY, bw, R.minusH,
                C(hovD and COL_ACCENT or COL_EDGE, 235))
            draw.SimpleText("-", "ARK_MG_Num", bx + bw * 0.5, R.minusY + R.minusH * 0.5,
                C(hovD and COL_BLACK or COL_TEXT, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- bouton de synthèse
        local sbx, sby, sbw, sbh = R.sx, R.sy, R.sw, R.sh
        local hovS = mx >= sbx and mx <= sbx + sbw and my >= sby and my <= sby + sbh
        draw.RoundedBox(S(8), sbx, sby, sbw, sbh, C(hovS and COL_GREEN or COL_EDGE, 245))
        draw.SimpleText("SYNTHETISER  (" .. (p.Tries - p.Used) .. " essais)", "ARK_MG_Sub",
            sbx + sbw * 0.5, sby + sbh * 0.5, C(hovS and COL_BLACK or COL_TEXT, 255),
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- journal des essais
        draw.SimpleText("ANALYSES", "ARK_MG_Small", S(40), h * 0.26, C(COL_DIM, 235))
        for i = 1, math.min(#p.Log, 6) do
            local l = p.Log[i]
            local ly = h * 0.26 + S(24) + (i - 1) * S(34)
            draw.RoundedBox(S(4), S(40), ly, S(300), S(28), C(COL_PANEL, 200))
            for k = 1, p.N do
                Disc(S(56) + (k - 1) * S(26), ly + S(14), S(9), C(p.Cols[k], 235))
                draw.SimpleText(tostring(l.d[k]), "ARK_MG_Small",
                    S(56) + (k - 1) * S(26), ly + S(6), C(COL_BLACK, 255), TEXT_ALIGN_CENTER)
            end
            draw.SimpleText(string.format("%d justes  ·  %d proches", l.e, l.c),
                "ARK_MG_Small", S(330), ly + S(6), C(COL_TEXT, 235), TEXT_ALIGN_RIGHT)
        end
    end,
})

-- ----------------------------------------------------------------------------
-- ANALYSE SANGUINE — le microscope
--
--  On regarde une goutte dans l'oculaire. Les hématies dérivent, à des
--  PROFONDEURS différentes : la molette fait la mise au point, et une cellule
--  n'est lisible que si la bague est réglée sur SA profondeur. Les anomalies
--  (membrane sombre, contour hérissé) ne se distinguent donc qu'une fois nettes
--  — chercher au hasard ne donne rien, il faut balayer la profondeur.
--
--  Géométrie écrite UNE fois (Champ) : le dessin et les clics la lisent tous
--  les deux, la leçon des boutons de l'antidote.
-- ----------------------------------------------------------------------------

local COL_PLASMA  = Color(96, 26, 40)
local COL_HEMATIE = Color(196, 58, 58)
local COL_ANOM    = Color(126, 62, 172)

-- Profondeur de champ : au-delà de cet écart entre la bague et la cellule, elle
-- n'est plus qu'une tache. Serré = exigeant.
local NETTETE = 0.16

local function Champ(w, h)
    local r = math.min(w, h) * 0.33
    return w * 0.46, h * 0.53, r
end

-- Petit disque à 8 côtés : le grain du plasma et les piquants d'une membrane
-- font 2 à 7 pixels. Les tailler à 24 segments comme Disc() coûte trois fois
-- plus de sommets pour un contour que personne ne distingue.
local PSEGS = 8
local PUNIT, PPOLY = {}, {}
for i = 1, PSEGS do
    local a = (i / PSEGS) * math.pi * 2
    PUNIT[i] = { math.cos(a), math.sin(a) }
    PPOLY[i] = { x = 0, y = 0 }
end
local function Grain(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, PSEGS do
        PPOLY[i].x = cx + PUNIT[i][1] * r
        PPOLY[i].y = cy + PUNIT[i][2] * r
    end
    surface.DrawPoly(PPOLY)
end

ARK_MED_MG.Register("sang", {
    name = "ANALYSE SANGUINE",
    hint = "Molette : mise au point. Cliquez les cellules ANORMALES une fois nettes.",
    limit = 120, maxErr = 4,

    Init = function(p, cfg)
        p.Focus   = 0.5
        p.FocusV  = 0.5      -- valeur affichée, qui rattrape la vraie (douceur)
        p.Need    = math.Clamp(cfg.marks or 3, 1, 6)
        p.Found   = 0
        p.Flash   = 0
        p.Cells   = {}

        local total = math.Clamp(cfg.cells or 26, 8, 60)
        -- les anomalies sont réparties sur toute la profondeur : impossible de
        -- toutes les cueillir sans tourner la bague
        local anomDepths = {}
        for i = 1, p.Need do
            anomDepths[i] = (i - 0.5) / p.Need + math.Rand(-0.06, 0.06)
        end

        for i = 1, total do
            local a  = math.Rand(0, math.pi * 2)
            local rr = math.sqrt(math.Rand(0, 1))     -- réparti en SURFACE
            local anom = i <= p.Need
            p.Cells[i] = {
                x = math.cos(a) * rr, y = math.sin(a) * rr,   -- fractions du rayon
                vx = math.Rand(-0.05, 0.05), vy = math.Rand(-0.05, 0.05),
                d  = anom and math.Clamp(anomDepths[i], 0.05, 0.95) or math.Rand(0, 1),
                r  = math.Rand(0.055, 0.085),
                sp = math.Rand(0, math.pi * 2),        -- phase de respiration
                anom = anom,
                hit = false,
                pulse = 0,
                n = 0,       -- nettete du tour, remplie par Update
            }
        end

        -- Melange : les anomalies portaient les indices 1..Need, donc elles
        -- etaient dessinees EN PREMIER et toute cellule saine passait par
        -- dessus. Une anomalie pouvait finir cachee sous une voisine.
        for i = #p.Cells, 2, -1 do
            local j = math.random(i)
            p.Cells[i], p.Cells[j] = p.Cells[j], p.Cells[i]
        end

        -- netteté de départ : Paint peut tourner avant le premier Update, et
        -- une image entière de flou total au lancement se voit
        for i = 1, #p.Cells do
            local c = p.Cells[i]
            c.n = math.Clamp(1 - math.abs(p.Focus - c.d) / NETTETE, 0, 1)
        end

        -- la molette n'est pas dans le contrat des minijeux : on la branche ici
        p.OnMouseWheeled = function(self, delta)
            if self.Done then return end
            self.Focus = math.Clamp(self.Focus - delta * 0.045, 0, 1)
            Snd("ui/buttonrollover.wav", 150, 0.18)
        end
    end,

    --- Netteté d'une cellule pour la bague actuelle : 1 = parfaitement nette.
    Nettete = function(p, c)
        return math.Clamp(1 - math.abs(p.Focus - c.d) / NETTETE, 0, 1)
    end,

    Release = function(p)
        p.Drag = nil
    end,

    Update = function(p, dt)
        -- glissé sur la bague : on suit le curseur tant que le bouton tient
        if p.Drag then
            if input.IsMouseDown(MOUSE_LEFT) then
                local w, h = p:GetWide(), p:GetTall()
                local cx, cy, R = Champ(w, h)
                local by, bh = cy - R * 0.8, R * 1.6
                local _, my = p:CursorPos()
                p.Focus = math.Clamp((my - by) / bh, 0, 1)
            else
                p.Drag = nil
            end
        end

        p.FocusV = p.FocusV + (p.Focus - p.FocusV) * math.min(1, dt * 12)
        p.Flash  = math.max(0, p.Flash - dt * 2.2)

        for i = 1, #p.Cells do
            local c = p.Cells[i]
            c.pulse = math.max(0, c.pulse - dt * 2)
            -- nettete du tour : le dessin la lit deux fois (passe floue, passe
            -- nette), les clics une fois. On la calcule ICI, une seule fois.
            c.n = math.Clamp(1 - math.abs(p.Focus - c.d) / NETTETE, 0, 1)
            if not c.hit then
                c.x = c.x + c.vx * dt
                c.y = c.y + c.vy * dt
                -- rebond souple sur le bord de l'oculaire
                local d = math.sqrt(c.x * c.x + c.y * c.y)
                local lim = 1 - c.r
                if d > lim and d > 0 then
                    local nx, ny = c.x / d, c.y / d
                    c.x, c.y = nx * lim, ny * lim
                    local dot = c.vx * nx + c.vy * ny
                    c.vx, c.vy = c.vx - 2 * dot * nx, c.vy - 2 * dot * ny
                end
            end
        end
    end,

    Click = function(p, mx, my, mc)
        if mc ~= MOUSE_LEFT or p.Done then return end
        local w, h = p:GetWide(), p:GetTall()
        local cx, cy, R = Champ(w, h)
        local def = ARK_MED_MG.Games.sang

        -- la bague se règle aussi à la souris : clic PUIS glissé
        local bx, by, bh = cx + R + S(54), cy - R * 0.8, R * 1.6
        if mx >= bx - S(20) and mx <= bx + S(34) and my >= by and my <= by + bh then
            p.Focus = math.Clamp((my - by) / bh, 0, 1)
            p.Drag = true
            Snd("ui/buttonclickrelease.wav", 140, 0.3)
            return
        end

        -- Ce qu'on designe, c'est ce qu'on VOIT. Parmi les cellules sous le
        -- curseur, une NETTE l'emporte toujours sur une floue (on ne juge pas
        -- une tache) ; a netteté comparable, c'est la plus proche du curseur —
        -- sinon une saine un peu plus nette volait un clic pose en plein
        -- milieu d'une anomalie.
        local best, bestN, bestD
        for i = 1, #p.Cells do
            local c = p.Cells[i]
            if not c.hit then
                local sx, sy = cx + c.x * R, cy + c.y * R
                -- MEME rayon qu'au dessin : une cellule floue est peinte plus
                -- grosse, sa cible doit grossir avec elle
                local rad = c.r * R * (1 + (1 - (c.n or 0)) * 0.5)
                local d = math.Distance(mx, my, sx, sy)
                if d <= rad * 1.15 then
                    local n = c.n or def.Nettete(p, c)
                    local jugeable = n >= 0.55
                    local mieux
                    if not best then
                        mieux = true
                    elseif jugeable ~= (bestN >= 0.55) then
                        mieux = jugeable          -- le net passe devant le flou
                    else
                        mieux = d < bestD          -- a egalite, le plus proche
                    end
                    if mieux then best, bestN, bestD = c, n, d end
                end
            end
        end

        if not best then
            p:Warn("Rien sous l'objectif", 0.5, 6)
            return
        end
        if bestN < 0.55 then
            p:Warn("Image trop floue pour conclure", 0.5, 7)
            return
        end
        if not best.anom then
            p:Warn("Hematie saine", 1, 9)
            return
        end

        best.hit = true
        best.pulse = 1
        p.Found = p.Found + 1
        p.Flash = 1
        Snd("slayn/arkaia/arkaia_medical/heal_2.wav", 120, 0.7)
        if p.Found >= p.Need then
            p:Win(1 - (p.Errors / math.max(1, p.MaxErr)) * 0.5)
        end
    end,

    Paint = function(p, w, h, ox, oy)
        -- Le champ NE TREMBLE PAS avec le cadre : la secousse deplacerait ce
        -- qu'on voit sans deplacer ce qu'on clique. Seul le corps du microscope
        -- encaisse le choc, l'echantillon reste sous l'objectif.
        local cx, cy, R = Champ(w, h)
        local def = ARK_MED_MG.Games.sang
        local clock = p.Clock

        -- corps du microscope : l'oculaire (qui encaisse la secousse), puis la
        -- goutte, immobile sous la lentille
        Disc(cx + ox, cy + oy, R + S(16), C(COL_BLACK, 230))
        Ring(cx + ox, cy + oy, R + S(14), S(4), C2(COL_EDGE, 220))
        Disc(cx, cy, R, C(COL_PLASMA, 255))

        -- grain du plasma : quelques taches lentes, jamais allouées
        for i = 1, 14 do
            local a = i * 2.399 + clock * 0.05
            local rr = ((i * 37) % 100) / 100
            Grain(cx + math.cos(a) * rr * R * 0.92,
                  cy + math.sin(a) * rr * R * 0.92,
                  S(3 + (i % 3) * 2), C(COL_HEMATIE, 26))
        end

        -- cellules, des plus floues aux plus nettes (les nettes par-dessus)
        for pass = 1, 2 do
            for i = 1, #p.Cells do
                local c = p.Cells[i]
                local n = c.n or def.Nettete(p, c)
                local net_ = n > 0.5
                if (pass == 1) ~= net_ then
                    local sx, sy = cx + c.x * R, cy + c.y * R
                    local resp = 1 + math.sin(clock * 1.6 + c.sp) * 0.03
                    -- flou : plus grosse, plus pâle, sans contour
                    local rad = c.r * R * resp * (1 + (1 - n) * 0.5)
                    local a   = 40 + n * 190

                    if c.hit then
                        Disc(sx, sy, rad, C(COL_GREEN, 90 + c.pulse * 120))
                        Ring(sx, sy, rad, S(3), C2(COL_GREEN, 245))
                    else
                        -- MEME seuil que le jugement (0,55) : ce qui se voit
                        -- anormal se designe, ce qui ne se voit pas se regle
                        local base = (c.anom and n >= 0.55) and COL_ANOM or COL_HEMATIE
                        Disc(sx, sy, rad, C(base, a))
                        -- creux central de l'hematie : ce qui la rend lisible
                        if n > 0.25 then
                            Disc(sx, sy, rad * 0.52, C2(COL_PLASMA, 60 + n * 120))
                        end
                        if n > 0.6 then
                            Ring(sx, sy, rad, S(2), C(base, 120 + n * 120))
                            if c.anom then
                                -- contour herisse : la signature de l'anomalie
                                for k = 1, 8 do
                                    local aa = k * (math.pi / 4) + clock * 0.5
                                    Grain(sx + math.cos(aa) * rad * 1.12,
                                          sy + math.sin(aa) * rad * 1.12,
                                          S(2.5), C2(COL_ANOM, 90 + n * 150))
                                end
                            end
                        end
                    end
                end
            end
        end

        -- Vignette de l'oculaire : UN anneau epais. Cinq anneaux fins, c'est
        -- cinq bascules de stencil par image pour un degrade que l'oeil ne
        -- separe pas (OPTIMISATION.md : rien de gratuit dans un Paint).
        Ring(cx, cy, R, S(14), C(COL_BLACK, 90))
        if p.Flash > 0 then
            Ring(cx, cy, R + S(10), S(6), C(COL_GREEN, 200 * p.Flash))
        end

        -- ── bague de mise au point ──────────────────────────────────────────
        local bx, by, bh = cx + R + S(54), cy - R * 0.8, R * 1.6
        draw.RoundedBox(S(6), bx, by, S(14), bh, C(COL_BLACK, 200))
        for i = 0, 10 do
            local ty = by + bh * (i / 10)
            surface.SetDrawColor(C(COL_EDGE, i % 5 == 0 and 220 or 110))
            surface.DrawRect(bx - S(8), ty, S(8), 1)
        end
        local fy = by + bh * p.FocusV
        draw.RoundedBox(S(4), bx - S(6), fy - S(5), S(26), S(10), C(COL_ACCENT, 245))
        draw.SimpleText("MISE AU POINT", "ARK_MG_Small", bx + S(7), by - S(22),
            C(COL_DIM, 235), TEXT_ALIGN_CENTER)

        -- les deux libelles ne changent qu'a la valeur ENTIERE : on ne
        -- refabrique pas la chaine soixante fois par seconde pour rien
        local pct = math.Round(p.FocusV * 100)
        if pct ~= p.PctVal then
            p.PctVal, p.PctTxt = pct, pct .. " %"
        end
        draw.SimpleText(p.PctTxt, "ARK_MG_Small", bx + S(7), by + bh + S(8),
            C(COL_ACCENT, 245), TEXT_ALIGN_CENTER)

        -- ── compteur d'anomalies ────────────────────────────────────────────
        -- En BAS a gauche, sous l'oculaire : a mi-hauteur, un ecran 4:3 le
        -- faisait mordre sur le champ, et une anomalie pouvait deriver DERRIERE
        -- le panneau — introuvable, donc partie perdue sans faute du joueur.
        local px, py = S(40), h - S(122)
        draw.RoundedBox(S(6), px, py, S(300), S(92), C(COL_PANEL, 225))
        draw.SimpleText("ANOMALIES REPEREES", "ARK_MG_Small", px + S(18), py + S(14),
            C(COL_DIM, 235))
        if p.Found ~= p.FoundVal then
            p.FoundVal, p.FoundTxt = p.Found, p.Found .. " / " .. p.Need
        end
        draw.SimpleText(p.FoundTxt, "ARK_MG_Big", px + S(18), py + S(34),
            C(p.Found >= p.Need and COL_GREEN or COL_TEXT, 245))
        for i = 1, p.Need do
            local dx = px + S(180) + (i - 1) * S(26)
            Disc(dx, py + S(58), S(9), C(i <= p.Found and COL_GREEN or COL_ANOM,
                i <= p.Found and 245 or 110))
        end

        draw.SimpleText("Une cellule ne se juge que NETTE — tournez la bague.",
            "ARK_MG_Small", cx, cy + R + S(34), C(COL_DIM, 200), TEXT_ALIGN_CENTER)
    end,

    Cursor = function(_, mx, my)
        Ring(mx, my, S(11), S(2), C(COL_ACCENT, 235))
        surface.SetDrawColor(C(COL_ACCENT, 160))
        surface.DrawRect(mx - S(1), my - S(20), S(2), S(7))
        surface.DrawRect(mx - S(1), my + S(13), S(2), S(7))
        surface.DrawRect(mx - S(20), my - S(1), S(7), S(2))
        surface.DrawRect(mx + S(13), my - S(1), S(7), S(2))
    end,
})

-- ECHAP abandonne le geste. Le panneau rend le clavier au jeu (le praticien
-- doit pouvoir parler), donc la touche ne passe jamais par OnKeyCodePressed :
-- le moteur la consomme pour ouvrir le menu. On intercepte les deux chemins —
-- le menu echap maison demande ARK_EscapeCapture avant de s'ouvrir.
local function EchapMinijeu()
    if IsValid(ARK_MED_MG.Panel) then
        ARK_MED_MG.Panel:Remove()   -- OnRemove rend le verdict « aborted »
        ARK_MED_ECHAP_T = RealTime()
        return true
    end
    -- deja quitte par la touche lue en direct (geste ou operation) : on avale
    -- cet ECHAP-ci, sinon le menu du serveur s'ouvrirait derriere
    if RealTime() - (ARK_MED_ECHAP_T or -9) < 0.4 then return true end
end

hook.Add("ARK_EscapeCapture", "ARK_MED_MG_Esc", EchapMinijeu)
hook.Add("OnPauseMenuShow", "ARK_MED_MG_Esc", function()
    if EchapMinijeu() then return false end
end)

-- ----------------------------------------------------------------------------
-- Branchement : le serveur demande un geste, on lui rend le verdict
-- ----------------------------------------------------------------------------

net.Receive("ARK_MED_MG_Start", function()
    local token = net.ReadUInt(32)
    local id = net.ReadString()
    local patient = net.ReadEntity()
    local cfg = util.JSONToTable(net.ReadString() or "") or {}

    local sent = false
    ARK_MED_MG.Open(id, cfg, function(outcome, score)
        if sent then return end -- un seul verdict par jeton
        sent = true
        net.Start("ARK_MED_MG_Result")
        net.WriteUInt(token, 32)
        net.WriteString(outcome)
        net.WriteFloat(math.Clamp(score or 0, 0, 1))
        net.SendToServer()
    end)

    -- le panel meurt si le patient s'en va (meme regle que l'operation)
    local pnl = ARK_MED_MG.Panel
    if IsValid(pnl) then
        pnl.Patient = patient
        local baseThink = pnl.Think
        function pnl:Think()
            if not IsValid(self.Patient) then
                self:Remove()
                return
            end
            baseThink(self)
        end
    end
end)

net.Receive("ARK_MED_MG_Cancel", function()
    ARK_MED_MG.Close()
end)

