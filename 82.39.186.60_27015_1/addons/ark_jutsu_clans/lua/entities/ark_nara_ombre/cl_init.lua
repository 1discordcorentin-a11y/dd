-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ark_nara_ombre/cl_init.lua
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
-- Rendu 100% procedural : aucune texture ni modele propre a la technique.
-- La bande d'ombre epouse le sol, les fils relient le lanceur a sa victime.
--
-- La longueur est RECALCULEE ici image par image (ENT:ComputeLength) au lieu
-- d'etre lue dans une variable reseau : c'est ce qui rend l'extension lisse.

include("shared.lua")

-- Constantes de fichier : rien ne s'alloue dans le chemin de rendu (OPTIMISATION.md §2).
local VEC_UP     = Vector(0, 0, 1)
local MAT_BEAM   = Material("cable/physbeam")
-- Textures dediees : la coulee d'encre pour le ruban, la flaque a bord flou
-- pour les deux extremites. Si l'item n'est pas encore monte, Material rend
-- un materiau d'erreur : on retombe alors sur le rendu uni, sans rien casser.
local MAT_BAND   = Material("slayn/arkaia/arkaia_effects_shadow/trail")
local MAT_POOL   = Material("slayn/arkaia/arkaia_effects_shadow/shadowfloor")
local HAS_BAND   = MAT_BAND and not MAT_BAND:IsError()
local HAS_POOL   = MAT_POOL and not MAT_POOL:IsError()

local CULL_DIST  = 3000 * 3000
local SEG_LEN    = 18
local MAX_SEGS   = 90        -- borne dure : 1400u / 18 = 78, on garde de la marge
local BAND_WIDTH = 35
local TILE_LEN   = 220       -- longueur d'un motif de la coulee, en unites
local POOL_R     = 46        -- rayon de la flaque sous les pieds
local REBUILD_DT = 1 / 15    -- le profil du sol se reconstruit 15 fois/s, pas par frame

-- Scratchs mutes en place, un par site de dessin.
local sTrace = { start = nil, endpos = nil, mask = MASK_SOLID, filter = nil }
local sUp    = Vector()
local sDown  = Vector()
local sDir   = Vector()
local sQuadA = Vector()
local sQuadB = Vector()
local sQuadC = Vector()
local sQuadD = Vector()

-- Fils : bassin du lanceur -> extremites de la victime.
local THREADS = {
    { from = "ValveBiped.Bip01_Pelvis", to = "ValveBiped.Bip01_R_Foot" },
    { from = "ValveBiped.Bip01_Pelvis", to = "ValveBiped.Bip01_L_Foot" },
    { from = "ValveBiped.Bip01_Pelvis", to = "ValveBiped.Bip01_R_Hand" },
    { from = "ValveBiped.Bip01_Pelvis", to = "ValveBiped.Bip01_L_Hand" },
}

-- Cache d'os par (entite, model). Sentinelle false pour les absents : on ne
-- repaie jamais un LookupBone rate.
local function CachedBone(ent, name)
    local mdl = ent:GetModel()
    if ent.ArkNaraBoneModel ~= mdl then
        ent.ArkNaraBoneModel = mdl
        ent.ArkNaraBones = {}
    end
    local cache = ent.ArkNaraBones
    local id = cache[name]
    if id == nil then
        id = ent:LookupBone(name) or false
        cache[name] = id
    end
    if id == false then return nil end
    return id
end

local function BonePos(ent, name)
    local id = CachedBone(ent, name)
    if not id then return nil end
    local m = ent:GetBoneMatrix(id)
    if not m then return nil end
    return m:GetTranslation()
end

function ENT:Initialize()
    -- Bornes larges une fois pour toutes : l'ombre part loin devant l'entite.
    self:SetRenderBounds(Vector(-1600, -1600, -400), Vector(1600, 1600, 400))
    self.ArkPts       = {}
    self.ArkPtCount   = 0
    self.ArkNextBuild = 0
    self.ArkLastLen   = -1
end

-- Reconstruit le ruban qui epouse le sol. Une trace par segment : c'est cher,
-- donc throttle et table reutilisee (jamais de {} par frame).
function ENT:BuildBand(sx, sy, sz, dx, dy, length)
    -- Perpendiculaire horizontale, en scalaires. C'est bien (dy, -dx) : c'est
    -- ce que rend dir:Cross(up). L'inverse retourne le ruban, et un ruban a
    -- l'envers se fait supprimer par le backface culling — invisible.
    local rx, ry = dy, -dx
    local rl = math.sqrt(rx * rx + ry * ry)
    if rl < 0.001 then
        self.ArkPtCount = 0
        return
    end
    rx, ry = rx / rl, ry / rl

    local steps = math.Clamp(math.floor(length / SEG_LEN), 1, MAX_SEGS)
    local pts   = self.ArkPts
    local lastZ = sz

    sTrace.filter = self.ArkFilter
    sTrace.start  = sUp
    sTrace.endpos = sDown

    for i = 0, steps do
        local frac = i / steps
        local cx = sx + dx * (frac * length)
        local cy = sy + dy * (frac * length)

        sUp.x,   sUp.y,   sUp.z   = cx, cy, sz + 400
        sDown.x, sDown.y, sDown.z = cx, cy, sz - 600

        local tr = util.TraceLine(sTrace)
        local gz
        if tr.Hit then
            -- 1 unite au-dessus du sol : a 0.1 le ruban z-fight avec le terrain
            -- et disparait par plaques selon l'angle de vue.
            gz = tr.HitPos.z + 1
            lastZ = gz
        else
            gz = lastZ
        end

        local w = BAND_WIDTH * (1 - frac * 0.45)
        local p = pts[i + 1]
        if not p then
            p = { l = Vector(), r = Vector() }
            pts[i + 1] = p
        end
        p.l.x, p.l.y, p.l.z = cx - rx * w, cy - ry * w, gz
        p.r.x, p.r.y, p.r.z = cx + rx * w, cy + ry * w, gz
        -- Coordonnee le long de la coulee : la texture se repete tous les
        -- TILE_LEN unites au lieu d'etre etiree sur toute la longueur.
        p.v = (frac * length) / TILE_LEN
    end

    self.ArkPtCount = steps + 1
end

-- Une flaque : un simple quad horizontal centre entre les deux bords du ruban.
-- La texture est un disque a bord flou, donc l'orientation n'a aucune importance.
function ENT:PoolQuad(p)
    if not p then return end
    local cx = (p.l.x + p.r.x) * 0.5
    local cy = (p.l.y + p.r.y) * 0.5
    local cz = p.l.z + 0.4          -- juste au-dessus du ruban, pas de z-fight

    sQuadA.x, sQuadA.y, sQuadA.z = cx - POOL_R, cy - POOL_R, cz
    sQuadB.x, sQuadB.y, sQuadB.z = cx + POOL_R, cy - POOL_R, cz
    sQuadC.x, sQuadC.y, sQuadC.z = cx + POOL_R, cy + POOL_R, cz
    sQuadD.x, sQuadD.y, sQuadD.z = cx - POOL_R, cy + POOL_R, cz

    mesh.Position(sQuadA) mesh.Color(4, 4, 9, 235) mesh.Normal(VEC_UP) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
    mesh.Position(sQuadB) mesh.Color(4, 4, 9, 235) mesh.Normal(VEC_UP) mesh.TexCoord(0, 1, 0) mesh.AdvanceVertex()
    mesh.Position(sQuadC) mesh.Color(4, 4, 9, 235) mesh.Normal(VEC_UP) mesh.TexCoord(0, 1, 1) mesh.AdvanceVertex()

    mesh.Position(sQuadA) mesh.Color(4, 4, 9, 235) mesh.Normal(VEC_UP) mesh.TexCoord(0, 0, 0) mesh.AdvanceVertex()
    mesh.Position(sQuadC) mesh.Color(4, 4, 9, 235) mesh.Normal(VEC_UP) mesh.TexCoord(0, 1, 1) mesh.AdvanceVertex()
    mesh.Position(sQuadD) mesh.Color(4, 4, 9, 235) mesh.Normal(VEC_UP) mesh.TexCoord(0, 0, 1) mesh.AdvanceVertex()
end

function ENT:Draw() end

function ENT:DrawTranslucent()
    local caster = self:GetOwner()
    if not IsValid(caster) then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local start = caster:GetPos()
    -- Cull distance : de loin, on ne paie ni les traces ni le mesh.
    if lp:EyePos():DistToSqr(start) > CULL_DIST then return end

    local length = self:ComputeLength()
    if length < 5 then return end

    local victim = self:GetLinkTarget()

    -- Direction : vers la victime si accrochee, sinon la visee du lanceur.
    if IsValid(victim) then
        local to = victim:GetPos()
        sDir.x, sDir.y, sDir.z = to.x - start.x, to.y - start.y, 0
    else
        local aim = caster:GetAimVector()
        sDir.x, sDir.y, sDir.z = aim.x, aim.y, 0
    end
    local dl = math.sqrt(sDir.x * sDir.x + sDir.y * sDir.y)
    if dl < 0.001 then return end
    local dx, dy = sDir.x / dl, sDir.y / dl

    if not self.ArkFilter then self.ArkFilter = { self } end
    self.ArkFilter[2] = caster
    self.ArkFilter[3] = IsValid(victim) and victim or nil

    local now = CurTime()
    if now >= self.ArkNextBuild or math.abs(length - self.ArkLastLen) > 40 then
        self:BuildBand(start.x, start.y, start.z, dx, dy, length)
        self.ArkNextBuild = now + REBUILD_DT
        self.ArkLastLen   = length
    end

    local n = self.ArkPtCount
    if n >= 2 then
        -- Enroulement identique a celui qui tournait en production : right vaut
        -- dir:Cross(up), et les triangles partent de p.l. Une seule face suffit
        -- donc, et le $nocull du materiau couvre le reste. Surtout pas de
        -- double passe : en translucide elle redouble l'alpha des bords et
        -- z-fight avec elle-meme.
        if HAS_BAND then render.SetMaterial(MAT_BAND) else render.SetColorMaterial() end

        mesh.Begin(MATERIAL_TRIANGLES, (n - 1) * 2)
        local pts = self.ArkPts
        for i = 2, n do
            local p, c = pts[i - 1], pts[i]
            local pv, cv = p.v, c.v

            mesh.Position(p.l) mesh.Color(6, 6, 12, 240) mesh.Normal(VEC_UP) mesh.TexCoord(0, 0, pv) mesh.AdvanceVertex()
            mesh.Position(p.r) mesh.Color(6, 6, 12, 240) mesh.Normal(VEC_UP) mesh.TexCoord(0, 1, pv) mesh.AdvanceVertex()
            mesh.Position(c.r) mesh.Color(6, 6, 12, 240) mesh.Normal(VEC_UP) mesh.TexCoord(0, 1, cv) mesh.AdvanceVertex()

            mesh.Position(p.l) mesh.Color(6, 6, 12, 240) mesh.Normal(VEC_UP) mesh.TexCoord(0, 0, pv) mesh.AdvanceVertex()
            mesh.Position(c.r) mesh.Color(6, 6, 12, 240) mesh.Normal(VEC_UP) mesh.TexCoord(0, 1, cv) mesh.AdvanceVertex()
            mesh.Position(c.l) mesh.Color(6, 6, 12, 240) mesh.Normal(VEC_UP) mesh.TexCoord(0, 0, cv) mesh.AdvanceVertex()
        end
        mesh.End()

        -- Flaques : sous les pieds du lanceur toujours, sous ceux de la victime
        -- une fois la prise faite. Une ombre qui s'etire encore se termine en
        -- pointe, pas en tache.
        if HAS_POOL then
            render.SetMaterial(MAT_POOL)
            local last = IsValid(victim) and n or nil
            mesh.Begin(MATERIAL_TRIANGLES, last and 4 or 2)
            self:PoolQuad(pts[1])
            if last then self:PoolQuad(pts[last]) end
            mesh.End()
        end
    end

    -- Les fils n'existent que pendant la prise.
    if not IsValid(victim) then return end

    -- Les fils reprennent la coulee d'encre : meme matiere que le ruban, plutot
    -- qu'un cable generique.
    render.SetMaterial(HAS_BAND and MAT_BAND or MAT_BEAM)
    for i = 1, #THREADS do
        local t = THREADS[i]
        local a = BonePos(caster, t.from)
        local b = BonePos(victim, t.to)
        if a and b then
            render.DrawBeam(a, b, 4, 0, 1, color_black)
        end
    end
end

