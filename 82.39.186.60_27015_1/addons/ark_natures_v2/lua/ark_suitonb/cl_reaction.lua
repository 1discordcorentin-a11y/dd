-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_suitonb/cl_reaction.lua
-- Suiton B « Requins en orbite » : recul de la victime (client), 1,4 s, sans la deplacer.
-- Un modele d'anims cache joue la sequence ; une copie du corps du joueur en recopie les os par nom ; le vrai corps est masque pendant ce
-- temps. Aucune table creee par image. Le hook Think n'existe que pendant une reaction.

local S = ARK_SUITONB
local FONDU, SORTIE = 0.05, 0.1                  -- s : entree depuis la pose affichee, retour a la vraie pose
local sqrt, acos, sin, clamp = math.sqrt, math.acos, math.sin, math.Clamp
local ANG = Angle(0, 0, 0)

local proxys = {}                                -- joueur -> proxy (garde en reserve entre deux reactions)
local inutilisables = {}                         -- modeles dont le moteur refuse l'ecriture des os

local sonde, idSeq
local function Sequence()
    if idSeq then return idSeq end
    if not IsValid(sonde) then
        sonde = ClientsideModel(S.MDL_REACTION, RENDERGROUP_OTHER)
        if not IsValid(sonde) then return end
        sonde:SetNoDraw(true)
    end
    local id = sonde:LookupSequence(S.SEQ_REACTION)
    if id and id >= 0 and string.lower(sonde:GetSequenceName(id) or "") == S.SEQ_REACTION then idSeq = id end
    return idSeq
end
S.PreparerReaction = Sequence

-- ============================================================= fondus (quaternions sur des nombres)
local function QuatPos(m)
    local m00, m01, m02, tx, m10, m11, m12, ty, m20, m21, m22, tz = m:Unpack()
    local tr = m00 + m11 + m22
    local w, x, y, z
    if tr > 0 then
        local s = sqrt(tr + 1) * 2
        w, x, y, z = 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
    elseif m00 > m11 and m00 > m22 then
        local s = sqrt(1 + m00 - m11 - m22) * 2
        w, x, y, z = (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
    elseif m11 > m22 then
        local s = sqrt(1 + m11 - m00 - m22) * 2
        w, x, y, z = (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
    else
        local s = sqrt(1 + m22 - m00 - m11) * 2
        w, x, y, z = (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
    end
    return w, x, y, z, tx, ty, tz
end

local function Ecrire(m, w1, x1, y1, z1, px, py, pz, w2, x2, y2, z2, qx, qy, qz, t)
    local d = w1 * w2 + x1 * x2 + y1 * y2 + z1 * z2
    if d < 0 then d, w2, x2, y2, z2 = -d, -w2, -x2, -y2, -z2 end
    local k0, k1 = 1 - t, t
    if d <= 0.9995 then
        local th = acos(d)
        local sn = sin(th)
        k0, k1 = sin((1 - t) * th) / sn, sin(t * th) / sn
    end
    local w, x, y, z = k0 * w1 + k1 * w2, k0 * x1 + k1 * x2, k0 * y1 + k1 * y2, k0 * z1 + k1 * z2
    local n = sqrt(w * w + x * x + y * y + z * z)
    w, x, y, z = w / n, x / n, y / n, z / n
    m:SetUnpacked(
        1 - 2 * (y * y + z * z), 2 * (x * y - w * z), 2 * (x * z + w * y), px + (qx - px) * t,
        2 * (x * y + w * z), 1 - 2 * (x * x + z * z), 2 * (y * z - w * x), py + (qy - py) * t,
        2 * (x * z - w * y), 2 * (y * z + w * x), 1 - 2 * (x * x + y * y), pz + (qz - pz) * t,
        0, 0, 0, 1)
end

local function Instantane(src, mats, nb)
    for i = 0, nb - 1 do
        local o = i * 7
        src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7] = QuatPos(mats[i])
    end
end

local function Adoucir(w) return w * w * (3 - 2 * w) end

-- ============================================================= corps de remplacement
local function LirePoseReelle(ent, p)
    ent:SetupBones()
    for i = 0, p.nb - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then p.reel[i]:Set(m) end
    end
end

local function CopierApparence(src, dst)
    dst:SetSkin(src:GetSkin())
    for i = 0, src:GetNumBodyGroups() - 1 do dst:SetBodygroup(i, src:GetBodygroup(i)) end
    dst:SetMaterial(src:GetMaterial())
    for i = 0, 31 do dst:SetSubMaterial(i, src:GetSubMaterial(i)) end
    dst:SetColor(src:GetColor())
end

-- tete, cheveux et vetements (enfants en bonemerge) : suivent le corps affiche
local function PrendreGreffe(p, c)
    if IsValid(c) and not c:IsWeapon() and c:GetParent() ~= p.corps then
        c:SetParent(p.corps)
        p.greffes[c] = true
    end
end
local function PrendreGreffes(ent, p)
    PrendreGreffe(p, ent.ARKHead)
    PrendreGreffe(p, ent.ArkEveilTete)
    for _, c in ipairs(ent:GetChildren()) do
        if c:IsEffectActive(EF_BONEMERGE) then PrendreGreffe(p, c) end
    end
end

local function Liberer(ent, detruire)
    local p = proxys[ent]
    if not p then return end
    for c in pairs(p.greffes) do
        if IsValid(c) and c:GetParent() == p.corps then c:SetParent(IsValid(ent) and ent or nil) end
        p.greffes[c] = nil
    end
    if IsValid(ent) and ent.RenderOverride == p.Masque then ent.RenderOverride = p.ancien end
    p.ancien, p.t0, p.fondu = nil, nil, nil
    p.affiche = false
    if IsValid(p.corps) then p.corps:SetNoDraw(true) end
    if IsValid(p.arme) then p.arme:SetNoDraw(false) end
    p.arme = nil
    if detruire then
        proxys[ent] = nil
        if IsValid(p.corps) then p.corps:Remove() end
        if IsValid(p.anim) then p.anim:Remove() end
    end
end

-- os du corps <-> os du modele d'anims, par nom ; reessaye a chaque image tant que les os ne sont pas calcules
local function Carte(p)
    if p.map then return true end
    p.anim:SetupBones()
    p.corps:SetupBones()
    local corps = p.corps
    local nb = corps:GetBoneCount() or 0
    local repos, map, n = {}, {}, 0
    for i = 0, nb - 1 do
        local ia = p.anim:LookupBone(corps:GetBoneName(i) or "")
        map[i] = ia or -1
        if ia then n = n + 1 end
        repos[i] = corps:GetBoneMatrix(i)
    end
    if n == 0 or not repos[0] then return false end
    p.nb, p.refus = nb, 0
    p.parent, p.loc, p.nv, p.reel, p.src, p.ecrit = {}, {}, {}, {}, {}, {}
    for i = 0, nb - 1 do
        local par = corps:GetBoneParent(i)
        if not repos[i] then repos[i] = repos[par] or repos[0] end
        -- os absents du modele d'anims (vetements, torsion) : ils suivent leur parent
        local l = Matrix()
        if par >= 0 then
            l:Set(repos[par])
            l:InvertTR()
            l:Mul(repos[i])
        else
            l:Set(repos[i])
        end
        p.parent[i], p.loc[i] = par, l
        p.nv[i], p.reel[i] = Matrix(), Matrix()
        p.nv[i]:Set(repos[i])
        p.reel[i]:Set(repos[i])
        p.ecrit[i] = corps:BoneHasFlag(i, BONE_USED_BY_ANYTHING)
    end
    p.map = map
    return true
end

local function ConstruireOs(corps, nb)
    local p = corps.ArkSuitonB
    if not p or not p.map or not p.affiche or corps:GetNoDraw() then return end
    -- 3 premieres images : le moteur peut demander un calcul partiel ; on n'ecrit que dans la passe complete du dessin
    if not p.passe and FrameNumber() <= p.image0 + 2 then return end
    local ent, anim = p.ent, p.anim
    if not IsValid(ent) or not ent:Alive() or not IsValid(anim) then return end
    anim:SetupBones()
    local t = CurTime()
    local wf = p.fondu and Adoucir(clamp((t - p.fondu) / FONDU, 0, 1)) or 1
    local ws = Adoucir(clamp((t - p.t0 - S.DUREE_REACTION + SORTIE) / SORTIE, 0, 1))
    local map, par, nv, loc, reel, src = p.map, p.parent, p.nv, p.loc, p.reel, p.src
    for i = 0, math.min(nb, p.nb) - 1 do
        local m, pi = nv[i], par[i]
        local a = map[i] >= 0 and anim:GetBoneMatrix(map[i])
        if a then
            m:Set(a)
        elseif map[i] < 0 and pi >= 0 then
            m:Set(nv[pi])
            m:Mul(loc[i])
        end
        if wf < 1 then
            local o = i * 7
            local w2, x2, y2, z2, qx, qy, qz = QuatPos(m)
            Ecrire(m, src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7], w2, x2, y2, z2, qx, qy, qz, wf)
        end
        if ws > 0 and a then
            local w1, x1, y1, z1, px, py, pz = QuatPos(m)
            local w2, x2, y2, z2, qx, qy, qz = QuatPos(reel[i])
            Ecrire(m, w1, x1, y1, z1, px, py, pz, w2, x2, y2, z2, qx, qy, qz, ws)
        end
        if p.ecrit[i] and not pcall(corps.SetBoneMatrix, corps, i, m) then
            p.ecrit[i] = false
            p.refus = p.refus + 1
            if p.refus == 9 then
                inutilisables[p.mdl] = true
                timer.Simple(0, function() if IsValid(ent) then Liberer(ent, true) end end)
            end
        end
    end
    if wf >= 1 then p.fondu = nil end
end

local function Proxy(ent)
    local p, mdl = proxys[ent], ent:GetModel()
    if inutilisables[mdl] then return end
    if p and (not IsValid(p.corps) or not IsValid(p.anim) or p.mdl ~= mdl) then Liberer(ent, true) p = nil end
    if p then return p end
    p = { mdl = mdl, greffes = {}, affiche = false, ent = ent, image0 = 0 }
    p.anim = ClientsideModel(S.MDL_REACTION, RENDERGROUP_OTHER)
    p.corps = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(p.anim) or not IsValid(p.corps) then
        if IsValid(p.anim) then p.anim:Remove() end
        if IsValid(p.corps) then p.corps:Remove() end
        return
    end
    p.anim:SetNoDraw(true)
    p.corps:SetNoDraw(true)
    p.corps:SetRenderBounds(Vector(-90, -90, -30), Vector(90, 90, 120))
    p.corps.ArkSuitonB = p
    p.corps.GetPlayerColor = function() return IsValid(ent) and ent:GetPlayerColor() or Vector(1, 1, 1) end
    p.Masque = function() end
    p.corps.RenderOverride = function(corps)
        if IsValid(ent) and IsValid(p.anim) then
            local pos = ent:GetPos()
            if pos:DistToSqr(corps:GetPos()) > 0.25 then
                p.anim:SetPos(pos)
                corps:SetPos(pos)
                p.anim:InvalidateBoneCache()
                corps:InvalidateBoneCache()
            end
        end
        if FrameNumber() <= p.image0 + 2 then corps:InvalidateBoneCache() end
        p.passe = true
        corps:SetupBones()
        p.passe = false
        corps:DrawModel()
    end
    p.corps:AddCallback("BuildBonePositions", ConstruireOs)
    proxys[ent] = p
    return p
end

-- ============================================================= boucle (seulement pendant une reaction)
local function Afficher(ent, p)
    if p.affiche then
        Instantane(p.src, p.nv, p.nb)
    else
        LirePoseReelle(ent, p)
        Instantane(p.src, p.reel, p.nb)
        p.affiche, p.image0 = true, FrameNumber()
        CopierApparence(ent, p.corps)
        local arme = ent:GetActiveWeapon()
        if IsValid(arme) then p.arme = arme arme:SetNoDraw(true) end
        PrendreGreffes(ent, p)
        p.tGreffes = CurTime() + 0.2
        p.ancien = ent.RenderOverride
        ent.RenderOverride = p.Masque
    end
    p.fondu, p.nouveau = CurTime(), nil
end

local function Boucle()
    local t, reste = CurTime(), false
    for ent, p in pairs(proxys) do
        if not IsValid(ent) then
            Liberer(ent, true)
        elseif p.t0 then
            if t - p.t0 >= S.DUREE_REACTION or not ent:Alive() or ent:IsDormant() or (p.affiche and ent.RenderOverride ~= p.Masque) then
                Liberer(ent)                      -- fini, ou une autre technique a repris le corps
            else
                reste = true
                local pos = ent:GetPos()
                ANG.y = ent:EyeAngles().y
                p.anim:SetPos(pos)
                p.anim:SetAngles(ANG)
                p.corps:SetPos(pos)
                p.corps:SetAngles(ANG)
                if p.nouveau and Sequence() and Carte(p) then Afficher(ent, p) end
                if p.affiche then
                    if p.anim:GetSequence() ~= idSeq then p.anim:ResetSequence(idSeq) end
                    p.anim:SetPlaybackRate(0)
                    p.anim:SetCycle(clamp((t - p.t0) / S.DUREE_REACTION, 0, 1))
                    p.anim:InvalidateBoneCache()
                    p.corps:InvalidateBoneCache()
                    if t - p.t0 >= S.DUREE_REACTION - SORTIE then LirePoseReelle(ent, p) end
                    if t >= p.tGreffes then PrendreGreffes(ent, p) p.tGreffes = t + 0.2 end
                    local cache = ent:GetNoDraw() or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
                    if p.corps:GetNoDraw() ~= cache then p.corps:SetNoDraw(cache) end
                end
            end
        elseif ent.RenderOverride == p.Masque then
            ent.RenderOverride = nil              -- masque rendu par une autre technique apres coup : jamais de joueur invisible
        end
    end
    if not reste then hook.Remove("Think", "ArkSuitonB_Reaction") end
end

net.Receive(S.NET_REACTION, function()
    local ent, t0 = net.ReadEntity(), net.ReadFloat()
    if not IsValid(ent) or not ent:IsPlayer() or not ent:Alive() or CurTime() - t0 >= S.DUREE_REACTION then return end
    -- Arkaia 12/12 : sans proxy (ark_nv2_anims_proxy 0, defaut), jamais de copie du corps, meme sur un message perdu ou en retard
    local M = ARK_MUDRAS_NV2
    if not (M and M.ProxyActifs and M.ProxyActifs()) then return end
    local p = Proxy(ent)
    if not p then return end
    p.t0, p.nouveau = t0, true
    hook.Add("Think", "ArkSuitonB_Reaction", Boucle)
end)

-- masque rendu apres coup alors que la boucle est arretee
timer.Create("ArkSuitonB_Masques", 0.5, 0, function()
    for ent, p in pairs(proxys) do
        if IsValid(ent) and not p.affiche and ent.RenderOverride == p.Masque then ent.RenderOverride = nil end
    end
end)

hook.Add("EntityRemoved", "ArkSuitonB_Reaction", function(ent) if proxys[ent] then Liberer(ent, true) end end)

