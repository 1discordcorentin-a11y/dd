-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/techniques/_forme_pilotable.lua
-- CADRE : FORME PILOTABLE (transformation complete du lanceur en creature geante : Nibi du kit Matatabi, rang S).
-- Charge AVANT les techniques (nom en « _ »). Derive du cadre « invocation pilotable » du kit Ermite (lecture seule),
-- simplifie pour une TRANSFORMATION : pas de cavalier, le joueur est cache et la creature est dessinee a sa place.
--
--   E.FormePilotable(D) enregistre la technique D.code (SWEP weapon_ark_saiken_<code>) a partir d'une DEFINITION D :
--   - le JOUEUR porte la physique (boite agrandie D.boite, collisions carte, prediction client) ; la creature est un
--     ClientsideModel pose sur lui (sequence imposee + instant + lacet diffuses par NW2 ArkSaiForme_*) ;
--   - camera 3e personne eloignee (SWEP:CalcView, pas de hook) ; ZQSD a D.vitesse ; la creature s'oriente vers sa course,
--     se verrouille vers la visee pendant une action ; D.actions[seq].elan = {t0, t1, vitesse} = bond impose ;
--   - combo M1 (D.combo, clic gauche, tampon), clic droit = D.techniques.secondaire, R = D.techniques.recharger,
--     saut = D.sauts, E = D.techniques.special, R deux fois = fin de la forme (Arkaia 06/12/2026, comme le Susanoo parfait) ;
--   - touches par SEGMENTS (colonnes des trajets precalcules par image, D.trajets) pendant les fenetres touches = {{t, d}} :
--     distance horizontale de la cible au segment ; une frappe par cible et par coup ; plafond de degats par cible ;
--   - reserve de PV (degats du pilote absorbes), duree (0 = sans fin), fin par R deux fois ou a 0 PV (sequence D.mort).
-- Regles Arkaia : aucun hook.Add ne renvoie de valeur (joueur cache par RenderOverride, camera par l'arme, collisions
-- entre joueurs par groupe de collision).
--
-- Definition D : code, nom, modele, pcf = {..}, fx = { nom logique -> systeme }, sons = {..}, seq (images/duree/boucle),
--   trajets, segment = {col_a, col_b} par defaut, boite = { r, h }, vue_h, vitesse, tourne, camera = { haut, recul, dessus },
--   loco = { idle, course, pas = {..}, son_pas }, apparition = { seq, t_lanceur, decalage, anim_lanceur, vitesse_lanceur, fx, son }, sauts =
--   { sur_place, avant, recharge }, combo = {..}, actions = { [seq] = { touches = {{t, d}}, action, impact, tir, gel,
--   segment, rayon, degats = cle, elan } }, techniques = { secondaire, recharger }, recharges = { [seq] = s },
--   sons_seq = { [seq] = {{t, wav}} }, SurTouche(c, cible, seq, k, dir), SurImpact(c, seq, def), SurTir(c, seq, def),
--   SurApparition(c), SurFin(c, pos), commun, niveaux (chakra, recharge, duree, plafond, degats = { [cle] = n }, pv).

local E = ARK_SAIKEN
E.FORMES = E.FORMES or {}

local NW_ON, NW_CODE, NW_SEQ, NW_T0, NW_LACET = "ArkSaiForme_On", "ArkSaiForme_Code", "ArkSaiForme_Seq", "ArkSaiForme_T0", "ArkSaiForme_Lacet"
local LIBRE = -999
-- 12/12/2026 (Toshi : « on ne peut pas le frapper, il n'y a pas de barre de vie au-dessus de sa tete ») : la reserve de PV
-- encaissait deja les coups sans que personne ne la voie. Vue par les clients (comme la forme de Matatabi, ark_trame) :
-- posee a l'apparition, mise a jour a chaque coup encaisse, remise a 0 a la fin.
local NW_PV, NW_PVMAX = "ArkSaiForme_Pv", "ArkSaiForme_PvMax"
E.FORME_NW = { on = NW_ON, code = NW_CODE, seq = NW_SEQ, t0 = NW_T0, lacet = NW_LACET, libre = LIBRE }

local function DefDe(ply)
    if not IsValid(ply) or not ply:GetNW2Bool(NW_ON, false) then return nil end
    return E.FORMES[ply:GetNW2String(NW_CODE, "")]
end
E.FormeDe = DefDe
-- 19/12/2026 : cote serveur, les crochets de mouvement lisaient NW_ON pour chaque commande de chaque joueur. ON = les
-- joueurs en forme, tenu aux deux seules ecritures de NW_ON (debut de la forme, nettoyage) et relu sur NW_ON au
-- rechargement. Hors de ON, DefDe rendait nil : ces crochets sortaient sans rien faire ni rien rendre.
local ON
if SERVER then
    ON = E._formeOn or setmetatable({}, { __mode = "k" })
    E._formeOn = ON
    for _, p in player.Iterator() do if p:GetNW2Bool(NW_ON, false) then ON[p] = true end end
end
-- moveset (24/10) : une action peut jouer la sequence d'une autre (D.actions[nom].anim : PL_ANM_ATK05 = anim 3nygawatk02,
-- ATK06 = 3nygawatk04_n, os identiques a 3nygawatk04) ; D.actions[nom].maintien = action tenue (garde)
local function AnimDe(D, seq) local a = D.actions and D.actions[seq] return (a and a.anim) or seq end
E.FormeAnimDe = AnimDe
local function Duree(D, seq) local s = AnimDe(D, seq) return (D.seq[s] and D.seq[s].duree) or 1 end
-- La forme ne tombe pas sur un controle (ignore_cc), mais un joueur etourdi, endormi, effraye,
-- charme ou a terre n'agit plus : il peut seulement quitter la forme ou relacher sa garde.
local CONTROLES_PILOTE = { stun = true, sleep = true, fear = true, charm = true, hmz = true, stuck = true }
local LIBRE_SOUS_CONTROLE = { renvoi = true, garde_fin = true }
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
E.FormePiloteEmpeche = PiloteEmpeche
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
-- meme rotation serveur / clients (touches calculees sur ce que l'on voit)
local function Tourner(ply, D, actuel, dt)
    local voulu = LacetVoulu(ply, actuel)
    local vit = D.tourne
    if ply:GetNW2Float(NW_LACET, LIBRE) ~= LIBRE then
        vit = math.Clamp(math.abs(math.AngleDifference(voulu, actuel)) * 12, D.tourne, D.tourne_coup or 720)
    end
    return Approcher(actuel, voulu, vit * dt)
end
-- v6 (demande user : Nibi aussi grand que Gamabunta) : UNE constante D.echelle (1 = modele du jeu) appliquee a tout
-- ce qui depend de la taille : modele, bornes, boite, camera, vue, pas, vitesse (x racine), elans, trajets, points,
-- boites de touche, segments, zones, portee de visee, croissance / retrait, effets (CP1 = ctx.echelle).
local function Ech(D) return (D and D.echelle) or 1 end
-- boite physique a l'echelle, plafonnee par D.boite_max (v7 : celle de Gamabunta, pour passer sous les memes plafonds)
local function DimBoite(D)
    local r, h = D.boite.r * Ech(D), D.boite.h * Ech(D)
    if D.boite_max then r, h = math.min(r, D.boite_max.r), math.min(h, D.boite_max.h) end
    return r, h
end
E.FormeDimBoite = DimBoite
-- 05/12/2026 (Arkaia, banc film2) : le kit exigeait un sol plat a 4 u pres sous toute la boite (r 210 u) : « pas de place »
-- sur presque tout terrain (sol bossele du terrain d'entrainement de Konoha). La boite est posee sur le point le plus haut du
-- sol sous elle, jusqu'a POSE_MARCHE au-dessus des pieds (moins que la marche de la forme, 40 x racine(echelle)) ; refus
-- seulement si elle touche un mur ou un plafond. Renvoie la position ou poser le joueur, ou nil.
local POSE_MARCHE = 48
local function PoseBoite(ply, D)
    local r, h = DimBoite(D)
    local p = ply:GetPos()
    local tr = util.TraceHull({ start = p + Vector(0, 0, POSE_MARCHE), endpos = p - Vector(0, 0, 8),
        mins = Vector(-r, -r, 0), maxs = Vector(r, r, h), filter = player.GetAll(), mask = MASK_PLAYERSOLID_BRUSHONLY })
    if tr.StartSolid then return nil end
    return tr.Hit and tr.HitPos or p
end
E.FormePoseBoite = PoseBoite
local function Boite(ply, D, oui)
    if oui then
        local r, h = DimBoite(D)
        ply:SetHull(Vector(-r, -r, 0), Vector(r, r, h))
        ply:SetHullDuck(Vector(-r, -r, 0), Vector(r, r, h))
    else
        ply:ResetHull()
    end
end

-- ═════════════════════════════════════════════════════════════════════ CLIENT
if CLIENT then
    local etats = {}     -- ply -> { code, D, cs, seq, lacet, loco, locoT0 }
    local VIDE = function() end
    -- v6 (demande user) : la forme apparait et disparait SUR PLACE en changeant d'echelle (D.croissance = { duree,
    -- echelle_min }, D.retrait = { duree, echelle_min }) ; pas de chute depuis le ciel (Anm ent0 : bassin a 419 u -> 62 u)
    local sortants = {}
    local function Retirer(ply)
        local m = etats[ply]
        if m then
            local Rt = m.D and m.D.retrait
            if m.D and m.D.SurRetraitClient and IsValid(m.cs) then m.D.SurRetraitClient(m.cs) end
            if Rt and IsValid(m.cs) and IsValid(ply) and ply:Alive() then
                sortants[#sortants + 1] = { cs = m.cs, t0 = CurTime(), d = Rt.duree, smin = Rt.echelle_min * Ech(m.D), s0 = m.cs:GetModelScale() }
            elseif IsValid(m.cs) then m.cs:Remove() end
            if IsValid(ply) and ply.RenderOverride == VIDE then ply.RenderOverride = nil end
            etats[ply] = nil
        end
    end
    E.FormeModele = function(ply) local m = etats[ply] return m and m.cs end
    E.FORMES_CL = etats      -- 19/12/2026 : lue par K.Ambiance (fx/cl_sk_evt.lua) pour sortir quand aucune forme n'est affichee

    -- FONDU DE POSE (repris du cadre Ermite, lecture seule) : D.fondu = { defaut = s, [seq] = s } ; la pose affichee juste
    -- avant un changement de sequence est figee puis melangee vers la nouvelle (sinon la pose saute d'un coup : queues).
    local function MatEnt(cs)
        local M = Matrix()
        M:SetTranslation(cs:GetPos())
        M:SetAngles(cs:GetAngles())
        return M
    end
    local function Quat(M, sc)          -- quaternion (w, x, y, z) de la partie rotation (echelle uniforme sc)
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
    local function Melanger(A, B, a)    -- A (ancienne pose) -> B (nouvelle), a dans [0, 1]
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
    -- pose affichee (cache d'os) figee dans le repere du modele, au moment du changement de sequence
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
    -- un seul rappel BuildBonePositions par modele (ordre garanti : retouche propre puis fondu)
    local function Rappel(cs, D, m)
        if not (D.fondu or D.ConstruireOs) then return end
        cs.ArkSaiFormeCadre = m
        cs:AddCallback("BuildBonePositions", function(ent, nb)
            local mm = ent.ArkSaiFormeCadre
            if not mm then return end
            if D.ConstruireOs then D.ConstruireOs(ent, mm) end
            AppliquerFondu(ent, mm)
        end)
    end
    local function Animer(m, D, cs, seq, debut, boucle)
        if seq ~= m.seq then
            if D.fondu and m.seq then Capturer(cs, m, D.fondu[seq] or D.fondu.defaut) end
            local id = cs:LookupSequence(seq)
            if id and id >= 0 then cs:ResetSequence(id) cs:SetPlaybackRate(0) end
            m.seq = seq
        end
        local c = (CurTime() - debut) / Duree(D, seq)
        local cyc = boucle and (c % 1) or math.Clamp(c, 0, 1)
        cs:SetCycle(cyc)
        return cyc
    end

    local candidats, prochainScan = {}, 0
    local function Rescanner()
        prochainScan = CurTime() + 0.2
        for p in pairs(candidats) do candidats[p] = nil end
        for _, p in player.Iterator() do if p:GetNW2Bool(NW_ON, false) then candidats[p] = true end end
    end
    hook.Add("EntityNetworkedVarChanged", "ArkSaiForme_Actifs", function(ent, nom, _, val)
        if nom == NW_ON and val and IsValid(ent) and ent:IsPlayer() then candidats[ent] = true end
    end)
    local function Traiter(ply, ft)
        local D = DefDe(ply)
        local m = etats[ply]
        if m and (not D or m.code ~= D.code) then Retirer(ply) m = nil end
        if not (D and ply:Alive() and not ply:IsDormant()) then
            if m then Retirer(ply) end
            return
        end
        if not m then
            local cs = ClientsideModel(D.modele, RENDERGROUP_OPAQUE)
            if not IsValid(cs) then return end
            cs:DrawShadow(true)
            cs:CreateShadow()          -- v6 : ombre au sol (un ClientsideModel n'a pas d'ombre RTT sans CreateShadow)
            local b = D.bornes or { Vector(-600, -400, -60), Vector(400, 400, 600) }
            cs:SetRenderBounds(b[1] * Ech(D), b[2] * Ech(D))
            -- Arkaia 06/12 : incarnation (statue Gedō) : il sort de sa bouche déjà à sa taille, sans croissance
            local cr = D.croissance and not ply:GetNW2Bool("ArkSaikenIncarne", false)
            m = { code = D.code, D = D, cs = cs, lacet = ply:EyeAngles().y, nait = cr and CurTime() or nil }
            cs:SetModelScale((cr and D.croissance.echelle_min or 1) * Ech(D), 0)
            etats[ply] = m
            Rappel(cs, D, m)
        end
        -- le joueur est cache (la creature est son corps) ; RenderOverride vide, rendu a la fin de la forme
        if ply.RenderOverride ~= VIDE then ply.RenderOverride = VIDE end
        local cs = m.cs
        local vb = ply:GetVelocity()
        vb.z = 0
        m.lacet = Tourner(ply, D, m.lacet, ft)
        cs:SetPos(ply:GetPos())
        m.ang = m.ang or Angle()
        m.ang.y = m.lacet
        cs:SetAngles(m.ang)
        local impose, t0 = ply:GetNW2String(NW_SEQ, ""), ply:GetNW2Float(NW_T0, 0)
        local seq, debut, boucle
        local defi = impose ~= "" and D.actions[impose]
        local sol = ply:IsOnGround()
        local L = D.loco
        -- atterrissage (PL_ANM_LAN 3nygawalan0) : joue une fois au contact du sol apres un saut ou une chute
        if m.sol == false and sol and L.atterrissage then m.atterri = CurTime() end
        m.sol = sol
        if defi and defi.maintien then
            seq, debut, boucle = AnimDe(D, impose), t0, true          -- garde tenue (boucle tant que l'action dure)
        elseif impose ~= "" and CurTime() - t0 < Duree(D, impose) then
            seq, debut, boucle = AnimDe(D, impose), t0, false
        else
            local voulu = vb:Length2D() > 60 and L.course or L.idle
            if not sol and L.chute then voulu = L.chute
            elseif m.atterri and L.atterrissage and CurTime() - m.atterri < Duree(D, L.atterrissage) and vb:Length2D() <= 60 then
                voulu = L.atterrissage
            end
            if voulu ~= m.loco then m.loco, m.locoT0 = voulu, (voulu == L.atterrissage and m.atterri) or CurTime() end
            seq, debut, boucle = m.loco, m.locoT0, m.loco ~= L.atterrissage
        end
        if D.substitut and D.substitut[seq] then seq = D.substitut[seq] end
        local Cr = D.croissance
        if Cr and m.nait then
            local a = math.Clamp((CurTime() - m.nait) / Cr.duree, 0, 1)
            local e = 1 - (1 - a) * (1 - a) * (1 - a)
            if Cr.f then
                local v, fini = Cr.f(ply, CurTime() - m.nait)
                if v then e, a = v, fini and 1 or 0 cs:SetModelScale(v * Ech(D), 0) else cs:SetModelScale(Lerp(e, Cr.echelle_min, 1) * Ech(D), 0) end
            else cs:SetModelScale(Lerp(e, Cr.echelle_min, 1) * Ech(D), 0) end
            if a >= 1 then m.nait = nil end
        end
        local cyc = Animer(m, D, cs, seq, debut, boucle)
        if D.SurModeleClient then D.SurModeleClient(ply, m, cs, seq, cyc) end
    end
    hook.Add("Think", "ArkSaiForme_Client", function()
        local ft = FrameTime()
        for i = #sortants, 1, -1 do
            local o = sortants[i]
            local a = (CurTime() - o.t0) / o.d
            if not IsValid(o.cs) or a >= 1 then
                if IsValid(o.cs) then o.cs:Remove() end
                table.remove(sortants, i)
            else
                o.cs:SetModelScale(Lerp(a * a, o.s0, o.smin), 0)
                o.cs:FrameAdvance(0)
            end
        end
        if CurTime() >= prochainScan then Rescanner() end
        for ply in pairs(candidats) do if IsValid(ply) then Traiter(ply, ft) else candidats[ply] = nil end end
        for ply in pairs(etats) do
            if not IsValid(ply) then Retirer(ply) elseif not candidats[ply] then Traiter(ply, ft) end
        end
    end)

    -- camera 3e personne de la forme (appelee par SWEP:CalcView de la technique, voir sh_ark_saiken.lua)
    function E.FormeVue(ply, ang)
        local D = DefDe(ply)
        if not D then return nil end
        local cam = D.camera
        local k = Ech(D)
        local centre = ply:GetPos() + Vector(0, 0, cam.haut * k)
        local voulu = centre - ang:Forward() * cam.recul * k + Vector(0, 0, cam.dessus * k)
        local tr = util.TraceHull({ start = centre, endpos = voulu, mins = Vector(-8, -8, -8), maxs = Vector(8, 8, 8), mask = MASK_SOLID_BRUSHONLY })
        return tr.HitPos, ang
    end

    -- Arkaia (repris de ark_trame) : lancee depuis la barre de jutsus, la forme n'a pas d'arme (dont le CalcView portait
    -- la vue) : la camera de jeu (ark_core) se retire et la vue de la forme est rendue ici, tant que la forme est la.
    local function FormeAffichee(ply) return IsValid(ply) and ply:GetNW2Bool(NW_ON, false) end
    ARK_CAM_CEDE = ARK_CAM_CEDE or {}
    ARK_CAM_CEDE.ArkSaiForme = function(ply) return ply == LocalPlayer() and FormeAffichee(ply) end
    hook.Add("CalcView", "ArkSaiForme_Vue", function(ply, pos, ang, fov)
        if ply ~= LocalPlayer() or not FormeAffichee(ply) then return end
        local o, a = E.FormeVue(ply, ang)
        if not o then return end
        local D = DefDe(ply)
        if D and D.SecousseVue then o, a = D.SecousseVue(o, a) end
        return { origin = o, angles = a, fov = (D and D.FovVue and D.FovVue(fov)) or fov, drawviewer = true }
    end)

    -- 12/12/2026 : BARRES DE VIE DE LA RESERVE. Pilote : barre en bas de son ecran (comme Matatabi). Tous : barre au-dessus
    -- de la creature, a moins de 6000 u. Formes pilotees relevees 2 fois par seconde ; couleurs posees une fois (aucune
    -- allocation par image). Polices ArkUI citees par leur nom (ark_ui se charge apres ce fichier).
    local C_NOIR, C_FOND, C_BARRE = Color(0, 0, 0, 200), Color(20, 20, 20, 220), Color(150, 205, 255, 240)
    local C_REFLET, C_PERTE, C_NOM = Color(255, 255, 255, 60), Color(255, 80, 40, 180), Color(170, 220, 255, 255)
    local NOM_DEFAUT = "SAIKEN"
    local lisse = 1
    hook.Add("HUDPaint", "ArkSaiForme_Pv", function()
        local ply = LocalPlayer()
        local maxi = IsValid(ply) and ply:GetNW2Int(NW_PVMAX, 0) or 0
        if maxi <= 0 or not DefDe(ply) then lisse = 1 return end
        local pv = math.Clamp(ply:GetNW2Int(NW_PV, 0), 0, maxi)
        local ratio = pv / maxi
        lisse = Lerp(FrameTime() * 5, lisse, ratio)
        local w, h = ScrW() * 0.4, 32
        local x, y = ScrW() / 2 - w / 2, ScrH() * 0.88
        draw.RoundedBox(8, x - 3, y - 3, w + 6, h + 6, C_NOIR)
        draw.RoundedBox(6, x, y, w, h, C_FOND)
        local lw = math.floor(w * lisse)
        if lw > 4 then
            draw.RoundedBox(4, x + 2, y + 2, lw - 4, h - 4, C_BARRE)
            if lw > 8 then draw.RoundedBox(2, x + 4, y + 3, lw - 8, (h - 4) * 0.35, C_REFLET) end
        end
        local vw = math.floor(w * ratio)
        if vw > 0 and vw < lw - 4 then draw.RoundedBox(4, x + 2 + vw, y + 2, lw - vw - 4, h - 4, C_PERTE) end
        draw.SimpleText(pv .. " / " .. maxi, "ArkUI_BodyB", ScrW() / 2, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(NOM_DEFAUT, "ArkUI_H2", ScrW() / 2, y - 22, C_NOM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)

    local formes, prochain = {}, 0
    local UP = Vector(0, 0, 1)
    hook.Add("PostDrawTranslucentRenderables", "ArkSaiForme_PvTete", function(profondeur, ciel, ciel3d)
        if profondeur or ciel or ciel3d then return end
        local now = CurTime()
        if now >= prochain then
            prochain = now + 0.5
            local n = 0
            for _, p in player.Iterator() do
                if p:GetNW2Int(NW_PVMAX, 0) > 0 and DefDe(p) then n = n + 1 formes[n] = p end
            end
            for i = n + 1, #formes do formes[i] = nil end
        end
        if #formes == 0 then return end
        local oeil = EyePos()
        for i = 1, #formes do
            local p = formes[i]
            if IsValid(p) then
                local maxi = p:GetNW2Int(NW_PVMAX, 0)
                local D = DefDe(p)
                if maxi > 0 and D then
                    local _, hb = DimBoite(D)
                    local haut = p:GetPos() + UP * (hb * 1.15 + 80)
                    if oeil:DistToSqr(haut) < 6000 * 6000 then
                        local f = math.Clamp(p:GetNW2Int(NW_PV, 0) / maxi, 0, 1)
                        local ang = EyeAngles()
                        ang:RotateAroundAxis(ang:Right(), 90)
                        ang:RotateAroundAxis(ang:Up(), -90)
                        cam.Start3D2D(haut, ang, 0.6 * math.sqrt(Ech(D)))
                            local w, h = 300, 18
                            surface.SetDrawColor(C_NOIR)
                            surface.DrawRect(-w / 2 - 3, -h / 2 - 3, w + 6, h + 6)
                            surface.SetDrawColor(C_FOND)
                            surface.DrawRect(-w / 2, -h / 2, w, h)
                            surface.SetDrawColor(C_BARRE)
                            surface.DrawRect(-w / 2, -h / 2, w * f, h)
                            surface.SetDrawColor(C_REFLET)
                            surface.DrawRect(-w / 2, -h / 2, w * f, 5)
                            draw.SimpleTextOutlined(NOM_DEFAUT, "ArkUI_BodyB", 0, -h - 6, C_NOM, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2, C_NOIR)
                        cam.End3D2D()
                    end
                end
            end
        end
    end)
end

-- ═════════════════════════════════════════════════════════════════ PARTAGE
-- 06/12 (Slayn : pas « trop rapprochés ») : le joueur caché sous la créature jouait encore ses petits pas de course (toutes les
-- ~0,3 s) par-dessus les frappes de la forme. Coupés pour lui seul, comme les autres pas muets d'Arkaia (ArkFS_Ombre) : seule
-- exception au « aucun hook ne renvoie de valeur » du cadre, et seulement pendant la forme.
hook.Add("PlayerFootstep", "ArkSaiForme_PasMuets", function(ply)
    if SERVER and not ON[ply] then return end
    if DefDe(ply) then return true end
end)

hook.Add("SetupMove", "ArkSaiForme_Mouvement", function(ply, mv)
    if SERVER and not ON[ply] then return end
    local D = DefDe(ply)
    if not D then return end
    -- Ctrl tenu = garde : lu ICI avant d'etre retire des boutons (KeyDown / KeyRelease lisent les boutons deja filtres)
    if SERVER then ply.ArkSaiFormeDuck = bit.band(mv:GetButtons(), IN_DUCK) ~= 0 end
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK))))
    local kv = D.vitesse * math.sqrt(Ech(D))
    mv:SetMaxClientSpeed(kv)
    mv:SetMaxSpeed(kv)
    local sq, t0 = ply:GetNW2String(NW_SEQ, ""), ply:GetNW2Float(NW_T0, 0)
    local a = D.actions[sq]
    if not a or (not a.maintien and CurTime() - t0 >= Duree(D, sq)) then return end
    local ta = CurTime() - t0
    -- elan = { t0, t1, vitesse, vitesse_z (option), arret (option, u) } ; arret : le bond s'arrete quand une cible est
    -- devant a moins de « arret » u (le coup finit au contact au lieu de passer sous la cible)
    -- elans = liste d'elans (fonctions prm 0x21 / 0x22 : vitesse cm/img pendant n img), le premier actif a l'instant gagne
    local el = a.elan
    if a.elans then
        el = nil
        for _, e in ipairs(a.elans) do if ta >= e[1] and ta <= e[2] then el = e break end end
    end
    local stop = false
    if el and el[5] then
        local l0 = ply:GetNW2Float(NW_LACET, LIBRE)
        local fw = Angle(0, l0 ~= LIBRE and l0 or ply:EyeAngles().y, 0):Forward()
        local o = ply:GetPos()
        for _, e in ipairs(player.GetAll()) do
            if e ~= ply and e:Alive() then
                local v = e:GetPos() - o
                v.z = 0
                local d = v:Length()
                if d < el[5] * Ech(D) and d > 1 and v:Dot(fw) / d > 0.5 then stop = true break end
            end
        end
        -- 01/11 (option el[6] = true, Nibi S : prise ATK02 / ATK05 / ATK_FAR00) : l'arret vaut aussi devant un PNJ (banc
        -- 20261101_184901_e1 : le Nibi depassait le PNJ de 1 050 a 596 u et la boite de la gueule le ratait). Sans el[6],
        -- comportement inchange (entree S, chute A, autres coups).
        if not stop and el[6] then
            for _, e in ipairs(ents.FindInSphere(o, el[5] * Ech(D))) do
                if e ~= ply and (e:IsNPC() or e:IsNextBot()) then
                    local v = e:GetPos() - o
                    v.z = 0
                    local d = v:Length()
                    if d < el[5] * Ech(D) and d > 1 and v:Dot(fw) / d > 0.5 then stop = true break end
                end
            end
        end
    end
    if el and not stop and ta >= el[1] and ta <= el[2] then
        local l = ply:GetNW2Float(NW_LACET, LIBRE)
        local f = Angle(0, l ~= LIBRE and l or ply:EyeAngles().y, 0):Forward() * el[3] * Ech(D)
        local vz = el[4] and el[4] * math.sqrt(Ech(D))
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
        mv:SetVelocity(Vector(f.x, f.y, vz and (ta < (el[1] + el[2]) * 0.5 and vz or mv:GetVelocity().z) or math.min(mv:GetVelocity().z, 0)))
        return
    end
    if a.gel then
        mv:SetForwardSpeed(0) mv:SetSideSpeed(0)
        local v = mv:GetVelocity()
        mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
    end
end)

-- ═════════════════════════════════════════════════════════════════════ SERVEUR
local S = {}
E.Forme = S
local Pas

if SERVER then
    local function Pos3(t, i) return Vector(t[i], t[i + 1], t[i + 2]) end
    -- point d'une colonne de trajet a l'instant t de la sequence, repere monde
    function S.Trajet(c, seq, t, col)
        local tr = c.D.trajets and c.D.trajets[AnimDe(c.D, seq)]
        if not tr then return nil end
        local f = math.Clamp(t * 30, 0, #tr - 1)
        local a, b = math.floor(f), math.min(math.floor(f) + 1, #tr - 1)
        local v = LerpVector(f - a, Pos3(tr[a + 1], col), Pos3(tr[b + 1], col)) * Ech(c.D)
        v:Rotate(Angle(0, c.lacet, 0))
        return c.ply:GetPos() + v
    end
    local function DistSegment(p, a, b)
        local ab = b - a
        local l2 = ab:LengthSqr()
        local t = l2 > 0 and math.Clamp((p - a):Dot(ab) / l2, 0, 1) or 0
        return p:Distance(a + ab * t)
    end
    -- degats plafonnes par cible (grille du rang) ; reaction de la victime (E.Reaction) sans recul
    function S.Frapper(c, e, dmg, cle, reaction)
        local deja = c.cumul[e] or 0
        -- 12/12/2026 (Toshi : « pas de plafond ») : plafond <= 0 = aucun plafond de degats par cible
        local plafond = tonumber(c.cfg.plafond) or 0
        local d = plafond > 0 and math.min(dmg, plafond - deja) or dmg
        if d <= 0 then return false end
        if c:Toucher(e, { degats = d, cle = cle, recul = 0, haut = 0 }) then
            c.cumul[e] = deja + d
            S.Reagir(c, e, reaction)
            return true
        end
        return false
    end
    -- reaction de la victime : D.Reaction (anims de la technique) sinon E.Reaction (communes du kit)
    function S.Reagir(c, e, reaction)
        if not reaction then return end
        if c.D.Reaction then c.D.Reaction(c, e, reaction) elseif E.Reaction then E.Reaction(c, e, reaction) end
    end
    -- son d'une action a hauteur donnee (reperes du jeu en cents : 100 x 2^(cents/1200))
    function S.Son(c, wav, ent, niveau, hauteur)
        ent = IsValid(ent) and ent or c.ply
        local chemin = E.CheminSon(c.def.dossier_sons or c.code, wav)
        -- 06/12 nuit : portee selon la taille pour les autres joueurs, niveau d'origine pour le pilote (sv_moteur.lua)
        E.SonPortee(chemin, ent, nil, niveau or 95, hauteur or 100, 1, c.echelle or Ech(c.D), c.ply)
        hook.Run(E.PREFIXE .. "_Son", ent, chemin, "jouer")
        hook.Run("ArkErm_Son", ent, chemin, "jouer", 0)
    end
    function S.SonPos(c, wav, pos, niveau, hauteur)
        local chemin = E.CheminSon(c.def.dossier_sons or c.code, wav)
        E.SonPortee(chemin, nil, pos, niveau or 95, hauteur or 100, 1, c.echelle or Ech(c.D), c.ply)
        hook.Run(E.PREFIXE .. "_Son", game.GetWorld(), chemin, "jouer")
    end
    -- point du repere de la forme (avant, gauche, haut en u) au lacet de l'action
    function S.Point(c, avant, haut, gauche)
        local a = c.action
        local v = Vector(avant or 0, gauche or 0, haut or 0) * Ech(c.D)
        v:Rotate(Angle(0, (a and a.lacet) or c.lacet, 0))
        return c.ply:GetPos() + v
    end
    local function DistCapsule(p, e)              -- distance d'un point a la capsule d'un perso (segment pieds -> tete, r 16)
        local a = e:GetPos()
        local h = e:OBBMaxs().z
        local z = math.Clamp(p.z, a.z, a.z + h)
        return math.max(0, Vector(p.x - a.x, p.y - a.y, p.z - z):Length() - 16)
    end
    -- BOITES DE TOUCHE DU JEU (prm : fonctions 0xD1.. « trall » + 0x100.. = spheres (avant, haut) en cm dans le repere de
    -- la racine, rayon = parametre entier de la fonction de degats) : b = { t0, t1, centres = {{avant_u, haut_u, cle}},
    -- rayon, reaction, cylindre (hauteur ignoree), SurTouche(c, e) } ; degats = le plus fort des centres touches.
    -- post-process commun « coup_geant » a l'ouverture de chaque fenetre de touche (qu'elle touche ou non)
    local function CoupPfx(c, a, cle)
        a.coupPfx = a.coupPfx or {}
        if a.coupPfx[cle] then return end
        a.coupPfx[cle] = true
        if ARK_POSTFX then
            -- D.actions[seq].pfx_force : secousse dosee par coup (v8 : morsures plus lourdes)
            local def = c.D and c.D.actions and c.D.actions[a.seq]
            -- 04/11 : D.actions[seq].sans_pfx_commun() vrai = pas de coup_geant sur ce coup (Nibi S, croc : post-process propre)
            if def and def.sans_pfx_commun and def.sans_pfx_commun() then return end
            ARK_POSTFX.Declencher("coup_geant", c.ply:GetPos() + Angle(0, a.lacet or c.ply:EyeAngles().y, 0):Forward() * 200 * (c.D and c.D.echelle or 1), 2200, c.ply,
                def and def.pfx_force and { force = def.pfx_force } or nil)
        end
    end
    local function TesterBoites(c, a, def, b, k)
        local cle = a.seq .. "_b" .. k .. "_" .. math.floor(a.t0 * 100)
        local k = Ech(c.D)
        local r = (b.rayon or 45) * k
        local pts = {}
        for i, ct in ipairs(b.centres) do pts[i] = S.Point(c, ct[1], ct[2] or 0) end
        local centre = pts[1]
        for _, e in ipairs(c:Cibles(centre, 700 * k)) do
            if not c.touches[cle .. "_" .. e:EntIndex()] then
                local mieux
                for i, ct in ipairs(b.centres) do
                    local p = pts[i]
                    local d
                    if b.cylindre then local q = e:GetPos() d = math.max(0, Vector(p.x - q.x, p.y - q.y, 0):Length() - 16)
                    elseif k > 2 then
                        -- v7 (creature geante, x7) : les centres du jeu sont a la hauteur du corps geant (3 a 4 m x echelle),
                        -- au-dessus d'un perso de 72 u ; on garde la distance HORIZONTALE et une tolerance verticale a l'echelle
                        local q = e:GetPos()
                        local dz = math.max(0, math.abs(p.z - (q.z + 36)) - 60 * k)
                        d = math.max(0, Vector(p.x - q.x, p.y - q.y, dz):Length() - 16)
                    else d = DistCapsule(p, e) end
                    if d <= (ct[4] and ct[4] * k or r) then
                        local dmg = c.cfg.degats[ct[3] or b.degats or a.seq] or 0
                        if not mieux or dmg > mieux then mieux = dmg end
                    end
                end
                if mieux then
                    local ok
                    if mieux > 0 then ok = S.Frapper(c, e, mieux, cle, b.reaction)
                    else ok = c:Toucher(e, { degats = 0, cle = cle, recul = 0, haut = 0 }) if ok then S.Reagir(c, e, b.reaction) end end
                    if ok then
                        c:Journal("touche %s boite %d img %.1f degats %d", a.seq, k, (CurTime() - a.t0) * 30, mieux)
                        if b.SurTouche then b.SurTouche(c, e) end
                        if not b.sans_impact and c.D.SurTouche then c.D.SurTouche(c, e, a.seq, k, (e:WorldSpaceCenter() - c.ply:GetPos()):GetNormalized()) end
                    end
                end
            end
        end
    end
    function S.Zone(c, centre, rayon, dmg, cle, reaction)
        local n = 0
        for _, e in ipairs(c:Cibles(centre + Vector(0, 0, 40), rayon * Ech(c.D))) do
            if S.Frapper(c, e, dmg, cle, reaction) then n = n + 1 end
        end
        return n
    end
    function S.Sol(pos, filtre)
        local tr = util.TraceLine({ start = pos + Vector(0, 0, 200), endpos = pos - Vector(0, 0, 2000), filter = filtre, mask = MASK_SOLID_BRUSHONLY })
        return tr.Hit and tr.HitPos or pos
    end
    local function Diffuser(c)
        local ply = c.ply
        ply:SetNW2String(NW_SEQ, c.action and c.action.seq or "")
        ply:SetNW2Float(NW_T0, c.action and c.action.t0 or 0)
        ply:SetNW2Float(NW_LACET, (c.action and c.action.lacet) or LIBRE)
    end
    -- lacet vise : cible la plus proche de la visee dans un cone (D.cone_visee), sinon la visee
    function S.LacetVise(c)
        local D, ply = c.D, c.ply
        local vise = ply:EyeAngles().y
        if D.auto_visee == false then return vise end
        local o = ply:GetPos()
        local mieux, score
        for _, e in ipairs(c:Cibles(o + Vector(0, 0, 40), (D.portee_visee or 700) * Ech(D))) do
            local v = e:GetPos() - o
            local d = math.abs(math.AngleDifference(v:Angle().y, vise))
            if d <= (D.cone_visee or 60) and (not score or d < score) then mieux, score = v:Angle().y, d end
        end
        return mieux or vise
    end
    function S.Jouer(c, seq, o)
        o = o or {}
        -- o.decalage (s) : la sequence demarre deja avancee d'autant (anim, elans, evenements et sons restent sur le temps
        -- de l'anim) ; ex. entree du Nibi qui part de l'img 3 de 3nygawaskl2_s (deja decolle)
        local t = CurTime() - (o.decalage or 0)
        local def = c.D.actions[seq] or {}
        c.action = { seq = seq, t0 = t, fin = def.maintien and math.huge or (t + Duree(c.D, seq)),
                     lacet = o.viser and S.LacetVise(c) or o.lacet, impact = false, tir = false, sons = 1, ev = {} }
        Diffuser(c)
        c:Journal("action %s (%.2f s)", seq, Duree(c.D, seq))
        if c.D.SurJouer then c.D.SurJouer(c, seq) end         -- point d'accroche (cris de la creature, etc.)
    end
    local function FinAction(c)
        local a = c.action
        c.action = nil
        local def = a and c.D.actions[a.seq]
        if def and def.suite and (not def.suite_si or def.suite_si(c)) then S.Jouer(c, def.suite, { lacet = a.lacet }) return end
        Diffuser(c)
    end
    S.FinAction = FinAction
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
        local r = (def.rayon or c.cfg.rayon_segment) * Ech(c.D)
        local milieu = (pas[#pas][1] + pas[#pas][2]) * 0.5
        local portee = pas[#pas][1]:Distance(pas[#pas][2]) * 0.5 + r + 200
        local cle = a.seq .. "_" .. k .. "_" .. math.floor(a.t0 * 100)
        for _, e in ipairs(c:Cibles(milieu, portee)) do
            if not c.touches[cle .. "_" .. e:EntIndex()] then
                local c0 = e:GetPos()
                for _, s in ipairs(pas) do
                    local haut = math.max(s[1].z, s[2].z)
                    local kz = Ech(c.D)      -- v7 : tolerance verticale a l'echelle (tete du geant au-dessus d'un perso de 72 u)
                    if haut >= c0.z - 40 * kz and math.min(s[1].z, s[2].z) <= c0.z + 90 * kz
                        and DistSegment(c0, Vector(s[1].x, s[1].y, c0.z), Vector(s[2].x, s[2].y, c0.z)) <= r then
                        local dmg = c.cfg.degats[def.degats or a.seq] or 60
                        if S.Frapper(c, e, dmg, cle, def.reaction) then
                            c:Journal("touche %s %d t %.2f", a.seq, k, t)
                            if D.SurTouche then D.SurTouche(c, e, a.seq, k, (s[2] - s[1]):GetNormalized()) end
                        end
                        break
                    end
                end
            end
        end
    end

    Pas = function(c)
        local ply, D = c.ply, c.D
        local t = CurTime()
        if D.SurPas then D.SurPas(c, t) end                    -- point d'accroche (cris d'attente, etc.)
        c.lacet = Tourner(ply, D, c.lacet, t - (c.dernierPas or t))
        local dt = t - (c.dernierPas or t)
        c.dernierPas = t
        -- atterrissage (3nygawalan0 : S_hit_S img 2, +400 cents)
        local sol = ply:IsOnGround()
        local sa = D.loco.son_atterrissage
        if c.sol == false and sol and sa then S.Son(c, sa[1], ply, 85, sa[2]) end
        c.sol = sol
        -- garde tenue (Ctrl) : debut des que la forme est libre au sol, fin au relachement
        local duck = ply.ArkSaiFormeDuck == true or c.garde_forcee == true
        if c.duck and not duck and c.action and D.garde and c.action.seq == D.garde then FinAction(c) end
        c.duck = duck
        c.garde_tenue = duck
        if duck and not c.action and D.garde and sol then S.Jouer(c, D.garde, { lacet = c.lacet }) end
        local a = c.action
        if a then
            local def = D.actions[a.seq] or {}
            local ta = t - a.t0
            local sons = D.sons_seq and D.sons_seq[a.seq]
            while sons and sons[a.sons] and ta >= sons[a.sons][1] do
                S.Son(c, sons[a.sons][2], ply, 95, sons[a.sons][3])
                a.sons = a.sons + 1
            end
            for k, w in ipairs(def.touches or {}) do
                if ta >= w[1] and ta <= w[1] + w[2] then
                    CoupPfx(c, a, "t" .. k)
                    TesterSegment(c, a, def, ta, k)
                end
            end
            -- boites de touche du jeu (actives de l'img de la fonction de degats a l'img 0xFF incluse)
            for k, b in ipairs(def.boites or {}) do
                if ta >= b[1] and ta <= b[2] then
                    CoupPfx(c, a, "b" .. k)
                    TesterBoites(c, a, def, b, k)
                end
            end
            -- evenements a l'instant donne (effets, tirs, prises) : { t, function(c, a, def) }, une fois chacun
            for k, ev in ipairs(def.evenements or {}) do
                if not a.ev[k] and ta >= ev[1] then
                    a.ev[k] = true
                    local ok, err = pcall(ev[2], c, a, def)
                    if not ok then ErrorNoHalt("[ArkSaiken] forme " .. a.seq .. " : " .. tostring(err) .. "\n") end
                    if c.action ~= a then return end
                end
            end
            a.lastT = ta
            if def.impact and not a.impact and ta >= def.impact then
                a.impact = true
                if D.SurImpact then D.SurImpact(c, a.seq, def) end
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
                if a.seq == D.mort then c:Fin("forme vaincue", true) return end
                FinAction(c)
            end
        else
            local L = D.loco
            if ply:GetVelocity():Length2D() > 60 and L.pas and L.son_pas then
                local d = Duree(D, L.course)
                local avant = (c.courseT or 0) % d
                c.courseT = (c.courseT or 0) + dt
                local apres = c.courseT % d
                for _, p in ipairs(L.pas) do
                    if (avant < p and apres >= p) or (apres < avant and (p > avant or p <= apres)) then
                        c:Son(L.son_pas, ply, L.niveau_pas or 85, L.volume_pas)
                        -- post-process commun (ark_postfx_local, autre session) : secousse de pas geant
                        if ARK_POSTFX then ARK_POSTFX.Declencher("pas_geant", ply:GetPos(), 1800, ply) end
                    end
                end
            else
                c.courseT = 0
            end
        end
    end
end

-- ═══════════════════════════════════════════════════════════════ COMME LE SUSANOO PARFAIT
-- Arkaia 06/12/2026, Slayn : « fait en sorte que saiken et gedo soit infinit en terme de durée et 0 cd et que comme le
-- susano parfait avec double R ca s'arrete, fait en sorte qu'il ai une l'anti cc le même que susano parfait aussi ».
--   · cfg.duree 0 = forme sans fin : ni minuterie ni chien de garde (duree_max 0, sv_arkaia.lua). Elle s'arrete par R deux
--     fois, la mort, le K.O., la reserve de PV a 0 (le Susanoo parfait se brise aussi a 0 PV d'armure) et, si
--     cfg.chakra_entretien > 0, au chakra vide (le Susanoo parfait draine son chakra chaque seconde) ;
--   · R deux fois en moins de 0,7 s : meme touche, meme delai et meme ligne de chat que le Susanoo parfait
--     (ark_jutsu_subs/lua/autorun/server/sub_susano_parfait.lua ; code ecrit en ligne la-bas, pas de fonction partagee) ;
--   · son anti-CC : immunite ABSOLUE (ARK_ABS, noPush + reflect) des le lancement, puis 2,5 s de traine a la sortie,
--     sauf mort, deconnexion, reapparition et K.O. (un vaincu ne garde pas de renvoi). Lui l'accorde d'un coup pour duree
--     + 2,5 s ; une forme sans fin n'a pas de duree a donner d'avance, l'immunite est donc renouvelee chaque seconde (3 s),
--     et retombe seule si la forme disparait.
local DOUBLE_R = 0.7
local ABS_OPTS = { noPush = true, reflect = true }
local SANS_TRAINE = { mort = true, deconnexion = true, reapparition = true, ko = true }

local function Insaisissable(ctx)
    ctx.ignore_cc = true                                  -- le moteur ne coupe plus la forme sur un controle (sv_moteur.lua)
    if not (ARK_ABS and ARK_ABS.Grant) then return end
    ctx.abs = true
    ARK_ABS.Grant(ctx.ply, 3, ABS_OPTS)
    ctx:Repeter(1, function(c) ARK_ABS.Grant(c.ply, 3, ABS_OPTS) end)
end

local function Saisissable(ctx, motif)
    if not (ctx.abs and ARK_ABS and ARK_ABS.Clear) then return end
    ctx.abs = nil
    local ply = ctx.ply
    ARK_ABS.Clear(ply)
    if ply:Alive() and not SANS_TRAINE[motif] and ARK_ABS.Grant then ARK_ABS.Grant(ply, 2.5, ABS_OPTS) end
end

-- ═══════════════════════════════════════════════════════════════ ENREGISTREMENT
function E.FormePilotable(D)
    E.FORMES[D.code] = D
    for _, f in ipairs(D.pcf or {}) do game.AddParticles("particles/" .. f .. ".pcf") end
    for _, s in pairs(D.fx or {}) do PrecacheParticleSystem(s) end
    local function Vue(ply, pos, ang, fov)
        if not (CLIENT and E.FormeVue) then return nil end
        local o, a = E.FormeVue(ply, ang)
        if o and D.SecousseVue then o, a = D.SecousseVue(o, a) end     -- 04/11 : secousse propre a la forme (Nibi S, coup de croc)
        if o then return o, a, (D.FovVue and D.FovVue(fov)) or fov end     -- 04/11 : champ de la forme (Nibi S, rugissement), absent ailleurs
    end
    if CLIENT then
        E.Definir(D.code, { nom = D.nom, systemes = {}, modeles = { D.modele }, gel = true, fin_arme = true, niveaux = { [1] = {} },
                            CalcView = Vue })
        return
    end
    E.Definir(D.code, {
        nom = D.nom, pcf = D.pcf and D.pcf[1], systemes = {}, sons = D.sons, modeles = { D.modele }, gel = true, fin_arme = true,
        duree_max = 600, commun = D.commun, niveaux = D.niveaux, CalcView = Vue,

        -- Arkaia : les memes refus que Lancer, AVANT de payer (chakra et recharge ne sont pas pris pour rien)
        Verifier = function(ply, cfg)
            if not (cfg and cfg.incarne) and not ply:IsOnGround() then return false, "pas au sol" end
            if not PoseBoite(ply, D) then return false, "pas de place" end
            return true
        end,

        Lancer = function(ctx)
            local ply, cfg = ctx.ply, ctx.cfg
            -- Arkaia 06/12/2026 : INCARNATION (statue Gedō, cfg.incarne) : le joueur sort de la bouche de la statue DÉJÀ
            -- transformé. Ni sol exigé (il vient d'être posé), ni anim du lanceur, ni entrée (bulle, croissance, raz de bave) :
            -- transformé tout de suite, sans séquence d'apparition.
            local inc = cfg.incarne == true
            if not inc and not ply:IsOnGround() then ctx:Fin("pas au sol") return end
            -- place pour la forme a sa taille finale (boite plafonnee) : sinon la transformation coincerait le joueur
            ctx.pose = PoseBoite(ply, D)
            if not ctx.pose then ctx:Fin("pas de place") return end
            ctx.D, ctx.cumul, ctx.lacet, ctx.pv = D, {}, ply:EyeAngles().y, cfg.pv or 1000
            ctx.echelle = Ech(D)                 -- CP1 des effets (c:Fx) a l'echelle de la creature
            Insaisissable(ctx)                   -- anti-CC du Susanoo parfait, transformation comprise
            local Ap = D.apparition
            ctx:Geler(true)
            -- Ap.vitesse_lanceur (option) : vitesse de l'anim du lanceur avant la forme (entree du Nibi : 0,65)
            if Ap.anim_lanceur and not inc then ctx:Anim(Ap.anim_lanceur, false, Ap.vitesse_lanceur or 1, { fin = 0.05 }) end
            if D.SurDebut and not inc then D.SurDebut(ctx) end
            local tl = inc and 0 or Ap.t_lanceur
            ctx:Verrouiller(tl + 0.3)
            ctx:Apres(tl, function(c)
                ply:SetNW2String(NW_CODE, D.code)
                ON[ply] = true
                ply:SetNW2Bool(NW_ON, true)
                local pose = PoseBoite(ply, D) or c.pose          -- la boite posee sur le sol reel (bosses comprises)
                if pose then ply:SetPos(pose + Vector(0, 0, 1)) end
                Boite(ply, D, true)
                c.vue = { ply:GetViewOffset(), ply:GetViewOffsetDucked(), ply:GetStepSize(), ply:GetWalkSpeed(), ply:GetRunSpeed(),
                          ply:GetCollisionGroup() }
                ply:SetViewOffset(Vector(0, 0, D.vue_h * Ech(D)))
                ply:SetViewOffsetDucked(Vector(0, 0, D.vue_h * Ech(D)))
                ply:SetStepSize(40 * math.sqrt(Ech(D)))
                ply:SetWalkSpeed(D.vitesse * math.sqrt(Ech(D)))
                ply:SetRunSpeed(D.vitesse * math.sqrt(Ech(D)))
                -- les autres joueurs traversent la creature (groupe de collision, pas de hook ShouldCollide)
                ply:SetCollisionGroup(COLLISION_GROUP_WEAPON)
                if not inc then S.Jouer(c, Ap.seq, { lacet = c.lacet, decalage = Ap.decalage }) end
                c:StopAnim(0.1)
                c:Geler(false)
                c.pilote = true
                ply:SetNW2Int(NW_PVMAX, math.max(0, math.ceil(c.pv or 0)))          -- 12/12 : barres de vie (clients)
                ply:SetNW2Int(NW_PV, math.max(0, math.ceil(c.pv or 0)))
                if D.SurApparition then D.SurApparition(c) end
                c:Repeter(0.01, Pas)
                -- 0 = sans fin (Saiken et incarnation Gedō, 06/12/2026) : R deux fois, mort, K.O., reserve a 0
                local duree = tonumber(cfg.duree) or 0
                if duree > 0 then c:Apres(duree, function(cc) cc:Fin("fin de la forme", true) end) end
                local entretien = tonumber(cfg.chakra_entretien) or 0
                if entretien > 0 and ARK_TryConsumeChakra then
                    c:Repeter(1, function(cc)
                        if not ARK_TryConsumeChakra(cc.ply, entretien) then cc:Fin("chakra epuise", true) end
                    end)
                end
                -- la barre de jutsu est fermee pendant la forme : une ligne au lancement, comme le Susanoo parfait
                ply:ChatPrint("Forme complète : appuyez deux fois sur R pour reprendre forme humaine.")
            end)
        end,

        Action = function(ctx, quoi)
            if not ctx.pilote then return end
            if not LIBRE_SOUS_CONTROLE[quoi] and PiloteEmpeche(ctx.ply) then return end
            local a = ctx.action
            local t = CurTime()
            if a and a.seq == D.mort then return end
            local T = D.techniques or {}
            local ply = ctx.ply
            local maj = ply:KeyDown(IN_SPEED) or ctx.maj_forcee == true      -- maj_forcee : banc (pas de touche simulee)
            ctx.maj_forcee = nil
            -- technique lancee depuis l'attente (pas en l'air : la forme n'a pas d'attaque aerienne, demande user)
            local function Technique(seq)
                if not seq or a or not ply:IsOnGround() then return end
                ctx.rech = ctx.rech or {}
                if t < (ctx.rech[seq] or 0) then return end
                ctx.rech[seq] = t + ((D.recharges or {})[seq] or 6)
                S.Jouer(ctx, seq, { viser = true })
            end
            if quoi == "primaire" then
                if not ply:IsOnGround() then return end
                if maj and T.maj_primaire then Technique(T.maj_primaire) return end
                if not a then S.Jouer(ctx, D.combo[1], { viser = true }) return end
                -- suite du combo : D.combo_suite[seq] = action suivante ou function(ctx) (branches du prm), sinon la liste
                local suivant
                if D.combo_suite then
                    suivant = D.combo_suite[a.seq]
                    if isfunction(suivant) then suivant = suivant(ctx) end
                else
                    for i, s in ipairs(D.combo) do if a.seq == s then suivant = D.combo[i + 1] break end end
                end
                if suivant then
                    local def = D.actions[a.seq]
                    if def.action and t - a.t0 >= def.action then S.Jouer(ctx, suivant, { viser = true }) else ctx.suivant = suivant end
                end
            elseif quoi == "secondaire" or quoi == "recharger" then
                local seq = quoi == "secondaire" and T.secondaire or T.recharger
                if quoi == "recharger" and maj and T.maj_recharger then seq = T.maj_recharger end
                Technique(seq)
            elseif quoi == "special" then
                -- v7 : coup special (E) = D.techniques.special (sphere noire du Nibi)
                Technique(T.special)
            elseif quoi == "garde" then
                -- PL_ANM_GUARDPOSE_0 tenue (Ctrl) ; depuis l'attente ou la course, au sol
                ctx.garde_tenue = true
                if D.garde and not a and ply:IsOnGround() then S.Jouer(ctx, D.garde, { lacet = ctx.lacet }) end
            elseif quoi == "garde_fin" then
                ctx.garde_tenue = false
                if a and D.garde and a.seq == D.garde then S.FinAction(ctx) end
            elseif quoi == "saut" then
                if not D.sauts or a or t < (ctx.rSaut or 0) or not ply:IsOnGround() then return end
                ctx.rSaut = t + (D.sauts.recharge or 1.2)
                S.Jouer(ctx, ctx.ply:GetVelocity():Length2D() > 60 and D.sauts.avant or D.sauts.sur_place, {})
            elseif quoi == "renvoi" then
                ctx:Fin("fin de la forme", true)
            end
        end,

        Nettoyer = function(ctx, motif)
            local ply = ctx.ply
            if not IsValid(ply) then return end
            Saisissable(ctx, motif)
            ply:SetNW2Bool(NW_ON, false)
            ON[ply] = nil
            ply:SetNW2Bool("ArkSaikenIncarne", false)
            ply:SetNW2String(NW_SEQ, "")
            ply:SetNW2Float(NW_LACET, LIBRE)
            ply:SetNW2Int(NW_PVMAX, 0)
            ply:SetNW2Int(NW_PV, 0)
            Boite(ply, D, false)
            if ctx.vue then
                ply:SetViewOffset(ctx.vue[1])
                ply:SetViewOffsetDucked(ctx.vue[2])
                ply:SetStepSize(ctx.vue[3])
                ply:SetWalkSpeed(ctx.vue[4])
                ply:SetRunSpeed(ctx.vue[5])
                ply:SetCollisionGroup(ctx.vue[6] or COLLISION_GROUP_PLAYER)
                -- Arkaia : la vitesse de jeu (couches du core) reprend la main sur celle d'avant la forme
                if ARK_RecalculateFinalSpeed then ARK_RecalculateFinalSpeed(ply) end
                if D.SurFin then pcall(D.SurFin, ctx, ply:GetPos()) end
            end
        end,
    })
end

if not SERVER then return end

-- Touches du pilote hors arme : R = technique « recharger », R deux fois = fin de la forme, saut = bond, E = coup special
-- (D.techniques.special). Arkaia 06/12/2026 : la sortie passe du Maj + E (arbitre 24/10) au double R du Susanoo parfait,
-- seule sortie voulue par Slayn. Double appui et pas un seul, pour la meme raison que lui : KeyPress part aussi quand le
-- joueur ecrit dans un VGUI qui ne capte pas le clavier, et un R isole couperait sa forme pendant qu'il tape.
hook.Add("KeyPress", "ArkSaiForme_Touches", function(ply, key)
    local c = ply[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.FORMES[c.code] then return end
    local def = E.Techniques[c.code]
    if key == IN_RELOAD then
        local t = CurTime()
        if c.dernierR and t - c.dernierR < DOUBLE_R then
            c.dernierR = nil
            def.Action(c, "renvoi")
        else
            c.dernierR = t
            def.Action(c, "recharger")
        end
    elseif key == IN_JUMP then def.Action(c, "saut")
    elseif key == IN_USE then
        local T = c.D and c.D.techniques
        if T and T.special then def.Action(c, "special") end
    end
end)

-- Reserve de PV : les degats visant le pilote (chute comprise) sont absorbes ; a 0, la creature s'effondre (D.mort).
-- Arkaia (repris de ark_trame) : sur le serveur, tous les degats passent par ARK_PreDamageAbsorb (CombatDamage et
-- moteur) ; EntityTakeDamage ne sert que hors core (banc sans ark_core).
local function Pilote(ent)
    if not IsValid(ent) or not ent:IsPlayer() then return nil end
    local c = ent[E.PREFIXE]
    if not c or c.fini or not c.pilote or not E.FORMES[c.code] then return nil end
    return c
end
local function Encaisser(c, montant)
    -- garde (PL_ANM_GUARDPOSE_0) : le coup est bloque, la forme joue PL_ANM_GUARDHIT_1 puis reprend la garde si Ctrl est tenu
    local ad = c.action and c.D.actions[c.action.seq]
    if ad and ad.garde then
        if c.D.garde_touche then S.Jouer(c, c.D.garde_touche, { lacet = c.lacet }) end
        if c.D.son_garde then S.Son(c, c.D.son_garde, c.ply, 90) end
        c:Journal("garde : coup bloque")
        return
    end
    c.pv = (c.pv or 0) - montant
    if IsValid(c.ply) then c.ply:SetNW2Int(NW_PV, math.max(0, math.ceil(c.pv))) end     -- 12/12 : barres de vie
    if c.pv <= 0 then
        c.suivant = nil
        if c.D.mort and not (c.action and c.action.seq == c.D.mort) then S.Jouer(c, c.D.mort, { lacet = c.lacet })
        elseif not c.D.mort then c:Fin("forme vaincue", true) end
    end
end
hook.Add("ARK_PreDamageAbsorb", "ArkSaiForme_Reserve", function(ent, montant)
    local c = Pilote(ent)
    if not c then return end
    if (tonumber(montant) or 0) > 0 then Encaisser(c, tonumber(montant)) end
    return true
end)
hook.Add("EntityTakeDamage", "ArkSaiForme_Reserve", function(ent, dmg)
    if CombatDamage then return end
    local c = Pilote(ent)
    if not c then return end
    local n = dmg:GetDamage()
    dmg:SetDamage(0)
    if n > 0 then Encaisser(c, n) end
end)

