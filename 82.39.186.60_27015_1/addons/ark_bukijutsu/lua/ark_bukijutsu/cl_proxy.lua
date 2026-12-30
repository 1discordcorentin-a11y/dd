-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/ark_bukijutsu/cl_proxy.lua
-- ark_bukijutsu/cl_proxy.lua (30/11/2026) : proxy d'animation du Bukijutsu (client). COPIE du proxy des mudras
-- (cl_proxy.lua, NON modifie ; lui-meme copie du proxy du Saiken) sous ARK_BUKIJUTSU,
-- copie faite le 30/11 par l agent Bukijutsu. Seuls changent : l espace de noms, la reception de l etat (message
-- ArkBukijutsu_Anim : anim Storm jouee UNE fois, mode AUTO = « sans entrave » : en mouvement, bassin et jambes suivent le joueur,
-- le haut du corps garde le geste) et « jamais 2 corps » etendu au proxy des mudras.
-- Ancien en-tete :
-- ark_mudras/cl_proxy.lua (26/11/2026) : proxy d'animation des MUDRAS (client) + reception de l'etat replique.
--
-- COPIE du proxy du kit Saiken (cl_proxy_anim.lua, NON modifie) sous ARK_MUDRAS :
-- les poses des signes vivent dans un modele d'anims SEPARE (ARK_MUDRAS.MODELE, sequences ark_nt_mudra_<signe>). Pour un joueur qui
-- fait des signes : un modele d'anims cache joue la sequence ; une copie du modele du joueur (« corps ») en recopie les os par nom
-- dans BuildBonePositions ; le vrai modele est masque tant que le corps est affiche. Pieges repris tels quels (pas d'EF_BONEMERGE,
-- table des os faite dans Think apres SetupBones des deux modeles, proxy reutilise, tete Arkaia re-parentee, SetBoneMatrix sous pcall,
-- os inutilises jamais ecrits, passe d'os complete avant le dessin).
-- Retire de la copie : greffes repliquees, cadence / lacet lisses, ancre, arc (propres au Saiken).
-- Ajoute :
--   - POSE fixe (st.pose = cycle 0..1) : signe tenu (reference : boucle demarree a 3 s, vitesse 0,00001) ;
--   - mode AUTO (st.mode 2) : corps entier a l'arret ; en mouvement / en l'air, bassin et jambes passent en douceur a la pose reelle du
--     joueur et le haut du corps garde le signe (« ne bloque pas le deplacement ») ;
--   - cohabitation : si le proxy du Saiken affiche deja un corps pour ce joueur, le corps des mudras n'est pas affiche (jamais 2 corps) ;
--     le masque du vrai modele redessine le joueur des qu'il n'a plus de corps de mudras (meme si un autre proxy l'a empile).

local M = ARK_BUKIJUTSU

local etats = {}           -- ply -> etat recu {seq, t0, pose, fin, fout, mode}
local actifs = {}          -- ply -> proxy (affiche, en sortie ou en reserve)
M._ProxyEtats, M._ProxyActifs = etats, actifs   -- lecture seule (banc)
M.ANIMS = M.ANIMS or {}
M._ProxyInutilisables = M._ProxyInutilisables or {}

local CurTime, IsValid, pcall = CurTime, IsValid, pcall
local sqrt, acos, sin, clamp, max, exp = math.sqrt, math.acos, math.sin, math.Clamp, math.max, math.exp
local ANG = Angle(0, 0, 0)
local FONDU_ENTREE, FONDU_SORTIE = 0.1, 0.2

local function Vivant(ent) if ent:IsPlayer() then return ent:Alive() end return true end
local function Lacet(ent) if ent:IsPlayer() then return ent:EyeAngles().y end return ent:GetAngles().y end

-- un autre proxy (kit Saiken) affiche deja un corps a la place de ce joueur
local function AutreCorps(ent)
    local Mu = ARK_MUDRAS
    if Mu and Mu.CorpsVisible then
        local ok, c = pcall(Mu.CorpsVisible, ent)
        if ok and IsValid(c) then return true end
    end
    local S = ARK_SAIKEN
    if S and S.CorpsVisible then
        local ok, c = pcall(S.CorpsVisible, ent)
        if ok and IsValid(c) then return true end
    end
    return false
end

-- ── Modele d'anims : sonde (sequences, durees) ──────────────────────────────

local sondes = {}
local seqIds = {}
local function ModeleSeq(seq)
    local t = M.ANIMS[seq]
    return t and t.mdl
end
local function InfoSeq(seq)
    local i = seqIds[seq]
    if i ~= nil then return i end
    local mdl = ModeleSeq(seq)
    if not mdl then return false end
    local sonde = sondes[mdl]
    if not IsValid(sonde) then
        sonde = ClientsideModel(mdl, RENDERGROUP_OTHER)          -- pas d'util.IsValidModel (refuse un modele d'anims)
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
M.ProxyInfoSeq = InfoSeq

-- ── Fondus : quaternions sur nombres ────────────────────────────────────────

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

-- 08/12 (rang S V4, relecteur : doigts etires pendant les fondus) : fondu en repere LOCAL (bras, mains, doigts) quand le rang S le
-- demande (M._FonduLocal[ent] > CurTime(), pose par sorts/s.lua) : en repere monde, chaque os etait tire vers la pose reelle PAR-DESSUS
-- son parent deja tire (effet cumule le long de la chaine : doigts etires). Les autres rangs ne changent pas.
local function MatSrc(src, i, out)
    local o = i * 7
    Ecrire(out, src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7],
        src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7], 0)
end
local function MelangeLocal(out, A, B, t)
    local w1, x1, y1, z1, px, py, pz = QuatPos(A)
    local w2, x2, y2, z2, qx, qy, qz = QuatPos(B)
    Ecrire(out, w1, x1, y1, z1, px, py, pz, w2, x2, y2, z2, qx, qy, qz, t)
end

local function Instantane(src, mats, nb)
    for i = 0, nb - 1 do
        local o = i * 7
        src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7] = QuatPos(mats[i])
    end
end

local function Adoucir(w) return w * w * (3 - 2 * w) end

-- 02/12 (Toshi : « le perso part en couille pendant les tech ») : mode 3 = mode 1 (haut du corps, bassin et jambes du joueur) + os du
-- dos (Spine*) ramenes a DOS_REEL vers la pose reelle : le geste des bras reste, le buste ne se couche plus (flexions du clip divisees
-- par ~2,5). Les modes 0, 1 et 2 ne changent pas.
local DOS_REEL = 0.6

-- ── Greffes (tete Arkaia, cheveux, vetements EF_BONEMERGE) ──────────────────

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
        if c:IsEffectActive(EF_BONEMERGE) and not c.ArkSaikenGreffe then PrendreGreffe(p, c) end
    end
end

local function RendreGreffes(ent, p)
    for c in pairs(p.greffes) do
        if IsValid(c) and c:GetParent() == p.corps then c:SetParent(IsValid(ent) and ent or nil) end
        p.greffes[c] = nil
    end
end

-- ── Pose du joueur reel (masque) ────────────────────────────────────────────

local function LirePoseReelle(ent, p)
    ent:SetupBones()
    local reel = p.reel
    for i = 0, p.nb - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then reel[i]:Set(m) end
    end
end

-- ── Proxy ───────────────────────────────────────────────────────────────────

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

local function Liberer(ent, detruire)
    local p = actifs[ent]
    if not p then return end
    RendreGreffes(ent, p)
    if IsValid(ent) and M.ProxyMasquer then M.ProxyMasquer(ent, p, false) end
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
M.ProxyLiberer = Liberer

-- Os du haut du corps (le signe reste sur ces os en mode auto / haut)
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
    p.parent, p.haut_os, p.loc, p.dos_os = {}, {}, {}, {}
    p.am, p.nv, p.reel = {}, {}, {}
    p.src = {}
    p.ecrit, p.refus = {}, 0
    for i = 0, nb - 1 do
        local par = corps:GetBoneParent(i)
        p.parent[i] = par
        p.haut_os[i] = EstHaut(corps:GetBoneName(i) or "")
        p.dos_os[i] = string.find(corps:GetBoneName(i) or "", "Spine", 1, true) ~= nil   -- 02/12 : mode 3 (dos redresse)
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
    p.n = n
    p.map = map
    return map
end

-- Callback d'os du corps
local function ConstruireOs(corps, nb)
    local p = corps.ArkBukijutsuProxy
    if not p or not p.map or not p.affiche then return end
    if corps:GetNoDraw() then return end
    if not p.passe and p.frameAffiche and FrameNumber() <= p.frameAffiche + 2 then return end
    local ent = p.ent
    if not IsValid(ent) or not Vivant(ent) or ent:GetNoDraw() then return end
    local anim = p.anim
    if not IsValid(anim) then return end
    anim:SetupBones()
    local t = CurTime()
    local fondu, sortie = p.fondu, p.sortie
    local wf = fondu and Adoucir(clamp((t - fondu.t0) / fondu.d, 0, 1))
    local ws = sortie and Adoucir(clamp((t - sortie.t0) / sortie.d, 0, 1))
    local map, par, am, nv, loc, reel, src, tmp = p.map, p.parent, p.am, p.nv, p.loc, p.reel, p.src, p.tmp
    local mode = p.st and p.st.mode or 0
    local wj = (mode == 2) and Adoucir(clamp(p.wj or 0, 0, 1)) or 0     -- part de la pose reelle sur bassin / jambes
    local entier = mode == 0 or (mode == 2 and wj <= 0.001)
    local hautOs = p.haut_os
    local fl = M._FonduLocal and M._FonduLocal[ent] and M._FonduLocal[ent] > t   -- 08/12 : fondus en repere local (rang S)
    if nb > p.nb then nb = p.nb end
    for i = 0, nb - 1 do
        local m = nv[i]
        local ia, pi = map[i], par[i]
        local copie = false
        local dejaFondu = false
        if ia >= 0 then
            local a = anim:GetBoneMatrix(ia)
            if a then
                am[i]:Set(a)
                if entier then
                    m:Set(a)
                    copie = true
                elseif hautOs[i] then
                    -- signe : pose locale animee posee sur le parent affiche
                    if pi >= 0 and map[pi] >= 0 then
                        tmp:Set(am[pi])
                        tmp:InvertTR()
                        tmp:Mul(a)
                        if fl and not (p.dos_os and p.dos_os[i]) and ((fondu and wf < 1) or sortie) then
                            local L = p.lfA or Matrix() p.lfA = L
                            L:Set(tmp)
                            if fondu and wf < 1 then                 -- depuis l'instantane (local) vers l'anim (local)
                                local S0, S1 = p.lfS0 or Matrix(), p.lfS1 or Matrix()
                                p.lfS0, p.lfS1 = S0, S1
                                MatSrc(src, pi, S0) S0:InvertTR()
                                MatSrc(src, i, S1) S0:Mul(S1)
                                MelangeLocal(L, S0, L, wf)
                            end
                            if sortie then                           -- depuis l'anim (local) vers la pose reelle (local)
                                local R0 = p.lfR or Matrix() p.lfR = R0
                                R0:Set(reel[pi]) R0:InvertTR() R0:Mul(reel[i])
                                MelangeLocal(L, L, R0, ws)
                            end
                            m:Set(nv[pi])
                            m:Mul(L)
                            dejaFondu = true
                        else
                            m:Set(nv[pi])
                            m:Mul(tmp)
                        end
                    else
                        m:Set(a)
                    end
                    if mode == 3 and p.dos_os[i] then VersMatrice(m, reel[i], DOS_REEL) end   -- mode 3 : dos ramene vers la pose reelle
                    copie = true
                elseif mode == 2 then
                    m:Set(a)                                               -- bassin / jambes : vers la pose reelle selon le mouvement
                    VersMatrice(m, reel[i], wj)
                    copie = true
                else
                    m:Set(reel[i])
                end
            end
        elseif pi >= 0 then
            m:Set(nv[pi])
            m:Mul(loc[i])
        end
        if fondu and wf < 1 and not dejaFondu then DepuisInstantane(m, src, i, wf) end
        if sortie and copie and not dejaFondu then VersMatrice(m, reel[i], ws) end
        if p.ecrit[i] then
            if not pcall(corps.SetBoneMatrix, corps, i, m) then
                p.ecrit[i] = false
                p.refus = p.refus + 1
                if p.refus > 8 and not M._ProxyInutilisables[p.mdl] then
                    M._ProxyInutilisables[p.mdl] = true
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
    if M._ProxyInutilisables[mdl] then return end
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
    p.corps:SetRenderBounds(Vector(-80, -80, -20), Vector(80, 80, 120))
    p.corps.ArkBukijutsuProxy = p
    p.corps.GetPlayerColor = function() return IsValid(ent) and ent.GetPlayerColor and ent:GetPlayerColor() or Vector(1, 1, 1) end
    p.corps.RenderOverride = function(corps, flags)
        if IsValid(ent) and IsValid(p.anim) then
            local pos = ent:GetPos()
            if pos:DistToSqr(corps:GetPos()) > 0.25 then
                p.anim:SetPos(pos)
                corps:SetPos(pos)
                p.anim:InvalidateBoneCache()
                corps:InvalidateBoneCache()
            end
        end
        if p.frameAffiche and FrameNumber() <= p.frameAffiche + 2 then corps:InvalidateBoneCache() end
        p.passe = true
        corps:SetupBones()
        p.passe = false
        corps:DrawModel()
    end
    p.corps:AddCallback("BuildBonePositions", ConstruireOs)
    actifs[ent] = p
    return p
end

function M.CorpsVisible(ent)
    local p = actifs[ent]
    if p and p.affiche and IsValid(p.corps) then return p.corps end
end

function M.ProxySeq(ent)
    local p = actifs[ent]
    if p and p.affiche and p.st and IsValid(p.corps) then return p.st.seq end
end

local function Visible(ent, p)
    local cache = not p.map or not p.affiche or ent:GetNoDraw() or not Vivant(ent) or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
    if p.corps:GetNoDraw() ~= cache then p.corps:SetNoDraw(cache) end
end

-- part cible de la pose reelle sur bassin / jambes (mode auto) : en mouvement ou en l'air
local function CibleJambes(ent)
    local v = ent:GetVelocity()
    if v.x * v.x + v.y * v.y > 625 then return 1 end                     -- > 25 u/s
    if ent.IsOnGround and not ent:IsOnGround() then return 1 end
    return 0
end

local function Demarrer(ent, p, st)
    local depuisCorps = p.affiche and p.map
    p.st = st
    p.sortie = nil
    if not p.map then return end
    if depuisCorps then
        Instantane(p.src, p.nv, p.nb)
    else
        LirePoseReelle(ent, p)
        Instantane(p.src, p.reel, p.nb)
        p.wj = CibleJambes(ent)
    end
    p.fondu = { t0 = CurTime(), d = max(st.fin or FONDU_ENTREE, 0.01) }
    if not p.affiche then
        p.affiche = true
        p.frameAffiche = FrameNumber()
        if ARK_ReappliquerPeau then ARK_ReappliquerPeau(ent) end     -- 22/12 : teinte de peau (Hoshigaki...) posée avant la copie
        CopierApparence(ent, p.corps)
        local arme = ent.GetActiveWeapon and ent:GetActiveWeapon()
        if IsValid(arme) then p.arme = arme arme:SetNoDraw(true) end
        PrendreGreffes(ent, p)
        p.tGreffes = CurTime() + 0.2
    end
end

local function Sortir(p, d)
    if p.sortie or not p.affiche then return end
    p.sortie = { t0 = CurTime(), d = max(d or FONDU_SORTIE, 0.05) }
end
M.ProxySortir = Sortir

local function Cycle(st, t)
    if st.pose and st.pose >= 0 then return st.pose, false end            -- signe tenu
    local d = max(st.duree or 1, 0.01)
    if st.une then                                                         -- 26/11 anim de lancer : une fois, gel, coupe, derniere image tenue
        local v = st.v or 1
        local x = (st.de or 0) + max(t - st.t0, 0) * v
        if (st.gd or 0) > 0 and x > (st.ga or 0) then x = max(st.ga, x - st.gd * v) end
        local xf = (st.xf and st.xf > 0) and st.xf or d
        if x > xf then x = xf end
        return clamp(x / d, 0, 0.999), false
    end
    local c = (t - st.t0) / d
    return c % 1, false
end

-- ── Boucle par image ────────────────────────────────────────────────────────

local function PenserProxy()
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
            -- modele d'anims pas encore pret : image suivante
        elseif AutreCorps(ent) then
            -- le proxy du Saiken montre deja un corps : pas de 2e corps (l'etat est garde, repris s'il s'arrete)
            local p = actifs[ent]
            if p and p.affiche then Liberer(ent) end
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
                local c = Cycle(st, t)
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
                local mode = p.st and p.st.mode or 0
                if p.sortie or mode ~= 0 then LirePoseReelle(ent, p) end
                if mode == 2 then
                    local cible = CibleJambes(ent)
                    p.wj = (p.wj or cible) + (cible - (p.wj or cible)) * (1 - exp(-12 * FrameTime()))
                end
                ANG.y = Lacet(ent)
                local pos = ent:GetPos()
                p.anim:SetPos(pos)
                p.anim:SetAngles(ANG)
                p.corps:SetPos(pos)
                p.corps:SetAngles(ANG)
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
end

-- Vrai modele masque tant que le corps est affiche (RenderOverride, jamais de hook qui renvoie une valeur). Si un autre proxy a
-- empile son propre masque par-dessus puis rend le notre plus tard, celui-ci redessine le joueur des qu'il n'a plus de corps.
local function NeRienDessiner(self, flags)
    local p = actifs[self]
    if p and p.affiche and p.map then return end
    self:DrawModel(flags)
end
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
function M.JoueurMasque(ent)
    return IsValid(ent) and ent.RenderOverride == NeRienDessiner
end
local function PenserMasque()
    for ent, p in pairs(actifs) do
        if IsValid(ent) then Masquer(ent, p, p.affiche and p.map and true or false) end
    end
end
M.ProxyMasquer = Masquer

hook.Add("EntityRemoved", "ArkBukijutsu_Proxy", function(ent)
    if actifs[ent] then Liberer(ent, true) end
    etats[ent] = nil
end)

-- ── Reception de l'etat (ArkBukijutsu_Anim) ────────────────────────────────
-- ent, seq, t0, xf (s : coupe, derniere image tenue), fin (fondu d'entree), fout (fondu de sortie), ga / gd (pose tenue) ; seq "" = arret
local Reveiller
net.Receive("ArkBukijutsu_Anim", function()
    local ent = net.ReadEntity()
    local seq, t0, xf, fin, fout = net.ReadString(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
    local ga, gd = net.ReadFloat(), net.ReadFloat()                    -- V2 : pose tenue gd s a l'instant ga de l'anim
    local mode = net.ReadUInt(2)                                       -- 0 corps entier, 1 haut du corps, 2 AUTO (defaut), 3 haut du corps dos redresse
    if not IsValid(ent) then return end
    if M.ProxyCoupe and M.ProxyCoupe() then seq = "" end               -- 12/12 : proxy coupe = l'etat recu ne fait que l'arreter
    if seq == "" then
        etats[ent] = nil
        local p = actifs[ent]
        if p and p.affiche then if fout > 0 and Vivant(ent) then Sortir(p, fout) else Liberer(ent) end end
        Reveiller()
        return
    end
    local info = InfoSeq(seq)
    local tab = M.ANIMS[seq]
    if not info and not tab then return end
    etats[ent] = { seq = seq, t0 = t0, fin = fin, fout = fout, mode = mode, une = true, v = 1, de = 0, ga = ga, gd = gd, xf = xf,
                   id = info and info.id, duree = info and info.duree or tab.duree }
    Reveiller()
end)

-- fin automatique : a t0 + xf + gd, fondu de sortie vers la pose reelle (le serveur n'a rien a renvoyer)
local function PenserFin()
    local t = CurTime()
    for ent, st in pairs(etats) do
        if st.xf and t >= st.t0 + st.xf + (st.gd or 0) then
            local p = actifs[ent]
            etats[ent] = nil
            if p and p.affiche and IsValid(ent) and Vivant(ent) then Sortir(p, st.fout or 0.2) elseif IsValid(ent) then Liberer(ent) end
        end
    end
end
-- 10/12 : aucun Think quand personne ne joue d'anim du kit (avant : 3 hooks permanents)
local calme = 0
local function Veille()
    PenserProxy()
    PenserMasque()
    PenserFin()
    if next(etats) == nil then
        for _, p in pairs(actifs) do if p.affiche then calme = 0 return end end
        calme = calme + 1
        if calme > 5 then
            hook.Remove("Think", "ArkBukijutsu_Proxy")
            timer.Create("ArkBukijutsu_ProxyMenage", 60, 1, function()        -- une minute sans anim du kit : les corps de rechange sont rendus
                for ent in pairs(actifs) do Liberer(ent, true) end
            end)
        end
    else calme = 0 end
end
Reveiller = function()
    calme = 0
    timer.Remove("ArkBukijutsu_ProxyMenage")
    hook.Add("Think", "ArkBukijutsu_Proxy", Veille)
end

