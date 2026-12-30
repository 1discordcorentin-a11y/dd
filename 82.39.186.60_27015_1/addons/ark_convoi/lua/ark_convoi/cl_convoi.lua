-- oink.industries
-- lua source: addons/ark_convoi/lua/ark_convoi/cl_convoi.lua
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

-- LE CONVOI OFFICIEL, côté client : ce que voit chaque joueur.
--
--  · le chariot, placé par le client lui-même sur la route lissée à partir de
--    la distance et de la vitesse diffusées (aucune saccade réseau) ; skin
--    blanc sur le tronc commun, Konoha ou Kiri sur une branche ; roues qui
--    tournent à la vitesse du convoi, à l'envers quand il recule ;
--  · le cercle d'escorte au sol, aux couleurs de qui le mène ;
--  · le grincement au démarrage, le roulement tant qu'il avance, en 3D ;
--  · en haut de l'écran : la route Konoha <- embranchement -> Kiri, où en est
--    le convoi, qui le mène, le temps qui reste, les meilleurs escorteurs ;
--  · les grandes annonces (départ, embranchement, contrôles, fin) et le bilan
--    personnel à la fin.
--
-- Le dessin ne fait que lire : textes et couleurs se préparent quand l'état
-- change, jamais à chaque image.

local C = ARK_CONVOI
local RNDX = include("rndx.lua")
local MOUV = C.MOUV

local TTL = 5                    -- sans nouvelles depuis 5 s : plus de convoi à l'écran
local VITESSE_REF = 60           -- vitesse à laquelle l'animation « roll » tourne à 1x
local LOIN2 = 12000 * 12000      -- au-delà, le chariot n'est pas dessiné
local SONS_LOIN2 = 3000 * 3000

local E = {
    actif = false, id = -1, routeId = -2, route = nil, nom = "", rayon = 400, essai = false,
    partie = "tronc", d = 0, v = 0, vc = 0, accel = 50, corr = 0, corrT = 0, t = 0, fin = 0, mouv = 0, pousseur = nil,
    nK = 0, nKi = 0, recu = 0,
    dist2 = math.huge,          -- distance au carre du joueur au chariot, tant qu'il est posé (C.EnBataille)
    top = { Konoha = {}, Kiri = {} }, cps = {},
}
C.Client = E

local COL = {
    Konoha = Color(231, 76, 60), Kiri = Color(52, 152, 219), neutre = Color(232, 168, 72),
    texte = Color(232, 238, 246), doux = Color(168, 182, 194), verre = Color(17, 25, 30, 210),
    ligne = Color(232, 238, 246, 30), piste = Color(255, 255, 255, 28), conteste = Color(255, 70, 70),
    blanc = Color(235, 235, 235),
}
local COL_ANNEAU = Color(255, 255, 255, 120)

surface.CreateFont("ArkConvoi.Titre3D", { font = "Chinese Rocks Rg", size = 80, weight = 500, extended = true, antialias = true })
surface.CreateFont("ArkConvoi.Sous3D", { font = "Poppins SemiBold", size = 44, weight = 500, extended = true, antialias = true })

local function Actif()
    return E.actif and E.route ~= nil and E.routeId == E.id and RealTime() - E.recu < TTL
end
C.ClientActif = Actif

-- ── Réception ───────────────────────────────────────────────────────────────
local function PreparerRoute(t)
    if not istable(t) or not istable(t.parties) then return end
    local route = C.Compiler(t.parties)
    if not route then return end
    E.route, E.routeId, E.nom = route, tonumber(t.id) or -2, tostring(t.nom or "")
    E.rayon, E.essai, E.accel = tonumber(t.rayon) or 400, t.essai == true, tonumber(t.accel) or 50
    -- les points de contrôle de chaque branche, en fraction de sa longueur
    E.cps = {}
    for _, cle in ipairs(C.PARTIES) do
        local part, l = route[cle], {}
        for i, d in ipairs(part.cps) do l[i] = part.L > 0 and d / part.L or 0 end
        E.cps[cle] = l
    end
end

if ARK_BIGNET and ARK_BIGNET.Receive then
    ARK_BIGNET.Receive(C.NET_ROUTE, PreparerRoute)
end

local TXT = {}           -- textes du HUD, refaits quand l'état change
local function PreparerTextes()
    local p = E.pousseur
    local etat, col
    if E.mouv == MOUV.AVANCE then
        etat, col = ("%s escorte le convoi (%d)"):format(p, p == "Konoha" and E.nK or E.nKi), COL[p]
    elseif E.mouv == MOUV.RECUL then
        etat, col = ("%s repousse le convoi (%d)"):format(p, p == "Konoha" and E.nK or E.nKi), COL[p]
    elseif E.mouv == MOUV.CONTESTE then
        etat, col = "Convoi contesté : les deux villages sont au contact", COL.conteste
    elseif E.mouv == MOUV.RECUL_VIDE then
        etat, col = "Sans escorte, le convoi recule", COL.doux
    else
        etat, col = "À l'arrêt : approchez pour l'escorter", COL.doux
    end
    TXT.etat, TXT.colEtat = etat, col
    TXT.autour = ("Konoha %d  ·  Kiri %d  autour du convoi"):format(E.nK, E.nKi)
    TXT.partie = E.partie == "tronc" and "Vers l'embranchement" or ("Route de " .. C.PARTIE_VILLAGE[E.partie])
    TXT.titre = E.essai and "CONVOI · ESSAI" or "CONVOI OFFICIEL"
    TXT.version = (TXT.version or 0) + 1
end

-- ── Où est le chariot ───────────────────────────────────────────────────────
-- La même cinématique que le serveur (inertie comprise), depuis la dernière
-- nouvelle. `brut` : sans la correction en fondu.
local function Distance(brut)
    local part = E.route[E.partie]
    local d, v = C.Cinematique(E.d, E.v, E.vc, CurTime() - E.t, E.accel)
    if not brut and E.corr ~= 0 then
        local k = math.exp(-(RealTime() - E.corrT) * 4)
        if k < 0.01 then E.corr = 0 else d = d + E.corr * k end
    end
    if d < 0 then d = 0 elseif d > part.L then d = part.L end
    return d, part, v
end

net.Receive(C.NET_ETAT, function()
    if not net.ReadBool() then
        E.actif = false
        return
    end
    local id = net.ReadUInt(16)
    local partie = C.PARTIES[net.ReadUInt(2)] or "tronc"
    -- où on croyait le chariot juste avant la nouvelle : l'écart se résorbera
    -- en fondu au lieu d'un saut
    local avant = (E.actif and E.route and E.routeId == id and E.partie == partie) and Distance() or nil
    E.id, E.partie = id, partie
    E.d = net.ReadFloat()
    E.v = net.ReadFloat()
    E.vc = net.ReadFloat()
    E.t = net.ReadFloat()
    E.fin = net.ReadFloat()
    E.mouv = net.ReadUInt(3)
    E.pousseur = C.VILLAGES[net.ReadUInt(2)]
    E.nK = net.ReadUInt(5)
    E.nKi = net.ReadUInt(5)
    E.actif, E.recu = true, RealTime()
    E.corr = 0
    if avant and E.route then
        local ecart = avant - Distance(true)
        if math.abs(ecart) < 300 then E.corr, E.corrT = ecart, RealTime() end
    end
    PreparerTextes()
end)

net.Receive(C.NET_TOP, function()
    for _, v in ipairs(C.VILLAGES) do
        local l = {}
        for i = 1, net.ReadUInt(2) do l[i] = { n = net.ReadString(), p = net.ReadUInt(16) } end
        E.top[v] = l
        local parts = {}
        for i, e in ipairs(l) do parts[i] = e.n .. " " .. e.p end
        TXT["top" .. v] = #parts > 0 and table.concat(parts, "  ·  ") or "—"
    end
end)

-- ── À terre pendant le convoi ───────────────────────────────────────────────
-- Le serveur dit jusqu'à quand on reste au sol (sv_convoi_tombe.lua). Pendant
-- ce temps, pas d'écran de mort : une caméra grisée tourne lentement autour du
-- chariot et montre la bataille, avec le temps qui reste.
local tombeFin = 0
net.Receive(C.NET_TOMBE, function() tombeFin = net.ReadFloat() end)

local chariotPret = false   -- le chariot est posé (on sait où regarder)

--- La caméra à terre est-elle active ? (lue aussi par la caméra principale et
--- les écrans de KO du cœur, qui lui cèdent la place)
function C.CameraTombe()
    if tombeFin <= 0 or not chariotPret then return false end
    local lp = LocalPlayer()
    if not (IsValid(lp) and lp:Alive()) then return false end
    -- filet : sans nouvelle du serveur, la caméra ne survit pas à sa fin
    if CurTime() > tombeFin + 3 then return false end
    return Actif()
end

-- ── Le joueur est dans la bataille du convoi ────────────────────────────────
-- 19/12 : le HUD s'allège pendant la bataille (portraits d'escouade retirés, portrait du bas figé : ArkHUD.Allege).
-- Le convoi est diffusé à tout le serveur : « actif » ne veut pas dire « ici ». On y est quand le chariot est posé
-- et à moins de 3 000 unités (la portée des sons du convoi), ou quand on est à terre et qu'on regarde la bataille.
-- Sortie à 3 400 : un joueur au bord du cercle ne fait pas clignoter le HUD.
local BATAILLE2, BATAILLE_SORTIE2 = 3000 * 3000, 3400 * 3400
local enBataille = false

--- Vrai tant que le joueur local est dans la bataille du convoi. Peu coûteux : à appeler une fois par image.
function C.EnBataille()
    if not Actif() then enBataille = false return false end
    if C.CameraTombe() then enBataille = true return true end
    enBataille = E.dist2 < (enBataille and BATAILLE_SORTIE2 or BATAILLE2)
    return enBataille
end

-- ── Le chariot et ses sons ──────────────────────────────────────────────────
local chariot, modeleYaw, solZ, seqRoll, seqIdle, dureeSeq = nil, 0, 0, -1, -1, 1
local POS, ANG = Vector(0, 0, 0), Angle(0, 0, 0)
local yaw, pitch, cycle, seqCourante = nil, 0, 0, -2
local zLisse, distPrec = nil, 0
local SOL_LOIN2 = 6000 * 6000    -- au-delà, on ne cale plus les essieux au sol (on ne le verrait pas)
local roulait, boucle, boucleDemandee, volume = false, nil, false, 0
local SONS = {}

local function Son(cle)
    local s = SONS[cle]
    if s then return s end
    local l = C.SONS[cle]
    s = file.Exists("sound/" .. l[1], "GAME") and l[1] or l[2]
    SONS[cle] = s
    return s
end

local function CouperBoucle()
    if boucle then boucle:Stop() end
    boucle, volume = nil, 0
end

local function Retirer()
    chariotPret = false
    E.dist2 = math.huge
    if IsValid(chariot) then chariot:Remove() end
    chariot, yaw, seqCourante, zLisse = nil, nil, -2, nil
    roulait = false
    CouperBoucle()
end

local function Creer()
    local mdl, y = C.MODELE, C.MODELE_YAW
    -- le fichier fait foi : util.IsValidModel répond « non » côté client tant
    -- que le modèle n'a jamais été chargé, et on tombait sur la charrette
    if not (file.Exists(mdl, "GAME") or util.IsValidModel(mdl)) then
        mdl, y = C.MODELE_SECOURS, C.MODELE_SECOURS_YAW
    else
        util.PrecacheModel(mdl)
    end
    chariot = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(chariot) then chariot = nil return end
    modeleYaw = y
    local mins = chariot:GetModelBounds()
    solZ = mins and -mins.z or 0
    seqRoll, seqIdle = chariot:LookupSequence("roll"), chariot:LookupSequence("idle")
    seqCourante = -2
end

local function DemarrerBoucle()
    if boucle or boucleDemandee then return end
    boucleDemandee = true
    sound.PlayFile("sound/" .. Son("roulement"), "3d noplay noblock", function(ch)
        boucleDemandee = false
        if not IsValid(ch) then return end
        if not (Actif() and roulait) then ch:Stop() return end
        boucle = ch
        ch:EnableLooping(true)
        ch:Set3DFadeDistance(250, 2200)
        ch:SetPos(POS)
        ch:SetVolume(0)
        ch:Play()
    end)
end

local function Sons(roule, proche, dt, v)
    if roule and not roulait and proche then
        sound.Play(Son("demarrage"), POS, 75, 100, 0.9)
    elseif roulait and not roule and proche then
        sound.Play(Son("arret"), POS, 72, 100, 0.8)
    end
    roulait = roule
    if roule and proche then DemarrerBoucle() end
    if boucle then
        local cible = (roule and proche) and 0.85 or 0
        volume = math.Approach(volume, cible, dt * 2)
        boucle:SetPos(POS)
        boucle:SetVolume(volume)
        boucle:SetPlaybackRate(0.85 + 0.3 * math.min(1, math.abs(v) / VITESSE_REF))
        if volume <= 0 and cible <= 0 then CouperBoucle() end
    end
end

hook.Add("Think", "ARK_Convoi_Client", function()
    if not E.actif and not chariot then return end
    if not Actif() then
        if chariot then Retirer() end
        return
    end
    if not IsValid(chariot) then
        Creer()
        if not chariot then return end
    end

    local d, part, v = Distance()
    -- orienté entre un essieu derrière et un essieu devant, chacun calé sur le
    -- vrai sol : il prend les virages en arrondi et épouse les pentes
    local x, y, z, cap, pente = C.Pose(part, d, distPrec < SOL_LOIN2 or C.CameraTombe())
    local dt = FrameTime()
    if cap then
        local cible = cap + modeleYaw
        if not yaw then yaw = cible end
        yaw = yaw + math.AngleDifference(cible, yaw) * math.min(1, dt * 6)
        pitch = pitch + (-pente - pitch) * math.min(1, dt * 6)
    end
    -- une petite pierre sous une roue ne le fait pas sautiller
    if not zLisse or math.abs(z - zLisse) > 200 then zLisse = z else zLisse = zLisse + (z - zLisse) * math.min(1, dt * 10) end
    POS.x, POS.y, POS.z = x, y, zLisse + solZ
    chariot:SetPos(POS)
    chariotPret = true
    -- le modèle regarde +Y : la pente de la route se lit sur son roulis
    if modeleYaw ~= 0 then ANG.p, ANG.y, ANG.r = 0, yaw or 0, -pitch else ANG.p, ANG.y, ANG.r = pitch, yaw or 0, 0 end
    chariot:SetAngles(ANG)

    local skin = C.SKIN[E.partie] or 0
    if chariot:GetSkin() ~= skin then chariot:SetSkin(skin) end

    local lp = LocalPlayer()
    local loin2 = IsValid(lp) and lp:GetPos():DistToSqr(POS) or 0
    distPrec = loin2
    E.dist2 = loin2
    local cache = loin2 > LOIN2 and not C.CameraTombe()
    if chariot:GetNoDraw() ~= cache then chariot:SetNoDraw(cache) end

    -- les roues tournent à la vitesse du convoi, à l'envers quand il recule
    local roule = math.abs(v) > 2 and d > 0 and d < part.L
    if seqRoll >= 0 and not cache then
        local seq = roule and seqRoll or (seqIdle >= 0 and seqIdle or seqRoll)
        if seq ~= seqCourante then
            seqCourante = seq
            chariot:SetSequence(seq)
            dureeSeq = math.max(0.1, chariot:SequenceDuration(seq))
        end
        local vitesse = roule and math.Clamp(v / VITESSE_REF, -3, 3) or 1
        cycle = (cycle + dt * vitesse / dureeSeq) % 1
        chariot:SetCycle(cycle)
        chariot:InvalidateBoneCache()
    end

    Sons(roule, loin2 < SONS_LOIN2, dt, v)
end)

-- ── Le cercle d'escorte et l'étiquette ──────────────────────────────────────
local SEG = 40
local CERCLE = {}
for k = 0, SEG do CERCLE[k] = Vector(0, 0, 0) end
local LASER = Material("trails/laser")
local ANG_ETIQ = Angle(0, 0, 90)
local ETIQ_POS = Vector(0, 0, 0)
local capEtiq, capPour = 0, 0

hook.Add("PostDrawTranslucentRenderables", "ARK_Convoi_Client", function(bDepth, _, b3DSky)
    if bDepth or b3DSky or not chariot or not Actif() then return end
    local oeil = EyePos()
    local loin2 = oeil:DistToSqr(POS)

    if loin2 < 3500 * 3500 then
        local col = (E.mouv == MOUV.CONTESTE and COL.conteste) or COL[E.pousseur or ""] or COL_ANNEAU
        local r = E.rayon
        for k = 0, SEG do
            local a = k / SEG * math.pi * 2
            local v = CERCLE[k]
            v.x, v.y, v.z = POS.x + math.cos(a) * r, POS.y + math.sin(a) * r, POS.z - solZ + 6
        end
        render.SetMaterial(LASER)
        for k = 0, SEG - 1 do render.DrawBeam(CERCLE[k], CERCLE[k + 1], 10, 0, 1, col) end
    end

    if loin2 < 9000 * 9000 then
        ETIQ_POS.x, ETIQ_POS.y, ETIQ_POS.z = POS.x, POS.y, POS.z + 190
        -- l'angle de vue se relit dix fois par seconde (EyeAngles alloue)
        local t = RealTime()
        if t >= capPour then capPour, capEtiq = t + 0.1, EyeAngles().y - 90 end
        ANG_ETIQ.y = capEtiq
        cam.IgnoreZ(true)
        -- 19/12 : en bataille l'étiquette rétrécit en s'approchant (inchangée à 2 500 u et plus, 2,5 fois plus petite
        -- à 1 000 u et moins) : à côté du chariot elle couvrait le milieu de l'écran.
        local echelle = 0.2
        if C.EnBataille() then echelle = 0.2 * math.Clamp(math.sqrt(loin2) / 2500, 0.4, 1) end
        cam.Start3D2D(ETIQ_POS, ANG_ETIQ, echelle)
            draw.SimpleTextOutlined("CONVOI", "ArkConvoi.Titre3D", 0, 0, COL[E.pousseur or ""] or COL.neutre,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, color_black)
            draw.SimpleTextOutlined(TXT.etat or "", "ArkConvoi.Sous3D", 0, 6, TXT.colEtat or COL.texte,
                TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, color_black)
        cam.End3D2D()
        cam.IgnoreZ(false)
    end
end)

-- ── Le HUD : la route en haut de l'écran ────────────────────────────────────
local function S(v) return math.max(1, math.floor(v * (ScrH() / 1080))) end
local resteSrc, resteTxt, distSrc, distTxt, distVersion = -1, "", -1, "", -1
local BILAN                -- la carte de fin, affichée un moment à la place du HUD

local POLY = { {}, {}, {}, {} }
local function LosangeFixe(cx, cy, r, col)
    POLY[1].x, POLY[1].y = cx, cy - r
    POLY[2].x, POLY[2].y = cx + r, cy
    POLY[3].x, POLY[3].y = cx, cy + r
    POLY[4].x, POLY[4].y = cx - r, cy
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(POLY)
end

local function DessinerBilan(x, y, w)
    local b = BILAN
    local h = b.butin3 and S(230) or (b.butin1 and S(204) or S(150))
    RNDX.DrawBlur(x, y, w, h, nil, S(16), S(16), S(16), S(16))
    RNDX.Draw(S(16), x, y, w, h, COL.verre)
    RNDX.DrawOutlined(S(16), x, y, w, h, b.col, 2)
    draw.SimpleText(b.titre, "ArkUI_H1", x + w / 2, y + S(14), b.col, TEXT_ALIGN_CENTER)
    draw.SimpleText(b.sous, "ArkUI_Small", x + w / 2, y + S(54), COL.doux, TEXT_ALIGN_CENTER)
    draw.SimpleText(b.moi, "ArkUI_BodyB", x + w / 2, y + S(84), COL.texte, TEXT_ALIGN_CENTER)
    draw.SimpleText(b.top, "ArkUI_Tiny", x + w / 2, y + S(118), COL.doux, TEXT_ALIGN_CENTER)
    if b.butin1 then
        draw.SimpleText(b.butin1, "ArkUI_Small", x + w / 2, y + S(146), COL.neutre, TEXT_ALIGN_CENTER)
        draw.SimpleText(b.butin2 or "", "ArkUI_Tiny", x + w / 2, y + S(174), COL.texte, TEXT_ALIGN_CENTER)
        if b.butin3 then draw.SimpleText(b.butin3, "ArkUI_Tiny", x + w / 2, y + S(200), COL.doux, TEXT_ALIGN_CENTER) end
    end
end

hook.Add("HUDPaint", "ARK_Convoi_Client", function()
    local w = S(720)
    local x, y = ScrW() / 2 - w / 2, S(18)
    if BILAN then
        if RealTime() > BILAN.jusque then BILAN = nil else DessinerBilan(x, y, w) return end
    end
    if not Actif() then return end

    local h = S(156)
    RNDX.DrawBlur(x, y, w, h, nil, S(16), S(16), S(16), S(16))
    RNDX.Draw(S(16), x, y, w, h, COL.verre)
    RNDX.DrawOutlined(S(16), x, y, w, h, COL.ligne, 1)

    -- titre et temps restant
    local reste = math.max(0, math.floor(E.fin - CurTime()))
    if reste ~= resteSrc then
        resteSrc = reste
        resteTxt = ("%02d:%02d"):format(math.floor(reste / 60), reste % 60)
    end
    draw.SimpleText(TXT.titre or "", "ArkUI_Tiny", x + S(20), y + S(12), COL.doux)
    draw.SimpleText(resteTxt, "ArkUI_BodyB", x + w - S(20), y + S(8), reste < 120 and COL.conteste or COL.texte, TEXT_ALIGN_RIGHT)

    -- la piste : Konoha <- embranchement -> Kiri
    local d, part = Distance()
    local frac = part.L > 0 and d / part.L or 0
    local px0, px1, py = x + S(110), x + w - S(110), y + S(52)
    local cx, demi = (px0 + px1) / 2, (px1 - px0) / 2
    draw.SimpleText("KONOHA", "ArkUI_Small", px0 - S(14), py, COL.Konoha, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    draw.SimpleText("KIRI", "ArkUI_Small", px1 + S(14), py, COL.Kiri, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    RNDX.Draw(S(4), px0, py - S(4), px1 - px0, S(8), COL.piste)
    -- les points de contrôle des deux branches
    surface.SetDrawColor(COL.neutre)
    for _, f in ipairs(E.cps.konoha or {}) do surface.DrawRect(cx - f * demi - 1, py - S(9), 2, S(18)) end
    for _, f in ipairs(E.cps.kiri or {}) do surface.DrawRect(cx + f * demi - 1, py - S(9), 2, S(18)) end
    local mx
    if E.partie == "konoha" then
        mx = cx - frac * demi
        RNDX.Draw(S(4), mx, py - S(4), cx - mx, S(8), COL.Konoha)
    elseif E.partie == "kiri" then
        mx = cx + frac * demi
        RNDX.Draw(S(4), cx, py - S(4), mx - cx, S(8), COL.Kiri)
    else
        mx = cx
    end
    LosangeFixe(cx, py, S(10), COL.neutre)
    -- sur le tronc : la jauge jusqu'à l'embranchement
    if E.partie == "tronc" then
        local gw = S(160)
        RNDX.Draw(S(3), cx - gw / 2, py + S(18), gw, S(6), COL.piste)
        RNDX.Draw(S(3), cx - gw / 2, py + S(18), gw * frac, S(6), COL.neutre)
    end
    LosangeFixe(mx, py, S(13), COL[E.pousseur or ""] or COL.blanc)

    -- qui le mène, qui est autour, où il est
    draw.SimpleText(TXT.etat or "", "ArkUI_BodyB", x + w / 2, y + S(82), TXT.colEtat or COL.texte, TEXT_ALIGN_CENTER)
    local lp = LocalPlayer()
    local m = (IsValid(lp) and chariot) and C.Metres(math.sqrt(lp:GetPos():DistToSqr(POS))) or -1
    if m ~= distSrc or TXT.version ~= distVersion then
        distSrc, distVersion = m, TXT.version
        distTxt = (TXT.partie or "") .. "  ·  " .. (TXT.autour or "") .. (m >= 0 and ("  ·  convoi à " .. m .. " m") or "")
    end
    draw.SimpleText(distTxt, "ArkUI_Tiny", x + w / 2, y + S(110), COL.doux, TEXT_ALIGN_CENTER)
    draw.SimpleText(TXT.topKonoha or "", "ArkUI_Tiny", x + S(20), y + S(132), COL.Konoha)
    draw.SimpleText(TXT.topKiri or "", "ArkUI_Tiny", x + w - S(20), y + S(132), COL.Kiri, TEXT_ALIGN_RIGHT)
end)

-- ── Les grandes annonces ────────────────────────────────────────────────────
local ANNONCES = {}
local DUREE_ANNONCE = 5

net.Receive(C.NET_EVT, function()
    local titre, sous = net.ReadString(), net.ReadString()
    local v = C.VILLAGES[net.ReadUInt(2)]
    ANNONCES[#ANNONCES + 1] = { titre = titre, sous = sous, col = COL[v or ""] or COL.neutre, debut = nil }
    if #ANNONCES > 4 then table.remove(ANNONCES, 1) end
end)

local COL_ANN, COL_ANN_SOUS, COL_OMBRE = Color(255, 255, 255), Color(232, 238, 246), Color(0, 0, 0)
hook.Add("HUDPaint", "ARK_Convoi_Annonces", function()
    local a = ANNONCES[1]
    if not a then return end
    if _G.ARK_ECRAN_VIDE then table.remove(ANNONCES, 1) return end   -- écran vide (F6) : jetées, pas rejouées à la sortie
    local now = RealTime()
    if not a.debut then
        a.debut = now
        surface.PlaySound("buttons/bell1.wav")
    end
    local t = now - a.debut
    if t > DUREE_ANNONCE then table.remove(ANNONCES, 1) return end
    local alpha = math.min(1, t * 4, (DUREE_ANNONCE - t) * 2) * 255
    COL_ANN.r, COL_ANN.g, COL_ANN.b, COL_ANN.a = a.col.r, a.col.g, a.col.b, alpha
    COL_ANN_SOUS.a = alpha
    COL_OMBRE.a = alpha * 0.8
    local y = ScrH() * 0.24
    draw.SimpleTextOutlined(a.titre, "ArkUI_Display", ScrW() / 2, y, COL_ANN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, COL_OMBRE)
    draw.SimpleTextOutlined(a.sous, "ArkUI_Body", ScrW() / 2, y + S(44), COL_ANN_SOUS, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, COL_OMBRE)
end)

-- ── Le bilan de fin ─────────────────────────────────────────────────────────
local function Ryos(n)
    local s = tostring(math.floor(n or 0))
    return (s:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""))
end

if ARK_BIGNET and ARK_BIGNET.Receive then
    ARK_BIGNET.Receive(C.NET_FIN, function(t)
        if not istable(t) then return end
        E.actif = false
        local lp = LocalPlayer()
        local moi = IsValid(lp) and lp:EntIndex() or -1
        local ligne
        for _, l in ipairs(t.lignes or {}) do
            if l.e == moi then ligne = l break end
        end
        local v = t.vainqueur ~= "" and t.vainqueur or nil
        local issue = tonumber(t.issue)
        local titre = (issue == C.ISSUE.VICTOIRE and ("VICTOIRE DE " .. string.upper(v or "")))
            or (issue == C.ISSUE.AUX_POINTS and ("VICTOIRE AUX POINTS : " .. string.upper(v or "")))
            or (issue == C.ISSUE.NUL and "MATCH NUL") or "CONVOI ANNULÉ"
        local sous = v and t.village and t.village > 0 and (Ryos(t.village) .. " ryos livrés au coffre du Kage de " .. v)
            or "Fin du convoi"
        local txtMoi
        if not ligne then
            txtMoi = "Vous n'avez pas pris part au convoi."
        elseif (ligne.r or 0) > 0 then
            txtMoi = ("Vos points : %d  ·  +%s ryos%s"):format(ligne.p, Ryos(ligne.r),
                t.essai and " (essai : rien n'est versé)" or (ligne.ok and "" or " (perdus : personnage changé ou absent)"))
        else
            txtMoi = ("Vos points : %d  ·  il en fallait %d pour une récompense"):format(ligne.p or 0, t.min or 0)
        end
        local top = {}
        for i = 1, math.min(3, #(t.lignes or {})) do
            local l = t.lignes[i]
            top[i] = ("%d. %s (%s) %d"):format(i, l.n, l.v or "?", l.p)
        end
        -- le butin : qui l'a reçu, et ce qu'il contient
        local b = istable(t.butin) and t.butin or nil
        local butin1, butin2, butin3
        if b then
            local noms, nT4 = {}, 0
            for i, o in ipairs(b.objets or {}) do
                noms[i] = tostring(o.n)
                if tonumber(o.t) == 4 then nT4 = nT4 + 1 end
            end
            local res = {}
            for i, r in ipairs(b.ressources or {}) do res[i] = tostring(r.n) .. " x" .. tostring(r.q) end
            butin1 = ("Butin du convoi → %s : %s ryos, %d équipement%s, %d ressource%s%s"):format(tostring(b.nom), Ryos(b.ryos),
                #noms, #noms > 1 and "s" or "", #res, #res > 1 and "s" or "", nT4 > 0 and ("  ·  dont " .. nT4 .. " T4 !") or "")
            butin2 = table.concat(noms, "  ·  ")
            butin3 = #res > 0 and table.concat(res, "  ·  ") or nil
            if b.e == moi then
                txtMoi = "Vous recevez le butin du convoi : à vous de le partager !"
                    .. ((tonumber(b.sol) or 0) > 0 and ("  (sac plein : " .. b.sol .. " à vos pieds)") or "")
                    .. (b.essai and "  (essai : rien n'est donné)" or "")
            end
        end
        BILAN = { titre = titre, sous = sous, moi = txtMoi, top = table.concat(top, "    "),
            butin1 = butin1, butin2 = butin2, butin3 = butin3,
            col = COL[v or ""] or COL.neutre, jusque = RealTime() + ((ligne or b) and 25 or 10) }
    end)
end

-- ── La caméra à terre ───────────────────────────────────────────────────────
-- Tout est réutilisé d'une image à l'autre : rien n'est alloué.
local VUE = { origin = Vector(0, 0, 0), angles = Angle(0, 0, 0), fov = 75, drawviewer = true }
local TR_CAM = { start = Vector(0, 0, 0), endpos = Vector(0, 0, 0), mask = MASK_SOLID_BRUSHONLY, output = {} }
local CAM_RAYON, CAM_HAUT, CAM_VISE = 320, 170, 60

hook.Add("CalcView", "ARK_Convoi_Tombe", function(ply, origin, angles, fov)
    if ply ~= LocalPlayer() or not C.CameraTombe() then return end
    local a = math.rad(RealTime() * 9)
    local cx, cy, cz = POS.x, POS.y, POS.z + CAM_VISE
    TR_CAM.start.x, TR_CAM.start.y, TR_CAM.start.z = cx, cy, cz
    TR_CAM.endpos.x, TR_CAM.endpos.y, TR_CAM.endpos.z = cx + math.cos(a) * CAM_RAYON, cy + math.sin(a) * CAM_RAYON, cz + CAM_HAUT
    util.TraceLine(TR_CAM)
    local r = TR_CAM.output
    -- un mur entre le chariot et la caméra : on la rapproche
    local f = (r.Hit and r.Fraction) and math.max(0.15, r.Fraction - 0.05) or 1
    local ox = cx + (TR_CAM.endpos.x - cx) * f
    local oy = cy + (TR_CAM.endpos.y - cy) * f
    local oz = cz + (TR_CAM.endpos.z - cz) * f
    VUE.origin.x, VUE.origin.y, VUE.origin.z = ox, oy, oz
    local dx, dy, dz = cx - ox, cy - oy, cz - oz
    VUE.angles.p = -math.deg(math.atan2(dz, math.sqrt(dx * dx + dy * dy)))
    VUE.angles.y = math.deg(math.atan2(dy, dx))
    VUE.angles.r = 0
    -- vue de jeu : suit le champ de vision choisi par le joueur, comme la camera normale (sans saut a l'entree)
    VUE.fov = (ARK_CamFov and ARK_CamFov(fov) or fov)
    return VUE
end)

-- Grisé, un peu assombri, comme on regarde la partie sans y être.
local GRIS = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = -0.04, ["$pp_colour_contrast"] = 0.92, ["$pp_colour_colour"] = 0.06,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
hook.Add("RenderScreenspaceEffects", "ARK_Convoi_Tombe", function()
    if C.CameraTombe() then DrawColorModify(GRIS) end
end)

local tombeSrc, tombeTxt = -1, ""
local COL_TOMBE = Color(235, 235, 235)
hook.Add("HUDPaint", "ARK_Convoi_TombeTexte", function()
    if not C.CameraTombe() then return end
    local reste = math.max(0, math.ceil(tombeFin - CurTime()))
    if reste ~= tombeSrc then
        tombeSrc = reste
        tombeTxt = reste > 0 and ("Vous vous relevez dans " .. reste .. " s") or "Vous vous relevez…"
    end
    local w, h = ScrW(), ScrH()
    draw.SimpleTextOutlined("À TERRE", "ArkUI_Display", w / 2, h * 0.72, COL.conteste, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
    draw.SimpleTextOutlined(tombeTxt, "ArkUI_H2", w / 2, h * 0.72 + S(46), COL_TOMBE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    draw.SimpleTextOutlined("Là où vous êtes tombé, PV et chakra pleins, techniques rechargées.", "ArkUI_Small",
        w / 2, h * 0.72 + S(80), COL.doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end)

