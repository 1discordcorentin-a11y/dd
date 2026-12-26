-- oink.industries
-- lua source: addons/lbdh_capture/lua/lbdh_capture/cl_sons.lua
--[[ LBDH Capture - client : sons courts.

     Deux réglages du joueur, gardés par le jeu : lbdh_capture_sons (0 / 1) et
     lbdh_capture_volume (0 à 1). Ils se règlent dans la Carte du front (touche M,
     bloc « Sons » : interrupteur et curseur de LimuleLib v3) ou à la console.
     10/11 : ils ne sont plus inscrits dans le menu de l'ancienne lib (v2), qui
     gardait sa propre copie ; les deux convars font seules foi.

     Un fichier absent chez le joueur = silence, sans erreur. On entend ce qui
     concerne son camp (captures, pertes, secteurs) où qu'on soit ; une capture
     toute proche s'entend aussi depuis le mât, pour les deux camps, atténuée
     avec la distance. ]]

LBDH_Capture = LBDH_Capture or {}
local C = LBDH_Capture

local cvActifs = CreateClientConVar("lbdh_capture_sons", "1", true, false, "Sons des points de capture")
local cvVolume = CreateClientConVar("lbdh_capture_volume", "0.7", true, false, "Volume des sons de capture", 0, 1)

local existe = {}
local function Fichier(nom)
    if existe[nom] == nil then
        existe[nom] = file.Exists("sound/lbdh_capture/" .. nom .. ".ogg", "GAME")
    end
    return existe[nom]
end

local dernier = {}

-- Nom du fichier et volume final d'un son de la config, ou nil (coupé, absent).
local function Resoudre(cle, faction)
    local def = C.Config.Sons[cle]
    if not istable(def) then return nil end
    if (cle == "secteur" or cle == "secteur_perdu") and C.Reglage and not C.Reglage("SonsSecteurs") then return nil end
    if def[1] == nil then def = def[faction or "Alliés"] end
    if not def then return nil end
    local nom, vol = def[1], def[2] or 0.6
    local volume = cvVolume:GetFloat()
    if not cvActifs:GetBool() or volume <= 0 then return nil end
    if not Fichier(nom) then return nil end
    return nom, math.Clamp(vol * volume, 0, 1)
end

-- Joué depuis un point du monde (le mât) : on l'entend de loin, atténué.
function C.SonAu(cle, faction, pos)
    local nom, vol = Resoudre(cle, faction)
    if not nom or not pos then return end
    sound.Play("lbdh_capture/" .. nom .. ".ogg", pos + Vector(0, 0, 120), 95, 100, vol)
end

function C.Son(cle, faction)
    local nom, vol = Resoudre(cle, faction)
    if not nom then return end

    -- Pas deux fois le même son en 0,3 s (deux zones qui basculent ensemble).
    local now = RealTime()
    if dernier[nom] and now - dernier[nom] < 0.3 then return end
    dernier[nom] = now

    local snd = "lbdh_capture/" .. nom .. ".ogg"
    local ply = LocalPlayer()
    if IsValid(ply) then
        ply:EmitSound(snd, 75, 100, vol, CHAN_STATIC)
    else
        surface.PlaySound(snd)
    end
end

-- Décision des sons d'après les événements.
C.Ecouter("sons", function(evt)
    local moi = C.MaFaction()
    local z = evt.zone
    local t = evt.type
    local E = C.EVT

    if t == E.ENTREE then
        C.Son("entree")
    elseif t == E.PROGRESSION then
        C.Son("progression")
    elseif t == E.DEBUT then
        if evt.faction == moi and (C.ZoneCourante == z.id or C.Distance(z) < 200) then C.Son("debut") end
    elseif t == E.CONTESTE then
        if C.ZoneCourante == z.id or C.Distance(z) < 250 or (evt.faction == moi) or (z.owner == moi) then C.Son("conteste") end
    elseif t == E.CAPTURE then
        if C.ZoneCourante == z.id then C.Son("drapeau") end
        local ply = LocalPlayer()
        local portee = C.Config.Sons.distanceMat or 5000
        local pres = IsValid(ply) and z.pos and ply:GetPos():DistToSqr(z.pos) < portee * portee
        if evt.faction and pres then
            -- Tout proche : le clairon (ou le cor) vient du mât, pour les deux camps.
            C.SonAu("capture", evt.faction, z.pos)
        elseif evt.faction and evt.faction == moi then
            C.Son("capture", moi)
        end
        if evt.ancien and evt.ancien == moi and evt.faction ~= moi then
            C.Son("perte")
        end
    elseif t == E.SECTEUR then
        if evt.faction == moi then
            C.Son("secteur", moi)
        elseif moi then
            C.Son("secteur_perdu", moi)
        end
    end
end)

