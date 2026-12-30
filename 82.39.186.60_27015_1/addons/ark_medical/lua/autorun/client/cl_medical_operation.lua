-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/client/cl_medical_operation.lua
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
--  ARK_MEDICAL — OPÉRATION en 3D (client) — v2 "relier les points"
--  Caméra en plongée qui se déplace de plaie en plaie. Pour chaque plaie :
--  prendre le bon outil sur le PLATEAU, puis SUTURER en reliant les points
--  par paires de part et d'autre de la plaie — le fil se tend entre les deux.
--  Spotlight sur la plaie active (le reste de l'écran s'assombrit), HUD du
--  jeu masqué. Sorties garanties : bouton QUITTER, F10 (lu en brut), ESC.
-- ============================================================================

if SERVER then return end

ARK_MEDICAL_OP = ARK_MEDICAL_OP or {}

local function ScaleH(v)
    return math.max(1, math.Round(v * (ScrH() / 1080)))
end

local function CreateFonts()
    local defs = {
        { "ARK_MEDOP_Title",  "Chinese Rocks Rg",  44 },
        { "ARK_MEDOP_Banner", "Chinese Rocks Rg",  64 },
        { "ARK_MEDOP_Sub",    "Rajdhani SemiBold", 22 },
        { "ARK_MEDOP_Side",   "Chinese Rocks Rg",  22 },
        { "ARK_MEDOP_Num",    "Chakra Petch",      24 },
        { "ARK_MEDOP_Small",  "Rajdhani SemiBold", 17 },
    }
    for _, d in ipairs(defs) do
        surface.CreateFont(d[1], {
            font = d[2], size = ScaleH(d[3]), weight = 600,
            antialias = true, extended = true,
        })
    end
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_MEDOP_Fonts", CreateFonts)

local COL_GREEN    = Color(96, 214, 130)
local COL_GREENBG  = Color(24, 72, 44, 220)
local COL_AMBER    = Color(238, 178, 62)
local COL_RED      = Color(232, 84, 84)
local COL_WOUND    = Color(140, 30, 30)
local COL_THREAD   = Color(120, 230, 160)
local COL_TEXT     = Color(236, 244, 240)
local COL_TEXT_DIM = Color(150, 170, 162)
local COL_BLACK    = Color(0, 0, 0)
local COL_WHITE    = Color(255, 255, 255)
local COL_CARD     = Color(8, 16, 13, 220)

local MAT_GLOW = Material("sprites/light_glow02_add")

local sc_a = Color(0, 0, 0, 0)
local sc_glow = Color(0, 0, 0, 0)
local function SetCol(sc, base, a)
    sc.r, sc.g, sc.b, sc.a = base.r, base.g, base.b, a or base.a
    return sc
end

local function DrawGlow(cx, cy, size, col)
    surface.SetMaterial(MAT_GLOW)
    surface.SetDrawColor(col)
    surface.DrawTexturedRect(cx - size, cy - size, size * 2, size * 2)
end

-- cercle plein (pool réutilisé) + spotlight au stencil
local CIRCLE_SEGS = 40
local UNIT = {}
for i = 1, CIRCLE_SEGS do
    local a = (i / CIRCLE_SEGS) * math.pi * 2
    UNIT[i] = { math.cos(a), math.sin(a) }
end
local POLY = {}
for i = 1, CIRCLE_SEGS do POLY[i] = { x = 0, y = 0 } end

local function DrawFilledCircle(cx, cy, r, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    for i = 1, CIRCLE_SEGS do
        POLY[i].x = cx + UNIT[i][1] * r
        POLY[i].y = cy + UNIT[i][2] * r
    end
    surface.DrawPoly(POLY)
end

-- assombrit tout l'écran SAUF un cercle autour de (cx, cy)
local function DrawSpotlight(w, h, cx, cy, radius, darkness)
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
    DrawFilledCircle(cx, cy, radius, COL_WHITE)
    render.OverrideColorWriteEnable(false, false)
    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    surface.SetDrawColor(SetCol(sc_a, COL_BLACK, darkness))
    surface.DrawRect(0, 0, w, h)
    render.SetStencilEnable(false)
    -- halo doux au bord du spot
    DrawGlow(cx, cy, radius * 1.25, SetCol(sc_glow, COL_BLACK, 90))
end

local function PlaySnd(path, pitch, vol)
    local lp = LocalPlayer()
    if IsValid(lp) then lp:EmitSound(path, 60, pitch or 100, vol or 0.55, CHAN_STATIC) end
end

local SND_STITCH = "slayn/arkaia/arkaia_medical/heal_1.wav"
local SND_OK     = "slayn/arkaia/arkaia_medical/heal_2.wav"
local SND_WIN    = "slayn/arkaia/arkaia_medical/heal_3.wav"

local TOOLS = {
    { name = "Desinfectant", col = Color(214, 168, 110) },
    { name = "Compresse",    col = Color(240, 244, 248) },
    { name = "Fil",          col = Color(96, 214, 130) },
    { name = "Pince",        col = Color(120, 160, 235) },
    { name = "Aiguille",     col = Color(238, 232, 210) },
}

local ZONE_BONES = {
    tete    = { "ValveBiped.Bip01_Head1", "ValveBiped.Bip01_Neck1" },
    -- Meme raison que cote serveur : pas d'os d'orbite. On coud sur le crane,
    -- et SANS le cou — une incision oculaire ne descend pas dans la gorge.
    oeil_g  = { "ValveBiped.Bip01_Head1" },
    oeil_d  = { "ValveBiped.Bip01_Head1" },
    bras_d  = { "ValveBiped.Bip01_R_UpperArm", "ValveBiped.Bip01_R_Forearm" },
    bras_g  = { "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_L_Forearm" },
    jambe_d = { "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf" },
    jambe_g = { "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf" },
}
local FILL_BONES = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine" }

local MAX_CONF = 80
local CONF_COLS = { Color(238, 178, 62), Color(96, 214, 130), Color(120, 160, 235),
    Color(232, 84, 84), Color(240, 244, 248) }

-- ----------------------------------------------------------------------------

function ARK_MEDICAL_OP.Close()
    if IsValid(ARK_MEDICAL_OP.Panel) then
        ARK_MEDICAL_OP.Panel:Remove()
    end
end

local function SendResult(token, outcome)
    net.Start("ARK_MED_Op_Result")
    net.WriteUInt(token, 32)
    net.WriteString(outcome)
    net.SendToServer()
end

function ARK_MEDICAL_OP.Start(token, patient, bed, cfg)
    ARK_MEDICAL_OP.Close()
    if not IsValid(patient) then
        SendResult(token, "aborted")
        return
    end

    local scrW, scrH = ScrW(), ScrH()
    local p = vgui.Create("EditablePanel")
    ARK_MEDICAL_OP.Panel = p
    p:SetSize(scrW, scrH)
    p:SetPos(0, 0)
    p:MakePopup()
    -- clavier rendu au jeu : le chirurgien parle (chat/vocal) pendant
    -- l'opération — F10 est déjà lu en direct (input.IsKeyDown), et le filtre
    -- PlayerBindPress de cl_medical_ui avale les binds parasites
    p:SetKeyboardInputEnabled(false)
    p:SetCursor("blank")
    if gui.IsGameUIVisible() then gui.HideGameUI() end

    p.Token = token
    p.Patient = patient
    p.Bed = bed
    p.Cfg = cfg
    p.Clock = 0
    p.LastReal = RealTime()
    p.Errors = 0
    p.Step = 1
    p.Phase = "tool"       -- "tool" -> "stitch" ; "done" | "failed"
    p.Shake = 0
    p.Finished = false
    p.Confetti = nil
    p.KeyWas = { [KEY_ESCAPE] = input.IsKeyDown(KEY_ESCAPE) }
    p.CamTarget = nil      -- lissé dans CalcView

    -- plaies : os réel + direction d'entaille figée + paires de points à relier
    p.Wounds = {}
    local pool = {}
    for _, b in ipairs(ZONE_BONES[cfg.zone] or FILL_BONES) do pool[#pool + 1] = b end
    for _, b in ipairs(FILL_BONES) do pool[#pool + 1] = b end
    for i = 1, cfg.steps do
        p.Wounds[i] = {
            bone = pool[((i - 1) % #pool) + 1],
            off = Vector(math.Rand(-3, 3), math.Rand(-3, 3), math.Rand(0, 5)),
            ang = math.Rand(0, math.pi),      -- orientation de l'entaille (écran)
            tool = math.random(#TOOLS),
            pairs = cfg.clicks,               -- points à relier par paire
            pairIdx = 1,                      -- paire en cours
            half = nil,                       -- côté déjà cliqué de la paire (1|2)
            threads = 0,                      -- fils posés
            done = false,
        }
    end
    p.MaxDistSqr = ((ARK_MEDICAL.Config.bed.use_distance or 110) * 2) ^ 2

    -- ------------------------------------------------------------------

    function p:Finish(outcome)
        if self.Finished then return end
        self.Finished = true
        SendResult(self.Token, outcome)
        timer.Simple(outcome == "aborted" and 0 or 2.8, function()
            if IsValid(self) then self:Remove() end
        end)
    end

    function p:OnRemove()
        if not self.Finished then
            self.Finished = true
            SendResult(self.Token, "aborted")
        end
        if ARK_MEDICAL_OP.Panel == self then ARK_MEDICAL_OP.Panel = nil end
    end

    -- position écran du CENTRE d'une plaie (os réel, matrices fraîches).
    -- ToScreen n'est juste que pendant le rendu : Paint la garde (w.scrX,
    -- w.scrY) et le clic relit cette position, celle des points affichés.
    function p:WoundScreenPos(w)
        local pat = self.Patient
        if not IsValid(pat) then return nil end
        pat:SetupBones()
        if w.boneIdx == nil then
            w.boneIdx = pat:LookupBone(w.bone) or false
        end
        local pos
        if w.boneIdx then pos = pat:GetBonePosition(w.boneIdx) end
        pos = pos or pat:WorldSpaceCenter()
        pos:Add(w.off)
        w.worldPos = w.worldPos or Vector(0, 0, 0)
        w.worldPos:Set(pos)
        local scr = pos:ToScreen()
        w.scrX, w.scrY = scr.x, scr.y
        return scr.x, scr.y, scr.visible
    end

    -- position écran d'un point de suture (paire k, côté s = 1|2)
    -- des points assez espaces pour qu'on ne pique pas le voisin
    local STEP = ScaleH(34)
    local GAP = ScaleH(28)
    function p:PointPos(w, cx, cy, k, s)
        local along = (k - (w.pairs + 1) * 0.5) * STEP
        local ca, sa = math.cos(w.ang), math.sin(w.ang)
        local px, py = -sa, ca -- perpendiculaire à l'entaille
        local side = s == 1 and -1 or 1
        return cx + ca * along + px * GAP * side,
               cy + sa * along + py * GAP * side
    end

    function p:Think()
        if gui.IsGameUIVisible() then
            gui.HideGameUI()
            self:Finish("aborted")
            if IsValid(self) then self:Remove() end
            return
        end
        -- F10 en BRUT : sortie garantie quel que soit le focus
        local f10 = input.IsKeyDown(KEY_F10)
        if f10 and not self.KeyWas[KEY_F10] and not self.Finished then
            self.KeyWas[KEY_F10] = true
            self:Finish("aborted")
            if IsValid(self) then self:Remove() end
            return
        end
        self.KeyWas[KEY_F10] = f10
        -- ECHAP lu en direct, en filet des crochets (EchapOperation)
        local esc = input.IsKeyDown(KEY_ESCAPE)
        if esc and not self.KeyWas[KEY_ESCAPE] and not self.Finished then
            self.KeyWas[KEY_ESCAPE] = true
            ARK_MED_ECHAP_T = RealTime()
            self:Finish("aborted")
            if IsValid(self) then self:Remove() end
            return
        end
        self.KeyWas[KEY_ESCAPE] = esc

        local now = RealTime()
        local dt = math.min(now - self.LastReal, 0.1)
        self.LastReal = now
        self.Clock = self.Clock + dt
        self.Shake = math.max(0, self.Shake - self.Shake * dt * 9)

        if not self.Finished then
            local lp = LocalPlayer()
            local bedLost = IsValid(self.Bed)
                and self.Bed:GetNWEntity("ArkMed_Patient") ~= self.Patient
            if not IsValid(self.Patient) or not IsValid(lp) or bedLost
                or lp:GetPos():DistToSqr(self.Patient:GetPos()) > self.MaxDistSqr
                or (self.Cfg.ttl and self.Clock > self.Cfg.ttl) then
                self:Finish("aborted")
                if IsValid(self) then self:Remove() end
                return
            end
        end

        if self.Confetti then
            for _, c in ipairs(self.Confetti) do
                c.y = c.y + c.vy * dt
                c.x = c.x + c.vx * dt
                c.r = c.r + c.vr * dt
                c.vy = c.vy + 260 * dt
            end
        end
    end

    -- ------------------------------------------------------------------
    -- Interactions
    -- ------------------------------------------------------------------

    local function toolRect(self, i)
        local size = ScaleH(50)
        local x = self:GetWide() - ScaleH(92)
        local y = self:GetTall() * 0.32 + (i - 1) * (size + ScaleH(14))
        return x, y, size
    end

    local function quitRect(self)
        return ScaleH(24), ScaleH(24), ScaleH(150), ScaleH(40)
    end

    -- weight : 1 = faute franche (piqûre à côté, mauvais outil, mauvais point)
    --          0.5 = point posé de travers (accepté, mais la main tremble)
    function p:AddError(msg, weight, bx, by)
        self.Errors = self.Errors + (weight or 1)
        self.Shake = ScaleH((weight or 1) >= 1 and 9 or 5)
        self.ErrMsg = msg
        self.ErrClock = self.Clock
        PlaySnd("buttons/button10.wav", (weight or 1) >= 1 and 90 or 120, 0.6)
        -- la peau saigne là où l'aiguille a dérapé (visuel local, pooled)
        if bx then
            self.Blood = self.Blood or {}
            if #self.Blood >= 14 then table.remove(self.Blood, 1) end
            self.Blood[#self.Blood + 1] = { x = bx, y = by, t = self.Clock,
                r = ScaleH(4 + math.random(0, 5)), a = math.Rand(0, math.pi * 2) }
        end
        if self.Errors >= self.Cfg.maxErr then
            self.Phase = "failed"
            PlaySnd("buttons/button10.wav", 60, 0.8)
            self:Finish("fail")
        end
    end

    function p:Complete()
        self.Phase = "done"
        PlaySnd(SND_WIN, 100, 1)
        self.Confetti = {}
        local w2, h2 = self:GetWide(), self:GetTall()
        for i = 1, MAX_CONF do
            self.Confetti[i] = {
                x = math.Rand(0, w2), y = math.Rand(-h2 * 0.4, 0),
                vx = math.Rand(-40, 40), vy = math.Rand(30, 140),
                r = math.Rand(0, 360), vr = math.Rand(-180, 180),
                size = math.Rand(3, 7) * (ScrH() / 1080),
                col = CONF_COLS[(i % #CONF_COLS) + 1],
            }
        end
        self:Finish("success")
    end

    function p:OnMousePressed(mc)
        if mc ~= MOUSE_LEFT or self.Finished then return end
        local mx, my = self:CursorPos()

        -- bouton QUITTER
        local qx, qy, qw, qh = quitRect(self)
        if mx >= qx and mx <= qx + qw and my >= qy and my <= qy + qh then
            self:Finish("aborted")
            self:Remove()
            return
        end

        local w = self.Wounds[self.Step]
        if not w then return end

        -- plateau
        for i = 1, #TOOLS do
            local tx, ty, ts = toolRect(self, i)
            if mx >= tx - ScaleH(6) and mx <= tx + ts + ScaleH(6)
                and my >= ty - ScaleH(6) and my <= ty + ts + ScaleH(6) then
                if self.Phase == "tool" then
                    if i == w.tool then
                        self.Phase = "stitch"
                        PlaySnd("buttons/button14.wav", 130, 0.5)
                    else
                        self:AddError("Mauvais outil !")
                    end
                end
                return
            end
        end

        if self.Phase ~= "stitch" then
            return -- phase outil : cliquer ailleurs ne punit pas
        end

        -- points de suture : relier la paire en cours. La piqûre est jugée à
        -- la PRÉCISION — plein centre = point net, bord = point de travers
        -- (accepté mais compté), à côté = aiguille dans la chair.
        -- hors rendu, ToScreen suit la dernière vue calculée, pas l'écran :
        -- on juge sur la position de la dernière image affichée
        local cx, cy = w.scrX, w.scrY
        if not cx then return end
        local exactR  = ScaleH(14) -- piqûre nette
        local sloppyR = ScaleH(26) -- piqûre acceptée mais mal placée

        local function Stitch(s, sloppy, px, py)
            if w.half == nil then
                w.half = s
                w.halfSloppy = sloppy
                w.halfX, w.halfY = px, py
                PlaySnd(SND_STITCH, sloppy and 88 or 100, 0.8)
            elseif w.half ~= s then
                -- paire reliée : le fil se tend
                local wasSloppy = w.halfSloppy or sloppy
                w.half, w.halfSloppy = nil, nil
                w.threads = w.threads + 1
                w.pairIdx = w.pairIdx + 1
                w.sloppy = w.sloppy or {}
                w.sloppy[w.threads] = wasSloppy or nil -- fil dessiné de travers
                PlaySnd(SND_STITCH, (wasSloppy and 95 or 115) + w.threads * 8, 0.9)
                if wasSloppy then
                    self:AddError("Point mal place...", 0.5, px, py)
                    if self.Finished then return end
                end
                if w.threads >= w.pairs then
                    w.done = true
                    PlaySnd(SND_OK, 105, 0.95)
                    if self.Step >= self.Cfg.steps then
                        self:Complete()
                    else
                        self.Step = self.Step + 1
                        self.Phase = "tool"
                    end
                end
            else
                -- re-piquer le même bord : l'aiguille repasse au même endroit
                self:AddError("Meme cote : reliez l'autre bord !", 0.5, px, py)
            end
        end

        -- 1) la paire EN COURS, jugée à la distance
        for s = 1, 2 do
            local px, py = self:PointPos(w, cx, cy, w.pairIdx, s)
            local d = math.Distance(mx, my, px, py)
            if d <= sloppyR then
                Stitch(s, d > exactR, px, py)
                return
            end
        end

        -- 2) un point d'une AUTRE paire : on coud dans le désordre
        for k = 1, w.pairs do
            if k ~= w.pairIdx then
                for s = 1, 2 do
                    local px, py = self:PointPos(w, cx, cy, k, s)
                    if math.Distance(mx, my, px, py) <= sloppyR then
                        self:AddError("Pas ce point-la !", 1, mx, my)
                        return
                    end
                end
            end
        end

        -- 3) clic dans le champ opératoire, sur aucun point : piqûre à côté.
        --    Hors du spot (plateau, décor), on ne punit pas — ce n'est pas
        --    le corps du patient.
        if math.Distance(mx, my, cx, cy) <= ScaleH(190) then
            self:AddError("Vous piquez a cote !", 0.5, mx, my)
        end
    end

    function p:OnKeyCodePressed(key)
        if key == KEY_F10 and not self.Finished then
            self:Finish("aborted")
            self:Remove()
        end
    end

    -- ------------------------------------------------------------------
    -- Rendu
    -- ------------------------------------------------------------------

    function p:Paint(w, h)
        local clock = self.Clock
        local ox = self.Shake > 0.4 and math.Rand(-1, 1) * self.Shake or 0
        local oy = self.Shake > 0.4 and math.Rand(-1, 1) * self.Shake or 0

        local wcur = self.Wounds[self.Step]
        local cx, cy
        if wcur and not self.Finished then
            cx, cy = self:WoundScreenPos(wcur)
        end

        -- spotlight : tout s'assombrit sauf la plaie active
        if cx then
            DrawSpotlight(w, h, cx + ox, cy + oy, ScaleH(190), 175)
        elseif not self.Finished then
            surface.SetDrawColor(SetCol(sc_a, COL_BLACK, 120))
            surface.DrawRect(0, 0, w, h)
        end

        -- fils déjà posés (toutes plaies visibles, discret hors spot)
        for i, wd in ipairs(self.Wounds) do
            local bx, by = self:WoundScreenPos(wd)
            if bx then
                bx, by = bx + ox, by + oy
                -- entaille : trait sombre
                if not wd.done then
                    local half = (wd.pairs + 0.5) * ScaleH(15)
                    local ca, sa = math.cos(wd.ang), math.sin(wd.ang)
                    surface.SetDrawColor(SetCol(sc_a, COL_WOUND, i == self.Step and 235 or 120))
                    for t = -1, 1, 0.34 do
                        surface.DrawLine(bx - ca * half, by - sa * half + t,
                            bx + ca * half, by + sa * half + t)
                    end
                end
                -- fils posés : vert net, ou jaune de travers si le point a
                -- été mal placé (la couture se voit)
                local nDrawn = wd.done and wd.pairs or wd.threads
                for k = 1, nDrawn do
                    local x1, y1 = self:PointPos(wd, bx, by, k, 1)
                    local x2, y2 = self:PointPos(wd, bx, by, k, 2)
                    local bad = wd.sloppy and wd.sloppy[k]
                    surface.SetDrawColor(SetCol(sc_a, bad and COL_AMBER or COL_THREAD,
                        wd.done and 160 or 235))
                    local sk = bad and ScaleH(5) or 0 -- fil qui part de travers
                    surface.DrawLine(x1, y1 - sk, x2, y2 + sk)
                    surface.DrawLine(x1, y1 + 1 - sk, x2, y2 + 1 + sk)
                end
                if wd.done then
                    draw.SimpleText("✓", "ARK_MEDOP_Num", bx, by - ScaleH(30),
                        COL_GREEN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end

        -- gouttes de sang laissées par les piqûres ratées (s'estompent)
        if self.Blood then
            for _, b in ipairs(self.Blood) do
                local age = clock - b.t
                local a = math.Clamp(1 - age / 14, 0, 1)
                if a > 0 then
                    DrawFilledCircle(b.x + ox, b.y + oy, b.r, SetCol(sc_a, COL_WOUND, 220 * a))
                    -- coulure
                    surface.SetDrawColor(SetCol(sc_a, COL_WOUND, 160 * a))
                    surface.DrawRect(b.x + ox - 1, b.y + oy, 2, b.r * (1 + age * 0.8))
                end
            end
        end

        -- points de la plaie active
        if cx and self.Phase == "stitch" then
            cx, cy = cx + ox, cy + oy
            for k = wcur.pairIdx, wcur.pairs do
                for s = 1, 2 do
                    local px, py = self:PointPos(wcur, cx, cy, k, s)
                    local active = k == wcur.pairIdx
                    local picked = active and wcur.half == s
                    local col = picked and COL_GREEN or (active and COL_AMBER or COL_TEXT_DIM)
                    local pu = active and (1 + 0.15 * math.sin(clock * 7)) or 1
                    if active then
                        DrawGlow(px, py, ScaleH(20), SetCol(sc_glow, col, 120))
                        -- couronne de tolérance : dedans = point net, dehors =
                        -- point de travers. Le joueur VOIT où viser.
                        surface.DrawCircle(px, py, ScaleH(14), SetCol(sc_a, COL_WHITE, 90))
                        surface.DrawCircle(px, py, ScaleH(26), SetCol(sc_a, COL_RED, 70))
                    end
                    DrawFilledCircle(px, py, ScaleH(7) * pu, SetCol(sc_a, col, active and 255 or 140))
                    DrawFilledCircle(px, py, ScaleH(3), COL_WHITE)
                end
            end
            -- fil en attente : du point choisi vers le curseur
            if wcur.half then
                local px, py = self:PointPos(wcur, cx, cy, wcur.pairIdx, wcur.half)
                local mx, my = self:CursorPos()
                surface.SetDrawColor(SetCol(sc_a, COL_THREAD, 200))
                surface.DrawLine(px, py, mx, my)
            end
        end

        -- ------------------------------------------------------------------
        -- interface (par-dessus le spotlight)
        -- ------------------------------------------------------------------

        -- header compact
        draw.SimpleText("OPÉRATION", "ARK_MEDOP_Title", w * 0.5, ScaleH(22),
            COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        local pill = (self.Cfg.act or "") .. "  ·  " .. (self.Cfg.inj or "")
        surface.SetFont("ARK_MEDOP_Sub")
        local pw2 = surface.GetTextSize(pill)
        draw.RoundedBox(ScaleH(12), w * 0.5 - pw2 * 0.5 - ScaleH(14), ScaleH(72),
            pw2 + ScaleH(28), ScaleH(28), COL_GREENBG)
        draw.SimpleText(pill, "ARK_MEDOP_Sub", w * 0.5, ScaleH(86),
            COL_GREEN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- bouton QUITTER
        do
            local qx, qy, qw, qh = quitRect(self)
            local mx, my = self:CursorPos()
            local hov = mx >= qx and mx <= qx + qw and my >= qy and my <= qy + qh
            draw.RoundedBox(ScaleH(6), qx, qy, qw, qh, SetCol(sc_a, hov and COL_RED or COL_CARD, 235))
            draw.SimpleText("QUITTER  (F10)", "ARK_MEDOP_Small", qx + qw * 0.5, qy + qh * 0.5,
                hov and COL_WHITE or COL_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- compteurs (haut droite)
        local rx = w - ScaleH(92) + ScaleH(25)
        draw.SimpleText(math.min(self.Step, self.Cfg.steps) .. " / " .. self.Cfg.steps,
            "ARK_MEDOP_Num", rx, ScaleH(30), COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(string.format("ERREURS %.1f / %d", self.Errors, self.Cfg.maxErr),
            "ARK_MEDOP_Small", rx, ScaleH(58),
            self.Errors > 0 and COL_RED or COL_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        -- plateau
        draw.SimpleText("PLATEAU", "ARK_MEDOP_Side", rx, h * 0.32 - ScaleH(28),
            COL_GREEN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        for i = 1, #TOOLS do
            local tx, ty, ts = toolRect(self, i)
            local t = TOOLS[i]
            local needed = self.Phase == "tool" and wcur and not self.Finished and wcur.tool == i
            local pu = needed and (1 + 0.10 * math.sin(clock * 7)) or 1
            local ccx, ccy = tx + ts * 0.5, ty + ts * 0.5
            if needed then
                DrawGlow(ccx, ccy, ts * 1.1, SetCol(sc_glow, t.col, 130))
            end
            draw.RoundedBox(ScaleH(8), tx, ty, ts, ts, COL_CARD)
            surface.SetDrawColor(SetCol(sc_a, needed and COL_WHITE or COL_TEXT_DIM, needed and 255 or 110))
            surface.DrawOutlinedRect(tx, ty, ts, ts, 1)
            draw.NoTexture()
            surface.SetDrawColor(t.col)
            local hs = ts * 0.30 * pu
            surface.DrawTexturedRectRotated(ccx, ccy, hs * 2, hs * 2, 45)
        end

        -- consigne
        if not self.Finished then
            local hint = self.Phase == "tool"
                and "Prenez le bon outil sur le plateau"
                or "Reliez les points deux par deux pour refermer la plaie"
            draw.SimpleText(hint, "ARK_MEDOP_Sub", w * 0.5, h - ScaleH(42),
                COL_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if self.ErrMsg and clock - (self.ErrClock or 0) < 1.6 then
            draw.SimpleText(self.ErrMsg, "ARK_MEDOP_Sub", w * 0.5 + ox, h * 0.74 + oy,
                COL_RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- bannières de fin
        if self.Phase == "done" then
            draw.SimpleText("OPÉRATION RÉUSSIE !", "ARK_MEDOP_Banner", w * 0.5, h * 0.40,
                COL_GREEN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(self.Errors == 0 and "Mains d'acier — aucune erreur !"
                    or ("Belle intervention — " .. self.Errors .. " erreur(s)"),
                "ARK_MEDOP_Sub", w * 0.5, h * 0.40 + ScaleH(52),
                COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif self.Phase == "failed" then
            draw.SimpleText("OPÉRATION RATÉE", "ARK_MEDOP_Banner", w * 0.5, h * 0.40,
                COL_RED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Trop d'erreurs — le patient a besoin de repos.",
                "ARK_MEDOP_Sub", w * 0.5, h * 0.40 + ScaleH(52),
                COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if self.Confetti then
            for _, c in ipairs(self.Confetti) do
                surface.SetDrawColor(c.col)
                draw.NoTexture()
                surface.DrawTexturedRectRotated(c.x, c.y, c.size, c.size * 1.6, c.r)
            end
        end

        -- curseur aiguille
        if not self.Finished then
            local mx, my = self:CursorPos()
            DrawGlow(mx, my, ScaleH(16), SetCol(sc_glow, COL_WHITE, 70))
            surface.SetDrawColor(COL_WHITE)
            surface.DrawLine(mx - ScaleH(9), my + ScaleH(9), mx + ScaleH(6), my - ScaleH(6))
            surface.DrawRect(mx + ScaleH(5), my - ScaleH(7), ScaleH(3), ScaleH(3))
        end
    end

    PlaySnd("buttons/button9.wav", 120, 0.4)
    return p
end

-- ----------------------------------------------------------------------------
-- Caméra : plongée qui SUIT la plaie active (lissée), au-dessus du lit
-- ----------------------------------------------------------------------------

local camTarget = Vector(0, 0, 0)
local camInit = false

hook.Add("CalcView", "ARK_MEDOP_Camera", function(_, _, _, fov)
    local p = ARK_MEDICAL_OP.Panel
    if not IsValid(p) or not IsValid(p.Patient) then
        camInit = false
        return
    end
    local pat = p.Patient
    local base = IsValid(p.Bed) and p.Bed or pat
    local t = RealTime()

    -- cible : la plaie active si connue, sinon le torse
    local wcur = p.Wounds and p.Wounds[p.Step]
    local want = (wcur and wcur.worldPos) or pat:WorldSpaceCenter()
    if not camInit then
        camTarget:Set(want)
        camInit = true
    else
        camTarget:Set(LerpVector(math.min(FrameTime() * 4, 1), camTarget, want))
    end

    local camPos = camTarget
        + base:GetRight() * (46 + math.sin(t * 0.25) * 4)
        + base:GetForward() * (12 + math.sin(t * 0.2) * 3)
    camPos.z = camTarget.z + 72 + math.sin(t * 0.4) * 2

    local tr = util.TraceLine({ start = camTarget, endpos = camPos, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then camPos = tr.HitPos + tr.HitNormal * 6 end

    return { origin = camPos, angles = (camTarget - camPos):Angle(), fov = fov * 0.8, drawviewer = true }
end)

-- HUD du jeu masqué pendant l'opération (même mécanisme que le blackscreen)
hook.Add("HUDShouldDraw", "ARK_MEDOP_HideHUD", function()
    if IsValid(ARK_MEDICAL_OP.Panel) then return false end
end)
hook.Add("HUDDrawTargetID", "ARK_MEDOP_HideTargetID", function()
    if IsValid(ARK_MEDICAL_OP.Panel) then return false end
end)

-- ECHAP sort de l'operation. Deux portes, parce qu'une seule ne suffit pas :
--   * OnPauseMenuShow, quand le moteur nous laisse le voir ;
--   * ARK_EscapeCapture, que le menu echap maison interroge avant de s'ouvrir —
--     il est enregistre avant nous et renvoie false sur tous ses chemins, donc
--     sans cette demande explicite la chaine s'arretait chez lui.
local function EchapOperation()
    if IsValid(ARK_MEDICAL_OP.Panel) then
        ARK_MEDICAL_OP.Close()
        ARK_MED_ECHAP_T = RealTime()
        return true
    end
    -- deja quittee par la touche lue en direct : on avale cet ECHAP-ci
    if RealTime() - (ARK_MED_ECHAP_T or -9) < 0.4 then return true end
end

hook.Add("ARK_EscapeCapture", "ARK_MEDOP_Esc", EchapOperation)
hook.Add("OnPauseMenuShow", "ARK_MEDOP_Esc", function()
    if EchapOperation() then return false end
end)

net.Receive("ARK_MED_Op_Cancel", function()
    local token = net.ReadUInt(32)
    local p = ARK_MEDICAL_OP.Panel
    if IsValid(p) and p.Token == token then
        p.Finished = true
        p:Remove()
    end
end)

net.Receive("ARK_MED_Op_Start", function()
    local token = net.ReadUInt(32)
    local patient = net.ReadEntity()
    local bed = net.ReadEntity()
    local cfg = util.JSONToTable(net.ReadString()) or {}
    cfg.steps = math.Clamp(tonumber(cfg.steps) or 5, 1, 10)
    cfg.clicks = math.Clamp(tonumber(cfg.clicks) or 3, 1, 6)
    cfg.maxErr = math.Clamp(tonumber(cfg.maxErr) or 3, 1, 10)
    ARK_MEDICAL_OP.Start(token, patient, bed, cfg)
end)

