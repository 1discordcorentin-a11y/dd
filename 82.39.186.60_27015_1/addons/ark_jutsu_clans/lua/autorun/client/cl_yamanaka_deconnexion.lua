-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_yamanaka_deconnexion.lua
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

-- Deconnexion des Esprits — ce qu'on voit.
--
-- TROIS REGARDS SUR LA MEME TECHNIQUE :
--   CEUX QUI REGARDENT  le dome (celui de la barriere, en violet) part du
--                       Yamanaka en onde, un anneau court au sol sur son front.
--                       Chaque esprit tranche laisse au-dessus de sa tete un
--                       fil de lumiere coupe en deux : le bout bas reste
--                       accroche au crane, le bout haut derive et s'eteint.
--   LE YAMANAKA         ses mains s'allument, la petite image du clan passe a
--                       l'ecran, puis le compte des esprits qu'il a coupes.
--   LA VICTIME          le plan du clan tombe sur son ecran (les mains), puis
--                       sa vue SORT de son corps : elle flotte au-dessus de
--                       lui et le regarde, debout et vide. Le monde se
--                       decolore, les sons s'etouffent, le coeur bat. Pour
--                       revenir, elle reproduit les sequences qu'on lui
--                       montre. Au retour, les yeux clignent et la vue
--                       rentre dans le corps.
--
-- AUCUNE LOGIQUE DE JEU ICI : qui est coupe, combien de temps, ce qui
-- reconnecte — tout est decide par le serveur. Ce fichier dessine.
--
-- AUCUN HOOK PERMANENT. Les hooks sont poses quand un dome ou un esprit coupe
-- apparait, retires quand tout est fini (OPTIMISATION.md §1) : sans
-- Deconnexion en cours, ce fichier ne coute rien.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

ARK_YAM_DECO = ARK_YAM_DECO or {}
local D = ARK_YAM_DECO

-- Etat GLOBAL : un rechargement a chaud doit retrouver ce qu'il faut eteindre
-- (modeles du dome, sons, filtre audio). La purge est en fin de fichier.
D.CL = D.CL or {}
local C = D.CL

local RNDX = include("rndx.lua")

-- ───────────────────────────────────────────────────────────────
-- Ressources
-- ───────────────────────────────────────────────────────────────
-- Le dome de la barriere du clan : meme modele, teinte differente.
local MODELE       = "models/slayn/arkaia/arkaia_spherejutsu2/arkaia_spherejutsu2.mdl"
local RAYON_MODELE = 18.25     -- rayon du modele a l'echelle 1 (en-tete du .mdl)

-- Le plan du clan : les mains jointes du Yamanaka (item Workshop 4).
local PLAN_CHEMIN = "arkaia/slayn/158/yamanaka.png"
local PLAN_W, PLAN_H = 1536, 1024

local MAT_GLOW   = Material("sprites/light_glow02_add")
local MAT_FIL    = Material("sprites/physbeam")
local MAT_ANNEAU = Material("effects/select_ring")
-- Degrades du jeu de base : -u opaque en haut, -d en bas, -l a gauche, -r a droite.
local MAT_GRAD_U = Material("vgui/gradient-u")
local MAT_GRAD_D = Material("vgui/gradient-d")
local MAT_GRAD_L = Material("vgui/gradient-l")
local MAT_GRAD_R = Material("vgui/gradient-r")

local SND_DOME    = "ark_yamanaka/dimension.wav"
-- En BOUCLE : toujours emis sur une entite, toujours coupe par StopSound.
local SND_COEUR   = "player/heartbeat1.wav"
local SND_BOURDON = "ambient/levels/citadel/field_loop2.wav"
local SND_RETOUR  = "ambient/levels/citadel/weapon_disintegrate2.wav"
local SND_PAS_OK  = "buttons/button14.wav"
local SND_PAS_KO  = "buttons/button10.wav"

-- ───────────────────────────────────────────────────────────────
-- Reglages de mise en scene (purement visuels)
-- ───────────────────────────────────────────────────────────────
local FONDU_DOME   = 0.9    -- disparition du dome apres les coupures (s)
local REPLI_DOME   = 0.45   -- repli d'un dome dont l'ouverture est interrompue (s)
local OPACITE_TENUE = 0.40  -- le dome qui tient ses esprits, en retrait
local MAX_DOMES    = 6      -- garde-fou : jamais plus de modeles que ca
local PORTEE_DOME  = 6000   -- au-dela, on ne dessine pas le dome
local PORTEE_FIL   = 3000   -- au-dela, on ne dessine pas les fils

local PLAN_ENTREE, PLAN_TENUE, PLAN_SORTIE = 0.12, 0.45, 0.55
local SIGNE_DUREE  = 1.15   -- petite image du clan chez le lanceur (s)
local BILAN_DUREE  = 1.8
local RETOUR       = 0.5    -- retour de la vue dans le corps, avant l'heure (s)
local MOT_DUREE    = 1.4    -- phrase de retour

-- Teinte du dome (modulation du materiau) : le violet du clan.
local TEINTE_R, TEINTE_G, TEINTE_B = 0.80, 0.52, 1.00

-- ───────────────────────────────────────────────────────────────
-- Scratch : zero allocation par frame (OPTIMISATION.md §2)
-- ───────────────────────────────────────────────────────────────
local HAUT = Vector(0, 0, 1)
local BORNES_MIN = Vector(-4096, -4096, -4096)
local BORNES_MAX = Vector(4096, 4096, 4096)

local COL_ANNEAU   = Color(200, 150, 255, 0)
local COL_ANNEAU2  = Color(140, 225, 255, 0)
local COL_FLASH    = Color(205, 160, 255, 0)
local COL_MAINS    = Color(190, 140, 255, 0)
local COL_FIL      = Color(160, 232, 255, 0)
local COL_FIL_HAUT = Color(196, 156, 255, 0)
local COL_FRONT    = Color(200, 140, 255, 0)
local COL_ETIN     = Color(240, 248, 255, 0)

local POS_ANNEAU = Vector()
local POS_FLASH  = Vector()
local POS_FRONT  = Vector()
local FIL_BAS  = { Vector(), Vector(), Vector(), Vector() }
local FIL_HAUT = { Vector(), Vector(), Vector(), Vector(), Vector() }

local V_ESPRIT = Vector()
local V_REGARD = Vector()

-- HUD
local COL_VOILE   = Color(14, 6, 26, 0)
local COL_PLAN    = Color(255, 255, 255, 0)
local COL_NOIR    = Color(0, 0, 0, 0)
local COL_TITRE   = Color(226, 205, 250, 0)
local COL_SOUS    = Color(170, 152, 196, 0)
local COL_BARRE_F = Color(28, 18, 42, 0)
local COL_BARRE   = Color(186, 140, 250, 0)
local COL_CASE    = Color(20, 16, 30, 0)
local COL_CADRE   = Color(150, 90, 190, 0)
local COL_FLECHE  = Color(255, 255, 255, 0)
local COL_SIGNE   = Color(255, 255, 255, 0)

-- Une fleche = un triangle. Trois sommets reutilises a chaque dessin :
-- surface.DrawPoly lit la table sur le champ, une seule suffit.
local POLY = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

-- Correction colorimetrique HOISTEE et propre a ce site : mat_colourmodify
-- garde ses cles d'un appel a l'autre (OPTIMISATION.md §2).
local PP = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

local TXT_TITRE   = "ESPRIT DÉCONNECTÉ"
local TXT_ATTENTE = "Ton esprit flotte hors de ton corps…"
local TXT_REPRISE = "Reproduis la séquence (Z Q S D) pour revenir plus vite"
local TXT_RETOUR  = {
    [D.FIN_DOULEUR or 1] = "Le choc te ramène à toi",
    [D.FIN_VOLONTE or 2] = "Tu reprends tes esprits",
    [D.FIN_AUTRE or 3]   = "Le lien se rompt",
}

local function S(v) return math.max(1, math.floor(v * ScrH() / 1080 + 0.5)) end

local function Lisse(t)
    if t <= 0 then return 0 end
    if t >= 1 then return 1 end
    return t * t * (3 - 2 * t)
end

-- Enveloppe montee / palier / descente, 0..1.
local function Enveloppe(e, entree, tenue, sortie)
    if e < 0 then return 0 end
    if e < entree then return Lisse(e / entree) end
    e = e - entree
    if e < tenue then return 1 end
    e = e - tenue
    if e < sortie then return 1 - Lisse(e / sortie) end
    return 0
end

-- ───────────────────────────────────────────────────────────────
-- Etat
-- ───────────────────────────────────────────────────────────────
C.domes   = C.domes   or {}    -- liste dense des domes visibles
C.esprits = C.esprits or {}    -- [joueur] = { t0, fin } : fils coupes visibles
-- C.moi   : la coupure du joueur local (nil hors coupure)
-- C.signe : petite image du clan chez le lanceur
-- C.bilan : compte des esprits coupes, chez le lanceur
-- C.plan  : plan du clan chez la victime

-- Presence du modele, decidee une fois. util.IsValidModel repond faux cote
-- client tant que le modele n'a jamais ete charge : on regarde le fichier.
local modeleOk = nil
local function ModeleDisponible()
    if modeleOk == nil then
        modeleOk = file.Exists(MODELE, "GAME") or util.IsValidModel(MODELE)
        if modeleOk then util.PrecacheModel(MODELE) end
    end
    return modeleOk
end

-- Le plan, charge une seule fois. `false` memorise aussi l'echec.
local planMat = nil
local function PlanMateriau()
    if planMat == nil then
        local m = Material(PLAN_CHEMIN, "smooth noclamp")
        planMat = (m and not m:IsError()) and m or false
        if planMat then
            local w, h = m:Width(), m:Height()
            if isnumber(w) and isnumber(h) and w >= 8 and h >= 8 then PLAN_W, PLAN_H = w, h end
        end
    end
    return planMat or nil
end

-- ───────────────────────────────────────────────────────────────
-- Les domes
-- ───────────────────────────────────────────────────────────────
local function EteindreDome(d)
    if d.cm and IsValid(d.cm) then d.cm:Remove() end
    d.cm = nil
    if d.son then d.son:Stop() d.son = nil end
end

-- Rayon affiche, repli compris.
local function RayonDome(d, now)
    if d.tombeAt then
        local k = math.Clamp((now - d.tombeAt) / REPLI_DOME, 0, 1)
        return d.rTombe * (1 - Lisse(k))
    end
    return D.Rayon(d.rayon, d.t0, d.croissance, now)
end

local function OpaciteDome(d, now)
    local a
    local e = now - d.t0
    if d.tombeAt then
        a = 1 - math.Clamp((now - d.tombeAt) / REPLI_DOME, 0, 1)
    elseif e < d.croissance then
        -- L'onde : pleine lumiere, qui retombe vers le palier en fin de course.
        a = 1 - (1 - OPACITE_TENUE) * Lisse(math.max(0, e / d.croissance - 0.6) / 0.4)
    elseif now < d.finTenue then
        -- Le dome tient ses esprits : en retrait, il respire.
        a = OPACITE_TENUE + 0.07 * math.sin(now * 2.6)
    else
        a = OPACITE_TENUE * (1 - Lisse((now - d.finTenue) / FONDU_DOME))
    end
    return math.Clamp(a, 0, 1)
end

local function DessinerDome(d, now)
    local r = RayonDome(d, now)
    if r < 2 then return end

    local a = OpaciteDome(d, now)
    if a <= 0.004 then return end

    -- 1. La coque : le dome du clan, en violet, dessine dans les deux sens pour
    --    etre vu de l'interieur (tous ceux qu'il coupe sont dedans).
    local cm = d.cm
    if cm and IsValid(cm) then
        local s = r / RAYON_MODELE
        d.ech.x, d.ech.y, d.ech.z = s, s, s
        d.mtx:Identity()
        d.mtx:Scale(d.ech)
        cm:EnableMatrix("RenderMultiply", d.mtx)

        render.SetColorModulation(TEINTE_R, TEINTE_G, TEINTE_B)
        render.SetBlend(a)
        render.CullMode(MATERIAL_CULLMODE_CW)
        cm:DrawModel()
        render.CullMode(MATERIAL_CULLMODE_CCW)
        cm:DrawModel()
        render.SetBlend(1)
        render.SetColorModulation(1, 1, 1)
    end

    local e = now - d.t0
    if d.tombeAt then return end

    -- 2. Le front au sol : un anneau violet, et un cyan qui le suit.
    local course = d.croissance + 0.35
    if e >= 0 and e < course then
        local k = e / course
        local f = 1 - k * k * k
        POS_ANNEAU.x, POS_ANNEAU.y, POS_ANNEAU.z = d.centre.x, d.centre.y, d.centre.z - 5

        local taille = r * 2.08
        COL_ANNEAU.a = math.floor(235 * f)
        render.SetMaterial(MAT_ANNEAU)
        render.DrawQuadEasy(POS_ANNEAU, HAUT, taille, taille, COL_ANNEAU, 0)

        COL_ANNEAU2.a = math.floor(150 * f)
        render.DrawQuadEasy(POS_ANNEAU, HAUT, taille * 0.84, taille * 0.84, COL_ANNEAU2, (now * 40) % 360)
    end

    render.SetMaterial(MAT_GLOW)

    -- 3. L'eclat du depart, au coeur du dome.
    if e >= 0 and e < 0.55 then
        local k = e / 0.55
        POS_FLASH.x, POS_FLASH.y, POS_FLASH.z = d.centre.x, d.centre.y, d.centre.z + 32
        COL_FLASH.a = math.floor(230 * (1 - k))
        local t = 90 + 260 * Lisse(k)
        render.DrawSprite(POS_FLASH, t, t, COL_FLASH)
    end

    -- 4. Les mains du Yamanaka s'allument tant que l'onde court.
    local l = d.lanceur
    if e >= 0 and e < d.croissance + 0.2 and IsValid(l) and not l:IsDormant() then
        local k = e / (d.croissance + 0.2)
        COL_MAINS.a = math.floor(220 * (1 - k * k))
        local t = 20 + 6 * math.sin(now * 14)
        if d.attD and d.attD > 0 then
            local at = l:GetAttachment(d.attD)
            if at then render.DrawSprite(at.Pos, t, t, COL_MAINS) end
        end
        if d.attG and d.attG > 0 then
            local at = l:GetAttachment(d.attG)
            if at then render.DrawSprite(at.Pos, t, t, COL_MAINS) end
        end
    end
end

-- ───────────────────────────────────────────────────────────────
-- Le fil coupe
-- ───────────────────────────────────────────────────────────────
-- `tete` : la position des yeux, lue une seule fois par l'appelant.
local function DessinerFil(p, f, now, tete)
    local age = now - f.t0
    local a = math.min(1, age / 0.3)
    if now > f.fin then a = a * math.max(0, 1 - (now - f.fin) / 0.4) end
    if a <= 0.01 then return end

    local bx, by, bz = tete.x, tete.y, tete.z + 7

    render.SetMaterial(MAT_FIL)

    -- Le bout BAS : encore accroche au crane, il frissonne.
    render.StartBeam(4)
    for i = 1, 4 do
        local k = (i - 1) / 3
        local v = FIL_BAS[i]
        v.x = bx + math.sin(now * 2.4 + i * 0.9) * 1.6 * k
        v.y = by + math.cos(now * 2.1 + i * 1.1) * 1.6 * k
        v.z = bz + k * 15
        COL_FIL.a = math.floor(215 * a * (1 - 0.35 * k))
        render.AddBeam(v, 3.2 - 1.5 * k, k, COL_FIL)
    end
    render.EndBeam()

    -- Le bout HAUT : detache, il derive vers le haut et ondule de plus en plus.
    local derive = math.min(1, age / 2.5) * 14
    local base = bz + 23 + derive
    render.StartBeam(5)
    for i = 1, 5 do
        local k = (i - 1) / 4
        local v = FIL_HAUT[i]
        v.x = bx + math.sin(now * 1.6 + i * 0.8) * (2 + 5 * k)
        v.y = by + math.cos(now * 1.4 + i * 0.7) * (2 + 5 * k)
        v.z = base + k * 34
        COL_FIL_HAUT.a = math.floor(195 * a * (1 - k))
        render.AddBeam(v, 2.5 - 1.4 * k, k, COL_FIL_HAUT)
    end
    render.EndBeam()

    render.SetMaterial(MAT_GLOW)

    -- Le front s'allume faiblement : il n'y a plus personne derriere.
    POS_FRONT.x, POS_FRONT.y, POS_FRONT.z = bx, by, bz - 5
    COL_FRONT.a = math.floor(170 * a)
    local t = 15 + 4 * math.sin(now * 5)
    render.DrawSprite(POS_FRONT, t, t, COL_FRONT)

    -- Deux etincelles aux bouts de la coupure.
    COL_ETIN.a = math.floor(255 * a * (0.6 + 0.4 * math.sin(now * 17)))
    render.DrawSprite(FIL_BAS[4], 6, 6, COL_ETIN)
    render.DrawSprite(FIL_HAUT[1], 6, 6, COL_ETIN)
end

-- ───────────────────────────────────────────────────────────────
-- Rendu monde
-- ───────────────────────────────────────────────────────────────
local function DessinerMonde(bDepth, bSky)
    if bDepth or bSky then return end

    local now = CurTime()
    local oeil = EyePos()

    for i = 1, #C.domes do
        local d = C.domes[i]
        if oeil:DistToSqr(d.centre) <= PORTEE_DOME * PORTEE_DOME then
            DessinerDome(d, now)
        end
    end

    for p, f in pairs(C.esprits) do
        if IsValid(p) and not p:IsDormant() and p:Alive() then
            local tete = p:EyePos()
            if oeil:DistToSqr(tete) <= PORTEE_FIL * PORTEE_FIL then
                DessinerFil(p, f, now, tete)
            end
        end
    end
end

-- ───────────────────────────────────────────────────────────────
-- La vue de la victime : l'esprit hors du corps
-- ───────────────────────────────────────────────────────────────
-- Passe par ARK_CINE : la vue PART de la camera de jeu et y REVIENT, sans
-- coupe (regle du projet pour toute camera scenarisee). L'esprit monte
-- au-dessus et en arriere du corps, et le regarde.
local function PlanEsprit(ply, t, base)
    local m = C.moi
    if not m then
        -- La coupure est deja rangee : on rend la camera de jeu, sans saut.
        if ARK_CINE and ARK_CINE.Stop then ARK_CINE.Stop() end
        return base.origin, base.angles, base.fov
    end

    local now = CurTime()
    local e = now - m.t0
    local pos = ply:GetPos()

    local u = Lisse(math.min(1, e / 1.8))
    local yaw = math.rad(m.yaw0 + 180 + math.sin(e * 0.4) * 16)
    local recul = 55 + 50 * u
    local haut = 60 + 48 * u + math.sin(e * 1.25) * 2.5

    V_ESPRIT.x = pos.x + math.cos(yaw) * recul
    V_ESPRIT.y = pos.y + math.sin(yaw) * recul
    V_ESPRIT.z = pos.z + haut

    V_REGARD.x = pos.x - V_ESPRIT.x
    V_REGARD.y = pos.y - V_ESPRIT.y
    V_REGARD.z = pos.z + 46 - V_ESPRIT.z

    local ang = V_REGARD:Angle()
    ang.r = math.sin(e * 0.7) * 3.5 * u
    local fov = base.fov + 7 * u

    -- Retour AVANT l'heure (choc, volonte, lien rompu) : la vue redescend dans
    -- le corps en un fondu court, sous un clignement. Quand elle y est, on rend
    -- la main a la camera de jeu.
    if m.finAnticipee then
        local w = 1 - Lisse((now - m.finAnticipee) / RETOUR)
        if w <= 0 then
            if ARK_CINE and ARK_CINE.Stop then ARK_CINE.Stop() end
            return base.origin, base.angles, base.fov
        end
        return LerpVector(w, base.origin, V_ESPRIT), LerpAngle(w, base.angles, ang), Lerp(w, base.fov, fov)
    end

    return V_ESPRIT, ang, fov
end

-- Poids de la coupure a l'ecran : monte a la coupure, retombe au retour.
local function PoidsMoi(m, now)
    local w = Lisse((now - m.t0) / 0.5)
    if m.finAnticipee then
        w = w * (1 - Lisse((now - m.finAnticipee) / RETOUR))
    elseif m.retour then
        w = w * (1 - Lisse((now - m.retour) / 0.35))
    elseif now > m.fin - 0.6 then
        w = w * Lisse((m.fin - now) / 0.6)
    end
    return math.Clamp(w, 0, 1)
end

-- Le monde se decolore et s'adoucit. Effet PROPRE a la technique, comme la
-- teinte de la Transposition : il reste sous la sequence de reprise, qui se
-- dessine par-dessus dans le HUD.
local function DessinerPP()
    local m = C.moi
    if not m then return end

    local w = PoidsMoi(m, CurTime())
    if w <= 0.01 then return end

    PP["$pp_colour_colour"]     = 1 - 0.78 * w
    PP["$pp_colour_contrast"]   = 1 + 0.10 * w
    PP["$pp_colour_brightness"] = -0.035 * w
    PP["$pp_colour_addr"]       = 0.02 * w
    PP["$pp_colour_addb"]       = 0.055 * w
    DrawColorModify(PP)

    -- Un contraste NEGATIF sur le masque de nettete adoucit l'image sans cible
    -- de rendu : le monde devient flou comme vu a travers un songe.
    DrawSharpen(-0.7 * w, 2)
end

-- Le corps vide ne regarde nulle part : la vue de jeu est figee pendant la
-- coupure. Au retour, on retrouve exactement le cadre qu'on avait perdu.
local function FigerVue(cmd)
    local m = C.moi
    if not m or m.retour then return end
    cmd:SetViewAngles(m.angles)
end

-- ───────────────────────────────────────────────────────────────
-- Le plan du clan (victime)
-- ───────────────────────────────────────────────────────────────
-- Meme image que le Sceau de Barriere et la Transposition, mais BREF : c'est la
-- seconde ou le fil casse. Pose en DrawOverlay, au-dessus de tout.
local function DessinerPlan()
    local p = C.plan
    if not p then return end

    local e = RealTime() - p.t0
    local a = Enveloppe(e, PLAN_ENTREE, PLAN_TENUE, PLAN_SORTIE)
    if e >= PLAN_ENTREE + PLAN_TENUE + PLAN_SORTIE then
        C.plan = nil
        return
    end
    if a <= 0 then return end

    local w, h = ScrW(), ScrH()
    COL_NOIR.a = math.floor(255 * a)
    surface.SetDrawColor(COL_NOIR)
    surface.DrawRect(0, 0, w, h)

    local mat = PlanMateriau()
    if not mat then return end

    -- Cadrage « cover », ratio natif, et un leger recul de l'image pendant le
    -- plan : on s'eloigne de son propre corps.
    local zoom = 1.06 - 0.06 * Lisse(math.min(1, e / (PLAN_ENTREE + PLAN_TENUE + PLAN_SORTIE)))
    local s = math.max(w / PLAN_W, h / PLAN_H) * zoom
    local dw, dh = PLAN_W * s, PLAN_H * s

    COL_PLAN.a = math.floor(255 * a)
    surface.SetMaterial(mat)
    surface.SetDrawColor(COL_PLAN)
    surface.DrawTexturedRect((w - dw) * 0.5, (h - dh) * 0.5, dw, dh)
end

-- ───────────────────────────────────────────────────────────────
-- HUD
-- ───────────────────────────────────────────────────────────────
local function Fleche(cx, cy, s, dir)
    local a, b, c = POLY[1], POLY[2], POLY[3]
    if dir == 1 then
        a.x, a.y = cx, cy - s
        b.x, b.y = cx + s * 0.8, cy + s * 0.6
        c.x, c.y = cx - s * 0.8, cy + s * 0.6
    elseif dir == 2 then
        a.x, a.y = cx - s * 0.8, cy - s * 0.6
        b.x, b.y = cx + s * 0.8, cy - s * 0.6
        c.x, c.y = cx, cy + s
    elseif dir == 3 then
        a.x, a.y = cx - s, cy
        b.x, b.y = cx + s * 0.6, cy - s * 0.8
        c.x, c.y = cx + s * 0.6, cy + s * 0.8
    else
        a.x, a.y = cx + s, cy
        b.x, b.y = cx - s * 0.6, cy + s * 0.8
        c.x, c.y = cx - s * 0.6, cy - s * 0.8
    end
    draw.NoTexture()
    surface.SetDrawColor(COL_FLECHE)
    surface.DrawPoly(POLY)
end

local function Texte(txt, font, x, y, col, ax)
    draw.SimpleText(txt, font, x, y, col, ax or TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Vignette : le pourtour s'enfonce dans un violet presque noir.
local function Vignette(w, h, f)
    COL_VOILE.a = math.floor(215 * f)
    surface.SetDrawColor(COL_VOILE)
    local bh, bw = h * 0.30, w * 0.20
    surface.SetMaterial(MAT_GRAD_U)
    surface.DrawTexturedRect(0, 0, w, bh)
    surface.SetMaterial(MAT_GRAD_D)
    surface.DrawTexturedRect(0, h - bh, w, bh)
    surface.SetMaterial(MAT_GRAD_L)
    surface.DrawTexturedRect(0, 0, bw, h)
    surface.SetMaterial(MAT_GRAD_R)
    surface.DrawTexturedRect(w - bw, 0, bw, h)
end

local function DessinerVictime(m, now, w, h)
    local f = PoidsMoi(m, now)
    if f > 0.01 then Vignette(w, h, f) end

    local cx = w * 0.5
    local y0 = h * 0.70

    -- Phrase de retour, seule, quand l'esprit revient avant l'heure.
    if m.retour then
        local txt = TXT_RETOUR[m.motif or -1]
        if txt then
            local k = (now - m.retour) / MOT_DUREE
            if k < 1 then
                COL_TITRE.a = math.floor(255 * (1 - Lisse(k)))
                Texte(txt, "ArkUI_H2", cx, y0, COL_TITRE)
            end
        end
        return
    end

    if f <= 0.01 then return end

    COL_TITRE.a = math.floor(255 * f)
    Texte(TXT_TITRE, "ArkUI_H2", cx, y0, COL_TITRE)

    -- Ce qu'il reste de la coupure, ce que les sequences font gagner compris.
    local bw, bh = S(280), S(4)
    local by = y0 + S(22)
    local frac = math.Clamp((m.fin - now) / math.max(0.1, m.total), 0, 1)
    COL_BARRE_F.a = math.floor(220 * f)
    RNDX.Draw(bh * 0.5, cx - bw * 0.5, by, bw, bh, COL_BARRE_F)
    if frac > 0 then
        COL_BARRE.a = math.floor(245 * f)
        RNDX.Draw(bh * 0.5, cx - bw * 0.5, by, math.max(bh, bw * frac), bh, COL_BARRE)
    end

    local n = #m.seq
    if n == 0 or now < m.qteAt then
        COL_SOUS.a = math.floor(220 * f)
        Texte(TXT_ATTENTE, "ArkUI_Small", cx, by + S(24), COL_SOUS)
        return
    end

    COL_SOUS.a = math.floor(220 * f)
    Texte(TXT_REPRISE, "ArkUI_Small", cx, by + S(24), COL_SOUS)

    -- La sequence. Le pas attendu pulse ; une erreur embrase la ligne en rouge.
    local rt = RealTime()
    local apparait = math.Clamp((rt - m.montreAt) / 0.25, 0, 1)
    local cell, gap = S(46), S(10)
    local total = n * cell + (n - 1) * gap

    local secousse = 0
    local erreur = m.evt == 2 and (rt - m.evtAt) < 0.35
    if erreur then
        local t = rt - m.evtAt
        secousse = math.sin(t * 55) * (1 - t / 0.35) * S(8)
    end

    local x0 = cx - total * 0.5 + secousse
    local yC = by + S(46)
    local alpha = f * apparait

    for i = 1, n do
        local x = x0 + (i - 1) * (cell + gap)
        local fait   = i <= m.progres
        local actuel = i == m.progres + 1

        if fait then
            COL_CASE.r, COL_CASE.g, COL_CASE.b = 52, 30, 78
            COL_FLECHE.r, COL_FLECHE.g, COL_FLECHE.b = 196, 140, 255
        elseif actuel then
            local pulse = 0.5 + 0.5 * math.sin(rt * 7)
            COL_CASE.r = math.floor(34 + 26 * pulse)
            COL_CASE.g = math.floor(22 + 18 * pulse)
            COL_CASE.b = math.floor(52 + 34 * pulse)
            COL_FLECHE.r, COL_FLECHE.g, COL_FLECHE.b = 240, 226, 255
        else
            COL_CASE.r, COL_CASE.g, COL_CASE.b = 20, 16, 30
            COL_FLECHE.r, COL_FLECHE.g, COL_FLECHE.b = 110, 96, 130
        end
        if erreur then COL_FLECHE.r, COL_FLECHE.g, COL_FLECHE.b = 235, 80, 80 end

        COL_CASE.a = math.floor(225 * alpha)
        RNDX.Draw(S(8), x, yC, cell, cell, COL_CASE)

        if actuel then
            COL_CADRE.a = math.floor(200 * alpha)
            RNDX.DrawOutlined(S(8), x - 2, yC - 2, cell + 4, cell + 4, COL_CADRE, 2)
        end

        COL_FLECHE.a = math.floor(255 * alpha)
        Fleche(x + cell * 0.5, yC + cell * 0.5, cell * 0.28, m.seq[i] or 1)
    end

    -- Onde de reussite : un cadre qui s'ecarte autour de la ligne.
    if m.evt == 1 then
        local t = rt - m.evtAt
        if t < 0.45 then
            COL_CADRE.a = math.floor(200 * (1 - t / 0.45) * f)
            local ex = t * S(80)
            RNDX.DrawOutlined(S(10), x0 - S(10) - ex, yC - S(10) - ex * 0.6,
                total + S(20) + ex * 2, cell + S(20) + ex * 1.2, COL_CADRE, 2)
        end
    end
end

-- La petite image du clan chez le lanceur : les mains jointes, le temps du
-- mudra. Elle ne masque pas le combat — c'est un signe, pas un plan.
local function DessinerSigne(w, h)
    local sg = C.signe
    if sg then
        local e = RealTime() - sg.t0
        if e >= SIGNE_DUREE then
            C.signe = nil
        else
            local a = Enveloppe(e, 0.15, SIGNE_DUREE - 0.6, 0.45)
            local mat = PlanMateriau()
            if mat and a > 0 then
                local iw = S(210) * (0.94 + 0.06 * Lisse(math.min(1, e / 0.3)))
                local ih = iw * PLAN_H / PLAN_W
                local x, y = (w - iw) * 0.5, h * 0.17
                COL_SIGNE.a = math.floor(240 * a)
                RNDX.DrawMaterial(S(14), x, y, iw, ih, COL_SIGNE, mat)
                COL_CADRE.a = math.floor(170 * a)
                RNDX.DrawOutlined(S(14), x, y, iw, ih, COL_CADRE, 2)
            end
        end
    end

    local bl = C.bilan
    if bl then
        local e = RealTime() - bl.t0
        if e >= BILAN_DUREE then
            C.bilan = nil
        else
            local a = Enveloppe(e, 0.2, BILAN_DUREE - 0.7, 0.5)
            COL_TITRE.a = math.floor(255 * a)
            Texte(bl.texte, "ArkUI_Small", w * 0.5, h * 0.17 + S(156), COL_TITRE)
        end
    end
end

local function DessinerHUD()
    local now = CurTime()
    local w, h = ScrW(), ScrH()

    if C.signe or C.bilan then DessinerSigne(w, h) end

    local m = C.moi
    if m then DessinerVictime(m, now, w, h) end
end

-- ───────────────────────────────────────────────────────────────
-- Pose et retrait des hooks
-- ───────────────────────────────────────────────────────────────
local H_MONDE   = "ARK_Deco_Monde"
local H_HUD     = "ARK_Deco_HUD"
local H_MENAGE  = "ARK_Deco_Menage"
local H_PLAN    = "ARK_Deco_Plan"
local H_PP      = "ARK_Deco_PP"
local H_FIGE    = "ARK_Deco_Fige"

local Menage

local function Armer()
    if C.arme then return end
    C.arme = true
    hook.Add("PostDrawTranslucentRenderables", H_MONDE, DessinerMonde)
    hook.Add("HUDPaint", H_HUD, DessinerHUD)
    hook.Add("Think", H_MENAGE, Menage)
end

local function Desarmer()
    C.arme = false
    hook.Remove("PostDrawTranslucentRenderables", H_MONDE)
    hook.Remove("HUDPaint", H_HUD)
    hook.Remove("Think", H_MENAGE)
end

local function ArmerVictime()
    hook.Add("DrawOverlay", H_PLAN, DessinerPlan)
    hook.Add("RenderScreenspaceEffects", H_PP, DessinerPP)
    hook.Add("CreateMove", H_FIGE, FigerVue)
end

local function DesarmerVictime()
    hook.Remove("DrawOverlay", H_PLAN)
    hook.Remove("RenderScreenspaceEffects", H_PP)
    hook.Remove("CreateMove", H_FIGE)
end

-- Tout ce qui fait du bruit chez la victime. Appele a chaque sortie, sans
-- exception : un battement de coeur ou un filtre audio colle suivrait le
-- joueur pendant toute sa session, sans aucun moyen de s'en defaire.
local function CouperSonsMoi(m)
    local lp = LocalPlayer()
    if IsValid(lp) then
        lp:StopSound(SND_COEUR)
        lp:SetDSP(0, true)
    end
    if m and m.son then
        m.son:FadeOut(0.6)
        m.son = nil
    end
end

local function FinMoi()
    local m = C.moi
    CouperSonsMoi(m)
    C.moi = nil
    C.plan = nil
    DesarmerVictime()
end

local function RienEnCours()
    return #C.domes == 0 and next(C.esprits) == nil and not C.moi
       and not C.signe and not C.bilan
end

-- Menage a 10 Hz : echeances, modeles, sons. Les fins portees par le serveur
-- arrivent d'ordinaire avant ; ces echeances sont le filet si un message se
-- perd ou si le joueur meurt.
local prochainMenage = 0
Menage = function()
    local now = CurTime()
    if now < prochainMenage then return end
    prochainMenage = now + 0.1

    for i = #C.domes, 1, -1 do
        local d = C.domes[i]
        if now >= d.finTotale then
            EteindreDome(d)
            table.remove(C.domes, i)
        elseif d.son and now >= d.finTenue then
            -- Le son s'eteint avec le dome, pas d'un coup a sa disparition.
            d.son:FadeOut(FONDU_DOME)
            d.son = nil
        end
    end

    for p, f in pairs(C.esprits) do
        if not IsValid(p) or now >= f.fin + 0.6 then C.esprits[p] = nil end
    end

    local m = C.moi
    if m then
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then
            FinMoi()
        elseif m.retour then
            if now >= m.retour + math.max(RETOUR, MOT_DUREE) + 0.1 then FinMoi() end
        elseif now >= m.fin + 1.5 then
            -- Filet : la fin du serveur n'est jamais arrivee.
            FinMoi()
        end
    end

    if RienEnCours() then Desarmer() end
end

-- ───────────────────────────────────────────────────────────────
-- Reception
-- ───────────────────────────────────────────────────────────────
net.Receive("ARK_Deco_Dome", function()
    local mode = net.ReadUInt(2)

    if mode == D.DOME_BILAN then
        local n = net.ReadUInt(4)
        C.bilan = {
            t0 = RealTime(),
            texte = (n == 0) and "Aucun esprit atteint"
                 or (n == 1) and "1 esprit déconnecté"
                 or (n .. " esprits déconnectés"),
        }
        Armer()
        return
    end

    local id = net.ReadUInt(16)

    if mode == D.DOME_TOMBE then
        local now = CurTime()
        for i = 1, #C.domes do
            local d = C.domes[i]
            if d.id == id and not d.tombeAt then
                d.rTombe = RayonDome(d, now)
                d.tombeAt = now
                d.finTotale = now + REPLI_DOME
                if d.son then d.son:FadeOut(0.4) d.son = nil end
            end
        end
        return
    end

    -- Ouverture.
    local lanceur    = net.ReadEntity()
    local centre     = net.ReadVector()
    local rayon      = net.ReadFloat()
    local t0         = net.ReadFloat()
    local croissance = math.Clamp(net.ReadFloat(), 0.05, 5)
    local tenue      = math.Clamp(net.ReadFloat(), 0, 15)

    if not (rayon and rayon > 0 and rayon < 5000) then return end

    -- Garde-fou : jamais plus de MAX_DOMES modeles a la fois.
    while #C.domes >= MAX_DOMES do
        EteindreDome(C.domes[1])
        table.remove(C.domes, 1)
    end

    local d = {
        id = id, lanceur = lanceur, centre = centre, rayon = rayon,
        t0 = t0, croissance = croissance,
        finTenue = t0 + croissance + tenue,
        mtx = Matrix(), ech = Vector(1, 1, 1),
    }
    d.finTotale = d.finTenue + FONDU_DOME

    if ModeleDisponible() then
        local cm = ClientsideModel(MODELE, RENDERGROUP_TRANSLUCENT)
        if IsValid(cm) then
            cm:SetNoDraw(true)
            cm:SetPos(centre)
            cm:DrawShadow(false)
            -- Bornes larges, posees une fois : le modele mesure 18 unites et
            -- le dome plusieurs centaines.
            cm:SetRenderBounds(BORNES_MIN, BORNES_MAX)
            d.cm = cm
        end
    end

    if IsValid(lanceur) then
        local rh = lanceur:LookupAttachment("anim_attachment_RH")
        local lh = lanceur:LookupAttachment("anim_attachment_LH")
        d.attD = (rh and rh > 0) and rh or nil
        d.attG = (lh and lh > 0) and lh or nil
    end

    -- Le son du dome du clan, d'autant plus fort qu'on est pres du centre.
    local lp = LocalPlayer()
    if IsValid(lp) then
        local dist = lp:GetPos():Distance(centre)
        local vol = math.Clamp(1 - (dist - rayon) / (rayon * 3), 0, 1) * 0.6
        if vol > 0.05 then
            local s = CreateSound(lp, SND_DOME)
            if s then
                s:SetSoundLevel(0)
                s:PlayEx(vol, 100)
                d.son = s
            end
        end

        if lanceur == lp then C.signe = { t0 = RealTime() } end
    end

    C.domes[#C.domes + 1] = d
    Armer()
end)

net.Receive("ARK_Deco_Esprit", function()
    local p = net.ReadEntity()
    local coupe = net.ReadBool()

    if not coupe then
        local f = IsValid(p) and C.esprits[p]
        if f then f.fin = math.min(f.fin, CurTime()) end
        return
    end

    local reste = math.Clamp(net.ReadFloat() or 0, 0, 15)
    if not IsValid(p) or reste <= 0 then return end

    local now = CurTime()
    C.esprits[p] = { t0 = now, fin = now + reste }
    Armer()
end)

net.Receive("ARK_Deco_Moi", function()
    local fin = net.ReadUInt(1) == 1

    if fin then
        local motif = net.ReadUInt(2)
        local m = C.moi
        if not m or m.retour then return end

        local now = CurTime()
        m.retour, m.motif = now, motif
        -- Retour avant l'heure prevue par le plan : la vue redescend sous un
        -- clignement. A l'heure, le plan finit seul (son propre clignement).
        if m.cineFin - now > 0.5 then
            m.finAnticipee = now
            if ARK_CINE and ARK_CINE.Cligner then ARK_CINE.Cligner(0.42, 0) end
        end
        m.fin = math.min(m.fin, now)

        CouperSonsMoi(m)
        local lp = LocalPlayer()
        if IsValid(lp) then lp:EmitSound(SND_RETOUR, 60, 130, 0.35) end
        return
    end

    local reste   = math.Clamp(net.ReadFloat() or 0, 0, 15)
    local centre  = net.ReadVector()
    local lanceur = net.ReadEntity()
    local qteDans = math.Clamp(net.ReadFloat() or 1, 0, 10)
    if reste <= 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    -- Une coupure en remplace une autre (ne devrait pas arriver : le serveur
    -- refuse un esprit deja coupe) : on repart proprement.
    if C.moi then FinMoi() end

    local now = CurTime()
    local ang = lp:EyeAngles()

    C.moi = {
        t0 = now, fin = now + reste, total = reste, cineFin = now + reste,
        centre = centre, lanceur = lanceur,
        qteAt = now + qteDans, seq = {}, progres = 0,
        evt = 0, evtAt = 0, montreAt = 0,
        angles = Angle(ang.p, ang.y, 0), yaw0 = ang.y,
    }
    C.plan = { t0 = RealTime() }

    -- Le monde s'etouffe, le coeur bat, un bourdonnement monte.
    lp:SetDSP(14, false)
    lp:EmitSound(SND_COEUR, 60, 88, 0.45)
    local s = CreateSound(lp, SND_BOURDON)
    if s then
        s:SetSoundLevel(0)
        s:PlayEx(0.26, 72)
        C.moi.son = s
    end

    if ARK_CINE and ARK_CINE.Play then
        ARK_CINE.Play({
            duration = reste,
            blendIn  = 1.1,
            blendOut = 0.8,
            -- Le clignement couvre le retour dans le corps : les yeux se
            -- ferment sur l'esprit et se rouvrent dans le jeu.
            blink    = 0.45,
            shot     = PlanEsprit,
        })
    end

    ArmerVictime()
    Armer()
end)

net.Receive("ARK_Deco_QTE", function()
    local evt = net.ReadUInt(2)
    local n = net.ReadUInt(4)
    local seq = {}
    for i = 1, n do seq[i] = net.ReadUInt(3) end
    local progres = net.ReadUInt(4)
    local reste = net.ReadFloat() or 0

    local m = C.moi
    if not m or m.retour then return end

    local rt = RealTime()
    if evt == 1 or #m.seq == 0 then m.montreAt = rt end

    m.seq, m.progres = seq, progres
    m.fin = CurTime() + math.Clamp(reste, 0, 15)
    if evt ~= 0 then m.evt, m.evtAt = evt, rt end

    if evt == 1 then
        surface.PlaySound(SND_PAS_OK)
    elseif evt == 2 then
        surface.PlaySound(SND_PAS_KO)
    end
end)

-- ───────────────────────────────────────────────────────────────
-- Ce QTE se declare au moteur ARK_QTE
-- ───────────────────────────────────────────────────────────────
-- Les effets d'ecran INFLIGES (boue, encre, voiles ARK_FX...) s'effacent
-- devant un QTE ouvert : la victime doit pouvoir lire sa sequence.
ARK_QTE = ARK_QTE or {}
ARK_QTE.Externes = ARK_QTE.Externes or {}
ARK_QTE.Externes.yamanaka_deconnexion = function()
    local m = C.moi
    return m ~= nil and not m.retour and #m.seq > 0
end

-- ───────────────────────────────────────────────────────────────
-- Filets
-- ───────────────────────────────────────────────────────────────
local function ToutEteindre()
    for i = 1, #C.domes do EteindreDome(C.domes[i]) end
    C.domes = {}
    C.esprits = {}
    C.signe, C.bilan = nil, nil
    if C.moi then FinMoi() end
    DesarmerVictime()
    Desarmer()
end

hook.Add("ShutDown", "ARK_Deco_Shutdown", ToutEteindre)

-- Rechargement a chaud : les hooks du chunk precedent pointent sur des
-- fonctions perimees. On eteint tout ce qu'il avait allume — modeles du dome,
-- battement, filtre audio — plutot que de laisser un joueur coince dedans.
ToutEteindre()

