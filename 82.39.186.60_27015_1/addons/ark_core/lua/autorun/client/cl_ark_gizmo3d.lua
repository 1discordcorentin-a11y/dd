-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_gizmo3d.lua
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

--
-- ARK_GIZMO3D : éditeur de position 3D générique (style Hammer).
-- Flèches de translation + anneaux de rotation cliquables, drag en
-- temps réel, caméra orbitale (clic droit) et zoom (molette).
--
-- ARK_GIZMO3D.Open({
--     title  = "Position : ...",
--     sub    = "Pour ton personnage",                     -- optionnel : sous-titre de l'entete
--     modes  = { { key, label, composition = "l2w"|"fru", getAnchor = fn() -> pos, ang, defaults = {x..r}, freezeAnchor = true }, ... },
--       freezeAnchor : fige l'ancre (capturée 1 fois) pour des poignées immobiles malgré l'anim ;
--       appeler ARK_GIZMO3D.InvalidateAnchor() pour re-capturer (ex: changement d'os).
--     values = { [modeKey] = table live {x,y,z,p,w,r} },  -- mutée en place (preview temps réel)
--     drawGhost = fn(modeKey, pos, ang),                  -- optionnel : rendu fantôme / sync par-frame
--     extras = {                                          -- optionnel : champs supplémentaires
--         fields = {
--             -- valeur externe, pilotée par l'appelant :
--             { label, min, max, decimals, step, color, get = fn, set = fn },
--             -- OU valeur rangée dans values[mode][field], donc PAR MODE et
--             -- remise à zéro par « Réinitialiser ce mode » (mets-la dans
--             -- mode.defaults) ; isScale la branche en plus sur la poignée
--             -- centrale du gizmo (taille uniforme à la souris) :
--             { label = "Taille", field = "s", isScale = true, min = 0.05, max = 10 },
--         },
--         combo  = { label, choices = { {text, value}, ... }, get = fn, set = fn,
--                    default = valeur },  -- default : repris par « Reinitialiser ce mode »
--     },
--     onSave = fn(), onClose = fn(),
-- })
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_GIZMO3D = ARK_GIZMO3D or {}

-- ── purge anti-refresh ──
-- En cas de lua_refresh pendant une session d'édition, les hooks de
-- l'ancienne instance survivent avec leur ancien state en upvalue :
-- l'animation du joueur restait figée à vie (plus d'idle du tout).
-- On purge donc toute session orpheline au chargement du fichier.
hook.Remove("CalcView", "ARK_Gizmo3D_Camera")
hook.Remove("Think", "ARK_Gizmo3D_Think")
hook.Remove("PostDrawTranslucentRenderables", "ARK_Gizmo3D_Draw")
hook.Remove("HUDPaint", "ARK_Gizmo3D_HUD")
hook.Remove("UpdateAnimation", "ARK_Gizmo3D_FreezeAnim")
if IsValid(ARK_GIZMO3D._basePanel) then ARK_GIZMO3D._basePanel:Remove() end
ARK_GIZMO3D._basePanel = nil
if IsValid(LocalPlayer()) then LocalPlayer():SetPlaybackRate(1) end

-- La session orpheline ne peut plus se nettoyer seule : son `state` est captif
-- des closures du fichier qu'on vient de remplacer. Son onClose est donc garde
-- sur la table globale, la seule chose qui survive au re-include — sans lui les
-- fantomes ClientsideModel fuyaient et l'etat d'edition (ArkSwordEditing,
-- ArkKatanaEditing...) restait pose, laissant l'arme en mode edition a vie.
if ARK_GIZMO3D._activeOnClose then
    local orphan = ARK_GIZMO3D._activeOnClose
    ARK_GIZMO3D._activeOnClose = nil
    pcall(orphan)
end

local state = nil

local AXIS_COLORS = {
    x = Color(231, 76, 60),
    y = Color(46, 204, 113),
    z = Color(52, 152, 219),
}
local RING_COLORS = {
    p = Color(231, 76, 60),
    w = Color(46, 204, 113),
    r = Color(52, 152, 219),
}
local COL_HOVER  = Color(255, 220, 60)
local COL_ACTIVE = Color(255, 255, 255)
-- repere central du gizmo : couleur posee ici, jamais construite dans le rendu
local COL_CENTER = Color(255, 255, 255, 220)

-- Nom affiche d'un champ dans la bulle sous la souris ("W" ne disait pas "Yaw").
-- Les couleurs de la FENETRE viennent d'ARK_UI, lu a l'ouverture (voir UI).
local NOM_CHAMP = { x = "X", y = "Y", z = "Z", p = "Pitch", w = "Yaw", r = "Roll" }

local ABS_MAX = 500

-- Decalage (px) du rapport de distances qui pilote la poignee de taille.
-- Voir UpdateDrag : garantit un rapport de 1 a mouvement nul et fixe la
-- sensibilite du geste.
local SCALE_PIVOT = 40

-- ───────────────────────────── maths ─────────────────────────────

local function RayClosestToAxis(ro, rd, origin, dir)
    -- point le plus proche entre le rayon souris et la droite de l'axe
    -- retourne : distance rayon<->axe, t (param sur l'axe), point sur l'axe
    local w = origin - ro
    local b = dir:Dot(rd)
    local d = dir:Dot(w)
    local e = rd:Dot(w)
    local denom = 1 - b * b
    if math.abs(denom) < 1e-6 then return math.huge, 0, origin end
    local t = (b * e - d) / denom
    local s = (e - b * d) / denom
    if s < 0 then return math.huge, 0, origin end
    local pAxis = origin + dir * t
    local pRay = ro + rd * s
    return pAxis:Distance(pRay), t, pAxis
end

local function RayPlane(ro, rd, center, normal)
    local denom = rd:Dot(normal)
    if math.abs(denom) < 1e-6 then return nil end
    local s = (center - ro):Dot(normal) / denom
    if s <= 0 then return nil end
    return ro + rd * s
end

local function SignedAngleAround(normal, fromVec, toVec)
    local f = fromVec:GetNormalized()
    local t = toVec:GetNormalized()
    local cross = f:Cross(t)
    local deg = math.deg(math.atan2(cross:Dot(normal), f:Dot(t)))
    return deg
end

-- ancre du mode, éventuellement figée : avec freezeAnchor, on capture la
-- transform de l'os une fois et on la réutilise, pour que les poignées du
-- gizmo restent immobiles malgré l'animation idle du joueur (l'os bouge).
local function GetModeAnchor(mode)
    if mode.freezeAnchor and state and state.anchorCache and state.anchorCache[mode.key] then
        local c = state.anchorCache[mode.key]
        return c.pos, c.ang
    end
    local p, a = mode.getAnchor()
    if p and a and mode.freezeAnchor and state then
        state.anchorCache = state.anchorCache or {}
        state.anchorCache[mode.key] = { pos = Vector(p), ang = Angle(a.p, a.y, a.r) }
    end
    return p, a
end

function ARK_GIZMO3D.InvalidateAnchor()
    if state then state.anchorCache = {} end
end

-- relit les champs du panneau apres un changement fait par l'appelant dans `values` (ex : le choix d'une place du
-- Miroir du Souverain remet les chiffres de son mode) ; ce qui passe par le gizmo (SetVal) les relit deja
function ARK_GIZMO3D.RefreshEntries()
    if state and state.RefreshEntries then state.RefreshEntries() end
end

-- ancre courante (figée si freezeAnchor) d'un mode — pour aligner un
-- fantôme externe sur les poignées du gizmo
function ARK_GIZMO3D.GetAnchor(modeKey)
    if not state then return end
    local mode = state.modesByKey and state.modesByKey[modeKey or state.modeKey]
    if not mode then return end
    return GetModeAnchor(mode)
end

-- transform de l'item selon la composition d'ancrage du mode
local function ComputeItemTransform(mode, vals)
    local anchorPos, anchorAng = GetModeAnchor(mode)
    if not anchorPos or not anchorAng then return nil end

    local off = Vector(tonumber(vals.x) or 0, tonumber(vals.y) or 0, tonumber(vals.z) or 0)
    local oa  = Angle(tonumber(vals.p) or 0, tonumber(vals.w) or 0, tonumber(vals.r) or 0)

    if mode.composition == "fru" then
        local p = anchorPos
            + anchorAng:Forward() * off.x
            + anchorAng:Right()   * off.y
            + anchorAng:Up()      * off.z
        local a = Angle(anchorAng.p, anchorAng.y, anchorAng.r)
        a:RotateAroundAxis(a:Up(),      oa.y)
        a:RotateAroundAxis(a:Right(),   oa.p)
        a:RotateAroundAxis(a:Forward(), oa.r)
        return p, a, anchorPos, anchorAng
    end

    local p, a = LocalToWorld(off, oa, anchorPos, anchorAng)
    return p, a, anchorPos, anchorAng
end

-- directions monde correspondant aux champs x/y/z de l'offset
local function AxisDirs(mode, anchorPos, anchorAng)
    if mode.composition == "fru" then
        return anchorAng:Forward(), anchorAng:Right(), anchorAng:Up()
    end
    local px = LocalToWorld(Vector(1, 0, 0), angle_zero, anchorPos, anchorAng)
    local py = LocalToWorld(Vector(0, 1, 0), angle_zero, anchorPos, anchorAng)
    local pz = LocalToWorld(Vector(0, 0, 1), angle_zero, anchorPos, anchorAng)
    return (px - anchorPos):GetNormalized(), (py - anchorPos):GetNormalized(), (pz - anchorPos):GetNormalized()
end

-- ─────────────────────────── session ────────────────────────────

local function CurrentMode()
    if not state then return nil end
    return state.modesByKey[state.modeKey]
end

local function GetVals()
    return state and state.values[state.modeKey]
end

-- minV/maxV/decimals : bornes propres a un champ extra (ex : la taille, qui
-- vit entre 0.05 et 10 et non entre -500 et 500 comme une position).
local function SetVal(field, val, minV, maxV, decimals)
    local vals = GetVals()
    if not vals then return end
    val = math.Clamp(tonumber(val) or 0, minV or -ABS_MAX, maxV or ABS_MAX)
    vals[field] = math.Round(val, decimals or 2)
    if state and state.RefreshEntries then state.RefreshEntries() end
end

local function Cleanup()
    if not state then return end
    hook.Remove("CalcView", "ARK_Gizmo3D_Camera")
    hook.Remove("Think", "ARK_Gizmo3D_Think")
    hook.Remove("PostDrawTranslucentRenderables", "ARK_Gizmo3D_Draw")
    hook.Remove("HUDPaint", "ARK_Gizmo3D_HUD")
    hook.Remove("UpdateAnimation", "ARK_Gizmo3D_FreezeAnim")
    -- rend l'animation au joueur
    local lp = LocalPlayer()
    if IsValid(lp) then lp:SetPlaybackRate(1) end
    local base = state.base
    local onClose = state.onClose
    state = nil
    ARK_GIZMO3D._basePanel = nil
    ARK_GIZMO3D._activeOnClose = nil
    if IsValid(base) then base:Remove() end
    if onClose then onClose() end
end

function ARK_GIZMO3D.Close()
    Cleanup()
end

function ARK_GIZMO3D.IsOpen()
    return state ~= nil
end

-- ──────────────────────────── rendu ─────────────────────────────

local function BuildGizmoGeometry()
    local mode = CurrentMode()
    local vals = GetVals()
    if not mode or not vals then return nil end

    local itemPos, itemAng, anchorPos, anchorAng = ComputeItemTransform(mode, vals)
    if not itemPos then return nil end

    local dx, dy, dz = AxisDirs(mode, anchorPos, anchorAng)
    local L = math.Clamp((state.camDist or 120) * 0.18, 10, 30)
    local R = L * 0.72

    return {
        itemPos = itemPos, itemAng = itemAng,
        anchorPos = anchorPos, anchorAng = anchorAng,
        arrowLen = L, ringRadius = R,
        arrows = {
            { field = "x", dir = dx },
            { field = "y", dir = dy },
            { field = "z", dir = dz },
        },
        rings = {
            { field = "p", normal = itemAng:Right() },
            { field = "w", normal = itemAng:Up() },
            { field = "r", normal = itemAng:Forward() },
        },
    }
end

local function MouseRay()
    local mx, my = gui.MousePos()
    local dir = gui.ScreenToVector(mx, my)
    return state.camPos or (LocalPlayer():GetPos() + Vector(0, 0, 50)), dir
end

local function DrawGizmo()
    if not state then return end
    local geo = BuildGizmoGeometry()
    if not geo then return end
    state.geo = geo

    if state.drawGhost then
        state.drawGhost(state.modeKey, geo.itemPos, geo.itemAng)
    end

    render.SetColorMaterialIgnoreZ()

    local hovered = state.hover
    local dragging = state.drag

    -- flèches de translation
    for _, arrow in ipairs(geo.arrows) do
        local col = AXIS_COLORS[arrow.field]
        if dragging and dragging.kind == "arrow" and dragging.field == arrow.field then
            col = COL_ACTIVE
        elseif not dragging and hovered and hovered.kind == "arrow" and hovered.field == arrow.field then
            col = COL_HOVER
        end

        local from = geo.itemPos
        local to = geo.itemPos + arrow.dir * geo.arrowLen
        render.DrawBeam(from, to, 0.9, 0, 1, col)

        -- pointe de flèche
        local tipAng = arrow.dir:Angle()
        render.DrawBox(to, tipAng, Vector(0, -1.0, -1.0), Vector(2.6, 1.0, 1.0), col)
    end

    -- anneaux de rotation
    local SEG = 48
    for _, ring in ipairs(geo.rings) do
        local col = RING_COLORS[ring.field]
        if dragging and dragging.kind == "ring" and dragging.field == ring.field then
            col = COL_ACTIVE
        elseif not dragging and hovered and hovered.kind == "ring" and hovered.field == ring.field then
            col = COL_HOVER
        end

        local basis = ring.normal:Angle()
        local u, v = basis:Right(), basis:Up()
        local prev = nil
        for i = 0, SEG do
            local a = (i / SEG) * math.pi * 2
            local pt = geo.itemPos + (u * math.cos(a) + v * math.sin(a)) * geo.ringRadius
            if prev then
                render.DrawBeam(prev, pt, 0.55, 0, 1, col)
            end
            prev = pt
        end
    end

    -- Centre du gizmo : simple repere, ou poignee de taille uniforme quand un
    -- champ de taille est declare (il grossit alors pour se signaler).
    local centerCol, centerRad = COL_CENTER, 0.9
    if state.scaleField then
        centerRad = 1.15
        if dragging and dragging.kind == "scale" then
            centerCol, centerRad = COL_ACTIVE, 1.6
        elseif not dragging and hovered and hovered.kind == "scale" then
            centerCol, centerRad = COL_HOVER, 1.5
        end
    end
    render.DrawSphere(geo.itemPos, centerRad, 14, 14, centerCol)
end

-- ────────────────────────── interaction ─────────────────────────

local function ComputeHover()
    local geo = state.geo
    if not geo then state.hover = nil return end

    local ro, rd = MouseRay()
    local best, bestMetric = nil, math.huge

    local arrowThresh = math.max(1.3, (state.camDist or 120) * 0.014)

    -- Zone morte a l'origine quand une poignee de taille existe : au centre
    -- exact, le rayon souris passe a ~0 unite des TROIS axes avec t ~ 0, qui
    -- satisfait t > -1 — les fleches rafflaient donc systematiquement le
    -- centre et la poignee de taille etait injoignable. Sans champ de taille,
    -- la borne reste -1 : comportement rigoureusement inchange.
    local tMin = state.scaleField and (arrowThresh * 1.35) or -1

    for _, arrow in ipairs(geo.arrows) do
        local dist, t = RayClosestToAxis(ro, rd, geo.itemPos, arrow.dir)
        if dist < arrowThresh and t > tMin and t <= geo.arrowLen + 3 then
            -- priorité aux flèches : métrique réduite
            local metric = dist * 0.5
            if metric < bestMetric then
                bestMetric = metric
                best = { kind = "arrow", field = arrow.field }
            end
        end
    end

    local ringThresh = math.max(1.6, geo.ringRadius * 0.14)
    for _, ring in ipairs(geo.rings) do
        local hit = RayPlane(ro, rd, geo.itemPos, ring.normal)
        if hit then
            local d = hit:Distance(geo.itemPos)
            local delta = math.abs(d - geo.ringRadius)
            if delta < ringThresh and delta < bestMetric then
                bestMetric = delta
                best = { kind = "ring", field = ring.field }
            end
        end
    end

    -- Poignee centrale de taille : priorite la PLUS BASSE — elle ne prend la
    -- main que si aucune fleche ni aucun anneau n'est survole, donc zero
    -- regression sur l'interaction existante.
    if not best and state.scaleField then
        local sp = geo.itemPos:ToScreen()
        if sp and sp.visible then
            local mx, my = gui.MousePos()
            local dx, dy = mx - sp.x, my - sp.y
            if (dx * dx + dy * dy) <= (14 * 14) then
                best = { kind = "scale", field = state.scaleField.field }
            end
        end
    end

    state.hover = best
end

local function StartDrag()
    local hover = state.hover
    local geo = state.geo
    local vals = GetVals()
    if not hover or not geo or not vals then return end

    local ro, rd = MouseRay()

    if hover.kind == "arrow" then
        local dir
        for _, a in ipairs(geo.arrows) do
            if a.field == hover.field then dir = a.dir end
        end
        if not dir then return end
        local _, t = RayClosestToAxis(ro, rd, geo.itemPos, dir)
        -- l'axe est figé au moment du clic : si on le recalculait depuis
        -- l'item (qui bouge pendant le drag), le delta s'auto-annulerait
        state.drag = {
            kind = "arrow",
            field = hover.field,
            startVal = tonumber(vals[hover.field]) or 0,
            origin = Vector(geo.itemPos),
            dir = Vector(dir),
            startT = t,
        }
    elseif hover.kind == "scale" then
        -- Taille : on retient la distance ecran entre le clic et le centre du
        -- gizmo ; s'en eloigner agrandit, s'en rapprocher retrecit. Un rapport
        -- de distances (et non un delta) garde le geste identique quel que
        -- soit le zoom de la camera.
        --
        -- La distance est enregistree BRUTE. Un plancher (math.max(10, d))
        -- rendait la reference et la mesure asymetriques : cliquer a 4 px du
        -- centre donnait un rapport de 4/10 des la premiere frame, donc une
        -- arme a 40 % de sa taille SANS AVOIR BOUGE LA SOURIS — et pile au
        -- centre, un rapport nul, soit la taille minimale. Or c'est exactement
        -- la que l'on clique, puisque c'est la qu'est dessinee la poignee.
        local sp = geo.itemPos:ToScreen()
        if not sp then return end
        local mx, my = gui.MousePos()
        local dx, dy = mx - sp.x, my - sp.y
        state.drag = {
            kind = "scale",
            field = hover.field,
            startVal = tonumber(vals[hover.field]) or 1,
            screenX = sp.x,
            screenY = sp.y,
            startDist = math.sqrt(dx * dx + dy * dy),
        }
    else
        local normal
        for _, r in ipairs(geo.rings) do
            if r.field == hover.field then normal = r.normal end
        end
        if not normal then return end
        local hit = RayPlane(ro, rd, geo.itemPos, normal)
        if not hit then return end
        state.drag = {
            kind = "ring",
            field = hover.field,
            startVal = tonumber(vals[hover.field]) or 0,
            startVec = (hit - geo.itemPos),
            normal = normal,
            center = geo.itemPos,
        }
    end
    surface.PlaySound("ui/buttonclick.wav")
end

local function UpdateDrag()
    local drag = state.drag
    local geo = state.geo
    if not drag or not geo then return end

    local ro, rd = MouseRay()
    local slow = input.IsKeyDown(KEY_LSHIFT) and 0.1 or 1

    if drag.kind == "scale" then
        local mx, my = gui.MousePos()
        local dx, dy = mx - drag.screenX, my - drag.screenY

        -- Le decalage SCALE_PIVOT est ajoute AUX DEUX distances : a mouvement
        -- nul le rapport vaut exactement 1 (la taille ne bouge pas au clic),
        -- et la division par zero au centre disparait. Il fixe aussi la
        -- sensibilite : s'eloigner de SCALE_PIVOT px depuis le centre double
        -- la taille.
        local ratio = (math.sqrt(dx * dx + dy * dy) + SCALE_PIVOT)
            / (drag.startDist + SCALE_PIVOT)
        if slow < 1 then ratio = 1 + (ratio - 1) * slow end
        local sf = state.scaleField
        SetVal(drag.field, drag.startVal * ratio,
            sf and sf.min, sf and sf.max, sf and sf.decimals)
        return
    end

    if drag.kind == "arrow" then
        local dist, t = RayClosestToAxis(ro, rd, drag.origin, drag.dir)
        if dist == math.huge then return end
        SetVal(drag.field, drag.startVal + (t - drag.startT) * slow)
    else
        -- anneau : angle signé entre le point de prise et le point courant
        local hit = RayPlane(ro, rd, drag.center, drag.normal)
        if not hit then return end
        local delta = SignedAngleAround(drag.normal, drag.startVec, hit - drag.center)
        SetVal(drag.field, drag.startVal + delta * slow)
        drag.startVal = tonumber(GetVals()[drag.field]) or 0
        drag.startVec = hit - drag.center
    end
end

-- ───────────────────────────── UI ───────────────────────────────
--
-- LA FENETRE SUIT LA CHARTE ARK_UI (cl_ark_ui.lua), comme tout ecran du
-- serveur. Le fond papier des menus d'inventaire ne lui allait pas : les
-- libelles gardaient la couleur de leur axe (vert sur beige : 1,1 de
-- contraste), l'image du cadre, etiree de 1156x576 a un panneau en hauteur,
-- faisait passer ses traits peints sous l'aide et sous les champs, et la
-- police Derma par defaut ne suivait pas l'ecran.
--
-- ARK_UI N'EXISTE PAS AU CHARGEMENT DE CE FICHIER : ark_core passe avant
-- ark_ui. On le lit a l'ouverture (state.UI), ou tout est charge.
--
-- LA FENETRE RESTE UN ENFANT DU FOND PLEIN ECRAN. C'est lui qui recoit les
-- clics du gizmo ; une UI.Frame serait un second panneau independant qui se
-- disputerait le premier plan avec lui. On assemble donc les composants
-- (UI.Tabs, UI.Scroll, UI.Button, UI.Input) dans un panneau a nous, sans
-- voile : le centre de l'ecran appartient au personnage.

local function BuildPanels(config)
    local UI = state.UI
    local S  = UI.S

    local base = vgui.Create("DPanel")
    base:SetSize(ScrW(), ScrH())
    base:SetPos(0, 0)
    base:MakePopup()
    base:SetKeyboardInputEnabled(false)
    base.Paint = function() end
    state.base = base
    ARK_GIZMO3D._basePanel = base

    -- ECHAP ferme l'editeur, sans sauvegarder, au lieu d'ouvrir le menu du
    -- serveur par-dessus : la meme pile que toutes les fenetres de la charte.
    if UI.PrendreEchap then UI.PrendreEchap(base, Cleanup) end

    base.OnMousePressed = function(_, code)
        if not state then return end
        if code == MOUSE_LEFT then
            if state.hover then
                StartDrag()
            else
                -- clic gauche dans le vide : orbite caméra
                state.lmbOrbit = true
            end
        end
    end
    base.OnMouseReleased = function(_, code)
        if not state then return end
        if code == MOUSE_LEFT then
            state.drag = nil
            state.lmbOrbit = nil
        end
    end
    base.OnMouseWheeled = function(_, delta)
        if not state then return end
        state.camDist = math.Clamp((state.camDist or 120) - delta * 12, 30, 400)
        return true
    end

    -- extras optionnels (champs numériques + combo) — ex: scale + bone
    local extraFields = (config.extras and config.extras.fields) or {}
    local extraCombo  = config.extras and config.extras.combo or nil
    local multi       = #config.modes > 1
    local comboChoix  -- la liste de l'os, posee plus bas : « Reinitialiser » la remet

    -- polices resolues une fois : le Paint ne fait que les citer
    local fTiny, fSmall, fBody = UI.F("Tiny"), UI.F("Small"), UI.F("Body")

    -- ── geometrie : tout suit la hauteur d'ecran (UI.S), polices comprises ──
    local pad      = S(UI.SP.lg)
    local gap      = S(UI.SP.sm)
    local headerH  = S(config.sub and 78 or 64)
    local tabsH    = multi and (S(44) + S(UI.SP.md)) or 0
    local rowH     = S(38)
    local rowGap   = S(UI.SP.xs)
    local sectionH = S(26)
    local comboH   = S(38)
    local resetH   = S(40)
    local saveH    = S(44)
    local aideLigneH = S(20)

    -- Aide : ce que fait la souris. « Centre : taille » seulement quand une
    -- poignee de taille existe ; sans elle le centre ne fait rien, et le dire
    -- envoyait chercher un geste absent (accessoires, masques).
    local lignesAide = {
        "Flèches : déplacer · anneaux : tourner",
        "Vide : orbite · molette : zoom",
        state.scaleField and "Centre : taille · Maj : précision" or "Maj : précision",
        "Échap : fermer sans sauvegarder",
    }
    local aideH = #lignesAide * aideLigneH + gap * 2

    local nbLignes   = 6 + #extraFields
    local nbSections = 2 + ((#extraFields > 0) and 1 or 0) + (extraCombo and 1 or 0)
    local contenuH   = nbLignes * (rowH + rowGap) + nbSections * sectionH
        + (extraCombo and (comboH + rowGap) or 0)

    local W = S(390)
    local H = headerH + S(UI.SP.md) + tabsH + contenuH
        + gap + resetH + gap + saveH + gap + aideH + pad
    -- Trop de champs pour l'ecran : la liste defile, les boutons restent.
    H = math.min(H, ScrH() - S(UI.SP.xl) * 2)

    -- DPanel comme avant : un clic dans ses vides reste a lui et ne lance pas
    -- l'orbite du fond.
    local panel = vgui.Create("DPanel", base)
    panel:SetSize(W, H)
    panel:SetPos(ScrW() - W - S(UI.SP.xl), math.floor((ScrH() - H) * 0.5))
    panel:DockPadding(pad, headerH + S(UI.SP.md), pad, pad)
    panel.Accent = UI.GOLD

    -- Titre : la plus grande police qui tient, puis coupe propre. Mesure ici,
    -- une fois ; le Paint ne mesure rien.
    local closeS = S(34)
    local titreX = pad + S(14)
    local titreW = W - titreX - closeS - S(UI.SP.md) * 2
    local titre  = config.title or "Position"
    local policeTitre = UI.F("H1")
    surface.SetFont(policeTitre)
    if surface.GetTextSize(titre) > titreW then policeTitre = UI.F("H2") end
    titre = UI.Clip(titre, policeTitre, titreW)
    local sousTitre = config.sub and UI.Clip(config.sub, fSmall, titreW) or nil

    panel.Paint = function(_, w, h)
        UI.Draw(S(UI.R.xl), 0, 0, w, h, UI.SURFACE)
        UI.Out(S(UI.R.xl), 0, 0, w, h, UI.BORDER, 1)

        -- entete : voile d'accent leger, filet, trait vertical (comme UI.Frame)
        UI.Draw(S(UI.R.xl), 0, 0, w, headerH, UI.C(UI.GOLD, 20), UI.NO_BL + UI.NO_BR)
        UI.Draw(0, S(UI.R.xl), headerH - 1, w - S(UI.R.xl) * 2, 1, UI.BORDER)
        UI.Draw(S(UI.R.sm), pad, S(18), S(3), headerH - S(36), UI.GOLD)

        if sousTitre then
            draw.SimpleText(titre, policeTitre, titreX, S(14), UI.TEXT,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(sousTitre, fSmall, titreX, headerH - S(14), UI.MUTED,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        else
            draw.SimpleText(titre, policeTitre, titreX, headerH * 0.5, UI.TEXT,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    local closeBtn = vgui.Create("DButton", panel)
    closeBtn:SetText("")
    closeBtn:SetSize(closeS, closeS)
    closeBtn:SetPos(W - closeS - S(UI.SP.md), math.floor((headerH - closeS) * 0.5))
    closeBtn.Hover = 0
    closeBtn.Paint = function(self, w, h)
        self.Hover = UI.Approach(self.Hover, self:IsHovered() and 1 or 0, FrameTime(), 14)
        UI.Draw(S(UI.R.sm), 0, 0, w, h, UI.Mix(UI.SURFACE_2, UI.DANGER, self.Hover))
        draw.SimpleText("✕", fBody, w * 0.5, h * 0.5,
            UI.Mix(UI.MUTED, UI.WHITE, self.Hover), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    closeBtn.DoClick = function()
        surface.PlaySound("ui/buttonclickrelease.wav")
        Cleanup()
    end

    -- onglets de mode : seulement s'il y a un choix a faire (Dos / Main,
    -- Pioche / Hache). Un onglet seul (« Deplacer ») ne choisissait rien.
    if multi then
        local noms = {}
        for i, mode in ipairs(config.modes) do noms[i] = mode.label or mode.key end
        UI.Tabs(panel, noms, function(i)
            local mode = config.modes[i]
            if not state or not mode then return end
            state.modeKey = mode.key
            state.RefreshEntries()
        end)
    end

    -- ── pied : docke AVANT la liste, pour qu'elle prenne ce qui reste ──
    local largeurAide = W - pad * 2 - S(UI.SP.md) * 2
    for i = 1, #lignesAide do
        lignesAide[i] = UI.Clip(lignesAide[i], fTiny, largeurAide)
    end

    local aide = vgui.Create("DPanel", panel)
    aide:Dock(BOTTOM)
    aide:SetTall(aideH)
    aide:DockMargin(0, gap, 0, 0)
    aide.Paint = function(_, w, h)
        UI.Draw(S(UI.R.md), 0, 0, w, h, UI.SURFACE_2)
        for i = 1, #lignesAide do
            draw.SimpleText(lignesAide[i], fTiny, w * 0.5,
                gap + (i - 0.5) * aideLigneH, UI.MUTED,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    local saveBtn = UI.Button(panel, "SAUVEGARDER", {
        style = "primary", h = 44,
        onClick = function()
            if state and state.onSave then state.onSave() end
            Cleanup()
        end,
    })
    saveBtn:Dock(BOTTOM)
    saveBtn:DockMargin(0, gap, 0, 0)

    -- reset du mode courant
    local resetBtn = UI.Button(panel, "REINITIALISER CE MODE", {
        style = "ghost", h = 40,
        onClick = function()
            local mode = CurrentMode()
            local vals = GetVals()
            if not mode or not vals then return end

            -- Les champs extras a valeur externe (get/set) ne vivent pas dans
            -- values : la boucle sur mode.defaults les ignorait, et "Reinitialiser
            -- ce mode" laissait par exemple le Scale X/Y/Z des accessoires tel
            -- quel. Ceux qui declarent un `default` sont maintenant remis aussi.
            for _, ef in ipairs(extraFields) do
                if not ef.field and ef.set and ef.default ~= nil then
                    ef.set(ef.default)
                end
            end

            -- L'os d'ancrage aussi, s'il declare un `default` : les chiffres
            -- d'origine poses sur un autre os enverraient l'objet ailleurs.
            -- Choisir l'option passe par son set (report d'os, ancre du gizmo
            -- recapturee) ; les valeurs par defaut du mode ecrasent ensuite le
            -- report.
            if extraCombo and extraCombo.default ~= nil and IsValid(comboChoix) then
                for i, ch in ipairs(extraCombo.choices or {}) do
                    if ch.value == extraCombo.default then
                        comboChoix:ChooseOptionID(i)
                        break
                    end
                end
            end

            if mode.defaults then
                for field, v in pairs(mode.defaults) do
                    vals[field] = v
                end
            end

            state.RefreshEntries()
        end,
    })
    resetBtn:Dock(BOTTOM)
    resetBtn:DockMargin(0, gap, 0, 0)

    -- ── la liste des reglages, en dernier : elle prend la place restante ──
    local zone = UI.Scroll(panel)
    zone:Dock(FILL)

    local function Section(texte)
        local t = vgui.Create("DPanel", zone)
        t:Dock(TOP)
        t:SetTall(sectionH)
        t.Paint = function(_, w, h)
            draw.SimpleText(texte, fTiny, 0, h * 0.5, UI.MUTED,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    -- ligne numérique réutilisable (champ standard ou extra)
    local refreshers = {}
    local function MakeNumRow(label, chipCol, getFn, setFn, step, decimals)
        step = step or 0.05
        decimals = decimals or 2
        local fmt = "%." .. decimals .. "f"

        local row = vgui.Create("DPanel", zone)
        row:Dock(TOP)
        row:SetTall(rowH)
        row:DockMargin(0, 0, gap, rowGap)
        row.Paint = function(_, w, h)
            -- La couleur de l'axe va sur une pastille, pas sur le texte : on
            -- retrouve la poignee 3D d'un coup d'oeil, et le libelle reste
            -- lisible (UI.TEXT sur UI.SURFACE).
            UI.Draw(S(UI.R.pill), 0, h * 0.5 - S(9), S(4), S(18), chipCol)
            draw.SimpleText(label, fSmall, S(UI.SP.md), h * 0.5, UI.TEXT,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        -- De droite a gauche : champ, +, -. Tout est docke : aucune largeur
        -- de panneau n'est lue pendant le remplissage (CLAUDE.md §26).
        local entry = UI.Input(row, "", { numeric = true, host = base, h = 34 })
        entry:Dock(RIGHT)
        entry:SetWide(S(96))
        entry:DockMargin(0, S(2), 0, S(2))

        local plus = UI.Button(row, "+", { style = "ghost", h = 34,
            onClick = function() setFn((tonumber(getFn()) or 0) + step) end })
        plus:Dock(RIGHT)
        plus:SetWide(S(34))
        plus:DockMargin(0, S(2), rowGap, S(2))

        local minus = UI.Button(row, "-", { style = "ghost", h = 34,
            onClick = function() setFn((tonumber(getFn()) or 0) - step) end })
        minus:Dock(RIGHT)
        minus:SetWide(S(34))
        minus:DockMargin(0, S(2), rowGap, S(2))

        -- derniere valeur ecrite dans le champ : on ne le reecrit que si elle
        -- change (le rafraichissement tourne a chaque image pendant un drag)
        local shown = nil

        local function Afficher(self)
            local v = tonumber(getFn()) or 0
            shown = v
            self:SetText(string.format(fmt, v))
        end

        entry.OnEnter = function(self)
            setFn(tonumber(self:GetText()) or 0)
            self:KillFocus()
        end
        -- UI.Input rend le clavier au jeu a la perte du focus : on garde ce
        -- geste, puis on retient la saisie et on affiche la valeur BORNEE
        -- (taper 999 sur une taille plafonnee a 10 laissait 999 a l'ecran).
        local rendreClavier = entry.OnLoseFocus
        entry.OnLoseFocus = function(self)
            if rendreClavier then rendreClavier(self) end
            setFn(tonumber(self:GetText()) or 0)
            Afficher(self)
        end

        refreshers[#refreshers + 1] = function()
            if not IsValid(entry) or entry:HasFocus() then return end
            if (tonumber(getFn()) or 0) == shown then return end
            Afficher(entry)
        end
    end

    -- 6 champs standard (position + rotation) du gizmo
    local STD = {
        { field = "x", label = "X" },
        { field = "y", label = "Y" },
        { field = "z", label = "Z" },
        { field = "p", label = "Pitch" },
        { field = "w", label = "Yaw" },
        { field = "r", label = "Roll" },
    }
    for i, f in ipairs(STD) do
        if i == 1 then Section("POSITION") elseif i == 4 then Section("ROTATION") end
        MakeNumRow(f.label, AXIS_COLORS[f.field] or RING_COLORS[f.field] or UI.MUTED,
            function() local v = GetVals() return v and v[f.field] or 0 end,
            function(val) SetVal(f.field, val) end, 0.05, 2)
    end

    -- Champs extras, deux formes :
    --   • ef.field : la valeur vit dans values[mode][field], comme x/y/z/p/w/r.
    --     Elle suit donc l'onglet actif, et "Reinitialiser ce mode" la remet a
    --     sa valeur par defaut sans code supplementaire (ex : la taille "s",
    --     une par mode, parce que Dos et Main sont deux rendus separes).
    --   • ef.get/ef.set : valeur externe pilotee par l'appelant (ex : le scale
    --     x/y/z des accessoires, stocke hors du gizmo).
    if #extraFields > 0 then
        Section((config.extras and config.extras.title) or "RÉGLAGES")
    end
    for _, ef in ipairs(extraFields) do
        local getFn, setFn

        if ef.field then
            getFn = function()
                local v = GetVals()
                local raw = v and v[ef.field]
                if raw == nil then return ef.default or 0 end
                return raw
            end
            setFn = function(val)
                SetVal(ef.field, val, ef.min, ef.max, ef.decimals)
            end
        else
            getFn = ef.get
            setFn = function(val)
                val = tonumber(val) or 0
                if ef.min then val = math.max(ef.min, val) end
                if ef.max then val = math.min(ef.max, val) end
                ef.set(math.Round(val, ef.decimals or 2))
                -- SetVal rafraichit les champs, ef.set non : les boutons - / +
                -- du Scale X/Y/Z changeaient la taille sans que le chiffre bouge.
                if state and state.RefreshEntries then state.RefreshEntries() end
            end
        end

        MakeNumRow(ef.label, ef.color or UI.MUTED, getFn, setFn,
            ef.step or 0.05, ef.decimals or 2)
    end

    -- combo optionnel (ex: bone d'ancrage)
    if extraCombo then
        local titreCombo = string.gsub(extraCombo.label or "", "%s*:%s*$", "")
        Section(string.upper(titreCombo))

        local combo = vgui.Create("DComboBox", zone)
        combo:Dock(TOP)
        combo:SetTall(comboH)
        combo:DockMargin(0, 0, gap, rowGap)
        combo:SetFont(fSmall)
        combo:SetTextColor(UI.TEXT)
        local cur = extraCombo.get and extraCombo.get() or nil
        for _, ch in ipairs(extraCombo.choices or {}) do
            combo:AddChoice(ch.text, ch.value, ch.value == cur)
        end
        combo.OnSelect = function(_, _, _, data)
            if extraCombo.set then extraCombo.set(data) end
        end
        comboChoix = combo
    end

    state.RefreshEntries = function()
        for _, fn in ipairs(refreshers) do fn() end
    end
    state.RefreshEntries()

    -- retrait externe du panneau (purge vgui, etc.) → fermeture propre,
    -- sinon les hooks resteraient actifs et l'anim figée à vie
    base.OnRemove = function(self)
        if ARK_GIZMO3D._basePanel == self then ARK_GIZMO3D._basePanel = nil end
        if state and state.base == self then
            state.base = nil
            Cleanup()
        end
    end
end

-- ──────────────────────────── hooks ─────────────────────────────

local function InstallHooks()
    -- fige l'animation du joueur pendant l'édition : l'os ne bouge plus,
    -- donc l'item édité reste collé à sa position et aux poignées du gizmo.
    -- return true : stoppe l'itération (hooks kenjutsu qui forcent rate 0.1)
    -- et le défaut, puis on verrouille vitesse 0 + cycle figé.
    hook.Add("UpdateAnimation", "ARK_Gizmo3D_FreezeAnim", function(ply)
        if not state or ply ~= LocalPlayer() then return end
        ply:SetPlaybackRate(0)
        if state.frozenCycle then ply:SetCycle(state.frozenCycle) end
        return true
    end)

    hook.Add("CalcView", "ARK_Gizmo3D_Camera", function(ply, pos, angles, fov)
        if not state then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end

        local target = lp:GetPos() + Vector(0, 0, 50)
        local ang = Angle(state.camPitch, state.camYaw, 0)
        local camPos = target - ang:Forward() * state.camDist

        state.camPos = camPos
        return {
            origin = camPos,
            angles = (target - camPos):Angle(),
            fov = fov,
            drawviewer = true,
        }
    end)

    hook.Add("Think", "ARK_Gizmo3D_Think", function()
        if not state then return end

        -- auto-guérison : panneau disparu ou joueur mort → fermeture propre
        -- (sinon les hooks resteraient actifs et l'anim figée)
        local lp = LocalPlayer()
        if not IsValid(state.base) or not IsValid(lp) or not lp:Alive() then
            Cleanup()
            return
        end

        -- orbite : clic droit, ou clic gauche maintenu dans le vide
        if not input.IsMouseDown(MOUSE_LEFT) then
            state.lmbOrbit = nil
        end
        local orbitHeld = input.IsMouseDown(MOUSE_RIGHT)
            or (state.lmbOrbit and not state.drag)
        if orbitHeld then
            local mx, my = gui.MousePos()
            if not state.orbiting then
                state.orbiting = true
            else
                state.camYaw = state.camYaw - (mx - state.lastMX) * 0.35
                state.camPitch = math.Clamp(state.camPitch + (my - state.lastMY) * 0.35, -75, 89)
            end
            state.lastMX, state.lastMY = mx, my
        else
            state.orbiting = false
        end

        if state.drag then
            if input.IsMouseDown(MOUSE_LEFT) then
                UpdateDrag()
            else
                state.drag = nil
            end
        else
            ComputeHover()
        end

        if state.RefreshEntries and state.drag then
            state.RefreshEntries()
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "ARK_Gizmo3D_Draw", function(depth, sky)
        if sky or not state then return end
        DrawGizmo()
    end)

    hook.Add("HUDPaint", "ARK_Gizmo3D_HUD", function()
        if not state then return end
        local target = state.drag or state.hover
        if not target then return end

        local vals = GetVals()
        if not vals then return end

        local UI = state.UI
        local S  = UI.S
        local font = UI.F("Small")

        -- L'etiquette n'est refaite que si la cible ou la valeur change : ni
        -- chaine ni mesure neuve a chaque image.
        local v = tonumber(vals[target.field]) or 0
        if state.tipKind ~= target.kind or state.tipField ~= target.field or state.tipVal ~= v then
            state.tipKind, state.tipField, state.tipVal = target.kind, target.field, v
            local name = (target.kind == "scale") and "Taille" or (NOM_CHAMP[target.field] or target.field)
            state.tipText = name .. " = " .. string.format("%.2f", v)
            surface.SetFont(font)
            state.tipW, state.tipH = surface.GetTextSize(state.tipText)
        end

        local mx, my = gui.MousePos()
        local x, y = mx + S(18), my + S(8)
        local w, h = state.tipW + S(UI.SP.md) * 2, state.tipH + S(UI.SP.sm)
        UI.Draw(S(UI.R.sm), x, y, w, h, UI.C(UI.BG, 225))
        draw.SimpleText(state.tipText, font, x + w * 0.5, y + h * 0.5,
            state.drag and COL_ACTIVE or COL_HOVER, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
end

-- ──────────────────────────── entrée ────────────────────────────

function ARK_GIZMO3D.Open(config)
    if not config or not config.modes or #config.modes == 0 or not config.values then return end
    Cleanup()

    -- La fenetre vient d'ark_ui, lu ici et pas au chargement (ark_core passe
    -- avant). Absent, on refuse proprement : l'onClose de l'appelant libere
    -- ce qu'il a deja pose (T-pose, etat d'edition) au lieu de le garder a vie.
    if not ARK_UI then
        ErrorNoHalt("[Gizmo 3D] L'interface Arkaia n'est pas chargée.\n")
        if config.onClose then config.onClose() end
        return
    end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    state = {
        modes = config.modes,
        modesByKey = {},
        modeKey = config.modes[1].key,
        values = config.values,
        drawGhost = config.drawGhost,
        onSave = config.onSave,
        onClose = config.onClose,
        UI = ARK_UI,
        camYaw = lp:EyeAngles().y + 180,
        camPitch = 12,
        camDist = 120,
        lastMX = 0, lastMY = 0,
        frozenCycle = lp:GetCycle(),
    }
    ARK_GIZMO3D._activeOnClose = config.onClose
    for _, mode in ipairs(config.modes) do
        state.modesByKey[mode.key] = mode
    end

    -- Un champ extra marque isScale devient aussi la poignee centrale du gizmo
    -- (taille uniforme a la souris). Sans lui, le centre reste un simple repere.
    for _, ef in ipairs((config.extras and config.extras.fields) or {}) do
        if ef.isScale and ef.field then
            state.scaleField = {
                field    = ef.field,
                min      = ef.min or 0.05,
                max      = ef.max or 10,
                decimals = ef.decimals or 2,
            }
            break
        end
    end

    BuildPanels(config)
    InstallHooks()
end

