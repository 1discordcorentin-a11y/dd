-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_monde_interieur.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LE MONDE INTERIEUR (21/12/2026). Demande d'un joueur relayée par Slayn : des pas « plus forts et avec un echo genre
-- comme dans une grotte, et genre sur l'eau aussi comme quand Naruto il est en discussion avec Kurama ». Slayn, pour la
-- salle du démon (lot sd2 du Mapping) : « il faudrait dev un truc vraiment propre là-dedans. Très immersif ».
--
-- Dans une ZONE (la salle du démon) ou pendant une SOURCE posée par du code (une illusion), le joueur local :
--   - entend tout en écho de grande caverne (preset moteur 25, « CAVERN L » de scripts/dsp_presets.txt : retard de
--     300 ms qui se répète, filtré) ;
--   - marche dans l'eau : chaque pas est un vrai pas dans l'eau (wade1-8 + slosh1-4, enregistrements de l'article 8),
--     plus fort, et il fait des cercles d'eau à ses pieds (anneaux de base de HL2, particle_ring_blur) ;
--   - dans la salle seulement : un fond sonore de grande salle souterraine et des gouttes (enregistrements de HL2) et une
--     lumière plus sourde (effet d'écran « monde_interieur » du catalogue ARK_FX).
-- Les autres joueurs de la salle entendent aussi ces pas (chaque client joue ceux de tous), et leurs cercles se voient.
--
-- Rien ne tourne hors de la zone : un test de position toutes les 0,25 s chez le client ; les crochets de suivi et de
-- dessin ne sont posés que dedans, et retirés à la sortie. Les pas passent par GAMEMODE:PlayerFootstep de
-- sh_ark_sons_pas.lua : les crochets qui coupent les pas (invisibles, golems...) gardent le dernier mot.
--
-- `ark_monde_interieur 0` (serveur) coupe tout, sans redémarrer. `ark_monde_interieur_effets 0` (client) coupe chez soi.
--
-- API (client) pour une illusion : ARK_MI.Pousser(cle, { teinte, ambiance, cercles }) puis ARK_MI.Retirer(cle). Sans
-- option, l'illusion n'a que le son (echo, pas dans l'eau) : sa vision reste maitresse de l'image.

ARK_MI = ARK_MI or {}
local MI = ARK_MI

local cvActif = CreateConVar("ark_monde_interieur", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "1 = salle du demon et illusions : echo, pas dans l'eau, cercles, ambiance ; 0 = coupe", 0, 1)
-- Caches locaux en tete : tout le fichier les utilise (verif_local_trop_tard).
local CurTime, IsValid, LocalPlayer, Vector = CurTime, IsValid, LocalPlayer, Vector


-- ── LES ZONES ──────────────────────────────────────────────────────────────────────────────────────────────────
-- Salle du démon (lot sd2, 14/12) : intérieur x 9 792..12 864, y 3 584..6 656, sol 6 912, eau jusqu'à 6 924,
-- plafond 8 256. Les deux côtés de la grille (joueurs et démon) sont dans la zone.
MI.SALLE = MI.SALLE or {
    nom = "salle_demon",
    mn = Vector(9792, 3584, 6880), mx = Vector(12864, 6656, 8256),
    eau = 6924,
}
MI.Zones = MI.Zones or {}
MI.Zones.rp_arkaia_v2 = MI.Zones.rp_arkaia_v2 or { MI.SALLE }

local zonesCarte
local function Zones()
    if zonesCarte == nil then zonesCarte = MI.Zones[game.GetMap()] or false end
    return zonesCarte
end
function MI.ReinitZones() zonesCarte = nil end

--- La zone qui contient cette position, ou nil.
function MI.ZoneDe(pos)
    local zs = Zones()
    if not zs then return end
    for i = 1, #zs do
        local z = zs[i]
        if pos:WithinAABox(z.mn, z.mx) then return z end
    end
end

-- ── LES PAS ────────────────────────────────────────────────────────────────────────────────────────────────────
local WADE_N = 8
local ECHO_PROCHE = 700 * 700        -- au-dela, les pas des autres n'ont pas de retours d'echo (canaux, CPU)

local cvEffetsPas

local function Echo(ply, son, hauteur, vol, delai)
    timer.Simple(delai, function()
        if IsValid(ply) then ply:EmitSound(son, 75, hauteur, vol, CHAN_AUTO) end
    end)
end

--- Appelé par GAMEMODE:PlayerFootstep (sh_ark_sons_pas.lua). Vrai = le pas est joué ici, celui du moteur est coupé.
--- CLIENT SEULEMENT : GMod joue chez chaque client les pas de tous les joueurs (le bot du banc le montre, et
--- cl_sub_invisibilite.lua s'en sert) ; un son du serveur s'y ajouterait en double.
--- Banc du 21/12 (même pas, mesuré) : sous l'écho du moteur (dsp_player 25) un pas perd 12 dB et ses aigus ; le
--- préfixe « # » le fait passer à côté du DSP. Le pas joue donc net (« # »), puis le même dans l'écho, puis deux retours
--- du même enregistrement (0,27 s net, 0,56 s dans l'écho) : la queue passe de 0,6 à 1,1 s. Aucun son fabriqué.
function MI.Pas(ply, pos, foot)
    if SERVER or not cvActif:GetBool() or not IsValid(ply) then return end
    local lp = LocalPlayer()
    local moi = ply == lp
    local zone
    if moi then
        if not MI.Actif then return end
        zone = MI.zone
        -- le pas est rejoue a chaque re-prediction : un seul son (le moteur est deja coupe par le vrai renvoye)
        if not IsFirstTimePredicted() then return true end
    else
        cvEffetsPas = cvEffetsPas or GetConVar("ark_monde_interieur_effets")    -- declaree plus bas (client)
        if not cvEffetsPas or not cvEffetsPas:GetBool() then return end
        zone = MI.ZoneDe(ply:GetPos())
        if not zone then return end
    end
    local v = ply:GetVelocity()
    local vit = math.sqrt(v.x * v.x + v.y * v.y)
    -- 21/12 banc : a 1 / 0,8 puis 0,75 / 0,6 les couches (net + echo + retours + un autre joueur proche) saturaient
    -- en course ; 0,55 / 0,45 gardent de la marge et restent au-dessus du pas du moteur dans l'eau (0,2 a la marche)
    local vol = ply:Crouching() and 0.28 or (vit > 240 and 0.55 or 0.45)
    local son = "player/footsteps/wade" .. math.random(1, WADE_N) .. ".wav"
    local h = math.random(95, 104)
    -- un vrai pas dans l'eau, plus fort qu'au dehors (niveau 80 dB : la salle entiere l'entend)
    ply:EmitSound("#" .. son, 80, h, vol, CHAN_BODY)
    ply:EmitSound(son, 80, h, vol, CHAN_AUTO)
    if moi or lp:GetPos():DistToSqr(ply:GetPos()) < ECHO_PROCHE then
        Echo(ply, "#" .. son, h - 5, vol * 0.35, 0.27)
        Echo(ply, son, h - 9, vol * 0.9, 0.56)
    end
    -- les cercles des autres viennent du suivi (Suivre), qui voit aussi ceux dont le pas n'est pas joue ici
    if moi and MI.Onde and (zone or MI.CerclesSources()) then
        MI.Onde(ply, foot == 1 and 1 or -1, vit > 240 and 1.15 or 1, zone)
    end
    return true
end

-- ── SERVEUR : RIEN ────────────────────────────────────────────────────────────────────────────────────────────
-- 21/12 : le vent (arkaia26.wind) vu dans la salle n'est qu'un leurre de la BSP du Workshop ; la map du serveur
-- (NON_PROTEGE, 9 022 entites) n'a dans la salle que ses deux ambiances de grotte. Rien a eteindre.
if SERVER then
    return
end

-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
-- CLIENT
-- ════════════════════════════════════════════════════════════════════════════════════════════════════════════════
local cvEffets = CreateClientConVar("ark_monde_interieur_effets", "1", true, false,
    "1 = echo, cercles et ambiance dans la salle du demon et les illusions ; 0 = coupe chez moi", 0, 1)

local DSP = 25                       -- CAVERN L
local TEINTE = "monde_interieur"     -- ARK_FX.Presets
local SON_FOND = "ambient/atmosphere/underground_hall_loop1.wav"
local VOL_FOND = 0.2           -- 21/12 banc : a 0.45 (+ l'echo) le fond couvrait les pas et leurs echos
local GOUTTES = { "ambient/water/drip1.wav", "ambient/water/drip2.wav", "ambient/water/drip3.wav", "ambient/water/drip4.wav" }

local sqrt, random, min = math.sqrt, math.random, math.min

MI.sources = MI.sources or {}       -- cle -> options (illusions)

--- Une illusion en cours veut-elle des cercles a nos pieds ?
function MI.CerclesSources()
    for _, o in pairs(MI.sources) do if o.cercles then return true end end
    return false
end
MI.Actif = false

local fond                           -- CSoundPatch du fond sonore
local prochaineGoutte = 0
local options = { teinte = true, ambiance = true }

local function DspJoueur()
    local cv = GetConVar("dsp_player")
    return cv and cv:GetInt() or -1
end

-- ── LES CERCLES D'EAU ──────────────────────────────────────────────────────────────────────────────────────────
local matAnneau = CreateMaterial("ark_mi_anneau", "UnlitGeneric", {
    ["$basetexture"] = "particle/particle_ring_blur", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
    ["$additive"] = "1", ["$nocull"] = "1",
})

local ONDES_MAX = 48
local ondes, nOndes = {}, 0          -- { pos, t0, force, taille }
local HAUT = Vector(0, 0, 1)
local DUREE = 1.9                    -- vie d'un anneau
local DECALAGE = 0.2                 -- entre deux anneaux concentriques
local ANNEAUX = 3
local couleur = Color(255, 240, 196, 255)
local dessinPose = false

local function Dessiner(bDepth, bSkybox)
    if bDepth or bSkybox then return end
    local now = CurTime()
    local i = 1
    while i <= nOndes do
        local o = ondes[i]
        local age = now - o.t0
        if age > DUREE + DECALAGE * (ANNEAUX - 1) then
            ondes[i] = ondes[nOndes]
            ondes[nOndes] = nil
            nOndes = nOndes - 1
        else
            i = i + 1
        end
    end
    if nOndes == 0 then
        if not MI.Actif then hook.Remove("PostDrawTranslucentRenderables", "ARK_MI_Ondes") dessinPose = false end
        return
    end
    -- 21/12 banc : le sillage (effects/splashwake3) faisait une tache grise texturee sous le pied ; les anneaux seuls
    -- collent a l'image de reference
    -- les anneaux : trois cercles qui s'écartent l'un après l'autre et s'éteignent
    render.SetMaterial(matAnneau)
    for k = 1, nOndes do
        local o = ondes[k]
        for n = 0, ANNEAUX - 1 do
            local a = now - o.t0 - n * DECALAGE
            if a > 0 and a < DUREE then
                local x = a / DUREE
                local e = 1 - (1 - x) * (1 - x)                 -- s'écarte vite puis ralentit
                local s = o.taille * (14 + 150 * e)
                couleur.a = 150 * o.force * (1 - x) ^ 1.6 * (n == 0 and 1 or (n == 1 and 0.7 or 0.45))
                render.DrawQuadEasy(o.pos, HAUT, s, s, couleur, 0)
            end
        end
    end
end

--- Un cercle d'eau aux pieds de `ply`. `cote` : -1 / 1 (pied gauche / droit), `force` et `taille` ~1.
function MI.Onde(ply, cote, force, zone, taille)
    if not cvEffets:GetBool() then return end
    local p = ply:GetPos()
    local z
    if zone and zone.eau then
        if math.abs(p.z - zone.eau) > 28 then return end    -- debout sur autre chose que le fond de l'eau
        z = zone.eau + 0.4
    else
        z = p.z + 0.6
    end
    if cote and cote ~= 0 then
        local r = Angle(0, ply:EyeAngles().y - 90, 0):Forward()
        p = p + r * (5 * cote)
    end
    if nOndes >= ONDES_MAX then
        -- la plus vieille laisse sa place
        local vieux, iv = math.huge, 1
        for k = 1, nOndes do if ondes[k].t0 < vieux then vieux, iv = ondes[k].t0, k end end
        ondes[iv] = ondes[nOndes]
        ondes[nOndes] = nil
        nOndes = nOndes - 1
    end
    nOndes = nOndes + 1
    ondes[nOndes] = { pos = Vector(p.x, p.y, z), t0 = CurTime(), force = force or 1, taille = taille or 1, rot = random(0, 359) }
    if not dessinPose then
        hook.Add("PostDrawTranslucentRenderables", "ARK_MI_Ondes", Dessiner)
        dessinPose = true
    end
end

-- ── LE SUIVI DES JOUEURS (posé seulement quand le joueur local est dedans) ─────────────────────────────────────
-- Cercles des AUTRES joueurs de la salle (leurs pas ne passent pas par notre client), et pour tous : le cercle
-- lent de celui qui reste immobile (comme sur l'image de référence) et la grande onde de la réception d'un saut.
local suivi = setmetatable({}, { __mode = "k" })
local prochainSuivi = 0

local function Suivre()
    local now = CurTime()
    if now < prochainSuivi then return end
    local dt = 0.05
    prochainSuivi = now + dt
    local lp = LocalPlayer()
    for _, p in ipairs(player.GetAll()) do
        -- zone : la salle (eau à hauteur connue) ; false : une illusion du joueur local (le sol sous ses pieds) ;
        -- nil : rien à faire pour ce joueur (les illusions des autres ne se voient pas)
        local zone
        if p == lp then
            zone = MI.zone
            if zone == nil and MI.CerclesSources() then zone = false end
        else
            zone = MI.ZoneDe(p:GetPos())
        end
        if zone ~= nil and p:Alive() then
            local s = suivi[p]
            local pos = p:GetPos()
            if not s then
                s = { x = pos.x, y = pos.y, d = 0, sol = p:OnGround(), idle = now + random() * 2, pied = 1 }
                suivi[p] = s
            end
            local dx, dy = pos.x - s.x, pos.y - s.y
            local pas = sqrt(dx * dx + dy * dy)
            local vit = pas / dt
            s.x, s.y = pos.x, pos.y
            local sol = p:OnGround()
            local z = zone or nil            -- false -> nil : cercle posé sur le sol du joueur
            if sol and not s.sol then
                MI.Onde(p, 0, 1.35, z, 1.5)                  -- réception d'un saut
                if p ~= lp then s.d = 0 end
            elseif sol then
                if vit < 12 then
                    if now > s.idle then
                        s.idle = now + 2.4 + random() * 1.2
                        MI.Onde(p, 0, 0.45, z, 0.8)
                    end
                elseif p ~= lp and vit < 700 then
                    s.d = s.d + pas
                    if s.d >= (vit > 240 and 105 or 68) then
                        s.d = 0
                        s.pied = -s.pied
                        MI.Onde(p, s.pied, vit > 240 and 1.15 or 1, z)
                    end
                    s.idle = now + 1.6
                else
                    s.idle = now + 1.6
                end
            end
            s.sol = sol
        end
    end
end

-- ── ENTRER, SORTIR ─────────────────────────────────────────────────────────────────────────────────────────────
local function Entrer(zone)
    local lp = LocalPlayer()
    MI.Actif = true
    MI.zone = zone
    options.teinte = zone ~= nil
    options.ambiance = zone ~= nil
    for _, o in pairs(MI.sources) do
        if o.teinte then options.teinte = true end
        if o.ambiance then options.ambiance = true end
    end
    lp:SetDSP(DSP, false)
    if options.teinte and ARK_FX and ARK_FX.JouerLocal then ARK_FX.JouerLocal(TEINTE, 1, 86400) end
    if options.ambiance then
        if not fond then fond = CreateSound(lp, SON_FOND) end
        if fond then
            fond:PlayEx(0, 100)
            fond:ChangeVolume(VOL_FOND, 2.5)
        end
        prochaineGoutte = CurTime() + 1.5
    end
    hook.Add("Think", "ARK_MI_Suivi", Suivre)
end

local function Sortir()
    MI.Actif = false
    MI.zone = nil
    local lp = LocalPlayer()
    if IsValid(lp) and DspJoueur() == DSP then lp:SetDSP(0, false) end
    if ARK_FX and ARK_FX.CouperLocal then ARK_FX.CouperLocal(TEINTE) end
    if fond then fond:FadeOut(1.5) end
    hook.Remove("Think", "ARK_MI_Suivi")
end

local function Gouttes(zone)
    local now = CurTime()
    if now < prochaineGoutte then return end
    prochaineGoutte = now + 3 + random() * 5
    local lp = LocalPlayer()
    local p = lp:GetPos()
    local a = random() * math.pi * 2
    local d = 250 + random() * 700
    local x = math.Clamp(p.x + math.cos(a) * d, zone.mn.x + 32, zone.mx.x - 32)
    local y = math.Clamp(p.y + math.sin(a) * d, zone.mn.y + 32, zone.mx.y - 32)
    sound.Play(GOUTTES[random(1, #GOUTTES)], Vector(x, y, zone.eau + 2), 70, random(88, 106), 0.55 + random() * 0.3)
end

timer.Create("ARK_MI_Zone", 0.25, 0, function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local zone
    if cvActif:GetBool() and cvEffets:GetBool() then zone = MI.ZoneDe(lp:GetPos()) end
    local dedans = zone ~= nil or (cvActif:GetBool() and cvEffets:GetBool() and next(MI.sources) ~= nil)
    if dedans and (not MI.Actif or MI.zone ~= zone) then
        Entrer(zone)
    elseif not dedans and MI.Actif then
        Sortir()
    end
    if not MI.Actif then return end
    -- un autre effet a remis le son à plat (fin d'un sort, réapparition) : on reprend la main ; un autre effet en
    -- cours (sous l'eau, sonde mentale...) garde la sienne
    if DspJoueur() == 0 then lp:SetDSP(DSP, false) end
    if options.teinte and ARK_FX and ARK_FX.PoidsDe and ARK_FX.PoidsDe(TEINTE) == 0 then ARK_FX.JouerLocal(TEINTE, 1, 86400) end
    if options.ambiance and MI.zone then Gouttes(MI.zone) end
end)

--- Une illusion (ou autre) met le joueur local dans le monde intérieur, sans zone : écho, pas dans l'eau, cercles.
--- opts.teinte / opts.ambiance : ajoutent la lumière sourde et le fond sonore de la salle.
function MI.Pousser(cle, opts)
    MI.sources[cle] = opts or {}
end
function MI.Retirer(cle)
    MI.sources[cle] = nil
end

-- Quitter le serveur dans la salle ne doit pas laisser l'écho au jeu suivant.
hook.Add("ShutDown", "ARK_MI", function()
    if MI.Actif then
        local lp = LocalPlayer()
        if IsValid(lp) then lp:SetDSP(0, true) end
    end
end)

