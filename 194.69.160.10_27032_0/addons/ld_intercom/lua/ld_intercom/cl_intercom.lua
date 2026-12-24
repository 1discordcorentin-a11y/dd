-- oink.industries
-- lua source: addons/ld_intercom/lua/ld_intercom/cl_intercom.lua
-- Nettoie l'ancien moteur spatial lors d'un rafraîchissement Lua.
timer.Remove("LD.Intercom.SpatialAudio")
net.Receivers["ld.intercom.speakers"] = nil
net.Receivers["ld.intercom.pcm"] = nil
if SCPSNDVF then
    if IsValid(SCPSNDVF.SpeakerPanel) then SCPSNDVF.SpeakerPanel:Remove() end
    SCPSNDVF.SpeakerPanel = nil
    SCPSNDVF.SpeakerPositions = nil
    SCPSNDVF.AttachSpeakerCue = nil
end

local hudHook = "LD.Intercom"
local announcementActive = false
local startsAt
local cue
local cueSequence = 0
local countdown = {"Parlez dans 1…", "Parlez dans 2…", "Parlez dans 3…"}

--- Dessine les bandeaux d'annonce et de prise de parole pendant leur affichage.
local function PaintIntercom()
    if not LDUI then return end

    local S, C = LDUI.S, LDUI.C
    local w, h = S(300), S(44)
    if announcementActive then
        local x, y = (ScrW() - w) / 2, ScrH() - h - S(10)
        LDUI.PaintBevel(x, y, w, h, S(6), C.surface, C.border)
        draw.SimpleText("Annonce à l’intercom", "LD.Body", x + w / 2, y + h / 2, C.text,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    if startsAt then
        local seconds = math.ceil(startsAt - CurTime())
        local x, y = S(8), (ScrH() - h) / 2
        LDUI.PaintBevel(x, y, w, h, S(6), C.surface, C.border)
        local text = countdown[math.min(seconds, #countdown)] or "C’est à vous de parler !"
        local color = seconds > 0 and C.muted or C.text
        draw.SimpleText(text, "LD.Body", x + S(16), y + h / 2, color,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

--- Active le rendu uniquement lorsqu'un bandeau est visible.
local function RefreshHud()
    if announcementActive or startsAt then
        hook.Add("HUDPaint", hudHook, PaintIntercom)
    else
        hook.Remove("HUDPaint", hudHook)
    end
end

--- Joue le signal d'annonce (boolean) et invalide toute lecture précédente encore en chargement.
local function PlayCue(active)
    cueSequence = cueSequence + 1
    local sequence = cueSequence
    if IsValid(cue) then cue:Stop() end
    cue = nil

    local path = active and "sound/start_announce.mp3" or "sound/stop_announce.mp3"
    sound.PlayFile(path, "noplay", function(station)
        if sequence ~= cueSequence then
            if IsValid(station) then station:Stop() end
            return
        end
        if not IsValid(station) then
            surface.PlaySound(active and "buttons/button14.wav" or "buttons/button15.wav")
            return
        end
        cue = station
        station:SetVolume(0.2)
        station:Play()
    end)
end

net.Receive("BENPRS:SCPSOUNDVF::INTERCOM_HUD", function()
    local active = net.ReadBool()
    if announcementActive == active then return end
    announcementActive = active
    RefreshHud()
    PlayCue(active)
end)

net.Receive("BENPRS:SCPSOUNDVF::INTERCOM_HUD_SPEAK", function()
    startsAt = net.ReadBool() and net.ReadFloat() or nil
    RefreshHud()
end)

