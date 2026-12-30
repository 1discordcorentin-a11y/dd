-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_byakugo_fx.lua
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
--  SCEAU DE LA CENTAINE (rendu) — le losange, le sceau sur la peau, l'aura
--
--  Rendu pur : ce module ne sait rien du réseau. On lui donne un CORPS (le joueur)
--  et une TÊTE (ply.ARKHead) et un état, il dessine. Au labo, on lui passe un
--  personnage reconstruit ; en jeu, cl_byakugo.lua lui passe les joueurs actifs.
--
--  Temps (secondes depuis l'activation, `ta`) :
--    0 → CHARGE      : étincelles qui convergent vers le front, le losange s'allume ;
--    CHARGE → éclat  : étoile au front, deux ondes au sol, colonne de lumière ;
--    puis            : le sceau court du losange sur le visage, puis sur le corps ;
--    tenu            : flammes de chakra, halo, vapeur de régénération, lumière.
--  À la fin (`tf`, secondes depuis la désactivation) : le sceau se retire, une bouffée
--  de vapeur terne, et le losange reste éteint (gris) pendant l'épuisement.
--
--  Coût : réserves fixes de particules (aucune allocation au dessin), sceau du corps
--  seulement à moins de 1500 u, aura à moins de 3500 u.
-- ============================================================================

if SERVER then return end

ARK_BYAKUGO_FX = ARK_BYAKUGO_FX or {}
local F = ARK_BYAKUGO_FX

local T = "slayn/arkaia/arkaia_byakugo/arkaia_byakugo_"
local M = {}
local function Mat(nom) local m = Material(T .. nom) return (m and not m:IsError()) and m or nil end
local function Charger()
    M.traits, M.losange, M.lueur = Mat("visage"), Mat("losange"), Mat("losange_lueur")
    M.trait, M.vide = Mat("trait"), Mat("vide")
    M.flamme, M.anneau, M.etoile = Mat("flamme"), Mat("anneau"), Mat("etoile")
    -- émetteurs Lua : des UnlitGeneric (un SpriteCard ne s'affiche pas sous render.DrawSprite)
    M.douce = CreateMaterial("ArkByakuDouce", "UnlitGeneric", { ["$basetexture"] = "particle/particle_glow_04",
        ["$translucent"] = "1", ["$additive"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
    M.fumee = CreateMaterial("ArkByakuFumee", "UnlitGeneric", { ["$basetexture"] = "particle/smokesprites0001",
        ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
    M.plein = CreateMaterial("ArkByakuPlein", "UnlitGeneric", { ["$basetexture"] = "color/white" })
    -- sans les textures de l'item Workshop, l'aura tient seule (lueurs douces) et le sceau ne se dessine pas
    F.Complet = M.traits ~= nil and M.trait ~= nil and M.vide ~= nil
end
Charger()
hook.Add("InitPostEntity", "ArkByakugoFX_Mat", Charger)

-- ── Réglages du rendu ────────────────────────────────────────────────────────
F.CHARGE = 0.45            -- s : charge du losange avant l'éclat
F.VISAGE = 0.75            -- s : le sceau couvre le visage
F.CORPS = 1.25             -- s : puis le corps
F.RETRAIT = 0.9            -- s : le sceau se retire à la fin
F.PORTEE_SCEAU = 1500
F.PORTEE_AURA = 3500

local ROSE = { 255, 92, 196 }
local ROSE_PALE = { 255, 196, 232 }

local function Lisse(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end

--- Les grandeurs dérivées du temps : pousse du visage, du corps, aura, éclat.
local E = { visage = 0, corps = 0, aura = 0, eclat = 0, charge = 0, losange = 0, fin = 0, gris = 0 }
function F.Etat(ta, tf, penalite)
    local fin = tf and Lisse(tf / F.RETRAIT) or 0
    local tc = ta - F.CHARGE
    E.charge = Lisse(ta / F.CHARGE) * (1 - fin)
    E.eclat = (tc >= 0 and tc < 0.9) and (1 - tc / 0.9) or 0
    E.visage = Lisse(tc / F.VISAGE) * (1 - fin)
    E.corps = Lisse((tc - F.VISAGE * 0.55) / F.CORPS) * (1 - fin)
    E.aura = Lisse(tc / 0.6) * (1 - Lisse((tf or 0) / 0.5))
    E.losange = math.max(E.charge, 0.0)
    E.fin = tf and math.Clamp(tf, 0, 99) or -1
    E.gris = (tf and penalite and tf < penalite) and (1 - Lisse((tf - (penalite - 1)) / 1)) * Lisse(tf / 0.6) or 0
    return E
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 1. LE VISAGE : maillage du visage reconstruit, UV en projection cylindrique
-- ═══════════════════════════════════════════════════════════════════════════
local YC, ANG = 1.2, math.rad(100)
local LOS_U, LOS_V = 0.5, 0.165
local GONFLE = 0.15
local maillages = {}
local function Maillage(modele)
    local c = maillages[modele]
    if c ~= nil then return c end
    maillages[modele] = false
    local meshes, binds = util.GetModelMeshes(modele)
    if not meshes or not binds then return false end
    local face
    for _, m in ipairs(meshes) do if string.find(string.lower(tostring(m.material)), "face_bc", 1, true) then face = m break end end
    if not face or not face.triangles or #face.triangles == 0 then return false end
    -- le visage n'occupe qu'un carré de la plaque (le reste : nuque, oreilles, bouche)
    local function Ile(v) return v.u > 0.6885 and v.u < 0.834 and v.v > 0.1814 and v.v < 0.3279 end
    local tr = face.triangles
    local os = tr[1].weights and tr[1].weights[1] and tr[1].weights[1].bone
    for _, v in ipairs(tr) do if v.weights and v.weights[1] and v.weights[1].weight > 0.9 then os = v.weights[1].bone break end end
    if not os or not binds[os] then return false end
    local bm = binds[os].matrix
    local o = bm:GetTranslation()
    local loc = {}
    local xh, xb = -1e9, 1e9
    for i, v in ipairs(tr) do
        local p = bm * v.pos
        local n = (bm * v.normal) - o
        n:Normalize()
        loc[i] = { p = p, n = n }
        if Ile(v) then xh, xb = math.max(xh, p.x), math.min(xb, p.x) end
    end
    if xh < xb then return false end
    xh, xb = xh + 0.2, xb - 0.2
    local tris, best, bestD = {}, nil, 1e9
    for i = 1, #tr - 2, 3 do
        if Ile(tr[i]) and Ile(tr[i + 1]) and Ile(tr[i + 2]) then
            for k = 0, 2 do
                local l = loc[i + k]
                local u = 0.5 + math.atan2(l.p.z, -(l.p.y - YC)) / (2 * ANG)
                local w = (xh - l.p.x) / (xh - xb)
                tris[#tris + 1] = { pos = l.p + l.n * GONFLE, normal = l.n, u = u, v = w }
                local d = (u - LOS_U) ^ 2 + (w - LOS_V) ^ 2
                if d < bestD then bestD, best = d, l end
            end
        end
    end
    if #tris < 3 or not best then return false end
    local im = Mesh()
    im:BuildFromTriangles(tris)
    c = { mesh = im, os = os, losP = best.p + best.n * (GONFLE + 0.05), losN = best.n }
    maillages[modele] = c
    return c
end

local vFront, vNorm, vEye = Vector(), Vector(), Vector()
local vCol = Vector()
local cHalo, cCoeur = Color(255, 255, 255), Color(255, 255, 255)

--- Où est le losange (point et normale monde) ? Rend false si la tête n'a pas de visage connu.
local function Front(tete)
    if not IsValid(tete) then return false end
    local d = Maillage(tete:GetModel())
    if not d then return false end
    local bm = tete:GetBoneMatrix(d.os)
    if not bm then return false end
    vFront:Set(bm * d.losP)
    vNorm:Set(bm * d.losN)
    vNorm:Sub(bm:GetTranslation())
    return true, d, bm
end
F.Front = function(tete) local ok = Front(tete) return ok and vFront, ok and vNorm end

local function VisageOpaque(tete, e)
    if e.visage <= 0.001 or not M.traits then return end
    local ok, d, bm = Front(tete)
    if not ok then return end
    cam.PushModelMatrix(bm)
    M.traits:SetFloat("$alphatestreference", 1 - 0.8 * e.visage)   -- l'alpha de la texture code l'ordre de pousse
    render.SetMaterial(M.traits)
    d.mesh:Draw()
    cam.PopModelMatrix()
end

local function VisageTranslucide(tete, e, t)
    local ok, d, bm = Front(tete)
    if not ok then return end
    -- le losange : rose quand le sceau vit, gris pendant l'épuisement
    local aL = math.max(e.losange, e.gris * 0.7)
    if aL > 0.01 and M.losange then
        local g = e.gris
        vCol.x, vCol.y, vCol.z = 1 - 0.55 * g, 1 - 0.25 * g, 1 - 0.45 * g
        M.losange:SetVector("$color", vCol)
        M.losange:SetFloat("$alpha", math.Clamp(aL, 0, 1))
        cam.PushModelMatrix(bm)
        render.SetMaterial(M.losange)
        d.mesh:Draw()
        cam.PopModelMatrix()
    end
    -- la lueur traverse la frange (c'est de la lumière), seulement front tourné vers la caméra
    vEye:Set(EyePos())
    vEye:Sub(vFront)
    vEye:Normalize()
    local face = math.Clamp(vNorm:Dot(vEye) * 3, 0, 1)
    -- apres l'eclat, le losange brille plus doucement (il ne doit pas manger le visage de pres)
    local tenu = (e.aura > 0.5 and e.eclat < 0.01) and 0.55 or 0.85
    local g = math.Clamp(e.charge * (tenu + 0.15 * math.sin(t * 7)) + e.eclat * 1.2, 0, 1.6) * face * (1 - e.gris)
    if g <= 0.01 then return end
    cam.IgnoreZ(true)
    if M.lueur then
        cam.PushModelMatrix(bm)
        vCol.x, vCol.y, vCol.z = g, g, g
        M.lueur:SetVector("$color", vCol)
        render.SetMaterial(M.lueur)
        d.mesh:Draw()
        cam.PopModelMatrix()
    end
    render.SetMaterial(M.douce)
    local h = (1.4 + 0.25 * math.sin(t * 6)) * g
    cHalo.r, cHalo.g, cHalo.b, cHalo.a = ROSE[1] * 0.6, ROSE[2] * 0.3, ROSE[3] * 0.6, 255
    render.DrawSprite(vFront, h * 1.9, h * 1.9, cHalo)
    cCoeur.r, cCoeur.g, cCoeur.b, cCoeur.a = 255, 200, 240, 255
    render.DrawSprite(vFront, h * 0.9, h * 0.9, cCoeur)
    -- l'éclat : une étoile qui s'ouvre puis s'éteint
    if e.eclat > 0.01 and M.etoile then
        local k = 1 - e.eclat
        local s = (14 + 42 * Lisse(k * 2.2)) * face
        cHalo.r, cHalo.g, cHalo.b = 255 * e.eclat, 150 * e.eclat, 225 * e.eclat
        render.SetMaterial(M.etoile)
        render.DrawSprite(vFront, s, s, cHalo)
    end
    cam.IgnoreZ(false)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 2. LE CORPS : traits enroulés autour des os, visibles seulement sur la peau
-- ═══════════════════════════════════════════════════════════════════════════
local B = "ValveBiped.Bip01_"
local SEG = { { B .. "Neck1", B .. "Spine4", r = 3.6, w = 0.45, t0 = 0.0, motif = "long" } }
for _, c in ipairs({ "L", "R" }) do
    SEG[#SEG + 1] = { B .. c .. "_UpperArm", B .. c .. "_Forearm", r = 2.1, w = 0.62, t0 = 0.08, motif = "x" }
    SEG[#SEG + 1] = { B .. c .. "_Forearm", B .. c .. "_Hand", r = 1.65, w = 0.55, t0 = 0.26, motif = "x" }
    SEG[#SEG + 1] = { B .. c .. "_Hand", B .. c .. "_Finger2", r = 0.9, w = 0.34, t0 = 0.44, motif = "long" }
    SEG[#SEG + 1] = { B .. c .. "_Thigh", B .. c .. "_Calf", r = 3.3, w = 0.78, t0 = 0.22, motif = "x" }
    SEG[#SEG + 1] = { B .. c .. "_Calf", B .. c .. "_Foot", r = 2.3, w = 0.66, t0 = 0.42, motif = "x" }
    SEG[#SEG + 1] = { B .. c .. "_Foot", B .. c .. "_Toe0", r = 1.3, w = 0.30, t0 = 0.66, motif = "long" }
end
local DUREE_SEG = 0.34
local NPTS = 14
local MOTIFS = {
    x = { { 0.08, 0.92, -1.25, 1.2 }, { 0.16, 0.86, 1.25, -1.15 } },
    long = { { 0.0, 1.0, -0.55, -0.4 }, { 0.05, 0.95, 0.55, 0.4 } },
}
local osCache = {}
local function Os(ent)
    local mdl = ent:GetModel()
    local c = osCache[mdl]
    if c then return c end
    c = {}
    for _, s in ipairs(SEG) do
        local a, b = ent:LookupBone(s[1]), ent:LookupBone(s[2])
        if a and b then c[#c + 1] = { a = a, b = b, s = s } end
    end
    osCache[mdl] = c
    return c
end
local peaux = {}
local nPeaux = 0
local function Peau(tex)
    local m = peaux[tex]
    if m then return m end
    nPeaux = nPeaux + 1
    m = CreateMaterial("ArkByakuPeau" .. nPeaux, "UnlitGeneric", { ["$basetexture"] = tex, ["$alphatest"] = "1", ["$alphatestreference"] = "0.5" })
    m:SetTexture("$basetexture", tex)
    peaux[tex] = m
    return m
end
local texPeau = setmetatable({}, { __mode = "k" })   -- [corps] = nom de la texture (lu une fois par modèle)
local function TexPeau(ent)
    local mdl = ent:GetModel()
    local c = texPeau[ent]
    if c and c.mdl == mdl then return c.tex end
    local mats = ent:GetMaterials()
    local m = mats and mats[1] and Material(mats[1])
    local t = m and m:GetTexture("$basetexture")
    c = { mdl = mdl, tex = t and t:GetName() or false }
    texPeau[ent] = c
    return c.tex
end

local pa, pb, d, e1, e2, n, av = Vector(), Vector(), Vector(), Vector(), Vector(), Vector(), Vector()
local PTS = {}
for i = 1, NPTS do PTS[i] = Vector() end
local cTrait = Color(34, 18, 22, 255)

local function Trait(tr, r, w0, kp, eye)
    if kp <= 0 then return end
    local s0, s1, th0, th1 = tr[1], tr[2], tr[3], tr[4]
    render.StartBeam(NPTS)
    for i = 1, NPTS do
        local k = (i - 1) / (NPTS - 1) * kp
        local th = th0 + (th1 - th0) * k
        local ct, st = math.cos(th), math.sin(th)
        n.x, n.y, n.z = e1.x * ct + e2.x * st, e1.y * ct + e2.y * st, e1.z * ct + e2.z * st
        local t = s0 + (s1 - s0) * k
        local q = PTS[i]
        q.x, q.y, q.z = pa.x + d.x * t + n.x * r, pa.y + d.y * t + n.y * r, pa.z + d.z * t + n.z * r
        local larg = w0 * (1 - k ^ 1.6) * math.min(1, k * 7 + 0.35) * math.min(1, (kp - k) * 10 + 0.12)
        av.x, av.y, av.z = eye.x - q.x, eye.y - q.y, eye.z - q.z
        av:Normalize()
        cTrait.a = 235 * math.Clamp((n.x * av.x + n.y * av.y + n.z * av.z) * 4 + 0.25, 0, 1)
        render.AddBeam(q, larg, k * 3, cTrait)
    end
    render.EndBeam()
end

local function CorpsOpaque(corps, e)
    if e.corps <= 0.001 or not (M.trait and M.vide) then return end
    local os = Os(corps)
    if #os == 0 then return end
    local tex = TexPeau(corps)
    if not tex then return end
    local eye = EyePos()
    -- 1. pochoir : les pixels de peau visibles (alpha de la texture du corps = masque de peau)
    render.SetStencilWriteMask(0xFF)
    render.SetStencilTestMask(0xFF)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS)
    render.SetStencilPassOperation(STENCIL_REPLACE)
    render.SetStencilFailOperation(STENCIL_KEEP)
    render.SetStencilZFailOperation(STENCIL_KEEP)
    render.OverrideColorWriteEnable(true, false)
    render.OverrideDepthEnable(true, false)
    -- le sous-matériau 0 (peau teintée) passe avant MaterialOverrideByIndex : on l'échange le temps
    -- de cette passe, et on remet celui que le jeu a posé (son nom est gardé sur le corps)
    local nom = corps._ArkBodySkinMatName
    if nom then corps:SetSubMaterial(0, "!" .. Peau(tex):GetName()) end
    local nb = #(corps:GetMaterials() or {})
    for i = 0, nb - 1 do render.MaterialOverrideByIndex(i, i == 0 and Peau(tex) or M.vide) end
    corps:DrawModel()
    render.MaterialOverrideByIndex()
    if nom then corps:SetSubMaterial(0, "!" .. nom) end
    render.OverrideDepthEnable(false)
    render.OverrideColorWriteEnable(false)
    render.SetStencilCompareFunction(STENCIL_EQUAL)
    render.SetStencilPassOperation(STENCIL_KEEP)
    -- 2. les traits, sans profondeur, dans le pochoir
    cam.IgnoreZ(true)
    render.SetMaterial(M.trait)
    local avant = corps:GetForward()
    local sc = corps:GetModelScale() or 1
    for _, o in ipairs(os) do
        local s = o.s
        local kp = math.Clamp((e.corps - s.t0) / DUREE_SEG, 0, 1)
        if kp > 0 then
            local ma, mb = corps:GetBoneMatrix(o.a), corps:GetBoneMatrix(o.b)
            if ma and mb then
                pa:Set(ma:GetTranslation())
                pb:Set(mb:GetTranslation())
                d:Set(pb)
                d:Sub(pa)
                local L = d:Length()
                if L > 0.5 then
                    local dx, dy, dz = d.x / L, d.y / L, d.z / L
                    local dot = avant.x * dx + avant.y * dy + avant.z * dz
                    e1.x, e1.y, e1.z = avant.x - dx * dot, avant.y - dy * dot, avant.z - dz * dot
                    if e1:LengthSqr() < 1e-4 then e1:Set(ma:GetRight()) end
                    e1:Normalize()
                    e2.x, e2.y, e2.z = dy * e1.z - dz * e1.y, dz * e1.x - dx * e1.z, dx * e1.y - dy * e1.x
                    for _, tr in ipairs(MOTIFS[s.motif]) do Trait(tr, s.r * sc, s.w * sc, kp, eye) end
                end
            end
        end
    end
    cam.IgnoreZ(false)
    render.SetStencilEnable(false)
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 3. L'AURA : flammes de chakra, halo, vapeur, ondes au sol, colonne
-- ═══════════════════════════════════════════════════════════════════════════
local OS_AURA = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Spine4", "ValveBiped.Bip01_L_UpperArm", "ValveBiped.Bip01_R_UpperArm",
    "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_L_Hand", "ValveBiped.Bip01_R_Hand",
    "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_R_Calf",
    "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_L_Clavicle", "ValveBiped.Bip01_R_Clavicle" }   -- pas la tete : des flammes au-dessus d'elle font des rais
local OS_HALO = { "ValveBiped.Bip01_Spine2", "ValveBiped.Bip01_Pelvis", "ValveBiped.Bip01_Head1" }
local osAura = {}
local function OsAura(ent, liste)
    local mdl = ent:GetModel()
    local cle = mdl .. (liste == OS_HALO and "|h" or "|a")
    local c = osAura[cle]
    if c then return c end
    c = {}
    for _, nom in ipairs(liste) do local b = ent:LookupBone(nom) if b then c[#c + 1] = b end end
    osAura[cle] = c
    return c
end

-- réserve commune de particules (flammes, vapeur, étincelles de charge)
local MAX_FL, MAX_VA, MAX_ET, MAX_MO = 160, 70, 36, 48
local FL, VA, ET, MO = {}, {}, {}, {}
for i = 1, MAX_FL do FL[i] = { p = Vector(), v = Vector(), t0 = -99, vie = 1, w = 8, h = 16 } end
for i = 1, MAX_VA do VA[i] = { p = Vector(), v = Vector(), t0 = -99, vie = 1, s = 10, gris = false } end
for i = 1, MAX_ET do ET[i] = { o = Vector(), dir = Vector(), t0 = -99, vie = 0.4, r0 = 30, ent = nil } end
for i = 1, MAX_MO do MO[i] = { p = Vector(), v = Vector(), t0 = -99, vie = 1, s = 2, ph = 0 } end
local iFL, iVA, iET, iMO = 0, 0, 0, 0

-- accumulateurs d'émission par corps (table faible : un joueur parti ne retient rien)
local accs = setmetatable({}, { __mode = "k" })
local function Acc(ent)
    local a = accs[ent]
    if not a then a = { fl = 0, va = 0, et = 0, gris = 0, mo = 0 } accs[ent] = a end
    return a
end

local function PosOs(ent, b, out)
    local m = ent:GetBoneMatrix(b)
    if not m then return false end
    out:Set(m:GetTranslation())
    return true
end
local vTmp, vCentre = Vector(), Vector()

--- Émet les particules d'un corps pour cette image (appelé une fois par image et par joueur visible).
local function Emettre(corps, e, t, dt, regen, vise)
    local a = Acc(corps)
    local os = OsAura(corps, OS_AURA)
    if #os == 0 then return end
    -- flammes : plus nombreuses juste après l'éclat
    if e.aura > 0.01 then
        a.fl = a.fl + dt * (72 + 80 * e.eclat) * e.aura
        vCentre:Set(corps:GetPos())
        while a.fl >= 1 do
            a.fl = a.fl - 1
            if PosOs(corps, os[math.random(#os)], vTmp) then
                iFL = iFL % MAX_FL + 1
                local q = FL[iFL]
                -- poussee vers la silhouette : la flamme nait au bord du corps, pas dedans
                local ox, oy = vTmp.x - vCentre.x, vTmp.y - vCentre.y
                local l = math.sqrt(ox * ox + oy * oy)
                if l < 0.01 then ox, oy, l = 1, 0, 1 end
                local r = math.Rand(3, 7)
                q.p:Set(vTmp)
                q.p.x, q.p.y, q.p.z = q.p.x + ox / l * r + math.Rand(-3, 3), q.p.y + oy / l * r + math.Rand(-3, 3), q.p.z + math.Rand(-3, 2)
                q.v.x, q.v.y, q.v.z = math.Rand(-5, 5), math.Rand(-5, 5), math.Rand(16, 30)
                q.t0, q.vie = t, math.Rand(0.3, 0.48)
                q.w = math.Rand(9, 13.5)
                q.h = q.w * math.Rand(1.35, 1.7)
            end
        end
        -- escarbilles : petites lueurs qui montent lentement en flottant autour du corps
        a.mo = a.mo + dt * 16 * e.aura
        while a.mo >= 1 do
            a.mo = a.mo - 1
            if PosOs(corps, os[math.random(#os)], vTmp) then
                iMO = iMO % MAX_MO + 1
                local q = MO[iMO]
                q.p:Set(vTmp)
                q.p.x, q.p.y = q.p.x + math.Rand(-14, 14), q.p.y + math.Rand(-14, 14)
                q.v.x, q.v.y, q.v.z = math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(10, 22)
                q.t0, q.vie, q.s, q.ph = t, math.Rand(1.3, 2.2), math.Rand(1.3, 2.4), math.Rand(0, 6.28)
            end
        end
        -- vapeur : la régénération fume (plus fort quand les PV remontent)
        a.va = a.va + dt * (7 + 22 * (regen or 0)) * e.aura
        while a.va >= 1 do
            a.va = a.va - 1
            if PosOs(corps, os[math.random(#os)], vTmp) then
                iVA = iVA % MAX_VA + 1
                local q = VA[iVA]
                q.p:Set(vTmp)
                q.v.x, q.v.y, q.v.z = math.Rand(-6, 6), math.Rand(-6, 6), math.Rand(14, 28)
                q.t0, q.vie, q.s, q.gris = t, math.Rand(0.9, 1.6), math.Rand(7, 13), false
            end
        end
    end
    -- étincelles de la charge : elles convergent vers le front
    if e.charge > 0.01 and e.charge < 0.99 and e.fin < 0 and vise then
        a.et = a.et + dt * 60
        while a.et >= 1 do
            a.et = a.et - 1
            iET = iET % MAX_ET + 1
            local q = ET[iET]
            q.ent = corps
            local ang = math.Rand(0, math.pi * 2)
            q.dir.x, q.dir.y, q.dir.z = math.cos(ang), math.sin(ang), math.Rand(-0.6, 0.8)
            q.dir:Normalize()
            q.o:Set(vise)
            q.t0, q.vie, q.r0 = t, math.Rand(0.25, 0.4), math.Rand(22, 38)
        end
    end
    -- épuisement : une bouffée de vapeur terne à la fin
    if e.fin >= 0 and e.fin < 0.5 then
        a.gris = a.gris + dt * 40
        while a.gris >= 1 do
            a.gris = a.gris - 1
            if PosOs(corps, os[math.random(#os)], vTmp) then
                iVA = iVA % MAX_VA + 1
                local q = VA[iVA]
                q.p:Set(vTmp)
                q.v.x, q.v.y, q.v.z = math.Rand(-10, 10), math.Rand(-10, 10), math.Rand(10, 22)
                q.t0, q.vie, q.s, q.gris = t, math.Rand(1.0, 1.8), math.Rand(9, 15), true
            end
        end
    end
end

local cF = Color(255, 255, 255)
--- Dessine toutes les particules vivantes (une fois par image, tous joueurs confondus).
local function DessinerParticules(t, dt)
    if M.flamme then
        render.SetMaterial(M.flamme)
        for i = 1, MAX_FL do
            local q = FL[i]
            local age = t - q.t0
            if age >= 0 and age < q.vie then
                local k = age / q.vie
                q.p.x, q.p.y, q.p.z = q.p.x + q.v.x * dt, q.p.y + q.v.y * dt, q.p.z + q.v.z * dt
                local al = math.min(1, k * 8) * (1 - k) ^ 1.3
                cF.r, cF.g, cF.b, cF.a = ROSE[1] * al, ROSE[2] * al, ROSE[3] * al, 255
                render.DrawSprite(q.p, q.w * (1 - 0.35 * k), q.h * (0.8 + 0.5 * k), cF)
            end
        end
    end
    render.SetMaterial(M.fumee)
    for i = 1, MAX_VA do
        local q = VA[i]
        local age = t - q.t0
        if age >= 0 and age < q.vie then
            local k = age / q.vie
            q.p.x, q.p.y, q.p.z = q.p.x + q.v.x * dt, q.p.y + q.v.y * dt, q.p.z + q.v.z * dt
            local al = 115 * math.min(1, k * 6) * (1 - k) ^ 1.5
            if q.gris then cF.r, cF.g, cF.b = 168, 160, 172 else cF.r, cF.g, cF.b = ROSE_PALE[1], ROSE_PALE[2], ROSE_PALE[3] end
            cF.a = al
            local s = q.s * (0.7 + 0.9 * k)
            render.DrawSprite(q.p, s, s, cF)
        end
    end
    render.SetMaterial(M.douce)
    for i = 1, MAX_MO do
        local q = MO[i]
        local age = t - q.t0
        if age >= 0 and age < q.vie then
            local k = age / q.vie
            q.p.x = q.p.x + (q.v.x + math.sin(t * 2.3 + q.ph) * 6) * dt
            q.p.y = q.p.y + (q.v.y + math.cos(t * 1.9 + q.ph) * 6) * dt
            q.p.z = q.p.z + q.v.z * dt
            local al = math.min(1, k * 5) * (1 - k) ^ 1.2 * (0.7 + 0.3 * math.sin(t * 9 + q.ph))
            cF.r, cF.g, cF.b, cF.a = 255 * al, 175 * al, 235 * al, 255
            render.DrawSprite(q.p, q.s * 2.4, q.s * 2.4, cF)
            cF.r, cF.g, cF.b = 255 * al, 245 * al, 252 * al
            render.DrawSprite(q.p, q.s * 0.8, q.s * 0.8, cF)
        end
    end
    for i = 1, MAX_ET do
        local q = ET[i]
        local age = t - q.t0
        if age >= 0 and age < q.vie and IsValid(q.ent) then
            local k = age / q.vie
            local r = q.r0 * (1 - k) ^ 1.5
            vTmp.x, vTmp.y, vTmp.z = q.o.x + q.dir.x * r, q.o.y + q.dir.y * r, q.o.z + q.dir.z * r
            local al = math.min(1, k * 5) * 255
            cF.r, cF.g, cF.b, cF.a = 255, 150 + 80 * k, 230, al
            local s = 2.2 + 1.5 * k
            render.DrawSprite(vTmp, s, s, cF)
        end
    end
end

local cHaloCorps = Color(255, 255, 255)
local vSol, vHaut = Vector(), Vector(0, 0, 1)
local function AuraFixe(corps, e, t)
    -- halo doux du corps (respire)
    if e.aura > 0.01 then
        render.SetMaterial(M.douce)
        local res = 0.82 + 0.18 * math.sin(t * 3.1)
        for i, b in ipairs(OsAura(corps, OS_HALO)) do
            if PosOs(corps, b, vTmp) then
                local s = (i == 3 and 26 or 46) * res
                local k = e.aura * (i == 3 and 0.35 or 0.5)
                cHaloCorps.r, cHaloCorps.g, cHaloCorps.b, cHaloCorps.a = ROSE[1] * k, ROSE[2] * k, ROSE[3] * k, 255
                render.DrawSprite(vTmp, s, s * 1.4, cHaloCorps)
            end
        end
    end
    -- l'éclat : deux ondes au sol et une colonne de lumière
    if e.eclat > 0.01 then
        local k = 1 - e.eclat
        vSol:Set(corps:GetPos())
        vSol.z = vSol.z + 2
        -- flash : une boule de lumiere au torse qui s'ouvre et s'eteint
        if PosOs(corps, OsAura(corps, OS_HALO)[1] or 0, vTmp) then
            local al = (1 - k) ^ 2.2
            local sz = 40 + 150 * Lisse(k * 1.6)
            render.SetMaterial(M.douce)
            cF.r, cF.g, cF.b, cF.a = 255 * al, 140 * al, 220 * al, 255
            render.DrawSprite(vTmp, sz, sz, cF)
        end
        if M.anneau then
            render.SetMaterial(M.anneau)
            for j = 0, 1 do
                local kk = math.Clamp((k - j * 0.14) / (1 - j * 0.14), 0, 1)
                if kk > 0 then
                    local r = 14 + 220 * Lisse(kk ^ 0.7)
                    local al = (1 - kk) ^ 1.4 * (j == 0 and 1 or 0.6)
                    cF.r, cF.g, cF.b, cF.a = ROSE[1] * al, ROSE[2] * al, ROSE[3] * al, 255
                    render.DrawQuadEasy(vSol, vHaut, r * 2, r * 2, cF, t * 40)
                end
            end
        end
        do
            local al = (1 - k) ^ 2
            vTmp:Set(vSol)
            vTmp.z = vTmp.z + 70
            render.SetMaterial(M.douce)
            cF.r, cF.g, cF.b, cF.a = ROSE[1] * al * 0.8, ROSE[2] * al * 0.8, ROSE[3] * al * 0.8, 255
            render.DrawSprite(vTmp, 70 + 40 * k, 300 + 80 * k, cF)
            if M.flamme then
                cF.r, cF.g, cF.b = 255 * al, 210 * al, 245 * al
                render.SetMaterial(M.flamme)
                render.DrawSprite(vTmp, 26 + 20 * k, 220 + 60 * k, cF)
            end
        end
    end
end

local function Lumiere(corps, e, id)
    if e.aura < 0.02 and e.eclat < 0.02 then return end
    local dl = DynamicLight(id)
    if not dl then return end
    vTmp:Set(corps:GetPos())
    vTmp.z = vTmp.z + 44
    dl.pos = vTmp
    dl.r, dl.g, dl.b = ROSE[1], ROSE[2], ROSE[3]
    dl.brightness = 0.9 * e.aura + 2.2 * e.eclat
    dl.size = 150 + 160 * e.eclat
    dl.decay = 1500
    dl.dietime = CurTime() + 0.1
end

-- ═══════════════════════════════════════════════════════════════════════════
-- 4. API
-- ═══════════════════════════════════════════════════════════════════════════
--- Passe opaque (après les modèles) : sceau du visage et du corps.
function F.DessinerOpaque(corps, tete, e, dist2)
    if dist2 and dist2 > F.PORTEE_SCEAU * F.PORTEE_SCEAU then return end
    if not F.Complet then return end
    VisageOpaque(tete, e)
    CorpsOpaque(corps, e)
end

--- Passe translucide : losange, éclat, aura. `regen` (0..1) : la vapeur suit le soin.
function F.DessinerTranslucide(corps, tete, e, t, dt, regen, id, dist2)
    if dist2 and dist2 > F.PORTEE_AURA * F.PORTEE_AURA then return end
    local vise = Front(tete) and vFront or nil
    VisageTranslucide(tete, e, t)
    Emettre(corps, e, t, dt, regen, vise)
    AuraFixe(corps, e, t)
    Lumiere(corps, e, id or (6100 + corps:EntIndex()))
end

--- Toutes les particules (une fois par image, après les joueurs).
function F.DessinerParticules(t, dt) DessinerParticules(t, dt) end

