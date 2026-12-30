-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_transformation_enma.lua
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

-- TRANSFORMATION : ROI SINGE ENMA (rework « colosse », 01/11/2026).
--
-- Le lanceur devient Enma, colossal (echelle ENMA_SCALE). L'EVEIL est une petite
-- cinematique (EVEIL s) : le singe grandit dans une colonne de fumee, retombe au sol
-- (impact), puis se frappe la poitrine et rugit vers le ciel. Le rugissement part en
-- murs d'air qui traversent la jungle (refraction, poussiere, feuilles) et s'entend loin dans la
-- jungle (copies en echo, joueurs a moins de PORTEE_CRI). En marche, chaque pas fait
-- trembler le sol.
--
-- Memes couches de stats, memes coups, E pour sortir, les autres techniques sont
-- bloquees. Pendant l'eveil, le joueur est cloue au sol. La forme a sa PROPRE reserve
-- de PV (config « health », montage de Kurama) : le joueur la retrouve intacte a la
-- sortie, et si la reserve tombe a zero c'est le colosse qui tombe, pas son hote. Sa
-- vie est diffusee a tout le serveur : barre de boss en haut de l'ecran (event).
--
-- RENDU : le singe est un ClientsideModel dessine par le moteur avec ses propres
-- bornes (plus par PrePlayerDraw) : un joueur dont les pieds sortent de l'ecran ne
-- fait plus disparaitre la tete du colosse. PrePlayerDraw ne fait que cacher le joueur.

if SERVER then
    AddCSLuaFile()
end

local JUTSU_ID = "sub_transformation_enma"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

local ENMA_MODEL = "models/slayn/arkaia/arkaia_enma/arkaia_enma.mdl"
-- DEUX TAILLES (03/11/2026, Slayn). Le COLOSSE (echelle 13, ~1 000 u, vie diffusee a TOUT le serveur en
-- barre de boss, cri entendu a 12 000 u) est une forme d'EVENT : il ne vit que sur le serveur Event (port
-- 27017). Partout ailleurs, Enma est une forme GEANTE comme le crapaud geant (heritage Ermite Singe) : echelle
-- 7 (~540 u, la taille de Gamabunta), jauge de vie pour le seul transforme, cri a portee normale. Le serveur
-- pose le drapeau global, le client le lit (taille du modele, effets, jauge, camera).
local ENMA_SCALE_COLOSSE, ENMA_SCALE_GEANT = 13, 7
local PORTEE_CRI_GEANT = 3000
if SERVER then
    local function PoserTaille()
        local cv = GetConVar("hostport")
        SetGlobalBool("Ark_EnmaColosse", (cv and cv:GetInt() or 0) == 27017)
    end
    PoserTaille()
    hook.Add("InitPostEntity", "Ark_EnmaForm_Taille", PoserTaille)
end
local function Colosse() return GetGlobalBool("Ark_EnmaColosse", false) end
local function Echelle() return Colosse() and ENMA_SCALE_COLOSSE or ENMA_SCALE_GEANT end
-- SONS (03/11/2026) : ceux du colosse (pas 105, coups 115, grogne 125, eveil 130-150 dB, echos) s'entendaient sur
-- toute la map. Forme geante : 20 dB de moins, plafond 100, comme le crapaud et la limace ; pas d'echos.
local function Son(n) if Colosse() then return n end return math.min(100, n - 20) end
local NW_ACTIVE = "Ark_IsEnmaForm"

-- chronologie de l'eveil (s depuis le debut)
local EVEIL         = 3.9    -- duree totale : le joueur est cloue au sol
local T_ATTERRIT    = 1.1    -- fin de la croissance : le colosse retombe
local T_RUGIT       = 1.9    -- le rugissement (apres la montee « hou-hou » sur la poitrine)
local PORTEE_CRI    = 12000  -- on l'entend jusque-la (u)

local ENMA_ATTACK_SEQS = {
    "arkaia_gekko_attack",
    "arkaia_09_bl_at001_attack1_retarget",
    "arkaia_09_bl_at002_attack2_retarget",
    "arkaia_09_bl_at003_attack3_retarget",
}
local ENMA_ATTACK_COOLDOWN = 0.6
local ENMA_COMBO_RESET      = 2.0

local ENMA_ATTACK_DAMAGE = 200
local ENMA_ATTACK_REACH  = 350
local ENMA_ATTACK_RADIUS = 400
local ENMA_ATTACK_DELAY  = 0.15

-- fin de l'eveil par joueur : le colosse y est cloue au sol. Meme echeance des deux
-- cotes (serveur : a la transformation ; client : message d'eveil), donc la prediction
-- du mouvement ne se bat pas avec le serveur. Pas un ralentissement : la resistance
-- au ralentissement de l'equipement ne doit pas le faire glisser pendant le cri.
local eveilFin = {}

hook.Add("SetupMove", "Ark_EnmaForm_Eveil", function(ply, mv)
    local fin = eveilFin[ply]
    if not fin or CurTime() >= fin then return end
    mv:SetForwardSpeed(0)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    if mv:KeyDown(IN_JUMP) then mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP))) end
end)

if SERVER then include("ark_sv_blocs/autorun/sub_transformation_enma.lua")(ENMA_MODEL, NW_ACTIVE, Colosse, eveilFin, JUTSU_ID, PORTEE_CRI, PORTEE_CRI_GEANT, EVEIL, T_RUGIT, T_ATTERRIT, ENMA_ATTACK_REACH, ENMA_ATTACK_RADIUS, ENMA_ATTACK_DAMAGE, ENMA_COMBO_RESET, ENMA_ATTACK_SEQS, ENMA_ATTACK_COOLDOWN, ENMA_ATTACK_DELAY) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_transformation_enma.lua, plus envoyee aux joueurs

if SERVER then return end

-- ═══════════════════════════════════════════════════════════════════════════
-- CLIENT : le colosse
-- ═══════════════════════════════════════════════════════════════════════════

if util and util.PrecacheModel then util.PrecacheModel(ENMA_MODEL) end

local SEQ_MARCHE = "arkaia_06_tambour_a_p1006_v00_c00_basewalkf01_1"   -- marche lourde (2 pas par cycle)
local SEQS_REPOS = { "arkaia_r_idle", "arkaia_mirage_idle" }
local SEQ_POITRINE = "arkaia_lobby_etc_emotion_gorilla"                  -- se frappe la poitrine
local PAS_CYCLES = { 0.08, 0.58 }                                       -- appuis du pied dans le cycle de marche
local FOULEE = 300                                                      -- vitesse (u/s) a laquelle la marche joue a 1
local CULL = 9000
local T_CACHE = 0.2                                                     -- invisible le temps que la fumee monte
local ANIM_SLOT = GESTURE_SLOT_ATTACK_AND_RELOAD

-- sons (items 5 et 8). Les fichiers MONO sont places dans l'espace, les stereo non.
-- le cri d'Enma : « hou-hou » de grand singe en crescendo (0,76 s) puis le hurlement (gorille CC0 +
-- cri de singe + corps grave, reverbere). MONO : on entend d'ou il vient. Item 8.
local SON_CRI      = "slayn/arkaia/arkaia_enma/arkaia_enma_cri.wav"
local CRI_AVANCE   = 0.76
local SONS_GROGNE  = { "slayn/arkaia/arkaia_enma/arkaia_enma_grogne_1.wav", "slayn/arkaia/arkaia_enma/arkaia_enma_grogne_2.wav" }
local SON_SOUFFLE  = "slayn/arkaia/arkaia_sfx_sounds/souffle3.wav"          -- l'onde de souffle qui part
local SON_TERRE    = "slayn/arkaia/arkaia_jutsu_doton/golem_doton5.wav"     -- la terre gronde (deux vagues)
local SON_METEORE  = "ark_sound/kibutsuji/meteor_impact.wav"                -- monte ~1 s avant son pic
local SON_ROCHE    = "slayn/arkaia/arkaia_ermite_01/gamabunta/atterrissage.wav"
local SONS_PAS     = { "slayn/arkaia/arkaia_ermite_01/aoda_geant/sol_lourd.wav", "slayn/arkaia/arkaia_ermite_01/gamabunta/sol.wav" }
local SONS_COUP    = { "slayn/arkaia/arkaia_kiri_hachibi/punch1.wav", "slayn/arkaia/arkaia_kiri_hachibi/punch3.wav" }
local SON_ELAN     = "slayn/arkaia/arkaia_kuchi/kabuto_pluie_crocs/s_pl_se_swing_large_01.wav"
local LancerMur, Sol   -- effets du cri, definis plus bas (aussi utilises par les coups)

local actifs = {}     -- [ply] = true (ARK_FxScan)
local etats = {}      -- [ply] = { m, yaw, ... }
local eveils = {}     -- [ply] = t0 de l'eveil (le message devance souvent le drapeau reseau : garde a part)
local Lisse = function(k) k = math.Clamp(k, 0, 1) return k * k * (3 - 2 * k) end

-- os du regard vers le ciel (rugissement) : [nom] = angle de manipulation maximal
-- (axe verifie au labo : le « yaw » local de ces os fait hocher la tete ; positif = vers l'arriere, regard au ciel)
local OS_CRI = {
    ["ValveBiped.Bip01_Neck1"] = Angle(0, 24, 0),
    ["ValveBiped.Bip01_Head1"] = Angle(0, 32, 0),
    ["ValveBiped.Bip01_Spine4"] = Angle(0, 12, 0),
}
local A_TMP = Angle()

-- ── pieces cachees du joueur (tete, accessoires, arme) ───────────────────────
local caches = {}
local function Cacher(ply)
    for _, ent in ipairs(ply:GetChildren()) do
        if IsValid(ent) and not ent:IsPlayer() and not caches[ent] then
            caches[ent] = { proprio = ply, noDraw = ent:GetNoDraw() }
            ent:SetNoDraw(true)
        end
    end
    local w = ply:GetActiveWeapon()
    if IsValid(w) and not caches[w] then
        caches[w] = { proprio = ply, noDraw = w:GetNoDraw() }
        w:SetNoDraw(true)
    end
end
local function Rendre(ply)
    for ent, rec in pairs(caches) do
        if not IsValid(ent) then caches[ent] = nil
        elseif not IsValid(rec.proprio) or not etats[rec.proprio] then
            ent:SetNoDraw(rec.noDraw == true)
            caches[ent] = nil
        end
    end
    local h = IsValid(ply) and ply.ARKHead
    if IsValid(h) then h:SetNoDraw(ply:GetNoDraw() or ply:GetNWBool("Ark_HideHead", false)) end
end

local function Jouer(m, nom, vitesse, cycle)
    local s = m:LookupSequence(nom)
    if not s or s < 0 then return false end
    if m:GetSequence() ~= s then m:ResetSequence(s) m:SetCycle(cycle or 0) end
    m:SetPlaybackRate(vitesse or 1)
    return true
end

local function NouvelEtat(ply)
    local m = ClientsideModel(ENMA_MODEL, RENDERGROUP_OPAQUE)
    if not IsValid(m) then return nil end
    m:SetModelScale(Echelle())
    -- bornes de rendu du colosse (repere de l'entite) : la tete ne disparait plus pres des bords de l'ecran
    m:SetRenderBounds(Vector(-1800, -1800, -60), Vector(1800, 1800, 1700))
    m:SetPos(ply:GetPos())
    local e = { m = m, yaw = ply:EyeAngles().y, cycle = 0, depuisCache = 0, os = {} }
    for nom in pairs(OS_CRI) do
        local b = m:LookupBone(nom)
        if b and b >= 0 then e.os[nom] = b end
    end
    return e
end

local function Liberer(ply)
    local e = etats[ply]
    etats[ply] = nil
    eveilFin[ply] = nil
    if e and IsValid(e.m) then e.m:Remove() end
    Rendre(ply)
end

local function Ajout(ply)
    if etats[ply] then return end
    local e = NouvelEtat(ply)
    if not e then return end
    etats[ply] = e
    Cacher(ply)
end
local function Retrait(ply) Liberer(ply) end

if ARK_FxScan and ARK_FxScan.RegisterBool then
    ARK_FxScan.RegisterBool(NW_ACTIVE, actifs, Ajout, Retrait)
end

-- le joueur est cache : seul le colosse se voit
hook.Add("PrePlayerDraw", "Ark_EnmaForm_Draw_" .. JUTSU_ID, function(ply)
    if not etats[ply] and not actifs[ply] then return end   -- tables seules : aucune lecture NW par image
    if IsValid(ply.ARKHead) then ply.ARKHead:SetNoDraw(true) end
    return true
end)

-- ── coups (rejoues sur le modele) ───────────────────────────────────────────
net.Receive("Ark_EnmaForm_Attack", function()
    local ply = net.ReadEntity()
    local seqName = net.ReadString()
    if not IsValid(ply) then return end
    ply.Ark_EnmaAttackName = seqName
    ply.Ark_EnmaAttackNew  = true
    -- le coup d'un colosse : l'elan du bras, puis l'impact la ou la main frappe (au moment des degats)
    local o = ply:GetPos()
    sound.Play(SON_ELAN, o + Vector(0, 0, 600), Son(100), math.random(62, 70), 0.8)
    sound.Play(SONS_GROGNE[math.random(#SONS_GROGNE)], o + Vector(0, 0, 900), Son(125), math.random(90, 100), 1)
    timer.Simple(ENMA_ATTACK_DELAY, function()
        if not IsValid(ply) then return end
        local p = ply:GetPos() + ply:GetAimVector() * ENMA_ATTACK_REACH
        sound.Play(SONS_COUP[math.random(#SONS_COUP)], p, Son(115), math.random(72, 84), 1)
        local ed = EffectData()
        ed:SetOrigin(p)
        ed:SetScale(Echelle() * 14)
        util.Effect("ThumperDust", ed, true, true)
        -- la repulsion : un mur d'air part du point d'impact, arrache poussiere et feuilles
        LancerMur(Sol(p), 0, { duree = 1.4, rayon = 2400, haut = 320, force = 0.03, pouss = 6, feuilles = 2, secousse = 0.8 })
    end)
end)

local function AnimAttaque(ply, e)
    local m = e.m
    local name = ply.Ark_EnmaAttackName
    if not name then return false end
    if ply.Ark_EnmaAttackNew then
        local seq = m:LookupSequence(name)
        ply.Ark_EnmaAttackNew = false
        if not seq or seq < 0 then ply.Ark_EnmaAttackName = nil return false end
        m:ResetSequence(seq)
        m:SetCycle(0)
        m:SetPlaybackRate(1)
        ply.Ark_EnmaAttackEnd = CurTime() + (m:SequenceDuration(seq) or ENMA_ATTACK_COOLDOWN)
    end
    if not ply.Ark_EnmaAttackEnd or CurTime() >= ply.Ark_EnmaAttackEnd then
        ply.Ark_EnmaAttackName, ply.Ark_EnmaAttackEnd = nil, nil
        return false
    end
    return true
end

-- geste joue par le joueur (barre de combat) : rejoue sur le colosse s'il le connait
local function AnimAction(ply, m)
    -- le geste du joueur n'est plus toujours dans ATTACK_AND_RELOAD : les fondus
    -- enchaines (ark_anims/cl_fondu.lua) alternent deux emplacements
    local ANIM_SLOT = (ARK_ANIM and ARK_ANIM.SlotGeste and ARK_ANIM.SlotGeste(ply)) or ANIM_SLOT
    local weight = ply:GetLayerWeight(ANIM_SLOT) or 0
    if weight <= 0.05 then return false end
    local seqId = ply:GetLayerSequence(ANIM_SLOT) or -1
    if not seqId or seqId <= 0 then return false end
    local seqName = ply:GetSequenceName(seqId)
    if not seqName or seqName == "" then return false end
    local s = m:LookupSequence(seqName)
    if not s or s < 0 then return false end
    if m:GetSequence() ~= s then m:ResetSequence(s) end
    m:SetCycle(ply:GetLayerCycle(ANIM_SLOT) or 0)
    m:SetPlaybackRate(0)
    return true
end

-- ═══════════════════════════════════════════════════════════════════════════
-- BARRE DE BOSS : la vie d'Enma en haut de l'ecran de TOUT le serveur (event)
-- ═══════════════════════════════════════════════════════════════════════════
-- Seule source : Ark_EnmaForm_HP (la vie du transforme est en portee PVS cote
-- serveur). Rendu RNDX + polices ArkUI (resolues au dessin : ark_ui charge apres),
-- couleurs preallouees : aucune allocation par image.
local RNDX = include("rndx.lua")

local B_OMBRE   = Color(0, 0, 0, 255)
local B_FOND    = Color(10, 8, 7, 225)
local B_VIDE    = Color(38, 22, 18, 255)
local B_TRAINEE = Color(246, 214, 160, 255)
local B_PLEIN   = Color(150, 22, 18, 255)
local B_REFLET  = Color(255, 92, 56, 255)
local B_FLASH   = Color(255, 255, 255, 255)
local B_CADRE   = Color(214, 172, 96, 255)    -- l'or de la fourrure du roi singe
local B_CRAN    = Color(0, 0, 0, 255)
local B_TITRE   = Color(244, 234, 216, 255)
local B_SOUS    = Color(216, 190, 140, 255)

local barres = {}   -- [entIndex] = { ply, hp, max, at, vu, trainee, traineeAt, coupAt, nait, txt }
local ordre = {}
local function TriBarres(a, b) return a.ply:EntIndex() < b.ply:EntIndex() end

local function Milliers(n)
    local t = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
    return (t:gsub("^ ", ""))
end

net.Receive("Ark_EnmaForm_HP", function()
    local n = net.ReadUInt(3)
    local vus = {}
    local now = CurTime()
    for _ = 1, n do
        local ply, hp, max = net.ReadEntity(), net.ReadUInt(32), net.ReadUInt(32)
        if IsValid(ply) and max > 0 then
            local i = ply:EntIndex()
            vus[i] = true
            local b = barres[i]
            if not b then
                -- premiere vue : elle part a la valeur recue (pas de remplissage depuis zero)
                b = { vu = hp / max, trainee = hp / max, traineeAt = 0, coupAt = 0, nait = now }
                barres[i] = b
            elseif b.hp and hp < b.hp then
                b.coupAt = now
            end
            if b.hp ~= hp or b.max ~= max then b.txt = Milliers(hp) .. "  /  " .. Milliers(max) end
            b.ply, b.hp, b.max, b.at = ply, hp, max, now
        end
    end
    -- ce qui n'est plus annonce disparait (message vide = le dernier Enma est tombe)
    for i in pairs(barres) do
        if not vus[i] then barres[i] = nil end
    end
end)

local function Alpha(c, base, a) c.a = math.floor(base * a) return c end

hook.Add("HUDPaint", "Ark_EnmaForm_Barre", function()
    if next(barres) == nil then return end
    -- FORME GEANTE (hors serveur Event) : la jauge du seul transforme, comme celle du crapaud geant
    if not Colosse() then
        local b, UI = barres[LocalPlayer():EntIndex()], ARK_UI
        if not (b and UI and (b.max or 0) > 0) or CurTime() - (b.at or 0) > 3 then return end
        local S = UI.S
        local w, h = S(420), S(18)
        local x, y = math.floor((ScrW() - w) * 0.5), ScrH() - S(196)
        UI.Draw(S(10), x - S(2), y - S(2), w + S(4), h + S(4), UI.C(UI.BG, 220))
        UI.Draw(S(8), x, y, w, h, UI.SURFACE_2)
        local fw = math.floor(w * math.Clamp(b.hp / b.max, 0, 1))
        if fw > 0 then UI.Draw(S(8), x, y, fw, h, UI.SUCCESS) end
        draw.SimpleText("ENMA  " .. (b.txt or ""), "ArkUI_Tiny", x + w * 0.5, y + h * 0.5, UI.TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        return
    end
    local now, ft = CurTime(), FrameTime()

    -- filet : un message de fin perdu n'eternise pas la barre
    local n = 0
    for i, b in pairs(barres) do
        if not IsValid(b.ply) or now - (b.at or 0) > 3 then
            barres[i] = nil
        else
            n = n + 1
            ordre[n] = b
        end
    end
    for k = #ordre, n + 1, -1 do ordre[k] = nil end
    if n == 0 then return end
    if n > 1 then table.sort(ordre, TriBarres) end

    local sw, sh = ScrW(), ScrH()
    local sc = sh / 1080
    local w = math.floor(math.min(sw * 0.58, 1120 * sc))
    local h = math.max(12, math.floor(30 * sc))
    local bord = math.max(2, math.floor(3 * sc))
    local r = math.max(2, math.floor(5 * sc))
    local y = math.floor(100 * sc)

    for k = 1, n do
        local b = ordre[k]
        local frac = math.Clamp(b.hp / math.max(1, b.max), 0, 1)

        -- la barre descend en douceur ; une trainee claire garde la vie qui vient de partir
        if frac < b.vu then
            if b.trainee < b.vu then b.trainee = b.vu end
            b.traineeAt = now
        end
        -- la trainee rattrape toujours (meme sous une pluie de coups) : elle ne mange jamais tout le vide
        b.vu = Lerp(math.min(1, ft * 7), b.vu, frac)
        b.trainee = math.max(b.vu, b.trainee - ft * (now - b.traineeAt > 0.35 and 0.5 or 0.12))

        -- apparition : elle s'ouvre depuis le centre ; un coup la fait tressaillir
        local o = math.Clamp((now - b.nait) / 0.7, 0, 1)
        o = o * o * (3 - 2 * o)
        local ww = math.max(2, math.floor(w * o))
        local coup = math.max(0, 1 - (now - b.coupAt) / 0.22)
        local x = math.floor((sw - ww) * 0.5 + (coup > 0 and math.sin(now * 95) * 3 * sc * coup or 0))

        -- titre
        draw.SimpleText("ROI DES SINGES", "ArkUI_Small", sw * 0.5 + 1, y - 46 * sc + 1, Alpha(B_OMBRE, 170, o), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("ROI DES SINGES", "ArkUI_Small", sw * 0.5, y - 46 * sc, Alpha(B_SOUS, 240, o), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("ENMA", "ArkUI_Display", sw * 0.5 + 2, y - 4 * sc + 2, Alpha(B_OMBRE, 160, o), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("ENMA", "ArkUI_Display", sw * 0.5, y - 4 * sc, Alpha(B_TITRE, 255, o), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

        -- cadre, ombre, fond
        RNDX.DrawShadows(r + bord, x - bord, y - bord, ww + bord * 2, h + bord * 2, Alpha(B_OMBRE, 200, o), 14 * sc, 18)
        RNDX.Draw(r + bord, x - bord, y - bord, ww + bord * 2, h + bord * 2, Alpha(B_FOND, 225, o))
        RNDX.Draw(r, x, y, ww, h, Alpha(B_VIDE, 255, o))

        -- trainee puis vie
        local wt = math.floor(ww * b.trainee)
        if wt > b.vu * ww + 1 then RNDX.Draw(math.min(r, wt * 0.5), x, y, wt, h, Alpha(B_TRAINEE, 210, o)) end
        local wv = math.floor(ww * b.vu)
        if wv >= 2 then
            -- sous 25 % elle bat comme un coeur
            local pouls = frac < 0.25 and (0.5 + 0.5 * math.sin(now * 7)) or 0
            B_PLEIN.r = math.floor(168 + 50 * pouls)
            RNDX.Draw(math.min(r, wv * 0.5), x, y, wv, h, Alpha(B_PLEIN, 255, o))
            RNDX.Draw(math.min(r, wv * 0.5), x, y, wv, math.floor(h * 0.42), Alpha(B_REFLET, 38, o))
            if coup > 0 then RNDX.Draw(math.min(r, wv * 0.5), x, y, wv, h, Alpha(B_FLASH, 120 * coup, o)) end
        end

        -- crans tous les 10 % : on lit la vie d'un coup d'oeil
        surface.SetDrawColor(Alpha(B_CRAN, 110, o))
        for c = 1, 9 do
            surface.DrawRect(x + math.floor(ww * c / 10), y + 2, 1, h - 4)
        end
        RNDX.DrawOutlined(r + bord, x - bord, y - bord, ww + bord * 2, h + bord * 2, Alpha(B_CADRE, 220, o), math.max(1, math.floor(1.5 * sc)))

        if b.txt then
            draw.SimpleText(b.txt, "ArkUI_BodyB", sw * 0.5 + 1, y + h + bord + 5 * sc + 1, Alpha(B_OMBRE, 180, o), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText(b.txt, "ArkUI_BodyB", sw * 0.5, y + h + bord + 5 * sc, Alpha(B_TITRE, 240, o), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        y = y + h + math.floor(86 * sc)
    end
end)

-- ── un pas du colosse : choc sourd, poussiere, le sol tremble autour ────────
local function Pas(ply, e)
    local p = e.m:GetPos()
    e.pied = (e.pied or 0) % #SONS_PAS + 1
    sound.Play(SONS_PAS[e.pied], p, Son(105), math.random(82, 94), 0.9)
    local ed = EffectData()
    ed:SetOrigin(p)
    ed:SetScale(Echelle() * 22)
    util.Effect("ThumperDust", ed, true, true)
    -- le sol tremble sous les pieds de ceux qui sont pres (lourd et lent, pas une vibration)
    util.ScreenShake(p, 3.5, 5, 0.7, 1800)
end

-- ── l'eveil : croissance, impact, rugissement ───────────────────────────────
-- ═══════════════════════════════════════════════════════════════════════════
-- LE CRI DANS LE MONDE : aucun calque a l'ecran. Ce qu'on voit est dans la jungle :
--  1. un MUR D'AIR (cylindre de refraction) part du colosse et traverse la jungle ;
--  2. la poussiere arrachee au sol roule sur son front ;
--  3. les feuilles sont arrachees aux arbres quand il passe ;
--  4. quand il atteint un joueur : un coup sec de camera, rien d'autre.
-- Hooks poses le temps de l'effet seulement ; une copie d'ecran par image (pas par mur).
-- ═══════════════════════════════════════════════════════════════════════════
local FX_IMPACT_SOL = "arkaia_kuchi_gamabunta_c_impact_sol"   -- l'impact des geants (Gamabunta)
local FX_FUMEE, FX_CERCLE = "arkaia_invocation_fumee", "arkaia_invocation_cercle"
hook.Add("InitPostEntity", "Ark_EnmaForm_Precache", function()
    for _, n in ipairs({ FX_IMPACT_SOL, FX_FUMEE, FX_CERCLE }) do PrecacheParticleSystem(n) end
end)

local function MatMur(i)
    return CreateMaterial("ark_enma_mur_air_" .. i, "Refract", {
        ["$normalmap"] = "arkaia_postfx/onde_normale", ["$refractamount"] = "0", ["$refracttint"] = "[1 1 1]",
        ["$bluramount"] = "0", ["$nocull"] = "1", ["$model"] = "1",   -- 1 : la matrice du maillage est appliquee
    })
end
local MATS_MUR = { MatMur(1), MatMur(2), MatMur(3), MatMur(4) }
-- particules Lua : UnlitGeneric cree ici (jamais un .vmt SpriteCard passe par son nom)
local MAT_POUSS = CreateMaterial("ark_enma_poussiere", "UnlitGeneric", {
    ["$basetexture"] = "particle/smokesprites0001", ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
})
local MAT_FEUILLE = CreateMaterial("ark_enma_feuille", "UnlitGeneric", {
    ["$basetexture"] = "slayn/arkaia/arkaia_particle_leaf/leaf", ["$translucent"] = "1", ["$vertexcolor"] = "1",
    ["$vertexalpha"] = "1", ["$nocull"] = "1",
})

-- cylindre unite (rayon 1, hauteur 1), construit une fois. La texture de l'onde est lue sur son
-- rayon (bande 0,4 -> 0,99) le long de la HAUTEUR : la lentille deforme verticalement, sans couture.
local SEG_MUR = 64
local maillageMur
local function MaillageMur()
    if maillageMur then return maillageMur end
    local tris, blanc = {}, Color(255, 255, 255, 255)
    local function V(c, s, h)
        tris[#tris + 1] = { pos = Vector(c, s, h), normal = Vector(c, s, 0), u = 0.5, v = 0.5 + 0.5 * (0.4 + 0.59 * h),
                            color = blanc, userdata = { 1, 0, 0, 1 } }
    end
    for i = 0, SEG_MUR - 1 do
        local a0, a1 = i / SEG_MUR * 2 * math.pi, (i + 1) / SEG_MUR * 2 * math.pi
        local c0, s0, c1, s1 = math.cos(a0), math.sin(a0), math.cos(a1), math.sin(a1)
        V(c0, s0, 0) V(c0, s0, 1) V(c1, s1, 1)
        V(c0, s0, 0) V(c1, s1, 1) V(c1, s1, 0)
    end
    maillageMur = Mesh()
    maillageMur:BuildFromTriangles(tris)
    return maillageMur
end

local murs = {}   -- { sol, debut, duree, rayon, haut, force, pouss, feuilles, secousse, em, prochain, touche }
local _mm, _ech = Matrix(), Vector(1, 1, 1)

-- presque a vitesse constante (~2 000 u/s, freine un peu) : on le VOIT arriver avant qu'il passe
local function RayonMur(w, u) return 150 + w.rayon * u * (1.12 - 0.12 * u) end

local function DessinerMurs(profondeur, ciel)
    if profondeur or ciel then return end
    local t = CurTime()
    local m = MaillageMur()
    local copie = false
    local oeil = EyePos()   -- fiable ici (hook de rendu)
    for i = 1, math.min(#murs, #MATS_MUR) do
        local w = murs[i]
        local u = (t - w.debut) / w.duree
        if u > 0 and u < 1 then
            if not copie then render.UpdateRefractTexture() copie = true end
            local mat = MATS_MUR[i]
            local r = RayonMur(w, u)
            -- il s'efface en traversant l'oeil : pas de distorsion plein ecran ni de bords etires
            local dx, dy = oeil.x - w.sol.x, oeil.y - w.sol.y
            local pres = math.Clamp((math.abs(math.sqrt(dx * dx + dy * dy) - r) - 120) / 500, 0, 1)
            mat:SetFloat("$refractamount", w.force * (1 - u) ^ 1.3 * math.min(1, u / 0.05) * pres)
            render.SetMaterial(mat)
            _mm:Identity()
            _mm:SetTranslation(w.sol)
            _ech.x, _ech.y, _ech.z = r, r, w.haut * (1 - 0.5 * u)
            _mm:Scale(_ech)
            cam.PushModelMatrix(_mm)
            m:Draw()
            cam.PopModelMatrix()
        end
    end
end

-- le front du mur arrache la poussiere au sol et les feuilles des arbres
local function Souffle(w, r, u)
    local em, o = w.em, w.sol
    local vit = 1700 * (1 - 0.5 * u) + 200
    if r > 3200 then return end   -- plus loin, la jungle la cache : on ne paie pas pour rien
    for _ = 1, w.pouss do
        local a = math.Rand(0, 6.2832)
        local c, sn = math.cos(a), math.sin(a)
        local p = em:Add(MAT_POUSS, Vector(o.x + c * r, o.y + sn * r, o.z + math.Rand(20, 70)))
        if p then
            p:SetVelocity(Vector(c * vit, sn * vit, math.Rand(10, 70)))
            p:SetAirResistance(170)
            p:SetDieTime(math.Rand(1.1, 1.7))
            p:SetStartAlpha(math.Rand(60, 95))
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(90, 150))
            p:SetEndSize(math.Rand(300, 420))
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-0.5, 0.5))
            local g = math.Rand(0.85, 1.05)
            p:SetColor(194 * g, 176 * g, 146 * g)
            p:SetLighting(false)
        end
    end
    if not w.feuilles then return end
    for _ = 1, w.feuilles do
        local a = math.Rand(0, 6.2832)
        local c, sn = math.cos(a), math.sin(a)
        local rr = r + math.Rand(-250, 150)
        local p = em:Add(MAT_FEUILLE, Vector(o.x + c * rr, o.y + sn * rr, o.z + math.Rand(220, 900)))
        if p then
            local v = math.Rand(450, 1100) * (1 - 0.6 * u)
            p:SetVelocity(Vector(c * v, sn * v, math.Rand(60, 360)))
            p:SetGravity(Vector(0, 0, -240))
            p:SetAirResistance(45)
            p:SetDieTime(math.Rand(2.6, 4.2))
            p:SetStartAlpha(255)
            p:SetEndAlpha(0)
            local taille = math.Rand(20, 34)
            p:SetStartSize(taille)
            p:SetEndSize(taille)
            p:SetRoll(math.Rand(0, 360))
            p:SetRollDelta(math.Rand(-7, 7))
            -- la texture est automnale : teinte vert jungle
            local g = math.Rand(0.7, 1)
            p:SetColor(120 * g, 205 * g, 80 * g)
        end
    end
end

local function TicMurs()
    local t = CurTime()
    local lp = LocalPlayer()
    for i = #murs, 1, -1 do
        local w = murs[i]
        local u = (t - w.debut) / w.duree
        if u >= 1 then
            if w.em then w.em:Finish() w.em = nil end
            table.remove(murs, i)
        elseif u > 0 then
            local r = RayonMur(w, u)
            if w.em and t >= w.prochain and u < 0.8 then
                w.prochain = t + 0.07
                Souffle(w, r, u)
            end
            -- le mur atteint le joueur : coup sec de camera, plus fort pres du colosse
            if not w.touche and w.secousse > 0 and IsValid(lp) then
                local d = lp:GetPos():Distance(w.sol)
                if d <= r then
                    w.touche = true
                    local k = math.Clamp(1 - d / 6000, 0.2, 1)
                    util.ScreenShake(lp:GetPos(), 15 * k * w.secousse, 16, 0.45, 200)
                end
            end
        end
    end
    if #murs == 0 then
        hook.Remove("Think", "Ark_EnmaForm_Murs")
        hook.Remove("PostDrawTranslucentRenderables", "Ark_EnmaForm_Murs")
    end
end

function LancerMur(sol, retard, def)
    local w = { sol = sol, debut = CurTime() + (retard or 0), duree = def.duree, rayon = def.rayon, haut = def.haut,
                force = def.force, pouss = def.pouss or 0, feuilles = def.feuilles, secousse = def.secousse or 0,
                prochain = 0 }
    if w.pouss > 0 or w.feuilles then w.em = ParticleEmitter(sol, false) end
    if #murs >= #MATS_MUR then
        local vieux = table.remove(murs, 1)
        if vieux.em then vieux.em:Finish() end
    end
    murs[#murs + 1] = w
    hook.Add("Think", "Ark_EnmaForm_Murs", TicMurs)
    hook.Add("PostDrawTranslucentRenderables", "Ark_EnmaForm_Murs", DessinerMurs)
end

-- systeme .pcf pose dans le monde : poignee gardee, arrete a coup sur (jamais un emetteur a vie)
local function FxSol(nom, pos, cp1, vie)
    local p = CreateParticleSystemNoEntity(nom, pos)
    if not (p and p:IsValid()) then return end
    p:SetControlPoint(1, Vector(cp1, 0, 0))
    timer.Simple(vie, function() if p:IsValid() then p:StopEmission() end end)
end

-- le sol sous un objet : une trace, au declenchement seulement
function Sol(pos)
    local tr = util.TraceLine({ start = pos + Vector(0, 0, 80), endpos = pos - Vector(0, 0, 600), mask = MASK_SOLID_BRUSHONLY })
    return (tr.Hit and tr.HitPos or pos) - Vector(0, 0, 40)
end

local function SonLoin(nom, pos, niveau, hauteur, vol, retard)
    timer.Simple(retard or 0, function() sound.Play(nom, pos, Son(niveau), hauteur, vol) end)
end

-- echos du cri : la jungle le renvoie de plus loin, plus bas, de trois cotes
local ECHOS = {
    { Vector(3200, 1500, 400), 0.55, 0.42 },
    { Vector(-2700, -2900, 400), 0.95, 0.28 },
    { Vector(-900, 3500, 400), 1.40, 0.17 },
}

net.Receive("Ark_EnmaForm_Eveil", function()
    local ply = net.ReadEntity()
    local t0 = net.ReadFloat()
    if not IsValid(ply) then return end
    for p, t in pairs(eveils) do
        if not IsValid(p) or CurTime() > t + EVEIL + 5 then eveils[p] = nil end
    end
    eveils[ply] = t0
    eveilFin[ply] = t0 + EVEIL
    -- le colosse nait tout de suite ; le balayage (actifs) le prendra en charge quand le drapeau arrivera
    if not etats[ply] then Ajout(ply) end
    local o = ply:GetPos()
    local sol = Sol(o)
    -- la colonne de fumee et le cercle d'invocation (systemes du commun des ermites), a l'echelle du colosse
    FxSol(FX_FUMEE, o, 9, 2.5)
    FxSol(FX_CERCLE, o, 9, 1.5)

    local ici = CurTime()
    local function A(t) return math.max(0, t0 + t - ici) end
    local tete = o + Vector(0, 0, 900)

    -- l'atterrissage : le meteore monte ~1 s avant son pic, la roche casse au contact
    SonLoin(SON_METEORE, o, 140, 92, 1, A(T_ATTERRIT - 0.95))
    SonLoin(SON_ROCHE, o, 130, 78, 1, A(T_ATTERRIT))
    timer.Simple(A(T_ATTERRIT), function()
        FxSol(FX_IMPACT_SOL, sol + Vector(0, 0, 40), 1.2, 2.0)
        LancerMur(sol, 0, { duree = 1.2, rayon = 1900, haut = 220, force = 0.03, pouss = 6, secousse = 0.6 })
    end)

    -- le cri : la voix (stereo), le corps de la bete (mono, place a sa tete), le souffle qui part, la terre qui gronde
    SonLoin(SON_CRI, tete, 150, 100, 1, A(T_RUGIT - CRI_AVANCE))
    SonLoin(SON_SOUFFLE, o, 140, 78, 0.7, A(T_RUGIT + 0.08))
    SonLoin(SON_TERRE, o, 135, 100, 0.6, A(T_RUGIT))
    if Colosse() then for _, ec in ipairs(ECHOS) do SonLoin(SON_CRI, o + ec[1], 140, 94, ec[3], A(T_RUGIT - CRI_AVANCE + ec[2])) end end

    -- deux murs d'air : le premier arrache poussiere et feuilles, le second, plus lent, le suit
    -- refraction DISCRETE (au-dela de ~0,05 l'air devient du verre : images dedoublees, arche dans le ciel)
    LancerMur(sol, A(T_RUGIT + 0.05), { duree = 2.8, rayon = 5200, haut = 480, force = 0.035, pouss = 8, feuilles = 4, secousse = 1 })
    LancerMur(sol, A(T_RUGIT + 0.6), { duree = 3.0, rayon = 5600, haut = 340, force = 0.022, pouss = 4, secousse = 0.45 })
end)

local function MajColosse(ply, e, t, dt)
    local m = e.m
    -- cap : suit le regard, avec l'inertie d'un colosse
    local voulu = ply:EyeAngles().y
    e.yaw = e.yaw + math.NormalizeAngle(voulu - e.yaw) * math.min(1, dt * 5)
    m:SetPos(ply:GetPos())
    m:SetAngles(Angle(0, e.yaw, 0))

    -- eveil : il grandit dans la fumee (leger depassement), retombe, se frappe la poitrine et rugit
    local t0 = eveils[ply]
    local a = t0 and (t - t0) or 99
    if t0 and a > EVEIL + 1 then eveils[ply] = nil end
    local echelle = Echelle()
    if a < T_ATTERRIT then
        local k = math.Clamp((a - T_CACHE) / (T_ATTERRIT - T_CACHE), 0, 1)
        local s = 1 + 1.7 * (k - 1) ^ 3 + 0.7 * (k - 1) ^ 2   -- sortie avec un leger depassement
        echelle = Lerp(math.Clamp(s, 0, 1.08), 1, Echelle())
    end
    m:SetModelScale(echelle)
    if a < T_CACHE then m:SetNoDraw(true) end

    local cri = 0
    if a < EVEIL then
        if a < T_ATTERRIT then
            if not Jouer(m, SEQS_REPOS[1], 1) then Jouer(m, SEQS_REPOS[2], 1) end
        else
            -- au rugissement, la poitrine ralentit : il reste dresse, sans s'accroupir avant la fin de l'eveil
            Jouer(m, SEQ_POITRINE, a < T_RUGIT and 1.1 or 0.42, 0.05)
        end
        -- la tete monte vers le ciel pendant le cri, puis redescend
        cri = Lisse((a - T_RUGIT) / 0.35) * (1 - Lisse((a - (EVEIL - 0.45)) / 0.45))
    elseif not AnimAttaque(ply, e) and not AnimAction(ply, m) then
        local vit = ply:GetVelocity():Length2D()
        if vit > 30 then
            Jouer(m, SEQ_MARCHE, math.Clamp(vit / FOULEE, 0.35, 1.4))
        else
            if not Jouer(m, SEQS_REPOS[1], 1) then Jouer(m, SEQS_REPOS[2], 1) end
        end
    end

    -- regard vers le ciel (manipulation d'os, ramenee a zero hors du cri)
    if cri ~= e.cri then
        e.cri = cri
        for nom, b in pairs(e.os) do
            local A = OS_CRI[nom]
            A_TMP.p, A_TMP.y, A_TMP.r = A.p * cri, A.y * cri, A.r * cri
            m:ManipulateBoneAngles(b, A_TMP)
        end
    end

    local avant = m:GetCycle()
    m:FrameAdvance(dt)
    local apres = m:GetCycle()
    -- appuis de la marche : un cycle franchi = un pas
    if a >= EVEIL and m:GetSequenceName(m:GetSequence()) == SEQ_MARCHE then
        for _, c in ipairs(PAS_CYCLES) do
            if (avant < c and apres >= c) or (apres < avant and (avant < c or apres >= c)) then Pas(ply, e) end
        end
    end
end

hook.Add("Think", "Ark_EnmaForm_Colosse", function()
    if next(etats) == nil then return end
    local t, dt = CurTime(), FrameTime()
    -- reference de distance : le joueur local (EyePos n'est fiable que dans les hooks de rendu)
    local lp = LocalPlayer()
    local ref = IsValid(lp) and lp:GetPos() or EyePos()
    for ply, e in pairs(etats) do
        if not IsValid(ply) or not IsValid(e.m) then
            Liberer(ply)
        elseif not ply:Alive() or not (ply:GetNWBool(NW_ACTIVE) or (eveils[ply] and t < eveils[ply] + 1)) then
            actifs[ply] = nil
            Liberer(ply)
        elseif ply:IsDormant() or ply:GetPos():DistToSqr(ref) > CULL * CULL then
            e.m:SetNoDraw(true)
        else
            e.m:SetNoDraw(false)
            e.depuisCache = e.depuisCache + dt
            if e.depuisCache > 0.5 then e.depuisCache = 0 Cacher(ply) end
            MajColosse(ply, e, t, dt)
        end
    end
end)

