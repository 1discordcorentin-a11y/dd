-- oink.industries
-- lua source: addons/son_ambiance/lua/autorun/ambiance_oiseaux.lua
-- ============================================
--  Ambiance Oiseaux - Campagne
--  Joue automatiquement pour tous les joueurs
--  quand ils rejoignent le serveur.
-- ============================================

-- CONFIGURATION
local SOUND_PATH   = "ambiancecampagne_oiseaux_10min.mp3"  -- relatif à /sound/ (fourni par Main LBDH 3751995022)
local SOUND_VOLUME = 1.0    -- Volume (0.0 à 1.0) — maximum

-- ============================================

if SERVER then
    AddCSLuaFile("autorun/ambiance_oiseaux.lua")
    resource.AddFile("sound/" .. SOUND_PATH)
end

if CLIENT then
    -- Lecture par sound.PlayFile plutôt que CreateSound : un "stopsound" (console,
    -- menu admin) ou un canal volé en plein combat coupait le CreateSound sans que
    -- IsPlaying() s'en aperçoive, et la boucle ne le relançait plus jamais.
    -- "noblock" lit le mp3 en flux : plus de gel de ~260 ms à chaque relance.
    local cvActif   = CreateClientConVar("lbdh_ambiance", "1", true, false, "Ambiance oiseaux de campagne (1 = jouée, 0 = coupée)", 0, 1)
    local loopTimer = "AmbianceOiseauxLoop"

    AmbianceOiseaux = AmbianceOiseaux or {}
    local A = AmbianceOiseaux

    local function Arreter()
        if IsValid(A.canal) then A.canal:Stop() end
        A.canal = nil
    end

    local function Lancer()
        -- pas de nouvel essai pendant le chargement, ni dans les 30 s qui suivent un échec
        A.attente = RealTime() + 30

        sound.PlayFile("sound/" .. SOUND_PATH, "noplay noblock", function(canal)
            if not IsValid(canal) then return end

            A.attente = 0
            Arreter()
            if not cvActif:GetBool() then canal:Stop() return end

            A.canal = canal
            canal:EnableLooping(true)
            canal:SetVolume(SOUND_VOLUME)
            canal:Play()
        end)
    end

    local function Surveiller()
        if not cvActif:GetBool() then Arreter() return end
        if RealTime() < (A.attente or 0) then return end

        local canal = A.canal
        if not IsValid(canal) or canal:GetState() == GMOD_CHANNEL_STOPPED then
            Lancer()
        elseif canal:GetState() == GMOD_CHANNEL_PAUSED then
            canal:Play()
        end
    end

    local function Demarrer()
        Surveiller()
        timer.Create(loopTimer, 5, 0, Surveiller)
    end

    hook.Add("InitPostEntity", "AmbianceOiseauxStart", function()
        timer.Simple(2, Demarrer)
    end)

    -- Rechargement à chaud : InitPostEntity ne repasse pas
    if IsValid(LocalPlayer()) then Demarrer() end

    cvars.AddChangeCallback("lbdh_ambiance", function() Surveiller() end, "AmbianceOiseaux")

    hook.Add("ShutDown", "AmbianceOiseauxStop", function()
        timer.Remove(loopTimer)
        Arreter()
    end)
end

