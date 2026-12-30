-- oink.industries
-- lua source: addons/ark_chess/lua/ark_chess/cl_chess_board.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Plateau côté client : coffret, coussins, bacs, cases lumineuses, marqueur d'échec et pièces sont des modèles
-- CLIENT (aucune entité de plus côté serveur). Aucun dessin d'effet : uniquement des modèles et leurs
-- positions. Les modèles et les cotes viennent de sh_chess_config.lua (contenu : models/ et materials/ de l'addon).
--
-- Chaque table proche (moins de 1500 u) a un « décor » créé à la demande et détruit quand la
-- table disparaît, s'éloigne, ou que son entité n'est plus valide (minuterie de ménage).
--
-- Pièces prises : elles rapetissent et partent dans le bac du joueur qui les a prises (voir sh_chess_diff.lua).
-- Alpha d'une entité : n'agit que si RENDERMODE_TRANSCOLOR est posé AVANT SetColor (cases et marqueur).

ArkChess = ArkChess or {}
ArkChess.Client = ArkChess.Client or {}
local K = ArkChess.Client
local C = ArkChess.Config
local ST = ArkChess.STATE
local DF = ArkChess.Diff

local Board = K.Board or {}
K.Board = Board
Board.ByEnt = Board.ByEnt or {}

local PIECE_TYPE = { P = 1, N = 2, B = 3, R = 4, Q = 5, K = 6 }
local KIND_INDEX = { last = 0, selected = 1, move = 2, capture = 3, hover = 4 }

-- couleurs créées une fois (jamais de Color() dans une boucle d'affichage)
local COL_FREE = Color(C.Seats.FreeTint, C.Seats.FreeTint, C.Seats.FreeTint, 255)
local COL_USED = Color(255, 255, 255, 255)
local ALPHA = {}
local function alphaColor(a)
    local c = ALPHA[a]
    if not c then
        c = Color(255, 255, 255, a)
        ALPHA[a] = c
    end
    return c
end

local VEC = Vector(0, 0, 0)
local ANG = Angle(0, 0, 0)

-- Registre des modèles clients vivants : sert à prouver qu'aucun n'est oublié (banc : LiveCount() doit revenir à 0)
Board.Registry = Board.Registry or {}
function Board.LiveCount()
    local n = 0
    for cs in pairs(Board.Registry) do
        if IsValid(cs) then n = n + 1 else Board.Registry[cs] = nil end
    end
    return n
end

-- ---------------------------------------------------------------------------
-- Modèles clients
-- ---------------------------------------------------------------------------
local function newModel(path, renderGroup)
    local cs = ClientsideModel(path, renderGroup or RENDERGROUP_OPAQUE)
    if not IsValid(cs) then return nil end
    cs:DrawShadow(false)
    cs.ArkChessProp = true
    Board.Registry[cs] = true
    return cs
end

local function destroy(cs)
    if cs then Board.Registry[cs] = nil end
    if cs and IsValid(cs) then cs:Remove() end
end

-- Pose un modèle : (x, y, z) dans le repère de la table, lacet « yaw » (ajouté à l'angle de la table), échelle « s »,
-- le tout multiplié par k (croissance de la table à l'invocation).
local function place(cs, ent, ea, k, x, y, z, yaw, s)
    if not cs or not IsValid(cs) then return end
    s = s * k
    if s < 0.02 then s = 0.02 end
    if cs.ArkScale ~= s then
        cs.ArkScale = s
        cs:SetModelScale(s, 0)
    end
    VEC.x, VEC.y, VEC.z = x * k, y * k, z * k
    cs:SetPos(ent:LocalToWorld(VEC))
    ANG.p, ANG.y, ANG.r = ea.p, ea.y + yaw, ea.r
    cs:SetAngles(ANG)
end

local function setAlpha(cs, h, a)
    if h.alpha ~= a then
        h.alpha = a
        cs:SetColor(alphaColor(a))
    end
end

-- ---------------------------------------------------------------------------
-- Décor d'une table
-- ---------------------------------------------------------------------------
local Deco = {}
Deco.__index = Deco

local function easeOut(t) local u = 1 - t return 1 - u * u * u end

function Board.Create(ent)
    local d = setmetatable({
        ent = ent, pieces = {}, anims = {}, cur = string.rep(".", 64), props = {},
        hlActive = {}, hlPool = {}, hlFrame = 0, trays = { {}, {} }, trayAll = {},
    }, Deco)
    d.k = -1
    d.layoutSeat = -1
    Board.ByEnt[ent] = d
    Board.StartPrune()
    d:BuildStatic()
    return d
end

function Deco:BuildStatic()
    local M = C.Models
    local function add(path)
        local cs = newModel(path)
        if cs then self.props[#self.props + 1] = cs end
        return cs
    end
    self.board = add(M.Board)                       -- coffret + damier
    self.cushions = {}
    self.trayModels = {}
    for i = 1, 2 do
        local cs = add(M.Cushion)
        if cs then
            cs:SetSkin(C.Seats[i].skin or 0)
            self.cushions[i] = cs
        end
        self.trayModels[i] = add(M.Tray)
    end
    self.ang = self.ent:GetAngles()
    self:LayoutStatic(1)
end

function Deco:LayoutStatic(k)
    local ent, ea = self.ent, self.ang
    local B = C.Board
    place(self.board, ent, ea, k, B.Center[1], B.Center[2], B.Center[3], 0, 1)
    for i = 1, 2 do
        local sd, tr = C.Seats[i], C.Trays[i]
        place(self.cushions[i], ent, ea, k, sd.pos[1], sd.pos[2], 0, sd.yaw, 1)
        place(self.trayModels[i], ent, ea, k, tr.pos[1], tr.pos[2], tr.pos[3], tr.yaw, 1)
    end
end

-- ---------------------------------------------------------------------------
-- Pièces
-- ---------------------------------------------------------------------------
function Deco:WhiteSeat() return self.layoutSeat > 0 and self.layoutSeat or 1 end

function Deco:NewPiece(ch)
    local white = DF.IsWhite(ch)
    local t = PIECE_TYPE[string.upper(ch)] or 1
    local def = C.Pieces.Types[t]
    local cs = newModel(def.model)
    if cs then
        cs:SetSkin(white and C.Pieces.Skin.white or C.Pieces.Skin.black)
        if self.lointain then cs:SetNoDraw(true) end          -- née pendant que la table est vue de loin
    end
    return { cs = cs, ch = ch, type = t, w = def.r * 2, h = def.h, s = 1, lift = 0, liftTarget = 0, white = white }
end

function Deco:PlaceEntry(e, k)
    local yaw = C.Seats[DF.OwnerSeat(e.ch, self:WhiteSeat())].yaw       -- chaque pièce regarde l'adversaire
    place(e.cs, self.ent, self.ang, k, e.x, e.y, e.z + e.lift + (e.arc or 0), yaw, e.s)
end

function Deco:SquarePos(sq)
    return ArkChess.SquareToLocal(sq, self:WhiteSeat())
end

-- Une animation : { e, fx, fy, fz, tx, ty, tz, s0, s1, t0, dur, arc, onEnd }
local function stepAnim(self, a, now)
    local e = a.e
    local t = (now - a.t0) / a.dur
    if t >= 1 then
        e.x, e.y = a.tx, a.ty
        if a.tz then e.z = a.tz end
        if a.s1 then e.s = a.s1 end
        e.arc = 0
        if a.onEnd then a.onEnd(self, e) end
        return true
    end
    local u = easeOut(math.max(t, 0))
    e.x = a.fx + (a.tx - a.fx) * u
    e.y = a.fy + (a.ty - a.fy) * u
    if a.tz then e.z = a.fz + (a.tz - a.fz) * math.max(t, 0) end      -- descente régulière : l'arc passe au-dessus du rebord
    if a.s1 then e.s = a.s0 + (a.s1 - a.s0) * u end
    e.arc = math.sin(math.pi * math.max(t, 0)) * a.arc
    return false
end

-- Promotion : à l'arrivée, le pion est remplacé par la pièce choisie (petite apparition)
local function promote(self, e)
    local ch = e.promoteTo
    if not ch then return end
    e.promoteTo = nil
    local ne = self:NewPiece(ch)
    destroy(e.cs)
    e.cs, e.ch, e.type, e.w, e.h, e.white = ne.cs, ne.ch, ne.type, ne.w, ne.h, ne.white
    e.s = 0
    e.appear = CurTime()
    self.dirty = true
end

Deco.PromoteEntry = promote       -- utilisée aussi par le geste de la main (cl_chess_hands.lua)

-- Bac du siège « seat » : place libre suivante
function Deco:TraySlot(seat, index)
    local slots = C.Trays.Slots
    local sl = slots[math.min(index, #slots)]
    local tr = C.Trays[seat]
    return tr.pos[1] + sl[1], tr.pos[2] + sl[2], C.Trays.FloorZ
end

function Deco:AddToTray(e, seat, animate)
    local list = self.trays[seat]
    local x, y, z = self:TraySlot(seat, #list + 1)
    list[#list + 1] = e
    self.trayAll[#self.trayAll + 1] = e
    e.tray = seat
    e.lift, e.liftTarget = 0, 0
    if animate then
        self.anims[#self.anims + 1] = { e = e, fx = e.x, fy = e.y, fz = e.z, tx = x, ty = y, tz = z, s0 = e.s, s1 = C.Trays.PieceScale,
            t0 = CurTime(), dur = C.Board.CaptureTime, arc = C.Board.CaptureArc, son = "bac" }
    else
        e.x, e.y, e.z, e.s = x, y, z, C.Trays.PieceScale
    end
    self.dirty = true
end

function Deco:ClearTrays()
    for _, e in ipairs(self.trayAll) do destroy(e.cs) end
    self.trayAll = {}
    self.trays = { {}, {} }
end

-- Bacs reconstruits d'après le matériel restant (table rejointe en cours de partie)
function Deco:RebuildTrays(board)
    self:ClearTrays()
    local ws = self:WhiteSeat()
    local cap = DF.CapturedFromMaterial(board)
    for _, list in ipairs({ cap.white, cap.black }) do
        for _, ch in ipairs(list) do
            local e = self:NewPiece(ch)
            self:AddToTray(e, DF.CapturerSeat(ch, ws), false)
        end
    end
end

-- Met à jour la représentation vers la chaîne de plateau (64 caractères) : déplacements, prises, promotions animés.
function Deco:SetBoard(newStr)
    local old = self.cur
    if newStr == old or #newStr ~= 64 then return end       -- chaîne pas encore reçue : on attend
    local first = not self.initialized
    self.initialized = true
    if K.Hands then K.Hands.Finish(self) end                 -- un geste encore en cours s'achève aussitôt : le plateau reste exact
    local reset = (not first) and newStr == DF.START and old ~= DF.START          -- nouvelle partie (revanche)
    local plan = DF.Plan(old, newStr)
    local ws = self:WhiteSeat()
    -- on retire d'abord toutes les pièces qui quittent leur case, puis on pose celles qui arrivent
    for _, m in ipairs(plan.moves) do m.entry = self.pieces[m.from] self.pieces[m.from] = nil end
    for _, c in ipairs(plan.captured) do c.entry = self.pieces[c.sq] self.pieces[c.sq] = nil end
    local moveJobs, capJobs = {}, {}
    for _, m in ipairs(plan.moves) do
        local x, y, z = self:SquarePos(m.to)
        local e = m.entry
        if e and not first then
            self.pieces[m.to] = e
            local fx, fy = self:SquarePos(m.from)
            e.x, e.y, e.z = fx, fy, z
            moveJobs[#moveJobs + 1] = { e = e, from = m.from, to = m.to, fx = fx, fy = fy, tx = x, ty = y, promo = m.promo,
                anim = { e = e, fx = fx, fy = fy, tx = x, ty = y, t0 = 0, dur = C.Board.MoveTime,
                    arc = C.Board.ArcHeight * ((e.type == 2) and 1.6 or 1), onEnd = promote } }
        else
            local ne = self:NewPiece(m.promo or m.ch)
            ne.x, ne.y, ne.z = x, y, z
            if e then destroy(e.cs) end
            self.pieces[m.to] = ne
        end
    end
    for _, a in ipairs(plan.appear) do
        local x, y, z = self:SquarePos(a.sq)
        local e = self:NewPiece(a.ch)
        e.x, e.y, e.z = x, y, z
        if not first then e.s = 0 e.appear = CurTime() end
        self.pieces[a.sq] = e
    end
    for _, c in ipairs(plan.captured) do
        local e = c.entry
        if e then
            if first or reset then
                destroy(e.cs)
            else
                local fx, fy, fz = self:SquarePos(c.sq)
                capJobs[#capJobs + 1] = { e = e, seat = DF.CapturerSeat(c.ch, ws), sq = c.sq, fx = fx, fy = fy, fz = fz }
            end
        end
    end
    -- la main du joueur qui joue prend les pièces et les déplace ; sans geste possible : animation directe (comme avant)
    local handled = false
    if #moveJobs > 0 and not self.lointain and K.Hands and K.Hands.Take then handled = K.Hands.Take(self, moveJobs, capJobs, ws) end
    if not handled then
        local now = CurTime()
        for _, mj in ipairs(moveJobs) do
            if mj.promo then mj.e.promoteTo = mj.promo end
            -- revanche (toutes les pieces rentrent) : pas une rafale de clics
            if not reset and #moveJobs <= 2 then mj.anim.son = (#capJobs > 0) and "prise" or "coup" end
            mj.anim.t0 = now
            self.anims[#self.anims + 1] = mj.anim
        end
        for _, cj in ipairs(capJobs) do self:AddToTray(cj.e, cj.seat, true) end
    end
    if first then self:RebuildTrays(newStr) elseif reset then self:ClearTrays() end
    self.cur = newStr
    self.dirty = true
end

-- Recalcule toutes les positions (orientation du plateau ou croissance de la table changées)
function Deco:RelayoutAll()
    if K.Hands then K.Hands.Finish(self) end
    for i = #self.anims, 1, -1 do                 -- les animations en cours se terminent aussitôt
        local a = self.anims[i]
        a.t0 = -1e9
        stepAnim(self, a, 0)
        table.remove(self.anims, i)
    end
    for sq, e in pairs(self.pieces) do
        local x, y, z = self:SquarePos(sq)
        e.x, e.y, e.z = x, y, z
    end
    self.dirty = true
end

-- ---------------------------------------------------------------------------
-- Surbrillances : cases (une peau par usage) et marqueur d'échec ; alpha par SetColor sous RENDERMODE_TRANSCOLOR
-- ---------------------------------------------------------------------------
function Deco:HlBegin()
    self.hlFrame = self.hlFrame + 1
    self.markerFrame = nil
end

local function newHlModel(path)
    local cs = newModel(path, RENDERGROUP_TRANSLUCENT)
    if cs then cs:SetRenderMode(RENDERMODE_TRANSCOLOR) end      -- AVANT tout SetColor : sinon l'alpha est ignoré
    return cs
end

function Deco:HlAdd(sq, kind)
    if not sq or sq < 0 or sq > 63 then return end
    local key = sq * 8 + KIND_INDEX[kind]
    local h = self.hlActive[key]
    if not h then
        h = table.remove(self.hlPool)
        if not h then
            local cs = newHlModel(C.Models.Square)
            if not cs then return end
            h = { cs = cs }
        end
        if not IsValid(h.cs) then return end
        h.cs:SetSkin(C.Highlight.Skin[kind] or 0)
        h.cs:SetNoDraw(false)
        h.t0 = CurTime()
        h.alpha = nil
        h.kind = kind
        self.hlActive[key] = h
    end
    h.frame = self.hlFrame
    local cs = h.cs
    if not IsValid(cs) then return end
    local fade = C.Highlight.FadeTime
    local f = (fade > 0) and math.min(1, (CurTime() - h.t0) / fade) or 1
    setAlpha(cs, h, math.floor((C.Highlight.Alpha[kind] or 255) * f))
    local k = self.k > 0 and self.k or 1
    local x, y, z = self:SquarePos(sq)
    place(cs, self.ent, self.ang, k, x, y, z + C.Highlight.Lift + (C.Highlight.Stack[kind] or 0), 0, 1)
end

function Deco:MarkerAdd(sq)
    if not sq or sq < 0 or sq > 63 then return end
    local m = self.marker
    if not m then
        local cs = newHlModel(C.Models.Marker)
        if not cs then return end
        m = { cs = cs, t0 = CurTime() }
        self.marker = m
    end
    local cs = m.cs
    if not IsValid(cs) then return end
    if self.markerFrame == nil and not m.shown then
        m.shown = true
        m.t0 = CurTime()
        cs:SetNoDraw(false)
    end
    self.markerFrame = self.hlFrame
    local fade = C.Highlight.FadeTime
    local f = (fade > 0) and math.min(1, (CurTime() - m.t0) / fade) or 1
    setAlpha(cs, m, math.floor((C.Highlight.Alpha.check or 255) * f))
    local k = self.k > 0 and self.k or 1
    local x, y, z = self:SquarePos(sq)
    place(cs, self.ent, self.ang, k, x, y, z + C.Highlight.MarkerLift, 0, 1)
end

function Deco:HlEnd()
    for key, h in pairs(self.hlActive) do
        if h.frame ~= self.hlFrame then
            self.hlActive[key] = nil
            if IsValid(h.cs) then h.cs:SetNoDraw(true) end
            self.hlPool[#self.hlPool + 1] = h
        end
    end
    local m = self.marker
    if m and self.markerFrame ~= self.hlFrame and m.shown then
        m.shown = false
        if IsValid(m.cs) then m.cs:SetNoDraw(true) end
    end
end

function Deco:ClearHighlights()
    for _, h in pairs(self.hlActive) do destroy(h.cs) end
    for _, h in ipairs(self.hlPool) do destroy(h.cs) end
    if self.marker then destroy(self.marker.cs) end
    self.hlActive, self.hlPool, self.marker, self.markerFrame = {}, {}, nil, nil
end

function Deco:UpdateHighlights(S)
    self:HlBegin()
    if S and S.entIdx == self.ent:EntIndex() then
        if S.lastFrom and S.lastFrom >= 0 then self:HlAdd(S.lastFrom, "last") end
        if S.lastTo and S.lastTo >= 0 then self:HlAdd(S.lastTo, "last") end
        if S.hasMatch and S.check and S.board then
            local kingCh = (S.turn == 1) and "K" or "k"
            local pos = string.find(S.board, kingCh, 1, true)
            if pos then self:MarkerAdd(pos - 1) end
        end
        if S.selected and S.legal and S.legal[S.selected] then
            self:HlAdd(S.selected, "selected")
            local seen = {}
            local fromCh = S.board and string.sub(S.board, S.selected + 1, S.selected + 1) or "."
            local isPawn = (fromCh == "P" or fromCh == "p")
            for _, mv in ipairs(S.legal[S.selected]) do
                local to = mv[1]
                if not seen[to] then
                    seen[to] = true
                    local target = S.board and string.sub(S.board, to + 1, to + 1) or "."
                    local capture = target ~= "." or (isPawn and (to % 8) ~= (S.selected % 8))
                    self:HlAdd(to, capture and "capture" or "move")
                end
            end
        end
        if S.hover and S.hover ~= S.selected then self:HlAdd(S.hover, "hover") end
    end
    self:HlEnd()
end

-- ---------------------------------------------------------------------------
-- Boucle de mise à jour (appelée par ENT:Think côté client)
-- ---------------------------------------------------------------------------
function Deco:Update()
    local ent = self.ent
    self.ang = ent:GetAngles()
    local k = ent:GetModelScale() / C.Table.ModelScale
    if k < 0.03 then k = 0.03 end
    if math.abs(k - self.k) > 0.001 then
        self.k = k
        self.dirty = true
        self:LayoutStatic(k)
    end
    local whiteSeat = ent:GetWhiteSeat()
    if whiteSeat == 0 then whiteSeat = 1 end
    if whiteSeat ~= self.layoutSeat then
        self.layoutSeat = whiteSeat
        self:RelayoutAll()
    end
    -- coussin libre : plus sombre
    for i, cs in ipairs(self.cushions) do
        if IsValid(cs) then
            local p = (i == 1) and ent:GetSeat1Ply() or ent:GetSeat2Ply()
            local want = IsValid(p) and COL_USED or COL_FREE
            if cs.ArkCol ~= want then cs.ArkCol = want cs:SetColor(want) end
        end
    end
    local now = CurTime()
    -- pièces en mouvement
    local anims = self.anims
    for i = #anims, 1, -1 do
        local a = anims[i]
        if stepAnim(self, a, now) then
            table.remove(anims, i)
            if a.son and K.Fx and K.Fx.Poser then K.Fx.Poser(self, a.e, a.son) end     -- la piece touche le plateau / le bac
        end
        self.dirty = true
    end
    -- apparition, hauteur levée
    for sq, e in pairs(self.pieces) do
        if e.appear then
            local t = (now - e.appear) / 0.25
            if t >= 1 then e.s = 1 e.appear = nil else e.s = easeOut(math.max(t, 0)) end
            self.dirty = true
        end
        local want = e.liftTarget
        if e.lift ~= want then
            e.lift = e.lift + (want - e.lift) * math.min(1, K.Dt() * 18)
            if math.abs(e.lift - want) < 0.02 then e.lift = want end
            self.dirty = true
        end
    end
    -- chaîne du plateau publiée par le serveur
    self:SetBoard(ent:GetBoard())
    -- de loin : pièces cachées, ni mains ni placement (le décor reste « sale » et se replace au retour)
    if self.lointain then return end
    if K.Hands then K.Hands.Update(self, now, K.Dt()) end
    if self.dirty then
        for sq, e in pairs(self.pieces) do self:PlaceEntry(e, self.k) end
        for _, e in ipairs(self.trayAll) do self:PlaceEntry(e, self.k) end
        self.dirty = false
    end
    -- hauteur levée de la pièce choisie
    local S = K.Session
    local sel = (S and S.entIdx == ent:EntIndex()) and S.selected or nil
    for sq, e in pairs(self.pieces) do
        local target = (sq == sel) and C.Board.PieceLift or 0
        if e.liftTarget ~= target then e.liftTarget = target end
    end
    self:UpdateHighlights(S)
end

-- Pièces et bacs dessinés ou non (table vue de loin) ; de loin, le geste en cours s'achève et
-- les joueurs assis retrouvent leurs bras (plus aucun calcul d'os pour une table lointaine).
function Deco:SetLointain(loin)
    if self.lointain == loin then return end
    self.lointain = loin
    if loin and K.Hands then
        K.Hands.Finish(self)
        for seat = 1, 2 do
            local p = (seat == 1) and self.ent:GetSeat1Ply() or self.ent:GetSeat2Ply()
            if IsValid(p) and K.Hands.ReleasePlayer then K.Hands.ReleasePlayer(p) end
        end
    end
    if loin then self:ClearHighlights() end
    for _, e in pairs(self.pieces) do if IsValid(e.cs) then e.cs:SetNoDraw(loin) end end
    for _, e in ipairs(self.trayAll) do if IsValid(e.cs) then e.cs:SetNoDraw(loin) end end
    self.dirty = true
end

function Deco:Destroy()
    if K.Hands then K.Hands.Abort(self) end
    for _, cs in ipairs(self.props) do destroy(cs) end
    for _, e in pairs(self.pieces) do destroy(e.cs) end
    for _, e in ipairs(self.trayAll) do destroy(e.cs) end
    self:ClearHighlights()
    self.props, self.pieces, self.trayAll, self.anims = {}, {}, {}, {}
    self.trays = { {}, {} }
end

-- ---------------------------------------------------------------------------
-- Interface avec l'entité
-- ---------------------------------------------------------------------------
function Board.Init(ent) end

-- compteurs de diagnostic (le banc les lit)
Board.Stats = Board.Stats or { think = 0, dormant = 0, far = 0, create = 0, update = 0 }

function Board.Think(ent)
    local st = Board.Stats
    st.think = st.think + 1
    if ent:IsDormant() then
        st.dormant = st.dormant + 1
        return
    end
    -- contenu non installé : pas de décor (jamais de modèles d'erreur) ; nouvelle vérification toutes les 5 s
    if not Board.contentOK then
        if (Board.nextContentCheck or 0) > CurTime() then return end
        Board.nextContentCheck = CurTime() + 5
        Board.contentOK = ArkChess.ContentStatus()
        if not Board.contentOK then return end
    end
    local d = Board.ByEnt[ent]
    -- distance au joueur local (EyePos() n'est pas fiable hors du rendu : il rendait une position lointaine en Think)
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local cc = C.Client
    local dist2 = lp:GetPos():DistToSqr(ent:GetPos())
    -- hystérésis : créé sous CreateDistance, détruit au-delà de DrawDistance
    local limite = d and (cc.DrawDistance or 1600) or (cc.CreateDistance or cc.DrawDistance or 1400)
    if dist2 > limite * limite then
        st.far = st.far + 1
        if d then Board.Remove(ent) end
        return
    end
    if not d then
        d = Board.Create(ent)
        st.create = st.create + 1
    end
    local detail = cc.DetailDistance or 700
    -- la table de MA partie reste toujours en détail (vue plateau zoomée de loin)
    local S = K.Session
    local mienne = S and S.entIdx == ent:EntIndex()
    d:SetLointain(not mienne and dist2 > detail * detail)
    d:Update()
    st.update = st.update + 1
end

function Board.Remove(ent)
    local d = Board.ByEnt[ent]
    if d then
        d:Destroy()
        Board.ByEnt[ent] = nil
    end
end

-- Dessin de la table : le vrai modèle est posé au sol, rien à décaler
function Board.DrawTable(ent)
    ent:DrawModel()
end

-- Nombre de modèles clients encore vivants (contrôle de fuite au banc)
function Board.CountProps()
    local n = 0
    for ent, d in pairs(Board.ByEnt) do
        n = n + #d.props + #d.trayAll + #d.hlPool
        for _ in pairs(d.hlActive) do n = n + 1 end
        if d.marker then n = n + 1 end
        for _ in pairs(d.pieces) do n = n + 1 end
    end
    return n
end

-- Fin de session : les surbrillances de la session disparaissent
function Board.ClearSession()
    for ent, d in pairs(Board.ByEnt) do d:ClearHighlights() end
end

function Board.Get(ent) return Board.ByEnt[ent] end

-- Toutes les 2 s : un décor dont l'entité n'est plus valide, ou n'est plus transmise (dormante :
-- son Think ne tourne plus), est détruit ; jamais de modèle client orphelin ni figé
function Board.StartPrune()
    if timer.Exists("ArkChess_Prune") then return end
    timer.Create("ArkChess_Prune", C.Client.PrunePeriod, 0, function()
        for ent, d in pairs(Board.ByEnt) do
            if not IsValid(ent) or ent:IsDormant() then
                d:Destroy()
                Board.ByEnt[ent] = nil
            end
        end
        if next(Board.ByEnt) == nil then timer.Remove("ArkChess_Prune") end
    end)
end

-- Rayon contre les pièces : renvoie la case de la pièce touchée la plus proche (ou nil)
function Board.PickPiece(ent, origin, dir)
    local d = Board.ByEnt[ent]
    if not d then return nil end
    local best, bestFrac
    local k = d.k > 0 and d.k or 1
    local delta = dir * 4000
    local ang = ent:GetAngles()
    local marge, haut = C.Pieces.PickMargin or 0.5, C.Pieces.PickTop or 1
    for sq, e in pairs(d.pieces) do
        local base = ent:LocalToWorld(Vector(e.x * k, e.y * k, e.z * k))
        local w = (e.w * 0.5 + marge) * k
        local hit, _, frac = util.IntersectRayWithOBB(origin, delta, base, ang, Vector(-w, -w, 0), Vector(w, w, (e.h + haut) * k))
        if hit and (not bestFrac or frac < bestFrac) then best, bestFrac = sq, frac end
    end
    return best
end

