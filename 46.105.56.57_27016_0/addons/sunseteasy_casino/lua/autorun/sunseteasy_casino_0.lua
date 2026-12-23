-- oink.industries
-- lua source: addons/sunseteasy_casino/lua/autorun/sunseteasy_casino.lua
--[[
    Casino Sunset : une surcouche posée par-dessus l'ancien cinéma de rp_rockford_v2b (façade, étages, machines à sous, tables de jeu
    et accueil de l'hôtel). Les modèles sont fabriqués par _outils/casino et _outils/casino_accueil (hors addon). Modèles absents du serveur = rien n'est posé, le cinéma reste.
    - Les portes, sièges et distributeurs du cinéma sont cachés (le casino est ouvert), remis si le casino est retiré.
    - La roulette et le crash de l'addon opti_sunseteasyrp_casino sont encadrés dans le mur du fond de la grande allée.
    - Machines à sous, blackjack, roulette et poker se jouent : lua/sunseteasy_casino/ (sh_..._liste : places, sh_machines, sh_blackjack,
      sh_roulette et sh_poker : règles, sv_sieges : s'asseoir, cl_vue : caméra de près et gain animé).
    - Rien n'est écrit en base. Dans data/, seulement sunseteasy_casino_poker.txt : les jetons sur les tables de poker, rendus après un arrêt.
    Console serveur ou superadmin : casino_poser, casino_retirer
]]
AddCSLuaFile()

SunsetCasinoBati = SunsetCasinoBati or {}
local V = SunsetCasinoBati

V.Carte = "rp_rockford_v2b"
V.Pos = Vector(-1400, 1920, 544) -- ne pas changer : les modèles épousent le cinéma
V.Dossier = "models/sunseteasy/casino/"
V.Pieces = {
    { "casino_facade" },
    { "casino_haut" },
    { "casino_hall" },
    { "casino_salle" },
    { "casino_jeuxhall" },
    { "casino_jeuxsalle" },
    { "casino_jeuxtables" },
    { "casino_accueil" },
    { "casino_verre", classe = "sunseteasy_casino_verre" },
}
-- Les écrans de jeu du mur du fond (centre des cadres : _outils/casino/jeux.py, MUR)
V.Ecrans = {
    { "sunseteasyrp_roulette", Vector(-2092, 2522, 684) },
    { "sunseteasyrp_crash", Vector(-2092, 2342, 684) },
}
V.Echelle = .15
V.Liberations = V.Liberations or {} -- serveur : V.Liberations.nom = function() à appeler quand le casino est retiré
V.DessinsTables = V.DessinsTables or {} -- joueur : V.DessinsTables.nom = function() qui dessine le jeu sur les tables
-- Tout ce que le casino recouvre (pour lister ce qui se trouve déjà là)
V.Min, V.Max = Vector(-2410, 1090, 540), Vector(-640, 2790, 1780)

local function dans(p, x0, x1, y0, y1, z0, z1)
    local x, y = p.x, p.y
    if x <= x0 or x >= x1 or y <= y0 or y >= y1 then return false end
    local z = p.z
    return z > z0 and z < z1
end
-- "hall" (grande allée), "salon" (couloir), "salle" (grand escalier et plateau), ou nil dehors
function V.Piece(p)
    if dans(p, -2122, -960, 2176, 2688, 540, 900) then return "hall" end
    if dans(p, -1984, -1728, 1660, 2200, 540, 740) then return "salon" end
    if dans(p, -1728, -840, 1160, 2168, 540, 1152) then return "salle" end
end

-- Machines à sous jouables : règles et places (communes), puis serveur ou joueur
include("sunseteasy_casino/sh_machines_liste.lua")
include("sunseteasy_casino/sh_machines.lua")
include("sunseteasy_casino/sh_tables_liste.lua")
include("sunseteasy_casino/sh_tables.lua")
include("sunseteasy_casino/sh_blackjack.lua")
include("sunseteasy_casino/sh_roulette.lua")
include("sunseteasy_casino/sh_poker.lua")
if SERVER then
    for _, f in ipairs({ "cl_vue", "cl_machines", "cl_blackjack", "cl_roulette", "cl_poker" }) do AddCSLuaFile("sunseteasy_casino/" .. f .. ".lua") end
end

if CLIENT then
    -- Chaque morceau n'est dessiné que s'il peut se voir d'ici
    local PORTE = Vector(-950, 2432, 600)
    function V.Visible(zone)
        local oeil = EyePos()
        if SunsetHotel and SunsetHotel.Dedans and SunsetHotel.Dedans(oeil) then return false end -- dans les étages : aucune vue sur le casino
        local ici = V.Piece(oeil)
        if zone == "facade" then return not ici or ici == "hall" end
        if zone == "haut" then return not ici end
        if zone == "accueil" then return ici ~= nil end
        if zone == "salle" then return ici == "salle" or ici == "salon" or ici == "hall" and oeil.x < -1600 end
        if zone == "jeuxsalle" or zone == "jeuxtables" then return ici == "salle" or ici == "salon" and oeil.y < 2160 end
        if zone == "jeuxhall" then
            return ici == "hall" or ici == "salon" or ici == "salle" and oeil.x < -1500 and oeil.z < 800 or not ici and oeil.x > -1000 and oeil:DistToSqr(PORTE) < 1960000
        end
        return ici ~= nil or oeil.x > -1000 and oeil:DistToSqr(PORTE) < 4840000 -- hall et verre : aussi depuis la rue, à 2200 u de l'entrée
    end

    -- ------------------------------------------------------------ jour / nuit (la purge éteint le soleil de la map)
    local CHEMIN = "models/sunseteasy/casino/"
    local MOTIFS = { "creme_e", "granit_e", "ardoise_e", "gravier_e", "marbre_e", "marbre_r_e", "dome_e", "tapis_axe_e" }
    local nuit = false
    local function eclairage(n)
        nuit = n
        local s = n and "_n" or ""
        for _, m in ipairs(MOTIFS) do Material(CHEMIN .. m):SetTexture("$texture2", CHEMIN .. "lum_ext" .. s) end
        Material(CHEMIN .. "deco_e"):SetTexture("$basetexture", CHEMIN .. "deco_ext" .. s)
    end
    timer.Create("SunsetCasinoBati.Nuit", 2, 0, function()
        local n = GetGlobalBool("SPurge:Ambiance", false)
        if n ~= nuit and file.Exists("materials/" .. CHEMIN .. "lum_ext_n.vtf", "GAME") then eclairage(n) end
    end)

    -- ------------------------------------------------------------ joueurs éclairés comme la pièce
    -- (la map croit encore qu'on est dans un cinéma éteint : sans ça, les joueurs y seraient noirs)
    local LUM = { hall = { .50, .39, .27 }, salon = { .44, .34, .23 }, salle = { .50, .40, .29 } }
    local force = false
    local function rendre()
        if not force then return end
        force = false
        render.SuppressEngineLighting(false)
    end
    -- SUNSET PERF 21/12/2026 : à plus de 3 000 u du casino on ne voit personne à l'intérieur (la vitre de l'entrée est noire dès 1 900 u) :
    -- la place de chaque joueur dessiné n'est plus cherchée. Demandé une fois par image.
    local image, pres = -1, false
    local function autour()
        local n = FrameNumber()
        if n ~= image then
            local a, b = V.Min, V.Max
            image, pres = n, GetGlobalBool("SunsetCasinoBati", false) and dans(EyePos(), a.x - 3000, b.x + 3000, a.y - 3000, b.y + 3000, -32768, 32768)
        end
        return pres
    end
    local function eclairer(p)
        local c = LUM[V.Piece(p) or ""]
        if not c then return end
        local r, g, b = c[1], c[2], c[3]
        force = true
        render.SuppressEngineLighting(true)
        render.ResetModelLighting(r * .72, g * .72, b * .72)
        render.SetModelLighting(BOX_TOP, r * 1.25, g * 1.25, b * 1.25)
        render.SetModelLighting(BOX_FRONT, r * .9, g * .9, b * .9)
        render.SetModelLighting(BOX_BOTTOM, r * .4, g * .4, b * .4)
    end
    local function moi(ply) return (IsValid(ply) and ply or LocalPlayer()):EyePos() end
    -- SUNSET PERF 22/12/2026 : un joueur vu hors du casino n'est recherché à l'intérieur que 0,1 s plus tard
    local dehors = setmetatable({}, { __mode = "k" })
    hook.Add("PrePlayerDraw", "SunsetCasinoBati.Lumiere", function(ply)
        if V.Gene and V.Gene(ply) then return true end -- debout entre la caméra et la machine à sous
        if not autour() then return end
        local t = CurTime()
        if (dehors[ply] or 0) > t then return end
        local p = ply:WorldSpaceCenter()
        if V.Piece(p) then eclairer(p) else dehors[ply] = t + .1 end
    end)
    hook.Add("PostPlayerDraw", "SunsetCasinoBati.Lumiere", rendre)
    hook.Add("PreDrawViewModel", "SunsetCasinoBati.Lumiere", function(_, ply)
        if V.DePres and V.DePres() then return true end
        if autour() then eclairer(moi(ply)) end
    end)
    hook.Add("PostDrawViewModel", "SunsetCasinoBati.Lumiere", rendre)
    hook.Add("PreDrawPlayerHands", "SunsetCasinoBati.Lumiere", function(_, _, ply) if autour() then eclairer(moi(ply)) end end)
    hook.Add("PostDrawPlayerHands", "SunsetCasinoBati.Lumiere", rendre)
    hook.Add("PostDrawTranslucentRenderables", "SunsetCasinoBati.Lumiere", rendre)

    -- Plus de panneau "Sans propriétaire" sur les portes cachées du cinéma (addon opti_sunset_hud)
    hook.Add("SunsetHUD.PorteCachee", "SunsetCasinoBati", function(e)
        if GetGlobalBool("SunsetCasinoBati", false) and V.Piece(e:GetPos()) then return true end
    end)

    include("sunseteasy_casino/cl_vue.lua")
    include("sunseteasy_casino/cl_machines.lua")
    include("sunseteasy_casino/cl_blackjack.lua")
    include("sunseteasy_casino/cl_roulette.lua")
    include("sunseteasy_casino/cl_poker.lua")

    -- Pas de neige ni de feuilles sous la marquise et la galerie (addon des saisons)
    hook.Add("SunsetSaisons.Abrite", "SunsetCasinoBati", function(p)
        if not GetGlobalBool("SunsetCasinoBati", false) then return end
        p = p or EyePos()
        if V.Piece(p) or dans(p, -960, -690, 2130, 2740, 540, 674) or dans(p, -2384, -2256, 2160, 2764, 540, 880) then return true end
    end)
    return
end

include("sunseteasy_casino/sv_sieges.lua")
include("sunseteasy_casino/sv_machines.lua")
include("sunseteasy_casino/sv_blackjack.lua")
include("sunseteasy_casino/sv_roulette.lua")
include("sunseteasy_casino/sv_poker.lua")
local CLASSES = { "sunseteasy_casino", "sunseteasy_casino_verre" }
local function log(t) print("[Casino] " .. t) end

-- Les six portes du cinéma (theatre1, 2, 3) : cachées, on passe à travers
local function portes(ouvert)
    local n = 0
    for _, e in ipairs(ents.FindByClass("prop_door_rotating")) do
        if string.match(e:GetName(), "^theatre[123]$") then
            e:SetNoDraw(ouvert)
            e:SetNotSolid(ouvert)
            -- ni achetable ni à vendre tant que le casino est là (rien n'est enregistré)
            if e.setKeysNonOwnable then
                if ouvert and not (e.getKeysNonOwnable and e:getKeysNonOwnable()) then
                    e:setKeysNonOwnable(true)
                    e.CasinoVerrou = true
                elseif not ouvert and e.CasinoVerrou then
                    e:setKeysNonOwnable(false)
                    e.CasinoVerrou = nil
                end
            end
            n = n + 1
        end
    end
    return n
end

-- La vitre noire qui cache l'intérieur dès 380 u de l'entrée : repoussée, pour voir le hall doré depuis la rue
local function vitre(debut, fin)
    local n = 0
    for _, e in ipairs(ents.FindByClass("func_areaportalwindow")) do
        if e:GetInternalVariable("target") == "theatreillus" or e:GetInternalVariable("portalnumber") == 22 then
            e:Fire("SetFadeStartDistance", tostring(debut))
            e:Fire("SetFadeEndDistance", tostring(fin))
            n = n + 1
        end
    end
    return n
end

-- Les pubs accrochées aux anciens murs sont maintenant derrière la façade : cachées tant que le casino est là
local function pubs(cacher)
    local n = 0
    for _, e in ipairs(ents.FindByClass("sunseteasy_pub")) do
        local p = e:GetPos()
        if dans(p, -2250, -850, 1130, 2700, 600, 1400) then
            e:SetNoDraw(cacher)
            e:SetNotSolid(cacher)
            n = n + 1
        end
    end
    return n
end

-- Les distributeurs et les sièges du cinéma, posés par la map : ils dépassaient des murs et des meubles
local RESTES = { prop_dynamic = true, prop_dynamic_override = true, prop_physics = true, prop_physics_multiplayer = true }
local function restes(cacher)
    local n = 0
    for _, e in ipairs(ents.FindInBox(Vector(-2100, 2176, 540), Vector(-960, 2688, 900))) do
        if RESTES[e:GetClass()] and e:MapCreationID() ~= -1 then
            e:SetNoDraw(cacher)
            e:SetNotSolid(cacher)
            n = n + 1
        end
    end
    return n
end

-- L'alarme incendie des pompiers était noyée dans un pilier : avancée sur le marbre
local ALARME, ALARME2 = Vector(-1251.4, 2617, 593.9), Vector(-1251.4, 2612.4, 650)
local function alarme(avancer)
    for _, e in ipairs(ents.FindByClass("sunseteasy_pompier_controle")) do
        local p = e:GetPos()
        if avancer and p:DistToSqr(ALARME) < 64 then
            e.CasinoAvant = p
            e:SetPos(ALARME2)
        elseif not avancer and e.CasinoAvant then
            e:SetPos(e.CasinoAvant)
            e.CasinoAvant = nil
        end
    end
end

-- La roulette et le crash du mur : créés avec le casino, retirés avec lui
local function ecrans()
    local n = 0
    for _, t in ipairs(V.Ecrans) do
        local e = ents.Create(t[1])
        if IsValid(e) and e.SetEchelle then
            e.CasinoMur = true
            e.PhysgunDisabled = true
            e.m_tblToolsAllowed = {}
            e:SetPos(t[2])
            e:SetAngles(Angle(0, 90, 90))
            e:Spawn()
            e:Activate()
            e:SetEchelle(V.Echelle)
            e:SetMoveType(MOVETYPE_NONE)
            e:SetNotSolid(true)
            e:DrawShadow(false)
            n = n + 1
        elseif IsValid(e) then
            e:Remove()
        end
    end
    return n
end
local function retirerEcrans()
    for _, t in ipairs(V.Ecrans) do
        for _, e in ipairs(ents.FindByClass(t[1])) do
            if e.CasinoMur then e:Remove() end
        end
    end
end

function V.Retirer()
    retirerEcrans()
    for _, f in pairs(V.Liberations) do f() end -- tout le monde debout, les mises en cours rendues ou réglées
    for _, c in ipairs(CLASSES) do
        for _, e in ipairs(ents.FindByClass(c)) do e:Remove() end
    end
    if GetGlobalBool("SunsetCasinoBati", false) then portes(false) vitre(256, 380) pubs(false) restes(false) alarme(false) end
    SetGlobalBool("SunsetCasinoBati", false)
end

function V.Poser()
    V.Retirer()
    if game.GetMap() ~= V.Carte then return false, "pas la bonne map" end
    for _, p in ipairs(V.Pieces) do
        if not file.Exists(V.Dossier .. p[1] .. ".mdl", "GAME") then return false, "modèle absent : " .. V.Dossier .. p[1] .. ".mdl" end
    end
    for _, p in ipairs(V.Pieces) do
        local e = ents.Create(p.classe or CLASSES[1])
        if not IsValid(e) then V.Retirer() return false, "impossible de créer le décor (redémarrer le serveur)" end
        e.Modele = V.Dossier .. p[1] .. ".mdl"
        e:SetPos(V.Pos)
        e:SetAngles(angle_zero)
        e:Spawn()
        e:Activate()
    end
    SetGlobalBool("SunsetCasinoBati", true)
    log("posé, " .. portes(true) .. " portes du cinéma ouvertes, " .. vitre(1500, 1900) .. " vitre repoussée, " .. pubs(true) .. " pub(s) cachée(s), " .. restes(true) .. " reste(s) du cinéma caché(s), " .. ecrans() .. " écran(s) de jeu au mur")
    alarme(true)
    return true
end

-- Console : ce qui se trouve déjà dans le casino (props permanents...)
local function signaler()
    if not GetGlobalBool("SunsetCasinoBati", false) then return end
    pubs(true) -- les pubs et l'alarme arrivent parfois après le casino
    alarme(true)
    local t = {}
    for _, e in ipairs(ents.FindInBox(V.Min, V.Max)) do
        if not e:IsPlayer() and not IsValid(e:GetParent()) and e:MapCreationID() == -1 and not (e:IsWeapon() and IsValid(e:GetOwner()))
            and not table.HasValue(CLASSES, e:GetClass()) and not e.CasinoMur and not e.CasinoSiege and e:GetClass() ~= "sunseteasy_pub" then t[#t + 1] = e end
    end
    log(#t .. " objet(s) déjà à cet endroit")
    for i = 1, math.min(#t, 15) do log("  " .. t[i]:GetClass() .. " " .. tostring(t[i]:GetModel()) .. " " .. tostring(t[i]:GetPos())) end
end

local function auto()
    if game.GetMap() ~= V.Carte then return end
    V.Prete = true
    local ok, err = V.Poser()
    if not ok then log("PAS POSÉ, le cinéma reste : " .. err) return end
    timer.Create("SunsetCasinoBati.Deja", 60, 1, signaler)
end
hook.Add("InitPostEntity", "SunsetCasinoBati", auto)
hook.Add("PostCleanupMap", "SunsetCasinoBati", function() timer.Simple(0, auto) end)

local function commande(nom, f)
    concommand.Add(nom, function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local ok, err = f()
        if ok == false then log(err) end
    end)
end
commande("casino_poser", V.Poser)
commande("casino_retirer", V.Retirer)

