-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_taiyogan_fx.lua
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

-- ============================================================================
--  TAIYŌGAN (rendu) — la lumière du soleil dans les yeux
--
--  Rendu pur : on lui donne une TÊTE (ply.ARKHead) et un état { niveau, actif, t },
--  il dessine. Les yeux sont trouvés dans le maillage de la tête (matériaux
--  mi_chr_eyes_*l_01 / *r_01) : le centre exact de chaque œil, en repère de l'os.
--
--  Par étape (la texture de l'iris change à part, par le système des pupilles) :
--    1 éveil       : halo doré qui respire ;
--    2 rayons      : + éclat en étoile qui tourne lentement ;
--    3 couronne    : + anneau gradué qui tourne à contresens ;
--    4 soleil éternel : + grand éclat, arcs de lumière qui crépitent depuis les yeux.
--  À l'activation (`t` < 0,6 s) : flash, l'anneau s'ouvre.
--
--  La lumière traverse la frange (cam.IgnoreZ) mais s'efface quand l'œil se détourne
--  de la caméra. Aucune allocation au dessin.
-- ============================================================================

if SERVER then return end

ARK_TAIYOGAN_FX = ARK_TAIYOGAN_FX or {}
local F = ARK_TAIYOGAN_FX

local M = {}
local function Mat(nom) local m = Material("slayn/arkaia/arkaia_soleil/arkaia_soleil_" .. nom) return (m and not m:IsError()) and m or nil end
local function Charger()
    M.eclat, M.halo, M.anneau, M.couronne = Mat("eclat"), Mat("halo"), Mat("anneau"), Mat("couronne")
    M.douce = CreateMaterial("ArkTaiyoDouce", "UnlitGeneric", { ["$basetexture"] = "particle/particle_glow_04",
        ["$translucent"] = "1", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
    M.trait = Mat("rai") or M.douce
    M.halo = M.halo or M.douce
end
Charger()
hook.Add("InitPostEntity", "ArkTaiyoganFX_Mat", Charger)

local OR = { 255, 196, 90 }
local OR_PALE = { 255, 236, 180 }
local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end

-- ── Les yeux dans le maillage de la tête ─────────────────────────────────────
local yeux = {}
local function Yeux(modele)
    local c = yeux[modele]
    if c ~= nil then return c end
    yeux[modele] = false
    local meshes, binds = util.GetModelMeshes(modele)
    if not meshes or not binds then return false end
    local res = {}
    for _, m in ipairs(meshes) do
        local nom = string.lower(tostring(m.material))
        -- « mi_chr_eyes_wthinl_01 » / « …r_01 » : le cote se lit a la lettre avant le numero
        local lr = string.match(nom, "eyes_.-([lr])_%d+$")
        local cote = (lr == "l" and "g") or (lr == "r" and "d") or nil
        if cote and m.triangles and #m.triangles > 0 then
            local os = m.triangles[1].weights and m.triangles[1].weights[1] and m.triangles[1].weights[1].bone
            local b = os and binds[os]
            if b then
                local s, n = Vector(0, 0, 0), 0
                local avant = Vector(0, 0, 0)
                for _, v in ipairs(m.triangles) do
                    s:Add(b.matrix * v.pos)
                    n = n + 1
                end
                s:Div(n)
                -- l'avant de l'oeil : la moyenne des normales de sa moitie exterieure (la cornee)
                for _, v in ipairs(m.triangles) do
                    local p = b.matrix * v.pos
                    local nv = (b.matrix * v.normal) - b.matrix:GetTranslation()
                    if (p - s):Dot(nv) > 0 then avant:Add(nv) end
                end
                avant:Normalize()
                res[cote] = { p = s, n = avant, os = os }
            end
        end
    end
    if not (res.g and res.d) then return false end
    yeux[modele] = res
    return res
end
F.Yeux = Yeux

-- ── Dessin ──────────────────────────────────────────────────────────────────
local vO, vN, vE, vA, vB = Vector(), Vector(), Vector(), Vector(), Vector()
local HAUT = Vector(0, 0, 1)
local cA = Color(255, 255, 255)
local PTS = {}
for i = 1, 8 do PTS[i] = Vector() end
local arcs = {}            -- [cle] = { pts = {...}, renouv }
for i = 1, 16 do arcs[i] = { t = -1, ang = 0, lon = 0, pli = {} } end

local function Coul(k, r, g, b, a) cA.r, cA.g, cA.b, cA.a = r * k, g * k, b * k, a or 255 return cA end

--- Un arc de lumiere qui part de l'oeil : un trait brise, renouvele toutes les 0,08 s.
local function Arc(i, base, t, dir1, dir2, force)
    local A = arcs[i]
    if t - A.t > 0.08 or t < A.t then
        A.t = t
        A.ang = math.Rand(-1.1, 1.1)
        A.lon = math.Rand(2.2, 4.6)
        for k = 1, 8 do A.pli[k] = math.Rand(-0.8, 0.8) end
    end
    render.StartBeam(8)
    for k = 1, 8 do
        local u = (k - 1) / 7
        local q = PTS[k]
        local l = A.lon * u
        q.x = base.x + (dir1.x * math.cos(A.ang) + dir2.x * math.sin(A.ang)) * l + dir2.x * A.pli[k] * l * 0.35
        q.y = base.y + (dir1.y * math.cos(A.ang) + dir2.y * math.sin(A.ang)) * l + dir2.y * A.pli[k] * l * 0.35
        q.z = base.z + (dir1.z * math.cos(A.ang) + dir2.z * math.sin(A.ang)) * l + dir2.z * A.pli[k] * l * 0.35 + (A.pli[(k % 8) + 1]) * l * 0.15
        render.AddBeam(q, 0.4 * (1 - u) * force + 0.05, u, Coul(force * (1 - u * 0.75), 255, 230, 160))
    end
    render.EndBeam()
end

--- etat : { niveau = 1..4, actif = 0..1 (fondu), t = secondes depuis l'activation }
function F.Dessiner(tete, e)
    if not IsValid(tete) or (e.actif or 0) <= 0.01 then return end
    local d = Yeux(tete:GetModel())
    if not d then return end
    local niv, t = e.niveau or 1, e.t or 99
    local ct = CurTime()
    vE:Set(EyePos())
    cam.IgnoreZ(true)
    for ci, cote in ipairs({ "g", "d" }) do
        local o = d[cote]
        local bm = tete:GetBoneMatrix(o.os)
        if bm then
            vO:Set(bm * o.p)
            vN:Set(bm * o.n)
            vN:Sub(bm:GetTranslation())
            vA:Set(vE) vA:Sub(vO) vA:Normalize()
            local face = math.Clamp(vN:Dot(vA) * 2.2 + 0.2, 0, 1) * e.actif
            if face > 0.01 then
                local res = 0.85 + 0.15 * math.sin(ct * 3 + ci)
                local flash = t < 0.6 and (1 - t / 0.6) or 0
                -- halo (toutes les etapes)
                render.SetMaterial(M.halo)
                local h = (1.1 + 0.35 * niv) * res + 6 * flash
                render.DrawSprite(vO, h, h, Coul(face * (0.55 + 0.1 * niv), OR[1], OR[2], OR[3]))
                -- rayons solaires
                if niv >= 2 and M.eclat then
                    local s = (2.8 + 1.6 * (niv - 2)) * res * (1 + 1.5 * flash)
                    render.SetMaterial(M.eclat)
                    render.DrawQuadEasy(vO, vA, s, s, Coul(face, OR_PALE[1], OR_PALE[2], OR_PALE[3]), ct * 14 + ci * 20)
                end
                -- couronne : serree autour de l'iris ; a l'activation elle s'ouvre grand puis se referme
                if niv >= 3 and M.anneau then
                    local s = 1.35 * (0.96 + 0.04 * res) + 3.2 * flash
                    render.SetMaterial(M.anneau)
                    render.DrawQuadEasy(vO, vA, s, s, Coul(face * (0.55 + 0.45 * flash), OR[1], OR[2], OR[3]), -ct * 22)
                end
                -- soleil eternel : grand eclat et arcs qui crepitent
                if niv >= 4 then
                    if M.eclat then
                        local s = (5 + 1.2 * math.sin(ct * 7 + ci)) * (1 + flash)
                        render.SetMaterial(M.eclat)
                        render.DrawQuadEasy(vO, vA, s, s, Coul(face * 0.7, 255, 236, 190), 45 + ct * 6)
                    end
                    render.SetMaterial(M.trait)
                    -- vB = vA x haut (calcule a la main : aucune allocation)
                    vB.x, vB.y, vB.z = vA.y, -vA.x, 0
                    if vB:LengthSqr() < 0.01 then vB.x, vB.y, vB.z = 1, 0, 0 end
                    vB:Normalize()
                    -- courts, vers la tempe, en eventail vers le haut et le bas (des eruptions, pas un trait)
                    local sortie = (cote == "g") and -1 or 1
                    vB:Mul(sortie)
                    for k = 1, 4 do Arc((ci - 1) * 8 + k, vO, ct + k * 0.013, vB, HAUT, face) end
                end
            end
        end
    end
    cam.IgnoreZ(false)
end

--- Lumiere doree au visage (une par porteur).
function F.Lumiere(tete, e, id)
    if not IsValid(tete) or (e.actif or 0) <= 0.05 then return end
    local dl = DynamicLight(id)
    if not dl then return end
    vO:Set(tete:GetPos())
    vO.z = vO.z + 4
    dl.pos = vO
    dl.r, dl.g, dl.b = OR[1], OR[2], OR[3]
    dl.brightness = (0.25 + 0.2 * (e.niveau or 1)) * e.actif + ((e.t or 99) < 0.6 and 2 or 0)
    dl.size = 60 + 30 * (e.niveau or 1)
    dl.decay = 1000
    dl.dietime = CurTime() + 0.1
end

