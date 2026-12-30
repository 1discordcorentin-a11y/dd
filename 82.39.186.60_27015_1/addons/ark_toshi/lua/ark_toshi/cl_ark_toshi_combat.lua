-- oink.industries
-- lua source: addons/ark_toshi/lua/ark_toshi/cl_ark_toshi_combat.lua
-- ───────────────────────────────────────────────────────────────
-- Combat, côté client : touches et caméra.
--
-- Touches : F parade parfaite (22/11), clic gauche M1 ou parade, clic droit brise-garde. Le mode combat (B), le dash et
-- le double saut sont ceux du serveur. Alt + molette : distance de la caméra.
--
-- Caméra : bras de 220 cm, pivot centré à 148 cm hors combat, par-dessus l'épaule
-- droite en combat (55 cm à droite, 120 cm de haut), distance 100 à 600 cm
-- par pas de 100. Hors combat le perso se tourne vers sa course (350°/s),
-- en combat il suit la caméra. Reprise d'ark_vue, sans notification ni
-- touche propre : le mode combat vient du serveur. 16/11 (décision de Toshi) : elle
-- prend la main dans un style ark_toshi (une lame, taijutsu expert), la caméra du
-- serveur se retire (ARK_CAM_CEDE.ArkToshi) ; elle se retire à son tour devant tout
-- autre module qui a la main (K.VueActive).
-- ───────────────────────────────────────────────────────────────

local C = Ark_Toshi.Config
local K = Ark_Toshi.Combat

-- ── Touches ─────────────────────────────────────────────────────────────────

local ACTIONS = {garde_on = 0, garde_off = 1}
local function Envoyer(a)
    net.Start("ark_toshi_combat")
    net.WriteUInt(ACTIONS[a], 2)
    net.SendToServer()
end
K.Envoyer = Envoyer

local precedent = {}
local function Appui(code)
    local bas = code ~= nil and input.IsButtonDown(code) or false
    local avant = precedent[code or 0]
    precedent[code or 0] = bas
    return bas and not avant, bas
end

-- 16/11 : la garde est une action du menu des touches d'Arkaïa (toshi_garde, F par défaut) : on lit la touche choisie
-- par le joueur, relue quand il change ses touches. Sans le système de touches : F.
local codeGarde, codeGardeLu = nil, false
local function CodeGarde()
    if not codeGardeLu then
        codeGardeLu = true
        if Ark_GetKeyCodeForAction then codeGarde = Ark_GetKeyCodeForAction("toshi_garde") else codeGarde = KEY_F end
    end
    return codeGarde
end
K.CodeGarde = CodeGarde
hook.Add("ARK_KeybindsChanged", "Ark_Toshi_Garde", function() codeGardeLu = false end)

-- Un système qui a pris le clavier (ARK_KEYBINDINGS_SUSPENSION : outil de tournage, échecs, cuisine...) ; ou, garde
-- sur F, une technique active dont F est la touche (marque de l'insecte Aburame, Faucheuse, scorpion monté) : la garde
-- lui laisse la main.
local function ClavierPris(ply, code)
    local S = ARK_KEYBINDINGS_SUSPENSION
    if S and next(S) then
        for _, suspendu in pairs(S) do if suspendu(ply) then return true end end
    end
    if code ~= KEY_F then return false end
    if ARK_ABURAME_MOUCHARD_ACTIF and ARK_ABURAME_MOUCHARD_ACTIF() then return true end
    -- la Chastiefol en main : F est la touche de sa monture (sa parade a elle est au clic droit)
    local w = ply:GetActiveWeapon()
    if IsValid(w) and w:GetClass() == "ark_swep_chastiefol" then return true end
    return ply:GetNWBool("Ark_KamiFaucheuseFly", false) or ply:GetNWString("ArkCameraMode", "normal") == "scorpion_mount"
end
K.ClavierPris = ClavierPris

local gardeEnvoyee = false

hook.Add("Think", "Ark_Toshi_CombatTouches", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not gardeEnvoyee and not K.EnCombat(ply) then return end
    local code = CodeGarde()
    local occupe = ply:IsTyping() or gui.IsGameUIVisible() or gui.IsConsoleVisible() or IsValid(vgui.GetKeyboardFocus())
        or ClavierPris(ply, code)
    local pF, basF = Appui(code)
    if occupe or not ply:Alive() or not K.EnCombat(ply) then gardeEnvoyee = false return end
    -- 22/11 (Toshi : « F = uniquement une parade parfaite ») : l'APPUI lance une parade ; la tenir ou la relâcher ne
    -- change rien (elle dure sa fenêtre, le serveur la retire seul). Plus de message au relâchement.
    if pF then Envoyer("garde_on") gardeEnvoyee = true end
    if not basF then gardeEnvoyee = false end
end)

-- Garde et endurance (retours 5, Toshi : « fais comme le kenjutsu : c'était un cercle bleu à côté de toi », et pareil
-- pour l'adversaire) : la jauge en cercle du kenjutsu classique, PARTAGÉE avec lui (ARK_KEN_CLASSIC.OuvrirJaugeGarde
-- et DessinerJaugeGarde, ark_kenjutsu cl_guard.lua) : même texture, même bande, mêmes couleurs, même place (à côté du
-- perso, face à la caméra), même échelle. Le bloc rectangulaire des retours 4 et son repli au milieu de l'écran sont
-- retirés, pour soi comme au-dessus de la cible (et leurs convars ark_toshi_hud_3d, _cote, _taille).
--  * Parade (22/11 : plus de jauge de garde) : la bande bleue du classique, pleine à l'appui de F, qui se vide jusqu'à
--    la fin de la fenêtre de la garde parfaite ; vide hors parade.
--  * Endurance : dans le même cercle, sans prendre de place : un anneau fin juste à l'intérieur de l'ellipse (rayons
--    37 à 42 ; la bande de garde va de 48 à 60,67), sur un fond sombre qui montre ce qui manque. Vert ; rouge sous le
--    coût d'un coup (le serveur refuse alors le coup) ; gris tant que la récupération n'a pas repris
--    (C.ENDURANCE.delai après la dernière dépense). Un arc sous l'ellipse aurait agrandi la jauge : l'anneau intérieur
--    se lit à part (fin, vert, au centre) sans rien ajouter autour.
--
--          .-~~~~-.        bande de garde : la jauge du classique (bleu plein -> rouge vide)
--        /  .--.   \       anneau intérieur : endurance (vert / rouge / gris)
--       |  ( 1.5 )  |      centre : compte à rebours, seulement garde brisée
--        \  '--'   /
--          '-____-'
--
-- Quand :
--  * soi : en mode combat d'ark_toshi, dès que la garde ou l'endurance n'est pas pleine, que la garde est levée ou
--    brisée ; rien quand tout est plein et au repos ; troisième personne seulement (comme le classique) ;
--  * un autre joueur en mode combat, à moins de 600 u (comme le classique), quand il garde, que sa garde est brisée,
--    ou pendant 2,5 s après une perte de garde, une dépense d'endurance ou un coup reçu (vie en baisse) : même logique
--    que ArkClassicGuardShowUntil, calculée ici sans rien de plus sur le réseau ;
--  * jamais sur un joueur caché (Ark_Toshi.Cache : invisible, mort, spectateur), jamais en mode tournage.
-- Garde parfaite (22/11, Toshi : « la durée de la parade parfaite doit être montrée par le cercle bleu ») : pendant la
-- fenêtre, la BANDE BLEUE elle-même se vide en PARADE.parfaite s (bleu plein tant qu'elle dure), pour soi comme chez
-- l'adversaire. Le liseré clair autour de l'ellipse (18/11) est retiré. Fenêtre lue avec le relevé (K.FenetreParfaite :
-- celle de l'annonce du serveur), fraction calculée à l'image depuis son échéance.
-- L'endurance d'un autre joueur : Ark_Toshi_Endu / EnduT passent en ARK_NV PVS (sh_ark_netvar.lua), écrites à la
-- dépense seulement ; la récupération se calcule ici (Ark_Toshi.Endurance).
-- Coût : variables réseau relevées 10 fois par seconde au plus (une passe sur les joueurs), dessin depuis ce relevé
-- dans PostDrawTranslucentRenderables (passes de profondeur et de ciel sautées, comme le classique). Rien d'alloué par
-- image : position et angle sont les scratch du classique, secteurs précalculés une fois, couleurs de la charte et
-- scratch UI.C, textes mémorisés par dixième. ARK_UI et ARK_KEN_CLASSIC se chargent après cet addon : lus au dessin.
hook.Remove("HUDPaint", "Ark_Toshi_GardeJauge")
hook.Remove("ArkCombat_AfterSpeedText", "Ark_Toshi_HudPlace")

local JAUGE = {
    PORTEE = 600,               -- u, comme le classique
    MONTRER = 2.5,              -- s après une perte (adversaire)
    RELEVE = 0.1,               -- s entre deux relevés des variables réseau
    ENDU_INT = 37, ENDU_EXT = 42,
    -- 23/11 (fps) : 32 secteurs au lieu de 96. Chaque secteur est un surface.DrawPoly, soit un appel de dessin à part
    -- en 3D2D : 2,3 µs et ~44 octets alloués chacun (banc). 96 secteurs = ~0,2 ms par jauge visible, 1,5 à 3 ms par
    -- image dans une mêlée de 10 à 20 jauges ; 32 = ~0,08 ms. Écart au cercle vrai à l'écran : 0,2 px au plus près.
    SECTEURS = 32,
    LISSAGE = 14,               -- comme le classique
}
K.JAUGE = JAUGE

-- joueur -> relevé (valeurs brutes du dernier relevé, valeurs affichées lissées)
local suivis = setmetatable({}, {__mode = "k"})
K.JaugeSuivis = suivis
local prochainReleve = -1
local anneauEndu = nil          -- secteurs de l'anneau d'endurance, faits une fois (ARK_KEN_CLASSIC.Anneau)

local function Relever(ct)
    local E = C.ENDURANCE
    for _, p in ipairs(player.GetAll()) do
        local s = suivis[p]
        if not (p:Alive() and K.EnCombat(p)) then
            if s then suivis[p] = nil end
            continue
        end
        if not s then s = {} suivis[p] = s end
        local enduT = p:GetNWFloat("Ark_Toshi_EnduT", -1000)
        local hp = p:GetNWInt("Ark_HP", 0)
        local e = Ark_Toshi.Endurance(p, ct)
        -- perte récente : endurance dépensée, vie en baisse
        if s.enduT and (enduT > s.enduT or hp < s.hp) then s.montrer = ct + JAUGE.MONTRER end
        s.enduT, s.hp = enduT, hp
        -- 22/11 : parade fermée au contact annoncée (K.ParadeFermee) : le cercle disparaît tout de suite
        s.garde = K.Garde(p) and p.Ark_Toshi_GardeTombee == nil
        s.parade = K.FenetreParfaite(p)             -- échéance de la garde parfaite, ou nil
        s.e, s.eMax = e, E.max
        s.bas = e < E.cout
        s.attente = e < E.max and ct < enduT + E.delai
        s.hauteur = p:OBBMaxs().z
    end
end

-- 22/11 (Toshi : « quand j'arrive à faire une parade parfaite, il faut que ça m'enlève directement ma parade, pour que je
-- puisse répliquer ») : parade fermée par le coup qu'elle a paré (sv_ark_toshi_combat.lua, FermerAuContact), annoncée par
-- le message de la parade (échéance 0, sh_ark_toshi_anim.lua). La garde tombe à `libre` (l'heure du coup paré + la
-- latence du pareur) chez ce client comme chez le serveur, sans attendre la variable réseau (K.Garde) : immobilisation,
-- refus du clic et posture finissent ensemble des deux côtés, pas de recalage. Le cercle bleu disparaît tout de suite.
function K.ParadeFermee(ent, libre)
    if not IsValid(ent) then return end
    libre = tonumber(libre) or CurTime()
    ent.Ark_Toshi_GardeTombee = libre
    if ent.Ark_Toshi_ParfaiteJusqua and ent.Ark_Toshi_ParfaiteJusqua > libre then ent.Ark_Toshi_ParfaiteJusqua = libre end
    local s = suivis[ent]
    if s then s.garde, s.parade = false, nil end
end

local PORTEE2 = JAUGE.PORTEE * JAUGE.PORTEE
-- 22/11 (fps) : fond de l'anneau d'endurance dessiné SEULEMENT sous la partie vide. Avant : les 96 secteurs du fond, puis
-- l'endurance par-dessus ; ses couleurs (vert, rouge, gris de la charte) sont opaques et recouvraient tout le fond déjà
-- dessiné (endurance pleine : 192 polygones par jauge et par image, 96 utiles). Le secteur entamé est découpé au même
-- angle, aux mêmes sommets que la fin du remplissage (ARK_KEN_CLASSIC.RemplirAnneau) : arête commune, mêmes pixels.
-- Couleur d'endurance non opaque : tout le fond, comme avant.
local FOND_PARTIEL = {{}, {}, {}, {}}
local function RemplirFond(ring, depuis, couleur)
    local n = ring.n
    local debut = math.Clamp(depuis, 0, 1) * n
    if debut >= n then return end
    surface.SetDrawColor(couleur)
    local sectors = ring.sectors
    local whole = math.floor(debut)
    if debut > whole then
        local base, a = sectors[whole + 1], math.rad(-90 - debut * 360 / n)
        FOND_PARTIEL[1].x, FOND_PARTIEL[1].y = math.cos(a) * ring.outer, math.sin(a) * ring.outer
        FOND_PARTIEL[2].x, FOND_PARTIEL[2].y = math.cos(a) * ring.inner, math.sin(a) * ring.inner
        FOND_PARTIEL[3].x, FOND_PARTIEL[3].y = base[3].x, base[3].y
        FOND_PARTIEL[4].x, FOND_PARTIEL[4].y = base[4].x, base[4].y
        surface.DrawPoly(FOND_PARTIEL)
        whole = whole + 1
    end
    for i = whole + 1, n do surface.DrawPoly(sectors[i]) end
end
hook.Add("PostDrawTranslucentRenderables", "Ark_Toshi_GardeJauge", function(depth, sky)
    if depth or sky or ARK_KIRI_RENDU then return end      -- ARK_KIRI_RENDU : salle du ciel de Kiri, aucun joueur (fps)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    local ct = CurTime()
    local t = RealTime()
    if t >= prochainReleve then
        prochainReleve = t + JAUGE.RELEVE
        Relever(ct)
    end
    if next(suivis) == nil then return end
    local P, UI = ARK_KEN_CLASSIC, ARK_UI
    if not (P and P.OuvrirJaugeGarde and P.DessinerJaugeGarde and P.RemplirAnneau) then return end
    anneauEndu = anneauEndu or P.Anneau(JAUGE.ENDU_INT, JAUGE.ENDU_EXT, JAUGE.SECTEURS)
    local dureeParade = math.max(tonumber(K.CFG.PARADE.parfaite) or 0, 0.01)
    local moi = LocalPlayer()
    local image = FrameNumber()
    local k = math.min(FrameTime() * JAUGE.LISSAGE, 1)
    local eye, view = nil, nil
    for p, s in pairs(suivis) do
        local vis
        if p == moi then
            vis = (s.garde or s.e < s.eMax - 0.5 or (s.eAff ~= nil and s.eAff < 0.999)) and p:ShouldDrawLocalPlayer()
        else
            vis = s.garde or ct < (s.montrer or 0)
        end
        vis = vis and IsValid(p) and p:Alive() and not Ark_Toshi.Cache(p)
        local pos
        if vis then
            pos = p:GetPos()
            eye = eye or EyePos()
            if p ~= moi and pos:DistToSqr(eye) >= PORTEE2 then vis = false end
        end
        if vis then
            view = view or EyeAngles()
            local ef = math.Clamp(s.e / math.max(s.eMax, 1), 0, 1)
            -- lissé une fois par image (la passe peut revenir pour un reflet), posé sur la valeur une fois arrivé.
            -- 21/12 : `or s.eAff == nil` : une passe de la MÊME image où le joueur n'était pas visible (reflet d'eau,
            -- miroir, caméra de rendu : autre point de vue, hors portée) remet eAff à nil sans toucher s.image ; la
            -- passe suivante sautait le calcul et dessinait avec nil (math.Clamp dans RemplirFond, 90 joueurs, 19:15).
            if s.image ~= image or s.eAff == nil then
                s.image = image
                s.eAff = s.eAff and s.eAff + (ef - s.eAff) * k or ef
                if math.abs(s.eAff - ef) < 0.001 then s.eAff = ef end
            end
            P.OuvrirJaugeGarde(pos, s.hauteur, view)
            -- garde parfaite : la bande bleue se vide jusqu'à la fin de la fenêtre (couleur de la jauge pleine)
            local reste = s.parade and s.garde and (s.parade - ct) or 0
            P.DessinerJaugeGarde(math.Clamp(reste / dureeParade, 0, 1), false, P.CouleurGarde(1))
            if UI then
                local ce = s.bas and UI.DANGER or (s.attente and UI.DIM or UI.SUCCESS)
                if (ce.a or 255) >= 255 then
                    RemplirFond(anneauEndu, s.eAff, UI.C(UI.BG, 150))
                else
                    P.RemplirAnneau(anneauEndu, 1, UI.C(UI.BG, 150))
                end
                P.RemplirAnneau(anneauEndu, s.eAff, ce)
            end
            cam.End3D2D()
        else
            s.eAff = nil
        end
    end
end)

-- F (lampe) et Ctrl (+duck) restent libres hors combat ; la lampe n'est bloquée que si la garde est sur F
hook.Add("PlayerBindPress", "Ark_Toshi_CombatLiaisons", function(ply, bind, presse)
    if not K.EnCombat(ply) then return end
    if bind == "impulse 100" and CodeGarde() == KEY_F then return true end
end)

-- ── Caméra de combat ──────────────────────────────────────────────────────────

local cvActif = CreateClientConVar("ark_toshi_vue", "1", true, false, "Camera de combat Ark_Toshi (0 = coupee)")
-- 16/11 (retour de Toshi : « le changement de caméra, on n'aime pas trop ») : RETOUR À LA CAMÉRA DU SERVEUR, partout.
-- Notre caméra reste dans le code, mais ne prend plus jamais la main d'elle-même : il faut ark_toshi_vue_combat 1
-- (convar client, 0 par défaut, nom neuf pour ne pas hériter d'un ark_toshi_vue = 1 déjà sauvé). Elle causait la
-- première personne en frappant et en étant frappé : la caméra du serveur s'effaçait (ARK_CAM_CEDE.ArkToshi, vrai
-- pendant un fondu) alors que la nôtre ne rendait rien à cette image ; personne ne rendait de vue, le jeu prenait la
-- sienne, à la première personne (prouvé au banc, section K).
local cvCombat = CreateClientConVar("ark_toshi_vue_combat", "0", true, false, "Camera de combat Ark_Toshi (0 = camera du serveur, defaut)")
local cvDistance = CreateClientConVar("ark_toshi_vue_distance", "220", true, false, "Distance de la camera (cm, 100 a 600)")
-- vitesse de la souris dans la caméra : 1 = la même que dans le jeu
local cvSensi = CreateClientConVar("ark_toshi_vue_sensi", "1", true, false, "Vitesse de la souris dans la camera (1 = comme le jeu)")

local CAM = {
    ECHELLE = C.ECHELLE,          -- cm -> unités, même rapport que les anims et les élans
    NORMAL = Vector(0, 0, 148),   -- pivot hors combat
    COMBAT = Vector(0, 55, 120),  -- pivot en combat
    ZOOM_MIN = 100, ZOOM_MAX = 600, ZOOM_PAS = 100,
    ROTATION = 350,               -- °/s
    TANGAGE_MAX = 85,
    SONDE = 5, MARGE = 2,
    VITESSE_DECALAGE = 8, VITESSE_ZOOM = 10, VITESSE_SORTIE = 6,
}
K.CAM = CAM

local etat = {ang = Angle(), angPret = false, decal = Vector(0, 0, 148), zoom = nil, distApp = nil, origine = nil, image = -1}
K.VueEtat = etat

-- une scène peut prendre la caméra : K.VuePauses[nom] = true, puis nil
K.VuePauses = K.VuePauses or {}

-- Un autre module a-t-il la main sur la vue ? Mêmes cas que la caméra du serveur (cl_ark_camera.lua), qui s'efface
-- devant eux : autre ARK_CAM_CEDE (Byakugan, échecs, forme pilotable, outil de tournage F10...), scène, cinématique,
-- portage, convoi, invocation pilotée, caméra de technique (ArkCameraMode), menus, éditeur 3D.
local function AutreCamera(ply)
    if next(K.VuePauses) then return true end
    local cede = ARK_CAM_CEDE
    if cede then
        for nom, cedee in pairs(cede) do
            if nom ~= "ArkToshi" and cedee(ply) then return true end
        end
    end
    if ArkCam and ArkCam.Mode then return true end
    if ply.IsCarried and ply:IsCarried() then return true end
    if ARK_CONVOI and ARK_CONVOI.CameraTombe and ARK_CONVOI.CameraTombe() then return true end
    if ply:GetNW2Bool("ArkInv_On", false) then return true end
    -- 16/11 : « » = caméra normale (golems de Doton, Karatachi, myriade la rendent ainsi) : sinon la nôtre cédait pour toujours
    local cam = ply:GetNWString("ArkCameraMode", "normal")
    if cam ~= "normal" and cam ~= "" then return true end
    if ply:GetNWBool("Ark_Bakuton_ControllingSpider", false) or ply:GetNWBool("Ark_ShtingRagdollCam", false)
        or ply:GetNWBool("ArkEA_CineActive", false) then return true end
    if IsValid(_G.ARK_CharacterSelectMenu) or IsValid(_G.ARK_AnimatorMenu) or _G.ARK_SurgeonInWorld then return true end
    if ARK_GIZMO3D and ARK_GIZMO3D.IsOpen and ARK_GIZMO3D.IsOpen() then return true end
    local cv = hook.GetTable().CalcView
    return cv ~= nil and cv.ARK_Cine_CalcView ~= nil
end
K.AutreCamera = AutreCamera

-- Style ark_toshi en combat : une lame (mode kenjutsu) ou taijutsu expert (mode combat). Le Kenjutsu Expert à deux
-- lames (mode expert) garde la caméra du serveur.
function K.StyleToshi(ply) return IsValid(ply) and (K.Mode(ply) == "kenjutsu" or K.Mode(ply) == "combat") end

-- Réponse calculée une fois par image (CalcView, CreateMove, souris, dessin du joueur et caméra du serveur la lisent)
local vueImage, vueBase, vueAutre = -1, false, false
local function EtatVue(ply)
    local n = FrameNumber()
    if vueImage ~= n then
        vueImage = n
        vueBase = cvCombat:GetBool() and cvActif:GetBool() and ply:Alive() and not ply:InVehicle() and ply:GetObserverMode() == OBS_MODE_NONE
            and K.StyleToshi(ply)
        vueAutre = vueBase and AutreCamera(ply) or false
    end
    return vueBase, vueAutre
end
function K.VueActive(ply)
    ply = ply or LocalPlayer()
    if not IsValid(ply) or ply ~= LocalPlayer() then return false end
    local base, autre = EtatVue(ply)
    return base and not autre
end

local VUE = {origin = Vector(), angles = Angle(), fov = 90, drawviewer = true}
local TR = {mins = Vector(-CAM.SONDE, -CAM.SONDE, -CAM.SONDE), maxs = Vector(CAM.SONDE, CAM.SONDE, CAM.SONDE), mask = MASK_SOLID}
-- la caméra traverse les personnages : seul le décor l'arrête
local function FiltreCamera(e) return not (e:IsPlayer() or e:IsNPC() or e:IsNextBot()) end

local function Approcher(a, b, v, dt) return a + (b - a) * (1 - math.exp(-v * dt)) end

-- Tremblement de touche (bruit de Perlin) : position X/Y/Z amplitude 3 cm, rotation tangage/lacet/roulis
-- amplitude 3 x 0,2 = 0,6° à 5 x 3 = 15 Hz, durée 0,5 s ; fondus d'entrée et de sortie 0,2 s. Échelle = n de
-- ScreenShake(n).
local SECOUSSE = {pos = 3, posFreq = 1, rot = 3 * 0.2, rotFreq = 5 * 3, duree = 0.5, fondu = 0.2}
local secousses = {}
local function Gradient(n)
    n = (n * 1103515245 + 12345) % 2147483648
    return (n / 1073741824) - 1
end
local function Bruit(x)
    -- bruit de Perlin 1D, sortie environ -1..1
    local i = math.floor(x)
    local f = x - i
    local u = f * f * (3 - 2 * f)
    local a, b = Gradient(i) * f, Gradient(i + 1) * (f - 1)
    return (a + (b - a) * u) * 2
end
function K.Secousse(echelle)
    secousses[#secousses + 1] = {t0 = RealTime(), e = echelle or 1, graine = math.random(0, 10000)}
end
local function AppliquerSecousse(origine, angles)
    local t = RealTime()
    local e = C.ECHELLE
    for i = #secousses, 1, -1 do
        local s = secousses[i]
        local age = t - s.t0
        if age >= SECOUSSE.duree then
            table.remove(secousses, i)
        else
            local w = math.min(1, age / SECOUSSE.fondu, (SECOUSSE.duree - age) / SECOUSSE.fondu) * s.e
            local g = s.graine
            origine.x = origine.x + Bruit(g + age * SECOUSSE.posFreq) * SECOUSSE.pos * e * w
            origine.y = origine.y + Bruit(g + 17 + age * SECOUSSE.posFreq) * SECOUSSE.pos * e * w
            origine.z = origine.z + Bruit(g + 31 + age * SECOUSSE.posFreq) * SECOUSSE.pos * e * w
            angles.p = angles.p + Bruit(g + 47 + age * SECOUSSE.rotFreq) * SECOUSSE.rot * w
            angles.y = angles.y + Bruit(g + 59 + age * SECOUSSE.rotFreq) * SECOUSSE.rot * w
            angles.r = angles.r + Bruit(g + 71 + age * SECOUSSE.rotFreq) * SECOUSSE.rot * w
        end
    end
end

local function Calculer(ply, fov)
    local dt = math.min(FrameTime(), 0.1)
    local e = CAM.ECHELLE
    local cible = K.EnCombat(ply) and CAM.COMBAT or CAM.NORMAL
    local d = etat.decal
    d.x = Approcher(d.x, cible.x, CAM.VITESSE_DECALAGE, dt)
    d.y = Approcher(d.y, cible.y, CAM.VITESSE_DECALAGE, dt)
    d.z = Approcher(d.z, cible.z, CAM.VITESSE_DECALAGE, dt)
    local voulu = math.Clamp(cvDistance:GetFloat(), CAM.ZOOM_MIN, CAM.ZOOM_MAX)
    etat.zoom = etat.zoom and Approcher(etat.zoom, voulu, CAM.VITESSE_ZOOM, dt) or voulu
    -- pas de retard de caméra
    local pieds = ply:GetPos()
    local debout = ply:GetViewOffset().z
    local ratio = debout > 0 and (ply:GetCurrentViewOffset().z / debout) or 1
    local cap = Angle(0, etat.ang.y, 0)
    local centre = pieds + Vector(0, 0, d.z * e * ratio)
    local pivot = centre + cap:Right() * (d.y * e) + cap:Forward() * (d.x * e)
    TR.start, TR.endpos, TR.filter = centre, pivot, FiltreCamera
    local tr = util.TraceHull(TR)
    if tr.Hit then pivot = tr.HitPos end
    local avant = etat.ang:Forward()
    local but = etat.zoom * e
    TR.start, TR.endpos = pivot, pivot - avant * but
    tr = util.TraceHull(TR)
    if tr.Hit then but = tr.StartSolid and 0 or math.max(0, tr.HitPos:Distance(pivot) - CAM.MARGE) end
    if not etat.distApp or but < etat.distApp then etat.distApp = but
    else etat.distApp = Approcher(etat.distApp, but, CAM.VITESSE_SORTIE, dt) end
    local origine = pivot - avant * etat.distApp
    etat.origine = origine
    VUE.origin = origine
    VUE.angles:Set(etat.ang)
    if #secousses > 0 then
        VUE.origin = Vector(origine.x, origine.y, origine.z)
        AppliquerSecousse(VUE.origin, VUE.angles)
    end
    VUE.fov = fov
    return VUE
end

function K.Vue(ply, fov)
    if not K.VueActive(ply) then return end
    local n = FrameNumber()
    if etat.image ~= n then
        etat.image = n
        Calculer(ply, fov)
    end
    VUE.fov = fov
    return VUE
end

-- Passage sans saut entre la caméra du serveur et la nôtre (16/11) : à l'entrée et à la sortie du style (ou du
-- combat), fondu de FONDU_VUE s depuis la vue affichée juste avant. Pas de fondu quand un autre module prend la main
-- (il dessine sa propre vue), ni à la mort. Pendant le fondu de sortie, la caméra du serveur reste effacée.
local FONDU_VUE = 0.3
local fondu = nil                 -- {t0, o, a, sortie}
local etaitActive = false
local VUE_F = {origin = Vector(), angles = Angle(), fov = 90, drawviewer = true}
local function Melanger(o, a, w)
    VUE_F.origin:SetUnpacked(fondu.o.x + (o.x - fondu.o.x) * w, fondu.o.y + (o.y - fondu.o.y) * w, fondu.o.z + (o.z - fondu.o.z) * w)
    VUE_F.angles:SetUnpacked(fondu.a.p + math.AngleDifference(a.p, fondu.a.p) * w, fondu.a.y + math.AngleDifference(a.y, fondu.a.y) * w,
        fondu.a.r + math.AngleDifference(a.r, fondu.a.r) * w)
    return VUE_F
end
local function VueServeur(ply, angles, fov)
    local v = ARK_GetArkCameraTPSView and ARK_GetArkCameraTPSView(ply, angles, fov)
    return v and v.origin or ply:EyePos(), v and v.angles or angles
end
function K.VueEnFondu() return fondu ~= nil end

hook.Add("CalcView", "Ark_Toshi_Vue", function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() then return end
    local actif = K.VueActive(ply)
    if actif ~= etaitActive then
        etaitActive = actif
        local base, autre = EtatVue(ply)
        fondu = nil
        if actif then
            -- angles de départ = la visée actuelle (le Think d'activation peut passer après cette image)
            if not etat.angPret then
                etat.ang:SetUnpacked(angles.p, angles.y, 0)
                etat.angPret, etat.distApp = true, nil
            end
            local o, a = VueServeur(ply, angles, fov)
            fondu = {t0 = RealTime(), o = Vector(o), a = Angle(a)}
        elseif not autre and ply:Alive() and etat.origine then
            fondu = {t0 = RealTime(), o = Vector(VUE.origin), a = Angle(VUE.angles), sortie = true}
        end
    end
    local w = fondu and math.Clamp((RealTime() - fondu.t0) / FONDU_VUE, 0, 1) or 1
    if w >= 1 then fondu = nil end
    if actif then
        local v = K.Vue(ply, fov)
        if not fondu or not v then return v end
        VUE_F.fov = fov
        return Melanger(v.origin, v.angles, w * w * (3 - 2 * w))
    end
    if not fondu or not fondu.sortie or K.AutreCamera(ply) or not ply:Alive() then fondu = nil return end
    local o, a = VueServeur(ply, angles, fov)
    VUE_F.fov = fov
    return Melanger(o, a, w * w * (3 - 2 * w))
end)

-- La caméra du serveur se retire tant que la nôtre (ou son fondu de sortie) a la main (cl_ark_camera.lua, VueCedee)
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
-- (16/11 : inscrite SEULEMENT si ark_toshi_vue_combat = 1 ; sinon aucune entrée d'ark_toshi dans ARK_CAM_CEDE, et ni
-- ShouldDrawLocalPlayer ni PreDrawViewModel d'ark_toshi : la caméra du serveur décide seule)
local function Cede(ply) return ply == LocalPlayer() and (K.VueActive(ply) or fondu ~= nil) end
local function Brancher()
    ARK_CAM_CEDE = ARK_CAM_CEDE or {}
    if cvCombat:GetBool() then
        ARK_CAM_CEDE.ArkToshi = Cede
        hook.Add("ShouldDrawLocalPlayer", "Ark_Toshi_Vue", function(ply) if K.VueActive(ply) or fondu then return true end end)
        hook.Add("PreDrawViewModel", "Ark_Toshi_Vue", function() if K.VueActive() or fondu then return true end end)
        hook.Add("PreDrawPlayerHands", "Ark_Toshi_Vue", function() if K.VueActive() or fondu then return true end end)
    else
        ARK_CAM_CEDE.ArkToshi = nil
        hook.Remove("ShouldDrawLocalPlayer", "Ark_Toshi_Vue")
        hook.Remove("PreDrawViewModel", "Ark_Toshi_Vue")
        hook.Remove("PreDrawPlayerHands", "Ark_Toshi_Vue")
        fondu, etaitActive = nil, false
    end
end
Brancher()
cvars.AddChangeCallback("ark_toshi_vue_combat", Brancher, "Ark_Toshi_Vue")

-- x et y arrivent DÉJÀ multipliés par « sensitivity » (et par le zoom d'une arme) : comme le moteur, on
-- n'applique que m_yaw / m_pitch. 14/11 : avant, sensitivity était appliquée une 2e fois (souris
-- 4,3 fois trop rapide chez un joueur à sensitivity 4,33).
local cvYaw, cvPitch
hook.Add("InputMouseApply", "Ark_Toshi_Vue", function(cmd, x, y)
    local ply = LocalPlayer()
    if not K.VueActive(ply) then return end
    if ply:IsFrozen() then return true end
    cvYaw = cvYaw or GetConVar("m_yaw")
    cvPitch = cvPitch or GetConVar("m_pitch")
    local k = math.Clamp(cvSensi:GetFloat(), 0.05, 10)
    etat.ang.y = math.NormalizeAngle(etat.ang.y - x * cvYaw:GetFloat() * k)
    etat.ang.p = math.Clamp(etat.ang.p + y * cvPitch:GetFloat() * k, -CAM.TANGAGE_MAX, CAM.TANGAGE_MAX)
    etat.ang.r = 0
    return true
end)

-- Visée : le perso regarde le point montré par le centre de l'écran
local TRV = {mask = MASK_SHOT}
local function AnglesVisee(ply)
    local a, o = etat.ang, etat.origine
    if not o then return Angle(a.p, a.y, 0) end
    local dir = a:Forward()
    TRV.start, TRV.endpos, TRV.filter = o, o + dir * 32768, ply
    local tr = util.TraceLine(TRV)
    local vers = tr.HitPos - ply:EyePos()
    if vers:Dot(dir) <= 1 then return Angle(a.p, a.y, 0) end
    local v = vers:Angle()
    v.r = 0
    return v
end

local function Calee(ply)
    if K.EnCombat(ply) then return true end
    local mt = ply:GetMoveType()
    return mt == MOVETYPE_NOCLIP or mt == MOVETYPE_LADDER or mt == MOVETYPE_FLY or ply:WaterLevel() >= 2
end

local ANG_CMD = Angle()
hook.Add("CreateMove", "Ark_Toshi_Vue", function(cmd)
    local ply = LocalPlayer()
    if not K.VueActive(ply) or ply:IsFrozen() then return end
    local avant, cote = cmd:GetForwardMove(), cmd:GetSideMove()
    local rc = math.rad(etat.ang.y)
    local wx = math.cos(rc) * avant + math.sin(rc) * cote
    local wy = math.sin(rc) * avant - math.cos(rc) * cote
    local lacet, tangage
    if Calee(ply) then
        local v = AnglesVisee(ply)
        lacet, tangage = v.y, v.p
    else
        lacet = cmd:GetViewAngles().y
        if wx ~= 0 or wy ~= 0 then
            lacet = math.ApproachAngle(lacet, math.deg(math.atan2(wy, wx)), CAM.ROTATION * FrameTime())
        end
        tangage = 0
    end
    ANG_CMD:SetUnpacked(tangage, lacet, 0)
    cmd:SetViewAngles(ANG_CMD)
    local rp = math.rad(lacet)
    cmd:SetForwardMove(wx * math.cos(rp) + wy * math.sin(rp))
    cmd:SetSideMove(wx * math.sin(rp) - wy * math.cos(rp))
end)

hook.Add("Think", "Ark_Toshi_VueActivation", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if K.VueActive(ply) then
        if not etat.angPret then
            local a = ply:EyeAngles()
            etat.ang:SetUnpacked(a.p, a.y, 0)
            etat.angPret = true
            etat.distApp = nil
        end
    else
        etat.angPret = false
    end
end)

-- Alt + molette : distance
hook.Add("PlayerBindPress", "Ark_Toshi_VueLiaisons", function(ply, bind, presse, code)
    if not presse then return end
    if not K.VueActive(ply) or not input.IsKeyDown(KEY_LALT) then return end
    local sens = (bind == "invprev" and -1) or (bind == "invnext" and 1) or nil
    if not sens then return end
    RunConsoleCommand("ark_toshi_vue_distance", tostring(math.Clamp(cvDistance:GetFloat() + sens * CAM.ZOOM_PAS, CAM.ZOOM_MIN, CAM.ZOOM_MAX)))
    return true
end)

-- ── PRÉDICTION DU COUP DU JOUEUR LOCAL (18/11) ────────────────────────────────────────────────────────────────────
-- Toshi : « il y a un léger décalage ». Le geste d'un coup partait au retour du message d'anims du serveur : clic,
-- commande envoyée, coup décidé au tick suivant du serveur, message renvoyé, geste. Avec 50 ms de ping, 70 à 100 ms
-- après le clic, et le geste démarrait déjà avancé d'autant (son heure de départ est celle du serveur).
-- Le geste part maintenant À L'IMAGE DU CLIC, chez le joueur local seulement (une lame, taijutsu expert), avec le même
-- choix de coup que le serveur (Ark_Toshi.CoupSuivant, chorégraphies partagées) ; le serveur reste seul juge :
--  * son message d'anims (le même qu'avant, aucun de plus) confirme le coup : le geste prédit continue, recalé sur
--    l'heure du serveur seulement si l'écart dépasse C.PREDICTION.recalage ; un autre coup que celui prédit le remplace ;
--  * sans confirmation dans l'aller-retour (+ C.PREDICTION.attente), le coup est tenu pour refusé (garde, étourdi,
--    endurance, jutsu en cours vus du seul serveur) : le geste prédit est coupé, l'enchaînement revient où il était.
-- Les autres joueurs reçoivent le geste du serveur, comme avant. Ni variable réseau ni message de plus.
local PRED = {coup = 1, dernier = -100, prochain = 0, pos = "Ground"}     -- enchaînement vu du joueur local
local attente                                                              -- coup prédit pas encore confirmé
local seqCoups                                                             -- séquence -> {style, pos, rang}

local function DureeCoup(ply, seq)
    local d0 = Ark_Toshi.DureeOrigine and Ark_Toshi.DureeOrigine[seq]
    if d0 then return d0 end
    local id = Ark_Toshi.SeqId and Ark_Toshi.SeqId(ply, seq)
    if id and id >= 0 then return ply:SequenceDuration(id) end
    return (Ark_Toshi.DureeSeqCoups and Ark_Toshi.DureeSeqCoups[seq]) or 1
end

-- geste d'un coup : le premier « anim » de l'attaquant au départ de sa chorégraphie
local function GesteDuCoup(cle)
    local d = Ark_Toshi.Coups and Ark_Toshi.Coups[cle]
    for _, ev in ipairs(d and d.exec or {}) do
        if ev[2] == "anim" and ev.qui ~= "v" and (ev[1] or 0) <= 0 and ev.choix and #ev.choix == 1 then return ev end
    end
end

local function SeqCoups()
    if seqCoups then return seqCoups end
    seqCoups = {}
    for style, stades in pairs(Ark_Toshi.Styles or {}) do
        for stade, poss in pairs(stades) do
            for pos, n in pairs(poss) do
                for i = 1, n do
                    local ev = GesteDuCoup(string.format("%s_%d_%s_%d", style, stade, pos, i))
                    if ev then seqCoups[ev.choix[1]] = {style = style, stade = stade, pos = pos, rang = i, n = n, ev = ev} end
                end
            end
        end
    end
    return seqCoups
end

-- l'enchaînement après un coup de rang « rang » parti à t (comme Ark_Toshi.Attaquer)
local function Avancer(ply, s, pos, rang, n, ev, t, mode, m)
    m = m or 1
    s.dernier, s.pos, s.coup = t, pos, rang + 1
    s.prochain = t + C.DELAI_MIN / m
    local rate = (ev.rate or 1) * m
    local fin = ev.jusqua or DureeCoup(ply, ev.choix[1])
    s.finCoup = t + math.max(0, fin - (ev.debut or 0)) / math.max(rate, 0.01)
    -- pause après le combo complet (Ark_Toshi.PauseApresCombo, serveur) : taijutsu expert ou une lame
    local pause = mode == "combat" and (C.PAUSE_COMBO and C.PAUSE_COMBO.taijutsu) or C.RECHARGE_APRES_FINISHER
    pause = math.Clamp(tonumber(pause) or 0, 0, 3)
    if rang >= n and pause > 0 then s.prochain = math.max(s.prochain, s.finCoup + pause) end
end

-- ce que le client voit des refus du serveur (Ark_Toshi.Attaquer, ActionsServeurBloquees) ; le reste attend la réponse
local function BloqueLocal(ply)
    if Ark_Toshi.Etourdi(ply) or Ark_Toshi.Projete(ply) then return true end
    if not (ply:GetNWBool("SusanooCompletActive", false) or ply:GetNWBool("SusanooParfaitActive", false))
        and (ply:GetNWBool("IsMudrasActive", false) or ply:GetNWBool("IsChargingChakra", false)) then return true end
    return ply:GetNWBool("Ark_KO", false) or ply:GetNWBool("IsStunned", false) or ply:GetNWBool("Nuibari_Stunned", false)
        or ply:GetNWBool("Ark_BlockActions", false) or ply:GetNWBool("ArkEA_Frozen", false)
        or ply:GetNWBool("Ark_Komyoton2_ActionLock", false) or ply:GetNWBool("Hyuga_Hakke64Active", false)
        or ply:GetNWBool("Hyuga_Hakke128Active", false) or ply:GetNW2Bool("ArkInv_On", false)
end

-- Appelée au clic (première prédiction de la commande : weapon_ark_toshi, lames du kenjutsu). Rend le geste prédit.
function Ark_Toshi.PredireCoup(ply)
    local P = C.PREDICTION
    if not P or (tonumber(P.actif) or 0) < 1 then return end
    if not IsValid(ply) or ply ~= LocalPlayer() or not ply:Alive() then return end
    local mode = K.Mode(ply)
    if mode ~= "kenjutsu" and mode ~= "combat" then return end
    if K.Garde(ply) then return end                                -- garde tenue : le clic ouvre la parade
    if Ark_Toshi.JukenExpert(ply) then return end                  -- 24/11 : M1 du Juken parfait (cl_ark_toshi_poings.lua)
    if BloqueLocal(ply) then return end
    local t = CurTime()
    if t < PRED.prochain then return end
    local style = ply:GetNWString("Ark_Toshi_Style", "")
    if style == "" then style = mode == "combat" and "Taijutsu" or C.STYLE_DEFAUT end
    if not C.STYLES_ACTIFS[style] then return end
    if PRED.style ~= style then PRED.style, PRED.coup = style, 1 end
    if Ark_Toshi.Endurance(ply, t) < C.ENDURANCE.cout then return end
    local pos = ply:OnGround() and "Ground" or "Air"
    local m = Ark_Toshi.VitesseCoups(style)                        -- vitesse des coups du style (panel)
    local cle, rang, n = Ark_Toshi.CoupSuivant(PRED, style, C.STADE_DEFAUT, pos, t, m)
    local ev = cle and GesteDuCoup(cle)
    if not ev then return end
    local avant = {coup = PRED.coup, dernier = PRED.dernier, prochain = PRED.prochain, pos = PRED.pos, finCoup = PRED.finCoup}
    local st = Ark_Toshi.DemarrerAnimLocale(ply, ev.choix[1], (ev.rate or 1) * m, ev.debut or 0, ev.boucle or false, t,
        ev.fondu_entree or C.FONDU_ENTREE, ev.fondu_sortie or C.FONDU_SORTIE, ev.jusqua)
    Avancer(ply, PRED, pos, rang, n, ev, t, mode, m)
    local ping = (ply.Ping and ply:Ping() or 0) / 1000
    attente = {st = st, seq = ev.choix[1], t = t, limite = t + 2 * ping + (tonumber(P.attente) or 0.15), avant = avant}
    -- 18/11 (Toshi : « ça saccade quand je frappe en bougeant ») : l'élan du départ du coup part aussi au clic, au même
    -- tick et avec le même calcul que le serveur (Ark_Toshi.VitesseElan). Sans lui, le client prédisait une marche
    -- pendant que le serveur faisait l'élan : la position était corrigée d'un coup à chaque coup. Le message du serveur
    -- (ark_toshi_mv) apporte ensuite le même élan.
    if (tonumber(P.elan) or 0) >= 1 and Ark_Toshi.VitesseElan and Ark_Toshi.Elan then
        local d = Ark_Toshi.Coups and Ark_Toshi.Coups[cle]
        for _, e in ipairs(d and d.exec or {}) do
            if e[2] == "elan" and e.qui ~= "v" and e[1] == 0 then
                local v, duree = Ark_Toshi.VitesseElan(ply, e, true)
                attente.elan = Ark_Toshi.Elan(ply, v, duree, nil, true)
            end
        end
    end
    return st
end

-- Message d'anims du serveur pour le joueur local (sh_ark_toshi_anim.lua) : true = le geste prédit continue
function Ark_Toshi.ConfirmerCoup(ply, seq, t0)
    local c = SeqCoups()[seq]
    local a = attente
    if a and a.seq == seq and ply.Ark_Toshi_Anim == a.st then
        attente = nil
        local ecart = t0 - a.st.t0
        if math.abs(ecart) > (tonumber(C.PREDICTION.recalage) or 0.15) then
            -- recalé sur le serveur. 18/11 : sans saut (C.PREDICTION.rattrapage) : le geste ralentit ou accélère jusqu'à
            -- l'heure du serveur, il ne recule jamais (Ark_Toshi.CycleAnim) ; à 0, saut net comme avant
            local k = math.Clamp(tonumber(C.PREDICTION.rattrapage) or 0, 0, 0.9)
            if k > 0 then a.st.recale = {cible = t0, k = k, t = CurTime()} else a.st.t0 = t0 end
            PRED.dernier, PRED.prochain = PRED.dernier + ecart, PRED.prochain + ecart
            if PRED.finCoup then PRED.finCoup = PRED.finCoup + ecart end
        end
        return true
    end
    -- un coup que le client n'a pas prédit (ou un autre que le prédit) : le serveur a raison, l'enchaînement le suit
    if c then
        attente = nil
        Avancer(ply, PRED, c.pos, c.rang, c.n, c.ev, t0, K.Mode(ply), Ark_Toshi.VitesseCoups(c.style))
        PRED.style = c.style
    end
    return false
end

-- Coup prédit sans confirmation : refusé par le serveur. Geste coupé (s'il est toujours le sien), enchaînement rendu.
local function Refuse()
    local ply = LocalPlayer()
    local a = attente
    attente = nil
    for k, v in pairs(a.avant) do PRED[k] = v end
    if IsValid(ply) and ply.Ark_Toshi_Anim == a.st then Ark_Toshi.StopAnim(ply) end
    if IsValid(ply) and a.elan and ply.Ark_Toshi_Mv == a.elan then ply.Ark_Toshi_Mv = nil end      -- élan prédit retiré
end
hook.Add("Think", "Ark_Toshi_Prediction", function()
    if attente and CurTime() > attente.limite then Refuse() end
end)
-- 22/11 : riposte après une parade fermée au contact : le clic gauche arrête le geste du pareur chez le joueur local, au
-- tick du clic (Ark_Toshi.CouperGestePareur ; une lame et taijutsu expert : le geste prédit du coup le remplace déjà ;
-- Kenjutsu Expert : son M1 prédit passe devant). Le serveur l'arrête quand le coup part. Rien tant que la garde tient.
hook.Add("KeyPress", "Ark_Toshi_Replique", function(ply, touche)
    if touche ~= IN_ATTACK or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if ply.Ark_Toshi_Anim then Ark_Toshi.CouperGestePareur(ply) end
end)
-- état lu par le banc d'essai (et par qui veut le diagnostiquer)
Ark_Toshi.EtatPrediction = function() return PRED, attente end

