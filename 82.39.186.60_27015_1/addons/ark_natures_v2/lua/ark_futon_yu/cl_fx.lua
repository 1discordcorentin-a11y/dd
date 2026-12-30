-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_futon_yu/cl_fx.lua
-- ark_futon_yu/cl_fx.lua (24/11/2026) : outils communs des 5 sorts, construits UNIQUEMENT avec les briques de la passe 6 (cl_rendu.lua) :
-- croissant (lame), traits de vitesse, traits de vent vivants, onde de choc au sol + herbe couchee, souffle (brume), distorsion de l'air.
-- Distorsion RENFORCEE (demande de Toshi du 24/11) : S.KDIST multiplie l'intensite de la passe 6, rubans plus larges.
AddCSLuaFile()
if SERVER then return end
local S = ARK_FUTON_YU
local cos, sin, min, max, sqrt = math.cos, math.sin, math.min, math.max, math.sqrt
local L = S.Lisse
local Z = Vector(0, 0, 1)
S.KDIST = 1.5

-- ================================================================== EFFETS PONCTUELS (impacts) : liste S.FX
-- fx = { t0, dur, dessin = function(t, cam), dist = function(t, cam) (passe opaque, distorsion) }
S.FX = S.FX or {}
function S.AjouterFX(fx)
    fx.t0 = fx.t0 or CurTime()
    S.FX[#S.FX + 1] = fx
    return fx
end

-- 05/12 (optimisation) : un effet peut declarer sa zone : fx.zc (centre, Vector) et fx.zr (rayon d'une sphere qui contient TOUT ce
-- qu'il dessine, avec marge). Si cette sphere est entierement derriere le plan de l'oeil, rien n'y est visible (perspective) : on ne
-- le dessine pas. Seulement dans la vue principale (aucune cible de rendu active) : reflets d'eau, cameras RT, etc. dessinent tout,
-- comme avant. fx.toujours(t), s'il existe, porte les effets de bord (secousses...) et tourne qu'il soit dessine ou non.
-- Un effet sans zone est dessine comme avant.
local function Derriere(fx, cam, av)
    local zc = fx.zc
    if not zc or not av then return false end
    return (zc.x - cam.x) * av.x + (zc.y - cam.y) * av.y + (zc.z - cam.z) * av.z < -fx.zr
end
hook.Add("PostDrawTranslucentRenderables", "ArkFutonYU_FX", function(prof, ciel)
    if ciel then return end
    local now, cam = CurTime(), EyePos()
    local av = (render.GetRenderTarget() == nil) and EyeVector() or nil
    S.VueMaj()                                      -- 05/12 (optimisation, passe 2) : vue du rejet hors champ (retiree en fin de hook)
    for i = #S.FX, 1, -1 do
        local fx = S.FX[i]
        local t = now - fx.t0
        if t > fx.dur then table.remove(S.FX, i) elseif t >= 0 and fx.dessin then
            if fx.toujours then
                local ok, err = pcall(fx.toujours, t, cam)
                if not ok then print("[ark_futon_yu] FX " .. tostring(err)) fx.toujours = nil end
            end
            if not Derriere(fx, cam, av) then
                local ok, err = pcall(fx.dessin, t, cam)
                if not ok then print("[ark_futon_yu] FX " .. tostring(err)) table.remove(S.FX, i) end
            end
        end
    end
    S.VueFin()
end)

-- ================================================================== DISTORSION (Refract sans flou), plus forte que la passe 6
-- entites : S.DENT[e] = { t = CurTime(), r = { { pts, amt }, ... } } pose dans Dessiner ; effets : fx.dist(t, cam)
S.DENT = S.DENT or {}
local MO
local function Ondes()
    MO = MO or Material("slayn/arkaia/arkaia_futon/yu/fv_ondes")
    return MO
end
function S.DistRuban(pts, amt)
    if amt <= 0.0005 or #pts < 2 then return end
    local m = Ondes()
    m:SetFloat("$refractamount", amt * S.KDIST)
    S.RubanCamera(pts, EyePos(), m, 1, pts.ku or 130, 0)
end
-- anneau de distorsion (cercle de rayon r, demi-largeur w) a plat ou face camera
function S.DistAnneau(c, r, w, amt, zoff)
    local pts = { ku = 140 }
    for k = 0, 28 do
        local an = k / 28 * 6.2831853
        pts[#pts + 1] = { c.x + cos(an) * r, c.y + sin(an) * r, c.z + (zoff or 0), w, 1 }
    end
    S.DistRuban(pts, amt)
end
-- disque de distorsion face camera (lentille) : 1 ruban vertical large
function S.DistLentille(c, r, amt)
    local cam = EyePos()
    local v = c - cam
    v:Normalize()
    local d = v:Cross(Z)
    if d:LengthSqr() < 1e-4 then d = Vector(1, 0, 0) end
    d:Normalize()
    local up = d:Cross(v)
    local pts = { ku = 200 }
    for k = 0, 6 do
        local u = k / 6
        local p = c + up * (r * (u * 2 - 1))
        pts[#pts + 1] = { p.x, p.y, p.z, r * sin(math.pi * u) ^ 0.6 + 2, 1 }
    end
    S.DistRuban(pts, amt)
end

-- k2 : dessinee AVANT les modeles (PreDrawOpaqueRenderables, sans ecriture de profondeur), comme la v12 / DA_10 k3 : en k1
-- (PostDrawOpaque) les bots refractes se lisaient en taches noires et l'horizon remontait en plaques dans le ciel.
hook.Add("PreDrawOpaqueRenderables", "ArkFutonYU_Dist", function(prof, ciel, ciel3d)
    if ciel3d or (ciel and render.GetRenderTarget()) then return end
    local now, cam = CurTime(), EyePos()
    local fait = false
    local function Maj() if not fait then render.UpdateRefractTexture() render.OverrideDepthEnable(true, false) fait = true end end
    for e, d in pairs(S.DENT) do
        if not IsValid(e) or now - d.t > 0.2 then S.DENT[e] = nil else
            for _, r in ipairs(d.r) do Maj() S.DistRuban(r[1], r[2]) end
        end
    end
    for _, fx in ipairs(S.FX) do
        local t = now - fx.t0
        if fx.dist and t >= 0 and t <= fx.dur then
            Maj()
            local ok, err = pcall(fx.dist, t, cam)
            if not ok then print("[ark_futon_yu] dist " .. tostring(err)) fx.dist = nil end
        end
    end
    if fait then render.OverrideDepthEnable(false, false) end
end)

-- ================================================================== EVENEMENTS DU SERVEUR
S.EVT = S.EVT or {}
net.Receive("ArkFutonYU_Evt", function()
    local nom, e, i = net.ReadString(), net.ReadEntity(), net.ReadUInt(12)
    local pos, dir, sol, val = net.ReadVector(), net.ReadVector(), net.ReadFloat(), net.ReadFloat()
    if IsValid(e) then
        e.Fins = e.Fins or {}
        e.Fins[i] = { t = CurTime(), pos = pos }
    end
    local f = S.EVT[nom]
    if f then
        local ok, err = pcall(f, e, i, pos, dir, sol, val)
        if not ok then print("[ark_futon_yu] evt " .. nom .. " " .. tostring(err)) end
    end
end)

-- ================================================================== BRIQUES COMMUNES (passe 6)
-- souffle : bouffee d'air menthe courte (brume additive face camera), rayon r au maximum
function S.Souffle(p, t, r, a, cam, dur)
    dur = dur or 0.3
    if t > dur or a <= 0.01 then return end
    local rr = r * (0.3 + 0.7 * L(0, dur * 0.6, t))
    local al = a * (1 - L(dur * 0.3, dur, t))
    S.RubanCamera({ { p.x, p.y, p.z - rr * 0.6, rr * 0.5, 0.6 }, { p.x, p.y, p.z, rr, 1 }, { p.x, p.y, p.z + rr * 0.6, rr * 0.5, 0.6 } }, cam,
        S.Mat("fv_brume"), al, 120, -t * 2, { 160, 255, 210 })
end

-- onde au sol : anneau rapide + herbe couchee (traits radiaux au sol) ; R rayon final ; nh nombre de traits d'herbe
function S.OndeSol(cx, cy, z, t, R, a, cam, g, nh, vit)
    if a <= 0.01 then return end
    vit = vit or 0.3
    local u = L(0, vit, t)
    S.Anneau(cx, cy, z + 1.5, 12 + R * u, 20 + R * 1.06 * u, 0.85 * a * (1 - L(vit * 0.4, vit * 1.5, t)), 64)
    local ar = a * (1 - L(vit * 0.35, vit * 1.35, t))
    nh = nh or 16
    for k = 1, nh do
        local an = (k + S.H(g, k) * 0.6) / nh * 6.2831853
        local r0 = 18 + R * 0.88 * u
        local Lg = (22 + 46 * S.H(g, k + 20)) * (0.6 + 0.4 * R / 300)
        S.Vitesse(cx + cos(an) * r0, cy + sin(an) * r0, z + 2, cos(an), sin(an), 0, Lg, 1.7, ar, cam)
    end
end

-- eclat de traits de vitesse radiaux depuis un point (lancer), n traits dans un cone autour de F
function S.EclatMain(H, F, R, t, n, g, cam, long)
    if t < 0 or t > 0.2 then return end
    local k = L(0, 0.08, t)
    long = long or 110
    for j = 1, n do
        local an = (j / n - 0.5) * 2.2 + (S.H(g, j) - 0.5) * 0.3
        local el = (S.H(g, j + 5) - 0.4) * 0.8
        local d = F * (cos(an) * cos(el)) + R * (sin(an) * cos(el)) + Z * sin(el)
        local st = 8 + 80 * k
        S.Vitesse(H.x + d.x * st, H.y + d.y * st, H.z + d.z * st, d.x, d.y, d.z, 25 + long * k, 1.4, 1 - L(0.08, 0.2, t), cam)
    end
end

-- main droite du lanceur (repli : position calculee comme au serveur)
function S.Main(e, dep, cap)
    local p = IsValid(e) and e:GetLanceur()
    if IsValid(p) then
        local b = p:LookupBone("ValveBiped.Bip01_R_Hand")
        if b then
            local m = p:GetBoneMatrix(b)
            if m then return m:GetTranslation() end
        end
    end
    return dep + cap:Forward() * 30 + cap:Right() * 10 + Z * 58
end

-- fondu pres de la camera (un objet qui traverse l'objectif ne doit pas remplir l'ecran)
function S.Pres(cam, p, a0, a1)
    return L(a0 or 40, a1 or 110, cam:Distance(p))
end

