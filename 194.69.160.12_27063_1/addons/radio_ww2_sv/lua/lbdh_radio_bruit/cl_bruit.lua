-- oink.industries
-- lua source: addons/radio_ww2_sv/lua/lbdh_radio_bruit/cl_bruit.lua
--[[----------------------------------------------------------------------------
    Sons de la radio, côté joueur.

    Le serveur envoie la liste des joueurs qu'on entend par la radio
    (sv_bruit.lua). Quand l'un d'eux se met à parler : clic, grésillement en
    boucle tant qu'il parle, puis clic de fin. Quand c'est nous qui parlons dans
    une radio : le clic seulement.

    On regarde IsSpeaking() plutôt que PlayerStartVoice : sinistrevoice renvoie
    true dans PlayerStartVoice, ce qui coupe la chaîne pour les crochets suivants.
------------------------------------------------------------------------------]]

local B = LBDH_RadioBruit

-- Sons de Military Stuff 1. Tant que le pack n'est pas republié, le clic retombe
-- sur celui du changement de fréquence et le grésillement ne joue pas.
local SON_DEBUT  = "lbdh/radio/clic_debut.wav"
local SON_FIN    = "lbdh/radio/clic_fin.wav"
local SON_BOUCLE = "lbdh/radio/gresillement.wav"
local SON_MOI    = "lbdh/radio/clic.wav"  -- le bouton seul, sans la porteuse
local SON_REPLI  = "snd_jack_job_radioswitch.wav"

local VOLUME_CLIC     = 0.8
local VOLUME_MON_CLIC = 0.5
local VOLUME_BOUCLE   = 1.0
local SILENCE = 0.35  -- une pause plus courte entre deux mots ne coupe pas la transmission
local CADENCE = 0.05

B.Ecoute = B.Ecoute or {}  -- [entindex] = true : joueurs qu'on entend par la radio
B.Etat   = B.Etat or {}    -- [entindex] = { parle = bool, vu = RealTime() du dernier IsSpeaking }

net.Receive("lbdh_radio_bruit", function()
    local ecoute = {}
    for _ = 1, net.ReadUInt(8) do
        ecoute[net.ReadUInt(8)] = true
    end
    B.Ecoute = ecoute
end)

local present = {}
local function Son(chemin)
    if present[chemin] == nil then
        present[chemin] = file.Exists("sound/" .. chemin, "GAME")
    end
    return present[chemin]
end

local function Clic(chemin, volume)
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    if not Son(chemin) then chemin = SON_REPLI end
    moi:EmitSound(chemin, 0, 100, volume, CHAN_STATIC)
end

local function Boucle(allumer)
    if allumer then
        if B.Boucle and B.Boucle:IsPlaying() then return end
        if not Son(SON_BOUCLE) then return end
        local moi = LocalPlayer()
        if not IsValid(moi) then return end
        if not B.Boucle then
            B.Boucle = CreateSound(moi, SON_BOUCLE)
            B.Boucle:SetSoundLevel(0)
        end
        B.Boucle:PlayEx(VOLUME_BOUCLE, 100)
    elseif B.Boucle and B.Boucle:IsPlaying() then
        B.Boucle:FadeOut(0.08)
    end
end

-- Mêmes conditions d'émission que les trois routages de la voix radio.
local function JEmets(moi)
    if moi:InVehicle() then
        local siege = moi:GetVehicle()
        if IsValid(siege) and siege:GetNWBool("HasRadio") then
            return siege:GetNWBool("RadioActive") and not siege:GetNWBool("MicMuted")
        end
    end

    local poste = moi:GetNWEntity("WW2FixedRadioUsing")
    if IsValid(poste) and poste.IsOperational and poste:IsOperational() then return true end

    local radio = moi:GetWeapon("wep_radio_usa_ww2")
    if IsValid(radio) and radio.GetActive and radio:GetActive() then
        return moi:GetActiveWeapon() == radio or (radio.GetEarpiece and radio:GetEarpiece())
    end
    return false
end

local prochain, jeParlais = 0, false
local VIDE = {}

hook.Add("Think", "lbdh_radio_bruit", function()
    local now = RealTime()
    if now < prochain then return end
    prochain = now + CADENCE

    local moi = LocalPlayer()
    if not IsValid(moi) then return end

    -- Module TFAR sur le serveur (sv_tfar.lua) : le « kchh » et le souffle sont
    -- déjà dans la voix filtrée, on ne garde que le clic de celui qui parle.
    local ecoute = GetGlobalBool("lbdh_radio_tfar", false) and VIDE or B.Ecoute

    local actifs = 0
    for idx in pairs(ecoute) do
        local e = B.Etat[idx]
        if not e then
            e = { parle = false, vu = -1 }
            B.Etat[idx] = e
        end
        local ply = Entity(idx)
        if IsValid(ply) and ply:IsSpeaking() then e.vu = now end

        local parle = e.vu >= 0 and now - e.vu < SILENCE
        if parle ~= e.parle then
            e.parle = parle
            Clic(parle and SON_DEBUT or SON_FIN, VOLUME_CLIC)
        end
        if parle then actifs = actifs + 1 end
    end

    -- sorti de la liste (fréquence changée, radio éteinte...) : on referme proprement
    for idx, e in pairs(B.Etat) do
        if not ecoute[idx] then
            if e.parle then Clic(SON_FIN, VOLUME_CLIC) end
            B.Etat[idx] = nil
        end
    end

    Boucle(actifs > 0)

    local jeParle = moi:IsSpeaking() and JEmets(moi) or false
    if jeParle and not jeParlais then Clic(SON_MOI, VOLUME_MON_CLIC) end
    jeParlais = jeParle
end)

