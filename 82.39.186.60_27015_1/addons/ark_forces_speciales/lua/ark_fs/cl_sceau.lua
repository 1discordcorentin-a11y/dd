-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/cl_sceau.lua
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

-- Forces spéciales : la pose du sceau. La recrue tend la main, paume vers le ciel ; le gérant la soutient de sa main
-- gauche et trace le sceau de l'index droit au creux de sa paume. Le doigt suit réellement la spirale (cinématique
-- inverse, cl_ik.lua) : la braise naît au bout du doigt, le tracé reste rouge derrière lui, puis la marque prend.
-- Les deux participants vivent la scène à la première personne (yeux qui se ferment, s'ouvrent sur la main, texte) ;
-- les joueurs autour voient les deux corps et la braise. Tout est local à chaque client : le serveur n'envoie qu'un
-- message au début (et un à l'annulation). Hooks posés le temps de la scène seulement.
local P = ARK_FS
local IK = P.IK
local E = P.Ecran
local lisse = P.Lisse

-- calendrier (s depuis le début donné par le serveur) ; la durée totale est P.DureeSceau côté serveur (10.2)
local T = {
    fermer1 = 0.0, noir1 = 0.4, ouvrir1 = 1.3, vu = 1.8,
    bras = 1.2, brasPret = 2.0,          -- les bras viennent en place
    touche = 2.3, trace = 2.4, traceFin = 5.9,
    texture = 5.8, textureFin = 6.3, texte = 6.35, parLettre = 0.042, fondLettre = 0.28,
    eteindre = 8.2, texteFin = 8.4, fermer2 = 8.6, noir2 = 9.0, ouvrir2 = 9.5, fin = 10.2,
    coeurSon = 0.9, sonAura = 6.0,
}

local HAUT = Vector(0, 0, 1)
local ZERO = Angle(0, 0, 0)

-- bras (décalages ajoutés à l'animation) : épaule p y r, avant-bras y r, main p y
local function bras(c)
    local B = "ValveBiped.Bip01_" .. c .. "_"
    return {
        { nom = B .. "UpperArm", c = "p", min = -90, max = 60 },
        { nom = B .. "UpperArm", c = "y", min = -90, max = 90 },
        { nom = B .. "UpperArm", c = "r", min = -90, max = 90 },
        { nom = B .. "Forearm", c = "y", min = -120, max = 20 },
        { nom = B .. "Forearm", c = "r", min = -180, max = 180 },
        { nom = B .. "Hand", c = "p", min = -60, max = 60 },
        { nom = B .. "Hand", c = "y", min = -60, max = 60 },
    }
end
-- départs de la recherche (le premier : la solution trouvée au banc sur un corps ValveBiped standard)
local DEPARTS_R = { { 0, 0, 0, 0, 0, 0, 0 }, { -30, -15, 0, -60, -90, -30, 0 }, { 47, 38, 32, -30, 0, 58, 48 } }
local DEPARTS_G = { { -43, -6, 12, -75, -85, -20, 24 }, { -40, 0, 0, -40, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0 } }
local DEPARTS_S = { { -40, 0, 0, -60, 90, 0, 0 }, { -30, 20, 0, -70, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0, 0 } }
-- index de la main droite tendu, les autres doigts repliés en poing (axe et sens trouvés au banc : y)
P.DoigtsPointe = {}
for _, d in ipairs({ "2", "3", "4" }) do
    for _, s in ipairs({ "", "1", "2" }) do P.DoigtsPointe["ValveBiped.Bip01_R_Finger" .. d .. s] = Angle(0, -45, 0) end
end
for _, s in ipairs({ "", "1", "2" }) do P.DoigtsPointe["ValveBiped.Bip01_R_Finger1" .. s] = Angle(0, 27, 0) end

local S = nil -- scène en cours (une à la fois par client)
function P.SceauEnCours() return S ~= nil end
function P.SceneSceau() return S end
local function participant() return S and (S.rec == LocalPlayer() or S.ger == LocalPlayer()) end
function P.SceauCamera()
    if not participant() then return false end
    local t = CurTime() - S.t0
    return t > T.noir1 and t < T.noir2
end

local HOOKS = {}

local function regul(x)
    local r = 0
    for i = 1, #x do r = r + x[i] * x[i] end
    return r * 0.0004
end

local function multi(ent, dofs, cout, departs, fixes)
    local mx, mc = nil, math.huge
    for _, d in ipairs(departs) do
        local x, c = IK.Resoudre(ent, dofs, cout, d, 30, fixes)
        if c < mc then mx, mc = x, c end
        if mc < 1 then break end
    end
    return mx, mc
end

-- poses affichées (mélange 0 → solution) : appliquées chaque image (tables calculées une fois)
local function appliquer(ent, t, k, extra)
    if not IsValid(ent) or not t then return end
    for nom, a in pairs(t) do
        local b = IK.Os(ent, nom)
        if b then
            local e = extra and extra[nom]
            if e then a = a + e end
            ent:ManipulateBoneAngles(b, a * k)
        end
    end
end

local function rendre(ent)
    if not IsValid(ent) then return end
    for _, c in ipairs({ "L", "R" }) do
        for _, d in ipairs(bras(c)) do
            local b = IK.Os(ent, d.nom)
            if b then ent:ManipulateBoneAngles(b, ZERO) end
        end
    end
    for nom in pairs(P.DoigtsPointe) do
        local b = IK.Os(ent, nom)
        if b then ent:ManipulateBoneAngles(b, ZERO) end
    end
end

-- recherche des poses en coroutine : quelques essais par image, la pose affichée remise avant de rendre la main
local function rechercher()
    local rec, ger = S.rec, S.ger
    local fwd = Angle(0, S.yaw, 0):Forward()
    local droite = Angle(0, S.yaw, 0):Right()
    -- budget : 3 ms de recherche par image, puis la pose affichée est remise et on rend la main
    S.essais, S.tRecherche = 0, SysTime()
    IK.Cede = function()
        S.essais = S.essais + 1
        if SysTime() - S.tranche > 0.003 then
            rendre(rec) rendre(ger)
            coroutine.yield()
        end
    end
    -- 1. la recrue : paume vers le ciel, tendue au milieu, entre elle et le gérant (main gauche qui croise un peu)
    local cibleR = rec:EyePos() + fwd * 16 - HAUT * 17 + droite * 2
    S.dofR = bras("L")
    -- le coude reste bas et loin des yeux : sinon l'avant-bras passe devant la vue de la recrue
    local oeilR = rec:EyePos()
    local osCoude = IK.Os(rec, "ValveBiped.Bip01_L_Forearm")
    S.xR, S.cR = multi(rec, S.dofR, function(e, x)
        local c, _, _, n = IK.RepereGauche(e)
        if not c or not osCoude then return 1e9 end
        local coude = e:GetBonePosition(osCoude)
        local haut = math.max(0, coude.z - (oeilR.z - 20))
        local pres = math.max(0, 16 - coude:Distance(oeilR))
        return c:DistToSqr(cibleR) + 60 * (1 - n:Dot(HAUT)) + 3 * haut * haut + 3 * pres * pres + regul(x)
    end, DEPARTS_R)
    rendre(ger)
    IK.Poser(rec, S.dofR, S.xR)
    local paume, doigts, _, n = IK.RepereGauche(rec)
    -- 2. le gérant : index au centre de la paume, doigt incliné vers elle ; sa main reste hors de la ligne de vue
    --    de la recrue (sinon, vue d'en haut, elle cache la paume) : elle arrive de son côté, plus bas que le regard
    S.dofG = bras("R")
    local cible = paume + n * 0.5
    local vue = paume - oeilR
    local longueur = vue:Length()
    vue:Normalize()
    -- un point du bras du gérant trop près de la ligne œil de la recrue → paume (hors des 3 derniers u, où le doigt
    -- touche) : pénalité ; on teste épaule-coude, coude, coude-main et main, des deux bras
    local function horsVue(a)
        local h = a - oeilR
        local le = h:Dot(vue)
        if le <= 0 or le > longueur - 3 then return 0 end
        local m = math.max(0, 6 - (h - vue * le):Length())
        return m * m
    end
    local function brasHorsVue(epaule, coude, main)
        return horsVue(main) + horsVue(coude) + horsVue((coude + main) * 0.5) + horsVue((epaule + coude) * 0.5)
    end
    local osMainG = IK.Os(ger, "ValveBiped.Bip01_R_Hand")
    local osCoudeG, osEpauleG = IK.Os(ger, "ValveBiped.Bip01_R_Forearm"), IK.Os(ger, "ValveBiped.Bip01_R_UpperArm")
    S.xG, S.cG = multi(ger, S.dofG, function(e, x)
        local p, dir = IK.BoutIndex(e)
        if not p or not osMainG or not osCoudeG then return 1e9 end
        local k = dir:Dot(n) + 0.75
        local epaule, coude, main = e:GetBonePosition(osEpauleG), e:GetBonePosition(osCoudeG), e:GetBonePosition(osMainG)
        -- coude sous l'épaule (bras qui tombe naturellement)
        local leve = math.max(0, coude.z - epaule.z + 2)
        return p:DistToSqr(cible) + 8 * k * k + 4 * brasHorsVue(epaule, coude, main) + 2 * leve * leve + regul(x)
    end, DEPARTS_G, P.DoigtsPointe)
    -- jacobienne du bout du doigt sur avant-bras (y) et main (p, y) : le doigt suivra la spirale par petites corrections
    S.suivi = { S.dofG[4], S.dofG[6], S.dofG[7] }
    local base = { S.xG[4], S.xG[6], S.xG[7] }
    local function eff(e) return (IK.BoutIndex(e)) end
    local sans = table.Copy(S.xG)
    sans[4], sans[6], sans[7] = 0, 0, 0
    S.J = IK.Jacobienne(ger, S.suivi, base, eff, IK.Table(S.dofG, sans, P.DoigtsPointe))
    S.dx = { 0, 0, 0 }
    -- 3. la main gauche du gérant soutient le dos de la main de la recrue, paume vers le haut, bras naturel : coude
    --    sous la main et sous l'épaule, tourné vers l'extérieur (sa gauche = la droite de la recrue)
    S.dofS = bras("L")
    local cibleS = paume - n * 2.4 - doigts * 0.5
    local osCoudeS, osEpauleS, osMainS = IK.Os(ger, "ValveBiped.Bip01_L_Forearm"), IK.Os(ger, "ValveBiped.Bip01_L_UpperArm"),
        IK.Os(ger, "ValveBiped.Bip01_L_Hand")
    S.xS, S.cS = multi(ger, S.dofS, function(e, x)
        local c, _, _, n2 = IK.RepereGauche(e)
        if not c or not osCoudeS then return 1e9 end
        local coude, epaule, main = e:GetBonePosition(osCoudeS), e:GetBonePosition(osEpauleS), e:GetBonePosition(osMainS)
        -- le bras plie vers le bas : coude sous le milieu épaule-main (jamais pointé vers le ciel)
        local pli = math.max(0, coude.z - (epaule.z + main.z) * 0.5 + 0.5)
        local sousEpaule = math.max(0, coude.z - epaule.z + 3)
        local dehors = math.max(0, -(coude - epaule):Dot(droite))
        return c:DistToSqr(cibleS) + 20 * (1 - n2:Dot(n)) + 4 * pli * pli + 3 * sousEpaule * sousEpaule
            + 1 * dehors * dehors + 4 * brasHorsVue(epaule, coude, main) + regul(x)
    end, DEPARTS_S)
    IK.Cede = nil
    rendre(rec) rendre(ger)
    S.tR, S.tG, S.tS = IK.Table(S.dofR, S.xR), IK.Table(S.dofG, S.xG), IK.Table(S.dofS, S.xS)
    S.pret = true
    S.tRecherche = SysTime() - S.tRecherche
end

local function finScene()
    if not S then return end
    IK.Cede = nil
    if S.coeurSon then S.coeurSon:Stop() end
    rendre(S.rec) rendre(S.ger)
    E.Retirer("ArkFS_Sceau", HOOKS)
    if ARK_CAM_CEDE then ARK_CAM_CEDE["ark_fs_sceau"] = nil end
    if ARK_CORPS_PP and ARK_CORPS_PP.Forcer then ARK_CORPS_PP.Forcer["ark_fs_sceau"] = nil end
    S = nil
end
P.FinSceau = finScene

net.Receive("ArkFS_Sceau", function()
    local debut = net.ReadBool()
    local rec, ger = net.ReadEntity(), net.ReadEntity()
    if not debut then
        if S and S.rec == rec then finScene() end
        return
    end
    local t0, yaw, code, codeGer = net.ReadFloat(), net.ReadFloat(), net.ReadString(), net.ReadString()
    local retrait = net.ReadBool()
    P.DemarrerSceau(rec, ger, t0, yaw, code, codeGer, retrait)
end)

--- Démarre la scène sur ce client (appelé par le message du serveur ; aussi par les bancs de tournage).
--- retrait : le gérant LÈVE le sceau (18/11) — même scène à l'envers : la marque est là, le doigt remonte la spirale
--- et l'encre se résorbe sous lui.
function P.DemarrerSceau(rec, ger, t0, yaw, code, codeGer, retrait)
    if not IsValid(rec) or not IsValid(ger) then return end
    local moi = LocalPlayer()
    -- spectateur trop loin : rien à calculer
    if rec ~= moi and ger ~= moi and rec:GetPos():DistToSqr(EyePos()) > 1200 * 1200 then return end
    if S then finScene() end
    if (rec == moi or ger == moi) and P.CinematiqueEnCours and P.CinematiqueEnCours() then P.FinCinematique() end
    S = { rec = rec, ger = ger, t0 = t0, yaw = yaw, code = code, codeGer = codeGer, etincelles = {}, retrait = retrait == true,
        dessin = { grave = 0, texture = 0, eteint = 1, battu = 0, braise = false } }
    S.dessin.etincelles = S.etincelles
    S.co = coroutine.create(rechercher)
    if participant() then
        if P.FermerTablette then P.FermerTablette() end
        S.coeurSon = CreateSound(moi, P.Sons.battement)
        S.coeurPic = 1
        ARK_CAM_CEDE = ARK_CAM_CEDE or {}
        ARK_CAM_CEDE["ark_fs_sceau"] = P.SceauCamera
        if ARK_CORPS_PP and ARK_CORPS_PP.Forcer then ARK_CORPS_PP.Forcer["ark_fs_sceau"] = P.SceauCamera end
    end
    E.Poser("ArkFS_Sceau", HOOKS)
end

-- ── chaque image ────────────────────────────────────────────────────────
local vCible = Vector()
HOOKS.Think = function()
    local t = CurTime() - S.t0
    if t > T.fin or not IsValid(S.rec) or not IsValid(S.ger) then finScene() return end
    -- recherche des poses, répartie sur les images ; elle attend que les corps soient en place (le serveur vient de
    -- les replacer, et relève un joueur accroupi : yeux fermés, personne ne le voit)
    if t > 0.45 and S.co and coroutine.status(S.co) ~= "dead" then
        S.tranche = SysTime()
        local ok, err = coroutine.resume(S.co)
        if not ok then ErrorNoHalt("[ArkFS] pose du sceau : " .. tostring(err) .. "\n") finScene() return end
    end
    -- sons des participants
    if participant() then
        if t >= T.coeurSon and not S.coeurParti then
            S.coeurParti = true S.coeurDebut = t
            S.coeurSon:PlayEx(0.8, P.BattementTon)
        end
        if S.coeurParti then
            local pic = P.BattementPics[S.coeurPic]
            if pic and t - S.coeurDebut >= pic * 100 / P.BattementTon then S.coeurPic = S.coeurPic + 1 S.dernierBattement = CurTime() end
        end
        if t >= T.fermer2 and not S.coeurFin then S.coeurFin = true S.coeurSon:ChangeVolume(0, 1.2) end
        if t >= T.touche and not S.sonTouche then S.sonTouche = true surface.PlaySound(P.Sons.sceau[1]) end
        if t >= T.trace - 0.05 and not S.sonMarque then S.sonMarque = true surface.PlaySound(P.Sons.marque) end
        if t >= T.sonAura and not S.sonAura then S.sonAura = true surface.PlaySound(P.Sons.aura) end
    end
    if not S.pret then return end
    -- bras : en place, tracé, puis rendus pendant le second noir
    local k = lisse(T.bras, T.brasPret, t) * (1 - lisse(T.fermer2, T.noir2 + 0.2, t))
    appliquer(S.rec, S.tR, k)
    -- le doigt suit la spirale : cible = point du tracé sur la paume (repère de la paume, qui bouge avec elle)
    local prog = lisse(T.trace, T.traceFin, t)
    local c, d, tr, n = P.RepereSceau(S.rec)
    if c and t > T.touche - 0.3 and t < T.traceFin + 0.3 then
        local u, v = P.PointSceau(S.retrait and (1 - prog) or prog)
        vCible:Set(P.PointPaume(c, d, tr, P.ReglageSceau.taille, u, v, 0.35, n))
        local bout = IK.BoutIndex(S.ger)
        if bout then
            local dx = IK.Pas(S.J, vCible - bout, 0.08)
            if dx then
                for i = 1, 3 do S.dx[i] = math.Clamp(S.dx[i] + dx[i] * 0.55, -28, 28) end
            end
        end
    else
        -- doigt qui se relève après le tracé
        for i = 1, 3 do S.dx[i] = S.dx[i] * 0.92 end
    end
    local lever = lisse(T.traceFin, T.traceFin + 0.8, t) * 6
    local extra = S.extra or {}
    S.extra = extra
    local F, H = S.suivi[1].nom, S.suivi[2].nom
    extra[F] = Angle(0, S.dx[1], 0)
    extra[H] = Angle(S.dx[2] - lever, S.dx[3], 0)
    appliquer(S.ger, S.tG, k, extra)
    appliquer(S.ger, S.tS, k)
    for nom, a in pairs(P.DoigtsPointe) do
        local b = IK.Os(S.ger, nom)
        if b then S.ger:ManipulateBoneAngles(b, a * k) end
    end
    -- état du sceau
    local dsn = S.dessin
    if S.retrait then
        -- la marque s'efface au contact du doigt, puis l'encre de la spirale le suit à rebours jusqu'au centre
        dsn.grave = 1 - prog
        dsn.texture = 1 - lisse(T.touche, T.trace + 0.4, t)
        dsn.eteint = 1
    else
        dsn.grave = prog
        dsn.texture = lisse(T.texture, T.textureFin, t)
        dsn.eteint = 1 - lisse(T.eteindre, T.fermer2 + 0.3, t) * 0.65   -- la marque reste, à peine éteinte
    end
    dsn.battu = S.dernierBattement and math.exp(-(CurTime() - S.dernierBattement) * 5) or 0
    dsn.braise = t >= T.touche and t < T.traceFin
    dsn.braiseK = lisse(T.touche, T.trace, t)
end

-- la braise au bout du doigt (le tracé suit le doigt réel, pas la cible)
HOOKS.PostDrawTranslucentRenderables = function(_, ciel)
    if ciel or not S.pret then return end
    local t = CurTime() - S.t0
    if t < T.touche - 0.1 and not S.retrait then return end   -- au retrait, la marque est déjà là
    local c, d, tr, n = P.RepereSceau(S.rec)
    if not c then return end
    P.DessinerSceau(c, d, tr, n, S.dessin)
end

-- participants : immobiles, à la première personne, regard posé sur la paume
HOOKS.CreateMove = function(cmd)
    if not participant() then return end
    cmd:ClearMovement()
    cmd:RemoveKey(IN_ATTACK) cmd:RemoveKey(IN_ATTACK2) cmd:RemoveKey(IN_JUMP) cmd:RemoveKey(IN_DUCK) cmd:RemoveKey(IN_USE)
end

-- le gérant : plan de cinéma de côté (sa propre poitrine cacherait la main à la première personne), qui tourne
-- lentement autour des deux mains ; la caméra ne passe jamais dans un mur
local trCam = { mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), mask = MASK_SOLID_BRUSHONLY }
local function vueGerant(ply, t)
    local c = S.pret and P.RepereSceau(S.rec)
    c = c and Vector(c) or (S.rec:GetPos() + Vector(0, 0, 46))
    local tour = S.yaw - 90 + 18 * math.sin(t * 0.22) + 14 -- côté de la main qui écrit
    local voulu = c + Angle(0, tour, 0):Forward() * 40 + Vector(0, 0, 24)
    trCam.start, trCam.endpos = c, voulu
    local pos = util.TraceHull(trCam).HitPos
    S.camG = S.camG and LerpVector(math.min(1, FrameTime() * 4), S.camG, pos) or pos
    return { origin = S.camG, angles = (c - S.camG):Angle(), fov = 48, drawviewer = true, znear = 1.5 }
end

HOOKS.CalcView = function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() or not P.SceauCamera() then return end
    local t = CurTime() - S.t0
    if ply == S.ger then return vueGerant(ply, t) end
    -- l'œil réellement utilisé (le corps à la première personne l'avance quand on regarde en bas) : image précédente
    local oeil = S.oeil or ply:EyePos()
    local cible = S.pret and P.RepereSceau(S.rec)
    local vise
    if cible then
        local a = (cible - oeil):Angle()
        vise = Angle(math.Clamp(a.p, 15, 80), a.y + (ply == S.rec and 3 or -3), 0)
    else
        vise = Angle(50, S.yaw + (ply == S.rec and 0 or 180), 0)
    end
    S.vise = S.vise and LerpAngle(math.min(1, FrameTime() * 6), S.vise, vise) or vise
    local respire = Angle(math.sin(t * 1.3) * 0.4, math.sin(t * 0.8) * 0.3, math.sin(t * 0.6) * 0.3)
    -- gros plan sur la paume pendant le tracé
    local zoom = lisse(T.vu, T.touche, t) * (1 - lisse(T.texte + 1.2, T.fermer2, t))
    local view = { origin = ply:EyePos(), angles = S.vise + respire, fov = 62 - 16 * zoom, drawviewer = true, znear = 1.5 }
    if ARK_CORPS_PP and ARK_CORPS_PP.Appliquer and ARK_CORPS_PP.Appliquer(ply, view) then
        S.oeil = view.origin
        return view
    end
    view.drawviewer = false
    return view
end

HOOKS.RenderScreenspaceEffects = function()
    if not participant() then return end
    local t = CurTime() - S.t0
    E.Ambiance(lisse(T.noir1, T.ouvrir1, t) * (1 - lisse(T.fermer2, T.noir2, t)))
end

HOOKS.HUDShouldDraw = function()
    if participant() then return false end
end

local function fermeture(t)
    if t < T.noir1 then return lisse(T.fermer1, T.noir1, t)
    elseif t < T.ouvrir1 then return 1
    elseif t < T.vu then return 1 - lisse(T.ouvrir1, T.vu, t)
    elseif t < T.fermer2 then return 0
    elseif t < T.noir2 then return lisse(T.fermer2, T.noir2, t)
    elseif t < T.ouvrir2 then return 1 end
    return 1 - lisse(T.ouvrir2, T.fin, t)
end

HOOKS.PostDrawHUD = function()
    if not participant() then return end
    local W, H = ScrW(), ScrH()
    local s = H / 1080
    local t = CurTime() - S.t0
    local pp = lisse(T.noir1, T.ouvrir1, t) * (1 - lisse(T.fermer2, T.noir2, t))
    local battu = S.dessin.battu
    E.Vignette(W, H, (0.12 + 0.2 * lisse(T.trace, T.traceFin, t) + 0.3 * battu) * (pp > 0 and pp or lisse(0, 0.4, t) * 0.6), battu)
    if pp > 0 and t > T.texte then
        local a = 255 * (1 - lisse(T.eteindre, T.texteFin, t))
        local moi = LocalPlayer()
        local ligne, sig
        if S.retrait then
            ligne = moi == S.rec and "Ton sceau est levé. Tu n'appartiens plus aux forces spéciales." or "Sceau levé."
            sig = moi == S.rec and ("— " .. S.codeGer .. ", gérant") or (S.code .. " est libéré de son serment.")
        else
            ligne = moi == S.rec and "Tu portes désormais le sceau des forces spéciales." or "Sceau apposé."
            sig = moi == S.rec and ("— " .. S.codeGer .. ", gérant  ·  nom de code " .. S.code) or ("Nom de code : " .. S.code)
        end
        local n = E.TexteEcrit(ligne, "ArkFS_Texte", W / 2, H * 0.8, S.t0 + T.texte, 246, 241, 232, a, T.parLettre, T.fondLettre)
        E.TexteEcrit(sig, "ArkFS_Signature", W / 2, H * 0.8 + 56 * s, S.t0 + T.texte + n * T.parLettre + 0.25,
            236, 178, 166, a, T.parLettre, T.fondLettre)
    end
    E.Flou(W, H, (1 - lisse(T.ouvrir1, T.vu + 0.3, t)) * (t > T.noir1 and 1 or 0) + (1 - lisse(T.ouvrir2, T.fin, t)) * (t > T.noir2 and 1 or 0))
    E.Paupieres(W, H, fermeture(t))
end

