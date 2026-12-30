-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_patins.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Les patineurs à l'écran : patins aux pieds, foulée lente, corps penché dans les virages, marques sur la glace, bruit
-- de lame. Rien ne tourne quand personne n'a de patins.

if SERVER then return end

local L = ARK_LUGE
local P, N = L.PATIN, L.NET
local max, min, abs, sin = math.max, math.min, math.abs, math.sin
local Melange = Lerp

local LOIN2 = 2200 * 2200           -- au-delà, ni patins dessinés ni corps penché
local CORPS = 16                    -- et seulement les plus proches : le reste garde la foulée, sans les détails
local MARQUES, NB_MARQUES, PAS_MARQUE, DUREE = 8, 28, 26, 7
-- Place de la semelle dans le repère de l'os du pied, relevée debout, pieds à plat (squelette commun à tous les corps).
local PIEDS = {
    { "ValveBiped.Bip01_R_Foot", Vector(4.36, 2.17, -0.19), Angle(4.1, -33.5, 89.8) },
    { "ValveBiped.Bip01_L_Foot", Vector(4.36, 2.18, 0.16), Angle(-4.3, -33.4, 89.7) },
}
local LAME = 2.6

net.Receive(N.patins, function()
    if net.ReadBool() then
        local garde = {}
        for _ = 1, net.ReadUInt(8) do garde[net.ReadUInt(8)] = true end
        for i in pairs(L.Patins) do if not garde[i] then L.OublierPatins(i) end end
        for i in pairs(garde) do L.Patins[i] = L.Patins[i] or {} end
    else
        local i, il = net.ReadUInt(8), net.ReadBool()
        if il then L.Patins[i] = L.Patins[i] or {} else L.OublierPatins(i) end
    end
    L.VeillerPatins()
end)

-- ── Le corps ────────────────────────────────────────────────────────────────

local function Redresser(c, p)
    if not c.penche then return end
    c.penche = false
    if not IsValid(p) then return end
    p:SetRenderAngles(Angle(0, p:EyeAngles().y, 0))            -- nil y est refusé : le moteur reprend la main à l'image suivante
    if c.bassin then p:ManipulateBonePosition(c.bassin, vector_origin) end
    p:InvalidateBoneCache()
end

function L.OublierPatins(i)
    local c = L.Patins[i]
    L.Patins[i] = nil
    if not c then return end
    if c.son then c.son:Stop() end
    Redresser(c, c.ply)
end

--- Il glisse : la pose du serveur le dit à tout le monde.
local function EnGlisse(p) return p:GetNWString("Ark_ShtingSeq", "") == P.pose end

--- Une fois par image : vitesse, cap, penché, et où en est la foulée.
local function Mesurer(c, p, vel)
    local img = FrameNumber()
    if c.img == img then return end
    local dt = min(0.1, RealFrameTime())
    if not c.img or img - c.img > 30 then
        c.v, c.acc, c.cap, c.roule, c.haut, c.phase, c.elan = vel:Length2D(), 0, p:EyeAngles().y, 0, 0, 0.3, 0
    end
    c.img, c.ply = img, p
    local v = vel:Length2D()
    if dt > 0.0005 then c.acc = Melange(min(1, dt * 6), c.acc, (v - c.v) / dt) end
    c.v = v
    local oeil = p:EyeAngles().y
    local cap = oeil
    if v > 60 then
        -- le corps suit la lame plus que le regard, sans jamais se tordre ; en marche arrière il reste face au regard
        local d = math.AngleDifference(vel:Angle().y, oeil)
        if abs(d) < 120 then cap = oeil + math.Clamp(d, -65, 65) end
    end
    local tour = math.AngleDifference(cap, c.cap) * min(1, dt * 9)
    c.cap = c.cap + tour
    local poussee = p == LocalPlayer() and (p:KeyDown(IN_FORWARD) or p:KeyDown(IN_MOVELEFT) or p:KeyDown(IN_MOVERIGHT))
        or p ~= LocalPlayer() and c.acc > -14
    c.elan = Melange(min(1, dt * 4), c.elan, poussee and 1 or 0)
    -- penché en avant quand il pousse, redressé quand il se laisse glisser, en arrière quand il freine
    c.buste = Melange(min(1, dt * 4), c.buste or 0, c.acc < -160 and P.buste_frein or Melange(c.elan, P.buste_glisse, P.buste_pousse))
    local virage = math.Clamp(-(tour / max(dt, 0.001)) * v / 2600, -16, 16)
    c.roule = Melange(min(1, dt * 6), c.roule, virage + sin(c.phase * 6.2832 + 0.9) * 6 * c.elan)
    if poussee then
        c.phase = (c.phase + dt * (0.34 + v / 1500)) % 1
    else
        -- plus d'élan donné : il finit sa foulée et tient sur une jambe
        local but = c.phase <= 0.3 and 0.3 or c.phase <= 0.72 and 0.72 or 1.3
        c.phase = min(but, c.phase + dt * 0.5) % 1
    end
end

local function Animer(p, vel)
    local c = L.Patins[p:EntIndex()]
    if not c or not EnGlisse(p) then return end
    Mesurer(c, p, vel)
    p:SetCycle(c.phase)
    p:SetPlaybackRate(0)
    return true
end

local angCorps, vBassin = Angle(), Vector()
local function AvantCorps(p)
    local c = L.Patins[p:EntIndex()]
    if not c then return end
    if not c.pres or not c.file then Redresser(c, p) return end
    Mesurer(c, p, p:GetVelocity())
    local m = p:GetModel()
    if c.modele ~= m then
        c.modele, c.bassin = m, p:LookupBone("ValveBiped.Bip01_Pelvis")
        c.os = { p:LookupBone(PIEDS[1][1]), p:LookupBone(PIEDS[2][1]) }
    end
    c.penche = true
    angCorps:SetUnpacked(c.buste, c.cap, c.roule)
    p:SetRenderAngles(angCorps)
    if c.bassin then
        vBassin:SetUnpacked(0, 0, c.haut)
        p:ManipulateBonePosition(c.bassin, vBassin)
    end
    p:SetCycle(c.phase)             -- la cadence du sprint a pu repasser derrière
    p:InvalidateBoneCache()
    p:SetupBones()
end

--- La hauteur de la glace qu'on voit sous un patineur : la dalle du lac arrête ses pieds un peu plus haut.
local function Glace(c, z)
    local g = L.Glace.z
    return c.sol and z > g and z < g + 14 and g or z
end

local patin
local function ApresCorps(p)
    local c = L.Patins[p:EntIndex()]
    if not c then return end
    if not c.pres then return end
    local o = p:GetPos()
    if c.modele ~= p:GetModel() then
        c.modele, c.bassin = p:GetModel(), p:LookupBone("ValveBiped.Bip01_Pelvis")
        c.os = { p:LookupBone(PIEDS[1][1]), p:LookupBone(PIEDS[2][1]) }
    end
    if not IsValid(patin) then
        patin = ClientsideModel(P.modele, RENDERGROUP_OPAQUE)
        if not IsValid(patin) then return end
        patin:SetNoDraw(true)
    end
    local taille = p:GetModelScale()
    if patin:GetModelScale() ~= taille then patin:SetModelScale(taille) end
    local bas = math.huge
    for k = 1, 2 do
        local os = c.os[k]
        local m = os and p:GetBoneMatrix(os)
        if m then
            local w, a = LocalToWorld(PIEDS[k][2] * taille, PIEDS[k][3], m:GetTranslation(), m:GetAngles())
            patin:SetPos(w)
            patin:SetAngles(a)
            patin:SetupBones()
            patin:DrawModel()
            if w.z < bas then bas = w.z c.appui = w end
        end
    end
    -- le pied d'appui touche la glace : sans cela, une foulée de course au ralenti flotte
    if c.penche and bas < math.huge then
        local faux = bas - LAME * taille - Glace(c, o.z)
        c.haut = math.Clamp((c.haut or 0) - faux * min(1, RealFrameTime() * 14), -28, 9)
    end
end

-- ── Les marques sur la glace et le bruit des lames ──────────────────────────

local SON = "physics/cardboard/cardboard_box_scrape_smooth_loop1.wav"
util.PrecacheSound(SON)
local MARQUE = CreateMaterial("ark_luge_marque_1", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$translucent"] = 1,
    ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1 })
local blanc = Color(236, 246, 255, 0)

local function Marquer(c, o, t)
    local r = c.traits
    if not r then r = { n = 0, tete = 0, p = {} } c.traits = r end
    if r.n > 0 and (o.x - r.x) ^ 2 + (o.y - r.y) ^ 2 < PAS_MARQUE * PAS_MARQUE then return end
    local coupe = r.n > 0 and (o.x - r.x) ^ 2 + (o.y - r.y) ^ 2 > 300 * 300
    r.x, r.y = o.x, o.y
    r.tete = r.tete % NB_MARQUES + 1
    r.n = min(NB_MARQUES, r.n + 1)
    local e = r.p[r.tete]
    if not e then e = { o = Vector() } r.p[r.tete] = e end
    -- la lame d'appui change de côté à chaque foulée : deux traits qui se croisent
    local y = math.rad(c.cap)
    local l = sin(c.phase * 6.2832 + 0.9) * 8
    e.o:SetUnpacked(o.x + math.sin(y) * l, o.y - math.cos(y) * l, Glace(c, o.z) + 0.4)
    e.t, e.vide = t, coupe or not c.sol
end

local ordre = {}
local function Penser()
    local vue, t = EyePos(), CurTime()
    table.Empty(ordre)
    for i, c in pairs(L.Patins) do
        local p = Entity(i)
        c.pres, c.file, c.marque = false, false, false
        if IsValid(p) and p:IsPlayer() and not p:IsDormant() then
            c.ply, c.dist = p, vue:DistToSqr(p:GetPos())
            if c.dist < LOIN2 then
                c.file = EnGlisse(p)
                if c.file then Mesurer(c, p, p:GetVelocity()) end
                c.sol = p:OnGround()
                ordre[#ordre + 1] = c
            end
        end
    end
    table.sort(ordre, function(a, b) return a.dist < b.dist end)
    local sons, traits = 0, 0
    for k, c in ipairs(ordre) do
        c.pres = k <= CORPS
        if c.file and traits < MARQUES then
            traits, c.marque = traits + 1, true
            Marquer(c, c.ply:GetPos(), t)
        end
        if c.file and sons < 3 then
            sons = sons + 1
            c.sonore = t
            if not c.son then
                c.son = CreateSound(c.ply, SON)
                c.son:SetSoundLevel(62)
                c.son:PlayEx(0, 150)
            end
            local force = min(1, c.v / P.vmax)
            local racle = c.acc < -160 and 0.5 or 0.1 + 0.2 * abs(sin(c.phase * 6.2832 + 0.9)) * c.elan
            c.son:ChangeVolume(c.sol and force * racle or 0, 0.1)
            c.son:ChangePitch(138 + 50 * force, 0.15)
        end
    end
    for _, c in pairs(L.Patins) do
        if c.son and c.sonore ~= t then c.son:Stop() c.son = nil end
    end
end

local function DessinerMarques(prof, ciel, ciel3d)
    if prof or ciel3d or (ciel and render.GetRenderTarget()) then return end
    local t = CurTime()
    local pret = false
    for _, c in pairs(L.Patins) do
        local r = c.traits
        if r and r.n > 2 and c.marque then
            if not pret then render.SetMaterial(MARQUE) pret = true end
            render.StartBeam(r.n)
            for j = r.n - 1, 0, -1 do
                local e = r.p[(r.tete - j - 1) % NB_MARQUES + 1]
                blanc.a = e.vide and 0 or max(0, 1 - (t - e.t) / DUREE) * 95
                render.AddBeam(e.o, 0.9, 0.5, blanc)
            end
            render.EndBeam()
        end
    end
end

-- ── Allumer, éteindre ───────────────────────────────────────────────────────

function L.AllumerPatins(il)
    if il then
        hook.Add("UpdateAnimation", "ARK_Luge_Patins", Animer)
        hook.Add("PrePlayerDraw", "ARK_Luge_Patins", AvantCorps)
        hook.Add("PostPlayerDraw", "ARK_Luge_Patins", ApresCorps)
        hook.Add("Think", "ARK_Luge_Patins", Penser)
        hook.Add("PostDrawOpaqueRenderables", "ARK_Luge_Patins", DessinerMarques)
    else
        hook.Remove("UpdateAnimation", "ARK_Luge_Patins")
        hook.Remove("PrePlayerDraw", "ARK_Luge_Patins")
        hook.Remove("PostPlayerDraw", "ARK_Luge_Patins")
        hook.Remove("Think", "ARK_Luge_Patins")
        hook.Remove("PostDrawOpaqueRenderables", "ARK_Luge_Patins")
        if IsValid(patin) then patin:Remove() end
        patin = nil
    end
end

