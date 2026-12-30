-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/rita/cl_rita_flammes.lua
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

-- RITA, CLIENT : ce qui accompagne le soleil (retour de Slayn : « ca fait trop boule »). D'apres ses videos de reference :
--   Bord(pos, R)                       le volume : le bord de la sphere s'assombrit (rouge brun), le centre brule
--   Flammes(pos, R, t, e, graine)      une couronne de langues de feu animees tout autour du bord (silhouette vivante)
--   Faux(pos, R, t, e, graine)         de grandes faux de flamme qui tournoient autour du soleil
--   Morceaux(pos, R, t, e, graine)     de gros morceaux de feu a bords nets, en orbite, qui montent et s'eteignent
--   Ciel(pos, R, e)                    un halo immense : le ciel vire a l'orange autour du soleil
--   MerDeFeu(pos, rayon)               a l'impact : le sol en fusion et des flammes qui en jaillissent, quelques secondes
-- Flammes animees par un bruit de feu qui defile ($detail). Zero allocation par image.
if SERVER then return end

local RT = ARK_RITA
local S = RT.Soleil
local sin, cos, min, max, Clamp, floor, sqrt, pi = math.sin, math.cos, math.min, math.max, math.Clamp, math.floor, math.sqrt, math.pi
local TEX = "slayn/arkaia/arkaia_rita/"
local UP = Vector(0, 0, 1)

local function Feu(nom, tex)
    return CreateMaterial("ArkRita_" .. nom, "UnlitGeneric", { ["$basetexture"] = TEX .. tex, ["$additive"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1, ["$detail"] = TEX .. "fx_feubruit",
        ["$detailscale"] = 1, ["$detailblendmode"] = 0 })
end
local MAT_FLAMME = Feu("Flamme", "fx_flamme")
local MAT_FAUX = Feu("Faux", "fx_faux")
local MAT_LAVE = Feu("Lave", "fx_lave")
local MAT_MORCEAU = CreateMaterial("ArkRita_Morceau", "UnlitGeneric", { ["$basetexture"] = TEX .. "fx_morceau",
    ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
local MAT_MORCEAU2 = CreateMaterial("ArkRita_Morceau2", "UnlitGeneric", { ["$basetexture"] = TEX .. "fx_morceau2",
    ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
local MAT_BORD = CreateMaterial("ArkRita_Bord", "UnlitGeneric", { ["$basetexture"] = TEX .. "fx_bord",
    ["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
S.MAT_FLAMME = MAT_FLAMME

-- DE JOUR (25/11/2026, un joueur : « l'ancien soleil, tout rond ») : tout ce qui entoure le soleil etait ADDITIF, et
-- de l'additif sur un ciel clair ne se voit plus : il ne restait que la boule. Chaque couche additive a donc une
-- sous-couche TRANSLUCIDE (melange normal, rouge-orange) qui se lit sur le ciel, dosee par la lumiere du jour
-- (S.Jour) : pleine de jour, nulle de nuit, ou le rendu ne change pas. Memes textures (DXT5 avec alpha).
local function Translucide(nom, tex)
    return CreateMaterial("ArkRita_" .. nom .. "J", "UnlitGeneric", { ["$basetexture"] = TEX .. tex, ["$translucent"] = 1,
        ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
end
local MAT_FLAMME_J = Translucide("Flamme", "fx_flamme")
local MAT_FAUX_J = Translucide("Faux", "fx_faux")
local MAT_MORCEAU_J = Translucide("Morceau", "fx_morceau")
local MAT_MORCEAU2_J = Translucide("Morceau2", "fx_morceau2")
S.MAT_COURONNE_J = Translucide("Couronne", "fx_couronne")
S.MAT_RAYONS_J = Translucide("Rayons", "fx_rayons")

-- 27/11/2026, Slayn : « j'aimais vraiment comment c'etait avant, je t'ai pas demande de mettre en cartoon la boule de
-- feu ». De pres, ces sous-couches opaques font un disque a bord net et des flammes plates. COUPEES : le soleil
-- redevient le rendu v2 purement additif, de jour comme de nuit (S.Jour rend 0, toutes les couches sont gardees par
-- j > 0.02). Le code reste pour une autre approche de jour, sans formes opaques.
local COUCHES_JOUR = false
-- part du jour, 0 (nuit) .. 1 (plein jour), d'apres l'heure du cycle (ark_cycle_jour_nuit) ; une fois par image
local jourVal, jourImage = 1, -1
function S.Jour()
    if not COUCHES_JOUR then return 0 end
    local f = FrameNumber()
    if f == jourImage then return jourVal end
    jourImage = f
    local J = ARK_JOUR_NUIT
    local h = J and J.Heure and J.Heure()
    if not h then jourVal = 1
    elseif h >= 7.5 and h <= 17.5 then jourVal = 1
    elseif h > 17.5 and h < 20.5 then jourVal = 1 - (h - 17.5) / 3
    elseif h >= 5 and h < 7.5 then jourVal = (h - 5) / 2.5
    else jourVal = 0 end
    return jourVal
end

local CB = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local oeil, dirO, droite, haut = Vector(), Vector(), Vector(), Vector()
local pa, pb, pc, pd = Vector(), Vector(), Vector(), Vector()
local defil = Matrix()
local vdef = Vector()

-- le bruit de feu defile : vers le haut de la texture (de la base vers la pointe des flammes)
local function Animer(m, t, vitesse)
    vdef:SetUnpacked(t * 0.07, t * (vitesse or 0.9), 0)
    defil:Identity()
    defil:SetTranslation(vdef)
    m:SetMatrix("$detailtexturetransform", defil)
end

-- repere de l'ecran autour du soleil (droite, haut), vu de l'oeil
local function Repere(pos)
    oeil:Set(EyePos())
    dirO:Set(oeil) dirO:Sub(pos)
    local d = dirO:Length()
    if d < 1 then return false end
    dirO:Mul(1 / d)
    droite:Set(dirO:Cross(UP))
    if droite:LengthSqr() < 0.01 then droite:SetUnpacked(1, 0, 0) end
    droite:Normalize()
    haut:Set(droite:Cross(dirO))
    return true
end

-- un quad libre (4 coins), couleur et alpha communs
local function Quad(a, b, c, d, r, g, bl, al, v0, v1)
    mesh.Position(a) mesh.TexCoord(0, 0, v1) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
    mesh.Position(b) mesh.TexCoord(0, 1, v1) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
    mesh.Position(c) mesh.TexCoord(0, 1, v0) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
    mesh.Position(d) mesh.TexCoord(0, 0, v0) mesh.Color(r, g, bl, al) mesh.AdvanceVertex()
end

--- le volume : bord assombri (dessine devant la face visible, en translucide)
function S.Bord(pos, R)
    if not Repere(pos) then return end
    pa:Set(dirO) pa:Mul(R * 1.02) pa:Add(pos)
    render.SetMaterial(MAT_BORD)
    render.DrawSprite(pa, R * 2.06, R * 2.06, Col(255, 255, 255, 235))
end

--- la couronne de langues de feu : tout le bord flambe, chaque langue a sa respiration. Irreguliere (v2b : la
--- couronne reguliere faisait « tournesol ») : chaque langue a sa longueur, sa largeur, son decalage et son
--- rythme ; quelques protuberances tres longues et lentes.
local NB_LANGUES = 40
local LANG = {}
for k = 1, NB_LANGUES * 2 do
    local h = (k * 0.6180339887) % 1
    local h2 = (k * 0.7548776662 + 0.31) % 1
    LANG[k] = { long = 0.45 + 1.1 * h * h + ((k % 9 == 0) and 0.9 or 0), larg = 0.6 + 0.9 * h2,
        dec = (h2 - 0.5) * 0.9, vit = 2.1 + 2.6 * h, ph = h * 17 }
end
-- jour : la sous-couche translucide (couleur sombre, un peu plus grande) ; sinon la couche additive d'origine
local function Langues(pos, R, t, e, graine, jour)
    mesh.Begin(MATERIAL_QUADS, NB_LANGUES * 2)
    for passe = 0, 1 do
        for k = 1, NB_LANGUES do
            local G = LANG[k + passe * NB_LANGUES]
            local th = (k + passe * 0.5 + G.dec) / NB_LANGUES * 2 * pi + t * (passe == 0 and 0.06 or -0.04) + graine
            local n = 0.5 + 0.5 * sin(t * G.vit + G.ph + graine) * sin(t * 1.27 + k * 0.93) * (0.6 + 0.4 * sin(t * 0.7 + G.ph))
            local L = R * G.long * (passe == 0 and (0.2 + 0.55 * n) or (0.1 + 0.28 * n)) * e
            local W = R * G.larg * (passe == 0 and 0.3 or 0.2)
            if jour then L, W = L * 1.08, W * 1.12 end
            local cx, sy = cos(th), sin(th)
            -- direction vers l'exterieur (ox) et tangente (tx), dans le plan de l'ecran
            local ox, oy, oz = droite.x * cx + haut.x * sy, droite.y * cx + haut.y * sy, droite.z * cx + haut.z * sy
            local tx, ty, tz = -droite.x * sy + haut.x * cx, -droite.y * sy + haut.y * cx, -droite.z * sy + haut.z * cx
            local b0 = R * 0.84
            local bx, by, bz = pos.x + ox * b0, pos.y + oy * b0, pos.z + oz * b0
            local px, py, pz = bx + ox * (L + R * 0.16), by + oy * (L + R * 0.16), bz + oz * (L + R * 0.16)
            -- la pointe ondule (vent de chaleur)
            local w = sin(t * 5 + k * 2.3) * W * 0.25
            pa:SetUnpacked(bx - tx * W * 0.5, by - ty * W * 0.5, bz - tz * W * 0.5)
            pb:SetUnpacked(bx + tx * W * 0.5, by + ty * W * 0.5, bz + tz * W * 0.5)
            pc:SetUnpacked(px + tx * (W * 0.12 + w), py + ty * (W * 0.12 + w), pz + tz * (W * 0.12 + w))
            pd:SetUnpacked(px - tx * (W * 0.12 - w), py - ty * (W * 0.12 - w), pz - tz * (W * 0.12 - w))
            local a = (passe == 0 and 230 or 200) * Clamp(e, 0, 1)
            if jour then
                a = a * jour * 0.9
                if passe == 0 then Quad(pa, pb, pc, pd, 205, 58, 12, a, 0, 1)
                else Quad(pa, pb, pc, pd, 240, 120, 30, a * 0.85, 0, 1) end
            elseif passe == 0 then Quad(pa, pb, pc, pd, 255, 150, 60, a, 0, 1)
            else Quad(pa, pb, pc, pd, 255, 215, 140, a, 0, 1) end
        end
    end
    mesh.End()
end

function S.Flammes(pos, R, t, e, graine)
    if not Repere(pos) then return end
    graine = graine or 0
    local j = S.Jour()
    if j > 0.02 then
        render.SetMaterial(MAT_FLAMME_J)
        Langues(pos, R, t, e, graine, j)
    end
    Animer(MAT_FLAMME, t, 1.1)
    render.SetMaterial(MAT_FLAMME)
    Langues(pos, R, t, e, graine, nil)
end

--- les faux de flamme : de grands arcs inclines qui tournent autour du soleil, chacun sur son orbite
local FAUX = {}
for k = 1, 7 do
    local r = { ax = math.Rand(-1, 1), ay = math.Rand(-1, 1), az = math.Rand(-0.6, 0.6) }
    local n = Vector(r.ax, r.ay, r.az + 0.0001) n:Normalize()
    local u = n:Cross(UP) if u:LengthSqr() < 0.01 then u = Vector(1, 0, 0) end u:Normalize()
    local v = n:Cross(u) v:Normalize()
    FAUX[k] = { u = u, v = v, rayon = 1.2 + 0.12 * k, vit = (k % 2 == 0 and 1 or -1) * (0.9 + 0.2 * k),
        etendue = 1.3 + 0.18 * (k % 4), larg = 0.16 + 0.03 * (k % 3), phase = k * 1.9, cycle = 2.6 + 0.4 * (k % 3) }
end
local SEG = 18
local function Faux(pos, R, t, e, graine, jour)
    for k = 1, #FAUX do
        local F = FAUX[k]
        local cyc = (t + F.phase + graine) % F.cycle / F.cycle
        local vie = sin(cyc * pi) ^ 0.7
        if vie > 0.03 then
            local phi = F.phase + F.vit * t + graine
            render.StartBeam(SEG + 1)
            for i = 0, SEG do
                local s = i / SEG
                local a = phi + s * F.etendue
                local rr = R * F.rayon * (1 + 0.07 * sin(t * 2 + s * 6 + k))
                local ca, sa = cos(a), sin(a)
                pa:SetUnpacked(pos.x + (F.u.x * ca + F.v.x * sa) * rr, pos.y + (F.u.y * ca + F.v.y * sa) * rr,
                    pos.z + (F.u.z * ca + F.v.z * sa) * rr)
                local w = R * F.larg * sin(s * pi) ^ 0.8 * (0.5 + 0.5 * vie)
                if jour then
                    render.AddBeam(pa, w * 1.15, s * 3 - t * 1.5, Col(210, 66, 14, 235 * vie * Clamp(e, 0, 1) * jour))
                else
                    render.AddBeam(pa, w, s * 3 - t * 1.5, Col(255, 205, 120, 255 * vie * Clamp(e, 0, 1)))
                end
            end
            render.EndBeam()
        end
    end
end
function S.Faux(pos, R, t, e, graine)
    graine = graine or 0
    local j = S.Jour()
    if j > 0.02 then
        render.SetMaterial(MAT_FAUX_J)
        Faux(pos, R, t, e, graine, j)
    end
    Animer(MAT_FAUX, t, 0.4)
    render.SetMaterial(MAT_FAUX)
    Faux(pos, R, t, e, graine, nil)
end

--- les morceaux de feu : en orbite lente autour du soleil, ils montent, grossissent, puis s'eteignent
local NB_MORCEAUX = 22
function S.Morceaux(pos, R, t, e, graine)
    if not Repere(pos) then return end
    graine = graine or 0
    for k = 1, NB_MORCEAUX do
        local cyc = 2.4 + (k % 5) * 0.45
        local x = ((t + k * 0.37 + graine) % cyc) / cyc
        local tour = floor((t + k * 0.37 + graine) / cyc)
        local a0 = k * 2.39996 + tour * 1.3 + graine
        local el = sin(k * 1.31 + tour * 0.7) * 0.9
        local rr = R * (1.08 + 0.75 * x + 0.15 * sin(k))
        local a = a0 + x * 0.6 * ((k % 2 == 0) and 1 or -1)
        pa:SetUnpacked(pos.x + cos(a) * cos(el) * rr, pos.y + sin(a) * cos(el) * rr, pos.z + sin(el) * rr + x * R * 0.35)
        local taille = R * (0.08 + 0.16 * sin(x * pi)) * (0.7 + 0.5 * ((k * 7) % 3) / 2)
        local alpha = 255 * sin(x * pi) ^ 0.6 * Clamp(e, 0, 1)
        local rot = k * 37 + t * (20 + k % 30)
        local j = S.Jour()
        if j > 0.02 then
            render.SetMaterial(k % 2 == 0 and MAT_MORCEAU_J or MAT_MORCEAU2_J)
            render.DrawQuadEasy(pa, dirO, taille * 0.9, taille * 1.65, Col(200, 55, 12, alpha * 0.85 * j), rot)
        end
        render.SetMaterial(k % 2 == 0 and MAT_MORCEAU or MAT_MORCEAU2)
        render.DrawQuadEasy(pa, dirO, taille * 0.8, taille * 1.5, Col(255, 150, 70, alpha * 0.85), rot)
    end
end

--- le ciel autour du soleil vire a l'orange (un halo immense, faible)
function S.Ciel(pos, R, e)
    -- de jour, le ciel autour vire vraiment a l'orange (voile translucide) ; la couronne et les rayons ont aussi leur
    -- sous-couche lisible sur un ciel clair
    local j = S.Jour()
    if j > 0.02 and Repere(pos) then
        local k = Clamp(e, 0, 1.3) * j
        render.SetMaterial(S.MAT_COURONNE_J)
        render.DrawSprite(pos, R * 9, R * 9, Col(255, 120, 30, 70 * k))
        render.DrawSprite(pos, R * 3.4, R * 3.4, Col(230, 80, 15, 150 * k))
        render.SetMaterial(S.MAT_RAYONS_J)
        render.DrawQuadEasy(pos, dirO, R * 6.6, R * 6.6, Col(220, 90, 20, 110 * k), CurTime() * 3)
    end
    render.SetMaterial(S.MAT_COURONNE)
    render.DrawSprite(pos, R * 22, R * 22, Col(255, 130, 40, 46 * Clamp(e, 0, 1.3)))
    render.DrawSprite(pos, R * 11, R * 11, Col(255, 170, 70, 60 * Clamp(e, 0, 1.3)))
end

-- ── la mer de feu (impact) ───────────────────────────────────────────────────────────────────────────────────
local mers = {}
local DUREE_MER = 8
-- Sol sous un point : les brushes d'abord, puis tout le solide sauf les joueurs (sols faits de modeles). Sans ce
-- repli, un impact au-dessus d'un sol en modeles, ou a plus de 600 u du sol, ne trouvait rien : mer sans flammes.
local function NePasToucher(e) return not (e:IsPlayer() or e:IsNPC() or e:IsWeapon()) end
local function Sol(p)
    local tr = util.TraceLine({ start = p + UP * 300, endpos = p - UP * 1200, mask = MASK_SOLID_BRUSHONLY })
    if tr.Hit then return tr end
    tr = util.TraceLine({ start = p + UP * 300, endpos = p - UP * 1200, mask = MASK_SOLID, filter = NePasToucher })
    return tr.Hit and tr or nil
end
function S.MerDeFeu(pos, rayon)
    local M = { t0 = CurTime(), rayon = rayon, cases = {}, flammes = {}, pos = pos + UP * 60 }
    local n = 7
    local pas = rayon * 2 / n
    for i = 0, n - 1 do
        for j = 0, n - 1 do
            local x = -rayon + pas * (i + 0.5)
            local y = -rayon + pas * (j + 0.5)
            local d = sqrt(x * x + y * y)
            if d < rayon * 1.05 then
                local p = pos + Vector(x, y, 0)
                local tr = Sol(p)
                if tr then
                    M.cases[#M.cases + 1] = { p = tr.HitPos + tr.HitNormal * 3, n = tr.HitNormal, taille = pas * 1.5,
                        bord = d / rayon, rot = math.Rand(0, 360) }
                end
            end
        end
    end
    for k = 1, 46 do
        local a, r = math.Rand(0, 2 * pi), rayon * sqrt(math.Rand(0, 1)) * 0.95
        local p = pos + Vector(cos(a) * r, sin(a) * r, 0)
        local tr = Sol(p)
        if tr then M.flammes[#M.flammes + 1] = { p = tr.HitPos, h = math.Rand(60, 220), w = math.Rand(40, 90), ph = math.Rand(0, 10) } end
    end
    mers[#mers + 1] = M
end

hook.Add("PostDrawTranslucentRenderables", "ArkRita_MerDeFeu", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or #mers == 0 then return end
    local now = CurTime()
    oeil:Set(EyePos())
    for i = #mers, 1, -1 do
        local M = mers[i]
        local x = now - M.t0
        if x > DUREE_MER then table.remove(mers, i)
        else
            local vie = Clamp(x / 0.4, 0, 1) * Clamp((DUREE_MER - x) / 2.5, 0, 1)
            Animer(MAT_LAVE, now, 0.12)
            render.SetMaterial(MAT_LAVE)
            for _, c in ipairs(M.cases) do
                local a = 230 * vie * Clamp(1.25 - c.bord, 0, 1)
                if a > 2 then render.DrawQuadEasy(c.p, c.n, c.taille, c.taille, Col(255, 120, 45, a * 0.85), c.rot + now * 2) end
            end
            -- flammes qui jaillissent du sol (face a la camera, a la verticale). Jamais de mesh.Begin a 0 quad : erreur
            -- Lua a chaque image chez tous ceux qui voient la mer (log du 27/11, cl_rita_flammes.lua:326).
            local nf = #M.flammes
            if nf > 0 then
            Animer(MAT_FLAMME, now, 1.4)
            render.SetMaterial(MAT_FLAMME)
            mesh.Begin(MATERIAL_QUADS, nf)
            for _, f in ipairs(M.flammes) do
                local dx, dy = oeil.x - f.p.x, oeil.y - f.p.y
                local l = sqrt(dx * dx + dy * dy) + 0.001
                local tx, ty = -dy / l, dx / l
                local h = f.h * (0.75 + 0.35 * sin(now * 4 + f.ph)) * vie
                local w = f.w
                pa:SetUnpacked(f.p.x - tx * w * 0.5, f.p.y - ty * w * 0.5, f.p.z)
                pb:SetUnpacked(f.p.x + tx * w * 0.5, f.p.y + ty * w * 0.5, f.p.z)
                pc:SetUnpacked(f.p.x + tx * w * 0.15, f.p.y + ty * w * 0.15, f.p.z + h)
                pd:SetUnpacked(f.p.x - tx * w * 0.15, f.p.y - ty * w * 0.15, f.p.z + h)
                Quad(pa, pb, pc, pd, 255, 165, 80, 225 * vie, 0, 1)
            end
            mesh.End()
            end
            local dl = DynamicLight(0x52496000 + i)
            if dl then
                dl.pos = M.cases[1] and M.cases[floor(#M.cases / 2) + 1].p + UP * 60 or M.pos
                dl.r, dl.g, dl.b = 255, 140, 40
                dl.brightness = 4 * vie
                dl.decay = 3000
                dl.size = M.rayon * 2.6
                dl.dietime = now + 0.1
            end
        end
    end
end)

