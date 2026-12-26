-- oink.industries
-- lua source: addons/lbdh_clerge/lua/lbdh_clerge/cl_sons.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé · sons synthétisés
    ---------------------------------------------------------------------------
    Ni HL2 ni la collection n'ont de cloche d'église (seulement une sonnette
    d'ascenseur de 0,7 s en 8 bits), et tout son ajouté au serveur devrait
    passer par le Workshop ou par un FastDL qui livre avec des jours de retard.

    Les sons sont donc CALCULÉS chez chaque joueur, une fois, en tâche de fond
    (quelques millisecondes par image), écrits en WAV dans
    data/lbdh_clerge/sons/, puis joués en 3D par sound.PlayFile :
      - cloche     : grosse cloche (partiels inharmoniques d'une cloche accordée,
                     battements, frappe, réverbération) ;
      - clochette  : clochettes d'autel secouées (Sanctus, élévation) ;
      - orgue      : « Amen » en cadence plagale (fa majeur -> do majeur), jeu de
                     principal 8' + 4', réverbération d'église.
    VERSION change le nom des fichiers : augmenter si la synthèse change.
-----------------------------------------------------------------------------]]

local L = LBDH_Clerge
L.Sons = L.Sons or { prets = {}, canaux = {} }
local SONS = L.Sons

local VERSION = 1
local TAUX = 22050
local DOSSIER = "lbdh_clerge/sons"

local sin, cos, exp, pi, random, floor = math.sin, math.cos, math.exp, math.pi, math.random, math.floor
local DEUX_PI = 2 * pi

--[[---------------------------------------------------------------------------
    OUTILS DE SYNTHÈSE (tampons = tables de nombres entre -1 et 1)
    `pause()` rend la main au moteur : appelée dans les boucles longues, elle
    permet d'étaler le calcul sur plusieurs images (coroutine).
-----------------------------------------------------------------------------]]

local pause = function() end

local function tampon(n)
    local t = {}
    for i = 1, n do t[i] = 0 end
    return t
end

-- Oscillateur sinusoïdal amorti ajouté au tampon (phaseur tournant : pas de
-- sin() par échantillon). `t60` : secondes pour perdre 60 dB.
local function partiel(buf, freq, amp, t60, debut)
    local n = #buf
    local w = DEUX_PI * freq / TAUX
    local cw, sw = cos(w), sin(w)
    local ph = random() * DEUX_PI
    local re, im = cos(ph), sin(ph)
    local amort = exp(-6.9078 / (t60 * TAUX))
    local a = amp

    for i = (debut or 1), n do
        buf[i] = buf[i] + im * a
        re, im = re * cw - im * sw, re * sw + im * cw
        a = a * amort
        if a < 1e-5 then break end
        if i % 8192 == 0 then pause() end
    end
end

-- Réverbération de Schroeder (4 filtres en peigne amortis + 2 passe-tout).
local function reverbe(buf, melange, retour, amorti)
    local n = #buf
    local peignes = { 1116, 1188, 1277, 1356 }
    local passes = { 225, 556 }
    local sortie = tampon(n)

    for _, d in ipairs(peignes) do
        d = floor(d * TAUX / 44100)
        local ligne, idx, filtre = tampon(d), 1, 0
        for i = 1, n do
            local y = ligne[idx]
            filtre = y * (1 - amorti) + filtre * amorti
            ligne[idx] = buf[i] + filtre * retour
            sortie[i] = sortie[i] + y
            idx = idx + 1
            if idx > d then idx = 1 end
            if i % 16384 == 0 then pause() end
        end
    end

    for _, d in ipairs(passes) do
        d = floor(d * TAUX / 44100)
        local ligne, idx = tampon(d), 1
        for i = 1, n do
            local bufv = ligne[idx]
            local x = sortie[i]
            local y = -x + bufv
            ligne[idx] = x + bufv * 0.5
            sortie[i] = y
            idx = idx + 1
            if idx > d then idx = 1 end
        end
        pause()
    end

    for i = 1, n do
        buf[i] = buf[i] * (1 - melange) + sortie[i] * melange * 0.25
    end
end

local function normaliser(buf, crete)
    local m = 0
    for i = 1, #buf do
        local v = buf[i]
        if v > m then m = v elseif -v > m then m = -v end
    end
    if m <= 0 then return end
    local k = crete / m
    for i = 1, #buf do buf[i] = buf[i] * k end
end

-- Fondu d'entrée et de sortie (évite les clics).
local function fondus(buf, entree, sortie)
    local n = #buf
    local ne, ns = floor(entree * TAUX), floor(sortie * TAUX)
    for i = 1, math.min(ne, n) do buf[i] = buf[i] * (i / ne) end
    for i = 0, math.min(ns, n) - 1 do buf[n - i] = buf[n - i] * (i / ns) end
end

-- Frappe : bruit bref filtré, au début d'un coup.
local function frappe(buf, debut, amp, duree, clair)
    local n = math.min(#buf, debut + floor(duree * TAUX))
    local passeBas = 0
    for i = debut, n do
        local t = (i - debut) / TAUX
        passeBas = passeBas + ((random() * 2 - 1) - passeBas) * clair
        buf[i] = buf[i] + passeBas * amp * exp(-t / (duree * 0.25))
    end
end

--[[---------------------------------------------------------------------------
    INSTRUMENTS
-----------------------------------------------------------------------------]]

-- Grosse cloche accordée (sol 2 environ). Chaque partiel est doublé et
-- légèrement désaccordé : le « battement » qui fait vivre une vraie cloche.
local PARTIELS_CLOCHE = {
    -- rapport, amplitude, T60 (s), écart du battement (Hz)
    -- Équilibre vérifié au spectre (analyse du WAV produit) : la nominale doit
    -- dominer l'attaque, le bourdon ne prendre le dessus que dans la traîne.
    { 0.500, 0.30, 11.0, 0.22 }, -- bourdon
    { 1.000, 0.30,  7.5, 0.35 }, -- fondamentale
    { 1.194, 0.48,  6.0, 0.40 }, -- tierce mineure
    { 1.502, 0.18,  4.0, 0.30 }, -- quinte
    { 2.000, 1.00,  5.5, 0.50 }, -- nominale (note entendue)
    { 2.512, 0.42,  3.2, 0.45 },
    { 2.667, 0.34,  2.8, 0.55 },
    { 3.011, 0.38,  2.3, 0.60 },
    { 4.070, 0.26,  1.6, 0.65 },
    { 5.330, 0.16,  1.1, 0.70 },
    { 6.750, 0.10,  0.8, 0.80 },
}

local function synthCloche()
    local f0 = 98 * 2 -- fondamentale ; la nominale sonne une octave au-dessus
    local buf = tampon(floor(9 * TAUX))

    for _, p in ipairs(PARTIELS_CLOCHE) do
        local f = f0 * p[1]
        partiel(buf, f - p[4] * 0.5, p[2] * 0.5, p[3])
        partiel(buf, f + p[4] * 0.5, p[2] * 0.5, p[3] * 0.93)
    end

    frappe(buf, 1, 0.55, 0.05, 0.25)
    reverbe(buf, 0.22, 0.80, 0.35)
    fondus(buf, 0.002, 0.6)
    normaliser(buf, 0.92)
    return buf
end

-- Clochettes d'autel : trois petits timbres secoués ensemble.
local function synthClochette()
    local buf = tampon(floor(2.6 * TAUX))
    local timbres = { 1318.5, 1567.98, 1975.53 } -- mi 6, sol 6, si 6
    local rapports = { { 1, 1.0, 1.6 }, { 2.41, 0.45, 0.9 }, { 3.93, 0.25, 0.6 }, { 5.40, 0.12, 0.4 } }

    for coup = 0, 7 do
        local debut = floor((coup * 0.085 + random() * 0.03) * TAUX) + 1
        local force = (coup < 6) and (0.75 + random() * 0.25) or 0.45
        for _, f0 in ipairs(timbres) do
            local ecart = 1 + (random() - 0.5) * 0.004
            for _, r in ipairs(rapports) do
                partiel(buf, f0 * r[1] * ecart, r[2] * force * 0.33, r[3], debut)
            end
        end
        frappe(buf, debut, 0.25 * force, 0.012, 0.6)
    end

    reverbe(buf, 0.30, 0.78, 0.25)
    fondus(buf, 0.001, 0.5)
    normaliser(buf, 0.85)
    return buf
end

-- Table d'onde d'un tuyau d'orgue (principal) : harmoniques décroissants.
local function tableOrgue(taille)
    local harmoniques = { 1.0, 0.55, 0.32, 0.22, 0.13, 0.10, 0.06, 0.05 }
    local t = {}
    for i = 0, taille - 1 do
        local x, v = i / taille * DEUX_PI, 0
        for h, a in ipairs(harmoniques) do v = v + sin(x * h) * a end
        t[i] = v
    end
    return t
end

local function synthOrgue()
    local TAILLE = 2048
    local onde = tableOrgue(TAILLE)
    local buf = tampon(floor(8.5 * TAUX))

    -- Amen : fa majeur puis do majeur, chaque note en 8' et en 4'.
    local accords = {
        { debut = 0.00, fin = 2.55, notes = { 174.61, 220.00, 261.63, 349.23 } },
        { debut = 2.45, fin = 6.00, notes = { 130.81, 196.00, 261.63, 329.63 } },
    }

    for _, acc in ipairs(accords) do
        local i0, i1 = floor(acc.debut * TAUX) + 1, floor(acc.fin * TAUX)
        local attaque, relache = floor(0.07 * TAUX), floor(0.40 * TAUX)

        for _, f in ipairs(acc.notes) do
            for _, jeu in ipairs({ { 1, 0.50, 1.0000 }, { 1, 0.50, 1.0012 }, { 2, 0.22, 1.0 } }) do
                local pas = f * jeu[1] * jeu[3] * TAILLE / TAUX
                local phase = random() * TAILLE
                for i = i0, math.min(#buf, i1 + relache) do
                    local env
                    if i < i0 + attaque then env = (i - i0) / attaque
                    elseif i > i1 then env = 1 - (i - i1) / relache
                    else env = 1 end

                    local p = floor(phase)
                    local fr = phase - p
                    local a, b = onde[p % TAILLE], onde[(p + 1) % TAILLE]
                    buf[i] = buf[i] + (a + (b - a) * fr) * env * jeu[2]

                    phase = phase + pas
                    if phase >= TAILLE then phase = phase - TAILLE end
                    if i % 8192 == 0 then pause() end
                end
            end
        end
    end

    reverbe(buf, 0.40, 0.86, 0.40)
    fondus(buf, 0.01, 1.2)
    normaliser(buf, 0.80)
    return buf
end

SONS.Instruments = {
    cloche    = synthCloche,
    clochette = synthClochette,
    orgue     = synthOrgue,
}

--[[---------------------------------------------------------------------------
    ÉCRITURE WAV (PCM 16 bits, mono)
-----------------------------------------------------------------------------]]

local char, concat = string.char, table.concat

local function u32(v)
    return char(v % 256, floor(v / 256) % 256, floor(v / 65536) % 256, floor(v / 16777216) % 256)
end
local function u16(v) return char(v % 256, floor(v / 256) % 256) end

function SONS.EncoderWav(buf)
    local n = #buf
    local morceaux, octets = {}, {}

    for i = 1, n do
        local v = floor(math.Clamp(buf[i], -1, 1) * 32767 + 0.5)
        if v < 0 then v = v + 65536 end
        octets[#octets + 1] = v % 256
        octets[#octets + 1] = floor(v / 256)
        if #octets >= 4096 then
            morceaux[#morceaux + 1] = char(unpack(octets))
            octets = {}
            pause()
        end
    end
    if #octets > 0 then morceaux[#morceaux + 1] = char(unpack(octets)) end

    local data = concat(morceaux)
    return concat({
        "RIFF", u32(36 + #data), "WAVE",
        "fmt ", u32(16), u16(1), u16(1), u32(TAUX), u32(TAUX * 2), u16(2), u16(16),
        "data", u32(#data), data,
    })
end

local function chemin(nom)
    return DOSSIER .. "/" .. nom .. "_v" .. VERSION .. ".wav"
end

--[[---------------------------------------------------------------------------
    PRÉPARATION EN TÂCHE DE FOND
-----------------------------------------------------------------------------]]

local file_attente = {}
local tache

local function fabriquer(nom)
    local buf = SONS.Instruments[nom]()
    local wav = SONS.EncoderWav(buf)
    file.CreateDir(DOSSIER)
    file.Write(chemin(nom), wav)
    SONS.prets[nom] = "data/" .. chemin(nom)
end

-- Prépare `nom`. `tout_de_suite` : calcul immédiat (un son demandé avant la
-- fin de la tâche de fond ; saccade unique, acceptable).
function SONS.Preparer(nom, tout_de_suite)
    if SONS.prets[nom] or not SONS.Instruments[nom] then return end

    if file.Exists(chemin(nom), "DATA") then
        SONS.prets[nom] = "data/" .. chemin(nom)
        return
    end

    if tout_de_suite then
        local ancien = pause
        pause = function() end
        fabriquer(nom)
        pause = ancien
        return
    end

    for _, n in ipairs(file_attente) do if n == nom then return end end
    file_attente[#file_attente + 1] = nom
end

-- Au plus 3 ms de calcul par image.
hook.Add("Think", "LBDH_Clerge_Sons", function()
    if not tache then
        local nom = table.remove(file_attente, 1)
        if not nom then return end
        if SONS.prets[nom] then return end
        tache = coroutine.create(function() fabriquer(nom) end)
    end

    local debut = SysTime()
    pause = function()
        if SysTime() - debut > 0.003 then coroutine.yield() end
    end

    local ok, err = coroutine.resume(tache)
    if not ok then
        ErrorNoHalt("[LBDH Clergé] synthèse : " .. tostring(err) .. "\n")
        tache = nil
    elseif coroutine.status(tache) == "dead" then
        tache = nil
    end

    pause = function() end
end)

hook.Add("InitPostEntity", "LBDH_Clerge_Sons", function()
    timer.Simple(8, function()
        for nom in pairs(SONS.Instruments) do SONS.Preparer(nom) end
    end)
end)

--[[---------------------------------------------------------------------------
    LECTURE
    ---------------------------------------------------------------------------
    Un canal BASS sans référence Lua est ramassé par le ramasse-miettes et se
    tait au milieu du son : on garde chaque canal jusqu'à sa fin.
-----------------------------------------------------------------------------]]

--[[---------------------------------------------------------------------------
    ENREGISTREMENTS (pack Workshop Military Stuff 1)
    ---------------------------------------------------------------------------
    Vraies cloches (BigSoundBank, CC0) dans sound/lbdh_clerge/. Tant que le pack
    n'est pas installé chez le joueur, chaque enregistrement retombe sur la
    synthèse ci-dessus (`false` = pas d'équivalent : on se tait).
-----------------------------------------------------------------------------]]

local REPLIS = {
    cloche_moyenne = "cloche", cloche_grave = "cloche", volee = false, volee_une = false,
    clochette = "clochette", clochettes = "clochette",
}
SONS.existe = {}

function SONS.Fichier(nom)
    if SONS.existe[nom] == nil then
        SONS.existe[nom] = file.Exists("sound/lbdh_clerge/" .. nom .. ".ogg", "GAME")
    end
    return SONS.existe[nom] and ("sound/lbdh_clerge/" .. nom .. ".ogg") or nil
end

-- Le joueur a-t-il les vraies cloches ?
function SONS.Reels()
    return SONS.Fichier("cloche_moyenne") ~= nil
end

-- `pos` nil = son non spatialisé. `hauteur` : vitesse de lecture (0.75 = plus grave).
function SONS.Jouer(nom, pos, volume, hauteur, portee)
    local fichier = REPLIS[nom] ~= nil and SONS.Fichier(nom)
    if not fichier then
        if REPLIS[nom] == false then return end
        nom = REPLIS[nom] or nom
        SONS.Preparer(nom, true)
        fichier = SONS.prets[nom]
    end
    if not fichier then return end

    sound.PlayFile(fichier, pos and "3d mono" or "mono", function(canal)
        if not IsValid(canal) then return end

        if pos then
            canal:SetPos(pos)
            canal:Set3DFadeDistance(portee or 600, 1000000)
        end
        canal:SetVolume(math.Clamp(volume or 1, 0, 1))
        if hauteur and hauteur ~= 1 then canal:SetPlaybackRate(hauteur) end
        canal:Play()

        SONS.canaux[canal] = RealTime() + canal:GetLength() / (hauteur or 1) + 1
    end)
end

--[[---------------------------------------------------------------------------
    VOIX DU PRÊTRE (répliques enregistrées, sh_voix.lua)
    ---------------------------------------------------------------------------
    La voix part de la bouche de l'orateur et le suit s'il marche. Une seule
    réplique à la fois par orateur.
-----------------------------------------------------------------------------]]

SONS.voix = SONS.voix or {} -- [orateur] = canal

function SONS.TaireVoix(ent)
    local canal = SONS.voix[ent]
    if IsValid(canal) then canal:Stop() end
    SONS.voix[ent] = nil
end

function SONS.Voix(ent, id, lieu)
    if not IsValid(ent) then return end
    local variante = L.VoixVariante(id, lieu)
    if not variante then return end
    local chemin = "sound/lbdh_clerge/voix/" .. variante .. "/" .. id .. ".ogg"
    if not file.Exists(chemin, "GAME") then return end -- pack pas encore installé : sous-titres seuls

    SONS.TaireVoix(ent)
    sound.PlayFile(chemin, "3d mono", function(canal)
        if not IsValid(canal) or not IsValid(ent) then return end
        canal:SetPos(ent:EyePos())
        canal:Set3DFadeDistance(180, 1000000)
        canal:SetVolume(1)
        canal:Play()
        SONS.voix[ent] = canal
        SONS.canaux[canal] = RealTime() + canal:GetLength() + 1
    end)
end

hook.Add("Think", "LBDH_Clerge_VoixSuit", function()
    for ent, canal in pairs(SONS.voix) do
        if not IsValid(canal) or not IsValid(ent) or canal:GetState() == GMOD_CHANNEL_STOPPED then
            SONS.voix[ent] = nil
        else
            canal:SetPos(ent:EyePos())
        end
    end
end)

timer.Create("LBDH_Clerge_SonsMenage", 5, 0, function()
    local now = RealTime()
    for canal, fin in pairs(SONS.canaux) do
        if fin < now or not IsValid(canal) then SONS.canaux[canal] = nil end
    end
end)

-- Réception d'un son à jouer (sv_core.lua : L.Son).
local AUTORISES = { cloche = true, clochette = true, clochette3 = true, orgue = true }

net.Receive("lbdh_clerge_son", function()
    local nom = net.ReadString()
    local pos = net.ReadVector()
    local volume = net.ReadFloat()
    if not AUTORISES[nom] then return end

    if nom == "clochette3" and SONS.Fichier("clochettes") then
        SONS.Jouer("clochettes", pos, volume, 1, 450)
    elseif nom == "clochette3" then
        for i = 0, 2 do
            timer.Simple(i * 1.15, function() SONS.Jouer("clochette", pos, volume, 1 + (math.random() - 0.5) * 0.04, 350) end)
        end
    else
        SONS.Jouer(nom, pos, volume, 1, nom == "orgue" and 700 or 500)
    end
end)

