-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/ark_suiko/cl_yeux.lua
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

-- CLAN SUIKO (client) : le dōjutsu « Les Yeux du Renouveau » (v2, fiche AMBITION_V2).
--
--   lueur   : chez tous ceux qui voient un porteur, un halo lavande dans chaque oeil (les yeux sont trouves dans le
--             maillage de la tete par ARK_TAIYOGAN_FX.Yeux), un eclat a l'ouverture. Liste des porteurs refaite 4 fois
--             par seconde ; le crochet de dessin n'existe que s'il y en a un. Jamais sur un porteur invisible.
--   porteur : ses crochets (touche, fleurs, teinte) ne sont poses que pendant que ses yeux sont ouverts. Tout se coupe
--             pendant un QTE.
--     fleurs : chaque etre que montre le serveur (ArkSuiko_Diag : a l'ouverture puis 2 fois par seconde, garde 1,5 s)
--              devient une fleur a cinq petales au milieu de son corps, meme derriere un mur. Un petale plein vaut
--              20 % de vie ; un petale perdu ne laisse que son contour ; celui qu'on entame se vide vers le coeur.
--              Violet : ennemi. Vert : allie. Rouge : ennemi au dernier petale. A l'ouverture, elles s'allument une a
--              une, des plus proches aux plus loin. Un etre en vue suit sa vraie position ; hors de vue (dormant), sa
--              fleur glisse d'une nouvelle du serveur a la suivante.
--     iris   : en haut de l'ecran, cinq petales qui s'ouvrent, puis tombent un a un : le temps avant la fermeture par
--              la fatigue.
--     teinte : le monde passe au violet sombre en 0,6 s, tant que les yeux sont ouverts (DrawColorModify, table a lui).
--     touche : action de pupille (menu des touches, E par defaut) -> ArkSuiko_Yeux, sans charge utile ; ignoree
--              pendant qu'on tape, et quand une technique en cours tient la touche (ARK_ToucheEPrise).
--   flou    : a la fermeture (S.OP.YEUX_FIN, au seul porteur), la vue se brouille puis s'eclaircit (pp/blurscreen,
--             deux passes) ; rien pendant un QTE, ni mort.
--   racine  : le soin a distance (S.OP.YEUX_SOIN) : une racine de lumiere court au sol, des pieds de la lanceuse a
--             l'allie (posee une fois, le sol trouve par 14 traces), en semant des petales, puis eclot en soin. Elle
--             reste 1,6 s avant de s'effacer : qui la voit sait d'ou elle vient.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO
local FX = S.FX or {}
S.FX = FX
local Y = S.YEUX_FX or {}
S.YEUX_FX = Y

local DRAPEAU = "Ark_SuikoYeuxActive"
local TTL = 1.5
local MAX = 16
local PORTEE_LUEUR = 2500
-- ouverture (monde violet, iris qui s'ouvre), cascade des fleurs, fondu d'une fleur neuve, glissement d'une fleur hors
-- de vue entre deux nouvelles (2 Hz), chute d'un petale de l'iris
local OUVERTURE, CASCADE, FONDU, LISSAGE, CHUTE = 0.6, 0.08, 0.25, 0.5, 0.9
local DUREE_RACINE, TRAINE_RACINE, POINTS = 0.5, 1.6, 14
Y.OUVERTURE, Y.CASCADE, Y.FONDU, Y.CHUTE = OUVERTURE, CASCADE, FONDU, CHUTE
Y.DUREE_RACINE, Y.TRAINE_RACINE, Y.POINTS = DUREE_RACINE, TRAINE_RACINE, POINTS

local MAT_GLOW = Material("sprites/light_glow02_add")
local MAT_FLOU = Material("pp/blurscreen")
local T = FX.T or { CLAIR = { 236, 222, 255 }, GLYCINE = { 176, 132, 230 } }

local function QTE() return ARK_QTE ~= nil and ARK_QTE.IsActive ~= nil and ARK_QTE.IsActive() end

-- ── Lueur dans les yeux des porteurs ────────────────────────────────────────────────────────────────────────────────
local porteurs = {}
local ouvertures = setmetatable({}, { __mode = "k" })
Y.porteurs = porteurs

local vO, vN, vA, vE = Vector(), Vector(), Vector(), Vector()
local cL = Color(255, 255, 255)
local LAV = { 196, 150, 255 }

local function Oeil(tete, o, t, ci, now)
    local bm = tete:GetBoneMatrix(o.os)
    if not bm then return end
    vO:Set(bm * o.p)
    vN:Set(bm * o.n)
    vN:Sub(bm:GetTranslation())
    vA:Set(vE)
    vA:Sub(vO)
    vA:Normalize()
    -- s'efface quand l'oeil se detourne de la camera
    local face = math.Clamp(vN:Dot(vA) * 2.2 + 0.2, 0, 1)
    if face <= 0.01 then return end
    local res = 0.85 + 0.15 * math.sin(now * 2.2 + ci)
    local flash = t < 0.7 and (1 - t / 0.7) or 0
    local h = 1.7 * res + 6 * flash
    cL.r, cL.g, cL.b, cL.a = LAV[1] * face, LAV[2] * face, LAV[3] * face, 255
    render.SetMaterial(MAT_GLOW)
    render.DrawSprite(vO, h, h, cL)
end

local function DessinerLueurs(profondeur, ciel)
    if profondeur or ciel then return end
    local F = ARK_TAIYOGAN_FX
    if not (F and F.Yeux) then return end
    local lp = LocalPlayer()
    vE:Set(EyePos())
    local now = CurTime()
    cam.IgnoreZ(true)
    for i = 1, #porteurs do
        local p = porteurs[i]
        -- a la premiere personne, les yeux seraient au ras de l'objectif ; un porteur invisible ne se trahit pas
        if IsValid(p) and not p:GetNoDraw() and not (ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(p))
            and not (p == lp and (not p:ShouldDrawLocalPlayer() or (ARK_CORPS_PP and ARK_CORPS_PP.Actif()))) then
            local tete = p.ARKHead
            if IsValid(tete) and not tete:GetNoDraw() then
                local d = F.Yeux(tete:GetModel())
                if d then
                    local t = now - (ouvertures[p] or now)
                    Oeil(tete, d.g, t, 1, now)
                    Oeil(tete, d.d, t, 2, now)
                end
            end
        end
    end
    cam.IgnoreZ(false)
end
Y.DessinerLueurs = DessinerLueurs

-- ── Le porteur : la vue ─────────────────────────────────────────────────────────────────────────────────────────────
-- deux jeux de cases : chaque nouvelle se lit dans l'un, l'autre garde les precedentes (d'ou part chaque fleur)
local vue = { n = 0, t = -99, reste = 0, total = 1, ouvre = -99 }
local function Case() return { idx = 0, pv = 0, allie = false, x = 0, y = 0, z = 0, px = 0, py = 0, pz = 0, vu = 0 } end
local jeuA, jeuB = {}, {}
for i = 1, MAX do jeuA[i], jeuB[i] = Case(), Case() end
local cases, anciennes = jeuA, jeuB
Y.vue = vue
function Y.Cases() return cases end

local function Frais() return CurTime() - vue.t <= TTL end
Y.Frais = Frais

--- Une ouverture : la premiere nouvelle ou le drapeau, selon ce qui arrive d'abord (jamais deux fois de suite).
local function Ouverture(now)
    if now - vue.ouvre > TTL and now - vue.t > TTL then vue.ouvre = now end
end

net.Receive("ArkSuiko_Diag", function()
    local now = CurTime()
    Ouverture(now)
    -- ou chaque fleur etait dessinee a cet instant (elle glissait vers sa derniere position connue)
    local f = math.Clamp((now - vue.t) / LISSAGE, 0, 1)
    local nAnc = (now - vue.t > TTL) and 0 or vue.n
    cases, anciennes = anciennes, cases
    vue.reste = net.ReadUInt(10) / 10
    vue.total = math.max(0.1, net.ReadUInt(10) / 10)
    local n, k = net.ReadUInt(5), 0
    for _ = 1, n do
        local idx, pv, allie = net.ReadUInt(13), net.ReadUInt(7), net.ReadBool()
        local x, y, z = net.ReadInt(16), net.ReadInt(16), net.ReadInt(16)
        if k < MAX then
            k = k + 1
            local s = cases[k]
            s.idx, s.pv, s.allie, s.x, s.y, s.z = idx, math.min(pv, 100), allie == true, x, y, z
            local a = false
            for j = 1, nAnc do
                if anciennes[j].idx == idx then a = anciennes[j] break end
            end
            if a then
                s.px, s.py, s.pz, s.vu = a.px + (a.x - a.px) * f, a.py + (a.y - a.py) * f, a.pz + (a.z - a.pz) * f, a.vu
            else
                -- une fleur neuve : a l'ouverture, en cascade des plus proches aux plus loin ; ensuite, tout de suite
                s.px, s.py, s.pz = x, y, z
                s.vu = math.max(now, vue.ouvre + OUVERTURE + (k - 1) * CASCADE)
            end
        end
    end
    vue.n, vue.t = k, now
end)

-- un petale : 8 sommets, pointe en haut, base au coeur ; sens horaire a l'ecran (DrawPoly ne montre que celui-la)
local FORME = { { 0, -0.14 }, { -0.21, -0.36 }, { -0.27, -0.62 }, { -0.17, -0.86 }, { 0, -1 }, { 0.17, -0.86 },
    { 0.27, -0.62 }, { 0.21, -0.36 } }
local PET = {}
for i = 1, 5 do
    local a = math.rad((i - 1) * 72)
    local ca, sa = math.cos(a), math.sin(a)
    local p = {}
    for j = 1, #FORME do
        local x, y = FORME[j][1], FORME[j][2]
        p[j] = { x * ca - y * sa, x * sa + y * ca }
    end
    PET[i] = p
end
local NS = #FORME
local POLY = {}
for j = 1, NS do POLY[j] = { x = 0, y = 0 } end
Y.PET = PET

--- le petale i (1 en haut, puis dans le sens horaire) d'une fleur de rayon r : plein, ou son seul contour
local function Petale(i, cx, cy, r, plein)
    local p = PET[i]
    if plein then
        for j = 1, NS do
            local q = POLY[j]
            q.x, q.y = cx + p[j][1] * r, cy + p[j][2] * r
        end
        surface.DrawPoly(POLY)
        return
    end
    for j = 1, NS do
        local a, b = p[j], p[j % NS + 1]
        surface.DrawLine(cx + a[1] * r, cy + a[2] * r, cx + b[1] * r, cy + b[2] * r)
    end
end

local VERT, VIOLET, ROUGE = { 120, 222, 140 }, { 186, 140, 240 }, { 255, 70, 90 }
Y.VERT, Y.VIOLET, Y.ROUGE = VERT, VIOLET, ROUGE
local function Fleur(cx, cy, r, s, al)
    local c = s.allie and VERT or (s.pv <= 20 and ROUGE or VIOLET)
    local pleins = s.pv / 20
    for i = 1, 5 do
        local remp = math.Clamp(pleins - (i - 1), 0, 1)
        if remp < 1 then
            surface.SetDrawColor(c[1], c[2], c[3], 200 * al)
            Petale(i, cx, cy, r, false)
        end
        if remp > 0 then
            surface.SetDrawColor(c[1], c[2], c[3], 235 * al)
            Petale(i, cx, cy, remp < 1 and r * (0.3 + 0.7 * remp) or r, true)
        end
    end
end
Y.Fleur = Fleur

local chutes = { -1, -1, -1, -1, -1 }   -- heure de chute de chaque petale de l'iris (-1 : encore la)
Y.chutes = chutes
local function Iris(now, ech)
    local reste = math.max(0, vue.reste - (now - vue.t))
    local la = math.ceil(reste / vue.total * 5 - 1e-6)
    local ouv = math.Clamp((now - vue.ouvre) / OUVERTURE, 0, 1)
    local cx, cy, r = ScrW() * 0.5, math.floor(64 * ech), 22 * ech * (0.3 + 0.7 * ouv)
    for i = 1, 5 do
        if i <= la then
            chutes[i] = -1
            surface.SetDrawColor(196, 150, 255, 230)
            Petale(i, cx, cy, r, true)
        else
            if chutes[i] < 0 then chutes[i] = now end
            surface.SetDrawColor(196, 150, 255, 110)
            Petale(i, cx, cy, r, false)
            local k = (now - chutes[i]) / CHUTE
            if k < 1 then
                surface.SetDrawColor(196, 150, 255, 230 * (1 - k))
                Petale(i, cx, cy + 70 * ech * k * k, r, true)
            end
        end
    end
end

local vP = Vector()
local function Fleurs()
    if QTE() or not Frais() then return end
    local now = CurTime()
    local oeil, av = EyePos(), EyeVector()
    local ech = ScrH() / 1080
    local f = math.Clamp((now - vue.t) / LISSAGE, 0, 1)
    draw.NoTexture()
    for i = 1, vue.n do
        local s = cases[i]
        local al = math.Clamp((now - s.vu) / FONDU, 0, 1)
        if al > 0 then
            local e = Entity(s.idx)
            local x, y, z
            if IsValid(e) and not e:IsDormant() then
                -- en vue : la vraie position, a chaque image ; un joueur mort n'a plus de fleur
                if e:IsPlayer() and not e:Alive() then al = 0 end
                local c = e:WorldSpaceCenter()
                x, y, z = c.x, c.y, c.z
            else
                x, y, z = s.px + (s.x - s.px) * f, s.py + (s.y - s.py) * f, s.pz + (s.z - s.pz) * f
            end
            -- devant la camera seulement (cone en scalaires), la projection en dernier
            local dx, dy, dz = x - oeil.x, y - oeil.y, z - oeil.z
            local d = math.sqrt(dx * dx + dy * dy + dz * dz)
            if al > 0 and d > 1 and (dx * av.x + dy * av.y + dz * av.z) > 0.2 * d then
                vP:SetUnpacked(x, y, z)
                local sc = vP:ToScreen()
                if sc.visible then Fleur(sc.x, sc.y, ech * math.Clamp(26 * 600 / d, 11, 26), s, al) end
            end
        end
    end
    Iris(now, ech)
end
Y.Fleurs = Fleurs

local TEINTE = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
Y.TEINTE = TEINTE
local function Teinte()
    if QTE() then return end
    local k = math.Clamp((CurTime() - vue.ouvre) / OUVERTURE, 0, 1)
    TEINTE["$pp_colour_addr"] = 0.025 * k
    TEINTE["$pp_colour_addb"] = 0.06 * k
    TEINTE["$pp_colour_brightness"] = -0.06 * k
    TEINTE["$pp_colour_contrast"] = 1 + 0.06 * k
    TEINTE["$pp_colour_colour"] = 1 - 0.4 * k
    DrawColorModify(TEINTE)
end
Y.Teinte = Teinte

-- ── Le flou de la fermeture ─────────────────────────────────────────────────────────────────────────────────────────
local flou = { fin = -1, duree = 1 }
Y.flou = flou
local function Flou()
    local now = CurTime()
    local reste = flou.fin - now
    if reste <= 0 then
        hook.Remove("HUDPaintBackground", "ArkSuiko_YeuxFlou")
        return
    end
    local lp = LocalPlayer()
    if QTE() or not IsValid(lp) or not lp:Alive() then return end
    -- plein flou les premiers temps, puis la vue s'eclaircit
    local k = math.Clamp(reste / (flou.duree * 0.6), 0, 1)
    local w, h = ScrW(), ScrH()
    surface.SetMaterial(MAT_FLOU)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 2 do
        MAT_FLOU:SetFloat("$blur", i * 3 * k)
        MAT_FLOU:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, w, h)
    end
    surface.SetDrawColor(36, 14, 62, 70 * k)
    surface.DrawRect(0, 0, w, h)
end
Y.Flou = Flou

function Y.Brouiller(duree)
    if not duree or duree <= 0 then return end
    flou.fin, flou.duree = CurTime() + duree, duree
    hook.Add("HUDPaintBackground", "ArkSuiko_YeuxFlou", Flou)
end

-- ── La touche ───────────────────────────────────────────────────────────────────────────────────────────────────────
local enfonce = false
local function Touche()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local code = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("pupille_special") or KEY_E
    if not code or code <= 0 then return end
    local bas = input.IsButtonDown(code)
    if bas and not enfonce then
        local prise = ARK_ToucheEPrise and ARK_ToucheEPrise(lp)
        if not (lp:IsTyping() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus()) or prise) then
            net.Start("ArkSuiko_Yeux")
            net.SendToServer()
        end
    end
    enfonce = bas
end
Y.Touche = Touche

local function BasculerLocal(ouvert)
    if ouvert then
        Ouverture(CurTime())
        for i = 1, 5 do chutes[i] = -1 end
        flou.fin = -1
        hook.Add("Think", "ArkSuiko_YeuxTouche", Touche)
        hook.Add("HUDPaint", "ArkSuiko_YeuxFleurs", Fleurs)
        hook.Add("RenderScreenspaceEffects", "ArkSuiko_YeuxTeinte", Teinte)
    else
        hook.Remove("Think", "ArkSuiko_YeuxTouche")
        hook.Remove("HUDPaint", "ArkSuiko_YeuxFleurs")
        hook.Remove("RenderScreenspaceEffects", "ArkSuiko_YeuxTeinte")
        vue.n, enfonce = 0, false
    end
end

local localOuvert, lueur = false, false
local function MajPorteurs()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local oeil
    local now = CurTime()
    for i = #porteurs, 1, -1 do porteurs[i] = nil end
    -- en mode dev, seul un client qui a le droit de voir le clan (staff, perso d'equilibrage) voit la lueur des autres
    local voit = FX.VoitClan()
    for _, p in player.Iterator() do
        if voit and p:GetNWBool(DRAPEAU, false) then
            if not ouvertures[p] then ouvertures[p] = now end
            if not p:IsDormant() and p:Alive() then
                -- la position de l'oeil ne sert qu'aux porteurs : lue au premier besoin
                if not oeil then oeil = lp:EyePos() end
                if p:GetPos():DistToSqr(oeil) < PORTEE_LUEUR * PORTEE_LUEUR then
                    porteurs[#porteurs + 1] = p
                end
            end
        else
            ouvertures[p] = nil
        end
    end
    local ouvert = lp:GetNWBool(DRAPEAU, false)
    if ouvert ~= localOuvert then
        localOuvert = ouvert
        BasculerLocal(ouvert)
    end
    local besoin = porteurs[1] ~= nil
    if besoin ~= lueur then
        lueur = besoin
        if besoin then hook.Add("PostDrawTranslucentRenderables", "ArkSuiko_YeuxLueur", DessinerLueurs)
        else hook.Remove("PostDrawTranslucentRenderables", "ArkSuiko_YeuxLueur") end
    end
end
Y.MajPorteurs = MajPorteurs
timer.Create("ArkSuiko_YeuxPorteurs", 0.25, 0, MajPorteurs)

-- ── La racine de lumiere (soin a distance) ──────────────────────────────────────────────────────────────────────────
local racines = {}
Y.racines = racines
local cRac, cCoeur = Color(196, 150, 255), Color(250, 244, 255)
local RES = {}
local TR = { mask = MASK_SOLID_BRUSHONLY, output = RES }
local vHaut, vBas = Vector(), Vector()

local PenserRacines, DessinerRacines
local function Crochets(actif)
    if actif then
        hook.Add("Think", "ArkSuiko_YeuxRacine", PenserRacines)
        hook.Add("PostDrawTranslucentRenderables", "ArkSuiko_YeuxRacine", DessinerRacines)
    else
        hook.Remove("Think", "ArkSuiko_YeuxRacine")
        hook.Remove("PostDrawTranslucentRenderables", "ArkSuiko_YeuxRacine")
    end
end

function Y.Racine(porteur, cible)
    if not IsValid(porteur) or not IsValid(cible) then return end
    local a, b = porteur:GetPos(), cible:GetPos()
    if FX.Proche and not FX.Proche(a) and not FX.Proche(b) then return end
    local dx, dy = b.x - a.x, b.y - a.y
    local long = math.sqrt(dx * dx + dy * dy)
    local nx, ny = 0, 0
    if long > 1 then nx, ny = -dy / long, dx / long end
    local graine = math.Rand(0, 6.28)
    local pts = {}
    for i = 1, POINTS do
        local k = (i - 1) / (POINTS - 1)
        -- elle ondule sans bouger ses deux bouts, et se pose sur le sol trouve sous chaque point
        local ond = math.sin(k * math.pi) * math.sin(k * 9 + graine) * 16
        local x, y, z = a.x + dx * k + nx * ond, a.y + dy * k + ny * ond, a.z + (b.z - a.z) * k
        vHaut:SetUnpacked(x, y, z + 48)
        vBas:SetUnpacked(x, y, z - 160)
        TR.start, TR.endpos = vHaut, vBas
        util.TraceLine(TR)
        pts[i] = Vector(x, y, (RES.Hit and RES.HitPos and RES.HitPos.z or z) + 1.5)
    end
    racines[#racines + 1] = { cible = cible, pts = pts, t0 = CurTime(), tete = Vector(pts[1]), seg = 1,
        em = (not FX.Plein or FX.Plein()) and ParticleEmitter(pts[1], false) or nil, prochain = 0, arrive = false }
    Crochets(true)
end

PenserRacines = function()
    local now = CurTime()
    local plein = not FX.Plein or FX.Plein()
    for i = #racines, 1, -1 do
        local r = racines[i]
        local pts = r.pts
        local u = math.min(1, (now - r.t0) / DUREE_RACINE) * (POINTS - 1)
        local seg = math.min(POINTS - 1, math.floor(u) + 1)
        local fr = u - (seg - 1)
        local p, q = pts[seg], pts[seg + 1]
        r.seg = seg
        r.tete:SetUnpacked(p.x + (q.x - p.x) * fr, p.y + (q.y - p.y) * fr, p.z + (q.z - p.z) * fr)
        if not r.arrive and u >= POINTS - 1 then
            r.arrive = true
            if FX.EclosionSoin then FX.EclosionSoin(IsValid(r.cible) and r.cible:WorldSpaceCenter() or pts[POINTS]) end
        end
        if plein and r.em and not r.arrive and now >= r.prochain then
            r.prochain = now + 0.03
            r.em:SetPos(r.tete)
            FX.Petale(r.em, r.tete, (math.random() < 0.35) and T.CLAIR or T.GLYCINE, math.Rand(-12, 12), math.Rand(-12, 12),
                math.Rand(10, 30), -30, math.Rand(0.5, 0.85), math.Rand(2.2, 3.2), 210)
        end
        if now - r.t0 > DUREE_RACINE + TRAINE_RACINE then
            if r.em then r.em:Finish() end
            table.remove(racines, i)
        end
    end
    if not racines[1] then Crochets(false) end
end

DessinerRacines = function(profondeur, ciel)
    if profondeur or ciel or not racines[1] then return end
    local now = CurTime()
    render.SetMaterial(MAT_GLOW)
    for i = 1, #racines do
        local r = racines[i]
        local age = now - r.t0
        local alpha = age <= DUREE_RACINE and 1 or math.max(0, 1 - (age - DUREE_RACINE) / TRAINE_RACINE)
        cRac.a, cCoeur.a = 160 * alpha, 230 * alpha
        local pts, seg = r.pts, r.seg
        for j = 1, seg do
            local a, b = pts[j], (j == seg) and r.tete or pts[j + 1]
            render.DrawBeam(a, b, 10, 0, 1, cRac)
            render.DrawBeam(a, b, 3, 0, 1, cCoeur)
        end
        if not r.arrive then render.DrawSprite(r.tete, 20, 20, cRac) end
    end
end

if FX.RECOIT and S.OP then
    if S.OP.YEUX_SOIN then
        FX.RECOIT[S.OP.YEUX_SOIN] = function()
            local porteur = net.ReadEntity()
            local cible = net.ReadEntity()
            Y.Racine(porteur, cible)
        end
    end
    if S.OP.YEUX_FIN then
        FX.RECOIT[S.OP.YEUX_FIN] = function() Y.Brouiller(net.ReadUInt(7) / 10) end
    end
end

