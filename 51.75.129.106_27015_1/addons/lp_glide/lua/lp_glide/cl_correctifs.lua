-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/cl_correctifs.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : correctifs client d'addons Glide tiers (sans modifier leurs fichiers) — v181, 03/11/2026

    BMX GTA V (gtav_ped_cycles_bmx, addon Workshop tiers) :
      « gtav_ped_cycles_bmx.lua:119: attempt to perform arithmetic on local 'crankAngle' (a nil value) »
      depuis GetSeatBoneManipulations (pose du cycliste), appelé par Glide dans PrePlayerDraw à CHAQUE image
      → erreur en boucle chez les joueurs qui voient quelqu'un sur le BMX avant que le pédalier soit initialisé.
      Glide accepte une pose nil (aucune pose appliquée) : en cas d'erreur, on renvoie nil pour cette image.
      L'erreur est écrite une fois en console (pas masquée). Retour arrière : supprimer ce fichier.
---------------------------------------------------------------------------]]
local CORRIGER = { "gtav_ped_cycles_bmx" }

local function envelopper(classe)
    local st = scripted_ents.GetStored(classe)
    local t = st and st.t
    if not t or t.LPPoseSure or not isfunction(t.GetSeatBoneManipulations) then return end
    t.LPPoseSure = true

    local original = t.GetSeatBoneManipulations
    local signale = false
    t.GetSeatBoneManipulations = function(self, siege)
        local ok, pose = pcall(original, self, siege)
        if ok then return pose end
        if not signale then
            signale = true
            print(string.format("[LP Glide] %s : pose du conducteur ignorée (%s) — erreur de l'addon, signalée une seule fois",
                classe, tostring(pose)))
        end
        return nil
    end
end

-- v201 (24/11/2026) : « base_glide/cl_lights.lua:138: bad argument #1 to 'ipairs' (table expected, got nil) »
-- (UpdateLights, à chaque image) : un véhicule arrive côté client sans table LightSprites (ou Headlights).
-- Le modèle de base de Glide en donne une vide : c'est donc un véhicule qui la remplace par nil (addon tiers,
-- ou fichier client qui a planté). On remet une table vide sur CE véhicule (il n'aura simplement pas de
-- feux dessinés) et on écrit sa classe une seule fois en console, pour corriger le véhicule fautif ensuite.
local signales = {}
local function feuxSurs()
    local st = scripted_ents.GetStored("base_glide")
    local t = st and st.t
    if not t or t.LPFeuxSurs or not isfunction(t.UpdateLights) then return end
    t.LPFeuxSurs = true
    local original = t.UpdateLights
    t.UpdateLights = function(self, selfTbl)
        selfTbl = selfTbl or self:GetTable()
        if not istable(selfTbl.LightSprites) or not istable(selfTbl.Headlights) then
            local manque = (not istable(selfTbl.LightSprites) and "LightSprites " or "") .. (not istable(selfTbl.Headlights) and "Headlights" or "")
            if not istable(selfTbl.LightSprites) then selfTbl.LightSprites = {} end
            if not istable(selfTbl.Headlights) then selfTbl.Headlights = {} end
            local classe = self:GetClass()
            if not signales[classe] then
                signales[classe] = true
                print(string.format("[LP Glide] %s : %s absent(s), feux de ce véhicule désactivés — signalé une seule fois", classe, manque))
            end
        end
        return original(self, selfTbl)
    end
end

local function installer()
    for _, classe in ipairs(CORRIGER) do envelopper(classe) end
    feuxSurs()
end

hook.Add("Initialize", "LPGlide.Correctifs", installer)
timer.Simple(0, installer)

-- v214 (24/12/2026) : Dodge Challenger SRT8 392 (Exidnost) : son moteur « exid_camaro », fourni par un AUTRE addon de l'auteur.
-- S'il n'est pas installé, Glide écrit « Engine stream preset not found » et le moteur est muet : on prend alors le V8
-- « gauntlet_classic » fourni avec Glide. Si le son d'origine est présent, rien ne change.
local function sonChallenger()
    local st = scripted_ents.GetStored("exid_dodge_challenger_srt8_392")
    local t = st and st.t
    if not t or t.LPSonSur or not isfunction(t.OnCreateEngineStream) then return end
    t.LPSonSur = true
    if file.Exists("data_static/glide/stream_presets/exid_camaro.json", "GAME") then return end
    print("[LP Glide] Challenger SRT8 : son « exid_camaro » absent, remplacé par « gauntlet_classic » (Glide)")
    t.OnCreateEngineStream = function(self, stream)
        stream.offset = Vector(50, 0, 50)
        stream:LoadPreset("gauntlet_classic")
    end
end
hook.Add("Initialize", "LPGlide.SonChallenger", sonChallenger)
timer.Simple(0, sonChallenger)

