-- oink.industries
-- lua source: addons/ark_forces_speciales/lua/ark_fs/cl_cinematique.lua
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

-- Forces spéciales : la convocation vue par l'agent. Les yeux se ferment, se rouvrent à la première personne sur sa
-- main gauche tendue, paume vers soi ; une braise grave le sceau rouge au creux de la paume, l'ordre s'écrit lettre à
-- lettre en serif, signé du nom de code du chef ; le sceau s'éteint, les yeux se ferment, la vue revient.
--
-- Les hooks ne sont posés que le temps de la cinématique (rien ne tourne le reste du temps). La caméra de jeu cède la
-- vue (ARK_CAM_CEDE) et le corps à la première personne (ARK_CORPS_PP) est imposé pendant la scène.
-- Outils d'écran partagés avec la pose du sceau (cl_sceau.lua) : P.Ecran.
local P = ARK_FS
local lisse, rgba = P.Lisse, P.Rgba
local MAT = P.MAT

-- ── polices (serif de la référence ; noms propres à ce système) ─────────
local function polices()
    local s = ScrH() / 1080
    surface.CreateFont("ArkFS_Texte", { font = "Georgia", size = math.Round(40 * s), weight = 400, antialias = true, extended = true })
    surface.CreateFont("ArkFS_Signature", { font = "Georgia", size = math.Round(27 * s), weight = 400, italic = true, antialias = true, extended = true })
end
polices()
hook.Add("OnScreenSizeChanged", "ArkFS_Polices", polices)

local VIGNETTE = Material(P.Mat.vignette, "smooth")
local FLOU = Material("pp/blurscreen")

-- ════════════════════════════════════════════════════════════════════════
-- Outils d'écran (paupières, texte écrit, flou de réveil, vignette)
-- ════════════════════════════════════════════════════════════════════════
local E = {}
P.Ecran = E

-- paupières : ferme 0 ouvert → 1 fermé ; deux paupières noires au bord en amande, adouci (tables réutilisées)
local N_PAUP = 24
local bord = {}
local poly = { {}, {}, {}, {} }
for i = 0, N_PAUP do bord[i] = 0 end
function E.Paupieres(W, H, ferme)
    if ferme <= 0 then return end
    local demi = H * 0.5 * ferme
    local courbe = H * 0.11 * math.min(1, ferme * 1.6) * (1 - ferme * 0.85)
    draw.NoTexture()
    for passe = 1, 2 do
        local haut = passe == 1
        for i = 0, N_PAUP do
            local u = (i / N_PAUP) * 2 - 1
            local bombe = courbe * (1 - u * u)
            bord[i] = haut and math.max(0, demi - bombe) or math.min(H, H - demi + bombe)
        end
        for i = 1, N_PAUP do
            local x1, x2, y1, y2 = W * (i - 1) / N_PAUP, W * i / N_PAUP, bord[i - 1], bord[i]
            if haut then
                poly[1].x, poly[1].y, poly[2].x, poly[2].y = x1, 0, x2, 0
                poly[3].x, poly[3].y, poly[4].x, poly[4].y = x2, y2, x1, y1
            else
                poly[1].x, poly[1].y, poly[2].x, poly[2].y = x1, y1, x2, y2
                poly[3].x, poly[3].y, poly[4].x, poly[4].y = x2, H, x1, H
            end
            surface.SetDrawColor(0, 0, 0, 255)
            surface.DrawPoly(poly)
            for k = 1, 6 do
                local d = haut and k * 3 or -k * 3
                surface.SetDrawColor(0, 0, 0, 180 * (1 - k / 7) * math.min(1, ferme * 3))
                surface.DrawLine(x1, y1 + d, x2, y2 + d)
            end
        end
    end
end

-- texte qui s'écrit lettre à lettre (fondu + légère montée), ombre douce ; rend le nombre de lettres
local OMBRES = { { 2, 2 }, { -1, 2 }, { 2, -1 }, { 0, 3 } }
function E.TexteEcrit(txt, police, x, y, t0, r, g, b, a, parLettre, fondu)
    surface.SetFont(police)
    local w = surface.GetTextSize(txt)
    local cx = x - w / 2
    local i = 0
    local maintenant = CurTime()
    for _, c in utf8.codes(txt) do
        local ch = utf8.char(c)
        local k = lisse(0, fondu, maintenant - t0 - i * parLettre)
        if k > 0 then
            local monte = (1 - k) * 6
            for _, o in ipairs(OMBRES) do
                draw.SimpleText(ch, police, cx + o[1], y + o[2] + monte, rgba(0, 0, 0, 95 * k * a / 255))
            end
            draw.SimpleText(ch, police, cx, y + monte, rgba(r, g, b, a * k))
        end
        cx = cx + surface.GetTextSize(ch)
        i = i + 1
    end
    return i
end

function E.Flou(W, H, k)
    if k <= 0.02 then return end
    surface.SetMaterial(FLOU)
    surface.SetDrawColor(255, 255, 255, 255)
    for i = 1, 3 do
        FLOU:SetFloat("$blur", k * 6 * i / 3)
        FLOU:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(0, 0, W, H)
    end
end

function E.Vignette(W, H, v, battu)
    if v <= 0 then return end
    surface.SetMaterial(VIGNETTE)
    surface.SetDrawColor(255, 255, 255, 255 * math.min(1, v))
    local g = 1 + 0.02 * battu
    surface.DrawTexturedRect(W / 2 - W * 0.55 * g, H / 2 - H * 0.55 * g, W * 1.1 * g, H * 1.1 * g)
end

local CM = { ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0, ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0 }
function E.Ambiance(pp)
    if pp <= 0 then return end
    DrawToyTown(3, ScrH() * 0.38 * pp)
    CM["$pp_colour_addr"] = 0.015 * pp
    CM["$pp_colour_brightness"] = -0.02 * pp
    CM["$pp_colour_contrast"] = 1 + 0.06 * pp
    CM["$pp_colour_colour"] = 1 - 0.18 * pp
    DrawColorModify(CM)
end

-- hooks posés le temps d'une scène, retirés à la fin
function E.Poser(nom, hooks)
    for ev, f in pairs(hooks) do hook.Add(ev, nom, f) end
end
function E.Retirer(nom, hooks)
    for ev in pairs(hooks) do hook.Remove(ev, nom) end
end

-- ════════════════════════════════════════════════════════════════════════
-- Le sceau dessiné sur une paume (convocation et pose du sceau)
-- ════════════════════════════════════════════════════════════════════════
-- repère du creux de la paume gauche (ValveBiped) : sens 1 = côté paume (+Right ; vérifié au banc : côté -Right on
-- voit les ongles, c'est le dos de la main)
P.ReglageSceau = { avance = 2.6, decale = 0.4, hauteur = 0.9, taille = 2.5, sens = 1 }

local vC, vD, vT, vN, vPt, vS = Vector(), Vector(), Vector(), Vector(), Vector(), Vector()
function P.RepereSceau(ent)
    local b = P.IK.Os(ent, "ValveBiped.Bip01_L_Hand")
    if not b then return nil end
    local m = ent:GetBoneMatrix(b)
    if not m then return nil end
    local pos, ang = m:GetTranslation(), m:GetAngles()
    local R = P.ReglageSceau
    vD:Set(ang:Forward()) vT:Set(ang:Up()) vN:Set(ang:Right()) vN:Mul(R.sens)
    vC:Set(pos)
    vC:Add(vD * R.avance) vC:Add(vT * R.decale) vC:Add(vN * R.hauteur)
    return vC, vD, vT, vN
end

local function point(c, d, t, S, u, v, dehors, n)
    vPt:Set(c)
    vPt.x = vPt.x + t.x * u * S + d.x * v * S + n.x * dehors
    vPt.y = vPt.y + t.y * u * S + d.y * v * S + n.y * dehors
    vPt.z = vPt.z + t.z * u * S + d.z * v * S + n.z * dehors
    return vPt
end
P.PointPaume = point

-- e : { grave (0-1 tracé), texture (0-1 marque finale), eteint (1 → 0), battu (0-1), braise (bool), etincelles = {} }
function P.DessinerSceau(c, d, t, n, e)
    local S = P.ReglageSceau.taille
    -- seulement quand la paume est tournée vers nous (dessiné par-dessus : la paume n'est pas plane)
    vS:Set(EyePos()) vS:Sub(c) vS:Normalize()
    local face = math.Clamp(n:Dot(vS) * 3, 0, 1)
    if face <= 0 then return end
    local eteint = e.eteint * face
    cam.IgnoreZ(true)
    -- 1. braise au bout du tracé
    if e.braise then
        render.SetMaterial(MAT.braise)
        local u, v = P.PointSceau(e.grave)
        local p = point(c, d, t, S, u, v, 0.15, n)
        local f = 0.8 + 0.4 * math.sin(CurTime() * 40)
        local a = (e.braiseK or 1) * face
        render.DrawSprite(p, 1.6 * f * a, 1.6 * f * a, rgba(255, 200, 120, 255))
        render.DrawSprite(p, 4.5 * a, 4.5 * a, rgba(255, 70, 30, 160))
        if e.etincelles and math.random() < FrameTime() * 30 then
            e.etincelles[#e.etincelles + 1] = { p = Vector(p), v = n * math.Rand(2, 6) + VectorRand() * 2, t = CurTime() }
        end
    end
    -- 2. le tracé déjà gravé : points rouges serrés le long de la spirale, le bout encore chaud
    if e.texture < 1 and e.grave > 0 then
        render.SetMaterial(MAT.braise)
        local nPts = math.floor(160 * e.grave)
        for i = 0, nPts do
            local u, v, l = P.PointSceau(i / 160)
            local chaud = math.Clamp(1 - (e.grave - i / 160) * 6, 0, 1)
            local s = l * S * 1.15
            render.DrawSprite(point(c, d, t, S, u, v, 0.05, n), s, s, rgba(255, 40 + 140 * chaud, 20 + 60 * chaud, 255 * (1 - e.texture) * eteint))
        end
    end
    -- 3. la marque finale posée sur la peau, et son halo qui bat avec le cœur
    if e.texture > 0 then
        render.SetMaterial(MAT.sceau)
        render.DrawQuadEasy(c, n, S * 1.25, S * 1.25, rgba(255, 255, 255, 255 * e.texture * eteint), 0)
        render.SetMaterial(MAT.halo)
        local h = (0.35 + 0.65 * e.battu) * e.texture * eteint
        render.DrawQuadEasy(point(c, d, t, S, 0, 0, 0.05, n), n, S * 1.55, S * 1.55, rgba(255 * h, 90 * h, 60 * h, 255), 0)
    end
    -- 4. étincelles et cendres
    if e.etincelles then
        render.SetMaterial(MAT.braise)
        for i = #e.etincelles, 1, -1 do
            local x = e.etincelles[i]
            local k = (CurTime() - x.t) / 0.7
            if k > 1 then table.remove(e.etincelles, i) else
                vPt:Set(x.v) vPt:Mul(k) vPt:Add(x.p) vPt.z = vPt.z + 3 * k * k
                render.DrawSprite(vPt, 0.6 * (1 - k), 0.6 * (1 - k), rgba(255, 150, 60, 255 * (1 - k)))
            end
        end
    end
    cam.IgnoreZ(false)
end

-- ════════════════════════════════════════════════════════════════════════
-- La convocation
-- ════════════════════════════════════════════════════════════════════════
local T = {
    fermer1 = 0.0, noir1 = 0.4, ouvrir1 = 1.05, vu = 1.55,
    braise = 1.35, grave = 1.6, graveFin = 3.1,
    texte = 2.05, parLettre = 0.042, fondLettre = 0.28,
    eteindre = 6.35, texteFin = 6.6, fermer2 = 7.05, noir2 = 7.45, ouvrir2 = 7.95, fin = 8.45,
    coeurSon = 0.55, sonAura = 6.25,
}
P.TempsCinematique = T

-- bras gauche tendu devant soi, PAUME vers les yeux, doigts vers le haut (décalages ajoutés à l'animation)
P.PoseBras = {
    ["ValveBiped.Bip01_L_UpperArm"] = Angle(-30, -15, 0),
    ["ValveBiped.Bip01_L_Forearm"] = Angle(0, -90, 270),
    ["ValveBiped.Bip01_L_Hand"] = Angle(-30, 0, 0),
}
local ZERO = Angle(0, 0, 0)

local C = nil -- convocation en cours
function P.CameraActive() return C ~= nil and CurTime() - C.t0 > T.noir1 and CurTime() - C.t0 < T.noir2 end
function P.CinematiqueEnCours() return C ~= nil end

local function oeilEtVue(ply)
    local b = P.IK.Os(ply, "ValveBiped.Bip01_L_Hand")
    local m = b and ply:GetBoneMatrix(b)
    return m and m:GetTranslation()
end

local HOOKS = {}

function P.LancerCinematique(d)
    local ply = LocalPlayer()
    if not IsValid(ply) or (P.SceauEnCours and P.SceauEnCours()) then return end
    if C then P.FinCinematique() end
    C = d
    C.t0 = CurTime()
    C.ang = Angle(0, ply:EyeAngles().y, 0)
    C.pose = false
    C.etincelles = {}
    C.coeurSon = CreateSound(ply, P.Sons.battement)
    C.coeurPic = 1
    C.dessin = { grave = 0, texture = 0, eteint = 1, battu = 0, braise = false, etincelles = C.etincelles }
    ARK_CAM_CEDE = ARK_CAM_CEDE or {}
    ARK_CAM_CEDE["ark_fs_convocation"] = P.CameraActive
    if ARK_CORPS_PP and ARK_CORPS_PP.Forcer then ARK_CORPS_PP.Forcer["ark_fs_convocation"] = P.CameraActive end
    E.Poser("ArkFS_Cinematique", HOOKS)
    hook.Run("ArkFS_Cinematique", true, d)
end

function P.FinCinematique()
    if not C then return end
    local ply = LocalPlayer()
    if C.coeurSon then C.coeurSon:Stop() end
    if IsValid(ply) then
        for nom in pairs(P.PoseBras) do
            local b = P.IK.Os(ply, nom)
            if b then ply:ManipulateBoneAngles(b, ZERO) end
        end
    end
    E.Retirer("ArkFS_Cinematique", HOOKS)
    if ARK_CAM_CEDE then ARK_CAM_CEDE["ark_fs_convocation"] = nil end
    if ARK_CORPS_PP and ARK_CORPS_PP.Forcer then ARK_CORPS_PP.Forcer["ark_fs_convocation"] = nil end
    local fini = C
    C = nil
    hook.Run("ArkFS_Cinematique", false, fini)
    if P.ApresConvocation then P.ApresConvocation(fini) end
end

-- En combat, pas de scène : elle fige l'agent 8 s, les yeux fermés, pendant qu'on le frappe (report joueurs, 12/2026).
-- L'ordre arrive quand même : le son de la marque, puis la carte (message, lieu, repère, shunshin) tout de suite.
-- Pas d'invulnérabilité à la place : n'importe quel chef, capitaine ou Kage du village pourrait en faire un bouclier.
function P.EnCombat(ply)
    return IsValid(ply) and (ply:GetNWBool("Ark_InCombat", false) or ply:GetNWBool("InCombatMode", false))
end

function P.ConvocationSansScene(d)
    if C then P.FinCinematique() end
    surface.PlaySound(P.Sons.marque)
    -- la carte retire la durée de la scène à la fenêtre de shunshin : ici il n'y a pas eu de scène
    if d.fenetre then d.fenetre = d.fenetre + T.fin end
    if P.ApresConvocation then P.ApresConvocation(d) end
end

function P.RecevoirConvocation(d)
    if P.EnCombat(LocalPlayer()) then return P.ConvocationSansScene(d) end
    P.LancerCinematique(d)
end

net.Receive("ArkFS_Convocation", function()
    local d = { message = net.ReadString(), chef = net.ReadString(), rang = net.ReadString(), lieu = net.ReadString(),
        pos = net.ReadVector(), aCotes = net.ReadBool(), fenetre = net.ReadFloat() }
    P.RecevoirConvocation(d)
end)

-- pose, sons, temps
HOOKS.Think = function()
    local ply = LocalPlayer()
    local t = CurTime() - C.t0
    if t > T.fin or not ply:Alive() then P.FinCinematique() return end
    -- pris à partie pendant la scène : elle s'arrête, la carte garde tout le temps de shunshin restant
    if P.EnCombat(ply) then
        if C.fenetre then C.fenetre = C.fenetre - t + T.fin end
        P.FinCinematique()
        return
    end
    -- cœur : le son part dans le noir ; le halo bat sur ses coups (P.BattementPics, au ton joué)
    if t >= T.coeurSon and not C.coeurParti then
        C.coeurParti = true
        C.coeurDebut = t
        C.coeurSon:PlayEx(0.85, P.BattementTon)
    end
    if C.coeurParti then
        local pic = P.BattementPics[C.coeurPic]
        if pic and t - C.coeurDebut >= pic * 100 / P.BattementTon then
            C.coeurPic = C.coeurPic + 1
            C.dernierBattement = CurTime()
        end
    end
    -- bras : posé pendant le noir, retiré pendant le second noir
    local pose = t > T.noir1 + 0.1 and t < T.noir2 + 0.05
    if pose ~= C.pose then
        C.pose = pose
        for nom, a in pairs(P.PoseBras) do
            local b = P.IK.Os(ply, nom)
            if b then ply:ManipulateBoneAngles(b, pose and a or ZERO) end
        end
    end
    -- sons : la marque qui se grave, l'aura avant que les yeux se ferment, le cœur qui s'éteint avec la vue
    if t >= T.grave - 0.05 and not C.sonMarque then C.sonMarque = true surface.PlaySound(P.Sons.marque) end
    if t >= T.sonAura and not C.sonAura then C.sonAura = true surface.PlaySound(P.Sons.aura) end
    if t >= T.fermer2 and not C.coeurFin then C.coeurFin = true C.coeurSon:ChangeVolume(0, 1.2) end
    -- état du sceau
    local dsn = C.dessin
    dsn.grave = lisse(T.grave, T.graveFin, t)
    dsn.texture = lisse(T.graveFin - 0.25, T.graveFin + 0.2, t)
    dsn.eteint = 1 - lisse(T.eteindre, T.fermer2, t)
    dsn.battu = C.dernierBattement and math.exp(-(CurTime() - C.dernierBattement) * 5) or 0
    dsn.braise = t >= T.braise and t < T.graveFin
    dsn.braiseK = lisse(T.braise, T.grave, t)
end

-- on ne bouge pas pendant la convocation
HOOKS.CreateMove = function(cmd)
    cmd:ClearMovement()
    cmd:RemoveKey(IN_ATTACK) cmd:RemoveKey(IN_ATTACK2) cmd:RemoveKey(IN_JUMP) cmd:RemoveKey(IN_DUCK) cmd:RemoveKey(IN_USE)
end

-- caméra à la première personne, posée sur la main (un peu à sa gauche pour la laisser à droite du cadre)
HOOKS.CalcView = function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() or not P.CameraActive() then return end
    local t = CurTime() - C.t0
    ply:SetupBones()
    local main = oeilEtVue(ply)
    local oeil = ply:EyePos()
    local vise = C.ang
    if main then
        local a = (main - oeil):Angle()
        vise = Angle(math.Clamp(a.p + 6, 10, 60), a.y + 9, 0)
    end
    C.vise = C.vise and LerpAngle(FrameTime() * 5, C.vise, vise) or vise
    local respire = Angle(math.sin(t * 1.3) * 0.6, math.sin(t * 0.8) * 0.5, math.sin(t * 0.6) * 0.4)
    local view = { origin = oeil, angles = C.vise + respire, fov = 62, drawviewer = true, znear = 1.5 }
    if ARK_CORPS_PP and ARK_CORPS_PP.Appliquer and ARK_CORPS_PP.Appliquer(ply, view) then return view end
    view.drawviewer = false
    return view
end

HOOKS.PostDrawTranslucentRenderables = function(_, ciel)
    if ciel then return end
    local t = CurTime() - C.t0
    if t < T.braise or t > T.fermer2 + 0.2 then return end
    local c, d, tr, n = P.RepereSceau(LocalPlayer())
    if not c then return end
    P.DessinerSceau(c, d, tr, n, C.dessin)
    -- cendres qui montent à l'extinction
    if t > T.eteindre and t < T.fermer2 and math.random() < FrameTime() * 25 then
        local u, v = P.PointSceau(math.random())
        C.etincelles[#C.etincelles + 1] = { p = Vector(point(c, d, tr, P.ReglageSceau.taille, u, v, 0, n)),
            v = n * math.Rand(1, 3) + Vector(0, 0, math.Rand(2, 5)), t = CurTime() }
    end
end

HOOKS.RenderScreenspaceEffects = function()
    local t = CurTime() - C.t0
    E.Ambiance(lisse(T.noir1, T.ouvrir1, t) * (1 - lisse(T.fermer2, T.noir2, t)))
end

-- tout le HUD se retire (celui du serveur compris) ; la scène se dessine dans PostDrawHUD
HOOKS.HUDShouldDraw = function() return false end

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
    local W, H = ScrW(), ScrH()
    local s = H / 1080
    local t = CurTime() - C.t0
    local pp = lisse(T.noir1, T.ouvrir1, t) * (1 - lisse(T.fermer2, T.noir2, t))
    local battu = C.dessin.battu
    E.Vignette(W, H, (0.15 + 0.25 * lisse(T.grave, T.graveFin, t) + 0.35 * battu) * (pp > 0 and pp or lisse(0, 0.4, t) * 0.6), battu)
    if pp > 0 and t > T.texte then
        local a = 255 * (1 - lisse(T.eteindre, T.texteFin, t))
        local n = E.TexteEcrit(C.message, "ArkFS_Texte", W / 2, H * 0.78, C.t0 + T.texte, 246, 241, 232, a, T.parLettre, T.fondLettre)
        local tSig = C.t0 + T.texte + n * T.parLettre + 0.25
        E.TexteEcrit("— " .. C.chef .. ", " .. string.lower(C.rang), "ArkFS_Signature", W / 2, H * 0.78 + 56 * s, tSig,
            236, 178, 166, a, T.parLettre, T.fondLettre)
    end
    E.Flou(W, H, (1 - lisse(T.ouvrir1, T.vu + 0.3, t)) * (t > T.noir1 and 1 or 0) + (1 - lisse(T.ouvrir2, T.fin, t)) * (t > T.noir2 and 1 or 0))
    E.Paupieres(W, H, fermeture(t))
end

