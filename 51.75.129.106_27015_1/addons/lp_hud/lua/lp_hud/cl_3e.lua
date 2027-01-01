-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_3e.lua
--[[-------------------------------------------------------------------------
    LP HUD : 3e personne (client)
    Caméra par-dessus l'épaule, transition douce, recul devant les murs.
    Convar archivée : lp_hud_3e 0/1 (basculée depuis le menu C).
    2.3.7 : arme en main → 1re personne forcée (sortie rapide de la 3e personne, retour automatique une fois l'arme rangée).
    Limite : c'est une caméra côté client ; un tricheur peut la contourner (comme tout réglage de vue).
---------------------------------------------------------------------------]]

local H   = LPHud
local cfg = H.Config

H.TroisiemePersonne = H.TroisiemePersonne or {}
local TP = H.TroisiemePersonne

local cv = CreateClientConVar("lp_hud_3e", "0", true, false, "LP HUD : 3e personne (0/1)", 0, 1)
local melange, recul = 0, 0
local bmin, bmax = Vector(-4, -4, -4), Vector(4, 4, 4)

function TP.Autorisee() return cfg.TroisiemePersonne.Autorisee == true end
function TP.Active() return TP.Autorisee() and cv:GetBool() end
function TP.Basculer()
    if not TP.Autorisee() then return false end
    RunConsoleCommand("lp_hud_3e", cv:GetBool() and "0" or "1")
    return true
end

-- arme en main ? (résultat mis en cache par classe : coût négligeable à chaque image)
local cacheArme = {}
function TP.EstArme(wep)
    if not IsValid(wep) then return false end
    local classe = wep:GetClass()
    local r = cacheArme[classe]
    if r ~= nil then return r end
    local c = cfg.TroisiemePersonne
    if (c.PasDesArmes or {})[classe] then r = false
    elseif (c.ArmesEnPlus or {})[classe] then r = true
    else
        r = wep:GetPrimaryAmmoType() >= 0 or wep:GetSecondaryAmmoType() >= 0
        if not r then
            for _, p in ipairs(c.PrefixesArmes or {}) do
                if string.sub(classe, 1, #p) == p then r = true break end
            end
        end
    end
    cacheArme[classe] = r
    return r
end
function TP.Forcee(ply)
    ply = ply or LocalPlayer()
    return cfg.TroisiemePersonne.ForcerPremiereArme == true and IsValid(ply) and TP.EstArme(ply:GetActiveWeapon())
end

local function approche(cur, cible, vitesse, dt)
    return cur + (cible - cur) * math.min(1, dt * vitesse)
end

hook.Add("CalcView", "LPHud.3e", function(ply, origine, angles, fov)
    if ply:InVehicle() or ply:GetObserverMode() ~= OBS_MODE_NONE or (LPPerso and LPPerso.Intro and LPPerso.Intro.actif) then
        melange = 0
        return
    end
    local force = TP.Active() and TP.Forcee(ply)
    local voulu = (TP.Active() and not force and IsValid(ply) and ply:Alive() and ply:GetViewEntity() == ply) and 1 or 0
    local dt = math.min(RealFrameTime(), 0.1)
    melange = approche(melange, voulu, force and 30 or 9, dt)    -- arme sortie : retour en 1re personne en ≈ 0,1 s
    if melange < 0.002 then melange = 0 return end

    local c = cfg.TroisiemePersonne
    local cible = origine - angles:Forward() * c.Distance + angles:Right() * c.Cote + angles:Up() * c.Hauteur
    local tr = util.TraceHull({ start = origine, endpos = cible, mins = bmin, maxs = bmax, filter = ply, mask = MASK_SOLID_BRUSHONLY })
    recul = (tr.Fraction < recul) and tr.Fraction or approche(recul, tr.Fraction, 6, dt)
    local e = melange * melange * (3 - 2 * melange)
    return { origin = origine + (cible - origine) * (recul * e), angles = angles, fov = fov, drawviewer = melange > 0.15 }
end)

hook.Add("ShouldDrawLocalPlayer", "LPHud.3e", function() if melange > 0.15 then return true end end)
hook.Add("PreDrawViewModel", "LPHud.3e", function() if melange > 0.15 then return true end end)

