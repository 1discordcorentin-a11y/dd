-- oink.industries
-- lua source: addons/ark_minato/lua/ark_aa/sh_ark_aa_anim.lua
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

ARK_AA = ARK_AA or {}
local C = ARK_AA.Config

-- 09/12/2026 (FPS) : UpdateAnimation ArkAA_Anim, PostPlayerDraw ArkAA_Lames et PrePlayerDraw ArkAA_Proxy tournent pour
-- chaque joueur a chaque image. Pour un joueur (meta Player), champs et methodes y sont lus comme le fait le __index de
-- player.lua (meta Player, puis Entity, puis la table de l'entite), sans l'appel de ce __index ; l'arme (meta Weapon)
-- comme le fait celui de weapon.lua (Weapon, puis Entity). Meme resultat. Coupe-circuit : ark_aa_lecture_joueur 0.
local LRA = {on = true, E = FindMetaTable("Entity"), P = FindMetaTable("Player"), W = FindMetaTable("Weapon")}
do
    local cv = GetConVar("ark_aa_lecture_joueur") or CreateConVar("ark_aa_lecture_joueur", "1", FCVAR_REPLICATED,
        "1 = crochets ArkAA par joueur sans le __index de player.lua, meme resultat (0 = lectures d'avant)")
    LRA.on = cv:GetBool()
    timer.Create("ArkAA_LectureJoueur", 1, 0, function() LRA.on = cv:GetBool() end)
end

if SERVER then util.AddNetworkString("ark_aa_anim") end

local function DureeSeq(ent, seq)
    local id = ent:LookupSequence(seq) or -1
    local pcf = ARK_AA.DureePcf and ARK_AA.DureePcf[seq]
    if pcf then return pcf, (id and id >= 0) and id or nil end
    if id and id >= 0 then return ent:SequenceDuration(id), id end
    local d = ARK_AA.DureeSeq and ARK_AA.DureeSeq[seq]
    return d or 1, nil
end
ARK_AA.DureeSeq_ = DureeSeq

local function SeqNatif(ent, st)
    local mdl = ent:GetModel()
    if st.natMdl ~= mdl then
        st.natMdl = mdl
        st.natId = ent:LookupSequence(st.seq) or -1
    end
    return st.natId
end
ARK_AA.SeqNatif = SeqNatif

local function Cycle(st, maintenant)

    local g = st.gel
    if g then maintenant = maintenant - math.Clamp(maintenant - g.t0, 0, g.d) end
    local ecoule = (maintenant - st.t0) * st.rate + (st.off or 0)
    local c = ecoule / math.max(st.duree, 0.01)
    if st.boucle then return c % 1, false end
    return math.Clamp(c, 0, 1), c >= 1
end
ARK_AA.CycleAnim = Cycle

function ARK_AA.Geler(ent, t0, d)
    local st = IsValid(ent) and ent.ArkAA_Anim
    if st then st.gel = {t0 = t0, d = d} end
end

function ARK_AA.JouerAnim(ent, seq, rate, off, boucle, fin, fout)
    if not IsValid(ent) or not seq then return end

    if (ent:IsPlayer() and not ent:Alive()) or (ent:IsNPC() and ent:Health() <= 0) then return end
    local duree, idn = DureeSeq(ent, seq)
    local st = {seq = seq, rate = rate or 1, off = off or 0, boucle = boucle or false, t0 = CurTime(), duree = duree,
                fin = fin or C.FONDU_ENTREE, fout = fout or C.FONDU_SORTIE, natMdl = ent:GetModel(), natId = idn or -1}
    ent.ArkAA_Anim = st
    if SERVER then
        net.Start("ark_aa_anim")
        net.WriteEntity(ent)
        net.WriteString(seq)
        net.WriteFloat(st.rate)
        net.WriteFloat(st.off)
        net.WriteBool(st.boucle)
        net.WriteFloat(st.t0)
        net.WriteFloat(st.fin)
        net.WriteFloat(st.fout)
        local rf = RecipientFilter()
        rf:AddPVS(ent:GetPos())
        if ent:IsPlayer() and not ent:IsBot() then rf:AddPlayer(ent) end
        net.Send(rf)
    end
    return st
end

local function Reste(st, c)
    return (1 - c) * st.duree / math.max(st.rate, 0.01)
end

function ARK_AA.StopAnim(ent)
    if not IsValid(ent) or not ent.ArkAA_Anim then return end
    ent.ArkAA_Anim = nil
    if SERVER then
        net.Start("ark_aa_anim")
        net.WriteEntity(ent)
        net.WriteString("")
        local rf = RecipientFilter()
        rf:AddPVS(ent:GetPos())
        if ent:IsPlayer() and not ent:IsBot() then rf:AddPlayer(ent) end
        net.Send(rf)
    end
end

local function EtatNatif(ply)
    local st = ply.ArkAA_Anim
    if not st then return end
    local id = SeqNatif(ply, st)
    if id < 0 then return end
    local c, fini = Cycle(st, CurTime())

    if not fini and not st.boucle and Reste(st, c) <= ((st.fout or C.FONDU_SORTIE) + C.FONDU_NATIF) / 2 then fini = true end
    if fini then
        ply.ArkAA_Anim = nil
        return
    end
    return id, c
end

local gardes = {}
local function Garde(ply)
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "weapon_ark_aa" then return end
    if not ply:OnGround() or ply:Crouching() or ply:GetVelocity():Length2DSqr() > 900 then return end
    local style = ply:GetNW2String("ArkAA_Style", C.STYLE_DEFAUT)
    local cle = ply:GetModel() .. "|" .. style
    local g = gardes[cle]
    if not g or (not g.id and CurTime() > g.t + 5) then
        g = {id = false, t = CurTime()}
        for _, seq in ipairs(C.GARDES[style] or C.GARDES._defaut) do
            local id = ply:LookupSequence(seq)
            if id and id >= 0 then g.id = id break end
        end
        gardes[cle] = g
    end
    return g.id or nil
end

-- 19/12/2026 : meme lecture que UpdateAnimation et PostPlayerDraw (09/12) ; ce crochet, appele pour chaque joueur a chaque
-- image chez chaque client et a chaque tick au serveur, etait reste sur le __index. L'arme est testee comme le font les
-- deux premieres lignes de Garde, qui ne rend rien sans weapon_ark_aa en main.
hook.Add("CalcMainActivity", "ArkAA_Anim", function(ply)
    if LRA.on and getmetatable(ply) == LRA.P then
        local t = LRA.E.GetTable(ply)
        if t and t.ArkAA_Anim then
            local id = EtatNatif(ply)
            if id then return ACT_MP_STAND_IDLE, id end
        end
        local w = (LRA.P.GetActiveWeapon or LRA.E.GetActiveWeapon)(ply)
        if getmetatable(w) == LRA.W then
            if not (LRA.W.IsValid or LRA.E.IsValid)(w) or (LRA.W.GetClass or LRA.E.GetClass)(w) ~= "weapon_ark_aa" then return end
        elseif not IsValid(w) or w:GetClass() ~= "weapon_ark_aa" then return end
        local g = Garde(ply)
        if g then return ACT_MP_STAND_IDLE, g end
        return
    end
    if ply.ArkAA_Anim then
        local id = EtatNatif(ply)
        if id then return ACT_MP_STAND_IDLE, id end
    end
    local g = Garde(ply)
    if g then return ACT_MP_STAND_IDLE, g end
end)

hook.Add("UpdateAnimation", "ArkAA_Anim", function(ply)
    if LRA.on and getmetatable(ply) == LRA.P then
        local t = LRA.E.GetTable(ply)
        if not (t and t.ArkAA_Anim) then return end
    elseif not ply.ArkAA_Anim then return end
    local id, c = EtatNatif(ply)
    if not id then return end
    ply:SetPlaybackRate(0)
    ply:SetCycle(c)
    return true
end)

hook.Add("PlayerSpawn", "ArkAA_Anim", function(ply) ARK_AA.StopAnim(ply) end)
hook.Add("PlayerDeath", "ArkAA_Anim", function(ply) ARK_AA.StopAnim(ply) end)

if SERVER then return end

local sondes = {}

local PREFIXES_MINATO = {"arkaia_minato_", "arkaia_hirai_minato_"}
local ordreMinato, ordreN, ordreSrc
local function OrdreModeles(seq)
    local l = C.MODELES_ANIM
    local minato = false
    for _, p in ipairs(PREFIXES_MINATO) do
        if string.sub(seq, 1, #p) == p then minato = true break end
    end
    if not minato then return l end
    if ordreSrc ~= l or ordreN ~= #l or not ordreMinato then
        local a, b = {}, {}
        for _, mdl in ipairs(l) do
            if string.find(mdl, "/arkaia_minato/", 1, true) or string.find(mdl, "/arkaia_hirai/", 1, true) then a[#a + 1] = mdl else b[#b + 1] = mdl end
        end
        for _, mdl in ipairs(b) do a[#a + 1] = mdl end
        ordreMinato, ordreN, ordreSrc = a, #l, l
    end
    return ordreMinato
end
ARK_AA.OrdreModelesAnim = OrdreModeles
local function ModelePour(seq)
    for _, mdl in ipairs(OrdreModeles(seq)) do
        local s = sondes[mdl]
        if s == nil then

            s = ClientsideModel(mdl, RENDERGROUP_OTHER)
            if IsValid(s) then s:SetNoDraw(true) else s = false end
            sondes[mdl] = s
        end
        if s and IsValid(s) then
            local id = s:LookupSequence(seq)
            if id and id >= 0 then return mdl, id, s:SequenceDuration(id) end
        end
    end
end

local squelettes = {}
local function MemeSquelette(a, b)
    if not a or not b then return false end
    local cle = a < b and (a .. "|" .. b) or (b .. "|" .. a)
    local r = squelettes[cle]
    if r ~= nil then return r end
    local sa, sb = sondes[a], sondes[b]
    if not (sa and sb and IsValid(sa) and IsValid(sb)) then return false end
    local n = sa:GetBoneCount() or 0
    r = n > 0 and n == (sb:GetBoneCount() or -1)
    for i = 0, n - 1 do
        if not r then break end
        local na = sa:GetBoneName(i)
        r = na ~= nil and na ~= "__INVALIDBONE__" and na == sb:GetBoneName(i)
    end
    squelettes[cle] = r
    return r
end

local actifs = {}
local animes = {}

local function Quat(m)
    local f, r, u = m:GetForward(), m:GetRight(), m:GetUp()
    local m00, m01, m02 = f.x, -r.x, u.x
    local m10, m11, m12 = f.y, -r.y, u.y
    local m20, m21, m22 = f.z, -r.z, u.z
    local tr = m00 + m11 + m22
    if tr > 0 then
        local s = math.sqrt(tr + 1) * 2
        return {0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s}
    elseif m00 > m11 and m00 > m22 then
        local s = math.sqrt(1 + m00 - m11 - m22) * 2
        return {(m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s}
    elseif m11 > m22 then
        local s = math.sqrt(1 + m11 - m00 - m22) * 2
        return {(m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s}
    end
    local s = math.sqrt(1 + m22 - m00 - m11) * 2
    return {(m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s}
end

local function Instantane(matrices)
    local t = {}
    for i, m in pairs(matrices) do
        if m then t[i] = {m:GetTranslation(), Quat(m)} end
    end
    return t
end

local function Melange(a, m, w)
    local q1, q2 = a[2], Quat(m)
    local d = q1[1] * q2[1] + q1[2] * q2[2] + q1[3] * q2[3] + q1[4] * q2[4]
    local sg = 1
    if d < 0 then d, sg = -d, -1 end
    local k0, k1
    if d > 0.9995 then
        k0, k1 = 1 - w, w
    else
        local th = math.acos(d)
        local sn = math.sin(th)
        k0, k1 = math.sin((1 - w) * th) / sn, math.sin(w * th) / sn
    end
    k1 = k1 * sg
    local qw, x, y, z = k0 * q1[1] + k1 * q2[1], k0 * q1[2] + k1 * q2[2], k0 * q1[3] + k1 * q2[3], k0 * q1[4] + k1 * q2[4]
    local n = math.sqrt(qw * qw + x * x + y * y + z * z)
    qw, x, y, z = qw / n, x / n, y / n, z / n
    local r = Matrix()
    r:SetForward(Vector(1 - 2 * (y * y + z * z), 2 * (x * y + qw * z), 2 * (x * z - qw * y)))
    r:SetRight(-Vector(2 * (x * y - qw * z), 1 - 2 * (x * x + z * z), 2 * (y * z + qw * x)))
    r:SetUp(Vector(2 * (x * z + qw * y), 2 * (y * z - qw * x), 1 - 2 * (x * x + y * y)))
    r:SetTranslation(LerpVector(w, a[1], m:GetTranslation()))
    return r
end

local function Adoucir(w) return w * w * (3 - 2 * w) end

local fonduLocal = CreateClientConVar("ark_aa_fondu_local", "1", false, false, "Fondus des auto-attaques dans le repere du perso")

local function Racine(pos, lacet)
    local m = Matrix()
    m:SetTranslation(pos)
    m:SetAngles(Angle(0, lacet, 0))
    return m
end

local function EnLocal(matrices, r)
    local inv, t = r:GetInverseTR(), {}
    for i, m in pairs(matrices) do
        if m then t[i] = inv * m end
    end
    return t
end

local function SourceFondu(matrices, r)
    if fonduLocal:GetBool() and r then return {srcl = EnLocal(matrices, r)} end
    return {src = Instantane(matrices)}
end

local function PoseDe(ent)
    ent:SetupBones()
    local t = {}
    for i = 0, ent:GetBoneCount() - 1 do t[i] = ent:GetBoneMatrix(i) end
    return t
end

local lames = {}
local function Lame(cle, echelle)
    local l = lames[cle]
    if not IsValid(l) then
        l = ClientsideModel(C.MODELE_LAME, RENDERGROUP_OPAQUE)
        if not IsValid(l) then return end
        l:SetNoDraw(true)
        lames[cle] = l
    end
    if l.ArkAA_Echelle ~= echelle then
        l:SetModelScale(echelle, 0)
        l.ArkAA_Echelle = echelle
    end
    return l
end

local function Prise(ent, cote)
    local nom = "ValveBiped.Bip01_" .. cote .. "_"
    local ih, i1, i2, i4 = ent:LookupBone(nom .. "Hand"), ent:LookupBone(nom .. "Finger1"), ent:LookupBone(nom .. "Finger2"), ent:LookupBone(nom .. "Finger4")
    if not (ih and i1 and i2 and i4) then return end
    local mh, m1, m2, m4 = ent:GetBoneMatrix(ih), ent:GetBoneMatrix(i1), ent:GetBoneMatrix(i2), ent:GetBoneMatrix(i4)
    if not (mh and m1 and m2 and m4) then return end
    local ph, p1, p2, p4 = mh:GetTranslation(), m1:GetTranslation(), m2:GetTranslation(), m4:GetTranslation()
    local axe = p1 - p4
    if axe:LengthSqr() < 0.01 then return end
    axe:Normalize()
    local jointures = (p1 + p2 + p4) / 3
    local avant = jointures - ph
    avant = avant - axe * avant:Dot(axe)
    if avant:LengthSqr() < 0.01 then return end
    avant:Normalize()
    return jointures - avant * 0.9, axe, avant
end

local function StyleDe(ent)
    return ent.GetNW2String and ent:GetNW2String("ArkAA_Style", C.STYLE_DEFAUT) or C.STYLE_DEFAUT
end

local function DessinerLames(porteur, ent)
    local armes = C.ARMES[StyleDe(ent)]
    if not armes then return end
    for _, a in ipairs(armes) do
        local centre, axe, avant = Prise(porteur, a.main)
        local l = centre and Lame(ent:EntIndex() .. a.main, a.echelle)
        if l then
            l:SetPos(centre + axe * (12 * a.echelle))
            l:SetAngles(avant:AngleEx(axe))
            l:SetupBones()
            l:DrawModel()
        end
    end
end

hook.Add("EntityRemoved", "ArkAA_Lames", function(ent)
    if not ent:IsPlayer() then return end
    for _, m in ipairs({"R", "L"}) do
        local l = lames[ent:EntIndex() .. m]
        if IsValid(l) then l:Remove() end
        lames[ent:EntIndex() .. m] = nil
    end
end)

hook.Add("PostPlayerDraw", "ArkAA_Lames", function(ply)
    if LRA.on and getmetatable(ply) == LRA.P then
        local t = LRA.E.GetTable(ply)
        local p = t and t.ArkAA_Proxy
        if p and p.map then return end
        local w = (LRA.P.GetActiveWeapon or LRA.E.GetActiveWeapon)(ply)
        if getmetatable(w) == LRA.W then
            if not (LRA.W.IsValid or LRA.E.IsValid)(w) or (LRA.W.GetClass or LRA.E.GetClass)(w) ~= "weapon_ark_aa" then return end
        elseif not IsValid(w) or w:GetClass() ~= "weapon_ark_aa" then return end
        DessinerLames(ply, ply)
        return
    end
    local p = ply.ArkAA_Proxy
    if p and p.map then return end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "weapon_ark_aa" then return end
    DessinerLames(ply, ply)
end)

local function Greffes(ent)
    local l, vus = {}, {}
    local function Ajouter(c)
        if IsValid(c) and not vus[c] and not c:IsWeapon() then
            vus[c] = true
            l[#l + 1] = c
        end
    end
    Ajouter(ent.ARKHead)
    Ajouter(ent.ArkEveilTete)
    for _, c in ipairs(ent:GetChildren()) do
        if c:IsEffectActive(EF_BONEMERGE) then Ajouter(c) end
    end
    return l
end

local function RendreGreffes(ent, p)
    for c in pairs(p.greffes or {}) do
        if IsValid(c) and c:GetParent() == p.corps then c:SetParent(IsValid(ent) and ent or nil) end
        if IsValid(c) then c.ArkGreffeProxy = nil end
    end
    p.greffes = nil
end

local function PrendreGreffes(ent, p)
    p.greffes = p.greffes or {}
    for _, c in ipairs(Greffes(ent)) do
        if c:GetParent() ~= p.corps then
            c:SetParent(p.corps)
            p.greffes[c] = true
        end
        -- Le systeme des personnages ne la recolle pas au joueur tant que ce
        -- corps la porte (sinon tete qui clignote, ou au sol chez les autres).
        c.ArkGreffeProxy = p.corps
    end
end

local function Liberer(ent)
    local p = actifs[ent]
    if not p then return end
    actifs[ent] = nil
    RendreGreffes(ent, p)
    if IsValid(p.corps) then p.corps:Remove() end
    if IsValid(p.anim) then p.anim:Remove() end
    if IsValid(ent) then
        ent.ArkAA_Proxy = nil
        if not ent:IsPlayer() then ent.RenderOverride = p.ancienRendu end
    end
    if IsValid(p.arme) then p.arme:SetNoDraw(false) end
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
    if src.GetPlayerColor then dst.GetPlayerColor = function() return IsValid(src) and src:GetPlayerColor() or Vector(1, 1, 1) end end
end

local function Carte(p)
    if p.map then return p.map end
    if not IsValid(p.anim) or not IsValid(p.corps) then return end

    p.anim:SetupBones()
    p.corps:SetupBones()
    local nb = p.corps:GetBoneCount() or 0
    local map, n = {}, 0
    for i = 0, nb - 1 do
        local nom = p.corps:GetBoneName(i)
        map[i] = nom and p.anim:LookupBone(nom) or -1
        if map[i] >= 0 then n = n + 1 end
    end
    if n > 0 then p.map = map end
    return p.map
end

local function Proxy(ent, st)
    local p = actifs[ent]
    if p and p.seq == st.seq and p.t0 == st.t0 then return p end
    local mdl, id, duree = ModelePour(st.seq)
    if not mdl then
        Liberer(ent)
        return
    end
    st.duree = duree

    local neuf = p and (p.mdl == mdl or MemeSquelette(p.mdl, mdl)) and IsValid(p.anim) and IsValid(p.corps)
        and p.corps:GetModel() == ent:GetModel() and ClientsideModel(mdl, RENDERGROUP_OTHER)
    -- 18/12 : modele refuse par le moteur. L'ancien p.anim ne sert que s'il est du MEME .mdl : un autre .mdl au meme
    -- squelette numerote ses sequences autrement, et ResetSequence(p.id) lui donnerait une autre animation.
    if neuf and (IsValid(neuf) or p.mdl == mdl) then
        p.seq, p.t0, p.id, p.mdl = st.seq, st.t0, id, mdl

        if IsValid(neuf) then
            neuf:SetNoDraw(true)
            neuf:SetPos(Vector(0, 0, 0))
            neuf:SetAngles(Angle(0, 0, 0))
            neuf:ResetSequence(id)
            neuf:SetPlaybackRate(0)
            neuf:SetCycle(math.Clamp(Cycle(st, CurTime()), 0, 1))
            p.anim:Remove()
            p.anim = neuf
        end
        if p.derniers then
            p.fondu = SourceFondu(p.derniers, p.racineDerniers)
            p.fondu.t0, p.fondu.d = CurTime(), math.max(st.fin or C.FONDU_ENTREE, 0.01)
        end
        p.sortie = nil
        return p
    end
    Liberer(ent)
    p = {seq = st.seq, t0 = st.t0, id = id, mdl = mdl}
    p.anim = ClientsideModel(mdl, RENDERGROUP_OTHER)
    -- 17/12 : modele refuse par le moteur = pas de proxy (avant : erreur, et un modele perdu a chaque image)
    if not IsValid(p.anim) then return end
    p.anim:SetNoDraw(true)

    p.anim:SetPos(Vector(0, 0, 0))
    p.anim:SetAngles(Angle(0, 0, 0))
    p.corps = ClientsideModel(ent:GetModel(), RENDERGROUP_OPAQUE)
    if not IsValid(p.corps) then p.anim:Remove() return end
    p.corps:SetNoDraw(true)
    p.corps:SetRenderBounds(Vector(-120, -120, -40), Vector(120, 120, 170))
    CopierApparence(ent, p.corps)
    p.corps.RenderOverride = function(corps)

        local stn = IsValid(ent) and ent.ArkAA_Anim
        if stn and stn.t0 ~= p.t0 and actifs[ent] == p and SeqNatif(ent, stn) < 0 and ModelePour(stn.seq) == p.mdl
            and IsValid(p.corps) and p.corps:GetModel() == ent:GetModel() then Proxy(ent, stn) end
        if IsValid(ent) and IsValid(p.anim) then
            local pos = ent:GetPos()

            local stl = ent.ArkAA_Anim

            local lacet = (stl and stl.lacet) or (ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y)

            local maintenant = CurTime()
            local revient = p.tRendu and maintenant - p.tRendu > 0.035
            p.tRendu = maintenant
            if revient or pos:DistToSqr(corps:GetPos()) > 0.25 or math.abs(math.AngleDifference(lacet, corps:GetAngles().y)) > 0.01 then
                local ang = Angle(0, lacet, 0)
                corps:SetPos(pos)
                corps:SetAngles(ang)
                p.anim:InvalidateBoneCache()
                corps:InvalidateBoneCache()
            end
            local st = ent.ArkAA_Anim
            if st and st.t0 == p.t0 then

                if p.anim:GetSequence() ~= p.id then p.anim:ResetSequence(p.id) p.anim:SetPlaybackRate(0) end
                local c = Cycle(st, CurTime())
                if math.abs(c - p.anim:GetCycle()) > 1e-5 then
                    p.anim:SetCycle(c)
                    p.anim:InvalidateBoneCache()
                    corps:InvalidateBoneCache()
                end
            end
        end

        corps:SetupBones()
        p.imageRendu = FrameNumber()
        corps:DrawModel()
        if IsValid(ent) then DessinerLames(corps, ent) end
        -- Le vrai joueur n'est pas dessine pendant le geste : masque, chapeau, accessoires et lame au dos suivent ce corps.
        if Ark_Toshi and Ark_Toshi.DessinerEquipement then Ark_Toshi.DessinerEquipement(ent, p) end
    end

    local anim = p.anim
    p.corps:AddCallback("BuildBonePositions", function(corps, nb)
        local anim = p.anim
        if not IsValid(anim) or not p.map then return end

        if corps:GetNoDraw() then return end

        local maintenant = CurTime()

        local img = FrameNumber()
        if p.fondu and p.tConstruit and p.fondu.t0 > p.tConstruit - 0.03 and p.imgConstruit and img - p.imgConstruit > 2 then p.fondu = nil end
        p.tConstruit, p.imgConstruit = maintenant, img
        local sortie, fondu = p.sortie, p.fondu
        local ws = sortie and Adoucir(math.Clamp((CurTime() - sortie.t0) / sortie.d, 0, 1))
        local wf = fondu and Adoucir(math.Clamp((CurTime() - fondu.t0) / fondu.d, 0, 1))

        local racine = Racine(corps:GetPos(), corps:GetAngles().y)
        p.racineDerniers = racine
        local srcl = fondu and wf < 1 and fondu.srcl
        anim:SetupBones()
        local ancien, nouveau = {}, {}
        for i = 0, nb - 1 do ancien[i] = corps:GetBoneMatrix(i) end
        local rates = 0
        for i = 0, nb - 1 do
            local m
            local ia = p.map[i]
            if ia and ia >= 0 then
                m = anim:GetBoneMatrix(ia)
                if m then m = racine * m end
            else
                local par = corps:GetBoneParent(i)
                if par >= 0 and nouveau[par] and ancien[par] and ancien[i] then
                    m = nouveau[par] * ancien[par]:GetInverseTR() * ancien[i]
                end
            end
            if m and srcl then
                local l = srcl[i]
                if l then
                    local w = racine * l
                    m = Melange({w:GetTranslation(), Quat(w)}, m, wf)
                end
            elseif m and fondu and wf < 1 and fondu.src and fondu.src[i] then
                m = Melange(fondu.src[i], m, wf)
            end

            if sortie and ia and ia >= 0 then
                local cible = p.cibleSortie and p.cibleSortie[i]
                if m and cible then m = Melange({m:GetTranslation(), Quat(m)}, cible, ws) else m = cible or m end
            end

            if m and pcall(corps.SetBoneMatrix, corps, i, m) then
                nouveau[i] = m
            else
                nouveau[i] = ancien[i]
                rates = rates + 1
            end
        end
        if fondu and wf >= 1 then p.fondu = nil end
        p.derniers = nouveau
        p.diagRates = rates -- lu par ark_minato_diag : os laisses sans pose
    end)
    if not ent:IsPlayer() then
        p.ancienRendu = ent.RenderOverride
        ent.RenderOverride = function() end
    end

    local arme = ent.GetActiveWeapon and ent:GetActiveWeapon()
    if IsValid(arme) then
        p.arme = arme
        arme:SetNoDraw(true)
    end
    ent.ArkAA_Proxy = p
    actifs[ent] = p
    return p
end

net.Receive("ark_aa_anim", function()
    local ent = net.ReadEntity()
    local seq = net.ReadString()
    if not IsValid(ent) then return end
    if seq == "" then
        ent.ArkAA_Anim = nil
        Liberer(ent)
        return
    end
    local rate, off, boucle, t0 = net.ReadFloat(), net.ReadFloat(), net.ReadBool(), net.ReadFloat()
    local fin, fout = net.ReadFloat(), net.ReadFloat()
    local duree, idn = DureeSeq(ent, seq)
    -- reseau : venue du serveur (seules celles-la ont une suite a attendre) ; vu : deja traitee hors dormance
    ent.ArkAA_Anim = {seq = seq, rate = rate, off = off, boucle = boucle, t0 = t0, duree = duree, fin = fin, fout = fout,
                      recu = CurTime(), cacheProxy = ent:GetNoDraw() or nil, natMdl = ent:GetModel(), natId = idn or -1,
                      reseau = true, vu = false}
    animes[ent] = true
end)

function ARK_AA.JouerAnimLocale(ent, st)
    if not IsValid(ent) or not st or not st.seq then return end
    st.t0 = st.t0 or CurTime()
    st.rate, st.off = st.rate or 1, st.off or 0
    st.fin, st.fout = st.fin or C.FONDU_ENTREE, st.fout or C.FONDU_SORTIE
    if not st.duree then
        local _, _, d = ModelePour(st.seq)
        st.duree = d or 1
    end
    st.recu = CurTime()
    ent.ArkAA_Anim = st
    animes[ent] = true
    return st
end
ARK_AA.ModelePourSeq = ModelePour

function ARK_AA.SortirAnimLocale(ent, d)
    local p = actifs[ent]
    if p and p.map and not p.sortie then
        p.sortie = {t0 = CurTime(), d = math.max(d or C.FONDU_SORTIE, 0.05)}
        p.cibleSortie = PoseDe(ent)
    end
    ent.ArkAA_Anim = nil
    animes[ent] = nil
end

net.Receive("ark_aa_arret", function()
    local att, vic, t0, d = net.ReadEntity(), net.ReadEntity(), net.ReadFloat(), net.ReadFloat()
    ARK_AA.Geler(att, t0, d)
    ARK_AA.Geler(vic, t0, d)
end)

hook.Add("PrePlayerDraw", "ArkAA_Proxy", function(ply)
    local st
    if LRA.on and getmetatable(ply) == LRA.P then
        local t = LRA.E.GetTable(ply)
        local p = t and t.ArkAA_Proxy
        if p and p.map then return true end
        st = t and t.ArkAA_Anim
    else
        local p = ply.ArkAA_Proxy
        if p and p.map then return true end
        st = ply.ArkAA_Anim
    end
    if st and st.cacheProxy and CurTime() - st.recu < 0.3 then return true end
end)

local function Visible(ent, p)
    p.corps:SetNoDraw(not p.map or ent:GetNoDraw() or (ent == LocalPlayer() and not ent:ShouldDrawLocalPlayer())
        or (ent ~= LocalPlayer() and ent:GetNWBool("Ark_EclaireurInvisible", false)))
end

-- Duree de vie maximale d'une boucle recue sans nouveau message. Le plus long etat du kit dure 3 s
-- (au_sol et projection plafonnes a 3 s cote serveur, releve a 1,45 s) : 10 s ne coupe jamais une
-- boucle legitime.
local BOUCLE_MAX = 10

hook.Add("Think", "ArkAA_Proxy", function()
    local maintenant = CurTime()

    for ent, p in pairs(actifs) do

        local stn = IsValid(ent) and ent.ArkAA_Anim
        if stn and stn.t0 ~= p.t0 and ent.LookupSequence and SeqNatif(ent, stn) >= 0 and p.map then
            local d = math.max(stn.fin or C.FONDU_ENTREE, 0.05)
            if not p.sortie then
                p.sortie = {t0 = maintenant, d = d}
                p.cibleSortie = PoseDe(ent)
            elseif p.sortie.t0 + p.sortie.d > maintenant + d then
                local x0 = math.Clamp((maintenant - p.sortie.t0) / p.sortie.d, 0, 0.99)
                local d2 = d / (1 - x0)
                p.sortie = {t0 = maintenant - x0 * d2, d = d2}
            end
        end
        if not IsValid(ent) or (ent.ArkAA_Anim == nil and not p.sortie) then
            Liberer(ent)
        elseif p.sortie then
            if maintenant - p.sortie.t0 >= p.sortie.d or (ent:IsPlayer() and not ent:Alive()) then

                local st = ent.ArkAA_Anim
                if st and st.t0 == p.t0 then
                    ent.ArkAA_Anim = nil
                    animes[ent] = nil
                end
                Liberer(ent)
            else
                p.cibleSortie = PoseDe(ent)
                p.corps:SetPos(ent:GetPos())
                p.anim:InvalidateBoneCache()
                p.corps:InvalidateBoneCache()
                Visible(ent, p)
            end
        end
    end
    for ent in pairs(animes) do
        local st = IsValid(ent) and ent.ArkAA_Anim
        if not st then animes[ent] = nil end

        -- Boucle orpheline : une boucle venue du serveur ne finit jamais d'elle-meme, seul le message
        -- suivant (suite ou arret) la remplace. Envoye en PVS, il se perd des que le porteur sort du
        -- notre (teleportations Hiraishin) : on la relache localement, le prochain message la remettra
        -- si elle est toujours en cours. Les boucles locales (JouerAnimLocale) gardent leur code.
        if st and st.boucle and st.reseau then
            if ent:IsDormant() then
                -- devenu dormant apres avoir ete vu : effacee comme a la mort (pas si elle est arrivee
                -- pendant une dormance passagere, juste avant que le porteur nous soit transmis)
                if st.vu then
                    ent.ArkAA_Anim = nil
                    animes[ent] = nil
                    Liberer(ent)
                    st = nil
                end
            elseif not st.vu then
                st.vu = true
            end
            -- filet : sans nouvelle du serveur depuis BOUCLE_MAX, la suite a ete manquee ; sortie en fondu
            if st and maintenant - st.recu > BOUCLE_MAX then
                ARK_AA.SortirAnimLocale(ent, st.fout)
                st = nil
            end
        end

        if st and (ent:IsPlayer() or ent:IsNPC()) and (actifs[ent] or not ent:IsDormant()) then
            local id = SeqNatif(ent, st)
            if id < 0 then
                if ent:GetNoDraw() and not st.cacheProxy and CurTime() - (st.recu or 0) < 0.1 then st.cacheProxy, st.recu = true, st.recu or CurTime() end
                local p = Proxy(ent, st)
                if p then
                    local c, fini = Cycle(st, maintenant)

                    if not st.boucle and not p.sortie and p.map and p.derniers then
                        local reste = fini and 0 or Reste(st, c)
                        if reste <= (st.fout or C.FONDU_SORTIE) then
                            p.sortie = {t0 = maintenant, d = math.max(reste, 0.05)}
                            p.cibleSortie = PoseDe(ent)
                        end
                    end
                    if (ent:IsPlayer() and not ent:Alive()) or (ent:IsNPC() and ent:Health() <= 0) then
                        ent.ArkAA_Anim = nil
                        Liberer(ent)
                    elseif fini then
                        ent.ArkAA_Anim = nil
                        animes[ent] = nil
                        if not p.sortie then Liberer(ent) end
                    else
                        local lacet = st.lacet or (ent:IsPlayer() and ent:EyeAngles().y or ent:GetAngles().y)
                        local pos, ang = ent:GetPos(), Angle(0, lacet, 0)
                        p.corps:SetPos(pos)
                        p.corps:SetAngles(ang)
                        if p.anim:GetSequence() ~= p.id then p.anim:ResetSequence(p.id) end
                        p.anim:SetPlaybackRate(0)
                        p.anim:SetCycle(c)
                        p.anim:InvalidateBoneCache()
                        p.corps:InvalidateBoneCache()
                        if not p.map and Carte(p) then

                            p.fondu = SourceFondu(PoseDe(ent), Racine(ent:GetPos(), lacet))
                            p.fondu.t0, p.fondu.d = maintenant, math.max(st.fin or C.FONDU_ENTREE, 0.01)
                        end

                        Visible(ent, p)
                        if p.map then PrendreGreffes(ent, p) end
                    end
                end
            end
        end
    end
end)

