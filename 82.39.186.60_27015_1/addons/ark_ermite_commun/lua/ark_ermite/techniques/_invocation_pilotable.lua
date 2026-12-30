-- oink.industries
-- lua source: addons/ark_ermite_commun/lua/ark_ermite/techniques/_invocation_pilotable.lua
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
E.INVOC_PILOTABLES = E.INVOC_PILOTABLES or {}

local NW_ON, NW_CODE, NW_SEQ, NW_T0, NW_LACET, NW_ECH = "ArkInv_On", "ArkInv_Code", "ArkInv_Seq", "ArkInv_T0", "ArkInv_Lacet", "ArkInv_Ech"
-- Fin prevue de l'invocation (CurTime). Un client relache la forme seul une fois
-- l'heure passee : une NW2 n'est envoyee qu'au changement, et un observateur qui
-- n'avait pas le joueur au moment de la fin (ou a qui le moteur rend une valeur
-- perimee au retour) gardait la limace geante jusqu'a la prochaine invocation.
local NW_FIN = "ArkInv_Fin"
-- Vitesses de rotation de la bete posees au lancement depuis la fiche (panel d'equilibrage,
-- cles `tourne` et `tourne_coup`). 0 = la valeur de la definition (D.tourne / D.tourne_coup).
-- Le client en a besoin : il fait tourner le modele au meme rythme que la zone de touche.
local NW_TOURNE, NW_TOURNE_COUP = "ArkInv_Tourne", "ArkInv_TourneCoup"
-- Vitesse de deplacement, meme regle (cle `vitesse` de la fiche, 0 = D.vitesse) : le client predit le pas.
local NW_VITESSE = "ArkInv_Vitesse"
local FIN_MARGE = 2
-- 12/12/2026 (Toshi, Grand Aoda : « pas de barre de vie, personne peut frapper le serpent ») : reserve de PV vue par les
-- clients (barre au-dessus de la tete si D.barre_pv), et zones de corps frappables (D.corps_cible, entite
-- ark_inv_corps_cible) qui renvoient les coups recus sur le pilote, donc dans la reserve.
local NW_PV, NW_PVMAX = "ArkInv_Pv", "ArkInv_PvMax"
local LIBRE = -999
-- pente admise sous la boite de la forme geante (hauteur / demi-largeur)
local PENTE_MAX = 0.35
E.INVOC_NW = { on = NW_ON, code = NW_CODE, seq = NW_SEQ, t0 = NW_T0, lacet = NW_LACET, ech = NW_ECH, libre = LIBRE }

-- En forme selon le reseau ET avant la fin prevue (voir NW_FIN).
local function EnForme(ply)
    if not ply:GetNW2Bool(NW_ON, false) then return false end
    local fin = ply:GetNW2Float(NW_FIN, 0)
    return fin <= 0 or CurTime() <= fin
end
local function DefDe(ply)
    if not EnForme(ply) then return nil end
    return E.INVOC_PILOTABLES[ply:GetNW2String(NW_CODE, "")]
end
local function Duree(D, seq) return (D.seq[seq] and D.seq[seq].duree) or 1 end
-- 19/12/2026 : StartCommand, SetupMove et ShouldCollide lisaient NW_ON pour chaque commande et chaque paire, invocation ou
-- pas. ON = les pilotes, cote serveur : pose AVANT le seul NW_ON vrai (apparition), retire dans StartCommand quand NW_ON
-- est faux, APRES la remise a nil d'ArkInv_Boutons (hors de ON : NW_ON faux et ArkInv_Boutons nil, ces crochets ne
-- faisaient rien). Amorce au rechargement sur NW_ON et ArkInv_Boutons.
local ON
if SERVER then
    ON = E._invocOn or setmetatable({}, { __mode = "k" })
    E._invocOn = ON
    for _, p in player.Iterator() do
        if p:GetNW2Bool(NW_ON, false) or p.ArkInv_Boutons ~= nil then ON[p] = true end
    end
end
-- La bete ne tombe pas sur un controle (ignore_cc), mais un pilote etourdi, endormi, effraye,
-- charme ou a terre ne lui donne plus d'ordre : il peut seulement la renvoyer.
local CONTROLES_PILOTE = { stun = true, sleep = true, fear = true, charm = true, hmz = true, stuck = true }
local function PiloteEmpeche(ply)
    if not IsValid(ply) then return true end
    if ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Ark_KO", false) then return true end
    if ARK_CC and ARK_CC.Has then
        for t in pairs(CONTROLES_PILOTE) do
            if ARK_CC.Has(ply, t) then return true end
        end
    end
    return false
end
E.InvocPiloteEmpeche = PiloteEmpeche
local function Approcher(a, b, pas)
    local d = math.AngleDifference(b, a)
    if math.abs(d) <= pas then return b end
    return a + (d > 0 and pas or -pas)
end

local function LacetVoulu(ply, actuel)
    local l = ply:GetNW2Float(NW_LACET, LIBRE)
    if l ~= LIBRE then return l end
    local v = ply:GetVelocity()
    if v:Length2DSqr() > 60 * 60 then return v:Angle().y end
    return actuel
end

local function VitesseDe(ply, D)
    local v = ply:GetNW2Float(NW_VITESSE, 0)
    return v > 0 and v or D.vitesse
end

-- Rotation en marche et pendant un coup : la fiche (posee au lancement) d'abord, la definition sinon.
local function Rotations(ply, D)
    local t, tc = ply:GetNW2Float(NW_TOURNE, 0), ply:GetNW2Float(NW_TOURNE_COUP, 0)
    return (t > 0 and t or D.tourne), (tc > 0 and tc or D.tourne_coup or 720)
end

local function Tourner(ply, D, actuel, dt)
    local voulu = LacetVoulu(ply, actuel)
    local tourne, tourneCoup = Rotations(ply, D)
    local vit = tourne
    if ply:GetNW2Float(NW_LACET, LIBRE) ~= LIBRE then
        vit = math.Clamp(math.abs(math.AngleDifference(voulu, actuel)) * 12, tourne, tourneCoup)
    end
    return Approcher(actuel, voulu, vit * dt)
end
-- LA BETE TRAVERSE LES JOUEURS (report du 07/11/2026, Gamabunta : « si un mec est un
-- peu trop proche, il est coince dans moi, je ne peux plus bouger et lui non plus »).
-- La boite du pilote grandit d'un coup a l'apparition : un joueur colle a lui se
-- retrouvait DEDANS, et les deux etaient bloques. Le crochet ShouldCollide
-- « ArkInv_Traverse » (plus bas) disait deja de les laisser passer, mais GMod ne le
-- consulte que pour une entite marquee SetCustomCollisionCheck : le pilote ne l'etait
-- jamais. La marque suit la boite, des deux cotes (serveur et prediction client).
local function Traversante(ply, oui)
    if ply:GetCustomCollisionCheck() == oui then return end
    ply:SetCustomCollisionCheck(oui)
    ply:CollisionRulesChanged()
end

local function Boite(ply, D, oui, ech)
    if oui then
        local r, h = D.boite.r * ech, D.boite.h * ech
        ply:SetHull(Vector(-r, -r, 0), Vector(r, r, h))
        ply:SetHullDuck(Vector(-r, -r, 0), Vector(r, r, h))
        Traversante(ply, true)
    else
        ply:ResetHull()
        Traversante(ply, false)
    end
end

if CLIENT then
    local etats = {}

    -- La tete du personnage (ply.ARKHead, coiffure comprise) et les autres pieces en bonemerge sont des
    -- modeles a part, accroches au joueur : le cavalier n'est qu'une copie du corps. Sans greffe, il
    -- montait sans tete pendant que la tete restait plantee a la place du joueur cache.
    local function GreffesCavalier(ply, m, cav)
        if E.CorpsVisible and E.CorpsVisible(ply) then return end      -- un geste en cours les tient
        m.greffes = m.greffes or {}
        local function Prendre(c)
            if IsValid(c) and not c:IsWeapon() and c:GetParent() ~= cav then
                c:SetParent(cav)
                m.greffes[c] = true
            end
        end
        Prendre(ply.ARKHead)
        Prendre(ply.ArkEveilTete)
        for _, c in ipairs(ply:GetChildren()) do
            if c:IsEffectActive(EF_BONEMERGE) then Prendre(c) end
        end
    end
    local function RendreGreffes(ply, m)
        for c in pairs(m.greffes or {}) do
            if IsValid(c) and c:GetParent() == m.cav then c:SetParent(IsValid(ply) and ply or nil) end
        end
        m.greffes = nil
    end

    local function Retirer(ply)
        local m = etats[ply]
        if m then
            if IsValid(m.cs) then m.cs:Remove() end
            RendreGreffes(ply, m)
            if IsValid(m.cav) and E.CavalierRetirer and E.CavalierRetirer(ply, m) then m.cav = nil end
            if IsValid(m.cav) then m.cav:Remove() end
            if m.trainee and m.trainee:IsValid() then m.trainee:StopEmission() end
            for _, t in ipairs(m.tranchants or {}) do if t.fx:IsValid() then t.fx:StopEmission() end end
            etats[ply] = nil
        end
    end
    E.InvocModele = function(ply) local m = etats[ply] return m and m.cs end
    E.InvocCavalier = function(ply) local m = etats[ply] return m and m.cav end

    local function MatEnt(cs)
        local M = Matrix()
        M:SetTranslation(cs:GetPos())
        M:SetAngles(cs:GetAngles())
        return M
    end
    local function Quat(M, sc)
        local m00, m01, m02 = M:GetField(1, 1) / sc, M:GetField(1, 2) / sc, M:GetField(1, 3) / sc
        local m10, m11, m12 = M:GetField(2, 1) / sc, M:GetField(2, 2) / sc, M:GetField(2, 3) / sc
        local m20, m21, m22 = M:GetField(3, 1) / sc, M:GetField(3, 2) / sc, M:GetField(3, 3) / sc
        local tr = m00 + m11 + m22
        if tr > 0 then
            local s = math.sqrt(tr + 1) * 2
            return 0.25 * s, (m21 - m12) / s, (m02 - m20) / s, (m10 - m01) / s
        elseif m00 > m11 and m00 > m22 then
            local s = math.sqrt(1 + m00 - m11 - m22) * 2
            return (m21 - m12) / s, 0.25 * s, (m01 + m10) / s, (m02 + m20) / s
        elseif m11 > m22 then
            local s = math.sqrt(1 + m11 - m00 - m22) * 2
            return (m02 - m20) / s, (m01 + m10) / s, 0.25 * s, (m12 + m21) / s
        end
        local s = math.sqrt(1 + m22 - m00 - m11) * 2
        return (m10 - m01) / s, (m02 + m20) / s, (m12 + m21) / s, 0.25 * s
    end
    local MF = Matrix()
    local function Melanger(A, B, a)
        local sa = A:GetForward():Length()
        local sb = B:GetForward():Length()
        if not (sa > 1e-4 and sb > 1e-4) then return B end       -- 17/12 : os a l'echelle 0 = division par zero, matrice invalide
        local w1, x1, y1, z1 = Quat(A, sa)
        local w2, x2, y2, z2 = Quat(B, sb)
        if w1 * w2 + x1 * x2 + y1 * y2 + z1 * z2 < 0 then w2, x2, y2, z2 = -w2, -x2, -y2, -z2 end
        local w, x, y, z = Lerp(a, w1, w2), Lerp(a, x1, x2), Lerp(a, y1, y2), Lerp(a, z1, z2)
        local n = math.sqrt(w * w + x * x + y * y + z * z)
        w, x, y, z = w / n, x / n, y / n, z / n
        local sc = Lerp(a, sa, sb)
        MF:SetField(1, 1, (1 - 2 * (y * y + z * z)) * sc) MF:SetField(1, 2, (2 * (x * y - z * w)) * sc) MF:SetField(1, 3, (2 * (x * z + y * w)) * sc)
        MF:SetField(2, 1, (2 * (x * y + z * w)) * sc) MF:SetField(2, 2, (1 - 2 * (x * x + z * z)) * sc) MF:SetField(2, 3, (2 * (y * z - x * w)) * sc)
        MF:SetField(3, 1, (2 * (x * z - y * w)) * sc) MF:SetField(3, 2, (2 * (y * z + x * w)) * sc) MF:SetField(3, 3, (1 - 2 * (x * x + y * y)) * sc)
        MF:SetTranslation(LerpVector(a, A:GetTranslation(), B:GetTranslation()))
        return MF
    end

    local function Capturer(cs, m, duree)
        if not duree or duree <= 0 then m.fondu = nil return end
        local n = cs:GetBoneCount()
        if not n or n <= 0 then return end
        local inv = MatEnt(cs):GetInverseTR()
        local snap = {}
        for i = 0, n - 1 do
            local b = cs:GetBoneMatrix(i)
            if b then snap[i] = inv * b end
        end
        m.fondu = { t0 = CurTime(), d = duree, snap = snap, cav = m.cavLocal and { m.cavLocal[1], m.cavLocal[2] } }
    end
    local function PoidsFondu(m)
        local f = m.fondu
        if not f then return 1 end
        local a = (CurTime() - f.t0) / f.d
        if a >= 1 then return 1 end
        return a * a * (3 - 2 * a)
    end
    local function AppliquerFondu(cs, m)
        local f = m.fondu
        if not f then return end
        local a = PoidsFondu(m)
        if a >= 1 then m.fondu = nil return end
        local M = MatEnt(cs)
        for i, s in pairs(f.snap) do
            local cur = cs:GetBoneMatrix(i)
            if cur then cs:SetBoneMatrix(i, Melanger(M * s, cur, a)) end
        end
    end

    local function Rappel(cs, D, m)
        if not (D.fondu or D.ConstruireOs) then return end
        cs.ArkInvCadre = m
        cs:AddCallback("BuildBonePositions", function(ent, nb)
            local mm = ent.ArkInvCadre
            if not mm then return end
            if D.ConstruireOs then D.ConstruireOs(ent, mm) end
            AppliquerFondu(ent, mm)
        end)
    end

    local function Animer(m, D, cs, seq, debut, boucle, vit, ft)
        if seq ~= m.seq then
            if D.fondu and m.seq then Capturer(cs, m, D.fondu[seq] or D.fondu.defaut) end
            local id = cs:LookupSequence(seq)
            if id and id >= 0 then cs:ResetSequence(id) cs:SetPlaybackRate(0) end
            if D.loco and seq == D.loco.course then m.phase = 0 end
            m.seq = seq
        end
        local c = (CurTime() - debut) / Duree(D, seq)
        local cyc = boucle and (c % 1) or math.Clamp(c, 0, 1)
        local L = D.loco
        if L and L.foulee and seq == L.course then
            m.phase = ((m.phase or 0) + (vit or 0) * ft / (L.foulee * (m.ech or 1))) % 1
            cyc = m.phase
        end
        cs:SetCycle(cyc)
        return cyc
    end

    function E.InvocBancInstance(code)
        local D = E.INVOC_PILOTABLES[code]
        if not D then return end
        local cs = ClientsideModel(D.modele, RENDERGROUP_OPAQUE)
        if not IsValid(cs) then return end
        local m = { code = code, D = D, cs = cs, ech = 1 }
        cs.ArkInvBanc = m
        Rappel(cs, D, m)
        local b = D.bornes or { Vector(-700, -700, -50), Vector(700, 700, 2400) }
        cs:SetRenderBounds(b[1], b[2])
        return cs
    end
    function E.InvocBancPas(cs, pos, lacet, seq, vit)
        local m = cs.ArkInvBanc
        if not m then return end
        local D = m.D
        cs:SetPos(pos)
        cs:SetAngles(Angle(0, lacet, 0))
        if seq ~= m.seqv then m.seqv, m.t0 = seq, CurTime() end
        local boucle = D.seq[seq] and D.seq[seq].boucle
        local cyc = Animer(m, D, cs, seq, m.t0, boucle, vit, FrameTime())
        if D.SurModeleClient then D.SurModeleClient(nil, m, cs, seq, cyc) end
    end

    local function Cavalier(ply, m)
        if IsValid(m.cav) and m.cav:GetModel() == ply:GetModel() then return m.cav end
        RendreGreffes(ply, m)
        if IsValid(m.cav) then m.cav:Remove() end
        local cav = ClientsideModel(ply:GetModel(), RENDERGROUP_OPAQUE)
        if not IsValid(cav) then return end
        -- meme apparence que le joueur (peau, sous-materiaux, bodygroups)
        if E.ProxyCopierApparence then
            E.ProxyCopierApparence(ply, cav)
        else
            cav:SetSkin(ply:GetSkin())
            for i = 0, ply:GetNumBodyGroups() - 1 do cav:SetBodygroup(i, ply:GetBodygroup(i)) end
            cav:SetColor(ply:GetColor())
        end
        local id = cav:LookupSequence("idle_all_01")
        if not id or id < 0 then id = cav:LookupSequence("idle") end
        if id and id >= 0 then cav:ResetSequence(id) end
        cav:SetPlaybackRate(1)
        m.cav = cav

        if E.CavalierCree then E.CavalierCree(ply, m, cav) end
        return cav
    end

    local candidats, prochainScan = {}, 0
    local function Rescanner()
        prochainScan = CurTime() + 0.2
        for p in pairs(candidats) do candidats[p] = nil end
        for _, p in player.Iterator() do if p:GetNW2Bool(NW_ON, false) then candidats[p] = true end end   -- 19/12/2026 : sans copie
    end
    hook.Add("EntityNetworkedVarChanged", "ArkInv_Actifs", function(ent, nom, _, val)
        if nom == NW_ON and val and IsValid(ent) and ent:IsPlayer() then candidats[ent] = true end
    end)
    local Traiter
    hook.Add("Think", "ArkInv_Client", function()
        local ft = FrameTime()
        if CurTime() >= prochainScan then Rescanner() end
        for ply in pairs(candidats) do if IsValid(ply) then Traiter(ply, ft) else candidats[ply] = nil end end
        for ply in pairs(etats) do if IsValid(ply) and not candidats[ply] then Traiter(ply, ft) end end
        for ply, m in pairs(etats) do if not IsValid(ply) then Retirer(ply) end end
    end)
    Traiter = function(ply, ft)
            local D = DefDe(ply)
            local m = etats[ply]
            if m and (not D or m.code ~= D.code) then
                Retirer(ply)
                Boite(ply, m.D, false)
                m = nil
            end
            if D and ply:Alive() and not ply:IsDormant() then
                if not m then
                    local cs = ClientsideModel(D.modele, RENDERGROUP_OPAQUE)
                    if IsValid(cs) then
                        cs:DrawShadow(true)

                        if D.ombre then cs:CreateShadow() end
                        m = { code = D.code, D = D, cs = cs, lacet = ply:EyeAngles().y }
                        etats[ply] = m
                        Rappel(cs, D, m)
                    end
                end
                if m then
                    local cs = m.cs
                    local ech = ply:GetNW2Float(NW_ECH, 1)
                    if m.ech ~= ech then
                        m.ech = ech
                        cs:SetModelScale(ech, 0)
                        local b = D.bornes or { Vector(-700, -700, -50), Vector(700, 700, 2400) }
                        cs:SetRenderBounds(b[1] * ech, b[2] * ech)
                        Boite(ply, D, true, ech)
                    end

                    local vb = ply:GetVelocity()
                    vb.z = 0
                    if D.lacet_lisse then
                        m.vl = m.vl and LerpVector(math.min(ft / D.lacet_lisse, 1), m.vl, vb) or vb
                        vb = m.vl
                    end
                    if D.lacet_lisse then
                        local l = ply:GetNW2Float(NW_LACET, LIBRE)
                        local voulu = l ~= LIBRE and l or (vb:Length2DSqr() > 60 * 60 and vb:Angle().y or m.lacet)
                        local tourne, tourneCoup = Rotations(ply, D)
                        local vit = tourne
                        if l ~= LIBRE then vit = math.Clamp(math.abs(math.AngleDifference(voulu, m.lacet)) * 12, tourne, tourneCoup) end
                        m.lacet = Approcher(m.lacet, voulu, vit * ft)
                    else
                        m.lacet = Tourner(ply, D, m.lacet, ft)
                    end
                    cs:SetPos(ply:GetPos())
                    m.angCs = m.angCs or Angle()
                    m.angCs.y = m.lacet
                    cs:SetAngles(m.angCs)
                    local impose, t0 = ply:GetNW2String(NW_SEQ, ""), ply:GetNW2Float(NW_T0, 0)
                    local seq, debut, boucle
                    local v = vb:Length2D()
                    if impose ~= "" and CurTime() - t0 < Duree(D, impose) then
                        seq, debut, boucle = impose, t0, false
                    else
                        local L = D.loco
                        local enCourse = m.loco == L.course or m.loco == L.course_debut
                        local seuil = L.seuils and (enCourse and L.seuils[1] or L.seuils[2]) or 60
                        local voulu = v > seuil and L.course or ((m.loco == L.course or m.loco == L.course_fin) and L.course_fin or L.idle)
                        if voulu == L.course_fin and m.loco == L.course_fin and CurTime() - (m.locoT0 or 0) >= Duree(D, L.course_fin) then voulu = L.idle end

                        if L.course_debut and voulu == L.course and m.loco ~= L.course then
                            if m.loco ~= L.course_debut or CurTime() - (m.locoT0 or 0) < Duree(D, L.course_debut) then voulu = L.course_debut end
                        end
                        if voulu ~= m.loco then m.loco, m.locoT0 = voulu, CurTime() end
                        seq, debut, boucle = m.loco, m.locoT0, (m.loco ~= L.course_fin and m.loco ~= L.course_debut)
                    end

                    local cyc = Animer(m, D, cs, seq, debut, boucle, v, ft)

                    if D.SurModeleClient then D.SurModeleClient(ply, m, cs, seq, cyc) end

                    local a = D.actions[seq]
                    local tt = CurTime() - debut
                    local actif = false

                    local TC = D.trainee and D.trainee.coups
                    if TC then
                        local c = TC[seq]
                        if c and m.traineeCoup ~= debut and tt >= c[2] and tt < c[2] + 0.2 then
                            m.traineeCoup = debut
                            local p = CreateParticleSystem(cs, c[1], PATTACH_ABSORIGIN_FOLLOW, 0, vector_origin)
                            if p and p:IsValid() then p:SetControlPoint(1, Vector(ech, 0, 0)) end
                        end
                    elseif a and a.touches and D.trainee then
                        for _, w in ipairs(a.touches) do
                            if tt >= w[1] - 0.18 and tt <= w[1] + w[2] + 0.06 then actif = true end
                        end
                    end
                    if actif and not (m.trainee and m.trainee:IsValid()) then
                        local T = D.trainee
                        local ia, ib = cs:LookupAttachment(T.a), cs:LookupAttachment(T.b)
                        if ia and ia > 0 and ib and ib > 0 then
                            local p = CreateParticleSystem(cs, T.systeme, PATTACH_POINT_FOLLOW, ib, vector_origin)
                            if p and p:IsValid() then
                                p:AddControlPoint(2, cs, PATTACH_POINT_FOLLOW, ia)
                                p:SetControlPoint(1, Vector(ech, 0, 0))
                                m.trainee = p
                            end
                        end
                    elseif not actif and m.trainee then
                        if m.trainee:IsValid() then m.trainee:StopEmission() end
                        m.trainee = nil
                    end

                    local TR = D.tranchant
                    if TR then
                        local id = cs:LookupAttachment(TR.attache)
                        local x = id and id > 0 and cs:GetAttachment(id)
                        local pointe = x and x.Pos
                        local dep = TR.coups[seq]
                        if pointe and dep and m.tranchantCoup ~= debut and tt >= dep and tt < dep + 0.2 and m.pointePrec then
                            m.tranchantCoup = debut
                            local p = CreateParticleSystemNoEntity(TR.systeme, pointe, Angle(0, m.lacet, 0))
                            if p and p:IsValid() then
                                p:SetControlPoint(0, m.pointePrec)
                                p:SetControlPoint(1, pointe)
                                m.tranchants = m.tranchants or {}
                                m.tranchants[#m.tranchants + 1] = { fx = p, suit = CurTime() + TR.suivi, fin = CurTime() + TR.vie }
                            end
                        end
                        if m.tranchants then
                            for i = #m.tranchants, 1, -1 do
                                local t = m.tranchants[i]
                                if CurTime() >= t.fin or not t.fx:IsValid() then
                                    if t.fx:IsValid() then t.fx:StopEmissionAndDestroyImmediately() end
                                    table.remove(m.tranchants, i)
                                elseif CurTime() <= t.suit and pointe then
                                    t.fx:SetControlPoint(1, pointe)
                                end
                            end
                        end
                        m.pointePrec = pointe
                    end

                    local cav = Cavalier(ply, m)
                    if IsValid(cav) then
                        local pos, lac
                        local tr = D.crane and D.trajets and D.trajets[seq]
                        if tr then

                            local f = boucle and ((cyc * #tr) % #tr) or math.Clamp(cyc * Duree(D, seq) * 30, 0, #tr - 1)
                            local a0 = math.floor(f)
                            local a1 = boucle and ((a0 + 1) % #tr) or math.min(a0 + 1, #tr - 1)
                            local r0, r1, k = tr[a0 + 1], tr[a1 + 1], f - math.floor(f)
                            local function P(col) return Vector(Lerp(k, r0[col], r1[col]), Lerp(k, r0[col + 1], r1[col + 1]), Lerp(k, r0[col + 2], r1[col + 2])) end
                            local cr = P(D.crane)
                            local b = D.regard and (P(D.regard) - cr)

                            if D.fondu then
                                local fd = m.fondu and m.fondu.cav
                                if fd then
                                    local a = PoidsFondu(m)
                                    cr = LerpVector(a, fd[1], cr)
                                    if b and fd[2] then b = LerpVector(a, fd[2], b) end
                                end
                                m.cavLocal = { cr, b }
                            end
                            pos = cs:LocalToWorld(cr * ech)
                            if b then
                                lac = m.lacet + math.deg(math.atan2(b.y, b.x))
                            end
                        else
                            cs:SetupBones()
                            for _, nom in ipairs(D.selles or { D.selle or "selle" }) do
                                local id = cs:LookupAttachment(nom)
                                local x = id and id > 0 and cs:GetAttachment(id)
                                if x and (not pos or x.Pos.z > pos.z) then pos = x.Pos end
                            end
                        end

                        if pos and E.CavalierPoser and E.CavalierPoser(ply, m, cav, seq, cyc, boucle) then
                            m.selle = cav:GetPos()
                        elseif pos then
                            if D.selle_z and D.selle_z ~= 0 then pos.z = pos.z + D.selle_z * ech end
                            cav:SetPos(pos)
                            m.angCav = m.angCav or Angle()
                            m.angCav.y = lac or m.lacet
                            cav:SetAngles(m.angCav)
                            cav:SetCycle((CurTime() * 0.5) % 1)
                            m.selle = pos
                            GreffesCavalier(ply, m, cav)
                        end
                    end
                end
            elseif m then
                Retirer(ply)
                Boite(ply, m.D, false)
            end
    end

    local cvDebug = CreateClientConVar("ark_invoc_debug", "0", false, false)
    hook.Add("PostDrawTranslucentRenderables", "ArkInv_Debug", function()
        if not cvDebug:GetBool() then return end
        for ply, m in pairs(etats) do
            if IsValid(m.cs) then
                local b = m.cs:LookupBone(m.D.os_tete or "head")
                local p = b and m.cs:GetBonePosition(b)
                if p then render.DrawWireframeSphere(p, 18 * (m.ech or 1), 10, 10, Color(255, 40, 40), false) end
            end
            if IsValid(m.cav) then render.DrawWireframeSphere(m.cav:GetPos(), 10, 10, 10, Color(40, 255, 60), false) end
        end
    end)

    hook.Add("PrePlayerDraw", "ArkInv_Cache", function(ply)
        local m = etats[ply]
        if m and IsValid(m.cav) and m.selle then return true end
    end)

    function E.InvocVue(ply, ang, fov)
        local D = DefDe(ply)
        if not D then return end
        local e = ply:GetNW2Float(NW_ECH, 1)
        local cam = D.camera
        -- report-bug #23 (Kanban absent), 22/12 : « ce que je vivais avec le crapaud, tu vois des petites fourmis ». Le recul
        -- et la hauteur de la camera suivent le reglage « Distance » du joueur (Echap > Camera, cl_ark_camera.lua) quand il
        -- la veut plus pres (0,6 a 1). Le cadrage choisi pour chaque bete (Gamabunta, Katsuyu : reculees le 29/10) ne
        -- change pas au reglage d'origine, et plus loin que 1 ne l'eloigne pas, comme les formes geantes de la camera de jeu.
        local reglage = ARK_CAM_REGLAGES and ARK_CAM_REGLAGES.Distance and tonumber(ARK_CAM_REGLAGES.Distance()) or 1
        local k = math.min(reglage, 1)
        local centre = ply:GetPos() + Vector(0, 0, cam.haut * e)
        local voulu = centre - ang:Forward() * cam.recul * e * k + Vector(0, 0, cam.dessus * e * k)
        local tr = util.TraceHull({ start = centre, endpos = voulu, mins = Vector(-8, -8, -8), maxs = Vector(8, 8, 8), mask = MASK_SOLID_BRUSHONLY })
        return { origin = tr.HitPos, angles = ang, fov = fov, drawviewer = true }
    end
    hook.Add("CalcView", "ArkInv_Camera", function(ply, pos, ang, fov)
        if E.InvocCameraBanc or ply ~= LocalPlayer() then return end
        if DefDe(ply) then return E.InvocVue(ply, ang, fov) end
    end)
    hook.Add("ShouldDrawLocalPlayer", "ArkInv_Camera", function(ply) if DefDe(ply) then return true end end)

    -- 12/12/2026 : BARRE DE VIE au-dessus de la tete de la bete (D.barre_pv = { nom, couleur = {r, g, b} }), pour tous a
    -- moins de 7000 u, et pour le pilote. Couleurs posees une fois, aucune allocation par image.
    local C_NOIR, C_FOND, C_REFLET = Color(0, 0, 0, 200), Color(20, 20, 20, 220), Color(255, 255, 255, 50)
    local couleurs = {}
    local UP = Vector(0, 0, 1)
    hook.Add("PostDrawTranslucentRenderables", "ArkInv_PvTete", function(profondeur, ciel, ciel3d)
        if profondeur or ciel or ciel3d or not next(etats) then return end
        local oeil = EyePos()
        for ply, m in pairs(etats) do
            local B = m.D and m.D.barre_pv
            local cs = m.cs
            if B and IsValid(ply) and IsValid(cs) then
                local maxi = ply:GetNW2Int(NW_PVMAX, 0)
                if maxi > 0 then
                    if m.osTete == nil then m.osTete = cs:LookupBone(m.D.os_tete or "") or false end
                    local pos = m.osTete and cs:GetBonePosition(m.osTete) or cs:GetPos()
                    local haut = pos + UP * (90 * (m.ech or 1))
                    if oeil:DistToSqr(haut) < 7000 * 7000 then
                        local col = couleurs[m.D]
                        if not col then
                            local c = B.couleur or { 120, 200, 120 }
                            col = Color(c[1], c[2], c[3], 240)
                            couleurs[m.D] = col
                        end
                        local f = math.Clamp(ply:GetNW2Int(NW_PV, 0) / maxi, 0, 1)
                        local ang = EyeAngles()
                        ang:RotateAroundAxis(ang:Right(), 90)
                        ang:RotateAroundAxis(ang:Up(), -90)
                        cam.Start3D2D(haut, ang, 0.6 * math.sqrt(m.ech or 1))
                            local w, h = 300, 18
                            surface.SetDrawColor(C_NOIR)
                            surface.DrawRect(-w / 2 - 3, -h / 2 - 3, w + 6, h + 6)
                            surface.SetDrawColor(C_FOND)
                            surface.DrawRect(-w / 2, -h / 2, w, h)
                            surface.SetDrawColor(col)
                            surface.DrawRect(-w / 2, -h / 2, w * f, h)
                            surface.SetDrawColor(C_REFLET)
                            surface.DrawRect(-w / 2, -h / 2, w * f, 5)
                            draw.SimpleTextOutlined(B.nom or "", "ArkUI_BodyB", 0, -h - 6, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2, C_NOIR)
                        cam.End3D2D()
                    end
                end
            end
        end
    end)
end

-- LES CLICS DU PILOTE. Lancee depuis la barre de jutsus, la technique n'a pas d'arme a elle : les clics
-- du joueur iraient a l'arme qu'il tient. On les lit ici, dans la commande du joueur (StartCommand
-- tourne cote serveur pour chaque commande recue, et cote client pour la prediction), et on les RETIRE
-- de la commande : l'arme en main ne frappe pas. Cote serveur, un front montant de clic gauche/droit
-- devient l'action de la forme (combo, boule d'acide...). Aucun message reseau : c'est la commande
-- du joueur elle-meme, deja authentifiee par le moteur.
--
-- LES CLICS VOYAGENT DANS DEUX TOUCHES INUTILISEES (29/10/2026 : « Gamabunta et Katsuyu ne frappent
-- pas, ni en M1 ni en coup special »). Cote client, StartCommand ne tourne PAS seulement pour la
-- prediction : il modifie la commande AVANT son envoi. Retirer les clics ici les effacait donc pour
-- le serveur, qui ne voyait jamais un seul clic : aucune action, aucune animation, aucun degat, depuis
-- le premier jour. Le client les deplace dans IN_BULLRUSH (gauche) et IN_GRENADE1 (droit) -- l'arme en
-- main ne les voit pas -- et le serveur les lit la (meme parade que le phenix du Komyoton).
local CLICS = bit.bor(IN_ATTACK, IN_ATTACK2)
local RELAIS = bit.bor(IN_BULLRUSH, IN_GRENADE1)
hook.Add("StartCommand", "ArkInv_Clics", function(ply, cmd)
    if SERVER and not ON[ply] then return end
    if not ply:GetNW2Bool(NW_ON, false) then
        if SERVER then
            if ply.ArkInv_Boutons then ply.ArkInv_Boutons = nil end
            ON[ply] = nil
        end
        return
    end
    local b = cmd:GetButtons()
    if CLIENT then
        if bit.band(b, CLICS) ~= 0 then
            local n = bit.band(b, bit.bnot(CLICS))
            if bit.band(b, IN_ATTACK) ~= 0 then n = bit.bor(n, IN_BULLRUSH) end
            if bit.band(b, IN_ATTACK2) ~= 0 then n = bit.bor(n, IN_GRENADE1) end
            cmd:SetButtons(n)
        end
        return
    end
    do
        -- clic gauche / droit, qu'il arrive en clair ou par le relais
        local etat = 0
        if bit.band(b, bit.bor(IN_ATTACK, IN_BULLRUSH)) ~= 0 then etat = bit.bor(etat, IN_ATTACK) end
        if bit.band(b, bit.bor(IN_ATTACK2, IN_GRENADE1)) ~= 0 then etat = bit.bor(etat, IN_ATTACK2) end
        local avant = ply.ArkInv_Boutons or 0
        ply.ArkInv_Boutons = etat
        local nouveaux = bit.band(etat, bit.bnot(avant))
        if bit.band(nouveaux, CLICS) ~= 0 then
            local c = ply[E.PREFIXE]
            local def = c and not c.fini and c.pilote and E.Techniques[c.code]
            if def and def.Action then
                if bit.band(nouveaux, IN_ATTACK) ~= 0 then def.Action(c, "primaire") end
                if bit.band(nouveaux, IN_ATTACK2) ~= 0 and not c.fini then def.Action(c, "secondaire") end
            end
        end
    end
    local tous = bit.bor(CLICS, RELAIS)
    if bit.band(b, tous) ~= 0 then cmd:SetButtons(bit.band(b, bit.bnot(tous))) end
end)

hook.Add("ShouldCollide", "ArkInv_Traverse", function(a, b)
    if SERVER and not ON[a] and not ON[b] then return end
    local pa = IsValid(a) and a:IsPlayer() and EnForme(a)
    local pb = IsValid(b) and b:IsPlayer() and EnForme(b)
    if (pa and IsValid(b) and (b:IsPlayer() or b:IsNPC() or b:IsNextBot())) or (pb and IsValid(a) and (a:IsPlayer() or a:IsNPC() or a:IsNextBot())) then
        return false
    end
end)
hook.Add("SetupMove", "ArkInv_Mouvement", function(ply, mv)
    if SERVER and not ON[ply] then return end
    local D = DefDe(ply)
    if not D then return end
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    local e = ply:GetNW2Float(NW_ECH, 1)
    local vitesse = VitesseDe(ply, D) * e
    mv:SetMaxClientSpeed(vitesse)
    mv:SetMaxSpeed(vitesse)
    local sq, t0 = ply:GetNW2String(NW_SEQ, ""), ply:GetNW2Float(NW_T0, 0)
    local a = D.actions[sq]
    if not a or CurTime() - t0 >= Duree(D, sq) then return end
    local ta = CurTime() - t0

    if a.elan and ta >= a.elan[1] and ta <= a.elan[2] then
        local l = ply:GetNW2Float(NW_LACET, LIBRE)
        local f = Angle(0, l ~= LIBRE and l or ply:EyeAngles().y, 0):Forward() * (a.elan[3] * e)
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
        mv:SetVelocity(Vector(f.x, f.y, math.min(mv:GetVelocity().z, 0)))
        return
    end
    if a.gel then
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

local function Pos3(t, i) return Vector(t[i], t[i + 1], t[i + 2]) end

local S = {}
E.Invoc = S
local Pas

if SERVER then

    local function JournalCombat(c, fmt, ...)
        if not (E.DebugActif and E.DebugActif()) then return end
        local s = string.format(fmt, ...)
        c:Journal("%s", s)
        hook.Run("ArkErm_Debug", c.code .. " " .. s)
    end

    function S.Trajet(c, seq, t, col)
        local tr = c.D.trajets and c.D.trajets[seq]
        if not tr then return nil end
        local f = math.Clamp(t * 30, 0, #tr - 1)
        local a, b = math.floor(f), math.min(math.floor(f) + 1, #tr - 1)
        local v = LerpVector(f - a, Pos3(tr[a + 1], col), Pos3(tr[b + 1], col)) * c.ech
        v:Rotate(Angle(0, c.lacet, 0))
        return c.ply:GetPos() + v
    end
    local function DistSegment(p, a, b)
        local ab = b - a
        local l2 = ab:LengthSqr()
        local t = l2 > 0 and math.Clamp((p - a):Dot(ab) / l2, 0, 1) or 0
        return p:Distance(a + ab * t)
    end

    function S.Frapper(c, e, dmg, cle, beat, depuis)
        local deja = c.cumul[e] or 0
        local d = math.min(dmg, c.cfg.plafond - deja)
        if d <= 0 then return false end
        if c:Toucher(e, { degats = d, cle = cle, recul = 0, haut = 0, depuis = depuis, reaction = beat }) then
            c.cumul[e] = deja + d
            return true
        end
        return false
    end
    function S.Zone(c, centre, rayon, dmg, cle, beat)
        local n = 0
        for _, e in ipairs(c:Cibles(centre + Vector(0, 0, 40), rayon)) do
            if S.Frapper(c, e, dmg, cle, beat, centre) then n = n + 1 end
        end
        return n
    end
    function S.Sol(pos, filtre)
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 200), endpos = pos - Vector(0, 0, 2000), filter = filtre, mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or pos
    end

    function S.ImpactSol(c, pos, rayon, dmg, cle, beat, cp1, sansFx)
        local p = S.Sol(pos, { c.ply })
        if c.D.fx.impact and not sansFx then c:Fx(c.D.fx.impact, { pos = p, duree = 2.0, libre = true, cp1 = cp1 }) end
        if dmg and dmg > 0 then c:Journal("impact %s : %d touche(s)", cle, S.Zone(c, p, rayon * c.ech, dmg, cle, beat)) end
        return p
    end
    local function Diffuser(c)
        local ply = c.ply
        ply:SetNW2String(NW_SEQ, c.action and c.action.seq or "")
        ply:SetNW2Float(NW_T0, c.action and c.action.t0 or 0)
        ply:SetNW2Float(NW_LACET, (c.action and c.action.lacet) or LIBRE)
    end
    S.Diffuser = Diffuser

    local function PointModele(tr, t, col)
        local f = math.Clamp(t * 30, 0, #tr - 1)
        local a, b = math.floor(f), math.min(math.floor(f) + 1, #tr - 1)
        return LerpVector(f - a, Pos3(tr[a + 1], col), Pos3(tr[b + 1], col))
    end
    local function Fenetres(D, seq)
        D._fen = D._fen or {}
        if D._fen[seq] ~= nil then return D._fen[seq] end
        local def, tr = D.actions[seq], D.trajets and D.trajets[seq]
        local seg = def and (def.segment or D.segment)
        local out = false
        if def and tr and seg then
            out = { w = {} }
            for k, w in ipairs(def.touches or {}) do
                local tc, best = w[1] + w[2] * 0.5, nil
                if D.contact_auto ~= false then
                    local t = math.max(0, w[1] - 0.15)
                    while t <= w[1] + w[2] + 0.05 do
                        local p = PointModele(tr, t, seg[2])
                        local sc = math.abs(math.deg(math.atan2(p.y, p.x))) + (p.x > 0 and 0 or 180) + (p.z > -20 and 0 or 90)
                        if not best or sc < best then best, tc = sc, t end
                        t = t + 1 / 30
                    end
                end

                local bas = false
                if def.touche_point_bas then
                    local fin_scan = math.min(w[1] + w[2] + 0.25, def.action or (#tr - 1) / 30, (#tr - 1) / 30)
                    local t, zmin = math.max(0, w[1] - 0.35), nil
                    while t <= fin_scan do
                        local p = PointModele(tr, t, seg[2])
                        if p.x > 0 and math.abs(math.deg(math.atan2(p.y, p.x))) < 70 and (not zmin or p.z < zmin) then zmin, tc = p.z, t end
                        t = t + 1 / 30
                    end
                    bas = zmin ~= nil
                end
                local pm = LerpVector(def.contact or 0.7, PointModele(tr, tc, seg[1]), PointModele(tr, tc, seg[2]))
                out.w[k] = { tc = tc, debut = bas and (tc - 0.08) or math.min(w[1] - 0.10, tc - 0.10),
                             fin = bas and (tc + 0.08) or math.max(w[1] + w[2] + 0.02, tc + 0.06), point_bas = bas,
                             theta = math.deg(math.atan2(pm.y, pm.x)), r = math.sqrt(pm.x * pm.x + pm.y * pm.y) }
            end
            if out.w[1] then
                out.theta, out.r = out.w[1].theta, out.w[1].r
            elseif def.impact then
                local p = PointModele(tr, def.impact, seg[2])
                out.theta, out.r = math.deg(math.atan2(p.y, p.x)), math.sqrt(p.x * p.x + p.y * p.y)
            end
        end
        D._fen[seq] = out
        return out
    end
    S.Fenetres = Fenetres

    function S.LacetVise(c, seq)
        local D, ply = c.D, c.ply
        local vise = ply:EyeAngles().y
        local F = Fenetres(D, seq)
        local theta = (F and F.theta) or 0
        if D.auto_visee == false then return vise end

        local V = D.visee and D.visee[seq]
        local r = ((F and F.r) or 600) * c.ech
        -- la fiche (panel) d'abord : cone_visee et theta_max s'y reglent par niveau
        local cone = (V and V.cone) or c.cfg.cone_visee or D.cone_visee or 75
        local portee = V and V.portee and V.portee * c.ech or (r + 450 * c.ech)
        local o = ply:GetPos()
        local mieux, score
        for _, e in ipairs(c:Cibles(o + Vector(0, 0, 40), portee)) do
            local v = e:GetPos() - o
            local psi = v:Angle().y
            local d = math.abs(math.AngleDifference(psi, vise))
            if d <= cone then
                local s = V and V.portee and d or (d + 25 * math.abs(v:Length2D() - r) / math.max(r, 1))
                if not score or s < score then mieux, score = { e = e, psi = psi, dist = v:Length2D() }, s end
            end
        end
        c.viseeCible = mieux and mieux.e or nil
        local base = mieux and mieux.psi or vise

        local tm = c.cfg.theta_max or D.theta_max or 60
        local lac = base - math.Clamp(theta, -tm, tm)
        JournalCombat(c, "visee %s : %s ecart %.0f deg dist %.0f, contact theta %.0f r %.0f -> lacet %.0f (visee %.0f)", seq,
            mieux and tostring(mieux.e) or "aucune cible", mieux and math.AngleDifference(mieux.psi, vise) or 0,
            mieux and mieux.dist or 0, theta, r, lac, vise)
        return lac
    end
    function S.Jouer(c, seq, o)
        o = o or {}
        local t = CurTime()
        c.viseeCible = nil
        local precedente = c.action
        c.action = { seq = seq, t0 = t, fin = t + Duree(c.D, seq), lacet = o.viser and S.LacetVise(c, seq) or o.lacet,
                     impact = false, tir = false, sons = 1 }
        c.action.cible = c.viseeCible
        c.action.enchaine = precedente ~= nil and precedente.seq ~= seq

        Diffuser(c)
        c:Journal("action %s (%.2f s)", seq, Duree(c.D, seq))
    end
    -- COUPER UN COMBO (29/10/2026) : un coup du combo (ou la reception d'un saut) s'interrompt a tout
    -- moment par le coup special ou par un saut. Le fondu de la bete (D.fondu) part de la pose en
    -- cours : la coupure est lisse. Le special lui-meme, l'apparition et la mort ne se coupent pas.
    function S.Annulable(D, a)
        if not a then return true end
        for _, s in ipairs(D.combo or {}) do if a.seq == s then return true end end
        return D.sauts ~= nil and a.seq == D.sauts.reception
    end
    local function FinAction(c)
        local a = c.action
        c.action = nil
        local def = a and c.D.actions[a.seq]
        if def and def.suite then S.Jouer(c, def.suite, { lacet = a.lacet }) return end
        Diffuser(c)
    end

    local function TesterSegment(c, a, def, t, k)
        local D = c.D
        local seg = def.segment or D.segment
        local pas = {}
        local t0 = a.lastT or (t - FrameTime())
        for i = 0, 3 do
            local ti = Lerp(i / 3, t0, t)
            pas[#pas + 1] = { S.Trajet(c, a.seq, ti, seg[1]), S.Trajet(c, a.seq, ti, seg[2]) }
        end
        if not pas[1][1] then return end
        -- la fiche (panel, cle rayon_<sequence>) avant le rayon propre a la sequence
        local r = (c.cfg["rayon_" .. a.seq] or def.rayon or c.cfg.rayon_segment) * c.ech
        local milieu = (pas[#pas][1] + pas[#pas][2]) * 0.5
        local portee = pas[#pas][1]:Distance(pas[#pas][2]) * 0.5 + r + 200 * c.ech

        local cle = a.seq .. "_" .. (def.une_touche and 1 or k) .. "_" .. math.floor(a.t0 * 100)
        -- Reglages de la fiche (panel) avant ceux de la definition.
        local pvRegle = c.cfg.portee_verticale or D.portee_verticale
        local contactCorps = c.cfg.contact_corps or D.contact_corps
        -- LE RELIEF (18/11/2026, Grand Aoda). La trajectoire des os est jouee sur le plan du
        -- pilote : sur une pente, la tete mord le sol a la hauteur des pieds du pilote, pas a
        -- celle de la cible. Un ecart de hauteur pilote / cible jusqu'a `relief` (x echelle) est
        -- donc pris pour du terrain et retire avant les tests de hauteur. 0 = comme avant.
        local relief = (tonumber(c.cfg.relief or D.relief) or 0) * c.ech
        local oz = c.ply:GetPos().z
        local cibles = c:Cibles(milieu, portee)
        -- 12/12/2026 (Toshi : « s'ils sont colles a toi tu peux rien faire ») : les cibles n'etaient cherchees qu'autour
        -- de la tete ; une cible collee au flanc ou derriere le pilote n'etait jamais testee par contact_corps.
        if contactCorps and D.boite then
            local vus = {}
            for _, e in ipairs(cibles) do vus[e] = true end
            for _, e in ipairs(c:Cibles(c.ply:GetPos() + Vector(0, 0, 40), D.boite.r * c.ech + contactCorps + 40)) do
                if not vus[e] then cibles[#cibles + 1] = e end
            end
        end
        for _, e in ipairs(cibles) do
            if not c.touches[cle .. "_" .. e:EntIndex()] then
                local c0 = e:GetPos()
                if relief > 0 then c0.z = c0.z - math.Clamp(c0.z - oz, -relief, relief) end
                local ok = false
                for _, s in ipairs(pas) do
                    local haut = math.max(s[1].z, s[2].z)

                    local bas_ok = true
                    if pvRegle then
                        local ax, ay = s[2].x - s[1].x, s[2].y - s[1].y
                        local l2 = ax * ax + ay * ay
                        local u = l2 > 0 and math.Clamp(((c0.x - s[1].x) * ax + (c0.y - s[1].y) * ay) / l2, 0, 1) or 0
                        local zq = s[1].z + u * (s[2].z - s[1].z)

                        if def.touche_pointe then zq = s[2].z end
                        local pv = pvRegle * c.ech
                        bas_ok = zq <= c0.z + 72 * c.ech + pv and zq >= c0.z - pv
                    end
                    if bas_ok and haut >= c0.z - 40 and DistSegment(c0, Vector(s[1].x, s[1].y, c0.z), Vector(s[2].x, s[2].y, c0.z)) <= r then
                        ok = true
                        JournalCombat(c, "touche %s %d t %.3f : bas du segment %.0f u au-dessus des pieds, %.0f u a l'horizontale, pointe a %.0f u du centre, pointe z %.0f (CurTime %.3f)", a.seq, k, t,
                            math.min(s[1].z, s[2].z) - c0.z, DistSegment(c0, Vector(s[1].x, s[1].y, c0.z), Vector(s[2].x, s[2].y, c0.z)), s[2]:Distance(e:WorldSpaceCenter()), s[2].z - c.ply:GetPos().z, CurTime())
                        break
                    end
                end
                -- CIBLE COLLEE A LA BETE OU DESSOUS : la lame passe au-dessus d'elle.
                -- Les joueurs se traversent : un ennemi au contact n'etait jamais
                -- touche (report #38). Seulement si la bete le declare (contact_corps).
                if not ok and contactCorps and D.boite then
                    local o, rc = c.ply:GetPos(), D.boite.r * c.ech + contactCorps
                    ok = (c0 - o):Length2DSqr() <= rc * rc and math.abs(c0.z - o.z) <= D.boite.h * c.ech
                end
                if ok then
                    local dmg = c.cfg.degats[def.degats or a.seq] or 60
                    if S.Frapper(c, e, dmg, cle, def.beat, c.ply:GetPos()) then
                        local dir = (pas[#pas][2] - pas[1][2]):GetNormalized()
                        if D.SurTouche then D.SurTouche(c, e, a.seq, k, dir) end
                    end
                end
            end
        end
    end

    local function PostFX(c, seq, def)
        local P = ARK_POSTFX
        if not (P and P.Declencher) then return end
        local D, ply = c.D, c.ply

        local col = D.postfx_couleur or (E.INVOC_POSTFX_COULEUR and E.INVOC_POSTFX_COULEUR[D.code])
        local ok, err = pcall(function()
            if D.apparition and seq == D.apparition.seq then
                P.Declencher("atterrissage_geant", S.Sol(ply:GetPos(), { ply }), 3000, ply, { couleur = col })
            elseif D.sauts and (seq == D.sauts.reception or seq == D.sauts.sur_place or seq == D.sauts.avant) then
                P.Declencher("atterrissage_geant", S.Sol(ply:GetPos(), { ply }), 2600, ply, { force = 0.7, couleur = col })
            else
                local T = E.INVOC_POSTFX_COUPS and E.INVOC_POSTFX_COUPS[D.code]
                local f = (D.postfx_coups and D.postfx_coups[seq]) or (T and T[seq])
                if f then
                    local seg = def.segment or D.segment

                    local colonne = (seg and seg[2]) or D.regard or D.crane
                    local p = (colonne and S.Trajet(c, seq, def.impact or 0, colonne)) or ply:GetPos()
                    P.Declencher("atterrissage_geant", S.Sol(p, { ply }), 2500, ply, { force = f, couleur = col })
                end
            end
        end)
        if not ok then c:Journal("postfx : %s", tostring(err)) end
    end

    local function CouleurPFX(D) return D.postfx_couleur or (E.INVOC_POSTFX_COULEUR and E.INVOC_POSTFX_COULEUR[D.code]) end
    local function PostFXPas(c)
        local P = ARK_POSTFX
        local T = P and P.Declencher and E.INVOC_POSTFX_PAS and E.INVOC_POSTFX_PAS[c.D.code]
        if T then pcall(P.Declencher, "pas_geant", c.ply:GetPos(), 1800, c.ply, { force = T.force, couleur = CouleurPFX(c.D) }) end
    end
    local function PostFXCoup(c, seq, pt)
        local P = ARK_POSTFX
        local f = P and P.Declencher and (c.D.postfx_coup or (E.INVOC_POSTFX_COUP and E.INVOC_POSTFX_COUP[c.D.code]))
        if not f then return end
        local lourds = c.D.postfx_coups or (E.INVOC_POSTFX_COUPS and E.INVOC_POSTFX_COUPS[c.D.code])
        if lourds and lourds[seq] then return end
        pcall(P.Declencher, "coup_geant", pt, 2200, c.ply, { force = f, couleur = CouleurPFX(c.D) })
    end

    -- 12/12/2026 : position d'un os de la bete au temps present (action en cours, sinon marche / repos en boucle)
    local function PosOs(c, col)
        local a, seq, t = c.action, nil, nil
        if a then
            seq, t = a.seq, CurTime() - a.t0
        else
            local L = c.D.loco or {}
            seq = (IsValid(c.ply) and c.ply:GetVelocity():Length2D() > 60) and L.course or L.idle
            local tr = seq and c.D.trajets and c.D.trajets[seq]
            if not tr then return nil end
            t = CurTime() % math.max(#tr / 30, 0.1)
        end
        return seq and S.Trajet(c, seq, t, col) or nil
    end
    local function CorpsPoser(c)
        if not c.corps then return end
        for i, z in ipairs(c.corps) do
            if IsValid(z.ent) then
                local p = PosOs(c, z.col)
                if p then z.ent:SetPos(p) end
            end
        end
    end
    E.InvCorpsPoser = CorpsPoser

    Pas = function(c)
        local ply, D = c.ply, c.D
        local t = CurTime()
        if c.corps and t >= (c.corpsProchain or 0) then c.corpsProchain = t + 0.05 CorpsPoser(c) end
        c.lacet = Tourner(ply, D, c.lacet, t - (c.dernierPas or t))
        local dt = t - (c.dernierPas or t)
        c.dernierPas = t
        local a = c.action
        if a then
            local def = D.actions[a.seq] or {}
            local ta = t - a.t0
            local sons = D.sons_seq and D.sons_seq[a.seq]
            while sons and sons[a.sons] and ta >= sons[a.sons][1] do
                c:Son(sons[a.sons][2], ply, 95)
                a.sons = a.sons + 1
            end

            local F = Fenetres(D, a.seq)
            for k, w in ipairs(def.touches or {}) do
                local fw = F and F.w[k]
                local deb, fin = fw and fw.debut or (w[1] - 0.10), fw and fw.fin or (w[1] + w[2] + 0.02)

                if fw and D.fenetre_serree and not fw.point_bas then deb, fin = fw.tc - D.fenetre_serree, fw.tc + D.fenetre_serree end

                local masque = fw and fw.point_bas and fw.tc < (D.delai_enchaine or 0) + 0.08
                if a.enchaine and D.delai_enchaine and not masque and ta < D.delai_enchaine then deb = math.max(deb, D.delai_enchaine) end
                if ta >= deb and ta <= fin then TesterSegment(c, a, def, ta, k) end

                a.contacts = a.contacts or {}
                local tm = fw and fw.tc or (w[1] + w[2] * 0.5)
                if a.enchaine and D.delai_enchaine and not (fw and fw.point_bas) then tm = math.max(tm, D.delai_enchaine) end
                if D.SurContact and not a.contacts[k] and ta >= tm then
                    a.contacts[k] = true
                    local seg = def.segment or D.segment
                    local g, p = S.Trajet(c, a.seq, tm, seg[1]), S.Trajet(c, a.seq, tm, seg[2])
                    local p0, p1 = S.Trajet(c, a.seq, tm - 0.05, seg[2]), S.Trajet(c, a.seq, tm + 0.05, seg[2])
                    if g and p then
                        local pt = LerpVector(def.contact or 0.7, g, p)

                        pt.z = math.max(pt.z, ply:GetPos().z + 25 * c.ech)
                        JournalCombat(c, "contact %s %d : t %.2f point %s", a.seq, k, tm, tostring(pt))
                        D.SurContact(c, a.seq, k, pt, (p1 - p0):GetNormalized())
                        PostFXCoup(c, a.seq, pt)
                    end
                end
            end
            a.lastT = ta
            if def.impact and not a.impact and ta >= def.impact then
                a.impact = true
                if D.SurImpact then D.SurImpact(c, a.seq, def) end
                PostFX(c, a.seq, def)
            end
            if def.tir and not a.tir and ta >= def.tir then
                a.tir = true
                if D.SurTir then D.SurTir(c, a.seq, def) end
            end
            if c.suivant and def.action and ta >= def.action then
                local s = c.suivant
                c.suivant = nil
                S.Jouer(c, s, { viser = true })
                return
            end
            if t >= a.fin then
                if a.seq == D.mort then c:Fin("invocation vaincue", true) return end
                FinAction(c)
            end
        else
            local L = D.loco
            if ply:GetVelocity():Length2D() > 60 and L.pas then
                local d = Duree(D, L.course)
                local avant = (c.courseT or 0) % d
                c.courseT = (c.courseT or 0) + dt
                local apres = c.courseT % d
                for _, p in ipairs(L.pas) do
                    if (avant < p and apres >= p) or (apres < avant and (p > avant or p <= apres)) then

                        local snd = L.son_pas
                        if L.sons_pas then c.nPas = (c.nPas or 0) + 1 snd = L.sons_pas[(c.nPas - 1) % #L.sons_pas + 1] end
                        c:Son(snd, ply, L.niveau_pas or 90)
                        local TP = E.INVOC_POSTFX_PAS and E.INVOC_POSTFX_PAS[D.code]
                        if TP and not TP.periode then PostFXPas(c) end
                    end
                end
            else
                c.courseT = 0
            end

            local TP = E.INVOC_POSTFX_PAS and E.INVOC_POSTFX_PAS[D.code]
            if TP and TP.periode and ply:GetVelocity():Length2D() > 60 and t >= (c.pfxPas or 0) then
                c.pfxPas = t + TP.periode
                PostFXPas(c)
            end
        end
    end

    function S.Tirer(c, seq, t, col, o)
        local depart = S.Trajet(c, seq, t, col) or (c.ply:GetPos() + Vector(0, 0, 300 * c.ech))
        local src = c.ply:GetShootPos()
        local tr = util.TraceLine({ start = src, endpos = src + c.ply:GetAimVector() * 8000, filter = c.ply, mask = MASK_SHOT })

        local cible = tr.HitPos + Vector(0, 0, (o.rayon or 0) * 0.9)
        o.lanceur, o.pos, o.dir = c.ply, depart, (cible - depart):GetNormalized()
        local proj = E.Projectile(o)
        if IsValid(proj) then c:Posseder(proj) end
        return proj
    end
end

function E.InvocationPilotable(D)
    D.dossier_sons = D.dossier_sons or D.code
    E.INVOC_PILOTABLES[D.code] = D
    for _, f in ipairs(D.pcf or {}) do game.AddParticles("particles/" .. f .. ".pcf") end
    for _, s in pairs(D.fx or {}) do E.PrecacheSysteme(s) end
    if CLIENT then
        E.Definir(D.code, { nom = D.nom, systemes = {}, modeles = { D.modele }, gel = true, fin_arme = true, niveaux = { [1] = {} } })
        return
    end
    local cvEch = D.echelle_cvar and GetConVar(D.echelle_cvar)
    local function Echelle() return (cvEch and cvEch:GetFloat()) or D.echelle or 1 end
    -- La place pour la forme geante : testee AVANT de prendre chakra et recharge (E.Lancer -> Verifier).
    -- La boite elargie descend d'une marge proportionnelle a sa largeur et se pose sur le point haut du
    -- terrain. Testee a ras du sol, elle mordait toute pente douce : le Grand Aoda (480 u de large) etait
    -- refuse sur presque tout le terrain naturel de la map.
    local function Repos(ply)
        local ech = Echelle()
        local r, h = D.boite.r * ech, D.boite.h * ech
        local o = ply:GetPos()
        local tr = util.TraceHull({ start = o + Vector(0, 0, math.max(4, r * PENTE_MAX)), endpos = o + Vector(0, 0, 4),
            mins = Vector(-r, -r, 0), maxs = Vector(r, r, h), filter = player.GetAll(), mask = MASK_PLAYERSOLID_BRUSHONLY })
        if tr.StartSolid then return nil end
        return tr.HitPos
    end
    local function Place(ply)
        if not ply:IsOnGround() then return false, "pas au sol" end
        if not Repos(ply) then return false, "pas de place" end
        return true
    end
    E.Definir(D.code, {
        nom = D.nom, systemes = {}, sons = D.sons, modeles = { D.modele }, gel = true, fin_arme = true,
        duree_max = 60, commun = D.commun, niveaux = D.niveaux,
        -- la forme geante n'est pas interrompue par un controle : elle en est immunisee (drapeau)
        ignore_cc = D.drapeau ~= nil,
        Verifier = function(ply) return Place(ply) end,

        Lancer = function(ctx)
            local ply, cfg = ctx.ply, ctx.cfg
            local okPlace, motif = Place(ply)
            if not okPlace then ctx:Fin(motif) return end
            local ech = Echelle()
            ctx.D, ctx.ech, ctx.cumul, ctx.lacet, ctx.pv = D, ech, {}, ply:EyeAngles().y, cfg.pv or 1000
            -- Une FORME lancee sur ce moteur (Transformation Crapaud Geant) apporte son drapeau par la config :
            -- immunites des formes insaisissables, mode combat coupe, icone de buff, nettoyage du core. Comme
            -- l'ancienne forme, elle ne tombe pas sur un controle subi.
            local drapeau = cfg.drapeau or D.drapeau
            -- Aucune invocation pilotee ne tombe sur un controle subi (29/10/2026) : elle a sa reserve de
            -- PV pour finir ; un stun sur le pilote ne renvoie pas la bete.
            ctx.ignore_cc = true
            local Ap = D.apparition
            if Ap.anim_lanceur then ctx:Anim(Ap.anim_lanceur, false, Ap.vitesse_lanceur or 1) end
            ctx:Verrouiller(Ap.t_lanceur + 0.3)

            if D.fx.cercle then
                ctx:Apres(math.max(Ap.t_lanceur - 0.43, 0), function(c)
                    c:Fx(D.fx.cercle, { pos = ply:GetPos(), duree = 1.0, libre = true, cp1 = (Ap.fumee_cp or 1) * ech })
                end)
            end
            ctx:Apres(Ap.t_lanceur, function(c)
                local pos = ply:GetPos()
                if D.fx.fumee then c:Fx(D.fx.fumee, { pos = pos + Vector(0, 0, (Ap.fumee_haut or 60) * ech), duree = 2.0, libre = true, cp1 = (Ap.fumee_cp or 1) * ech }) end
                if Ap.son then c:SonPos(Ap.son, pos, 100) end

                if ARK_POSTFX and ARK_POSTFX.Declencher then
                    pcall(ARK_POSTFX.Declencher, "grande_invocation", pos, 3500, ply,
                        { couleur = D.postfx_couleur or (E.INVOC_POSTFX_COULEUR and E.INVOC_POSTFX_COULEUR[D.code]),
                          cine = true })
                end
                ply:SetNW2Float(NW_ECH, ech)
                ply:SetNW2Float(NW_TOURNE, tonumber(cfg.tourne) or 0)
                ply:SetNW2Float(NW_TOURNE_COUP, tonumber(cfg.tourne_coup) or 0)
                ply:SetNW2Float(NW_VITESSE, tonumber(cfg.vitesse) or 0)
                ply:SetNW2Float(NW_FIN, CurTime() + (tonumber(cfg.duree) or 60) + FIN_MARGE)
                ply:SetNW2String(NW_CODE, D.code)
                ON[ply] = true
                ply:SetNW2Bool(NW_ON, true)
                if drapeau then
                    ply:SetNWBool(drapeau, true)
                    c.drapeau = drapeau
                    if ARK_TransformLockCombat then ARK_TransformLockCombat(ply) end
                end
                -- jauge de la reserve (HUD de la forme) : cfg.jauge = prefixe des deux NWInt _PV / _PVMax
                if cfg.jauge then
                    ply:SetNWInt(cfg.jauge .. "_PVMax", math.floor(c.pv))
                    ply:SetNWInt(cfg.jauge .. "_PV", math.floor(c.pv))
                end
                -- posee au repos de la boite (point haut du terrain sous elle) : au ras du sol, sur une pente,
                -- la boite elargie mordait le terrain du cote haut et le pilote restait fige
                local repos = Repos(ply)
                Boite(ply, D, true, ech)
                ply:SetPos(repos and (repos + Vector(0, 0, 1)) or (pos + Vector(0, 0, 4)))
                c.vue = { ply:GetViewOffset(), ply:GetViewOffsetDucked(), ply:GetStepSize(), ply:GetWalkSpeed(), ply:GetRunSpeed() }
                ply:SetViewOffset(Vector(0, 0, D.vue_h * ech))
                ply:SetViewOffsetDucked(Vector(0, 0, D.vue_h * ech))
                ply:SetStepSize(90 * ech)
                local vitesse = VitesseDe(ply, D) * ech
                ply:SetWalkSpeed(vitesse)
                ply:SetRunSpeed(vitesse)
                S.Jouer(c, Ap.seq, { lacet = c.lacet })
                c:StopAnim(0.2)
                c:Geler(false)
                c.pilote = true
                ply:SetNW2Int(NW_PVMAX, math.max(0, math.floor(c.pv or 0)))
                ply:SetNW2Int(NW_PV, math.max(0, math.floor(c.pv or 0)))
                if D.corps_cible then
                    c.corps = {}
                    for _, z in ipairs(D.corps_cible) do
                        local ent = ents.Create("ark_inv_corps_cible")
                        if IsValid(ent) then
                            ent:SetPos(ply:GetPos())
                            ent:SetOwner(ply)
                            ent.ArkInvRayon = (z.r or 60) * ech
                            ent:Spawn()
                            c.corps[#c.corps + 1] = { ent = ent, col = z.col }
                        end
                    end
                    E.InvCorpsPoser(c)
                end
                c:Repeter(0.01, Pas)
                c:Apres(cfg.duree, function(cc) cc:Fin("fin de l'invocation", true) end)
            end)
        end,

        Action = function(ctx, quoi)
            if not ctx.pilote then return end
            if quoi ~= "renvoi" and PiloteEmpeche(ctx.ply) then return end
            local a, cfg = ctx.action, ctx.cfg or {}
            local t = CurTime()
            if a and a.seq == D.mort then return end
            local T = D.techniques or {}
            if quoi == "primaire" then
                if a and T.aerien and D.sauts and (a.seq == D.sauts.sur_place or a.seq == D.sauts.avant) then
                    S.Jouer(ctx, T.aerien, { viser = true })
                    return
                end
                local libre = not a or (D.sauts and a.seq == D.sauts.reception)
                if libre then S.Jouer(ctx, D.combo[1], { viser = true }) return end
                for i, s in ipairs(D.combo) do
                    if a.seq == s and D.combo[i + 1] then
                        local def = D.actions[s]
                        if def.action and t - a.t0 >= def.action then S.Jouer(ctx, D.combo[i + 1], { viser = true }) else ctx.suivant = D.combo[i + 1] end
                        return
                    end
                end
            elseif quoi == "secondaire" or quoi == "lame" or quoi == "recharger" then
                local seq = quoi == "secondaire" and T.secondaire or T.recharger
                if not seq or (a and not S.Annulable(D, a)) then return end
                ctx.rech = ctx.rech or {}
                if t < (ctx.rech[seq] or 0) then return end
                -- la fiche (panel, cle recharge_<sequence>) avant la definition
                ctx.rech[seq] = t + (tonumber(cfg["recharge_" .. seq]) or (D.recharges or {})[seq] or 6)
                ctx.suivant = nil
                S.Jouer(ctx, seq, { viser = true })
            elseif quoi == "saut" then
                if not D.sauts or (a and not S.Annulable(D, a)) or t < (ctx.rSaut or 0) then return end
                ctx.rSaut = t + (tonumber(cfg.recharge_saut) or D.sauts.recharge or 1.2)
                ctx.suivant = nil
                S.Jouer(ctx, ctx.ply:GetVelocity():Length2D() > 60 and D.sauts.avant or D.sauts.sur_place, {})
            elseif quoi == "renvoi" then
                ctx:Fin("renvoi", true)
            end
        end,

        Nettoyer = function(ctx, motif)
            local ply = ctx.ply
            if not IsValid(ply) then return end
            ply:SetNW2Bool(NW_ON, false)
            ply:SetNW2Float(NW_FIN, 0)
            ply:SetNW2Float(NW_TOURNE, 0)
            ply:SetNW2Float(NW_TOURNE_COUP, 0)
            ply:SetNW2Float(NW_VITESSE, 0)
            ply:SetNW2String(NW_SEQ, "")
            ply:SetNW2Float(NW_LACET, LIBRE)
            ply:SetNW2Int(NW_PV, 0)
            ply:SetNW2Int(NW_PVMAX, 0)
            if ctx.corps then
                for _, z in ipairs(ctx.corps) do if IsValid(z.ent) then z.ent:Remove() end end
                ctx.corps = nil
            end
            Boite(ply, D, false)
            if ctx.drapeau then
                local drapeau = isstring(ctx.drapeau) and ctx.drapeau or D.drapeau
                ctx.drapeau = nil
                ply:SetNWBool(drapeau, false)
                if ARK_TransformUnlockCombat then ARK_TransformUnlockCombat(ply) end
            end
            if ctx.cfg and ctx.cfg.jauge then
                ply:SetNWInt(ctx.cfg.jauge .. "_PV", 0)
                ply:SetNWInt(ctx.cfg.jauge .. "_PVMax", 0)
            end
            if ctx.vue then
                ply:SetViewOffset(ctx.vue[1])
                ply:SetViewOffsetDucked(ctx.vue[2])
                ply:SetStepSize(ctx.vue[3])
                ply:SetWalkSpeed(ctx.vue[4])
                ply:SetRunSpeed(ctx.vue[5])
                -- la vitesse reelle est celle du systeme de vitesse du core (couches de ralentis, buffs)
                if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
                local pos = ply:GetPos()
                local f = D.fx.fumee_fin or D.fx.fumee
                if f then E.FxLibre(f, pos + Vector(0, 0, (D.apparition.fumee_haut or 60) * (ctx.ech or 1)), angle_zero, 2.0, (D.apparition.fumee_cp or 1) * (ctx.ech or 1)) end
                if D.SurRenvoi then pcall(D.SurRenvoi, ctx, pos) end
                if D.apparition.son then
                    sound.Play(E.CheminSon(D.code, D.apparition.son), pos, 100, 100, 1)
                    hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), E.CheminSon(D.code, D.apparition.son), "jouer")
                end
            end
        end,
    })
end

if not SERVER then return end

hook.Add("KeyPress", "ArkInv_Touches", function(ply, key)
    local c = ply[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.INVOC_PILOTABLES[c.code] then return end
    local def = E.Techniques[c.code]
    if key == IN_RELOAD then def.Action(c, "recharger")
    elseif key == IN_JUMP then def.Action(c, "saut")
    elseif key == IN_USE then def.Action(c, "renvoi") end
end)

-- LA RESERVE DE LA FORME GEANTE. Tant que le pilote est en selle, les degats qu'il recoit sont pris
-- sur la reserve de l'invocation (cfg.pv) ; a zero, elle s'effondre (sequence de mort) et la technique
-- prend fin. Deux chemins de degats sur ce serveur :
--  - les jutsus (CombatDamage:Apply) n'atteignent jamais EntityTakeDamage : ils passent par
--    ARK_PreDamageAbsorb, qui n'accepte que l'annulation (true) ;
--  - les degats natifs passent par EntityTakeDamage ET par ARK_PreDamageAbsorb (sv_hp.lua).
-- Le dmginfo est mis a 0 des qu'il est compte : l'autre chemin le voit nul et ne recompte rien.
local function Encaisser(c, montant)
    -- resistance de la forme (cfg.resistance, fraction plafonnee a 90 %) : reduit ce que la reserve paie
    local res = math.Clamp(tonumber(c.cfg and c.cfg.resistance) or 0, 0, 0.9)
    if res > 0 then montant = math.floor(montant * (1 - res)) end
    c.pv = (c.pv or 0) - montant
    if c.cfg and c.cfg.jauge and IsValid(c.ply) then c.ply:SetNWInt(c.cfg.jauge .. "_PV", math.max(0, math.floor(c.pv))) end
    if IsValid(c.ply) then c.ply:SetNW2Int(NW_PV, math.max(0, math.floor(c.pv))) end
    if c.pv <= 0 and c.D.mort and not (c.action and c.action.seq == c.D.mort) then
        c.suivant = nil
        S.Jouer(c, c.D.mort, { lacet = c.lacet })
    end
    return montant
end
local function Pilote(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return nil end
    local c = ent[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.INVOC_PILOTABLES[c.code] then return nil end
    return c
end
-- Les coups d'un coequipier d'escouade ou d'un esprit du meme lien n'entament la reserve d'aucune
-- invocation : le pipeline annule ensuite leur coup, comme pour les autres refus entre allies (ni
-- degats ni controle sur l'escouade ou le lien). Une forme (cfg.forme) garde en plus la regle de
-- l'ancienne transformation : un cout paye par le lanceur reste sur ses PV.
local function Exempte(c, cible, attaquant)
    if attaquant == cible then return (c.cfg and c.cfg.forme) and true or false end
    if ARK_TelepathieProtege and ARK_TelepathieProtege(attaquant, cible) then return true end
    if IsValid(attaquant) and attaquant:IsPlayer() and ARK_FindPlayerSquad then
        local src = ARK_AttaquantReel and ARK_AttaquantReel(attaquant) or attaquant
        local sqA, sqT = ARK_FindPlayerSquad(src), ARK_FindPlayerSquad(cible)
        if sqA and sqT and sqA == sqT then return true end
    end
    -- 19/12 : un joueur interdit (echecs, Battle, autre monde) n'entame pas la reserve non plus.
    if ARK_AlliesProteges and ARK_AlliesProteges(attaquant, cible) then return true end
    return false
end
local function Absorber(c, cible, attaquant, n, genre)
    if n <= 0 then return end
    local paye = Encaisser(c, n)
    -- une forme : l'attaquant voit son chiffre (sans lui, frapper la forme passait pour un coup sans effet)
    if c.cfg and c.cfg.forme and paye > 0 and ARK_ShowDamageTo and IsValid(attaquant) and attaquant:IsPlayer() then
        ARK_ShowDamageTo(attaquant, cible, paye, genre or "physical", false, false)
    end
end
hook.Add("ARK_PreDamageAbsorb", "ArkInv_Reserve", function(cible, montant, attaquant, dmginfo, genre)
    local c = Pilote(cible)
    if not c or Exempte(c, cible, attaquant) then return end
    local n = tonumber(montant) or 0
    if dmginfo and dmginfo.GetDamage then
        n = dmginfo:GetDamage()
        dmginfo:SetDamage(0)
    end
    Absorber(c, cible, attaquant, n, genre)
    return true
end)
hook.Add("EntityTakeDamage", "ArkInv_Reserve", function(ent, dmg)
    local c = Pilote(ent)
    if not c then return end
    local attaquant = dmg:GetAttacker()
    if Exempte(c, ent, attaquant) then return end
    local n = dmg:GetDamage()
    dmg:SetDamage(0)
    Absorber(c, ent, attaquant, n, "physical")
end)

hook.Add("GetFallDamage", "ArkInv_Chute", function(ply)
    local c = ply[E.PREFIXE]
    if c and E.INVOC_PILOTABLES[c.code] then return 0 end
end)

