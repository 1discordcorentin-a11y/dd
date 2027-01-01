-- oink.industries
-- lua source: addons/lp_meteo/lua/lp_meteo/cl_meteo.lua
--[[-------------------------------------------------------------------------
    lp_meteo : rendu client (ciel, teinte, brouillard, lumière de la carte, éclairs)
    Coût visé : quasi nul.
    - Paramètres calculés une seule fois par image (tables réutilisées, aucune allocation).
    - Brouillard : hook moteur SetupWorldFog (aucune passe en plus).
    - Couleurs du ciel, des nuages et du brouillard calculées ici (une fois par image) ; le ciel lui-même
      est dessiné par cl_ciel.lua. L'horizon du ciel = couleur du brouillard : aucune couture entre
      le monde noyé dans la brume et le ciel.
    - Teinte de l'image : DrawColorModify, SAUTÉE quand elle ne changerait rien (plein jour, beau temps) ;
      désactivable par joueur (lp_meteo_teinte 0).
    - Lumière de la carte : rechargée seulement sur ordre du serveur (paliers), durée mesurée.
---------------------------------------------------------------------------]]
local cfg = LPMeteo.Config
local E = LPMeteo.Etat
local abs, max, min, Clamp = math.abs, math.max, math.min, math.Clamp

local cvTeinte = CreateClientConVar("lp_meteo_teinte", "1", true, false, "Teinte de l'image selon l'heure et la météo (1 = oui)")
CreateClientConVar("lp_meteo_qualite", "2", true, false, "Pluie : 0 coupée, 1 basse, 2 normale, 3 haute")
CreateClientConVar("lp_meteo_volume", "100", true, false, "Volume des sons de pluie, vent et tonnerre (0 à 100 %)", 0, 100)   -- 1.3.1

---------------------------------------------------------------- réception
net.Receive("LPMeteo.Etat", function()
    local premier = not E.recu
    E.p0 = net.ReadFloat()
    E.t0 = net.ReadFloat()
    E.vit = net.ReadFloat()
    E.fige = net.ReadBool()
    E.temps = net.ReadUInt(3)
    E.int = net.ReadUInt(7) / 100
    E.prec = net.ReadUInt(3)
    E.precInt = net.ReadUInt(7) / 100
    E.tr0 = net.ReadFloat()
    E.tr1 = net.ReadFloat()
    E.auto = net.ReadBool()
    E.prochain = net.ReadFloat()
    if net.ReadBool() then
        E.depart = { nuages = net.ReadFloat(), pluie = net.ReadFloat(), fd = net.ReadFloat(), ff = net.ReadFloat(), fdens = net.ReadFloat(),
            eclairs = net.ReadBool(), neige = net.ReadFloat(), vent = net.ReadFloat() }
    else
        E.depart = nil
    end
    E.recu = true
    if premier and cfg.LumiereCarte then timer.Simple(3, function() LPMeteo.RechargerLumiere() end) end
    hook.Run("LPMeteo_Etat")
end)

LPMeteo.DerniereLumiere = nil
function LPMeteo.RechargerLumiere()
    local t = SysTime()
    render.RedownloadAllLightmaps(cfg.PropsStatiques == true)
    LPMeteo.DerniereLumiere = (SysTime() - t) * 1000
end
net.Receive("LPMeteo.Lumiere", function()
    if cfg.LumiereCarte then LPMeteo.RechargerLumiere() end
end)

---------------------------------------------------------------- état de l'image (calculé une fois par image)
local V = { h = 12, jour = 1, crep = 0, nuit = 0, flash = 0 }
LPMeteo.Vue = V
local brume = { 0, 0, 0 }
local images = -1
local eclairT = -10

local function melanger(dst, a, b, t)
    dst[1] = a[1] + (b[1] - a[1]) * t
    dst[2] = a[2] + (b[2] - a[2]) * t
    dst[3] = a[3] + (b[3] - a[3]) * t
end
local function echelle(dst, a, k) dst[1], dst[2], dst[3] = a[1] * k, a[2] * k, a[3] * k end
-- palette : zénith (haut du ciel), horizon, nuages ; ciel clair → couvert
local Z_JOUR, H_JOUR = { 52, 106, 184 }, { 162, 194, 226 }
local Z_CREP, H_CREP = { 46, 56, 104 }, { 228, 142, 98 }
local Z_NUIT, H_NUIT = { 18, 30, 55 }, { 46, 61, 85 }
local Z_GRIS, H_GRIS = { 110, 117, 127 }, { 150, 157, 166 }
local POLLUTION = { 16, 11, 6 }                              -- lueur orangée de la ville sous les nuages, la nuit
local N_JOUR, N_CREP, N_NUIT = { 244, 245, 248 }, { 250, 172, 132 }, { 36, 41, 56 }
local B_NUIT, B_JOUR = { 34, 38, 50 }, { 180, 185, 192 }   -- brume épaisse : grise au clair de lune / laiteuse le jour
local NB_NUIT, NB_JOUR = { 46, 50, 62 }, { 206, 211, 220 }   -- 1.5.0 : neige — brume blanche (jour), bleutée et éclairée par la ville (nuit)
local NG_JOUR = { 176, 181, 190 }                           -- ciel de neige : gris clair, laiteux
local Z, H, NUAGE = { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }
local tmp, cible = { 0, 0, 0 }, { 0, 0, 0 }
V.zenith, V.horizon, V.nuage, V.brume = Z, H, NUAGE, brume

function LPMeteo.Calculer()
    local f = FrameNumber()
    if f == images then return V end
    images = f
    local t = CurTime()
    local h = LPMeteo.Heure(t)
    local j = LPMeteo.Jour(h)
    V.h, V.jour, V.nuit = h, j, 1 - j
    V.crep = (j > 0 and j < 1) and (1 - abs(j * 2 - 1)) or 0
    local p = LPMeteo.Parametres(t)
    V.p = p
    -- épaisseur du brouillard (0 : rien de visible, 1 : purée de pois)
    V.epais = Clamp((6000 - p.ff) / 5300, 0, 1) * p.fdens
    -- Suivre le fondu réel, y compris si le staff change de temps en cours de transition.
    -- La pluie et la neige gardent leurs propres réglages.
    local voile = Clamp((5500 - p.ff) / 4000, 0, 1) * Clamp(1 - 2 * p.pluie, 0, 1)
    V.brumeNuit = V.nuit * voile * voile * (3 - 2 * voile)
    V.debutBrume = p.fd + 105 * V.brumeNuit
    V.finBrume = p.ff + 550 * V.brumeNuit
    -- éclair : deux flashs rapprochés puis retour
    local dt = RealTime() - eclairT
    if dt < 0.08 then V.flash = 1
    elseif dt > 0.18 and dt < 0.26 then V.flash = 0.7
    else V.flash = max(0, 0.35 - dt) end
    -- ciel clair selon l'heure
    melanger(Z, Z_NUIT, Z_JOUR, j)
    melanger(H, H_NUIT, H_JOUR, j)
    melanger(Z, Z, Z_CREP, V.crep * 0.55)
    melanger(H, H, H_CREP, V.crep * 0.85)
    -- ciel couvert : gris, plus sombre sous la pluie, éclairé par la ville la nuit
    local couvert = p.nuages * p.nuages * 0.92
    V.couvert = couvert
    local ng = p.neige or 0
    local g = (0.22 + 0.78 * j) * (1 - 0.42 * p.pluie * (1 - 0.8 * ng))     -- sous la neige, le ciel reste clair
    echelle(tmp, Z_GRIS, g)
    melanger(Z, Z, tmp, couvert)
    echelle(tmp, H_GRIS, g)
    if ng > 0 then cible[1], cible[2], cible[3] = NG_JOUR[1] * g, NG_JOUR[2] * g, NG_JOUR[3] * g melanger(tmp, tmp, cible, ng) end
    tmp[1], tmp[2], tmp[3] = tmp[1] + POLLUTION[1] * V.nuit, tmp[2] + POLLUTION[2] * V.nuit, tmp[3] + POLLUTION[3] * V.nuit
    melanger(H, H, tmp, couvert)
    -- nuages : blancs le jour, orangés au couchant, gris-bleu la nuit, plombés sous la pluie
    melanger(NUAGE, N_NUIT, N_JOUR, j)
    melanger(NUAGE, NUAGE, N_CREP, V.crep * 0.7)
    echelle(NUAGE, NUAGE, 1 - 0.3 * p.nuages * p.nuages - 0.32 * p.pluie * (1 - 0.7 * ng))
    -- brouillard = horizon du ciel ; quand il s'épaissit, gris (nuit) / laiteux (jour), et le ciel s'y noie
    melanger(cible, B_NUIT, B_JOUR, j)
    if ng > 0 then melanger(tmp, NB_NUIT, NB_JOUR, j) melanger(cible, cible, tmp, ng) end
    -- Lumière diffuse de la ville dans la brume, commune au ciel et à la rue.
    cible[1] = cible[1] + 14 * V.brumeNuit
    cible[2] = cible[2] + 18 * V.brumeNuit
    cible[3] = cible[3] + 19 * V.brumeNuit
    melanger(brume, H, cible, V.epais)
    H[1], H[2], H[3] = brume[1], brume[2], brume[3]
    melanger(Z, Z, brume, V.epais * 0.9)
    melanger(NUAGE, NUAGE, brume, V.epais)
    return V
end

function LPMeteo.CouleurBrume() return brume end

---------------------------------------------------------------- brouillard
LPMeteo.AppelsBrouillard = 0
hook.Add("SetupWorldFog", "LPMeteo.Brouillard", function()
    if not E.recu then return end
    LPMeteo.AppelsBrouillard = LPMeteo.AppelsBrouillard + 1
    local v = LPMeteo.Calculer()
    local p = v.p
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(v.debutBrume)
    render.FogEnd(v.finBrume)
    render.FogMaxDensity(p.fdens)
    render.FogColor(brume[1], brume[2], brume[3])
    return true
end)
hook.Add("SetupSkyboxFog", "LPMeteo.Brouillard", function(echelle)
    if not E.recu then return end
    local v = LPMeteo.Calculer()
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(v.debutBrume * echelle)
    render.FogEnd(v.finBrume * echelle)
    render.FogMaxDensity(v.p.fdens)
    render.FogColor(brume[1], brume[2], brume[3])
    return true
end)

---------------------------------------------------------------- teinte de l'image
local tab = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
hook.Add("RenderScreenspaceEffects", "LPMeteo.Teinte", function()
    if not E.recu or not cvTeinte:GetBool() then return end
    local v = LPMeteo.Calculer()
    local p = v.p
    local n, c, cr, fl, ep = v.nuit, p.nuages, v.crep, v.flash, v.epais
    -- écart entre la lumière continue et le palier appliqué à la carte : rattrapé par la luminosité
    local ecart = cfg.LumiereCarte and (v.jour - LPMeteo.JourPalier(v.h)) or 0
    -- la nuit : couleurs GARDÉES (saturation à peine réduite) + clair de lune bleuté ; pas de noir et blanc
    -- Sans paliers, baisser surtout les hautes lumières pour garder le détail au sol.
    local lum = cfg.LumiereCarte and (-0.015 * n) or (-0.065 * n)
    local ng = (p.neige or 0) * p.pluie
    local b = lum - 0.05 * c * v.jour + ecart * 0.14 + fl * 0.4 + 0.02 * ep * v.jour + 0.035 * ng * v.jour   -- neige : image plus claire
    local meteo = 0.07 * c + 0.05 * ep + 0.04 * ng
    local k = 1 - meteo + 0.03 * n - 0.065 * v.brumeNuit
    if not cfg.LumiereCarte then
        k = 1 - meteo * v.jour - 0.18 * n - 0.035 * v.brumeNuit
    end
    k = k + fl * 0.12
    local s = 1 - 0.16 * c - 0.12 * n - 0.12 * ep - 0.1 * ng                                               -- et un peu froide
    if s < 0.6 then s = 0.6 end
    if abs(b) < 0.004 and abs(k - 1) < 0.004 and abs(s - 1) < 0.004 and cr < 0.01 and n < 0.01 and ng < 0.01 then return end   -- rien à faire : pas de passe
    tab["$pp_colour_addr"] = 0.022 * cr
    tab["$pp_colour_addg"] = 0.006 * cr + 0.003 * n
    tab["$pp_colour_addb"] = -0.008 * cr + 0.014 * n + 0.012 * ng
    tab["$pp_colour_brightness"] = b
    tab["$pp_colour_contrast"] = k
    tab["$pp_colour_colour"] = s
    tab["$pp_colour_mulb"] = 0.1 * n
    DrawColorModify(tab)
end)

---------------------------------------------------------------- éclairs : flash du ciel + la ville éclairée un instant
function LPMeteo.Eclair(distance)
    eclairT = RealTime()
    local ply = LocalPlayer()
    if IsValid(ply) then
        local o = ply:EyePos()
        local dl = DynamicLight(ply:EntIndex() + 7000)
        if dl then
            dl.pos = o + Vector(math.random(-900, 900), math.random(-900, 900), 900)
            dl.r, dl.g, dl.b = 205, 215, 255
            dl.brightness = 3 * (1 - distance * 0.6)
            dl.decay = 4000
            dl.size = 5000
            dl.dietime = CurTime() + 0.3
        end
    end
    hook.Run("LPMeteo_Eclair", distance)
end
net.Receive("LPMeteo.Eclair", function() LPMeteo.Eclair(net.ReadUInt(8) / 255) end)

---------------------------------------------------------------- diagnostic (console du joueur) : lp_meteo_diag
concommand.Add("lp_meteo_diag", function()
    local v = LPMeteo.Calculer()
    local p = v.p
    print(string.format("[LP météo] %s · %s %d %% (précédent %s) · état reçu : %s", LPMeteo.Format(v.h), LPMeteo.NomTemps(E.temps), E.int * 100, LPMeteo.NomTemps(E.prec), tostring(E.recu)))
    print(string.format("  neige %.2f · vent %.2f", p.neige or 0, p.vent or 0))
    print(string.format("  jour %.2f · nuages %.2f · pluie %.2f · brouillard %d → %d u (densité %.2f, épaisseur %.2f)", v.jour, p.nuages, p.pluie, p.fd, p.ff, p.fdens, v.epais))
    print("  appels du brouillard (SetupWorldFog) : " .. LPMeteo.AppelsBrouillard .. " (doit augmenter à chaque image)")
    local autres = {}
    for id in pairs(hook.GetTable().SetupWorldFog or {}) do if id ~= "LPMeteo.Brouillard" then autres[#autres + 1] = tostring(id) end end
    print("  autres addons sur le brouillard : " .. (#autres > 0 and table.concat(autres, ", ") or "aucun"))
    local fe = GetConVar("fog_enable")
    print("  fog_enable : " .. (fe and fe:GetString() or "?") .. " · teinte : " .. cvTeinte:GetString() .. " · qualité pluie : " .. GetConVar("lp_meteo_qualite"):GetString())
    print("  dernier rechargement de la lumière : " .. (LPMeteo.DerniereLumiere and (math.floor(LPMeteo.DerniereLumiere) .. " ms") or "aucun"))
    print("  ciel 3D : " .. ((LPMeteo.CielActif and LPMeteo.CielActif()) and "actif" or "inactif (lp_meteo_ciel 0, ou préparation échouée : voir la console)")
        .. (LPMeteo.CielPrepare and string.format(" · préparé en %d ms", LPMeteo.CielPrepare) or ""))
end)

