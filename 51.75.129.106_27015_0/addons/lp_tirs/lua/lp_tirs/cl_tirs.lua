-- oink.industries
-- lua source: addons/lp_tirs/lua/lp_tirs/cl_tirs.lua
--[[-------------------------------------------------------------------------
    lp_tirs : client — écho réaliste des tirs (reprise optimisée de Dynamic Weapon Reverb V3)
    Même rendu que DWR : intérieur / extérieur, proche / lointain, occlusion (étouffé derrière les murs), retard dû à
    la vitesse du son, claquement des balles qui passent près, écho des explosions.
    Optimisations par rapport à DWR (traces par tir entendu) :
      - « dehors ? » mis en cache (grille de 128 u pour la source, 0,5 s pour l'oreille) : DWR refaisait 20 traces par tir ;
      - occlusion : 8 rayons (qualité 1) au lieu de 32, directions précalculées, seulement si le tir n'est pas en vue directe ;
      - au plus Config.MaxParSeconde échos par seconde (fusillade : les échos en trop sont fondus dans la masse) ;
      - liste des sons indexée (DWR parcourait 205 chemins à chaque tir), convars lues une fois ;
      - claquement : test de distance à la trajectoire AVANT toute trace.
    Convars du joueur : lp_tirs 0/1, lp_tirs_volume 0-100, lp_tirs_qualite 0-2 (0 = pas d'occlusion).
---------------------------------------------------------------------------]]
local T = LPTirs
local cfg = T.Config

local cvActif   = CreateClientConVar("lp_tirs", "1", true, false, "Écho des tirs (0/1)", 0, 1)
local cvVolume  = CreateClientConVar("lp_tirs_volume", "100", true, false, "Volume de l'écho des tirs (0-100)", 0, 100)
local cvQualite = CreateClientConVar("lp_tirs_qualite", tostring(cfg.QualiteDefaut or 1), true, false,
    "Qualité de l'écho des tirs : 0 = rapide (pas d'occlusion), 1 = normale, 2 = élevée", 0, 2)

local U2M = 0.01905                         -- unités → mètres
local MASQUE = bit.bor(CONTENTS_WINDOW, CONTENTS_SOLID, CONTENTS_AREAPORTAL, CONTENTS_MONSTERCLIP, CONTENTS_CURRENT_0)
local TraceLine = util.TraceLine
local trIn = { mask = MASQUE }
local function trace(a, b)
    trIn.start, trIn.endpos = a, b
    return TraceLine(trIn)
end

---------------------------------------------------------------- sons
local function son(cat)
    local l = T.Sons[cat]
    if not l then return nil end
    return string.format("lp_tirs/%03d.mp3", l[math.random(#l)])
end

---------------------------------------------------------------- dehors ? (5 points : DWR)
local HAUT = Vector(0, 0, 32768)
local DECALAGES = { Vector(0, 0, 0), Vector(120, 0, 0), Vector(0, 120, 0), Vector(-120, 0, 0), Vector(0, -120, 0) }
local function dehorsCalcul(pos)
    for _, d in ipairs(DECALAGES) do
        local depart = pos + d
        local tr = trace(depart, depart + HAUT)
        if tr.HitSky then
            local retour = trace(tr.StartPos, pos)
            if not retour.StartSolid and retour.HitPos == pos then return true end
        end
    end
    return false
end

local cacheDehors, nbCache = {}, 0
local function dehorsSource(pos)
    local cle = math.floor(pos.x / 128) .. "," .. math.floor(pos.y / 128) .. "," .. math.floor(pos.z / 128)
    local r = cacheDehors[cle]
    if r == nil then
        if nbCache >= 2048 then cacheDehors, nbCache = {}, 0 end
        r = dehorsCalcul(pos)
        cacheDehors[cle] = r
        nbCache = nbCache + 1
    end
    return r
end

local oreilleDehors, oreillePos, oreilleT = false, Vector(1e9, 0, 0), 0
local function dehorsOreille(pos)
    local t = RealTime()
    if t - oreilleT > 0.5 or pos:DistToSqr(oreillePos) > 1024 then
        oreilleDehors, oreillePos, oreilleT = dehorsCalcul(pos), pos, t
    end
    return oreilleDehors
end

local function oreille()
    local lp = LocalPlayer()
    local vue = lp:GetViewEntity()
    if IsValid(vue) and vue ~= lp then return vue:GetPos() end
    return lp:EyePos()
end

---------------------------------------------------------------- occlusion (part des rayons qui ne retrouvent pas la source)
local directions = {}
local function directionsPour(n)
    if directions[n] then return directions[n] end
    local l, or_ = {}, math.pi * (3 - math.sqrt(5))     -- sphère de Fibonacci : directions régulières
    for i = 0, n - 1 do
        local y = 1 - (i / math.max(n - 1, 1)) * 2
        local r = math.sqrt(1 - y * y)
        local a = or_ * i
        l[#l + 1] = Vector(math.cos(a) * r, math.sin(a) * r, y) * 8192
    end
    directions[n] = l
    return l
end
local MONTE = Vector(0, 0, 10)
local function occlusion(ore, src, n)
    if n <= 0 then return 1 end
    local a, b = ore + MONTE, src + MONTE
    local rates = 0
    for _, d in ipairs(directionsPour(n)) do
        local t1 = trace(a, a + d)
        local t2 = trace(t1.HitPos, b)
        if t2.HitPos:DistToSqr(b) > 4 then rates = rates + 1 end
    end
    return rates / n
end

---------------------------------------------------------------- budget (échos par seconde)
local jetons, jetonsT = cfg.MaxParSeconde, 0
local function budget()
    local t = RealTime()
    jetons = math.min(cfg.MaxParSeconde, jetons + (t - jetonsT) * cfg.MaxParSeconde)
    jetonsT = t
    if jetons < 1 then return false end
    jetons = jetons - 1
    return true
end

---------------------------------------------------------------- écho
local SND_FLAGS = SND_DO_NOT_OVERWRITE_EXISTING_ON_CHANNEL
function T.Echo(src, typ, silencieux)
    if not cvActif:GetBool() or not budget() then return end
    local nom = T.Noms[typ] or "other"
    local ore = oreille()
    local distU = ore:Distance(src)
    local dist = distU * U2M
    local dehorsS, dehorsO = dehorsSource(src), dehorsOreille(ore)
    local lieu = dehorsS and "outdoors" or "indoors"
    local loin = distU > cfg.SeuilLointain and "distant" or "close"

    local volume = silencieux and 0.25 or 1
    local dsp, occ = 0, 0
    if trace(ore, src).HitPos:DistToSqr(src) > 4 then                       -- pas en vue directe (tolérance 2 u, comme DWR)
        occ = occlusion(ore, src, cfg.Rayons[cvQualite:GetInt()] or 8)
        if (not dehorsS or not dehorsO) and occ >= 1 then dsp = 30 end      -- passe-bas : derrière les murs
        volume = volume * (1 - math.Clamp(occ - 0.5, 0, 0.5))
    end
    if loin == "close" then
        volume = volume * math.Clamp(5000 / (dist * dist), 0, 1)
    else
        volume = volume * math.Clamp(10000 / (dist * dist), 0, 1) * (dehorsS and 2 or 0.5)
    end
    volume = volume * cvVolume:GetFloat() / 100
    if volume < 0.01 then return end

    local file = { son(nom .. "/" .. lieu .. "/" .. loin) }
    if dehorsO and not dehorsS and occ < 1 then                              -- tir dedans, entendu dehors : deux échos
        file[2] = son(nom .. "/outdoors/" .. loin)
    end
    local pitch = math.random(94, 107)
    local delai = (cfg.VitesseSon or 0) > 0 and dist / cfg.VitesseSon or 0
    timer.Simple(delai, function()
        for _, chemin in ipairs(file) do
            local mult = 1
            if #file > 1 then mult = string.find(chemin, "/indoors/", 1, true) and 0.75 or 1.75 end
            EmitSound(chemin, ore, -2, CHAN_AUTO, math.min(volume / #file * mult, 1), 0, SND_FLAGS, pitch, dsp)
        end
    end)
end

---------------------------------------------------------------- claquement d'une balle qui passe près
local function claquement(src, dir, dispersion)
    if not cfg.Claquements then return end
    local ore = oreille()
    local d = dir
    if dispersion > 0 then
        local ang = dir:Angle()
        local r, th = math.Rand(0, 1), math.Rand(0, 2 * math.pi)
        d = dir + ang:Right() * dispersion * r * math.sin(th) + ang:Up() * dispersion * r * math.cos(th)
    end
    local fin = src + d * 56756
    local distLigne, point = util.DistanceToLine(src, fin, ore)
    if distLigne > cfg.DistanceClaquement then return end                     -- aucune trace si la balle passe loin
    local traj = trace(src, fin)
    if traj.HitPos:DistToSqr(src) < point:DistToSqr(src) then return end      -- la balle s'arrête avant
    local cat = src:Distance(ore) > cfg.SeuilLointain and "bulletcracks/distant" or "bulletcracks/close"
    local chemin = son(cat)
    if not chemin then return end
    local dsp = (trace(ore, point).HitPos:DistToSqr(point) > 4) and 30 or 0
    local delai = src:Distance(point) * U2M / 900                             -- ≈ 900 m/s
    timer.Simple(delai, function()
        EmitSound(")" .. chemin, point, -1, CHAN_AUTO, cvVolume:GetFloat() / 100, 140, SND_FLAGS, math.random(94, 107), dsp)
    end)
end

---------------------------------------------------------------- tirs des autres (serveur)
net.Receive("LPTirs.Tir", function()
    local src = net.ReadVector()
    local dir = net.ReadNormal()
    local dispersion = net.ReadFloat()
    local typ = net.ReadUInt(3)
    local sil = net.ReadBool()
    net.ReadUInt(13)                                -- tireur (réservé)
    if not cvActif:GetBool() then return end
    claquement(src, dir, dispersion)
    T.Echo(src, typ, sil)
end)

---------------------------------------------------------------- ses propres tirs (chargeur qui baisse, comme DWR)
local dernierChargeur, derniereArme = 0, NULL
hook.Add("Think", "LPTirs.MesTirs", function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then derniereArme = NULL return end
    local c = wep:Clip1()
    if wep == derniereArme and c < dernierChargeur and c >= 0 and cfg.Active and not cfg.Exclues[wep:GetClass()] then
        T.Echo(ply:GetShootPos(), T.TypeArme(wep), T.Silencieux(wep))
    end
    dernierChargeur, derniereArme = c, wep
end)

---------------------------------------------------------------- explosions
hook.Add("EntityEmitSound", "LPTirs.Explosions", function(data)
    if not cfg.Explosions then return end
    local nom = data.SoundName
    if not nom or string.byte(nom, 1) ~= 94 or not string.find(nom, "explo", 1, true) then return end   -- 94 = « ^ »
    local pos = data.Pos or (IsValid(data.Entity) and data.Entity:GetPos())
    if pos then T.Echo(pos, T.Indice.explosions, false) end
end)

---------------------------------------------------------------- préchargement étalé (évite un à-coup au premier tir)
hook.Add("Initialize", "LPTirs.Precache", function()
    if dwr_supportedAmmoTypes then
        MsgC(Color(230, 120, 80), "[lp_tirs] Dynamic Weapon Reverb est aussi installé : les échos seront joués en double. Retire-le.\n")
    end
    local i = 0
    timer.Create("LPTirs.Precache", 0.1, 0, function()
        for _ = 1, 4 do
            i = i + 1
            if i > (T.NbFichiers or 0) then timer.Remove("LPTirs.Precache") return end
            util.PrecacheSound(string.format("lp_tirs/%03d.mp3", i))
        end
    end)
end)

---------------------------------------------------------------- réglages (menu Q > Options > Liberty Paris)
hook.Add("PopulateToolMenu", "LPTirs", function()
    spawnmenu.AddToolMenuOption("Options", "Liberty Paris", "LPTirs", "Écho des tirs", "", "", function(p)
        p:CheckBox("Activer l'écho des tirs", "lp_tirs")
        p:NumSlider("Volume", "lp_tirs_volume", 0, 100, 0)
        p:NumSlider("Qualité (0 rapide · 2 élevée)", "lp_tirs_qualite", 0, 2, 0)
    end)
end)

