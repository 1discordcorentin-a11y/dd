-- oink.industries
-- lua source: addons/limule_ww2_artillery_computer/lua/artillery_computer/client/cl_keys.lua
--[[ Calculateur d'Artillerie — touches et reprise des modes de vue Gredwitch.

     Sur une pièce reliée au calcul de tir :
       · la touche liée à +zoom (« Suit Zoom », B par défaut dans GMod) ouvre
         et ferme la console — à la place du défilement des modes de vue de
         Gredwitch, dont les vues plongeantes de mission de tir : c'était
         l'ancien système d'artillerie ;
       · H fait défiler le seul viseur de la pièce (jamais les vues plongeantes).
     Sur une mitrailleuse (non reliée), Gredwitch garde son comportement. ]]

ArtilleryComputer = ArtilleryComputer or {}

local B = ArtilleryComputer.Ballistics

local function GetGun()
    local ply = LocalPlayer()
    if not IsValid(ply) then return nil end
    return ply.Gred_Emp_Ent
end

-- Pièce reliée au calcul de tir (IsSupported exige déjà une classe gred_emp_*).
local function IsPiece(ent)
    return IsValid(ent) and B.IsSupported(ent)
end

-- Touche d'ouverture ----------------------------------------------------------

-- Celle liée à Config.OpenBind (+zoom), comme Gredwitch : un joueur qui a
-- déplacé son bind garde la même touche pour les deux. Repli : Config.OpenKey.
local cachedKey, cachedAt = nil, -1

function ArtilleryComputer.GetOpenKey()
    local CFG = ArtilleryComputer.Config
    local bind = CFG.OpenBind
    if isstring(bind) and input and input.LookupBinding and input.GetKeyCode then
        local now = SysTime and SysTime() or 0
        if cachedKey == nil or now - cachedAt > 2 then
            cachedAt = now
            local name = input.LookupBinding(bind, true)
            local code = name and input.GetKeyCode(name)
            cachedKey = (code and code > 0) and code or false
        end
        if cachedKey then return cachedKey end
    end
    return CFG.OpenKey or KEY_B
end

function ArtilleryComputer.GetOpenKeyName()
    local key = ArtilleryComputer.GetOpenKey()
    local name = input and input.GetKeyName and input.GetKeyName(key)
    return name and string.upper(name) or "B"
end

-- Reprise du mode de vue Gredwitch -------------------------------------------

-- ENT:UpdateViewMode d'origine (gred_emp_base). Mémorisée AUSSI sur la classe
-- (ArtilleryOriginalUpdateViewMode), une seule fois : après un rechargement à
-- chaud de ce fichier, la classe porte déjà l'ANCIEN remplaçant, et le reprendre
-- pour « origine » rendait H muet (constaté en jeu le 18/09).
local original

-- Remplaçant : sur une pièce reliée, +zoom ne fait plus rien ici (la console
-- s'ouvre par la lecture des touches ci-dessous) ; ailleurs, comportement d'origine.
local function patchedUpdateViewMode(self, ply)
    if IsPiece(self) then return end
    if original then return original(self, ply) end
end

-- Viseur seul, sur demande (H) : le défilement d'origine, borné aux modes de
-- vue propres à la pièce — jamais les vues plongeantes de mission de tir.
function ArtilleryComputer.CycleSight(gun)
    if not IsValid(gun) or not original then return false end
    local saved = gun.MaxViewModes
    gun.MaxViewModes = gun.OldMaxViewModes or saved or 0
    original(gun, LocalPlayer())
    gun.MaxViewModes = saved
    return true
end

local function patchInstance(ent)
    if IsValid(ent) and ent.IsEmplacement == true and ent.UpdateViewMode ~= patchedUpdateViewMode then
        ent.UpdateViewMode = patchedUpdateViewMode
    end
end

-- Pose le remplaçant sur la classe de base (les pièces créées ensuite en
-- héritent) et sur les pièces déjà créées, qui portent leur propre copie.
function ArtilleryComputer.PatchViewMode()
    if not scripted_ents or not scripted_ents.GetStored then return false end
    local stored = scripted_ents.GetStored("gred_emp_base")
    local class = stored and stored.t
    if not istable(class) or type(class.UpdateViewMode) ~= "function" then return false end

    if type(class.ArtilleryOriginalUpdateViewMode) ~= "function" then
        class.ArtilleryOriginalUpdateViewMode = class.UpdateViewMode
    end
    original = class.ArtilleryOriginalUpdateViewMode
    class.UpdateViewMode = patchedUpdateViewMode

    if ents and ents.GetAll then
        for _, ent in ipairs(ents.GetAll()) do patchInstance(ent) end
    end
    return true
end

-- ATTENTION : un abonné qui RENVOIE une valeur arrête hook.Call pour tous les
-- abonnés suivants. PatchViewMode renvoie un booléen : il ne doit jamais être
-- branché tel quel (le 13/09, cela coupait InitPostEntity chez tous les
-- joueurs — F4, tenues, HUD… — et a fait annuler la journée). On l'enveloppe.
local function patchQuietly()
    ArtilleryComputer.PatchViewMode()
end

hook.Add("InitPostEntity", "ArtilleryComputer.PatchViewMode", patchQuietly)
hook.Add("OnReloaded", "ArtilleryComputer.PatchViewMode", patchQuietly)
hook.Add("OnEntityCreated", "ArtilleryComputer.PatchViewMode", function(ent)
    if not original or not IsValid(ent) then return end
    -- Seules les pièces Gredwitch nous intéressent : pas de minuteur pour
    -- chaque effet ou modèle client créé.
    local class = ent.GetClass and ent:GetClass()
    if not isstring(class) or class:sub(1, 9) ~= "gred_emp_" then return end
    -- La table de l'entité n'est pas toujours posée à cet instant : une frame plus tard.
    timer.Simple(0, function() patchInstance(ent) end)
end)
patchQuietly()

-- Touches ---------------------------------------------------------------------
--
-- Lues à chaque image (Think + input.IsButtonDown), et non par PlayerButtonDown :
-- ce hook est prédit, il n'est pas appelé côté client en solo, et hors
-- prédiction IsFirstTimePredicted() vaut false (constaté en jeu le 18/09).
-- Think marche pareil en solo et en multijoueur.

hook.Remove("Think", "GredArtilleryComputerBind_Think")
hook.Remove("PlayerButtonDown", "GredArtilleryComputerBind")

local held = {}

-- Front montant : vrai à l'image où la touche passe de relâchée à enfoncée.
local function pressedNow(key)
    if not key or key <= 0 then return false end
    local isDown = input.IsButtonDown(key)
    local was = held[key]
    held[key] = isDown
    return isDown and not was
end

-- Le joueur tape du texte (chat, champ d'une fenêtre) ou une autre fenêtre a le
-- clavier : on ne détourne pas la touche. Notre console, elle, se referme avec.
local function keyboardBusy()
    local focus = vgui.GetKeyboardFocus()
    if not IsValid(focus) then return false end
    if focus:GetClassName() == "TextEntry" then return true end
    local frame = ArtilleryComputer.Frame
    if IsValid(frame) and (focus == frame or focus:HasParent(frame)) then return false end
    return true
end

-- B = +zoom : si la console s'ouvre pendant l'appui, la fenêtre prend le clavier
-- et le relâchement n'atteint plus le moteur (zoom « coincé »). On le relâche.
local function releaseZoom()
    local bind = ArtilleryComputer.Config.OpenBind
    if isstring(bind) and bind:sub(1, 1) == "+" then
        RunConsoleCommand("-" .. bind:sub(2))
    end
end

function ArtilleryComputer.HandleKeys()
    local openPressed = pressedNow(ArtilleryComputer.GetOpenKey())
    local sightPressed = pressedNow(ArtilleryComputer.Config.SightKey or KEY_H)
    if not (openPressed or sightPressed) then return end
    if gui.IsGameUIVisible() or keyboardBusy() then return end

    local gun = GetGun()
    if openPressed then
        if IsValid(ArtilleryComputer.Frame) then
            ArtilleryComputer.Frame:Close()
        elseif IsPiece(gun) then
            -- Sur une pièce non reliée (mitrailleuse), la touche garde son rôle Gredwitch.
            ArtilleryComputer.Open()
            if IsValid(ArtilleryComputer.Frame) then releaseZoom() end
        end
    elseif sightPressed and IsPiece(gun) and not IsValid(ArtilleryComputer.Frame) then
        ArtilleryComputer.CycleSight(gun)
    end
end

-- Abonné sans valeur de retour (Think est partagé).
hook.Add("Think", "ArtilleryComputer.Keys", function() ArtilleryComputer.HandleKeys() end)

-- Rappel des touches quand le servant prend place sur une pièce reliée : notification de la lib v3 (une seule
-- à la fois, remplacée si le servant change de pièce), ligne dans le chat sans elle (ArtilleryComputer.Notify).
local lastGun
hook.Add("Think", "ArtilleryComputer.SeatHint", function()
    local gun = GetGun()
    if gun == lastGun then return end
    lastGun = gun
    if IsPiece(gun) and ArtilleryComputer.Notify then
        ArtilleryComputer.Notify(ArtilleryComputer.GetOpenKeyName() .. " : calculateur de tir   ·   H : viseur",
            "info", 6, "artillerie_touches")
    end
end)

