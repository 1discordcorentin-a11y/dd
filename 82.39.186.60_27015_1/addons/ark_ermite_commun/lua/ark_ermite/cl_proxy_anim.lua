-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/cl_proxy_anim.lua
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

local E = ARK_ERMITE
local P = E.PREFIXE

local etats = {}
local actifs = {}
E._ProxyEtats, E._ProxyActifs = etats, actifs

local CurTime, IsValid, pcall = CurTime, IsValid, pcall
local sqrt, acos, sin, clamp, max = math.sqrt, math.acos, math.sin, math.Clamp, math.max
local ANG = Angle(0, 0, 0)

local function ModeleAnim(seq)
    local t = E.ANIMS_PROXY[seq]
    return t and t.modele or E.PROXY_MODELE
end

local sondes = {}
local seqIds = {}
local function InfoSeq(seq)
    local i = seqIds[seq]
    if i ~= nil then return i end
    local mdl = ModeleAnim(seq)
    local sonde = sondes[mdl]
    if not IsValid(sonde) then

        sonde = ClientsideModel(mdl, RENDERGROUP_OTHER)
        if not IsValid(sonde) then return false end
        sonde:SetNoDraw(true)
        sondes[mdl] = sonde
    end
    local id = sonde:LookupSequence(seq)
    if not id or id < 0 then return false end
    i = { id = id, duree = sonde:SequenceDuration(id) }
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
end

local function PrendreGreffes(ent, p)
    PrendreGreffe(p, ent.ARKHead)
    PrendreGreffe(p, ent.ArkEveilTete)
    for _, c in ipairs(ent:GetChildren()) do
        if c:IsEffectActive(EF_BONEMERGE) then PrendreGreffe(p, c) end
    end
end

local function RendreGreffes(ent, p)
    for c in pairs(p.greffes) do
        if IsValid(c) and c:GetParent() == p.corps then c:SetParent(IsValid(ent) and ent or nil) end
        p.greffes[c] = nil
    end
end

local function LirePoseReelle(ent, p)
    ent:SetupBones()
    local reel = p.reel
    for i = 0, p.nb - 1 do
        local m = ent:GetBoneMatrix(i)
        if m then reel[i]:Set(m) end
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
        p.nv[i]:Set(ancien[i])
        p.reel[i]:Set(ancien[i])
        for k = 1, 7 do p.src[i * 7 + k] = 0 end
    end
    p.tmp = Matrix()
    p.n = n
    p.map = map
    return map
end

local function ConstruireOs(corps, nb)
    local p = corps.ArkErmProxy
    local ecrivable = p and p.ecrivable
    if p and not ecrivable then ecrivable = {} p.ecrivable = ecrivable end
    if not p or not p.map or not p.affiche then return end

    if corps:GetNoDraw() then return end
    local ent = p.ent
    if not IsValid(ent) or not ent:Alive() or ent:GetNoDraw() then return end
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
        -- un os qu'aucune partie du modele n'utilise n'est pas inscriptible : GMod l'ecrit en avertissement
        -- (« Bone is unwriteable ») a chaque image, pcall ou pas. On ne les ecrit plus (cache par os).
        local ok = ecrivable[i]
        if ok == nil then ok = corps:BoneHasFlag(i, BONE_USED_BY_ANYTHING) ecrivable[i] = ok end
        if ok then corps:SetBoneMatrix(i, m) end
    end
    if fondu and wf >= 1 then p.fondu = nil end
end

local function Proxy(ent, mdlAnim)
    local p = actifs[ent]
    local mdl = ent:GetModel()
    mdlAnim = mdlAnim or E.PROXY_MODELE
    if p and (not IsValid(p.corps) or not IsValid(p.anim) or p.mdl ~= mdl or p.mdlAnim ~= mdlAnim) then
        Liberer(ent, true)
        p = nil
    end
    if p then return p end
    p = { mdl = mdl, mdlAnim = mdlAnim, greffes = {}, affiche = false, ent = ent }
    p.anim = ClientsideModel(mdlAnim, RENDERGROUP_OTHER)
    p.corps = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(p.anim) or not IsValid(p.corps) then
        if IsValid(p.anim) then p.anim:Remove() end
        if IsValid(p.corps) then p.corps:Remove() end
        return
    end
    p.anim:SetNoDraw(true)
    p.corps:SetNoDraw(true)
    p.corps:SetRenderBounds(Vector(-120, -120, -40), Vector(120, 120, 170))
    p.corps.ArkErmProxy = p
    p.corps.GetPlayerColor = function() return IsValid(ent) and ent.GetPlayerColor and ent:GetPlayerColor() or Vector(1, 1, 1) end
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

        corps:SetupBones()
        corps:DrawModel()
        -- Le vrai joueur n'est pas dessine pendant le geste : masque, chapeau, accessoires et lame au dos suivent ce corps.
        if Ark_Toshi and Ark_Toshi.DessinerEquipement then Ark_Toshi.DessinerEquipement(ent, p) end
        if E.DessinerCrapauds and IsValid(ent) then E.DessinerCrapauds(ent, corps) end
    end
    p.corps:AddCallback("BuildBonePositions", ConstruireOs)
    actifs[ent] = p
    return p
end

function E.CorpsVisible(ent)
    local p = actifs[ent]
    if p and p.affiche and IsValid(p.corps) then return p.corps end
end

local function Visible(ent, p)
    local cache = not p.map or not p.affiche or ent:GetNoDraw() or not ent:Alive() or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
    if p.corps:GetNoDraw() ~= cache then p.corps:SetNoDraw(cache) end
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
    end
    p.fondu = { t0 = CurTime(), d = max(st.fin or E.PROXY_FONDU_ENTREE, 0.01) }
    if not p.affiche then
        p.affiche = true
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

hook.Add("Think", "ArkErm_Proxy", function()
    local t = CurTime()
    for ent, st in pairs(etats) do
        if not st.id then
            local info = InfoSeq(st.seq)
            if info then st.id, st.duree = info.id, info.duree end
        end
        if not IsValid(ent) or ent:IsDormant() or not ent:Alive() or (not st.id and CurTime() - st.t0 > 2) then
            etats[ent] = nil
            if IsValid(ent) then Liberer(ent) end
        elseif not st.id then

        else
            local p = actifs[ent]
            if not p or p.st ~= st then
                p = Proxy(ent, ModeleAnim(st.seq))
                if p then Demarrer(ent, p, st) end
            end
            if p then
                if not p.map and Carte(p) then Demarrer(ent, p, st) end
                local c, fini = Cycle(st, t)
                if not st.boucle and not p.sortie then
                    local reste = (1 - c) * st.duree / max(st.vitesse, 0.01)
                    if reste <= (st.fout or E.PROXY_FONDU_SORTIE) then Sortir(p, reste) end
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
            elseif p.sortie and (t - p.sortie.t0 >= p.sortie.d or not ent:Alive() or ent:IsDormant()) then

                if etats[ent] == p.st then etats[ent] = nil end
                Liberer(ent)
            else
                if p.sortie or (p.st and p.st.haut) then LirePoseReelle(ent, p) end
                ANG.y = ent:EyeAngles().y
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
end)

hook.Add("PrePlayerDraw", "ArkErm_Proxy", function(ply)
    local p = actifs[ply]
    if p and p.affiche and p.map then return true end
end)

hook.Add("EntityRemoved", "ArkErm_Proxy", function(ent)
    if actifs[ent] then Liberer(ent, true) end
    etats[ent] = nil
end)

net.Receive(E.NET_ETAT, function()
    local ent = net.ReadEntity()
    local st, foutArret
    if net.ReadBool() then
        st = { seq = net.ReadString(), t0 = net.ReadFloat(), vitesse = net.ReadFloat(), boucle = net.ReadBool(),
               fin = net.ReadFloat(), fout = net.ReadFloat(), haut = net.ReadBool() }
    else
        foutArret = net.ReadFloat()
    end

    if E.RecevoirCrapauds then E.RecevoirCrapauds(IsValid(ent) and ent or nil) end
    if not IsValid(ent) then return end

    local actuel = etats[ent]
    if st then
        if actuel and actuel.seq == st.seq and actuel.t0 == st.t0 then
            -- meme geste, seul le masque change (le lanceur s'est mis en marche) : les jambes
            -- reprennent leur pose reelle en fondu court, le haut du corps garde le geste
            if st.haut and not actuel.haut then
                actuel.haut = true
                local p = actifs[ent]
                if p and p.st == actuel and p.map and p.affiche and not p.sortie then
                    LirePoseReelle(ent, p)
                    Instantane(p.src, p.nv, p.nb)
                    p.fondu = { t0 = CurTime(), d = 0.2 }
                end
            end
            return
        end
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
            if foutArret and foutArret > 0 and ent:Alive() then Sortir(p, foutArret) else Liberer(ent) end
        end
    end
end)

local repriseDes = math.huge
local repriseVue = setmetatable({}, { __mode = "k" })
local function Reprise(ent)
    if not IsValid(ent) then return end
    if ARK_RETOUR_PVS and ARK_RETOUR_PVS.Actif() then return end   -- demande groupee (ark_core/netvar/sh_ark_retour_pvs.lua)
    local t = CurTime()
    if t < repriseDes or (repriseVue[ent] or 0) > t then return end
    repriseVue[ent] = t + 3
    net.Start(E.NET_REPRISE)
        net.WriteEntity(ent)
    net.SendToServer()
end

-- L'etat a l'arrivee est pousse par le serveur (ARK_ClientReady). On ne redemande que pour un joueur
-- qui REVIENT dans le champ, jamais pendant le chargement : NotifyShouldTransmit s'y declenche pour
-- tous les joueurs a la fois.
hook.Add("InitPostEntity", "ArkErm_Reprise", function() repriseDes = CurTime() + 15 end)

hook.Add("NotifyShouldTransmit", "ArkErm_Reprise", function(ent, oui)
    if not ent:IsPlayer() then return end
    if oui then
        Reprise(ent)
    else

        etats[ent] = nil
        Liberer(ent)
        if E.CrapaudsOublier then E.CrapaudsOublier(ent) end
    end
end)


