-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_camera.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LA CAMÉRA : derrière la luge, basse, qui s'ouvre avec la vitesse et prend du retard dans les virages. La même pour
-- celui qui court et pour celui qui regarde. Le corps du spectateur, lui, ne bouge pas.

if SERVER then return end

local L = ARK_LUGE
local max, min, abs, sin = math.max, math.min, math.abs, math.sin

local V = { yaw = 0, pitch = 10, recul = 190, haut = 74, fov = 0, roulis = 0, sx = 0, sy = 0, souris = 0, choc = 0, n = nil,
    pos = Vector(), cible = Vector() }

--- L'arrivée d'un coup : la caméra tremble, selon la force.
function L.Trembler(k) V.choc = max(V.choc, k) end

local td = { start = Vector(), endpos = Vector(), mins = Vector(-9, -9, -9), maxs = Vector(9, 9, 9), mask = MASK_SOLID_BRUSHONLY, output = {} }

local function EcranPris()
    return _G.ARK_SurgeonInWorld or IsValid(_G.ARK_CharacterSelectMenu) or IsValid(_G.ARK_AnimatorMenu)
end

local vue = { origin = Vector(), angles = Angle(), fov = 90, drawviewer = true }
local function Voir(lp, _, _, fovJeu)
    local c = L.Vu()
    if not c or not IsValid(c.ply) or EcranPris() then return end
    local p = c.ply
    local t, dt = CurTime(), min(0.1, RealFrameTime())
    local o = p:GetPos()
    if p:IsDormant() then
        -- un coureur pas encore reçu : on garde le dernier plan plutôt que de montrer le vide
        if V.n ~= c.cle then return end
        vue.drawviewer = true
        return vue
    end
    local w = c.v
    local yaw = w and w.yaw or c.yaw or 0
    local vit = w and w.vit or 0
    local neuf = V.n ~= c.cle or o:DistToSqr(V.cible) > 500 * 500
    if neuf then
        V.n, V.yaw, V.pitch, V.sx, V.sy, V.fov, V.roulis, V.podium = c.cle, yaw, 10, 0, 0, 0, 0, 0
    end
    V.cible:Set(o)

    local k = max(0, min(1, (vit - 250) / 1150))
    -- le tangage suit la pente
    local pente = w and -math.deg(math.asin(max(-1, min(1, (w.droit or w.ang):Forward().z)))) or 0
    V.yaw = V.yaw + math.AngleDifference(yaw, V.yaw) * min(1, dt * (5.5 + 3 * k))
    V.pitch = Lerp(min(1, dt * 4), V.pitch, 11 + pente * 0.62)
    V.recul = Lerp(min(1, dt * 3), V.recul, 178 + 46 * k)
    V.haut = Lerp(min(1, dt * 3), V.haut, 76 - 12 * k)
    V.fov = Lerp(min(1, dt * 3.5), V.fov, 17 * k + (c.moi and c.st.b > 0 and 7 or 0))
    V.roulis = Lerp(min(1, dt * 5), V.roulis, (w and (w.s * 2.2 + w.d * 3) or 0) * k)

    -- la souris regarde autour, puis la vue revient derrière
    if RealTime() - V.souris > 0.7 then
        V.sx = Lerp(min(1, dt * 4), V.sx, 0)
        V.sy = Lerp(min(1, dt * 4), V.sy, 0)
    end

    local tour, proche = 0, 1
    if t < c.go then
        -- sur la grille : la caméra part de trois quarts devant et vient se placer derrière au moment du signal
        local r = max(0, min(1, (c.go - 0.6 - t) / (L.COURSE.MISE_EN_PLACE + L.COURSE.COMPTE - 0.6)))
        r = r * r * (3 - 2 * r)
        tour, proche = 158 * r, 1 - 0.24 * sin(r * math.pi)
    elseif c.fini then
        c.finiA = c.finiA or t
        local r = min(1, (t - c.finiA) / 3.5)
        tour = 142 * (r * r * (3 - 2 * r)) + (t - c.finiA) * 4
    end

    local a = vue.angles
    a:SetUnpacked(max(-35, min(70, V.pitch + V.sy)), V.yaw + V.sx + tour, 0)
    local dir = a:Forward()
    local vise = td.start
    vise:SetUnpacked(o.x, o.y, o.z + 46)
    td.endpos:SetUnpacked(o.x - dir.x * V.recul * proche, o.y - dir.y * V.recul * proche, o.z + V.haut - dir.z * V.recul * proche)
    td.filter = L.TraceDeLaPiste(c.T)
    td.mask = c.T.props and MASK_SOLID or MASK_SOLID_BRUSHONLY
    util.TraceHull(td)
    vue.origin:Set(td.output.HitPos)

    -- regarder un peu devant la luge
    local av = (w and (w.droit or w.ang) or a):Forward()
    local dev = tour == 0 and 120 + 160 * k or 0
    local cx, cy, cz = o.x + av.x * dev * 0.6 - vue.origin.x, o.y + av.y * dev * 0.6 - vue.origin.y, o.z + 40 + av.z * dev * 0.6 - vue.origin.z
    local pv = -math.deg(math.atan2(cz, math.sqrt(cx * cx + cy * cy)))
    V.podium = Lerp(min(1, dt * 2.2), V.podium or 0, L.Podium and 1 or 0)
    a.p = Lerp(0.6, a.p, pv) + 19 * V.podium                 -- les coureurs montent à l'écran : le podium prend le bas
    a.r = V.roulis

    V.choc = max(0, V.choc - dt * 2.6)
    local h = V.choc * V.choc
    if h > 0.001 then
        a.p = a.p + sin(t * 61) * 2.6 * h
        a.y = a.y + sin(t * 47 + 1) * 2.2 * h
        a.r = a.r + sin(t * 53 + 2) * 3 * h
    end
    vue.fov = min(118, (ARK_CamFov and ARK_CamFov(fovJeu) or fovJeu) + V.fov)
    vue.drawviewer = true
    return vue
end

-- Le regard du coureur suit sa luge : son cap et son geste partent vers les autres avec ses touches.
local function Regard(cmd)
    local c = L.Moi()
    if c then
        cmd:SetViewAngles(Angle(L.CoderGeste(c.st), c.st.y, 0))
        -- mode à pouvoirs : le clic part sur une touche qu'aucune arme n'écoute
        if c.kart and cmd:KeyDown(IN_ATTACK) then cmd:SetButtons(bit.bor(cmd:GetButtons(), IN_BULLRUSH)) end
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
    end
end
local function Souris(_, x, y)
    if not L.Vu() then return end
    if vgui.CursorVisible() then return end
    if x ~= 0 or y ~= 0 then
        V.sx = max(-150, min(150, V.sx - x * 0.022))
        V.sy = max(-28, min(40, V.sy + y * 0.022))
        V.souris = RealTime()
    end
    return true
end

-- Le spectateur : clic pour changer de coureur, E ou un pas pour reprendre la main.
local MOUVEMENT = { ["+forward"] = true, ["+back"] = true, ["+moveleft"] = true, ["+moveright"] = true, ["+jump"] = true, ["+duck"] = true, ["+use"] = true }
local function Touche(_, bind, presse)
    if not L.Suivi or L.Moi() then return end
    if not presse then return end
    if string.find(bind, "+attack2", 1, true) then
        L.Demander(L.DEMANDE.SUIVANT, function() net.WriteBool(false) end)
        return true
    elseif string.find(bind, "+attack", 1, true) then
        L.Demander(L.DEMANDE.SUIVANT, function() net.WriteBool(true) end)
        return true
    elseif MOUVEMENT[bind] then
        L.Demander(L.DEMANDE.QUITTER)
        return true
    end
end

local allumee = false
function L.AllumerCamera(il)
    if il == allumee then return end
    allumee = il
    if il then
        hook.Add("CalcView", "ARK_Luge_Camera", Voir)
        hook.Add("CreateMove", "ARK_Luge_Camera", Regard)
        hook.Add("InputMouseApply", "ARK_Luge_Camera", Souris)
        hook.Add("PlayerBindPress", "ARK_Luge_Camera", Touche)
        hook.Add("ShouldDrawLocalPlayer", "ARK_Luge_Camera", function() return true end)
        ARK_CAM_CEDE = ARK_CAM_CEDE or {}
        ARK_CAM_CEDE.ark_luge = function() return L.Vu() ~= nil and not EcranPris() end
    else
        V.n = nil
        hook.Remove("CalcView", "ARK_Luge_Camera")
        hook.Remove("CreateMove", "ARK_Luge_Camera")
        hook.Remove("InputMouseApply", "ARK_Luge_Camera")
        hook.Remove("PlayerBindPress", "ARK_Luge_Camera")
        hook.Remove("ShouldDrawLocalPlayer", "ARK_Luge_Camera")
        if ARK_CAM_CEDE then ARK_CAM_CEDE.ark_luge = nil end
    end
end

