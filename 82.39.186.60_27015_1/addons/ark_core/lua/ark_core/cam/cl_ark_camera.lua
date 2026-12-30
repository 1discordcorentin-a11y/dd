-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cam/cl_ark_camera.lua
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

local convar_enabled = CreateClientConVar("ark_cam_enabled", "1", true, false, "Activer/Désactiver la caméra 3D personnalisée")

-- REGLAGES DU JOUEUR (menu Echap > Camera, cl_ark_camera_menu.lua), gardes d'une connexion a l'autre. Les bornes sont
-- celles du serveur (sh_ark_camera_bornes.lua), appliquees a la LECTURE. Par defaut (1, 0, 1), la vue est exactement
-- celle d'avant ces reglages.
local cvDistance = CreateClientConVar("ark_cam_distance", "1", true, false, "Distance de la camera (1 = origine)")
local cvFov = CreateClientConVar("ark_cam_fov", "0", true, false, "Champ de vision en degres (0 = celui du jeu)")
local cvVue = CreateClientConVar("ark_cam_vue", "1", true, false, "Vue de depart (0 a 3)")

-- La vue « Libre » n'est pas gardee : la souris y tourne la camera, plus le personnage, on ne demarre pas dedans.
local function VueGardee()
    local v = cvVue:GetInt()
    return (v >= 0 and v <= 3) and v or 1
end

currentCamStyle = VueGardee()
hook.Add("InitPostEntity", "ArkCam_VueGardee", function() currentCamStyle = VueGardee() end)
local CAM_STYLE_MAX = 4

local freeYaw = 0
local freePitch = 10

local FREE_CAM_DIST = 120
local freeCamDistance = FREE_CAM_DIST
local FREE_CAM_MIN_DIST = 40
local FREE_CAM_MAX_DIST = 250
local ZOOM_SENSITIVITY = 0.1

local narutoRunCamBlend = 0
local futonBarrierBlend = 0
local bogossStarBlend = 0
local futonRepulsionBlend = 0
local susanoArmureBlend = 0
local susanoParfaitBlend = 0
local susanoParfaitSway = 0
-- Kurotsuki : pendant la charge, la sphere (228 unites de rayon) flotte au-
-- dessus de la tete. Le recul normal suit la visee : regarder ses pieds
-- montait la camera DANS la boule. On recule a plat, hors de la sphere.
local kuroBlend = 0
local KURO_RECUL, KURO_HAUTEUR = 420, 40
local kuroPlat = Angle()

-- Excalibur (Kenjutsu Expert) : meme besoin que le Kurotsuki, autre distance.
-- La lame fait 3600 unites ; par-dessus l'epaule on n'en voit ni la pointe ni
-- le point de chute. Le recul demande vient du niveau (`cam_pullback`), donc
-- il se regle sur le site ; a 0 la camera ne bouge pas.
local excBlend, excRecul = 0, 0
-- Le recul en cours vient de la Perceuse (hauteur reduite), pas d'Excalibur.
local excPerceuse = false
local EXC_HAUTEUR = 90
local excPlat = Angle()
local narutoRunCamDistance = 140
local narutoRunCamYawOffset = 0
local NARUTO_CAM_NORMAL_DIST = 140
local NARUTO_CAM_RUN_DIST = 210
local NARUTO_CAM_HEIGHT = 15
local NARUTO_CAM_BLEND_IN_SPEED = 4.5
local NARUTO_CAM_BLEND_OUT_SPEED = 5.5

local KIBUTSUJI_ARMURE_EXTRA_BACK = 130

ARK_NarutoRunCamYaw = nil
ARK_NarutoRunCamPitch = nil

-- CORPS DEPLACE : nom -> function(ply) -> Vector ou nil. Un module dont le corps visible
-- quitte la place du joueur (la victime projetee d'une technique de l'Ermite) s'inscrit le
-- temps du mouvement, et la vue normale suit d'autant. Vide le reste du temps : rien ne
-- tourne. Lu ICI plutot qu'avec un second CalcView : deux hooks qui rendent une vue, c'est
-- le premier dans l'ordre de la table qui gagne, et cet ordre change d'un client a l'autre.
ARK_CAM_DECALAGES = ARK_CAM_DECALAGES or {}

-- VUE CEDEE : nom -> function(ply) -> true quand un module dessine lui-meme toute la vue
-- (le pilote d'un espion volant regarde par-dessus son espion, loin de son corps). La
-- camera de jeu se retire alors, comme pour l'araignee Bakuton, et la souris reste a la
-- visee. Vide le reste du temps : rien ne tourne.
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
-- SCENE : nom -> function(ply, vue) qui recadre la vue deja calculee (origin, angles, fov, drawviewer), le temps d'une
-- transformation. Elle part de la vraie vue du jeu et y revient : aucune coupure, aucun second CalcView.
ARK_CAM_SCENE = ARK_CAM_SCENE or {}
local function VueCedee(ply)
    if next(ARK_CAM_CEDE) == nil then return false end
    for _, f in pairs(ARK_CAM_CEDE) do
        if f(ply) then return true end
    end
    return false
end

local cameraStyles = {
    [1] = { pos = Vector(-150, 0, 8), ang = Angle(0, 0, 0) },
    [2] = { pos = Vector(-150, -30, 6), ang = Angle(0, 15, 0) },
    [3] = { pos = Vector(-150, 30, 6), ang = Angle(0, -15, 0) },
    [4] = { pos = Vector(120, 0, 5), ang = Angle(0, 0, 0) }
}

local cameraStyleNames = {
    [0] = "Première personne",
    [1] = "Arrière",
    [2] = "Gauche",
    [3] = "Droite",
    [4] = "Libre"
}

-- ── Les reglages du joueur : lecture bornee, transitions, menu ──────────────

-- Les bornes du serveur. La distance d'origine (1) est toujours permise.
local cvDMin, cvDMax, cvFMin, cvFMax
local function Borne(cv, nom, defaut)
    cv = cv or GetConVar(nom)
    local v = cv and cv:GetFloat() or defaut
    return cv, v > 0 and v or defaut
end
local function BornesDistance()
    local a, b
    cvDMin, a = Borne(cvDMin, "ark_cam_distance_min", 0.6)
    cvDMax, b = Borne(cvDMax, "ark_cam_distance_max", 1.8)
    return math.min(a, 1), math.max(b, 1)
end
local function BornesFov()
    local a, b
    cvFMin, a = Borne(cvFMin, "ark_cam_fov_min", 70)
    cvFMax, b = Borne(cvFMax, "ark_cam_fov_max", 110)
    return a, math.max(a, b)
end

-- La distance choisie ; 1 pour une valeur illisible.
local function DistanceChoisie()
    local d = cvDistance:GetFloat()
    if d == 1 or not (d > 0) then return 1 end
    local a, b = BornesDistance()
    return math.Clamp(d, a, b)
end

-- Le champ de vision choisi, ou nil (celui du jeu).
local function FovChoisi()
    local f = cvFov:GetFloat()
    if not (f > 0) then return nil end
    local a, b = BornesFov()
    return math.Clamp(f, a, b)
end

local cvFovJeu
local function FovJeu()
    cvFovJeu = cvFovJeu or GetConVar("fov_desired")
    return cvFovJeu and cvFovJeu:GetFloat() or 90
end

-- Valeurs en cours, adoucies, calculees une fois par image. `fovEcart` est l'ecart avec le champ de vision du jeu :
-- a 0, rien n'est touche, meme si le joueur change l'option du jeu.
local reglagesImage = -1
local distance, fovEcart, fovBase
local DOUCEUR = 12

local function MajReglages()
    local image = FrameNumber()
    if image == reglagesImage then return end
    reglagesImage = image

    local d, f, e = DistanceChoisie(), FovChoisi(), 0
    if f then
        fovBase = FovJeu()
        e = f - fovBase
    end
    if not distance then
        distance, fovEcart = d, e
        return
    end
    if distance == d and fovEcart == e then return end

    local k = 1 - math.exp(-FrameTime() * DOUCEUR)
    distance = distance + (d - distance) * k
    if math.abs(d - distance) < 0.002 then distance = d end
    fovEcart = fovEcart + (e - fovEcart) * k
    if math.abs(e - fovEcart) < 0.05 then fovEcart = e end
end

-- `retenue` : la part du reglage de distance mise de cote (1 = distance d'origine), pour revenir EN DOUCEUR a la
-- distance choisie quand une autre vue rend la main d'un coup (siege, monture, portage, cinematique d'une technique).
local retenue, vueImage = 0, -1

local function DistanceJoueur()
    MajReglages()
    return distance
end

--- Le champ de vision a rendre pour `fov`, celui que le moteur propose a CalcView. Le reglage du joueur ne passe NI par
--- SetFOV NI par l'option du jeu : une technique qui lit GetFOV() puis le remet (Tornade dechainee, Taupe) ne le voit
--- pas, il ne s'ajoute donc pas deux fois et ne reste pas bloque.
---   * au-dessus du champ du jeu (effet de vitesse) : l'effet s'ajoute au reglage ;
---   * en dessous (zoom impose) : le reglage s'efface jusqu'a 60, en dessous le zoom est rendu tel quel.
--- A appeler dans un CalcView qui rend le `fov` recu et doit suivre le reglage du joueur.
local FOV_ZOOM, FOV_PLAFOND = 60, 120
function ARK_CamFov(fov)
    MajReglages()
    local e = fovEcart
    if e == 0 then return fov end
    local r
    if fov >= fovBase then
        r = fov + e
    elseif fov > FOV_ZOOM then
        r = fov + e * (fov - FOV_ZOOM) / (fovBase - FOV_ZOOM)
    else
        return fov
    end
    return math.min(r, math.max(fov, FOV_PLAFOND))
end

--- Change de vue (0 a 4), la garde, et le dit au joueur si `dire`.
local function ChoisirVue(n, dire)
    if not cameraStyleNames[n] then return end
    currentCamStyle = n
    if n ~= 4 then cvVue:SetInt(n) end
    local ply = LocalPlayer()
    if dire and IsValid(ply) then
        ply:ChatPrint(string.format("[Caméra] Vue: %s", cameraStyleNames[n]))
    end
end

function ARK_SwitchCameraStyle()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    ChoisirVue(currentCamStyle >= CAM_STYLE_MAX and 0 or currentCamStyle + 1, true)
end

-- Ce que lit et change le petit menu.
ARK_CAM_REGLAGES = {
    NOMS = cameraStyleNames,
    BornesDistance = BornesDistance,
    BornesFov = BornesFov,
    Distance = DistanceChoisie,
    Fov = function()
        local a, b = BornesFov()
        return FovChoisi() or math.Clamp(FovJeu(), a, b)
    end,
    Vue = function() return convar_enabled:GetBool() and currentCamStyle or 0 end,
    SetDistance = function(d) cvDistance:SetString(string.format("%.2f", d)) end,
    SetFov = function(f) cvFov:SetString(string.format("%d", math.Round(f))) end,
    SetVue = function(n)
        if n ~= 0 and not convar_enabled:GetBool() then convar_enabled:SetBool(true) end
        ChoisirVue(n)
    end,
    Reinitialiser = function()
        cvDistance:SetString("1")
        cvFov:SetString("0")
        freeCamDistance = FREE_CAM_DIST
        convar_enabled:SetBool(true)
        ChoisirVue(1)
    end,
}

concommand.Add("ark_switch_camera", function()
    ARK_SwitchCameraStyle()
end)

-- La distance de la vue libre, reglage du joueur compris ; ses limites d'origine restent les siennes.
local function DistanceLibre(d)
    return math.Clamp(freeCamDistance * d, FREE_CAM_MIN_DIST, FREE_CAM_MAX_DIST)
end

-- L'objectif entre le personnage et la place voulue, jamais dans un mur ni derriere. A la distance d'origine, la trace
-- est celle d'avant. Reglee, elle a une epaisseur : une camera reculee longe plus de murs et de plafonds, et une ligne
-- seule laissait l'image passer au travers.
--
-- JOUEURS QU'ON TRAVERSE : nom -> true, le temps d'une epreuve ou les joueurs passent les uns dans les autres (courses
-- du festival). La trace les ignore alors tous. Sans ca, un coureur a la meme place la fait partir de DANS son corps :
-- la vue saute dans la tete puis revient en arriere, d'une image a l'autre (mesure le 23/12 : 169 u puis 0 puis 169),
-- et l'ecran tremble tant qu'on court ensemble. Vide le reste du temps : les autres joueurs arretent la camera.
ARK_CAM_TRAVERSE = ARK_CAM_TRAVERSE or {}
local function SaufJoueurs(ent) return not ent:IsPlayer() end

local traitRecul, resRecul = { mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), mask = MASK_SOLID }, {}
traitRecul.output = resRecul
local function Reculer(ply, depart, voulu, d)
    local filtre = next(ARK_CAM_TRAVERSE) ~= nil and SaufJoueurs or ply
    if d ~= 1 then
        traitRecul.start, traitRecul.endpos, traitRecul.filter = depart, voulu, filtre
        util.TraceHull(traitRecul)
        -- le depart touche deja quelque chose (tete contre un mur) : l'epaisseur ne dit plus rien
        if not resRecul.StartSolid then return Vector(resRecul.HitPos) end
    end
    local trace = util.TraceLine({
        start = depart,
        endpos = voulu,
        filter = filtre,
        mask = MASK_SOLID
    })
    local pos = trace.HitPos
    if trace.Fraction < 1.0 then
        pos = pos + trace.HitNormal * 3
    end
    return pos
end

-- Place et angles de la vue choisie (1 a 4), a `d` fois la distance d'origine. Pres, le decalage de cote se resserre
-- avec le recul : le personnage garde sa place a l'image. Loin, il ne grandit pas : pas de regard en plus derriere un
-- angle de mur. La hauteur ne change pas : le viseur reste aussi juste qu'a la distance d'origine.
local function VueDuStyle(ply, style, eyePos, refAngles, d)
    if currentCamStyle == 4 then
        local orbitAngles = Angle(freePitch, freeYaw, 0)
        local headBone = ply:LookupBone("ValveBiped.Bip01_Head1")
        local headPos = headBone and ply:GetBonePosition(headBone) or eyePos
        local offset = orbitAngles:Forward() * -DistanceLibre(d) + orbitAngles:Up() * style.pos.z
        local pos = Reculer(ply, headPos, headPos + offset, d)
        return pos, (headPos - pos):Angle()
    end
    local goalPos = eyePos + refAngles:Forward() * (style.pos.x * ply:GetModelScale() * 0.9 * d)
        + refAngles:Right() * (style.pos.y * math.min(d, 1)) + refAngles:Up() * style.pos.z
    return Reculer(ply, eyePos, goalPos, d), refAngles + style.ang
end

-- PORTE SUR LE DOS : plus de bascule forcee en vue « Libre ». Elle datait de
-- l'epoque ou la vue libre d'ici servait de camera au porte. Depuis, c'est la
-- camera du portage (ark_core/carry/cl_carry.lua) qui dessine la vue, et elle
-- orbite avec la VISEE du joueur ; or la vue libre avale la souris (plus bas)
-- pour sa propre orbite. Les deux ensemble : visee figee, camera figee — « on
-- dirait qu'on ne peut meme pas bouger la souris ».
hook.Remove("Think", "ARK_ForceFreeCamWhenCarried")

hook.Add("CreateMove", "ArkCam_ForceAngles", function(cmd)
    local ply = LocalPlayer()
    if ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then return end
    if ply:GetNWString("ArkCameraMode") == "dragon" then return end
    if ply:GetNWBool("IsNarutoRunning", false) then return end
    if not convar_enabled:GetBool() or currentCamStyle == 0 or currentCamStyle == 4 then return end
    if not IsValid(ply) or not ply:Alive() then return end
    cmd:SetViewAngles(ply:EyeAngles())
end)

hook.Add("InputMouseApply", "ArkCam_FreeCamMouse", function(cmd, x, y, ang)
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- Porte : la souris tourne la visee, que suit la camera du portage. Rien
    -- ne l'avale ici, quel que soit le style choisi (la vue « Libre » comprise)
    -- ou l'etat garde d'avant le portage (course ninja).
    if ply.IsCarried and ply:IsCarried() then return end
    if ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then return end
    if VueCedee(ply) then return end

    if ply:GetNWString("ArkCameraMode") == "futon_repulsion_ciel" then
        cmd:SetMouseX(0)
        cmd:SetMouseY(0)
        return true
    end

    local isNarutoRunning = ply:GetNWBool("IsNarutoRunning", false)

    if isNarutoRunning then

        if ARK_NarutoRunCamYaw == nil then
            ARK_NarutoRunCamYaw = ang.y
            ARK_NarutoRunCamPitch = ang.p
        end

        ARK_NarutoRunCamYaw = ARK_NarutoRunCamYaw - x * 0.02

        ARK_NarutoRunCamPitch = math.Clamp(ARK_NarutoRunCamPitch + y * 0.008, -35, 35)

        cmd:SetMouseX(0)
        cmd:SetMouseY(0)
        return true
    end

    if currentCamStyle ~= 4 or not convar_enabled:GetBool() then return end

    local leftDown = input.IsMouseDown(MOUSE_LEFT)

    if leftDown then

        -- le zoom part de la distance VUE (reglage compris) : il repond tout de suite, meme en butee
        local d = DistanceJoueur()
        freeCamDistance = math.Clamp(DistanceLibre(d) + y * ZOOM_SENSITIVITY, FREE_CAM_MIN_DIST, FREE_CAM_MAX_DIST) / d
    else

        freeYaw = freeYaw - x * 0.02
        freePitch = math.Clamp(freePitch - y * 0.02, -60, 60)
    end

    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    return true
end)

function ARK_GetArkCameraTPSView(ply, refAngles, fov)
    if not IsValid(ply) then return nil end
    refAngles = refAngles or ply:EyeAngles()
    -- le reglage du joueur est DEJA dans le champ de vision rendu : reprendre `.fov`, pas le `fov` donne
    fov = ARK_CamFov(fov or 90)

    local eyePos = ply:EyePos()
    local base = {
        origin = eyePos,
        angles = refAngles,
        fov = fov,
        drawviewer = false,
    }

    if not convar_enabled:GetBool() or currentCamStyle == 0 then
        return base
    end

    local style = cameraStyles[currentCamStyle]
    if not style then return base end

    -- l'appelant se raccorde sur cette vue : la camera de jeu reprendra a la meme distance
    retenue, vueImage = 0, FrameNumber()
    local finalPos, goalAngles = VueDuStyle(ply, style, eyePos, refAngles, DistanceJoueur())
    return {
        origin = finalPos,
        angles = goalAngles,
        fov = fov,
        drawviewer = true,
    }
end

-- (05/11/2026) La vue du golem seulement si le joueur est ENCORE dans un golem : vue du golem restee
-- apres en etre sorti (signale le 04/11).
local function DansGolem(ply)
    return ply:GetNWBool("Ark_IsGolem", false) or ply:GetNWBool("Ark_IsDotonGolemS", false)
        or ply:GetNWBool("Ark_IsDotonGolem", false) or ply:GetNWBool("Ark_IsSakinGolem", false)
        or ply:GetNWBool("Ark_IsChinoikeGolem", false)
end

-- Reculs des techniques qui partent de la vue de jeu.
local SUSANO_ARMURE_RECUL, BOGOSS_RECUL, SUSANO_PARFAIT_RECUL = 190, 900, 1100

-- Modes sans fondu qui partent de la vue de jeu et y ajoutent leur recul (« golem » : voir DansGolem).
local MODES_CADRES = {
    susano_complet = true, susano_parfait = true, snake_giant = true, taureau_mount = true, kurama_giant = true,
    enma_form = true, dragon = true, yagai_dragon = true, shukaku = true, miriade = true,
}

-- Modes qui placent la camera ailleurs, sans partir de la vue de jeu.
local MODES_AILLEURS = { bakuton_bird = true, komyoton_phenix = true, ranton_nuage = true, scorpion_mount = true }

-- LES TECHNIQUES GARDENT LEUR CADRAGE. Elles ajoutent leur recul a la vue de jeu : sans ceci, le reglage du joueur
-- s'ajouterait au leur. Il s'efface donc avec leur fondu, et revient avec lui. De loin, il ne cede que ce que la
-- technique recule : la camera ne se rapproche jamais au depart d'un recul. Appelee seulement si d ~= 1.
local function DistanceSousTechnique(ply, camMode, d, dt)
    local image = FrameNumber()
    if image - vueImage > 1 then retenue = 1 end    -- une autre vue avait la main
    vueImage = image

    local cadre = MODES_CADRES[camMode] or (camMode == "golem" and DansGolem(ply))
    if cadre and d > 1 then
        retenue = 0
        return 1
    end

    local armure = ply:GetNWBool("KibutsujiArmureActive", false) and 1 or 0
    if MODES_AILLEURS[camMode] or IsValid(ply:GetNWEntity("Ark_AssiseEnt")) or ply:GetNWBool("Ark_CapturedByPuppet", false) then
        retenue = 1
    elseif d < 1 and (cadre or armure == 1) then
        retenue = math.Approach(retenue, 1, dt * 4)
    else
        retenue = math.Approach(retenue, 0, dt * 3)
    end

    local exc = excRecul > 0 and excBlend or 0
    local w = retenue * retenue * (3 - 2 * retenue)
    if d < 1 then
        w = math.max(w, exc, kuroBlend, susanoArmureBlend, bogossStarBlend, susanoParfaitBlend)
    else
        local recul = math.max(armure * KIBUTSUJI_ARMURE_EXTRA_BACK, exc * excRecul, kuroBlend * KURO_RECUL,
            susanoArmureBlend * SUSANO_ARMURE_RECUL, bogossStarBlend * BOGOSS_RECUL,
            susanoParfaitBlend * SUSANO_PARFAIT_RECUL)
        d = math.max(1, d - recul / (150 * 0.9 * ply:GetModelScale()))
    end
    return w >= 1 and 1 or d + (1 - d) * w
end

-- Le cote de la bascule assis, garde ENTRE DEUX IMAGES : sans memoire, deux
-- seuils ne servent a rien.
local assisPremierePersonne = false

-- LA CAMERA ASSISE TRAVERSE LES JOUEURS. En classe, l'eleve assis juste derriere
-- arretait la trace a quelques unites : la vue basculait en premiere personne, et
-- l'on ne voyait plus son propre personnage (« on s'assoit, on devient
-- invisible », academies de Konoha et Kiri, 25-26/10/2026). Seuls le decor et le
-- mobilier comptent ; la place et son siege invisible non plus.
local assisPlace = NULL
local function FiltreAssis(e)
    return not (e:IsPlayer() or e:IsVehicle() or e == assisPlace)
end

hook.Add("CalcView", "ArkCam_CalcView", function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end

    -- PORTE : la camera est celle du portage (ark_core/carry/cl_carry.lua),
    -- qui orbite derriere le PORTEUR et l'exclut de sa trace de mur. La vue
    -- libre d'ici orbite autour de notre propre tete et ne filtre que nous :
    -- le porteur, sur qui on est colle, lui faisait ecran. Deux CalcView pour
    -- le meme etat, c'est le premier appele qui gagne — on ne laisse plus ce
    -- choix au hasard de l'ordre des hooks.
    if ply.IsCarried and ply:IsCarried() then return end

    -- TOMBÉ PENDANT LE CONVOI : la caméra est celle du convoi (grisée, sur le
    -- chariot). Même raison que le portage : deux CalcView pour le même état,
    -- le premier appelé gagne, on ne laisse pas ce choix au hasard.
    if ARK_CONVOI and ARK_CONVOI.CameraTombe and ARK_CONVOI.CameraTombe() then return end

    -- INVOCATION PILOTEE (crapaud geant, transformation crapaud, Aoda, Katsuyu geante...) : la camera est
    -- celle du moteur des invocations (ark_ermite_commun, hook ArkInv_Camera). Meme raison que le portage :
    -- deux CalcView pour le meme etat, le premier appele gagne. Le 03/11/2026, un nouveau hook CalcView
    -- (mouche du clan Aburame) a change l'ordre : cette camera passait devant et restait collee au lanceur,
    -- sur la tete du crapaud.
    if ply:GetNW2Bool("ArkInv_On", false) then return end

    if IsValid(_G.ARK_CharacterSelectMenu) then return end
    if IsValid(_G.ARK_AnimatorMenu) then return end

    if _G.ARK_SurgeonInWorld then return end

    -- UNE CINEMATIQUE EN COURS (ARK_CINE) : elle rend sa propre vue, qui part de
    -- celle-ci et y revient (ARK_GetArkCameraTPSView). Sans cette ligne, les deux
    -- crochets rendaient une vue et l'ordre de pairs() choisissait, different
    -- d'un client a l'autre : chez certains, aucune cinematique ne se voyait.
    if ARK_CINE and ARK_CINE.Actif and ARK_CINE.Actif() then return end

    -- l'éditeur de position 3D a sa propre caméra orbitale
    if ARK_GIZMO3D and ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then return end

    -- Tout ce qui suit rend le champ de vision choisi par le joueur (menu Echap > Camera).
    fov = ARK_CamFov(fov)

    if ply:GetNWBool("Ark_ShtingRagdollCam", false) then
        local rag = ply:GetNWEntity("Ark_ShtingRagdollEnt")
        if not IsValid(rag) then
            local idx = ply:GetNWInt("Ark_ShtingRagdollIdx", -1)
            if idx and idx > 0 then
                rag = Entity(idx)
            end
        end
        if IsValid(rag) then
            local camPos
            local camAng
            local head = rag:LookupBone("ValveBiped.Bip01_Head1")
            if head and head >= 0 then
                local pos, ang = rag:GetBonePosition(head)
                if pos then
                    camPos = pos + ang:Forward() * 5 + Vector(0, 0, 6)
                    camAng = ang
                end
            end
            if not camPos then
                local phys = rag:GetPhysicsObject()
                if IsValid(phys) then
                    camPos = phys:GetPos() + Vector(0, 0, 20)
                    local vel = phys:GetVelocity()
                    if vel:LengthSqr() > 16 then
                        camAng = vel:Angle()
                    else
                        camAng = rag:GetAngles()
                    end
                end
            end
            camPos = camPos or (rag:WorldSpaceCenter() + Vector(0, 0, 22))
            camAng = camAng or rag:GetAngles()
            local lookTarget = camPos + camAng:Forward() * 60
            local desiredPos = camPos - camAng:Forward() * 140 + Vector(0, 0, 28)
            local tr = util.TraceHull({
                start = camPos,
                endpos = desiredPos,
                filter = {ply, rag},
                mins = Vector(-4, -4, -4),
                maxs = Vector(4, 4, 4),
                mask = MASK_SOLID
            })
            local finalPos = tr.HitPos
            if tr.Hit then
                finalPos = finalPos + tr.HitNormal * 5
            end
            return {
                origin = finalPos,
                angles = (lookTarget - finalPos):Angle(),
                fov = fov,
                drawviewer = true
            }
        end
    end
    if not IsValid(ply) or not ply:Alive() then return end
    if ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) then return end
    if VueCedee(ply) then return end
    if ply:GetNWBool("ArkEA_CineActive", false) then return end
    if ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Camera then
        local view=ARK_KEN_CLASSIC.Camera(ply,fov)
        if view then return view end
    end

    local eyePos = ply:EyePos()
    local camMode = ply:GetNWString("ArkCameraMode", "normal")
    local dt = FrameTime()
    if dt <= 0 then dt = 0.015 end

    if ply:GetNWBool("IsNarutoRunning", false) then
        narutoRunCamBlend = math.Approach(narutoRunCamBlend, 1, dt * NARUTO_CAM_BLEND_IN_SPEED)
    else
        narutoRunCamBlend = math.Approach(narutoRunCamBlend, 0, dt * NARUTO_CAM_BLEND_OUT_SPEED)
    end

    if camMode == "futon_barriere_de_vent" then
        futonBarrierBlend = math.Approach(futonBarrierBlend, 1, dt * 3.5)
    else
        futonBarrierBlend = math.Approach(futonBarrierBlend, 0, dt * 5.0)
    end

    -- Bogoss Impact : sortie LENTE (1.2) volontairement plus douce que l'entree.
    -- Le retour a la vue normale se fait au moment ou le joueur reprend la main
    -- pour viser sa chute : un basculement sec y etait tres desagreable.
    if camMode == "bogoss_etoile" then
        bogossStarBlend = math.Approach(bogossStarBlend, 1, dt * 2.2)
    else
        bogossStarBlend = math.Approach(bogossStarBlend, 0, dt * 1.2)
    end

    if camMode == "futon_repulsion_ciel" then
        futonRepulsionBlend = math.Approach(futonRepulsionBlend, 1, dt * 2.5)
    else
        futonRepulsionBlend = math.Approach(futonRepulsionBlend, 0, dt * 1.5)
    end

    -- Armure de Susano : simple respiration de la camera, pas un plan large.
    -- Entree et sortie lentes, le joueur garde la main pendant tout le recul.
    if camMode == "susano_armure" then
        susanoArmureBlend = math.Approach(susanoArmureBlend, 1, dt * 1.6)
    else
        susanoArmureBlend = math.Approach(susanoArmureBlend, 0, dt * 1.4)
    end

    -- Kurotsuki : lu a l'appel (ark_jutsu_subs charge apres ark_core).
    local kuroCharge = ARK_KUROTSUKI and ARK_KUROTSUKI.LanceurCharge
        and ARK_KUROTSUKI.LanceurCharge(ply)
    if kuroCharge then
        kuroBlend = math.Approach(kuroBlend, 1, dt * 1.8)
    else
        kuroBlend = math.Approach(kuroBlend, 0, dt * 1.2)
    end

    -- Excalibur : lu a l'appel (ark_kenjutsu charge apres ark_core). La
    -- distance est retenue tant que le fondu n'est pas retombe, sinon la
    -- camera reviendrait d'un coup a la fin de la technique.
    local excCam = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
        and ARK_KEN_CLASSIC.Expert.ExcaliburVisuel
        and ARK_KEN_CLASSIC.Expert.ExcaliburVisuel.CameraRecule
    local excVoulu, excSec = 0, false
    if excCam then excVoulu, excSec = excCam(ply) end
    excVoulu = excVoulu or 0
    -- La Perceuse (coup special du Kenjutsu Expert) recule la camera par le
    -- meme chemin, de sa propre distance (`perceuse_cam_recul`, au panel) :
    -- on voit la ruee et la victime emportee devant soi (9 octobre 2026).
    local perCam = ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
        and ARK_KEN_CLASSIC.Expert.PerceuseVisuel
        and ARK_KEN_CLASSIC.Expert.PerceuseVisuel.CameraRecule
    if perCam then
        local r = tonumber(perCam(ply)) or 0
        if r > excVoulu then excVoulu = r; excPerceuse = true
        elseif excVoulu > 0 then excPerceuse = false end
    end
    -- Autres techniques (natures V2, 06/12/2026 : Embrasement supreme, « reculer la camera pour que le joueur voie jusqu'ou il
    -- porte ») : ARK_CAM_RECUL[cle] = function(ply) -> distance (u), par le meme chemin (recul a plat, hauteur pleine)
    if ARK_CAM_RECUL then
        for _, f in pairs(ARK_CAM_RECUL) do
            local r = tonumber(f(ply)) or 0
            if r > excVoulu then excVoulu = r; excPerceuse = false end
        end
    end
    if excVoulu > 0 then
        excRecul = excVoulu
        excBlend = math.Approach(excBlend, 1, dt * 1.6)
    elseif excSec then
        -- La lame a touche le sol : retour instantane.
        excBlend = 0
    else
        -- LE RETOUR EST RAPIDE. A 1,1 il durait presque une seconde : la
        -- technique etait finie, le joueur remarchait, et la camera le suivait
        -- encore de loin — « elle revient trop en retard sur le perso »,
        -- 28 septembre. Le depart garde son fondu lent, c'est lui qui donne
        -- l'ampleur ; seul le retour presse le pas.
        excBlend = math.Approach(excBlend, 0, dt * 4)
    end

    -- Susanoo Parfait : gros recul, donc fondu OBLIGATOIRE. En basculement sec
    -- on saute d'un coup a 1100 unites en arriere, ce qui donne l'impression
    -- que la camera "met du temps" alors qu'elle a deja saute ; et au retour
    -- elle claque. Entree posee, sortie plus lente encore : la vue de jeu
    -- revient d'elle-meme meme apres que le mode soit repasse a normal.
    if camMode == "susano_parfait_sub" then
        susanoParfaitBlend = math.Approach(susanoParfaitBlend, 1, dt * 1.1)
    else
        susanoParfaitBlend = math.Approach(susanoParfaitBlend, 0, dt * 0.85)
    end

    -- TOURBILLON DU HAKKE : la vue exterieure de la technique vit dans son
    -- propre fichier (ark_jutsu_clans/lua/autorun/client/cl_hyuga_tourbillon_cam.lua).
    -- Le bloc qui se trouvait ici faisait doublon avec lui et se calait sur
    -- `ply:GetForward()`, c'est-a-dire sur l'angle du modele, repose par le
    -- serveur a chaque image de la toupie : la camera tournait avec le corps.

    local view = {
        origin = origin,
        angles = angles,
        fov = fov,
        drawviewer = false
    }

    local dist = DistanceJoueur()
    if dist ~= 1 then dist = DistanceSousTechnique(ply, camMode, dist, dt) end

    local styleEnabled = convar_enabled:GetBool() and currentCamStyle ~= 0
        and not (ARK_CORPS_PP and ARK_CORPS_PP.Force(ply))
    local finalPos, goalAngles = origin, angles

    if styleEnabled then
        local style = cameraStyles[currentCamStyle]
        if style then
            finalPos, goalAngles = VueDuStyle(ply, style, eyePos, angles, dist)
            view.origin = finalPos
            view.angles = goalAngles
            view.drawviewer = true
        end
    end

    -- ── ASSIS (academie) ────────────────────────────────────────────────────
    --
    --  UNE SALLE DE CLASSE EST PLEINE DE MEUBLES, ET LA CAMERA LES PREND TOUS.
    --  Assis a un pupitre, la vue normale part de l'origine du joueur et recule :
    --  elle heurte le banc de derriere, le bureau, la table voisine, et se colle
    --  dans la nuque. On ne voit plus rien de ce qu'on est venu regarder.
    --
    --  TROIS CHOSES, ET CHACUNE REPARE UN DEFAUT REEL :
    --
    --  1. L'ANCRE FAIT AUTORITE, PAS `ArkCameraMode`. Ce mode est une valeur
    --     unique que douze systemes se disputent, et n'importe lequel l'efface
    --     sans regarder : une transformation qui expire pendant le cours et la
    --     camera se recollait dans le banc. On lit donc l'ENTITE de la place, que
    --     personne d'autre n'ecrit, et on le fait AVANT la chaine des modes —
    --     assis l'emporte sur le reste.
    --
    --  2. LE PIVOT EST L'ANCRE, pas le joueur. L'origine d'un assis est
    --     volontairement SOUS l'assise (voir C.Assise) : une trace qui en part
    --     demarre DANS le banc, donc dans du solide, et s'arrete aussitot.
    --
    --  3. LA BASCULE EN PREMIERE PERSONNE A DEUX SEUILS. Un seul seuil sur une
    --     distance continue, c'est un interrupteur qui vibre : a 41 le corps
    --     s'affiche, a 39 il disparait, et il suffit d'un eleve qui bouge
    --     derriere le banc pour que ca clignote plusieurs fois par seconde. On
    --     entre en premiere personne sous 40 et on n'en ressort qu'au-dessus de
    --     70.
    local place = ply:GetNWEntity("Ark_AssiseEnt")
    if IsValid(place) then
        -- Le joueur qui joue en premiere personne y reste. S'asseoir sur une
        -- chaise n'est pas une transformation : rien ne justifie d'ecraser sa
        -- preference, et le repli ci-dessous montre bien que sa propre vue
        -- convient.
        if not styleEnabled then
            assisPremierePersonne = false
            if ARK_CORPS_PP and ARK_CORPS_PP.Appliquer(ply, view) then return view end
            if fovEcart ~= 0 then return view end
            return
        end

        local pivot = place:GetPos() + Vector(0, 0, 46)
        local vise  = pivot - goalAngles:Forward() * 120 + Vector(0, 0, 46)

        assisPlace = place
        local tr = util.TraceHull({
            start  = pivot,
            endpos = vise,
            filter = FiltreAssis,
            mins   = Vector(-4, -4, -4),
            maxs   = Vector(4,   4,   4),
        })

        local origine = vise
        if tr.StartSolid then
            -- Le pivot lui-meme est dans du solide : la trace ne dit plus rien
            -- d'utile (HitPos vaut le depart). On tranche franchement.
            origine = pivot
        elseif tr.Hit then
            origine = tr.HitPos + tr.HitNormal * 4
        end

        local d2 = origine:DistToSqr(pivot)
        if assisPremierePersonne then
            if d2 > 70 * 70 then assisPremierePersonne = false end
        elseif d2 < 40 * 40 or tr.StartSolid then
            assisPremierePersonne = true
        end

        if assisPremierePersonne then
            view.origin = ply:EyePos()
            view.angles = goalAngles
            view.drawviewer = false
            if ARK_CORPS_PP then ARK_CORPS_PP.Appliquer(ply, view) end
            return view
        end

        view.origin = origine
        view.angles = goalAngles
        view.drawviewer = true
        return view
    end


    if futonBarrierBlend > 0.01 then
        local eye = ply:EyePos()
        local forward = angles:Forward()
        local offset = Vector(0, 0, Lerp(futonBarrierBlend, 0, 72))
        local backward = 340 * futonBarrierBlend
        local desired = eye - forward * backward + offset

        local tr = util.TraceHull({
            start = eye,
            endpos = desired,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        local futonOrigin = tr.HitPos + tr.HitNormal * 4
        local futonAngles = angles

        local shakeAmp = ply:GetNWFloat("ArkVentBarrierScreenShake", 0) * futonBarrierBlend
        if shakeAmp > 0 then
            local t = CurTime() * 12
            local posScale = shakeAmp * 0.22
            local angScale = shakeAmp * 0.18
            futonOrigin = futonOrigin + Vector(
                math.sin(t * 1.9) * posScale,
                math.cos(t * 1.4) * posScale,
                math.sin(t * 0.75) * posScale * 0.45
            )
            futonAngles = futonAngles + Angle(
                math.sin(t * 1.1) * angScale,
                math.cos(t * 0.92) * angScale,
                math.sin(t * 0.55) * angScale * 0.35
            )
        end

        view.origin = LerpVector(futonBarrierBlend, view.origin, futonOrigin)
        view.angles = LerpAngle(futonBarrierBlend, view.angles, futonAngles)
        view.drawviewer = true
    end

    if narutoRunCamBlend > 0.01 then
        local targetDist = Lerp(narutoRunCamBlend, NARUTO_CAM_NORMAL_DIST, NARUTO_CAM_RUN_DIST) * ply:GetModelScale() * 0.9 * dist
        narutoRunCamDistance = Lerp(dt * 12, narutoRunCamDistance, targetDist)

        if ARK_NarutoRunCamYaw == nil then
            ARK_NarutoRunCamYaw = angles.y
            ARK_NarutoRunCamPitch = angles.p
        end

        local camPitch = ARK_NarutoRunCamPitch
        local camYaw = ARK_NarutoRunCamYaw
        local modifiedAngles = Angle(camPitch, camYaw, 0)

        local narutoPos = eyePos
            + modifiedAngles:Forward() * -narutoRunCamDistance
            + modifiedAngles:Up() * NARUTO_CAM_HEIGHT

        narutoPos = Reculer(ply, eyePos, narutoPos, dist)

        local narutoAngles = (eyePos - narutoPos):Angle()

        view.origin = LerpVector(narutoRunCamBlend, view.origin, narutoPos)
        view.angles = LerpAngle(narutoRunCamBlend, view.angles, narutoAngles)
    end

    if ply:GetNWBool("KibutsujiArmureActive", false) then
        local extra = KIBUTSUJI_ARMURE_EXTRA_BACK
        local toCam = view.origin - eyePos
        local len = toCam:Length()
        local pullDir
        if len > 0.5 then
            pullDir = toCam / len
        else
            pullDir = -angles:Forward()
        end

        local desired = view.origin + pullDir * extra
        local trA = util.TraceLine({
            start = eyePos,
            endpos = desired,
            filter = ply,
            mask = MASK_SOLID
        })
        if trA.Hit then
            view.origin = trA.HitPos + trA.HitNormal * 3
        else
            view.origin = desired
        end
        view.drawviewer = true
    end

    -- Kurotsuki : recul A PLAT (lacet seul), jamais le long de la visee, pour
    -- que regarder vers le bas ne fasse pas monter la camera dans la sphere.
    if kuroBlend > 0.01 then
        kuroPlat.p = 0; kuroPlat.y = angles.y; kuroPlat.r = 0
        local desired = view.origin - kuroPlat:Forward() * (KURO_RECUL * kuroBlend)
        desired.z = desired.z + KURO_HAUTEUR * kuroBlend
        local tr = util.TraceHull({
            start = eyePos,
            endpos = desired,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })
        view.origin = tr.Hit and (tr.HitPos + tr.HitNormal * 5) or desired
        view.drawviewer = true
    end

    -- Excalibur : recul A PLAT lui aussi. La technique se joue en visant le
    -- sol ; un recul le long de la visee enterrerait la camera.
    if excBlend > 0.01 and excRecul > 0 then
        excPlat.p = 0; excPlat.y = angles.y; excPlat.r = 0
        local desired = view.origin - excPlat:Forward() * (excRecul * excBlend)
        -- Hauteur pleine pour Excalibur, comme avant ; proportionnelle au recul
        -- pour la Perceuse (quelques unites pour un petit recul).
        local hauteur = excPerceuse and math.min(1, excRecul / 900) or 1
        desired.z = desired.z + EXC_HAUTEUR * excBlend * hauteur
        local tr = util.TraceHull({
            start = eyePos,
            endpos = desired,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })
        view.origin = tr.Hit and (tr.HitPos + tr.HitNormal * 5) or desired
        view.drawviewer = true
    end

    if camMode == "susano_complet" then
        local offset = Vector(0, 0, 340)
        local backward = 900

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        return view
    end

    -- Armure de Susano. Beaucoup plus discret que le complet : on cadre un
    -- joueur et son armure, pas un colosse. Passe par un BLEND et non par un
    -- basculement sec, donc le recul s'installe et se retire en fondu — il
    -- continue meme apres le retour a "normal", ce qui donne la sortie douce.
    if susanoArmureBlend > 0.01 then
        local offset   = Vector(0, 0, 70 * susanoArmureBlend)
        local backward = SUSANO_ARMURE_RECUL * susanoArmureBlend

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        view.drawviewer = true
        return view
    end

    -- Bogoss Impact, moment etoile : le joueur est fige en l'air au sommet de son
    -- saut, entoure d'une grosse etoile. Meme principe que susano_complet, recul
    -- un peu plus court : ici on cadre un joueur de taille normale et son effet,
    -- pas un colosse.
    -- Recul volontairement large : on cadre le joueur, son etoile et le sol loin
    -- en dessous. Si ces deux valeurs changent, changer AUSSI BogossTPSView dans
    -- sub_bogoss_impact.lua, sinon la fin de l'orbite ne se raccorde plus sur
    -- cette vue et la camera saute.
    -- Applique via un BLEND (et non un basculement sec comme susano_complet) :
    -- il continue de tourner apres le retour a "normal", ce qui donne le fondu
    -- de sortie vers la vue de jeu.
    if bogossStarBlend > 0.01 then
        local offset   = Vector(0, 0, 300 * bogossStarBlend)
        local backward = BOGOSS_RECUL * bogossStarBlend

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        return view
    end

    -- Susanoo Parfait (sub-jutsu) : le plus grand des Susano, et il vole.
    -- Recul plus large que le complet — on cadre un colosse ET le sol loin en
    -- dessous quand il est en l'air.
    --
    -- Pilote par le BLEND et non par le mode : il continue de tourner apres le
    -- retour a "normal", ce qui donne le fondu de sortie. Sans ca la camera
    -- revenait d'un coup, et parfois restait coincee si le mode changeait
    -- pendant une cinematique.
    if susanoParfaitBlend > 0.01 then
        local offset   = Vector(0, 0, 420 * susanoParfaitBlend)
        local backward = SUSANO_PARFAIT_RECUL * susanoParfaitBlend

        -- Caméra qui accompagne le virage, comme en course chakra : elle se
        -- décale du côté opposé au déplacement latéral et prend un peu de
        -- retard. C'est ce décalage qui fait sentir la trajectoire au lieu
        -- d'une caméra vissée derrière la nuque.
        local vel = ply:GetVelocity()
        local lateral = vel:Dot(goalAngles:Right())
        local target = math.Clamp(lateral / 520, -1, 1)

        susanoParfaitSway = susanoParfaitSway
            + (target - susanoParfaitSway) * math.min(1, dt * 2.2)

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     - goalAngles:Right() * (susanoParfaitSway * 260 * susanoParfaitBlend)
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-6, -6, -6),
            maxs = Vector(6, 6, 6)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 6
        end

        view.drawviewer = true
        return view
    end

    if camMode == "susano_parfait" then
        local offset   = Vector(0, 0, 220)
        local backward = 550

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-6, -6, -6),
            maxs = Vector(6, 6, 6)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 6
        end

        return view
    end

    if camMode == "snake_giant" then
        local offset = Vector(0, 0, 250)
        local backward = 500

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        -- 22/12 (suite report-bug #35) : forme dessinee par PrePlayerDraw ; sans drawviewer, invisible au lanceur en 1re personne
        view.drawviewer = true
        return view
    end

    if camMode == "bakuton_bird" then
        local offset = Vector(0, 0, 60)
        local backward = 220

        local basePos = ply:GetPos() + Vector(0, 0, -20)

        view.origin = basePos
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = basePos,
            endpos = view.origin,
            filter = {ply, ply:GetNWEntity("Ark_MountEntity")},
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        return view
    end

    -- Phenix (Komyoton) : l'oiseau fait ~5 m d'envergure, la camera recule d'autant
    if camMode == "komyoton_phenix" then
        local basePos = ply:GetPos() + Vector(0, 0, 40)

        view.origin = basePos
                     - goalAngles:Forward() * 380
                     + Vector(0, 0, 90)

        local tr = util.TraceHull({
            start = basePos,
            endpos = view.origin,
            filter = ply,
            mask = MASK_SOLID_BRUSHONLY,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        return view
    end

    if camMode == "ranton_nuage" then
        local offset = Vector(0, 0, 72)
        local backward = 240

        local basePos = ply:GetPos() + Vector(0, 0, 8)
        local mount = ply:GetNWEntity("Ark_MountEntity")

        view.origin = basePos
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = basePos,
            endpos = view.origin,
            filter = { ply, mount },
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        return view
    end

    if camMode == "scorpion_mount" then
        local offset = Vector(0, 0, 120)
        local backward = 280

        local mount = ply:GetNWEntity("Ark_MountEntity")
        local basePos = IsValid(mount) and (mount:GetPos() + Vector(0, 0, 60)) or ply:EyePos()

        view.origin = basePos
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = basePos,
            endpos = view.origin,
            filter = {ply, mount},
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        return view
    end

    if camMode == "taureau_mount" then
        local offset   = Vector(0, 0, 220)
        local backward = 420

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start  = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins   = Vector(-4, -4, -4),
            maxs   = Vector(4,   4,   4)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 5
        end

        -- report-bug #35 (Kanban absent), 22/12 : le taureau est dessine par le PrePlayerDraw du joueur
        -- (sub_invocation_taureau.lua) ; en premiere personne (style 0, ark_cam_enabled 0) la camera reculait de 420
        -- sans dessiner le joueur local, donc sans taureau. Meme correctif que le golem (30/11).
        view.drawviewer = true
        return view
    end

    if camMode == "kurama_giant" then
        local offset = Vector(0, 0, 300)
        local backward = 800

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-10, -10, -10),
            maxs = Vector(10, 10, 10)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 10
        end

        -- 22/12 (suite report-bug #35) : forme dessinee par PrePlayerDraw ; sans drawviewer, invisible au lanceur en 1re personne
        view.drawviewer = true
        return view
    end

    if camMode == "enma_form" then
        -- Enma colossal (echelle 13, ~1 000 u de haut) sur le serveur Event : la camera recule et monte
        -- d'autant. Ailleurs, forme geante (echelle 7) : meme cadrage, a l'echelle (03/11/2026).
        local k = GetGlobalBool("Ark_EnmaColosse", false) and 1 or (7 / 13)
        local offset = Vector(0, 0, 720 * k)
        local backward = 1250 * k

        view.origin = view.origin
                     - goalAngles:Forward() * backward
                     + offset

        local tr = util.TraceHull({
            start = ply:EyePos(),
            endpos = view.origin,
            filter = ply,
            mins = Vector(-8, -8, -8),
            maxs = Vector(8, 8, 8)
        })

        if tr.Hit then
            view.origin = tr.HitPos + tr.HitNormal * 8
        end

        -- 22/12 (suite report-bug #35) : forme dessinee par PrePlayerDraw ; sans drawviewer, invisible au lanceur en 1re personne
        view.drawviewer = true
        return view
    end

    if futonRepulsionBlend > 0.01 then
        local target = ply:GetPos() + Vector(0, 0, 50)
        local forward = ply:GetForward()
        local right = ply:GetRight()

        local camPos = target + (forward * 400) + (right * 30) + Vector(0, 0, 20)

        local tr = util.TraceHull({
            start = target,
            endpos = camPos,
            filter = ply,
            mins = Vector(-4, -4, -4),
            maxs = Vector(4, 4, 4)
        })

        local repOrigin = tr.HitPos + tr.HitNormal * 4
        local repAngles = (target - repOrigin):Angle()
        local repFov = 80

        view.origin = LerpVector(futonRepulsionBlend, view.origin, repOrigin)
        view.angles = LerpAngle(futonRepulsionBlend, view.angles, repAngles)
        view.fov = Lerp(futonRepulsionBlend, view.fov, repFov)
        view.drawviewer = true
    end

if camMode == "dragon" then
    local offset   = Vector(0, 0, 120)
    local backward = 600
    local desiredOrigin = view.origin - goalAngles:Forward() * backward + offset

    local traceStart = ply:EyePos()
    local filt = ply
    if ply == LocalPlayer() and ply:GetNWBool("Ark_IsDragonForm", false) then
        traceStart = ply:GetPos() + Vector(0, 0, 64)
        local d = ply:GetNWEntity("DragonEntity")
        if IsValid(d) then filt = { ply, d } end
    elseif ply == LocalPlayer() and ply:GetNWBool("Ark_ShotonDragonRide", false) then
        traceStart = ply:GetPos() + Vector(0, 0, 64)
        local d = ply:GetNWEntity("Ark_ShotonDragonEnt")
        if IsValid(d) then filt = { ply, d } end
    end
    local tr = util.TraceHull({
        start  = traceStart,
        endpos = desiredOrigin,
        filter = filt,
        mins   = Vector(-4, -4, -4),
        maxs   = Vector(4, 4, 4),
        mask   = MASK_SOLID
    })
    if tr.Hit then
        view.origin = tr.HitPos + tr.HitNormal * 5
    else
        view.origin = desiredOrigin
    end
    return view
end

if camMode == "yagai_dragon" then

    local offset   = Vector(0, 0, 95)
    local backward = 760
    local desiredOrigin = view.origin - goalAngles:Forward() * backward + offset

    local tr = util.TraceHull({
        start  = ply:EyePos(),
        endpos = desiredOrigin,
        filter = ply,
        mins   = Vector(-4, -4, -4),
        maxs   = Vector(4, 4, 4),
        mask   = MASK_SOLID
    })

    if tr.Hit then
        view.origin = tr.HitPos + tr.HitNormal * 5
    else
        view.origin = desiredOrigin
    end

    view.angles = goalAngles + Angle(8, 0, 0)
    view.drawviewer = true
    return view
end

if camMode == "golem" and DansGolem(ply) then
    local offset   = Vector(0, 0, 180)
    local backward = 450
    local desiredOrigin = view.origin - goalAngles:Forward() * backward + offset
    local tr = util.TraceHull({
        start  = ply:EyePos(),
        endpos = desiredOrigin,
        filter = ply,
        mins   = Vector(-4, -4, -4),
        maxs   = Vector(4, 4, 4),
        mask   = MASK_SOLID
    })
    if tr.Hit then view.origin = tr.HitPos + tr.HitNormal * 5 else view.origin = desiredOrigin end
    -- (30/11/2026, report #34) le golem est dessine par le PrePlayerDraw du joueur : en premiere personne
    -- (style 0, ark_cam_enabled 0), la camera reculait de 450 sans montrer le golem.
    view.drawviewer = true
    return view
end

if camMode == "shukaku" then
    local offset   = Vector(0, 0, 400)
    local backward = 1100
    local desiredOrigin = view.origin - goalAngles:Forward() * backward + offset
    local tr = util.TraceHull({
        start  = ply:EyePos(),
        endpos = desiredOrigin,
        filter = ply,
        mins   = Vector(-6, -6, -6),
        maxs   = Vector(6, 6, 6),
        mask   = MASK_SOLID
    })
    if tr.Hit then view.origin = tr.HitPos + tr.HitNormal * 5 else view.origin = desiredOrigin end
    -- 22/12 (suite report-bug #35) : forme dessinee par PrePlayerDraw ; sans drawviewer, invisible au lanceur en 1re personne
    view.drawviewer = true
    return view
end



if camMode == "miriade" then
    local offset   = Vector(0, 0, 400)
    local backward = 1200
    local desiredOrigin = view.origin - goalAngles:Forward() * backward + offset
    local tr = util.TraceHull({
        start  = ply:EyePos(),
        endpos = desiredOrigin,
        filter = ply,
        mins   = Vector(-10, -10, -10),
        maxs   = Vector(10, 10, 10),
        mask   = MASK_SOLID
    })
    if tr.Hit then view.origin = tr.HitPos + tr.HitNormal * 5 else view.origin = desiredOrigin end
    -- 22/12 (suite report-bug #35) : forme dessinee par PrePlayerDraw ; sans drawviewer, invisible au lanceur en 1re personne
    view.drawviewer = true
    return view
end

if ply:GetNWBool("Ark_CapturedByPuppet", false) then
    local captor = ply:GetNWEntity("Ark_CaptorPuppet")
    local refPos = IsValid(captor) and captor:GetPos() or ply:GetPos()

    local offset = Vector(0, 0, 150)
    local back = goalAngles:Forward() * -220

    local targetOrigin = refPos + offset + back

    local tr = util.TraceLine({
        start = refPos + Vector(0,0,50),
        endpos = targetOrigin,
        filter = {ply, captor},
        mask = MASK_SOLID
    })

    view.origin = tr.HitPos + tr.HitNormal * 2
    view.angles = (refPos + Vector(0,0,40) - view.origin):Angle()
    view.drawviewer = true
    return view
end

    if view.drawviewer and next(ARK_CAM_DECALAGES) ~= nil then
        for _, f in pairs(ARK_CAM_DECALAGES) do
            local d = f(ply)
            if d then
                local voulu = view.origin + d
                local tr = util.TraceHull({
                    start  = view.origin,
                    endpos = voulu,
                    filter = ply,
                    mins   = Vector(-4, -4, -4),
                    maxs   = Vector(4, 4, 4),
                    mask   = MASK_SOLID
                })
                view.origin = tr.Hit and (tr.HitPos + tr.HitNormal * 5) or voulu
                break
            end
        end
    end

    for _, f in pairs(ARK_CAM_SCENE) do f(ply, view) end

    -- PREMIERE PERSONNE : on voit son corps, ses mains, ses jutsu (ark_core/cam/cl_ark_corps_pp.lua)
    if not view.drawviewer and ARK_CORPS_PP then ARK_CORPS_PP.Appliquer(ply, view) end

    return view
end)

-- Bloque le zoom moteur GMod (+zoom) quand la caméra custom contrôle la vue :
-- si la touche du mode combat est aussi bindée sur +zoom, le moteur force un
-- FOV première personne qui casse la caméra TPS.
hook.Add("PlayerBindPress", "ArkCam_BlockEngineZoom", function(ply, bind, pressed)
    if bind ~= "+zoom" then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if convar_enabled:GetBool() and currentCamStyle ~= 0 then return true end
    if lp:GetNWBool("InCombatMode", false) then return true end
    if lp:GetNWString("ArkCameraMode", "normal") ~= "normal" then return true end
end)

-- Hauteur des bandes noires. Declaree ICI et pas plus bas : l'annonce de mode
-- s'en sert pour se poser juste au-dessus de la bande, et une locale n'est
-- visible que par le code ecrit apres elle.
local ARK_CINEMA_BAR_HEIGHT_FRAC = 0.12   -- 12 % de l'ecran par bande

-- ─── Mode cinéma : trois façons de traiter le chat, puis l'écran vide ────────
--
-- Le mode cinéma servait surtout à couper le décor pour filmer. Mais beaucoup
-- l'évitaient pour une seule raison : il fallait choisir entre voir TOUT le
-- chat, ou ne rien voir — donc rater les /me, /na et /it, qui sont justement ce
-- qu'on veut lire pendant une scène.
--
--   1  Chat complet   — rien n'est masqué
--   2  Actions seules — uniquement /me, /na et /it
--   3  Sans chat      — écran net
--   puis « Écran vide » : sans chat, sans bandes noires et sans HUD (cl_ark_ecran_vide.lua)
--
-- La touche du mode cinéma parcourt les cinq états (arrêt inclus), pour
-- n'avoir qu'une seule touche à retenir. `ark_cinema_chat` change uniquement le
-- traitement du chat, pour qui préfère la lier à part.
_G.ARK_CINEMA_ACTIVE = _G.ARK_CINEMA_ACTIVE or false
_G.ARK_CINEMA_CHAT   = _G.ARK_CINEMA_CHAT or 1

local CINEMA_LABELS = {
    [1] = { titre = "MODE CINÉMA",  sous = "Chat complet" },
    [2] = { titre = "MODE CINÉMA",  sous = "Actions seules  ·  /me  /na  /it" },
    [3] = { titre = "MODE CINÉMA",  sous = "Sans chat" },
}
local CINEMA_LABEL_OFF = { titre = "MODE CINÉMA", sous = "Désactivé" }
local CINEMA_LABEL_VIDE = { titre = "MODE CINÉMA", sous = "Écran vide" }

surface.CreateFont("ARK_Cinema_Titre", { font = "Poppins SemiBold", size = 26, weight = 600, antialias = true })
surface.CreateFont("ARK_Cinema_Sous",  { font = "Poppins",          size = 17, weight = 500, antialias = true })

-- Annonce à l'écran : elle apparaît vite, tient à peine, et s'efface. Le but
-- est de savoir où on en est sans casser l'immersion — pas d'afficher un HUD.
local cinemaLabelAt, cinemaLabelData = 0, nil
local CINEMA_LABEL_IN, CINEMA_LABEL_HOLD, CINEMA_LABEL_OUT = 0.18, 1.1, 0.7

local function ArkCinemaAnnounce(data)
    cinemaLabelData = data
    cinemaLabelAt = CurTime()
end

-- Le chat de SCB étiquette chaque ligne (line.chat_category) avec la nature
-- envoyée par le serveur. On s'en sert pour masquer/réafficher les lignes DÉJÀ
-- présentes quand on change de mode — sinon changer de mode ne nettoierait que
-- l'avenir.
local function ArkCinemaKindAllowed(kind)
    if not _G.ARK_CINEMA_ACTIVE then return true end
    local mode = _G.ARK_CINEMA_CHAT or 1
    if mode == 1 then return true end
    if mode == 3 then return false end
    return kind == "action"
end

local function ArkCinemaApplyToExisting()
    if not scb or not scb.chatbox then return end
    local scroll = scb.chatbox.scroll_panel
    if not IsValid(scroll) then return end
    local canvas = scroll:GetCanvas()
    if not IsValid(canvas) then return end

    for _, line in ipairs(canvas:GetChildren()) do
        if IsValid(line) then
            line:SetVisible(ArkCinemaKindAllowed(line.chat_category))
        end
    end
    scroll:InvalidateLayout(true)
end

-- Chaînage UNE SEULE FOIS. Réinstaller ce wrapper à chaque changement de mode
-- l'empilerait sur lui-même : c'est la récursion qui a déjà fait planter le
-- client en croisant le filtre du menu staff.
if not _G.ARK_CINEMA_ChatChained then
    _G.ARK_CINEMA_ChatChained = true

    local originalAddText = chat.AddText
    chat.AddText = function(...)
        -- La nature est posée juste avant l'appel par le receveur de chat de
        -- proximité. Tout ce qui n'en porte pas (système, notifications) compte
        -- comme non-RP : en « actions seules », l'écran ne garde que le jeu.
        local kind = _G.ARK_CHAT_IncomingKind
        if not ArkCinemaKindAllowed(kind) then return end
        return originalAddText(...)
    end
end

local function ArkCinemaSetMode(actif, chatMode, vide)
    _G.ARK_CINEMA_ACTIVE = actif
    if chatMode then _G.ARK_CINEMA_CHAT = chatMode end
    ARK_EcranVide(actif and vide)

    ArkCinemaApplyToExisting()
    if actif and vide then
        -- Plus rien à l'écran ensuite : l'annonce dit aussi par où on en sort.
        local touche = Ark_GetKeyForAction and Ark_GetKeyForAction("cinema_mode") or "f6"
        CINEMA_LABEL_VIDE.sous = (touche == "" or touche == "none") and "Écran vide"
            or "Écran vide  ·  " .. string.upper(touche) .. " pour en sortir"
        ArkCinemaAnnounce(CINEMA_LABEL_VIDE)
        return
    end
    ArkCinemaAnnounce(actif and CINEMA_LABELS[_G.ARK_CINEMA_CHAT] or CINEMA_LABEL_OFF)
end

--- L'écran vide s'arrête seul (mort, écran de personnage) : tout revient, HUD et chat.
--- Un écran de personnage tient lui-même ARK_CINEMA_ACTIVE pendant qu'il est ouvert : on n'y touche pas.
function ARK_CinemaFinVide(ecranDePersonnage)
    if not ecranDePersonnage then ArkCinemaSetMode(false, 1) return end
    ARK_EcranVide(false)
    _G.ARK_CINEMA_CHAT = 1
    ArkCinemaApplyToExisting()
end

concommand.Add("ark_toggle_cinema", function()
    -- Arrêt → complet → actions seules → sans chat → écran vide → arrêt.
    if not _G.ARK_CINEMA_ACTIVE then
        ArkCinemaSetMode(true, 1)
    elseif _G.ARK_ECRAN_VIDE then
        ArkCinemaSetMode(false)
    elseif (_G.ARK_CINEMA_CHAT or 1) < 3 then
        ArkCinemaSetMode(true, (_G.ARK_CINEMA_CHAT or 1) + 1)
    else
        ArkCinemaSetMode(true, 3, true)
    end
end)

-- Ne change QUE le traitement du chat, sans quitter le mode cinéma.
concommand.Add("ark_cinema_chat", function()
    if not _G.ARK_CINEMA_ACTIVE then
        ArkCinemaSetMode(true, 1)
        return
    end
    local suivant = (_G.ARK_CINEMA_CHAT or 1) + 1
    if suivant > 3 then suivant = 1 end
    ArkCinemaSetMode(true, suivant)
end)

hook.Add("HUDPaint", "ARK_Cinema_ModeLabel", function()
    if cinemaLabelAt == 0 or not cinemaLabelData then return end

    local t = CurTime() - cinemaLabelAt
    local total = CINEMA_LABEL_IN + CINEMA_LABEL_HOLD + CINEMA_LABEL_OUT
    if t > total then
        cinemaLabelAt, cinemaLabelData = 0, nil
        return
    end

    local a
    if t < CINEMA_LABEL_IN then
        a = t / CINEMA_LABEL_IN
    elseif t < CINEMA_LABEL_IN + CINEMA_LABEL_HOLD then
        a = 1
    else
        a = 1 - ((t - CINEMA_LABEL_IN - CINEMA_LABEL_HOLD) / CINEMA_LABEL_OUT)
    end
    a = math.Clamp(a, 0, 1)

    local w, h = ScrW(), ScrH()
    -- Posé juste au-dessus de la bande du bas : dans le cadre de l'image, là où
    -- l'œil ne cherche pas l'action.
    local y = h - math.Round(h * ARK_CINEMA_BAR_HEIGHT_FRAC) - math.Round(h * 0.075)

    local alpha = math.floor(255 * a)
    if cinemaLabelData == CINEMA_LABEL_VIDE then
        -- Sans bandes ni HUD, la sortie doit se lire même sur la neige : contour sombre.
        local clair, sombre = Color(236, 232, 224, alpha), Color(0, 0, 0, math.floor(alpha * 0.7))
        draw.SimpleTextOutlined(cinemaLabelData.titre, "ARK_Cinema_Titre", w * 0.5, y,
            clair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, sombre)
        draw.SimpleTextOutlined(cinemaLabelData.sous, "ARK_Cinema_Sous", w * 0.5, y + math.Round(h * 0.033),
            clair, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, sombre)
        return
    end
    draw.SimpleText(cinemaLabelData.titre, "ARK_Cinema_Titre", w * 0.5, y,
        Color(236, 232, 224, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(cinemaLabelData.sous, "ARK_Cinema_Sous", w * 0.5, y + math.Round(h * 0.033),
        Color(190, 196, 206, math.floor(alpha * 0.85)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- ─── Mode cinéma : bandes noires letterbox animées (haut + bas) ───
-- Glissent depuis le haut et le bas à l'activation, se rétractent à l'arrêt.
local ARK_CINEMA_ANIM_SPEED      = 6      -- vitesse d'entrée/sortie (lerp)
local arkCinemaBarFrac = 0

hook.Add("HUDPaint", "ARK_Cinema_Letterbox", function()
    -- Pas de bandes cinéma en SÉLECTION de personnage (on les garde pour le créateur
    -- et le reste du jeu). Le menu de sélection = _G.ARK_CharacterSelectMenu.
    -- Pas de bandes cinema sur les ecrans de PERSONNAGE : selection, ecran
    -- animateur, et creation. Ces trois-la ont leur propre mise en scene, les
    -- bandes viendraient rogner une interface qu'on est en train de lire.
    local inCharSelect = IsValid(_G.ARK_CharacterSelectMenu)
        or IsValid(_G.ARK_AnimatorMenu)
        or (ArkCreator and IsValid(ArkCreator._frame))
    -- Écran vide : les bandes se rétractent, comme à l'arrêt.
    local target = (_G.ARK_CINEMA_ACTIVE and not inCharSelect and not _G.ARK_ECRAN_VIDE) and 1 or 0
    arkCinemaBarFrac = Lerp(FrameTime() * ARK_CINEMA_ANIM_SPEED, arkCinemaBarFrac, target)

    if arkCinemaBarFrac <= 0.002 then return end

    local w, h = ScrW(), ScrH()
    local barH = math.Round(h * ARK_CINEMA_BAR_HEIGHT_FRAC * arkCinemaBarFrac)
    if barH <= 0 then return end

    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawRect(0, 0, w, barH)            -- bande du haut
    surface.DrawRect(0, h - barH, w, barH)     -- bande du bas
end)

-- Mode cinéma : masque le net_graph pendant le cinéma. RunConsoleCommand("net_graph")
-- est BLOQUÉ par GMod (erreur "Command is blocked!") — on passe par HUDShouldDraw :
-- "NetGraph" est l'élément HUD moteur, le masquer ici est instantané et se
-- restaure tout seul à la sortie (aucun état à sauvegarder).
hook.Add("HUDShouldDraw", "ARK_Cinema_NetGraph", function(name)
    if name == "NetGraph" and _G.ARK_CINEMA_ACTIVE then
        return false
    end
end)

print("[Arkaïa] Caméra 3D chargée (avec mode Dragon).")

hook.Add("CalcView", "ArkCam_SuitonVague", function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end
    if ply:GetNWString("ArkCameraMode") ~= "suiton_vague" then return end

    local eye = ply:EyePos()
    local forward = angles:Forward()

    local offset = Vector(0, 0, 60)
    local backward = 280

    local desired = eye - forward * backward + offset

    local tr = util.TraceHull({
        start = eye,
        endpos = desired,
        filter = ply,
        mins = Vector(-4, -4, -4),
        maxs = Vector(4, 4, 4)
    })

    local cam = {
        origin = tr.HitPos + tr.HitNormal * 4,
        angles = angles,
        fov = ARK_CamFov(fov),
        drawviewer = true
    }

    return cam
end)

