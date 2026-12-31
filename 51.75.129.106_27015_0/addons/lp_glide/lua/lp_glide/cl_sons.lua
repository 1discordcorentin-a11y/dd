-- oink.industries
-- lua source: addons/lp_glide/lua/lp_glide/cl_sons.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : son du moteur et du turbo propres à chaque modèle (joueur) — lp_glide v216 (28/12/2026)
    Réglages : LPGlide.Fiches.SONS (lp_glide/sh_fiches.lua).
      { préréglage Glide | false, hauteur, volume, turbo = { volume, hauteur, décharge } | false, detonations, soupape }
    Le préréglage de Glide est relu, sa hauteur et son volume sont multipliés, puis chargé à la place de celui du
    modèle. Aucun son nouveau : uniquement ceux fournis par Glide. Un véhicule sans ligne garde son son actuel.
    Si l'outil « son moteur » de Glide est posé sur un véhicule, il garde la priorité.
    Turbo : Glide ne lit pas TurboVolume pour le sifflement (volume fixe) ; le volume de la fiche est donc appliqué
    ici, juste après la mise à jour de Glide (une retouche de volume par image, pour les véhicules turbo entendus).
    Détonations coupées (detonations = false) : seule la détonation de sortie de rupteur est retirée ; celle d'un
    moteur endommagé (son de Glide) reste.
---------------------------------------------------------------------------]]
LPGlide = LPGlide or {}
local S = LPGlide.Sons or {}
LPGlide.Sons = S
S.cache = S.cache or {}

local function borne(x, a, b) return x < a and a or (x > b and b or x) end

-- Préréglage de Glide retouché, en JSON (gardé en mémoire : un seul calcul par réglage)
function S.JSON(preset, hauteur, volume)
    local cle = preset .. "|" .. tostring(hauteur) .. "|" .. tostring(volume)
    local c = S.cache[cle]
    if c ~= nil then return c or nil end
    -- mêmes fonctions JSON que Glide (EngineStream:LoadJSON relit avec Glide.FromJSON)
    local lire = (Glide and Glide.FromJSON) or util.JSONToTable
    local ecrire = (Glide and Glide.ToJSON) or util.TableToJSON
    local brut = file.Read("data_static/glide/stream_presets/" .. preset .. ".json", "GAME")
    local data = brut and lire(brut)
    if not istable(data) or not istable(data.layers) then
        S.cache[cle] = false
        return nil
    end
    data.kv = istable(data.kv) and data.kv or {}
    data.kv.pitch = borne((tonumber(data.kv.pitch) or 1) * (hauteur or 1), 0.5, 2)
    data.kv.volume = borne((tonumber(data.kv.volume) or 1) * (volume or 1), 0.1, 1.5)
    local json = ecrire(data, false)
    S.cache[cle] = json or false
    return json
end

-- Appelé à l'apparition du véhicule chez le joueur (lp_glide/sh_base_vehicule.lua, ENT:Initialize)
function S.Preparer(ent)
    local F = LPGlide.Fiches
    local modele = LPGlide.ClasseModele and LPGlide.ClasseModele(ent) or ent:GetClass()
    local s = F and F.SONS and F.SONS[modele]
    if not s then return end
    if s[1] then
        local json = S.JSON(s[1], s[2] or 1, s[3] or 1)
        if json then
            ent.OnCreateEngineStream = function(_, stream) stream:LoadJSON(json) end
        end
    end
    local t = s.turbo
    if t == false then
        ent.TurboLoopSound, ent.TurboBlowoffSound = "", ""
    elseif istable(t) then
        ent.TurboVolume = t[1] or ent.TurboVolume
        ent.TurboPitch = t[2] or ent.TurboPitch
        ent.TurboBlowoffVolume = t[3] or ent.TurboBlowoffVolume
        -- volume du sifflement : appliqué après Glide (0,95 = valeur d'origine de Glide = volume inchangé)
        local gain = (ent.TurboVolume or 0.95) / 0.95
        local base = ent.UpdateTurboSound
        local volumeVoitures = Glide and Glide.Config and Glide.Config.GetVolume
        if isfunction(base) and isfunction(volumeVoitures) and (gain < 0.98 or gain > 1.02) then
            ent.UpdateTurboSound = function(self, sounds, dt)
                base(self, sounds, dt)
                local snd = sounds.turbo
                if snd then snd:ChangeVolume(borne((self.turboInertia or 0) * 0.5 * gain * volumeVoitures("carVolume"), 0, 1)) end
            end
        end
    end
    if s.soupape and t ~= false then ent.TurboBlowoffSound = "glide/engines/dump_valve.wav" end
    if s.detonations == false then
        local pop = ent.DoExhaustPop
        if isfunction(pop) then
            ent.DoExhaustPop = function(self)
                if self:GetEngineHealth() < 0.3 then pop(self) end
            end
        end
    end
end

