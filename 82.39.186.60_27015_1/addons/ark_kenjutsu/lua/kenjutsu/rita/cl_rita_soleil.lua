-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/rita/cl_rita_soleil.lua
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

-- RITA, CLIENT : le rendu des SOLEILS (Soleil ardent, Armure solaire, Pression solaire). Une bibliotheque sans etat
-- de jeu : les entites et les sorts lui disent ou dessiner, combien grand, combien fort.
--   Corps(pos, R, t, eclat)          surface de plasma opaque qui bouillonne (passe opaque : ecrit la profondeur)
--   Halo(pos, R, t, eclat, graine)   seconde couche de plasma, couronne, rayons, protuberances, brume de chaleur
--   Lumiere(cle, pos, R, eclat, sol) eclaire VRAIMENT la map : lumiere projetee avec ombres + lumiere dynamique
--   Ecran(pos, R, eclat)             eblouissement et chaleur a l'ecran pour ceux qui le voient
--   Explosion(pos, R)                l'impact : eclair, boule de feu qui s'etend, onde au sol, colonne, braises
-- Zero allocation par image (vecteurs, couleurs et matrices de travail reutilises).
if SERVER then return end

ARK_RITA = ARK_RITA or {}
local RT = ARK_RITA
local S = RT.Soleil or {}
RT.Soleil = S

local sin, cos, min, max, Clamp, rad = math.sin, math.cos, math.min, math.max, math.Clamp, math.rad
local TEX = "slayn/arkaia/arkaia_rita/"

local function Additif(nom, tex, extra)
    local t = { ["$basetexture"] = TEX .. tex, ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
        ["$nocull"] = 1, ["$ignorez"] = 0 }
    for k, v in pairs(extra or {}) do t[k] = v end
    return CreateMaterial("ArkRita_" .. nom, "UnlitGeneric", t)
end
-- surface : texture solaire de « Sun » par SebastianSosnowski (Sketchfab, CC-BY 4.0) ; seconde couche : plasma maison
local MAT_PLASMA = CreateMaterial("ArkRita_Plasma", "UnlitGeneric", { ["$basetexture"] = TEX .. "fx_surface",
    ["$nocull"] = 1, ["$model"] = 1 })
local MAT_PLASMA2 = Additif("Plasma2", "fx_plasma", { ["$model"] = 1 })
local MAT_COURONNE = Additif("Couronne", "fx_couronne")
local MAT_RAYONS = Additif("Rayons", "fx_rayons")
local MAT_RUBAN = Additif("Ruban", "fx_ruban")
local MAT_ONDE = Additif("Onde", "fx_onde")
local MAT_ECLAT = Additif("Eclat", "fx_eclat")
-- particules : materiaux crees ici (les VTF n'ont pas de VMT ; un chemin nu donnerait le damier violet)
S.MAT_BOULE = Additif("Boule", "fx_morceau")
S.MAT_BOULE2 = Additif("Boule2", "fx_morceau2")
S.MAT_COURONNE, S.MAT_RAYONS, S.MAT_ONDE, S.MAT_ECLAT, S.MAT_RUBAN = MAT_COURONNE, MAT_RAYONS, MAT_ONDE, MAT_ECLAT, MAT_RUBAN
local MAT_CHALEUR = Material("sprites/heatwave")
local MAT_FUMEE = "particle/particle_smokegrenade"

-- ── la sphere (construite une fois) ───────────────────────────────────────────────────────────────────────────
local sphere
local function Sphere()
    if sphere then return sphere end
    local LAT, LON = 28, 56
    local pts = {}
    for i = 0, LAT do
        local th = math.pi * i / LAT
        for j = 0, LON do
            local ph = 2 * math.pi * j / LON
            local n = Vector(sin(th) * cos(ph), sin(th) * sin(ph), cos(th))
            pts[i * (LON + 1) + j] = { pos = n, normal = n, u = j / LON, v = i / LAT }
        end
    end
    local tris = {}
    for i = 0, LAT - 1 do
        for j = 0, LON - 1 do
            local a, b = pts[i * (LON + 1) + j], pts[(i + 1) * (LON + 1) + j]
            local c, d = pts[(i + 1) * (LON + 1) + j + 1], pts[i * (LON + 1) + j + 1]
            tris[#tris + 1] = a tris[#tris + 1] = b tris[#tris + 1] = c
            tris[#tris + 1] = a tris[#tris + 1] = c tris[#tris + 1] = d
        end
    end
    sphere = Mesh()
    sphere:BuildFromTriangles(tris)
    return sphere
end

local mat = Matrix()
local echV = Vector()
local angS = Angle()
local defil = Matrix()
local defil2 = Matrix()
local vdef = Vector()

local function DessinerSphere(m, pos, R, rot)
    mat:Identity()
    mat:SetTranslation(pos)
    angS:SetUnpacked(0, rot, 0)
    mat:SetAngles(angS)
    echV:SetUnpacked(R, R, R)
    mat:Scale(echV)
    render.SetMaterial(m)
    cam.PushModelMatrix(mat, true)
    Sphere():Draw()
    cam.PopModelMatrix()
end

S.Sphere = DessinerSphere
S.MAT_PLASMA2 = MAT_PLASMA2

-- le fil de lumiere du doigt au soleil pendant la charge
local function Coul(r, g, b, a) return Color(r, g, b, a) end
local CF = Coul(255, 220, 150, 255)
local pd = Vector()
function S.Rayon(ply, pos, R, t)
    local b = ply:LookupBone("ValveBiped.Bip01_R_Finger1") or ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local p = b and ply:GetBonePosition(b)
    if not p then return end
    pd:Set(pos) pd.z = pd.z - R * 0.92
    render.SetMaterial(MAT_RUBAN)
    render.StartBeam(2)
    CF.a = 200 + 55 * math.sin(t * 40)
    render.AddBeam(p, 6, t * 4, CF)
    render.AddBeam(pd, 26, t * 4 + 1, CF)
    render.EndBeam()
    render.SetMaterial(MAT_COURONNE)
    render.DrawSprite(p, 34, 34, CF)
end

--- surface opaque : le plasma defile lentement (la surface bouillonne), plus vite quand le soleil est charge
function S.Corps(pos, R, t, eclat)
    vdef:SetUnpacked(t * 0.012, t * 0.004, 0)
    defil:Identity()
    defil:SetTranslation(vdef)
    MAT_PLASMA:SetMatrix("$basetexturetransform", defil)
    MAT_PLASMA:SetVector("$color", Vector(1, 1, 1))
    DessinerSphere(MAT_PLASMA, pos, R, t * 4)
end

-- ── le halo ───────────────────────────────────────────────────────────────────────────────────────────────────
local CB = Color(255, 255, 255, 255)
local function Col(r, g, b, a) CB.r, CB.g, CB.b, CB.a = r, g, b, Clamp(a, 0, 255) return CB end
local oeil, dirO, pa, pb, pc = Vector(), Vector(), Vector(), Vector(), Vector()
local UP = Vector(0, 0, 1)
local NB_ARCS = 4

-- un arc de protuberance : il jaillit d'un point de la surface, monte et retombe plus loin, puis s'eteint
local function Arc(pos, R, t, k, graine, force)
    local cyc = 3.2 + (k % 3) * 0.7
    local ph = ((t + k * 1.37 + graine) % cyc) / cyc
    local vie = sin(ph * math.pi)
    if vie <= 0.02 then return end
    local a0 = k * 2.39 + graine + math.floor((t + k * 1.37 + graine) / cyc) * 1.7
    local lat = sin(a0 * 1.3) * 0.9
    -- deux points d'ancrage sur la surface, et la direction de l'arc
    local ax, ay, az = cos(a0) * cos(lat), sin(a0) * cos(lat), sin(lat)
    local bx, by, bz = cos(a0 + 0.55) * cos(lat + 0.2), sin(a0 + 0.55) * cos(lat + 0.2), sin(lat + 0.2)
    local haut = R * (0.35 + 0.35 * vie) * force
    local N = 12
    render.SetMaterial(MAT_RUBAN)
    render.StartBeam(N + 1)
    for i = 0, N do
        local s = i / N
        local px, py, pz = ax + (bx - ax) * s, ay + (by - ay) * s, az + (bz - az) * s
        local l = math.sqrt(px * px + py * py + pz * pz)
        local h = R + sin(s * math.pi) * haut
        pa:SetUnpacked(pos.x + px / l * h, pos.y + py / l * h, pos.z + pz / l * h)
        render.AddBeam(pa, R * 0.16 * (0.6 + 0.4 * sin(s * math.pi)), s * 2 + t * 0.6, Col(255, 200, 120, 255 * vie))
    end
    render.EndBeam()
end

--- tout ce qui entoure le corps (a dessiner dans la passe translucide) ; graine : decale les protuberances
function S.Halo(pos, R, t, eclat, graine)
    graine = graine or 0
    oeil:Set(EyePos())
    dirO:Set(oeil) dirO:Sub(pos)
    local d = dirO:Length()
    if d < 1 then return end
    dirO:Mul(1 / d)
    local pul = 0.88 + 0.12 * sin(t * 2.3) * sin(t * 0.7 + 1)
    local e = Clamp(eclat, 0, 1.5)
    -- seconde couche de plasma additive, legerement plus grande et tournant a contresens : la surface bout
    vdef:SetUnpacked(-t * 0.02, t * 0.009, 0)
    defil2:Identity()
    defil2:SetTranslation(vdef)
    MAT_PLASMA2:SetMatrix("$basetexturetransform", defil2)
    MAT_PLASMA2:SetVector("$color", Vector(0.34 * e, 0.17 * e, 0.05 * e))
    DessinerSphere(MAT_PLASMA2, pos, R * 1.025, -t * 6 + graine * 50)
    -- le volume : le bord s'assombrit (cl_rita_flammes.lua)
    if S.Bord then S.Bord(pos, R) end
    -- l'eclat de la face visible (le soleil « crame » au centre)
    pa:Set(dirO) pa:Mul(R * 1.02) pa:Add(pos)
    render.SetMaterial(MAT_COURONNE)
    render.DrawSprite(pa, R * 2.15, R * 2.15, Col(255, 214, 150, 85 * e * pul))
    -- couronne et rayons (derriere le corps, la profondeur les coupe sur le disque)
    render.DrawSprite(pos, R * 3.6 * pul, R * 3.6 * pul, Col(255, 190, 90, 235 * e))
    render.DrawSprite(pos, R * 5.2, R * 5.2, Col(255, 120, 30, 120 * e))
    render.SetMaterial(MAT_RAYONS)
    render.DrawQuadEasy(pos, dirO, R * 7.5, R * 7.5, Col(255, 214, 140, 170 * e * pul), t * 4 + graine * 40)
    render.DrawQuadEasy(pos, dirO, R * 6.2, R * 6.2, Col(255, 160, 60, 140 * e), -t * 6.5 + graine * 70)
    -- protuberances
    for k = 1, NB_ARCS do Arc(pos, R, t, k, graine, e) end
    -- brume de chaleur
    if MAT_CHALEUR and not MAT_CHALEUR:IsError() then
        render.SetMaterial(MAT_CHALEUR)
        render.DrawSprite(pos, R * 3.2, R * 3.2, Col(255, 255, 255, 255))
    end
    -- ce qui l'accompagne : couronne de flammes, faux qui tournoient, morceaux de feu, ciel orange
    if S.Flammes then
        S.Ciel(pos, R, e)
        S.Faux(pos, R, t, e, graine)
        S.Flammes(pos, R, t, e, graine)
        S.Morceaux(pos, R, t, e, graine)
    end
end

-- ── la lumiere : projetee (ombres) + dynamique ─────────────────────────────────────────────────────────────────
local lumieres = {}          -- cle -> { pt, vu }
local angBas = Angle(90, 0, 0)
function S.Lumiere(cle, pos, R, eclat, coul)
    local L = lumieres[cle]
    local now = RealTime()
    local loin = EyePos():DistToSqr(pos) > 6000 * 6000
    if not L then L = { vu = 0 } lumieres[cle] = L end
    L.vu = now
    if not loin then
        if not IsValid(L.pt) then
            local n = 0
            for _, l in pairs(lumieres) do if IsValid(l.pt) then n = n + 1 end end
            if n < 2 then
                L.pt = ProjectedTexture()
                L.pt:SetTexture("effects/flashlight/soft")
                L.pt:SetEnableShadows(true)
            end
        end
        if IsValid(L.pt) then
            L.pt:SetPos(pos)
            L.pt:SetAngles(angBas)
            L.pt:SetFOV(172)
            L.pt:SetNearZ(R * 0.95)
            L.pt:SetFarZ(R + 5200)
            -- 28/11 (joueurs : « trop lumineux, on ne voit rien », surtout sur la neige) : 5 + 8 -> 3 + 4
            L.pt:SetBrightness(3 + 4 * Clamp(eclat, 0, 1.5))
            L.pt:SetColor(coul or Color(255, 172, 96))
            L.pt:Update()
        end
    elseif IsValid(L.pt) then
        L.pt:Remove() L.pt = nil
    end
    local dl = DynamicLight(0x52490000 + (cle % 4096))
    if dl then
        dl.pos = pos
        dl.r, dl.g, dl.b = 255, 180, 90
        dl.brightness = 2 + 2.5 * Clamp(eclat, 0, 1.5)
        dl.decay = 3000
        dl.size = min(R * 14 + 800, 6000)
        dl.dietime = CurTime() + 0.15
        dl.noworld = false
    end
end
-- une lumiere que plus personne ne nourrit s'eteint
timer.Create("ArkRita_Lumieres", 0.25, 0, function()
    local now = RealTime()
    for cle, L in pairs(lumieres) do
        if now - L.vu > 0.3 then
            if IsValid(L.pt) then L.pt:Remove() end
            lumieres[cle] = nil
        end
    end
end)

-- ── l'ecran : eblouissement, chaleur ──────────────────────────────────────────────────────────────────────────
local ecran = { k = 0, cible = 0, pos = Vector(), R = 0, vis = 0 }
local pixvis
function S.Ecran(pos, R, eclat)
    local d = EyePos():Distance(pos)
    local k = Clamp(eclat, 0, 1.5) * Clamp(1.4 - d / 7000, 0, 1)
    if k > ecran.cible then
        ecran.cible = k
        ecran.pos:Set(pos)
        ecran.R = R
    end
end
local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0 }
hook.Add("PostDrawTranslucentRenderables", "ArkRita_Eblouir", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU then return end
    if ecran.cible <= 0.001 and ecran.k <= 0.001 then return end
    pixvis = pixvis or util.GetPixelVisibleHandle()
    ecran.vis = util.PixelVisible(ecran.pos, ecran.R * 0.9, pixvis)
    -- eclat d'objectif : visible a travers tout quand le soleil est en vue
    if ecran.vis > 0.01 then
        render.SetMaterial(MAT_ECLAT)
        cam.IgnoreZ(true)
        local s = ecran.R * 6 * ecran.vis
        render.DrawSprite(ecran.pos, s, s, Col(255, 230, 190, 110 * ecran.vis * min(ecran.k, 1)))
        cam.IgnoreZ(false)
    end
end)
local CMF = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0 }
hook.Add("RenderScreenspaceEffects", "ArkRita_Eclair", function()
    if not S.FlashT then return end
    local x = CurTime() - S.FlashT
    if x > 0.6 then S.FlashT = nil return end
    local d = EyePos():Distance(S.FlashPos)
    local k = (1 - x / 0.6) ^ 3 * Clamp(1.4 - d / 6000, 0, 1)
    if k <= 0.01 then return end
    -- 28/11 : cinema retire et eclair adouci (joueurs : « un flashbang », « on ne voit rien ») : un coup d'or bref
    CMF["$pp_colour_brightness"] = 0.08 * k
    CMF["$pp_colour_contrast"] = 1 - 0.04 * k
    CMF["$pp_colour_colour"] = 1 + 0.1 * k
    CMF["$pp_colour_addr"] = 0.06 * k
    CMF["$pp_colour_addg"] = 0.025 * k
    DrawColorModify(CMF)
end)
hook.Add("RenderScreenspaceEffects", "ArkRita_Chaleur", function()
    local ft = FrameTime()
    ecran.k = ecran.k + (ecran.cible - ecran.k) * min(1, ft * 6)
    ecran.cible = 0
    local k = ecran.k
    if k <= 0.01 then return end
    local v = (0.35 + 0.65 * (ecran.vis or 0)) * min(k, 1.2)
    -- 28/11 : chaleur divisee par deux environ (l'image se delavait en orange pendant toute la charge)
    CM["$pp_colour_brightness"] = 0.04 * v
    CM["$pp_colour_contrast"] = 1 + 0.08 * v
    CM["$pp_colour_colour"] = 1 + 0.15 * v
    CM["$pp_colour_addr"] = 0.03 * v
    CM["$pp_colour_addg"] = 0.012 * v
    CM["$pp_colour_mulr"] = 0.12 * v
    CM["$pp_colour_mulg"] = 0.03 * v
    DrawColorModify(CM)
end)

-- ── les braises ───────────────────────────────────────────────────────────────────────────────────────────────
local emetteur
local function Em(pos)
    if not emetteur then emetteur = ParticleEmitter(pos, false) end
    if emetteur then emetteur:SetPos(pos) end
    return emetteur
end
local vv = Vector()
--- etincelles qui s'arrachent de la surface (taux par seconde, dt de l'image) ; aspire = vers le centre.
--- Retour de Slayn (« on voit clairement les particules ») : plus de sprites ronds, des trainees fines etirees
--- dans le sens du mouvement, comme de vraies braises.
local MAT_ETINCELLE = Material("effects/spark")
function S.Braises(pos, R, taux, dt, aspire)
    local em = Em(pos)
    if not em then return end
    local n = taux * dt
    local entier = math.floor(n) + ((math.random() < n % 1) and 1 or 0)
    for _ = 1, min(entier, 12) do
        vv:SetUnpacked(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-0.6, 1))
        vv:Normalize()
        pa:Set(vv) pa:Mul(aspire and R * 2.2 or R * 1.02) pa:Add(pos)
        local p = em:Add(MAT_ETINCELLE, pa)
        if p then
            if aspire then vv:Mul(-R * 1.4) else vv:Mul(math.Rand(R * 0.8, R * 2.5)) vv.z = vv.z + R * 0.6 end
            p:SetVelocity(vv)
            p:SetDieTime(math.Rand(0.5, 1.2))
            p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(math.max(R * math.Rand(0.008, 0.02), 1)) p:SetEndSize(0)
            p:SetStartLength(R * math.Rand(0.15, 0.4)) p:SetEndLength(R * 0.05)
            p:SetColor(255, math.random(150, 210), math.random(60, 120))
            p:SetAirResistance(aspire and 0 or 60)
            p:SetGravity(aspire and vector_origin or UP * 60)
        end
    end
end

-- ── l'explosion ───────────────────────────────────────────────────────────────────────────────────────────────
local explosions = {}
-- 28/11 : 26 -> 9. Sur la neige, la lumiere projetee a 26 blanchissait tout l'ecran (85 % de pixels satures au banc).
local LUM_IMPACT = 9
function S.Explosion(pos, R)
    local E = { pos = Vector(pos), R = R, t0 = CurTime() }
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 40), endpos = pos - Vector(0, 0, R * 3 + 400), mask = MASK_SOLID_BRUSHONLY })
    E.sol = Vector(tr.HitPos) E.sol.z = E.sol.z + 4
    explosions[#explosions + 1] = E
    local T = RT.Tech and RT.Tech("rita_soleil_ardent") or {}
    local rayon = tonumber(T.rayon_explosion) or R * 2.7
    if S.MerDeFeu then S.MerDeFeu(E.sol, rayon * 0.85) end
    -- une lumiere projetee eblouissante au-dessus de l'impact : toute la zone s'illumine, avec ses ombres
    -- 18/12 (relais, meme regle que le Kirin) : seulement a moins de 6000 u, comme S.Lumiere plus haut. L'explosion part chez
    -- tous les clients (soleil en TRANSMIT_ALWAYS) et chacun, a toute distance, payait une lampe a OMBRES. De pres : identique ;
    -- de loin, la lumiere dynamique, la mer de feu et les particules restent.
    E.pt = EyePos():DistToSqr(pos) <= 6000 * 6000 and ProjectedTexture() or nil
    if IsValid(E.pt) then
        E.pt:SetTexture("effects/flashlight/soft")
        E.pt:SetEnableShadows(true)
        E.pt:SetPos(E.sol + Vector(0, 0, R * 3.5))
        E.pt:SetAngles(Angle(90, 0, 0))
        E.pt:SetFOV(174)
        E.pt:SetNearZ(20)
        E.pt:SetFarZ(R * 3.5 + 1500)
        E.pt:SetColor(Color(255, 165, 80))
        E.pt:SetBrightness(LUM_IMPACT)
        E.pt:Update()
    end
    S.FlashT, S.FlashPos = CurTime(), Vector(pos)
    local em = Em(pos)
    if em then
        -- 28/11 : 90 -> 60 boules, alpha 210 -> 120 ; vue de l'interieur (la cible), elles saturaient tout l'ecran
        for i = 1, 60 do
            vv:SetUnpacked(math.Rand(-1, 1), math.Rand(-1, 1), math.Rand(-0.2, 1))
            vv:Normalize()
            pa:Set(vv) pa:Mul(R * math.Rand(0.2, 0.9)) pa:Add(pos)
            local p = em:Add(i % 3 == 0 and S.MAT_BOULE2 or S.MAT_BOULE, pa)
            if p then
                vv:Mul(math.Rand(R * 1.2, R * 4))
                p:SetVelocity(vv)
                p:SetDieTime(math.Rand(1.2, 3.2))
                p:SetStartAlpha(120) p:SetEndAlpha(0)
                local s = R * math.Rand(0.35, 0.8)
                p:SetStartSize(s) p:SetEndSize(s * 2.4)
                p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-1, 1))
                p:SetColor(255, math.random(110, 190), math.random(30, 90))
                p:SetAirResistance(120)
                p:SetGravity(UP * 160)
            end
        end
        for i = 1, 26 do
            vv:SetUnpacked(math.Rand(-1, 1), math.Rand(-1, 1), 0)
            vv:Normalize()
            pa:Set(vv) pa:Mul(R * 0.5) pa:Add(E.sol)
            local p = em:Add(MAT_FUMEE, pa)
            if p then
                vv:Mul(R * math.Rand(3, 5))
                vv.z = math.Rand(10, 120)
                p:SetVelocity(vv)
                p:SetDieTime(math.Rand(2.5, 4.5))
                p:SetStartAlpha(160) p:SetEndAlpha(0)
                p:SetStartSize(R * 0.6) p:SetEndSize(R * 1.8)
                p:SetColor(90, 70, 60)
                p:SetAirResistance(80)
            end
        end
    end
    sound.Play("slayn/arkaia/arkaia_rita/soleil_explosion.wav", pos, 140, 100, 1)
end

local FLASH = 0.4
local function DessinerExplosions(opaque)
    local now = CurTime()
    for i = #explosions, 1, -1 do
        local E = explosions[i]
        local x = (now - E.t0)
        if x > 3.6 then
            if IsValid(E.pt) then E.pt:Remove() end
            table.remove(explosions, i)
        elseif not opaque then
            local R = E.R
            -- la boule de feu s'etend et pale
            local f = Clamp(x / 1.1, 0, 1)
            local rr = R * (1 + 1.8 * (1 - (1 - f) ^ 3))
            vdef:SetUnpacked(now * 0.03, now * 0.01, 0)
            defil2:Identity() defil2:SetTranslation(vdef)
            MAT_PLASMA2:SetMatrix("$basetexturetransform", defil2)
            local a = (1 - f) ^ 1.5
            -- 28/11 : boule de feu plus sombre (vue de l'interieur, elle blanchissait l'ecran)
            MAT_PLASMA2:SetVector("$color", Vector(0.75 * a, 0.45 * a, 0.2 * a))
            if a > 0.01 then DessinerSphere(MAT_PLASMA2, E.pos, rr, now * 20) end
            -- eclair
            if x < FLASH then
                local g = 1 - x / FLASH
                render.SetMaterial(MAT_COURONNE)
                -- eclair d'or, pas blanc pur ; 28/11 : plus petit et plus pale (il couvrait tout l'ecran de pres)
                render.DrawSprite(E.pos, R * 6 * (0.6 + 0.4 * g), R * 6 * (0.6 + 0.4 * g), Col(255, 205, 120, 110 * g * g))
                render.SetMaterial(MAT_ECLAT)
                render.DrawSprite(E.pos, R * 7, R * 7, Col(255, 178, 80, 80 * g * g))
            end
            -- deux ondes au sol, la seconde plus lente
            render.SetMaterial(MAT_ONDE)
            for k = 0, 1 do
                local xo = Clamp((x - k * 0.25) / (1.4 + k * 0.6), 0, 1)
                if xo > 0 and xo < 1 then
                    local s = R * (2 + 14 * (1 - (1 - xo) ^ 2)) * (1 - 0.3 * k)
                    render.DrawQuadEasy(E.sol, UP, s, s, Col(255, 190, 110, 255 * (1 - xo) ^ 1.2), now * 10)
                end
            end
            -- lumiere : la projetee faiblit en 3,5 s
            if IsValid(E.pt) then
                E.pt:SetBrightness(LUM_IMPACT * (1 - Clamp(x / 3.5, 0, 1)) ^ 1.5)
                E.pt:Update()
            end
            local dl = DynamicLight(0x52495000 + i)
            if dl then
                dl.pos = E.pos
                dl.r, dl.g, dl.b = 255, 170, 80
                dl.brightness = 5 * (1 - Clamp(x / 3, 0, 1))
                dl.decay = 4000
                dl.size = min(R * 24, 8000)
                dl.dietime = CurTime() + 0.1
            end
            S.Ecran(E.pos, R * 2, 1.0 * (1 - Clamp(x / 2.0, 0, 1)) ^ 2)
        end
    end
end
hook.Add("PostDrawTranslucentRenderables", "ArkRita_Explosions", function(bDepth, _, bSky3D)
    if bDepth or bSky3D or ARK_KIRI_RENDU or #explosions == 0 then return end
    DessinerExplosions(false)
end)

net.Receive("ArkRita_Explosion", function()
    local pos = net.ReadVector()
    local R = net.ReadFloat()
    S.Explosion(pos, R)
end)

