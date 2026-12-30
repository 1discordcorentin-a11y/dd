-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/custom_outline_cl.lua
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

if not CLIENT then return end

CustomOutline = CustomOutline or {}
local CO = CustomOutline

CO.Thickness = 1
CO.XRay      = true

local matFlat = Material("models/debug/debugwhite")
local rt      = nil
local matMask = nil

-- Une cible de rendu n'est jamais liberee avant la deconnexion (wiki GetRenderTarget). L'ancienne version en creait
-- une par taille d'ecran : chaque changement de resolution ou de fenetre en laissait une de plus en memoire video
-- (06/12/2026). La vue principale prend maintenant une cible plein ecran que le moteur retaille lui-meme, avec
-- EXACTEMENT les reglages de GetRenderTarget (profondeur separee, drapeaux 2|256, BGRA8888) : seule la taille suit
-- l'ecran. Elle ne sert que si ses dimensions sont celles de la vue ; sinon (vue imbriquee d'une autre taille,
-- moteur qui ne retaille pas), c'est l'ancienne cible par taille, gardee ici pour ne plus refaire son nom a chaque image.
local rtPlein = nil
local rtParTaille = {}

local function ensureRT()
    local w, h = ScrW(), ScrH()
    if w <= 0 or h <= 0 then return nil end
    if not rt or rt:Width() ~= w or rt:Height() ~= h then
        if not rtPlein then
            rtPlein = GetRenderTargetEx("CustomOutline_RT_Plein", w, h, RT_SIZE_FULL_FRAME_BUFFER,
                MATERIAL_RT_DEPTH_SEPARATE, bit.bor(2, 256), 0, IMAGE_FORMAT_BGRA8888)
        end
        if rtPlein and rtPlein:Width() == w and rtPlein:Height() == h then
            rt = rtPlein
        else
            local cle = w * 65536 + h
            rt = rtParTaille[cle]
            if not rt then
                rt = GetRenderTarget("CustomOutline_RT_" .. w .. "x" .. h, w, h, false)
                rtParTaille[cle] = rt
            end
        end
    end
    return rt
end

local function ensureMatMask(currentRT)
    if not matMask then
        matMask = CreateMaterial("CustomOutline_RTMat", "UnlitGeneric", {
            ["$basetexture"]        = currentRT:GetName(),
            ["$alphatest"]          = "1",
            ["$alphatestreference"] = "0.1",
            ["$vertexcolor"]        = "1",
            ["$vertexalpha"]        = "1",
            ["$pointsamplemag"]     = "1",
            ["$pointsamplemin"]     = "1",
        })
    else
        matMask:SetTexture("$basetexture", currentRT)
    end
    return matMask
end

-- ──────────────────────────────────────────────────────────────────────────
-- Pipeline pixel-perfect (épaisseur strictement identique à toute distance):
--   1. Phase 3D : silhouettes blanches → RT plein écran
--   2. Phase 2D : stencil sur silhouette originale, blit RT décalé 8 fois
--      en couleur d'outline uniquement là où stencil != 1
-- ──────────────────────────────────────────────────────────────────────────

-- PAS LA (08/11/2026) : un joueur mort, ou tombe pendant un convoi (cache,
-- couche la ou il se relevera), n'a plus de silhouette. Les pupilles
-- (Sharingan, Mugen, Kibutsuji, Izuno, Ketsuryugan...) le dessinaient jusqu'a
-- sa reapparition : on savait ou il allait revenir. Le corps cache est trace
-- quand meme par DrawModel, d'ou le tri ici, pour toutes les sources a la fois.
local function PasLa(ent)
    return ent:IsPlayer() and (not ent:Alive() or ent:GetNWBool("Ark_ConvoiTombe", false))
end

-- 09/12/2026 : passe 2D limitee aux cadres des cibles (ciseaux). Memes rectangles plein ecran, memes etats, dans le
-- meme ordre que plus bas, refaits par cadre : un pixel hors de tout cadre n'aurait recu aucun contour (le cadre d'une
-- cible couvre sa silhouette elargie de l'epaisseur), et un pixel vu par deux cadres recoit deux fois le meme resultat
-- (ecritures opaques, stencil pose sur les silhouettes seulement).
local function Cadres2D(mat, color, d, w, h, cadres, nc)
    cam.Start2D()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.ClearStencil()
    surface.SetMaterial(mat)
    for k = 0, nc - 1 do
        local b = k * 4
        render.SetScissorRect(cadres[b + 1], cadres[b + 2], cadres[b + 3], cadres[b + 4], true)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.OverrideColorWriteEnable(true, false)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.DrawTexturedRect(0, 0, w, h)
        render.OverrideColorWriteEnable(false)
        render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        surface.SetDrawColor(color.r, color.g, color.b, 255)
        surface.DrawTexturedRect(-d,  0, w, h)
        surface.DrawTexturedRect( d,  0, w, h)
        surface.DrawTexturedRect( 0, -d, w, h)
        surface.DrawTexturedRect( 0,  d, w, h)
        surface.DrawTexturedRect(-d, -d, w, h)
        surface.DrawTexturedRect( d, -d, w, h)
        surface.DrawTexturedRect(-d,  d, w, h)
        surface.DrawTexturedRect( d,  d, w, h)
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    render.SetStencilEnable(false)
    cam.End2D()
end

-- cadres, nc (09/12) : passe 2D limitee aux cadres des cibles (Cadres2D) ; nil = l'ancienne passe plein ecran.
local function RenderOutline(ents, color, thicknessPx, xray, cadres, nc)
    if not ents or #ents == 0 or not color then return end
    if thicknessPx <= 0 then thicknessPx = 1 end

    local curRT = ensureRT()
    if not curRT then return end
    local mat = ensureMatMask(curRT)
    local w, h = ScrW(), ScrH()

    render.PushRenderTarget(curRT)
    render.OverrideAlphaWriteEnable(true, true)
    render.Clear(0, 0, 0, 0, true, true)
    if xray then cam.IgnoreZ(true) end
    render.SuppressEngineLighting(true)
    render.MaterialOverride(matFlat)
    render.SetColorModulation(1, 1, 1)
    -- Flag lu par les hooks Pre/PostPlayerDraw purement MATERIAUX/FLEXES :
    -- chaque DrawModel ci-dessous re-declenche tous ces hooks, or sous
    -- MaterialOverride leurs effets sont invisibles (tout rend flat white).
    -- En guerre, chaque joueur en portee de pupille etait redessine avec la
    -- totalite de ses hooks cosmetiques — pour une silhouette unie. Les hooks
    -- qui dessinent de la GEOMETRIE (accessoires, katanas, chapeaux) ne
    -- testent pas ce flag : leur forme fait partie du contour.
    ARK_OutlinePass = true
    for i = 1, #ents do
        local ent = ents[i]
        if IsValid(ent) and not PasLa(ent) then ent:DrawModel() end
    end
    ARK_OutlinePass = false
    render.SetColorModulation(1, 1, 1)
    render.MaterialOverride(nil)
    render.SuppressEngineLighting(false)
    if xray then cam.IgnoreZ(false) end
    render.OverrideAlphaWriteEnable(false, false)
    render.PopRenderTarget()
    if cadres then return Cadres2D(mat, color, thicknessPx, w, h, cadres, nc) end

    cam.Start2D()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.SetStencilReferenceValue(1)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.ClearStencil()

    render.OverrideColorWriteEnable(true, false)
    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(0, 0, w, h)
    render.OverrideColorWriteEnable(false)

    render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    surface.SetDrawColor(color.r, color.g, color.b, 255)

    local d = thicknessPx
    surface.DrawTexturedRect(-d,  0, w, h)
    surface.DrawTexturedRect( d,  0, w, h)
    surface.DrawTexturedRect( 0, -d, w, h)
    surface.DrawTexturedRect( 0,  d, w, h)
    surface.DrawTexturedRect(-d, -d, w, h)
    surface.DrawTexturedRect( d, -d, w, h)
    surface.DrawTexturedRect(-d,  d, w, h)
    surface.DrawTexturedRect( d,  d, w, h)

    render.SetStencilEnable(false)
    cam.End2D()
end

-- Les systèmes (pupilles, jutsu, etc.) appellent CO.AddOutline depuis un hook
-- qui fire AVANT PostDrawTranslucentRenderables. Chaque source prepare un groupe
-- par couleur ; une nouvelle vue le remplace, sans l'empiler dans la meme frame.
local frameBuffer   = {}
local frameBufferFN = -1
local keyedEntries  = {}

function CO.AddOutline(ents, color, source)
    if not ents or not color then return end
    local fn = FrameNumber()
    if fn ~= frameBufferFN then
        frameBuffer   = {}
        keyedEntries  = {}
        frameBufferFN = fn
    end
    local previous = source and keyedEntries[source]
    if previous then
        previous.ents, previous.color = ents, color
        return
    end
    if #ents == 0 then return end
    local entry = { ents = ents, color = color }
    frameBuffer[#frameBuffer + 1] = entry
    if source then keyedEntries[source] = entry end
end

-- ──────────────────────────────────────────────────────────────────────────
-- 09/12/2026 (FPS des techniques) : une pupille active (Sharingan, Byakugan, Kibutsuji, Izuno, Soryugan, Ketsu)
-- refaisait tout le contour dans CHAQUE vue, reflet et refraction de l'eau compris ; redessinait chaque cible meme
-- dans le dos du joueur (os, tenue et accessoires recalcules pour un contour hors de l'ecran) ; et posait 9 rectangles
-- plein ecran par groupe (allies, ennemis, verrou) : en 1080p, 9 x 2 millions de pixels par groupe, que les petites
-- cartes graphiques paient. Maintenant (ark_contour_leger, defaut 1) :
--   - vue principale seulement (meme test que la radiographie du Byakugan : cible de rendu de l'eau = reflet) ;
--   - une cible dont la sphere englobante est entierement hors de l'ecran n'est plus redessinee ;
--   - les 9 rectangles n'ecrivent que dans le cadre de chaque cible gardee (cadres qui se chevauchent fusionnes ;
--     plus de 8 cadres ou plus de 60 % de l'ecran : un seul cadre, celui de toutes les cibles).
-- Rendu identique : la sphere est majoree (plus grand des rayons de collision et de rendu, x1,3 + 16 unites, echelle
-- du modele), et son cadre a l'ecran est pris aux deux profondeurs extremes, ce qui couvre aussi les bords du champ.
-- Tout pres de la camera, la profondeur est bornee a 1 unite (avant le plan proche) : la cible garde son cote de l'ecran.
-- Coupe-circuit : ark_contour_leger 0 (ancien chemin exact, vues de l'eau comprises).
-- ──────────────────────────────────────────────────────────────────────────
local cvLeger = GetConVar("ark_contour_leger")
    or CreateConVar("ark_contour_leger", "1", FCVAR_REPLICATED, "", 0, 1)

local function VueEau()
    local rt = render.GetRenderTarget()
    if not rt then return false end
    return string.find(string.lower(rt:GetName() or ""), "water", 1, true) ~= nil
end

-- Camera de la vue en cours : origine, axes, centre et focales en pixels, etalonnes par ToScreen a chaque image (aucune
-- hypothese sur le champ de vision ni sur l'ecran). Etalonnage aberrant : pas de tri, tout l'ecran (comme avant).
local ex, ey, ez, fx, fy, fz, rx, ry, rz, ux, uy, uz = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
local CX, CY, FX, FY = 0, 0, 0, 0
local function Etalonner()
    local e, a = EyePos(), EyeAngles()
    local f, r, u = a:Forward(), a:Right(), a:Up()
    ex, ey, ez = e.x, e.y, e.z
    fx, fy, fz, rx, ry, rz, ux, uy, uz = f.x, f.y, f.z, r.x, r.y, r.z, u.x, u.y, u.z
    local c = (e + f * 100):ToScreen()
    local p = (e + f * 100 + r * 100):ToScreen()
    local q = (e + f * 100 + u * 100):ToScreen()
    CX, CY = c.x, c.y
    FX, FY = p.x - c.x, c.y - q.y
    return c.visible and FX > 1 and FY > 1 and FX < 1e6 and FY < 1e6
end

local min, max, floor, ceil = math.min, math.max, math.floor, math.ceil
local cibles = {}                                                     -- cibles gardees d'un groupe (recyclee)
local cadres, nc = {}, 0                                              -- x1, y1, x2, y2 a la suite (recyclee)
local function Garder(ents, marge, w, h)
    local n = 0
    nc = 0
    local x1, y1, x2, y2 = w, h, 0, 0
    for i = 1, #ents do
        local ent = ents[i]
        if IsValid(ent) then
            local c = ent:WorldSpaceCenter()
            local mn, mx = ent:GetRenderBounds()
            local r = (max(ent:BoundingRadius(), mn:Distance(mx) * 0.5) * max(ent:GetModelScale() or 1, 1)) * 1.3 + 16
            local dx, dy, dz = c.x - ex, c.y - ey, c.z - ez
            local Z = dx * fx + dy * fy + dz * fz
            -- Profondeurs extremes de la sphere ; rien n'est dessine a moins d'une unite de l'oeil (plan proche du moteur :
            -- 3 a 7 unites), d'ou le plancher a 1 : une cible tout pres ne prend que son cote de l'ecran.
            local a1, a2 = max(Z - r, 1), Z + r
            if a2 > 1 then                                            -- pas entierement dans le dos
                local X = dx * rx + dy * ry + dz * rz
                local Y = dx * ux + dy * uy + dz * uz
                local xl, xh, yl, yh = X - r, X + r, Y - r, Y + r
                local bx1 = CX + FX * min(xl / a1, xl / a2) - marge
                local bx2 = CX + FX * max(xh / a1, xh / a2) + marge
                local by1 = CY - FY * max(yh / a1, yh / a2) - marge
                local by2 = CY - FY * min(yl / a1, yl / a2) + marge
                if bx2 >= 0 and bx1 <= w and by2 >= 0 and by1 <= h then
                    n = n + 1
                    cibles[n] = ent
                    bx1, by1 = max(floor(bx1), 0), max(floor(by1), 0)
                    bx2, by2 = min(ceil(bx2), w), min(ceil(by2), h)
                    if bx1 < x1 then x1 = bx1 end
                    if by1 < y1 then y1 = by1 end
                    if bx2 > x2 then x2 = bx2 end
                    if by2 > y2 then y2 = by2 end
                    local b = nc * 4
                    cadres[b + 1], cadres[b + 2], cadres[b + 3], cadres[b + 4] = bx1, by1, bx2, by2
                    nc = nc + 1
                end
            end
        end
    end
    for i = n + 1, #cibles do cibles[i] = nil end
    -- Fusion des cadres qui se chevauchent (3 passes au plus ; un reste de chevauchement ne coute qu'un peu de remplissage)
    for _ = 1, 3 do
        local fusion = false
        local i = 0
        while i < nc do
            local a = i * 4
            local j = i + 1
            while j < nc do
                local b = j * 4
                if cadres[b + 1] <= cadres[a + 3] and cadres[a + 1] <= cadres[b + 3]
                    and cadres[b + 2] <= cadres[a + 4] and cadres[a + 2] <= cadres[b + 4] then
                    cadres[a + 1], cadres[a + 2] = min(cadres[a + 1], cadres[b + 1]), min(cadres[a + 2], cadres[b + 2])
                    cadres[a + 3], cadres[a + 4] = max(cadres[a + 3], cadres[b + 3]), max(cadres[a + 4], cadres[b + 4])
                    local l = (nc - 1) * 4
                    cadres[b + 1], cadres[b + 2] = cadres[l + 1], cadres[l + 2]
                    cadres[b + 3], cadres[b + 4] = cadres[l + 3], cadres[l + 4]
                    nc = nc - 1
                    fusion = true
                else
                    j = j + 1
                end
            end
            i = i + 1
        end
        if not fusion then break end
    end
    local aire = 0
    for k = 0, nc - 1 do
        local b = k * 4
        aire = aire + (cadres[b + 3] - cadres[b + 1]) * (cadres[b + 4] - cadres[b + 2])
    end
    if nc > 8 or aire > 0.6 * w * h then
        cadres[1], cadres[2], cadres[3], cadres[4] = x1, y1, x2, y2
        nc = n > 0 and 1 or 0
    end
    return n
end
CO.Garder, CO.Etalonner, CO.Cibles, CO.Cadres = Garder, Etalonner, cibles, cadres     -- tests

hook.Add("PostDrawTranslucentRenderables", "CustomOutline:Render", function(bDepth, bSky)
    if bDepth or bSky then return end
    if frameBufferFN ~= FrameNumber() or #frameBuffer == 0 then return end
    if not cvLeger:GetBool() then
        CO.DernierRendu = frameBufferFN                               -- surveillance du soir (pupille de soi)
        for i = 1, #frameBuffer do
            local o = frameBuffer[i]
            RenderOutline(o.ents, o.color, CO.Thickness, CO.XRay)
        end
        return
    end
    if VueEau() then return end
    CO.DernierRendu = frameBufferFN
    local trier = Etalonner()
    local w, h = ScrW(), ScrH()
    local marge = max(CO.Thickness, 1) + 2
    for i = 1, #frameBuffer do
        local o = frameBuffer[i]
        if trier then
            if Garder(o.ents, marge, w, h) > 0 and nc > 0 then
                RenderOutline(cibles, o.color, CO.Thickness, CO.XRay, cadres, nc)
            end
        else
            RenderOutline(o.ents, o.color, CO.Thickness, CO.XRay)
        end
    end
end)

_G.CustomOutline = CO

