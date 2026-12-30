-- oink.industries
-- lua source: addons/ark_trame/lua/ark_trame/cl_proxy_anim.lua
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

local E = ARK_MATATABI
local P = E.PREFIXE

local etats = {}
local actifs = {}
E._ProxyEtats, E._ProxyActifs = etats, actifs
-- derniere image ou le moteur a appele PostPlayerDraw pour un joueur qui a un corps ici (voir le dessin du corps)
local equipe = setmetatable({}, { __mode = "k" })
hook.Add("PostPlayerDraw", "ArkTrame_ProxyEquipement", function(ply)
    if actifs[ply] then equipe[ply] = FrameNumber() end
end)
E._ProxyInutilisables = E._ProxyInutilisables or {}

local CurTime, IsValid, pcall = CurTime, IsValid, pcall
local sqrt, acos, sin, clamp, max = math.sqrt, math.acos, math.sin, math.Clamp, math.max
local ANG = Angle(0, 0, 0)

local function Vivant(ent) if ent:IsPlayer() then return ent:Alive() end return true end
local function Lacet(ent) if ent:IsPlayer() then return ent:EyeAngles().y end return ent:GetAngles().y end

local sondes = {}
local seqIds = {}
local function ModeleSeq(seq)
    local t = E.ANIMS_PROXY[seq]
    return t and t.mdl
end
local function InfoSeq(seq)
    local i = seqIds[seq]
    if i ~= nil then return i end
    local mdl = ModeleSeq(seq)
    if not mdl then return false end
    local sonde = sondes[mdl]
    if not IsValid(sonde) then

        sonde = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(sonde) then return false end
        sonde:SetNoDraw(true)
        sondes[mdl] = sonde
    end
    local id = sonde:LookupSequence(seq)
    if not id or id < 0 then return false end
    i = { id = id, duree = sonde:SequenceDuration(id), mdl = mdl }
    seqIds[seq] = i
    return i
end
E.ProxyInfoSeq = InfoSeq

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
    local k0, k1
    if d > 0.9995 then
        k0, k1 = 1 - t, t
    else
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

local function DepuisInstantane(m, src, i, t)
    local o = i * 7
    local w2, x2, y2, z2, qx, qy, qz = QuatPos(m)
    Ecrire(m, src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7], w2, x2, y2, z2, qx, qy, qz, t)
end

local function VersMatrice(m, cible, t)
    local w1, x1, y1, z1, px, py, pz = QuatPos(m)
    local w2, x2, y2, z2, qx, qy, qz = QuatPos(cible)
    Ecrire(m, w1, x1, y1, z1, px, py, pz, w2, x2, y2, z2, qx, qy, qz, t)
end

local function Instantane(src, mats, nb)
    for i = 0, nb - 1 do
        local o = i * 7
        src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7] = QuatPos(mats[i])
    end
end

local function Adoucir(w) return w * w * (3 - 2 * w) end

local function PrendreGreffe(p, c)
    if IsValid(c) and not c:IsWeapon() and c:GetParent() ~= p.corps then
        c:SetParent(p.corps)
        p.greffes[c] = true
    end
    -- le systeme des personnages (ARK_FixHeadFloating) laisse ici une tete portee par ce corps :
    -- sans ce marqueur, il la recolle au joueur, qui n'est pas dessine, et elle clignote
    if IsValid(c) and not c:IsWeapon() then c.ArkGreffeProxy = p.corps end
end

local function PrendreGreffes(ent, p)
    PrendreGreffe(p, ent.ARKHead)
    PrendreGreffe(p, ent.ArkEveilTete)
    for _, c in ipairs(ent:GetChildren()) do
        if c:IsEffectActive(EF_BONEMERGE) and not c.ArkMatatabiGreffe then PrendreGreffe(p, c) end
    end
end

local function RendreGreffes(ent, p)
    for c in pairs(p.greffes) do
        if IsValid(c) and c:GetParent() == p.corps then c:SetParent(IsValid(ent) and ent or nil) end
        if IsValid(c) then c.ArkGreffeProxy = nil end
        p.greffes[c] = nil
    end
end

-- LA TAILLE DU PERSONNAGE. Tout le calcul des os (fondus en quaternions, InvertTR du haut du corps) suppose des matrices
-- sans echelle : il se fait a la taille 1, modele d'animation compris. La taille s'ajoute a l'ecriture, autour de
-- l'origine du corps comme le fait le moteur, et se retire de la pose lue sur le vrai joueur.
local function Echeller(m, k, ox, oy, oz)
    local a, b, c, tx, d, e, f, ty, g, h, i, tz = m:Unpack()
    m:SetUnpacked(a * k, b * k, c * k, ox + (tx - ox) * k,
                  d * k, e * k, f * k, oy + (ty - oy) * k,
                  g * k, h * k, i * k, oz + (tz - oz) * k,
                  0, 0, 0, 1)
end

local function LirePoseReelle(ent, p)
    ent:SetupBones()
    local reel = p.reel
    local s = p.echelle or 1
    local o = s ~= 1 and ent:GetPos()
    for i = 0, p.nb - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then
            reel[i]:Set(m)
            if o then Echeller(reel[i], 1 / s, o.x, o.y, o.z) end
        end
    end
end

local function CopierApparence(src, dst)
    dst:SetSkin(src:GetSkin())
    for i = 0, src:GetNumBodyGroups() - 1 do dst:SetBodygroup(i, src:GetBodygroup(i)) end
    dst:SetMaterial(src:GetMaterial())
    for i = 0, 31 do
        local m = src:GetSubMaterial(i)
        if m and m ~= "" then dst:SetSubMaterial(i, m) end
    end
    dst:SetColor(src:GetColor())
end
E.ProxyCopierApparence = CopierApparence

local function Liberer(ent, detruire)
    local p = actifs[ent]
    if not p then return end
    RendreGreffes(ent, p)
    if IsValid(ent) and E.ProxyMasquer then E.ProxyMasquer(ent, p, false) end
    p.affiche, p.st, p.fondu, p.sortie = false, nil, nil, nil
    if IsValid(p.corps) then p.corps:SetNoDraw(true) end
    if IsValid(p.arme) then p.arme:SetNoDraw(false) end
    p.arme = nil
    if detruire then
        actifs[ent] = nil
        if IsValid(p.corps) then p.corps:Remove() end
        if IsValid(p.anim) then p.anim:Remove() end
    end
end
E.ProxyLiberer = Liberer

local HAUT = { "Spine", "Neck", "Head", "Clavicle", "UpperArm", "Forearm", "Hand", "Finger", "Ulna", "Wrist", "Bicep", "Elbow", "Shoulder", "Trapezius", "Anim_Attachment" }
local function EstHaut(nom)
    for _, h in ipairs(HAUT) do if string.find(nom, h, 1, true) then return true end end
    return false
end

local function Carte(p)
    if p.map then return p.map end
    if not IsValid(p.anim) or not IsValid(p.corps) then return end
    p.anim:SetupBones()
    p.corps:SetupBones()
    local corps = p.corps
    local nb = corps:GetBoneCount() or 0
    if nb <= 0 then return end
    local map, n = {}, 0
    local ancien = {}
    for i = 0, nb - 1 do
        local nom = corps:GetBoneName(i) or ""
        local ia = p.anim:LookupBone(nom)
        map[i] = ia or -1
        if ia then n = n + 1 end
        ancien[i] = corps:GetBoneMatrix(i)
    end
    if n == 0 or not ancien[0] then return end
    for i = 1, nb - 1 do

        if not ancien[i] then ancien[i] = ancien[corps:GetBoneParent(i)] or ancien[0] end
    end
    p.nb = nb
    p.parent, p.haut_os, p.loc = {}, {}, {}
    p.am, p.nv, p.reel = {}, {}, {}
    p.src = {}
    p.ecrit, p.refus = {}, 0
    for i = 0, nb - 1 do
        local par = corps:GetBoneParent(i)
        p.parent[i] = par
        p.haut_os[i] = EstHaut(corps:GetBoneName(i) or "")

        local l = Matrix()
        if par >= 0 then
            l:Set(ancien[par])
            l:InvertTR()
            l:Mul(ancien[i])
        else
            l:Set(ancien[i])
        end
        p.loc[i] = l
        p.am[i], p.nv[i], p.reel[i] = Matrix(), Matrix(), Matrix()

        p.ecrit[i] = corps:BoneHasFlag(i, BONE_USED_BY_ANYTHING)
        p.nv[i]:Set(ancien[i])
        p.reel[i]:Set(ancien[i])
        for k = 1, 7 do p.src[i * 7 + k] = 0 end
    end
    p.tmp = Matrix()
    p.mEch = Matrix()
    p.n = n
    p.map = map
    return map
end

local function ConstruireOs(corps, nb)
    local p = corps.ArkMatatabiProxy
    if not p or not p.map or not p.affiche then return end

    if corps:GetNoDraw() then return end

    if not p.passe and p.frameAffiche and FrameNumber() <= p.frameAffiche + 2 then return end
    local ent = p.ent
    if not IsValid(ent) or not Vivant(ent) or ent:GetNoDraw() then return end
    local anim = p.anim
    if not IsValid(anim) then return end
    anim:SetupBones()
    local t = CurTime()
    p.tOs = t
    local s, mEch = p.echelle or 1, p.mEch
    local fondu, sortie = p.fondu, p.sortie
    local wf = fondu and Adoucir(clamp((t - fondu.t0) / fondu.d, 0, 1))
    local ws = sortie and Adoucir(clamp((t - sortie.t0) / sortie.d, 0, 1))
    local map, par, am, nv, loc, reel, src, tmp = p.map, p.parent, p.am, p.nv, p.loc, p.reel, p.src, p.tmp
    local haut, hautOs = p.st and p.st.haut, p.haut_os
    if nb > p.nb then nb = p.nb end
    for i = 0, nb - 1 do
        local m = nv[i]
        local ia, pi = map[i], par[i]
        local copie = false
        if ia >= 0 then
            local a = anim:GetBoneMatrix(ia)
            if a then
                am[i]:Set(a)
                if not haut then
                    m:Set(a)
                    copie = true
                elseif hautOs[i] then

                    if pi >= 0 and map[pi] >= 0 then
                        tmp:Set(am[pi])
                        tmp:InvertTR()
                        tmp:Mul(a)
                        m:Set(nv[pi])
                        m:Mul(tmp)
                    else
                        m:Set(a)
                    end
                    copie = true
                else
                    m:Set(reel[i])
                end
            end
        elseif pi >= 0 then
            m:Set(nv[pi])
            m:Mul(loc[i])
        end
        if fondu and wf < 1 then DepuisInstantane(m, src, i, wf) end
        if sortie and copie then VersMatrice(m, reel[i], ws) end
        if p.ecrit[i] then
            local ecrite = m
            if s ~= 1 then
                ecrite = mEch
                ecrite:Set(m)
                Echeller(ecrite, s, p.ox, p.oy, p.oz)
            end

            if not pcall(corps.SetBoneMatrix, corps, i, ecrite) then
                p.ecrit[i] = false
                p.refus = p.refus + 1
                if p.refus > 8 and not E._ProxyInutilisables[p.mdl] then
                    E._ProxyInutilisables[p.mdl] = true
                    local e = p.ent
                    timer.Simple(0, function() if IsValid(e) then Liberer(e, true) end end)
                end
            end
        end
    end
    if fondu and wf >= 1 then p.fondu = nil end
end

local function Proxy(ent, mdlAnim)
    local p = actifs[ent]
    local mdl = ent:GetModel()
    if E._ProxyInutilisables[mdl] then return end
    if p and (not IsValid(p.corps) or not IsValid(p.anim) or p.mdl ~= mdl) then
        Liberer(ent, true)
        p = nil
    end
    if p then return p end
    p = { mdl = mdl, greffes = {}, affiche = false, ent = ent }
    p.anim = ClientsideModel(mdlAnim, RENDERGROUP_OTHER)
    p.corps = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(p.anim) or not IsValid(p.corps) then
        if IsValid(p.anim) then p.anim:Remove() end
        if IsValid(p.corps) then p.corps:Remove() end
        return
    end
    p.anim:SetNoDraw(true)
    p.corps:SetNoDraw(true)
    p.corps:SetRenderBounds(Vector(-320, -320, -40), Vector(320, 320, 560))
    p.corps.ArkMatatabiProxy = p
    p.corps.GetPlayerColor = function() return IsValid(ent) and ent.GetPlayerColor and ent:GetPlayerColor() or Vector(1, 1, 1) end
    p.corps.RenderOverride = function(corps, flags)

        if IsValid(ent) and IsValid(p.anim) then
            local pos = (p.st and p.st.ancre) or ent:GetPos()
            if pos:DistToSqr(corps:GetPos()) > 0.25 then
                p.anim:SetPos(pos)
                corps:SetPos(pos)
                p.ox, p.oy, p.oz = pos.x, pos.y, pos.z
                p.anim:InvalidateBoneCache()
                corps:InvalidateBoneCache()
            end
        end

        if p.frameAffiche and FrameNumber() <= p.frameAffiche + 2 then corps:InvalidateBoneCache() end
        p.passe = true
        corps:SetupBones()
        p.passe = false
        corps:DrawModel()
        -- 16/12/2026 (Slayn : le masque reste au visage) : masque, chapeau et lame rejoues sur ce corps quand le moteur
        -- n'appelle pas PostPlayerDraw pour le joueur cache (releve a l'image precedente).
        if Ark_Toshi and Ark_Toshi.DessinerEquipement and FrameNumber() - (equipe[ent] or 0) > 1 then
            Ark_Toshi.DessinerEquipement(ent, p)
        end

        if E.EveilApresCorps then E.EveilApresCorps(ent, corps, flags) end
    end
    p.corps:AddCallback("BuildBonePositions", ConstruireOs)
    actifs[ent] = p
    return p
end

function E.CorpsVisible(ent)
    local p = actifs[ent]
    if p and p.affiche and IsValid(p.corps) then return p.corps end
end

-- modele d'animation du proxy (cache, sans rappel Lua) : sert de parent aux effets qui lisent les os hors du fil principal
function E.AnimProxy(ent)
    local p = actifs[ent]
    if p and p.affiche and IsValid(p.anim) and IsValid(p.corps) then return p.anim end
end

function E.ProxySeq(ent)
    local p = actifs[ent]
    if p and p.affiche and p.st and IsValid(p.corps) then return p.st.seq end
end

local function Visible(ent, p)
    local cache = not p.map or not p.affiche or ent:GetNoDraw() or not Vivant(ent) or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
    if p.corps:GetNoDraw() ~= cache then p.corps:SetNoDraw(cache) end
end

-- ── LA CAMERA SUIT LE CORPS ──────────────────────────────────────────────────────────────────────────────────────
-- Pour les sequences de E.CameraSuitCorps, le corps visible quitte la place du vrai joueur (griffe, envol, assaut) et la
-- camera de jeu reste sur ce dernier. Elle suit donc le bassin du corps visible (ARK_CAM_DECALAGES, lu par la camera de
-- jeu), lanceur comme victime. La reference est prise au depart : le decalage part de zero, sans coupe, et s'eteint
-- avec le fondu de sortie, ou sur CAM_RETOUR si aucune sortie ne vient. Un SetPos serveur (victime ancree) deplace le
-- joueur et retire la meme distance au decalage : la vue ne saute pas.
E.CameraSuitCorps = E.CameraSuitCorps or {}

local BASSIN = "ValveBiped.Bip01_Pelvis"
local CAM_MARGE, CAM_RETOUR = 0.6, 0.3
local suivi
local DEC = Vector()

local function BassinDe(p)
    local b = p.bassin
    if b == nil then b = p.corps:LookupBone(BASSIN) or -1 p.bassin = b end
    return b
end

local function DecalageCorps(me)
    local t = CurTime()
    if not suivi or t > suivi.fin or me ~= LocalPlayer() then
        suivi = nil
        if ARK_CAM_DECALAGES then ARK_CAM_DECALAGES.ArkMatatabi = nil end
        return
    end
    local p = actifs[me]
    if not p or not p.affiche or not p.map or not p.tOs or t - p.tOs > 0.1 then return end
    local m = p.nv[BassinDe(p)]
    if not m then return end
    local pos = me:GetPos()
    local w = clamp((suivi.fin - t) / CAM_RETOUR, 0, 1)
    if p.sortie then w = w * (1 - Adoucir(clamp((t - p.sortie.t0) / p.sortie.d, 0, 1))) end
    w = w * (p.echelle or 1)
    DEC.x = (m:GetField(1, 4) - pos.x - suivi.x) * w
    DEC.y = (m:GetField(2, 4) - pos.y - suivi.y) * w
    DEC.z = (m:GetField(3, 4) - pos.z - suivi.z) * w
    local l2 = DEC:LengthSqr()
    if l2 < 4 or l2 > 640000 then return end
    return DEC
end
E.ProxyDecalageCamera = DecalageCorps

local function SuivreCamera(ent, p, st, reference)
    if not ARK_CAM_DECALAGES then return end
    local t = CurTime()
    if not E.CameraSuitCorps[st.seq] then
        -- le geste suivant n'est plus suivi (posture du mode partiel) : retour en douceur
        if suivi then suivi.fin = math.min(suivi.fin, t + CAM_RETOUR) end
        return
    end
    if not suivi or t > suivi.fin then
        local m = reference[BassinDe(p)]
        if not m then return end
        local pos = ent:GetPos()
        suivi = { x = m:GetField(1, 4) - pos.x, y = m:GetField(2, 4) - pos.y, z = m:GetField(3, 4) - pos.z }
    end
    suivi.fin = t + (st.duree or 1) / max(st.vitesse or 1, 0.01) - (t - st.t0) + CAM_MARGE
    ARK_CAM_DECALAGES.ArkMatatabi = DecalageCorps
end

local function Demarrer(ent, p, st)
    local depuisCorps = p.affiche and p.map
    p.st = st
    p.sortie = nil
    if not p.map then return end
    -- a chaque geste : /setsize peut l'avoir changee. Posee apres Carte, qui lit les os du corps a la taille 1.
    local taille = ent:GetModelScale() or 1
    if p.echelle ~= taille then
        p.echelle = taille
        p.corps:SetModelScale(taille, 0)
    end
    local depart = st.ancre or ent:GetPos()
    p.ox, p.oy, p.oz = depart.x, depart.y, depart.z
    if depuisCorps then
        Instantane(p.src, p.nv, p.nb)
    else
        LirePoseReelle(ent, p)
        Instantane(p.src, p.reel, p.nb)
    end
    if ent == LocalPlayer() then SuivreCamera(ent, p, st, depuisCorps and p.nv or p.reel) end
    p.fondu = { t0 = CurTime(), d = max(st.fin or E.PROXY_FONDU_ENTREE, 0.01) }
    if not p.affiche then
        p.affiche = true
        p.frameAffiche = FrameNumber()
        CopierApparence(ent, p.corps)
        local arme = ent.GetActiveWeapon and ent:GetActiveWeapon()
        if IsValid(arme) then p.arme = arme arme:SetNoDraw(true) end
        PrendreGreffes(ent, p)
        p.tGreffes = CurTime() + 0.2
    end
end

local function Sortir(p, d)
    if p.sortie or not p.affiche then return end
    p.sortie = { t0 = CurTime(), d = max(d or E.PROXY_FONDU_SORTIE, 0.05) }
end

-- COURSE ORIENTEE PAR LA VITESSE (13/11/2026, posture du mode eveil, E.PROXY_LACET_VITESSE) : le corps suit la
-- direction de deplacement que voit le client, en continu, au lieu d'attendre un nouvel etat du serveur a chaque
-- virage (chaque etat relancait un fondu : le corps tournait par a-coups). La cible est relue 20 fois par seconde
-- (GetVelocity cree un vecteur), l'angle la rejoint a chaque image, sans allocation.
local LACET_SUIVI, LACET_RELECTURE = 540, 0.05
local function LacetVitesse(ent, p, st, t)
    if not p.lacetV or t - (p.lacetVt or 0) > 0.2 then
        p.lacetV = st.lacet or Lacet(ent)
        p.lacetCible, p.tLacetV = p.lacetV, 0
    end
    p.lacetVt = t
    if t >= p.tLacetV then
        p.tLacetV = t + LACET_RELECTURE
        local v = ent:GetVelocity()
        if v.x * v.x + v.y * v.y > 400 then p.lacetCible = math.deg(math.atan2(v.y, v.x)) end
    end
    p.lacetV = math.ApproachAngle(p.lacetV, p.lacetCible, LACET_SUIVI * FrameTime())
    return p.lacetV
end

local function Cycle(st, t)
    local c = (t - st.t0) * st.vitesse / max(st.duree, 0.01)
    if st.boucle then return c % 1, false end
    return clamp(c, 0, 1), c >= 1
end

hook.Add("Think", "ArkMatatabi_Proxy", function()
    local t = CurTime()
    for ent, st in pairs(etats) do
        if not st.id then
            local info = InfoSeq(st.seq)
            if info then st.id, st.duree = info.id, info.duree end
        end
        if not IsValid(ent) or ent:IsDormant() or not Vivant(ent) or (not st.id and CurTime() - st.t0 > 2) then
            etats[ent] = nil
            if IsValid(ent) then Liberer(ent) end
        elseif not st.id then

        else
            local p = actifs[ent]
            if not p or p.st ~= st then
                local mdlAnim = ModeleSeq(st.seq)
                p = Proxy(ent, mdlAnim)
                if p and IsValid(p.anim) and p.anim:GetModel() ~= mdlAnim then
                    p.anim:SetModel(mdlAnim)
                    p.anim:SetupBones()
                end
                if p then Demarrer(ent, p, st) end
            end
            if p then
                if not p.map and Carte(p) then Demarrer(ent, p, st) end
                local c, fini = Cycle(st, t)
                if not st.boucle and not p.sortie then
                    local tenir = E.PROXY_TENIR_FIN and E.PROXY_TENIR_FIN[st.seq]
                    if tenir then

                        if fini then Sortir(p, tenir) end
                    else
                        local reste = (1 - c) * st.duree / max(st.vitesse, 0.01)
                        if reste <= (st.fout or E.PROXY_FONDU_SORTIE) then Sortir(p, reste) end
                    end
                end
                if fini then etats[ent] = nil end
                local anim = p.anim
                if anim:GetSequence() ~= st.id then anim:ResetSequence(st.id) end
                anim:SetPlaybackRate(0)
                anim:SetCycle(c)
            end
        end
    end
    for ent, p in pairs(actifs) do
        if not IsValid(ent) then
            Liberer(ent, true)
        elseif p.affiche then
            local st = etats[ent]
            if not st and not p.sortie then
                Liberer(ent)
            elseif p.sortie and (t - p.sortie.t0 >= p.sortie.d or not Vivant(ent) or ent:IsDormant()) then

                if etats[ent] == p.st then etats[ent] = nil end
                Liberer(ent)
            else
                if p.sortie or (p.st and p.st.haut) then LirePoseReelle(ent, p) end
                local lv = p.st and E.PROXY_LACET_VITESSE and E.PROXY_LACET_VITESSE[p.st.seq]
                if lv then ANG.y = LacetVitesse(ent, p, p.st, t) else ANG.y = (p.st and p.st.lacet) or Lacet(ent) end
                local pos = (p.st and p.st.ancre) or ent:GetPos()

                local arc = p.st and p.st.arc
                if arc then
                    local x = (t - p.st.t0) / max(arc[2], 0.01)
                    if x > 0 and x < 1 then pos = pos + Vector(0, 0, 4 * arc[1] * x * (1 - x)) end
                end
                p.anim:SetPos(pos)
                p.anim:SetAngles(ANG)
                p.corps:SetPos(pos)
                p.corps:SetAngles(ANG)
                p.ox, p.oy, p.oz = pos.x, pos.y, pos.z
                p.anim:InvalidateBoneCache()
                p.corps:InvalidateBoneCache()
                if t >= (p.tGreffes or 0) then
                    PrendreGreffes(ent, p)
                    p.tGreffes = t + 0.2
                end
                Visible(ent, p)
            end
        end
    end
end)

local function NeRienDessiner() end
local function Masquer(ent, p, oui)
    if oui then
        if ent.RenderOverride ~= NeRienDessiner then
            p.roAncien = ent.RenderOverride
            ent.RenderOverride = NeRienDessiner
        end
    elseif ent.RenderOverride == NeRienDessiner then
        ent.RenderOverride = p.roAncien
        p.roAncien = nil
    end
end

function E.JoueurMasque(ent)
    return IsValid(ent) and ent.RenderOverride == NeRienDessiner
end

function E.ProxyDiag(ent)
    local p = actifs[ent]
    if not p then return nil end
    return p.affiche and true or false, IsValid(p.corps) and p.corps:GetNoDraw() or nil, p.corps
end
hook.Add("Think", "ArkMatatabi_ProxyMasque", function()
    for ent, p in pairs(actifs) do
        if IsValid(ent) then Masquer(ent, p, p.affiche and p.map and true or false) end
    end
end)
E.ProxyMasquer = Masquer

hook.Add("EntityRemoved", "ArkMatatabi_Proxy", function(ent)
    if actifs[ent] then Liberer(ent, true) end
    etats[ent] = nil
end)

net.Receive(E.NET_ETAT, function()
    local ent = net.ReadEntity()
    local st, foutArret
    if net.ReadBool() then
        st = { seq = net.ReadString(), t0 = net.ReadFloat(), vitesse = net.ReadFloat(), boucle = net.ReadBool(),
               fin = net.ReadFloat(), fout = net.ReadFloat(), haut = net.ReadBool() }
        local l = net.ReadFloat()
        if l > -9999 then st.lacet = l end
        if net.ReadBool() then st.ancre = net.ReadVector() end
        if net.ReadBool() then st.arc = { net.ReadFloat(), net.ReadFloat() } end
    else
        foutArret = net.ReadFloat()
    end

    local ng = net.ReadUInt(3)
    local gl = {}
    for k = 1, ng do gl[k] = net.ReadString() end
    if IsValid(ent) then E.GreffesRecues(ent, gl) end
    if not IsValid(ent) then return end

    local actuel = etats[ent]
    if st then
        if actuel and actuel.seq == st.seq and actuel.t0 == st.t0 then return end
        local info = InfoSeq(st.seq)
        local tab = E.ANIMS_PROXY[st.seq]
        if not info and not tab then return end
        st.id = info and info.id
        st.duree = info and info.duree or tab.duree

        if not st.boucle and (CurTime() - st.t0) * st.vitesse >= st.duree then return end
        etats[ent] = st
    else
        etats[ent] = nil
        local p = actifs[ent]
        if p and p.affiche then
            if foutArret and foutArret > 0 and Vivant(ent) then Sortir(p, foutArret) else Liberer(ent) end
        end
    end
end)

local function Reprise(ent)
    if ent and ARK_RETOUR_PVS and ARK_RETOUR_PVS.Actif() then return end   -- demande groupee (ark_core/netvar/sh_ark_retour_pvs.lua)
    net.Start(E.NET_REPRISE)
        net.WriteEntity(ent or NULL)
    net.SendToServer()
end

hook.Add("NotifyShouldTransmit", "ArkMatatabi_Reprise", function(ent, oui)
    if not ent:IsPlayer() then return end
    if oui then
        Reprise(ent)
    else

        etats[ent] = nil
        Liberer(ent)
        E.GreffesRecues(ent, {})
    end
end)

hook.Add("InitPostEntity", "ArkMatatabi_Reprise", function() Reprise(nil) end)

local greffes = {}
E._Greffes = greffes

local function RetirerGreffe(c)
    if IsValid(c) then c:SetNoDraw(true) c:Remove() end
end

function E.GreffesRecues(ent, liste)
    local g = greffes[ent] or {}
    local voulu = {}
    for _, mdl in ipairs(liste) do voulu[mdl] = true end
    for mdl, c in pairs(g) do
        if not voulu[mdl] then RetirerGreffe(c) g[mdl] = nil end
    end
    for mdl in pairs(voulu) do
        if not IsValid(g[mdl]) then

            local fichier, os, xyz = string.match(mdl, "^([^@]+)@([^@]+)@(.+)$")
            local c = ClientsideModel(fichier or mdl, RENDERGROUP_OPAQUE)
            if IsValid(c) then
                if fichier then
                    local x, y, z = string.match(xyz, "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)")
                    c.ArkMatatabiAncre = { os = os, liaison = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0) }
                else
                    c:SetParent(ent)
                    c:AddEffects(EF_BONEMERGE)
                end
                c:SetNoDraw(true)
                c.ArkMatatabiGreffe = true
                g[mdl] = c
            end
        end
    end
    greffes[ent] = next(g) and g or nil
end

hook.Add("Think", "ArkMatatabi_Greffes", function()
    for ent, g in pairs(greffes) do
        if not IsValid(ent) then
            for _, c in pairs(g) do RetirerGreffe(c) end
            greffes[ent] = nil
        else
            local corps = E.CorpsVisible(ent)
            local support = IsValid(corps) and corps or ent
            local cache = ent:IsDormant() or not Vivant(ent) or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
            for _, c in pairs(g) do
                if IsValid(c) then
                    local a = c.ArkMatatabiAncre
                    if a then
                        local b = support:LookupBone(a.os)
                        local m = b and support:GetBoneMatrix(b)
                        if m then
                            local yaw = Angle(0, (support == ent and ent:IsPlayer()) and ent:EyeAngles().y or support:GetAngles().y, 0)
                            local lia = Vector(a.liaison)
                            lia:Rotate(yaw)
                            c:SetPos(m:GetTranslation() - lia)
                            c:SetAngles(yaw)
                        end
                    elseif c:GetParent() ~= support then
                        c:SetParent(support)
                        c:AddEffects(EF_BONEMERGE)
                    end
                    if c:GetNoDraw() ~= cache then c:SetNoDraw(cache) end
                end
            end
        end
    end
end)

