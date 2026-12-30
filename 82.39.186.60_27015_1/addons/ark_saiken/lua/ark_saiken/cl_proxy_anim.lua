-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/cl_proxy_anim.lua
-- Saiken (Arkaia) : proxy d'animation (client) + reception de l'etat replique.
--
-- Les sequences arkaia_storm_<tech>_* vivent dans le modele d'anims de leur
-- technique (E.ANIMS_PROXY[seq].mdl, 57 os ValveBiped, $bonemerge sur tous les os,
-- meme squelette dans le meme ordre pour toutes les techniques). Pour un
-- joueur qui en joue une : un modele d'anims cache joue la sequence au temps
-- serveur ; une copie du modele du joueur (« corps ») en recopie les os par nom
-- dans BuildBonePositions ; le vrai modele est masque tant que le corps est
-- affiche. Methode et pieges : ark_auto_attaques/sh_ark_aa_anim.lua (valide en
-- jeu le 26/09) et la memoire feedback_gmod_anim_proxy :
--  - pas d'EF_BONEMERGE : les os absents du modele d'anims (vetements, torsion)
--    suivent leur parent avec leur transformation locale de repos ;
--  - table des os faite dans Think apres SetupBones des DEUX modeles, reessayee
--    a chaque image ; le corps n'est affiche (et le joueur masque) qu'une fois
--    la table prete ;
--  - Remove() differe : proxy REUTILISE (cache, jamais recree par anim) ;
--  - greffes (tete Arkaia ARKHead / ArkEveilTete, enfants EF_BONEMERGE)
--    re-parentees sur le corps, rendues au joueur AVANT de cacher le corps ;
--  - SetBoneMatrix sous pcall, rien si le corps est masque (1re personne).
-- Aucune table ni fermeture allouee par image : matrices preallouees par os,
-- fondus en quaternions sur des nombres (Unpack / SetUnpacked).

local E = ARK_SAIKEN
local P = E.PREFIXE

local etats = {}           -- ply -> etat d'anim recu {seq, t0, vitesse, boucle, fin, fout, haut, duree}
local actifs = {}          -- ply -> proxy (affiche, en sortie ou en reserve)
E._ProxyEtats, E._ProxyActifs = etats, actifs   -- lecture seule (banc)
E._ProxyInutilisables = E._ProxyInutilisables or {}   -- modeles dont le moteur refuse > 8 os (proxy coupe proprement)

local CurTime, IsValid, pcall = CurTime, IsValid, pcall
local sqrt, acos, sin, clamp, max = math.sqrt, math.acos, math.sin, math.Clamp, math.max
local ANG = Angle(0, 0, 0)

-- 29/10 (chute ecrasante spectaculaire) : le proxy sert aussi aux PNJ touches (reaction de victime) ; Alive() n'existe que
-- sur les joueurs : un PNJ est vivant tant qu'il existe (a sa mort il est retire, EntityRemoved libere le proxy)
local function Vivant(ent) if ent:IsPlayer() then return ent:Alive() end return true end
local function Lacet(ent) if ent:IsPlayer() then return ent:EyeAngles().y end return ent:GetAngles().y end

-- ── Modele d'anims : sonde (sequences, durees) ──────────────────────────────

local sondes = {}          -- modele -> ClientsideModel cache
local seqIds = {}          -- nom -> {id, duree, mdl} | false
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
        -- pas d'util.IsValidModel : il refuse un modele d'anims sans vrai maillage
        sonde = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(sonde) then return false end
        sonde:SetNoDraw(true)
        sondes[mdl] = sonde
    end
    local id = sonde:LookupSequence(seq)
    if not id or id < 0 then return false end     -- echec non garde (sonde pas encore chargee)
    i = { id = id, duree = sonde:SequenceDuration(id), mdl = mdl }
    seqIds[seq] = i
    return i
end
E.ProxyInfoSeq = InfoSeq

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

-- m <- melange (a -> b, t) ; a et b en quaternion + position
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

-- m <- melange (instantane src[i], m, t)
local function DepuisInstantane(m, src, i, t)
    local o = i * 7
    local w2, x2, y2, z2, qx, qy, qz = QuatPos(m)
    Ecrire(m, src[o + 1], src[o + 2], src[o + 3], src[o + 4], src[o + 5], src[o + 6], src[o + 7], w2, x2, y2, z2, qx, qy, qz, t)
end

-- m <- melange (m, cible, t)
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
E.ProxyCopierApparence = CopierApparence   -- aussi pour les clones (cl_clones.lua)

-- Range le proxy (cache, reutilisable). detruire = supprime les modeles.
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

-- Os du haut du corps (geste haut seulement, ex. d101nj2_start)
local HAUT = { "Spine", "Neck", "Head", "Clavicle", "UpperArm", "Forearm", "Hand", "Finger", "Ulna", "Wrist", "Bicep", "Elbow", "Shoulder", "Trapezius", "Anim_Attachment" }
local function EstHaut(nom)
    for _, h in ipairs(HAUT) do if string.find(nom, h, 1, true) then return true end end
    return false
end

-- Correspondance des os par nom, dans Think, apres SetupBones des deux modeles ;
-- reessayee a chaque image tant qu'elle est vide (infos d'os pas encore chargees).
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
    if n == 0 or not ancien[0] then return end   -- os pas encore calcules : image suivante
    for i = 1, nb - 1 do
        -- (jamais vu) os sans matrice : il suivra son parent sans decalage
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
        -- transformation locale de repos (os non recopies : suivent leur parent)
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
        -- 29/10 (banc entree4, citoyens group01) : os utilises par RIEN (ni maillage, ni hitbox, ni attache) = hors du masque
        -- d'ecriture du moteur -> « SetBoneMatrix: Bone is unwriteable » a chaque image (6 192 erreurs) : jamais ecrits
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

-- Callback d'os du corps (une seule fonction pour tous les proxys)
local function ConstruireOs(corps, nb)
    local p = corps.ArkSaikenProxy
    if not p or not p.map or not p.affiche then return end
    -- corps non dessine (1re personne, entite masquee, joueur mort) : os calcules
    -- hors rendu, le moteur refuse l'ecriture (« Bone is unwriteable »)
    if corps:GetNoDraw() then return end
    -- 29/10 (banc eveil_v4_1, pile PILE_OS : rappel appele par le MOTEUR, aucune pile Lua au-dessus) : a la RE-apparition du
    -- corps proxy (liberation puis nouvelle anim : fin de marche -> garde, fin de combo -> garde), le 1er calcul d'os de
    -- l'image vient du rendu du moteur avec un masque partiel -> 48 « Bone is unwriteable ». Pendant les 3 images qui suivent
    -- l'affichage, on n'ecrit QUE dans la passe complete du RenderOverride (p.passe), qui recalcule le cache juste avant.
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
                    -- geste du haut : pose locale animee posee sur le parent affiche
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
                    m:Set(reel[i])        -- jambes / bassin : pose reelle du joueur
                end
            end
        elseif pi >= 0 then
            m:Set(nv[pi])
            m:Mul(loc[i])
        end
        if fondu and wf < 1 then DepuisInstantane(m, src, i, wf) end
        if sortie and copie then VersMatrice(m, reel[i], ws) end
        if p.ecrit[i] then
            -- refus residuel du moteur (masque de LOD) : l'os est retire de la liste, une seule fois ; trop d'os refuses
            -- -> le modele ne s'y prete pas : le proxy s'arrete (vrai modele du joueur affiche), au lieu de reessayer
            if not pcall(corps.SetBoneMatrix, corps, i, m) then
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
    if E._ProxyInutilisables[mdl] then return end      -- modele qui refuse l'ecriture de ses os : pas de proxy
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
    p.corps:SetNoDraw(true)                 -- visible une fois la table d'os prete
    p.corps:SetRenderBounds(Vector(-320, -320, -40), Vector(320, 320, 560))   -- projections du kit : corps jusqu'a ~5 m de haut
    p.corps.ArkSaikenProxy = p
    p.corps.GetPlayerColor = function() return IsValid(ent) and ent.GetPlayerColor and ent:GetPlayerColor() or Vector(1, 1, 1) end
    p.corps.RenderOverride = function(corps, flags)
        -- position reprise au rendu (Think a une image de retard sur le joueur interpole)
        if IsValid(ent) and IsValid(p.anim) then
            local pos = (p.st and p.st.ancre) or ent:GetPos()         -- q5 : ancre monde optionnelle
            if pos:DistToSqr(corps:GetPos()) > 0.25 then
                p.anim:SetPos(pos)
                corps:SetPos(pos)
                p.anim:InvalidateBoneCache()
                corps:InvalidateBoneCache()
            end
        end
        -- Passe d'os COMPLETE avant le dessin (19/10, « Bone is unwriteable » x3 par image) : le dessin ne calcule
        -- que les os de maillage (BONE_USED_BY_VERTEX_LODn) ; les os d'attache seuls (Anim_Attachment_RH/LH,
        -- forward) y sont non ecrivables. SetupBones() Lua = BONE_USED_BY_ANYTHING : tout est ecrit ici, le
        -- dessin trouve le cache valide et ne rappelle pas les rappels d'os. Attaches du corps justes.
        if p.frameAffiche and FrameNumber() <= p.frameAffiche + 2 then corps:InvalidateBoneCache() end   -- 29/10 (voir ConstruireOs)
        p.passe = true
        corps:SetupBones()
        p.passe = false
        corps:DrawModel()
        -- 01/11 : mode eveil, enveloppe 4 (manteau de Naruto enfant) dessinee APRES le corps (cl_eveil.lua)
        if E.EveilApresCorps then E.EveilApresCorps(ent, corps, flags) end
    end
    p.corps:AddCallback("BuildBonePositions", ConstruireOs)
    actifs[ent] = p
    return p
end

-- Corps affiche a la place du joueur (greffes et clones s'y accrochent)
function E.CorpsVisible(ent)
    local p = actifs[ent]
    if p and p.affiche and IsValid(p.corps) then return p.corps end
end

-- Sequence jouee par le corps affiche (nil : pas d'anim proxy affichee)
function E.ProxySeq(ent)
    local p = actifs[ent]
    if p and p.affiche and p.st and IsValid(p.corps) then return p.st.seq end
end

local function Visible(ent, p)
    local cache = not p.map or not p.affiche or ent:GetNoDraw() or not Vivant(ent) or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
    if p.corps:GetNoDraw() ~= cache then p.corps:SetNoDraw(cache) end
end

-- Debut d'affichage (ou enchainement d'une autre sequence) : fondu d'entree
-- depuis la pose affichee (corps deja visible) ou la pose reelle du joueur.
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
    end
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

local function Cycle(st, t)
    local c = (t - st.t0) * st.vitesse / max(st.duree, 0.01)
    if st.boucle then return c % 1, false end
    return clamp(c, 0, 1), c >= 1
end

-- ── Boucle par image ────────────────────────────────────────────────────────

hook.Add("Think", "ArkSaiken_Proxy", function()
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
                local c, fini
                -- 26/11 (Saiken, « que ce soie fluide ») : boucle dont la cadence suit la vitesse reelle, image par image (phase integree)
                local vref = E.PROXY_CADENCE_VITESSE and E.PROXY_CADENCE_VITESSE[st.seq]
                if vref and st.boucle then
                    local v = ent:GetVelocity()
                    local vit = clamp(sqrt(v.x * v.x + v.y * v.y) / vref, 0.45, 1.25)
                    if not st.ph then st.ph = (Cycle(st, t)) end
                    st.ph = (st.ph + FrameTime() * vit / max(st.duree, 0.01)) % 1
                    c, fini = st.ph, false
                else
                    c, fini = Cycle(st, t)
                end
                if not st.boucle and not p.sortie then
                    local tenir = E.PROXY_TENIR_FIN and E.PROXY_TENIR_FIN[st.seq]
                    if tenir then
                        -- 26/10 : pose finale tenue (cycle 1) puis fondu de « tenir » s vers la pose reelle, APRES la fin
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
                -- fin du fondu = fin de l'anim (ne relance pas de proxy)
                if etats[ent] == p.st then etats[ent] = nil end
                Liberer(ent)
            else
                if p.sortie or (p.st and p.st.haut) then LirePoseReelle(ent, p) end
                local cible = (p.st and p.st.lacet) or Lacet(ent)
                local lisse = p.st and E.PROXY_LACET_LISSE and E.PROXY_LACET_LISSE[p.st.seq]
                if lisse then
                    -- 26/11 (Saiken) : en course le corps suit la direction reelle du deplacement ; rotation lissee (plus d'a-coups)
                    if E.PROXY_CADENCE_VITESSE and E.PROXY_CADENCE_VITESSE[p.st.seq] then
                        local v = ent:GetVelocity()
                        if v.x * v.x + v.y * v.y > 900 then cible = math.deg(math.atan2(v.y, v.x)) end
                    end
                    p.ya = p.ya and (p.ya + math.AngleDifference(cible, p.ya) * (1 - math.exp(-13 * FrameTime()))) or cible
                    ANG.y = p.ya
                else
                    p.ya = nil
                    ANG.y = cible
                end
                local pos = (p.st and p.st.ancre) or ent:GetPos()     -- q5 : ancre monde optionnelle
                -- 29/10 : ARC vertical optionnel du corps proxy (st.arc = { hauteur u, duree s }) : victime PNJ projetee (le
                -- PNJ glisse au sol, le corps affiche decrit la parabole) ; nouvelle table, l'ancre n'est jamais modifiee
                local arc = p.st and p.st.arc
                if arc then
                    local x = (t - p.st.t0) / max(arc[2], 0.01)
                    if x > 0 and x < 1 then pos = pos + Vector(0, 0, 4 * arc[1] * x * (1 - x)) end
                end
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
end)

-- Le vrai modele masque tant que le corps est affiche : RenderOverride vide pose sur le joueur (aucun hook qui
-- renvoie une valeur : un retour dans PrePlayerDraw couperait les hooks des autres addons), rendu a la liberation.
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
-- 01/11 (banc eveil_env7_2) : vrai modele encore masque (RenderOverride vide) -> rien de lui dans le tampon de profondeur
function E.JoueurMasque(ent)
    return IsValid(ent) and ent.RenderOverride == NeRienDessiner
end
-- 01/11 (diagnostic de banc env7, lecture seule) : etat du proxy de ent -> affiche, NoDraw du corps proxy, corps proxy
function E.ProxyDiag(ent)
    local p = actifs[ent]
    if not p then return nil end
    return p.affiche and true or false, IsValid(p.corps) and p.corps:GetNoDraw() or nil, p.corps
end
hook.Add("Think", "ArkSaiken_ProxyMasque", function()
    for ent, p in pairs(actifs) do
        if IsValid(ent) then Masquer(ent, p, p.affiche and p.map and true or false) end
    end
end)
E.ProxyMasquer = Masquer

hook.Add("EntityRemoved", "ArkSaiken_Proxy", function(ent)
    if actifs[ent] then Liberer(ent, true) end
    etats[ent] = nil
end)

-- ── Reception de l'etat replique ────────────────────────────────────────────

net.Receive(E.NET_ETAT, function()
    local ent = net.ReadEntity()
    local st, foutArret
    if net.ReadBool() then
        st = { seq = net.ReadString(), t0 = net.ReadFloat(), vitesse = net.ReadFloat(), boucle = net.ReadBool(),
               fin = net.ReadFloat(), fout = net.ReadFloat(), haut = net.ReadBool() }
        local l = net.ReadFloat()
        if l > -9999 then st.lacet = l end
        if net.ReadBool() then st.ancre = net.ReadVector() end      -- q5 : ancre monde optionnelle (sv_moteur EcrireEtat)
        if net.ReadBool() then st.arc = { net.ReadFloat(), net.ReadFloat() } end   -- 29/10 : arc vertical optionnel
    else
        foutArret = net.ReadFloat()
    end
    -- greffes (toujours lire le message en entier)
    local ng = net.ReadUInt(3)
    local gl = {}
    for k = 1, ng do gl[k] = net.ReadString() end
    if IsValid(ent) then E.GreffesRecues(ent, gl) end
    if not IsValid(ent) then return end
    -- 06/12 : ark_nv2_anims_proxy 0 (defaut) : aucun corps proxy, l'etat recu ne fait que l'arreter
    local MN = ARK_MUDRAS_NV2
    if st and MN and MN.ProxyActifs and not MN.ProxyActifs() then st, foutArret = nil, 0.1 end

    local actuel = etats[ent]
    if st then
        if actuel and actuel.seq == st.seq and actuel.t0 == st.t0 then return end   -- reprise : deja en cours
        local info = InfoSeq(st.seq)
        local tab = E.ANIMS_PROXY[st.seq]
        if not info and not tab then return end
        st.id = info and info.id                       -- sinon resolu dans Think
        st.duree = info and info.duree or tab.duree
        -- arrivant : one-shot deja fini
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

-- Reprise : etat d'un joueur qui (re)devient visible, et de tous a l'arrivee.
local function Reprise(ent)
    if ent and ARK_RETOUR_PVS and ARK_RETOUR_PVS.Actif() then return end   -- demande groupee (ark_core/netvar/sh_ark_retour_pvs.lua)
    net.Start(E.NET_REPRISE)
        net.WriteEntity(ent or NULL)
    net.SendToServer()
end

hook.Add("NotifyShouldTransmit", "ArkSaiken_Reprise", function(ent, oui)
    if not ent:IsPlayer() then return end
    if oui then
        Reprise(ent)
    else
        -- sorti du PVS : on libere, l'etat sera redemande a son retour
        etats[ent] = nil
        Liberer(ent)
        E.GreffesRecues(ent, {})
    end
end)

hook.Add("InitPostEntity", "ArkSaiken_Reprise", function() Reprise(nil) end)

-- ── Greffes : modeles EF_BONEMERGE sur le joueur ou sur son corps proxy ──────
local greffes = {}         -- ent -> { mdl -> ClientsideModel }
E._Greffes = greffes       -- lecture seule (banc)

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
            -- "modele.mdl@<os>@x,y,z" : greffe POSEE (pas de bonemerge) : origine du modele placee pour que
            -- son os <os> (position de liaison x,y,z dans le MDL) tombe sur l'os homonyme du corps affiche,
            -- droite (lacet du corps seulement). Sinon : EF_BONEMERGE classique.
            local fichier, os, xyz = string.match(mdl, "^([^@]+)@([^@]+)@(.+)$")
            local c = ClientsideModel(fichier or mdl, RENDERGROUP_OPAQUE)
            if IsValid(c) then
                if fichier then
                    local x, y, z = string.match(xyz, "([%-%d%.]+),([%-%d%.]+),([%-%d%.]+)")
                    c.ArkSaikenAncre = { os = os, liaison = Vector(tonumber(x) or 0, tonumber(y) or 0, tonumber(z) or 0) }
                else
                    c:SetParent(ent)
                    c:AddEffects(EF_BONEMERGE)
                end
                c:SetNoDraw(true)
                c.ArkSaikenGreffe = true
                g[mdl] = c
            end
        end
    end
    greffes[ent] = next(g) and g or nil
end

hook.Add("Think", "ArkSaiken_Greffes", function()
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
                    local a = c.ArkSaikenAncre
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

