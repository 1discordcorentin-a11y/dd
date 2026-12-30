-- oink.industries
-- lua source: addons/ark_festival/lua/ark_festival/cl_bar.lua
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


-- Le bar d'hiver chez le joueur : la carte au comptoir, et les plats tenus en main.
--
-- Le crochet de dessin des joueurs n'existe que tant que quelqu'un tient un plat, et ne fait rien
-- au-delà de 1 400 unités.

if not CLIENT then return end

local F = ARK_FESTIVAL
local A = F.ACT
local S, COL = F.S, F.COL

F.LireStand.nourriture = function(st)
    st.comptoirs = {}
    for i = 1, net.ReadUInt(2) do st.comptoirs[i] = net.ReadVector() end
end

F.Invites.nourriture = function(st, lp)
    for _, c in ipairs(st.comptoirs) do
        if F.Vise(lp, c, 120) then
            if not st.ouvert then return nil, "Bar fermé" end
            return "Voir la carte", st.nom
        end
    end
end

-- ── Les plats en main ───────────────────────────────────────────────────────

local Tenus = {}                     -- [ply] = { i, reste, props, os, modele }
local OS_MAIN, OS_BRAS = "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_R_Forearm"
local BRAS = Angle(0, -80, 8)        -- l'avant-bras relevé : le plat reste droit, devant soi
local MONTE = false
local VU2 = 900 * 900                -- au-delà, un plat ne se voit plus

local function Vider(t, ply)
    for _, e in ipairs(t.props or {}) do if e and IsValid(e) then e:Remove() end end
    t.props = nil
    if t.bras and IsValid(ply) then ply:ManipulateBoneAngles(t.bras, angle_zero) end
    t.leve = nil
end

--- L'avant-bras monte quand on tient le plat, et redescend le temps de l'émote, qui a ses propres bras.
local function Lever(ply, t)
    if not t.bras then return end
    local g = F.GESTES[F.BAR[t.i].geste]
    local e = CurTime() - (t.gorgee or -99)
    local but = (e > g.suit and e < g.duree and ply:GetVelocity():Length2DSqr() < 900) and 0 or 1
    local k = t.leve or 0
    if k == but then return end
    k = math.Approach(k, but, math.min(FrameTime(), 0.1) / 0.45)
    t.leve = k
    local s = k * k * (3 - 2 * k)
    ply:ManipulateBoneAngles(t.bras, Angle(BRAS.p * s, BRAS.y * s, BRAS.r * s))
end

local function Dessiner(ply)
    local t = Tenus[ply]
    if not t or ply:GetPos():DistToSqr(EyePos()) > VU2 then return end
    local parts = F.BAR[t.i].parts
    if not t.props then
        t.props = {}
        for i, p in ipairs(parts) do
            -- contenu pas encore reçu : rien en main plutôt qu'un modèle d'erreur
            local e = file.Exists(p[1], "GAME") and ClientsideModel(p[1], RENDERGROUP_OPAQUE) or nil
            if IsValid(e) then e:SetNoDraw(true) e:SetModelScale(p[4] or 1, 0) end
            t.props[i] = e or false
        end
    end
    local mod = ply:GetModel()
    if t.modele ~= mod then t.os, t.bras, t.modele, t.leve = ply:LookupBone(OS_MAIN), ply:LookupBone(OS_BRAS), mod, nil end
    Lever(ply, t)
    local m = t.os and ply:GetBoneMatrix(t.os)
    if not m then return end
    local o, a = m:GetTranslation(), m:GetAngles()
    for i, p in ipairs(parts) do
        local e = t.props[i]
        if e and IsValid(e) then
            local wp, wa = LocalToWorld(p[2], p[3], o, a)
            e:SetPos(wp)
            e:SetAngles(wa)
            e:DrawModel()
        end
    end
end

-- l'aide de la touche, pour celui qui tient le plat
local touche, vu = "R", 0
local function Aide()
    local t = Tenus[LocalPlayer()]
    if not t or _G.ARK_CINEMA_ACTIVE or vgui.CursorVisible() or (F.Course and F.Course.phase ~= F.PHASE.RIEN) then return end
    local a = 255 * math.Clamp((SysTime() - vu) / 0.2, 0, 1)
    local plat = F.BAR[t.i]
    local h, x, y = S(28), ScrW() / 2, ScrH() * 0.8
    surface.SetFont("ARK_Fest_CorpsB")
    local wt = surface.GetTextSize(plat.verbe)
    local wk = F.LargeurTouche(touche, h)
    local pw, g = S(8), S(5)
    local total = wk + S(10) + wt + S(14) + plat.fois * (pw + g)
    x = x - total / 2
    F.Voile(ScrW() / 2, y + h / 2, S(420), S(100), 200 * a / 255)
    F.Touche(touche, x, y, h, a)
    x = x + wk + S(10)
    F.Texte(plat.verbe, "ARK_Fest_CorpsB", x, y + h / 2, COL.TEXTE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, a)
    x = x + wt + S(14)
    for i = 1, plat.fois do
        if i <= t.reste then surface.SetDrawColor(COL.GLACE.r, COL.GLACE.g, COL.GLACE.b, a) else surface.SetDrawColor(255, 255, 255, 46) end
        surface.DrawRect(x + (i - 1) * (pw + g), y + h / 2 - S(4), pw, pw)
    end
end

local Monter
-- un joueur parti ne laisse pas son assiette
local function Parti(e)
    local t = Tenus[e]
    if not t then return end
    Vider(t)
    Tenus[e] = nil
    Monter()
end

function Monter()
    if next(Tenus) and not MONTE then
        MONTE = true
        hook.Add("PostPlayerDraw", "ARK_Fest_Bar", Dessiner)
        hook.Add("EntityRemoved", "ARK_Fest_Bar", Parti)
    elseif not next(Tenus) and MONTE then
        MONTE = false
        hook.Remove("PostPlayerDraw", "ARK_Fest_Bar")
        hook.Remove("EntityRemoved", "ARK_Fest_Bar")
    end
    if Tenus[LocalPlayer()] then hook.Add("HUDPaint", "ARK_Fest_Bar", Aide) else hook.Remove("HUDPaint", "ARK_Fest_Bar") end
end

-- ── La carte ────────────────────────────────────────────────────────────────

--- Le plat lui-même, tourné doucement au survol.
local function Apercu(parent, x, y, w, h, plat)
    local p = vgui.Create("DModelPanel", parent)
    p:SetPos(x, y)
    p:SetSize(w, h)
    p:SetMouseInputEnabled(false)
    p:SetModel(plat.parts[1][1])
    local e = p:GetEntity()
    if not IsValid(e) then return p end
    local a, b = e:GetModelRenderBounds()
    local c, r = (a + b) / 2, (b - a):Length() / 2
    p:SetFOV(26)
    p:SetLookAt(c)
    p:SetCamPos(c + Vector(1, 0.55, 0.62):GetNormalized() * r * 4.9)
    p:SetAmbientLight(Color(120, 126, 140))
    p:SetDirectionalLight(BOX_TOP, Color(255, 244, 226))
    p:SetDirectionalLight(BOX_FRONT, Color(255, 226, 190))
    p.LayoutEntity = function(self, ent)
        local s = parent.Hover or 0
        self.tour = (self.tour or 20) + FrameTime() * 46 * s
        ent:SetAngles(Angle(0, self.tour, 0))
    end
    return p
end

local function OuvrirCarte(rang)
    local UI = ARK_UI
    local n = #F.BAR
    local cw, ch, g = S(146), S(176), S(10)
    local cols = 4
    local f = F.Fenetre({ w = cols * cw + (cols - 1) * g + S(52), h = S(84) + 2 * ch + g + S(24), sur = "AU COMPTOIR", titre = F.DEF.nourriture.nom })
    if not f then return end
    for i, plat in ipairs(F.BAR) do
        local l = math.floor((i - 1) / cols)
        local enLigne = math.min(cols, n - l * cols)
        local x0 = f.px + S(26) + (cols - enLigne) * (cw + g) / 2
        local b = vgui.Create("DButton", f)
        b:SetText("")
        b:SetPos(x0 + ((i - 1) % cols) * (cw + g), f.py + S(84) + l * (ch + g))
        b:SetSize(cw, ch)
        b.Hover = 0
        local prix = F.Ryos(plat.prix) .. " ryos"
        b.Paint = function(self, w, h)
            self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 12)
            F.CarteVerre(0, 0, w, h, false, self.Hover)
            if self.Hover > 0.02 then UI.Out(S(10), 0, 0, w, h, UI.C(COL.OR, 220 * self.Hover), 1) end
            F.Texte(plat.nom, "ARK_Fest_CorpsB", w / 2, h - S(36), COL.TEXTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            F.Texte(prix, "ARK_Fest_Petit", w / 2, h - S(16), COL.GLACE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            surface.PlaySound("ui/buttonclickrelease.wav")
            F.Agir(A.COMMANDER, rang, function() net.WriteUInt(i, 4) end)
            F.FermerFenetre()
        end
        Apercu(b, S(8), S(6), cw - S(16), ch - S(58), plat)
    end
end

net.Receive(F.NET.OBJET, function()
    local ply, i, reste = net.ReadEntity(), net.ReadUInt(4), net.ReadUInt(3)
    if i == 15 then OuvrirCarte(F.RANG.nourriture) return end
    if not IsValid(ply) then return end
    local t = Tenus[ply]
    if i == 0 or not F.BAR[i] then
        if t then Vider(t, ply) Tenus[ply] = nil end
    elseif t and t.i == i and reste <= t.reste then
        if reste < t.reste then t.gorgee = CurTime() end
        t.reste = reste
    else
        if t then Vider(t, ply) end
        Tenus[ply] = { i = i, reste = reste }
        if ply == LocalPlayer() then touche, vu = string.upper(input.LookupBinding("+reload") or "R"), SysTime() end
    end
    Monter()
end)


hook.Add("ARK_Fest_Eteint", "ARK_Fest_Bar", function()
    for p, t in pairs(Tenus) do Vider(t, p) Tenus[p] = nil end
    Monter()
end)

