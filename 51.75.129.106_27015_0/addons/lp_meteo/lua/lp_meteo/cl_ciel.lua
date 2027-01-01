-- oink.industries
-- lua source: addons/lp_meteo/lua/lp_meteo/cl_ciel.lua
--[[-------------------------------------------------------------------------
    lp_meteo : ciel 3D (client)
    Dessiné juste après le ciel 2D de la carte (PostDraw2DSkyBox), qu'il remplace entièrement :
      1. dôme : zénith → horizon (horizon = couleur du brouillard : aucune couture avec le monde) ;
      2. lueur du couchant, étoiles, soleil, lune ;
      3. deux couches de nuages qui défilent avec le vent (cumulus épars + couche dense).
    Coût : tout est préparé UNE fois au chargement (maillages statiques, textures de nuages
    générées dans des render targets à partir des fumées HL2). Par image : 4 maillages + quelques
    sprites, aucune allocation, aucun calcul par sommet. Le monde, dessiné ensuite, recouvre le ciel.
    lp_meteo_ciel 0 : revenir au ciel d'origine de la carte (par joueur).
---------------------------------------------------------------------------]]
local cfg = LPMeteo.Config
local cc = cfg.Ciel
local E = LPMeteo.Etat
local sin, cos, rad, exp, max, min, Clamp = math.sin, math.cos, math.rad, math.exp, math.max, math.min, math.Clamp
local cvCiel = CreateClientConVar("lp_meteo_ciel", "1", true, false, "Ciel 3D de Liberty Paris (0 = ciel d'origine de la carte)")

local ZERO = Vector(0, 0, 0)
local R_DOME = 400          -- rayon du dôme (unités de « l'espace ciel », caméra au centre)
local H_NUAGES, L_NUAGES = 60, 1400   -- couche de nuages : hauteur et demi-largeur (≈ 2,5° au-dessus de l'horizon au bord)
local Z_LOIN = 4000

---------------------------------------------------------------- matériaux
local function materiau(nom, extra)
    local t = { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1, ["$nocull"] = 1, ["$nofog"] = 1 }
    for k, v in pairs(extra or {}) do t[k] = v end
    return CreateMaterial(nom, "UnlitGeneric", t)
end
local M_FOND = materiau("LPMeteoCielFond")        -- couleur du zénith, opaque
local M_BANDE = materiau("LPMeteoCielBande")      -- couleur de l'horizon, s'efface en montant
local M_EPARS = materiau("LPMeteoNuagesEpars")
local M_DENSE = materiau("LPMeteoNuagesDense")
local GLOW = Material("sprites/light_glow02_add_noz")
if GLOW:IsError() then GLOW = Material("sprites/light_glow02_add") end

---------------------------------------------------------------- maillages statiques (construits une fois)
local function smooth(a, b, x) local t = Clamp((x - a) / (b - a), 0, 1) return t * t * (3 - 2 * t) end

local function sommet(liste, pos, u, v, a)
    liste[#liste + 1] = { pos = pos, u = u, v = v, color = Color(255, 255, 255, a) }
end

-- sphère : élévations plus serrées près de l'horizon (le dégradé y est le plus visible)
local ELEV = { -90, -40, -15, -5, 0, 2, 5, 9, 14, 20, 28, 38, 50, 64, 78, 90 }
local function dome(alpha)
    local tri, seg = {}, 36
    local function pt(e, k)
        local er, ar = rad(e), k / seg * math.pi * 2
        return Vector(cos(er) * cos(ar) * R_DOME, cos(er) * sin(ar) * R_DOME, sin(er) * R_DOME), alpha(e)
    end
    for i = 1, #ELEV - 1 do
        for k = 0, seg - 1 do
            local p1, a1 = pt(ELEV[i], k)
            local p2, a2 = pt(ELEV[i], k + 1)
            local p3, a3 = pt(ELEV[i + 1], k + 1)
            local p4, a4 = pt(ELEV[i + 1], k)
            sommet(tri, p1, 0, 0, a1) sommet(tri, p2, 0, 0, a2) sommet(tri, p3, 0, 0, a3)
            sommet(tri, p1, 0, 0, a1) sommet(tri, p3, 0, 0, a3) sommet(tri, p4, 0, 0, a4)
        end
    end
    local m = Mesh()
    m:BuildFromTriangles(tri)
    return m
end

-- couche de nuages : plan au-dessus de la caméra, s'efface vers l'horizon ; rep = répétitions de la texture
local function plan(rep, z)
    local tri, n = {}, 22
    local function pt(i, k)
        local x, y = (i / n * 2 - 1), (k / n * 2 - 1)
        local r = math.sqrt(x * x + y * y)
        local a = 255 * (1 - smooth(0.28, 0.97, r))
        return Vector(x * L_NUAGES, y * L_NUAGES, z), x * rep, y * rep, a
    end
    for i = 0, n - 1 do
        for k = 0, n - 1 do
            local p1, u1, v1, a1 = pt(i, k)
            local p2, u2, v2, a2 = pt(i + 1, k)
            local p3, u3, v3, a3 = pt(i + 1, k + 1)
            local p4, u4, v4, a4 = pt(i, k + 1)
            if a1 + a2 + a3 + a4 > 0 then
                sommet(tri, p1, u1, v1, a1) sommet(tri, p2, u2, v2, a2) sommet(tri, p3, u3, v3, a3)
                sommet(tri, p1, u1, v1, a1) sommet(tri, p3, u3, v3, a3) sommet(tri, p4, u4, v4, a4)
            end
        end
    end
    local m = Mesh()
    m:BuildFromTriangles(tri)
    return m
end

local MESH_FOND, MESH_BANDE, MESH_EPARS, MESH_DENSE
local function construireMaillages()
    MESH_FOND = dome(function() return 255 end)
    -- l'horizon remonte en douceur : opaque sous l'horizon, ~37 % à 12°, presque rien au zénith
    MESH_BANDE = dome(function(e) if e <= 0 then return 255 end return 255 * exp(-e / 12) end)
    MESH_EPARS = plan(2.6, H_NUAGES)
    MESH_DENSE = plan(1.5, H_NUAGES + 6)
end

---------------------------------------------------------------- textures de nuages (générées une fois)
-- Liste déterministe de « bouffées » (fumées HL2 superposées) : partagée avec l'aperçu hors jeu.
local TAILLE = 1024
function LPMeteo.BouffeesNuages(genre)
    local r = genre == "dense" and 7 or 3
    local function alea() r = (r * 16807) % 2147483647 return r / 2147483647 end
    local l = {}
    local function ajouter(x, y, rayon, a, c)
        l[#l + 1] = { x = x % TAILLE, y = y % TAILLE, r = rayon, a = a, c = c, rot = alea() * 360, s = 1 + math.floor(alea() * 9) }
    end
    if genre == "dense" then
        -- couche continue : grosses bouffées pâles, puis du relief (zones plus sombres et plus claires)
        for _ = 1, 230 do ajouter(alea() * TAILLE, alea() * TAILLE, 120 + alea() * 150, 70 + alea() * 50, 215 + alea() * 40) end
        for _ = 1, 90 do ajouter(alea() * TAILLE, alea() * TAILLE, 70 + alea() * 90, 60 + alea() * 50, 150 + alea() * 40) end
        for _ = 1, 140 do ajouter(alea() * TAILLE, alea() * TAILLE, 40 + alea() * 70, 60 + alea() * 60, 235 + alea() * 20) end
    else
        -- cumulus : amas séparés, cœur dense, bords effilochés, base légèrement plus sombre
        for _ = 1, 30 do
            local cx, cy, rc = alea() * TAILLE, alea() * TAILLE, 50 + alea() * 90
            local n = 8 + math.floor(alea() * 12)
            for _ = 1, n do
                local ang, d = alea() * math.pi * 2, alea() * rc
                local x, y = cx + cos(ang) * d * 1.4, cy + sin(ang) * d * 0.8
                ajouter(x, y, 30 + alea() * 70, 110 + alea() * 100, (y > cy) and (190 + alea() * 30) or (235 + alea() * 20))
            end
            for _ = 1, 4 do ajouter(cx + (alea() - 0.5) * rc * 3, cy + (alea() - 0.5) * rc * 1.5, 25 + alea() * 35, 40 + alea() * 40, 245) end
        end
    end
    return l
end

local FUMEES = {}
local function fumee(i)
    if FUMEES[i] then return FUMEES[i] end
    local tex = string.format("particle/smokesprites_%04d", i)
    local m = CreateMaterial("LPMeteoFumee" .. i, "UnlitGeneric", { ["$basetexture"] = tex, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$translucent"] = 1 })
    local tx = m:GetTexture("$basetexture")
    if not tx or tx:IsError() then m = Material("particle/particle_smokegrenade") end
    FUMEES[i] = m
    return m
end

local textures = {}
local function genererTexture(genre)
    local rt = GetRenderTargetEx("LPMeteoNuages_" .. genre, TAILLE, TAILLE, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
    render.PushRenderTarget(rt)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0, true, true)
    cam.Start2D()
    -- alpha correctement cumulé dans la texture (sinon les bouffées se « percent » entre elles)
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
    for _, b in ipairs(LPMeteo.BouffeesNuages(genre)) do
        surface.SetMaterial(fumee(b.s))
        surface.SetDrawColor(b.c, b.c, b.c, b.a)
        local d = b.r * 2
        -- texture raccordable : on redessine de l'autre côté ce qui déborde d'un bord
        for dx = -1, 1 do
            for dy = -1, 1 do
                local x, y = b.x + dx * TAILLE, b.y + dy * TAILLE
                if x + b.r > 0 and x - b.r < TAILLE and y + b.r > 0 and y - b.r < TAILLE then
                    surface.DrawTexturedRectRotated(x, y, d, d, b.rot)
                end
            end
        end
    end
    render.OverrideBlend(false)
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
    textures[genre] = rt
    return rt
end

local pret = false
local function preparer()
    local t = SysTime()
    construireMaillages()
    M_EPARS:SetTexture("$basetexture", genererTexture("epars"))
    M_DENSE:SetTexture("$basetexture", genererTexture("dense"))
    pret = true
    LPMeteo.CielPrepare = (SysTime() - t) * 1000
end
-- générées dans un contexte 2D sûr (premier HUDPaint), puis plus jamais (sauf changement de résolution)
hook.Add("HUDPaint", "LPMeteo.PreparerCiel", function()
    hook.Remove("HUDPaint", "LPMeteo.PreparerCiel")
    local ok, err = pcall(preparer)
    if not ok then ErrorNoHalt("[LP:météo] ciel 3D indisponible : " .. tostring(err) .. "\n") end
end)
hook.Add("OnScreenSizeChanged", "LPMeteo.Ciel", function()
    if not pret then return end
    hook.Add("HUDPaint", "LPMeteo.PreparerCiel", function()
        hook.Remove("HUDPaint", "LPMeteo.PreparerCiel")
        pcall(function()
            M_EPARS:SetTexture("$basetexture", genererTexture("epars"))
            M_DENSE:SetTexture("$basetexture", genererTexture("dense"))
        end)
    end)
end)

---------------------------------------------------------------- étoiles (fixes)
local ETOILES = {}
do
    local r = 1
    local function alea() r = (r * 16807) % 2147483647 return r / 2147483647 end
    for i = 1, cc.Etoiles or 220 do
        local lacet, haut = alea() * math.pi * 2, 0.06 + alea() * 0.94
        local c = math.sqrt(1 - haut * haut)
        local eclat = alea()
        eclat = eclat * eclat                                  -- beaucoup d'étoiles faibles, quelques brillantes
        ETOILES[i] = { Vector(math.cos(lacet) * c * 300, math.sin(lacet) * c * 300, haut * 300), 1.4 + eclat * 3.2, alea() * 6, 0.35 + 0.65 * eclat, alea() < 0.15 }
    end
end

---------------------------------------------------------------- dessin
local vec = Vector(0, 0, 0)
local function couleur(m, c, a)
    vec.x, vec.y, vec.z = c[1] / 255, c[2] / 255, c[3] / 255
    m:SetVector("$color", vec)
    m:SetFloat("$alpha", a)
end
local mt1, mt2 = Matrix(), Matrix()
local dec1, dec2 = Vector(0, 0, 0), Vector(0, 0, 0)
local off1, off2 = 0, 0
local cSprite = Color(255, 255, 255, 255)
local c3 = { 0, 0, 0 }
local function sprite(pos, taille, r, g, b, a)
    if a <= 1 then return end
    cSprite.r, cSprite.g, cSprite.b, cSprite.a = r, g, b, min(a, 255)
    render.DrawSprite(pos, taille, taille, cSprite)
end

function LPMeteo.CielActif() return pret and cvCiel:GetBool() and E.recu end

hook.Add("PostDraw2DSkyBox", "LPMeteo.Ciel", function()
    if not LPMeteo.CielActif() then return end
    local v = LPMeteo.Calculer()
    local p = v.p
    local fl = v.flash
    -- vent : les nuages défilent (plus vite sous la pluie), en continu même pendant les transitions
    local dt = min(FrameTime(), 0.1)
    local vent = (cc.Vent or 0.0016) * (1 + 1.5 * p.pluie * (1 - (p.neige or 0)) + 1.2 * (p.vent or 0))   -- 1.5.0 : tempête
    off1 = (off1 + dt * vent) % 1
    off2 = (off2 + dt * vent * 0.6) % 1
    local va = rad(cc.VentAngle or 25)
    dec1.x, dec1.y = cos(va) * off1, sin(va) * off1
    dec2.x, dec2.y = cos(va + 0.2) * off2, sin(va + 0.2) * off2
    mt1:SetTranslation(dec1)
    mt2:SetTranslation(dec2)
    M_EPARS:SetMatrix("$basetexturetransform", mt1)
    M_DENSE:SetMatrix("$basetexturetransform", mt2)

    local vs = render.GetViewSetup and render.GetViewSetup()
    cam.Start3D(ZERO, EyeAngles(), vs and vs.fov or nil, nil, nil, nil, nil, 1, Z_LOIN)
    render.OverrideDepthEnable(true, false)
        -- 1. dôme
        local z, h = v.zenith, v.horizon
        couleur(M_FOND, z, 1)
        render.SetMaterial(M_FOND)
        MESH_FOND:Draw()
        couleur(M_BANDE, h, 1)
        render.SetMaterial(M_BANDE)
        MESH_BANDE:Draw()

        -- 2. astres (cachés par la brume ; les nuages, dessinés ensuite, les voilent naturellement)
        local voile = 1 - v.epais
        local couvert = v.couvert
        local elev, dir = LPMeteo.Soleil(v.h)
        render.SetMaterial(GLOW)
        if v.nuit > 0.02 then
            local ae = v.nuit * voile * (1 - couvert) * (1 - p.pluie)
            if ae > 0.02 then
                local t = RealTime()
                for i = 1, #ETOILES do
                    local s = ETOILES[i]
                    local sc = s[2] * (0.8 + 0.2 * sin(t * 1.7 + s[3]))
                    if s[5] then sprite(s[1], sc, 255, 236, 214, 255 * ae * s[4]) else sprite(s[1], sc, 214, 226, 255, 255 * ae * s[4]) end
                end
            end
        end
        local clair = voile * (1 - couvert * 0.85)
        if elev > -0.15 then
            local pos = dir * 300
            local bas = Clamp(elev * 6 + 0.6, 0, 1)                       -- se couche derrière l'horizon
            -- grande lueur chaude autour du soleil couchant / levant
            sprite(pos, 620, 255, 150, 90, 140 * v.crep * clair)
            sprite(pos, 300, 255, 214 - 50 * v.crep, 170 - 80 * v.crep, 110 * clair * bas)
            sprite(pos, 46, 255, 246 - 40 * v.crep, 226 - 90 * v.crep, 255 * clair * bas)
        end
        if elev < 0.15 then
            local pos = -dir * 300
            local haut = Clamp(-elev * 6 + 0.6, 0, 1)
            sprite(pos, 200, 140, 165, 225, 55 * clair * haut * v.nuit)     -- halo
            sprite(pos, 52, 205, 218, 250, 170 * clair * haut * v.nuit)
            sprite(pos, 30, 238, 242, 255, 255 * clair * haut * v.nuit)     -- disque
        end

        -- 3. nuages : couche dense (temps couvert) puis cumulus épars ; l'éclair les illumine
        local nc = v.nuage
        local fx = fl * 150
        c3[1], c3[2], c3[3] = min(nc[1] + fx, 255), min(nc[2] + fx, 255), min(nc[3] + fx * 1.1, 255)
        local aDense = smooth(0.25, 0.9, p.nuages) * voile
        local aEpars = Clamp((cc.NuagesBeauTemps or 0.45) + p.nuages * 0.9, 0, 1) * voile * (1 - aDense * 0.55)
        if aDense > 0.01 then
            couleur(M_DENSE, c3, aDense)
            render.SetMaterial(M_DENSE)
            MESH_DENSE:Draw()
        end
        if aEpars > 0.01 then
            couleur(M_EPARS, c3, aEpars)
            render.SetMaterial(M_EPARS)
            MESH_EPARS:Draw()
        end
    render.OverrideDepthEnable(false)
    cam.End3D()
end)

