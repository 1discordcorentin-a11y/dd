-- oink.industries
-- lua source: lua/autorun/client/mrp_vocal_releve_cl.lua
-- Relevé vocal côté joueur (observation seule) : compte les appels SetVoiceVolumeScale sans rien changer,
-- mesure images/s et saccades, et envoie un résumé toutes les 30 s. Aucune action demandée au joueur.
local NET = "MRP.VocalReleve"
local SEND_EVERY = 30
local enabled = CreateConVar("mrp_vocal_releve", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Relevé vocal (0 = coupé)")

local PLAYER = FindMetaTable("Player")
local original = PLAYER._mrpVocalReleveOriginal or PLAYER.SetVoiceVolumeScale
PLAYER._mrpVocalReleveOriginal = original

local calls, callsTalking, callsVehicle, perSpeaker = 0, 0, 0, {}

function PLAYER:SetVoiceVolumeScale(...)
    if enabled:GetBool() then
        calls = calls + 1

        if self.IsSpeaking and self:IsSpeaking() then callsTalking = callsTalking + 1 end

        local me = LocalPlayer()

        if self:InVehicle() or (IsValid(me) and me:InVehicle()) then callsVehicle = callsVehicle + 1 end

        local uid = self:UserID()
        perSpeaker[uid] = (perSpeaker[uid] or 0) + 1
    end

    return original(self, ...)
end

local frames, frameMax, hitches, unfocused, elapsed = 0, 0, 0, 0, 0
local talking, talkTime, talkFrames = false, 0, 0

-- Durée d'image = écart SysTime() entre deux Think client (un Think par image rendue, même hors focus ;
-- RealFrameTime() peut valoir 0 sur certains postes). Premier écart ignoré. Écart > MAX_FRAME (chargement,
-- pause) : ni image ni saccade ; compté hors focus seulement si le jeu n'a pas le focus.
local MAX_FRAME = 5
local lastFrameAt

local function onThink()
    local now = SysTime()
    local dt = lastFrameAt and now - lastFrameAt
    lastFrameAt = now

    if not dt or dt <= 0 then return end

    if dt > MAX_FRAME then
        if not system.HasFocus() then unfocused = unfocused + dt end
        return
    end

    frames = frames + 1
    elapsed = elapsed + dt

    if dt > frameMax then frameMax = dt end

    if dt > 0.1 then hitches = hitches + 1 end

    if not system.HasFocus() then unfocused = unfocused + dt end

    if talking then
        talkTime = talkTime + dt
        talkFrames = talkFrames + 1
    end
end

-- Enregistré au chargement puis de nouveau une fois la bibliothèque de hooks du gamemode en place.
local function install()
    hook.Add("PlayerStartVoice", "MRP.VocalReleve", function(ply) if ply == LocalPlayer() then talking = true end end)
    hook.Add("PlayerEndVoice", "MRP.VocalReleve", function(ply) if ply == LocalPlayer() then talking = false end end)
    hook.Add("Think", "MRP.VocalReleve", onThink)
end

install()
timer.Simple(0, install)
hook.Add("InitPostEntity", "MRP.VocalReleve", install)

-- Compteurs de la réparation automatique (mrp_voix_reparation.lua), envoyés en écart depuis le dernier résumé.
-- Lu seulement si la réparation est installée : le relevé marche sans elle.
local REPAIR_KEYS = {"apparitions", "bloquees", "retablies", "ignorees"}
local repairLast = {}

local function repairDeltas()
    local r = MRP_VOIX_REPARATION

    if not istable(r) then return nil end

    local out = {}

    for i, key in ipairs(REPAIR_KEYS) do
        local v = tonumber(r[key]) or 0
        out[i] = math.max(0, v - (repairLast[key] or 0))
        repairLast[key] = v
    end

    return out
end

-- Observation de ce qui s'accumule chez le joueur au fil des heures (lu une fois par résumé, rien de modifié) :
-- mémoire Lua, entités, modèles client vivants et créés (détour qui ne fait que compter), minuteurs nommés
-- encore actifs, nombre de hooks sur quelques événements coûteux.
local OBS_EVENTS = {"Think", "Tick", "HUDPaint", "PostDrawOpaqueRenderables", "PostDrawTranslucentRenderables",
    "PreDrawHalos", "PrePlayerDraw", "PostPlayerDraw", "RenderScreenspaceEffects", "CalcView"}
local OBS_MAX_TIMERS = 5000
local liveModels = setmetatable({}, {__mode = "k"})
local modelsCreated = 0
local timerNames, timerCount = {}, 0

local function track(fn)
    return function(...)
        local ent = fn(...)

        if ent then
            modelsCreated = modelsCreated + 1
            liveModels[ent] = true
        end

        return ent
    end
end

if not MRP_VOCAL_OBS_WRAPPED then
    MRP_VOCAL_OBS_WRAPPED = true
    ClientsideModel = track(ClientsideModel)

    if ents.CreateClientProp then ents.CreateClientProp = track(ents.CreateClientProp) end

    local create = timer.Create

    timer.Create = function(name, ...)
        if name ~= nil and not timerNames[name] and timerCount < OBS_MAX_TIMERS then
            timerNames[name] = true
            timerCount = timerCount + 1
        end

        return create(name, ...)
    end
end

local function observe()
    local live = 0

    for ent in pairs(liveModels) do
        if IsValid(ent) then live = live + 1 else liveModels[ent] = nil end
    end

    local timers = 0

    for name in pairs(timerNames) do
        if timer.Exists(name) then timers = timers + 1 end
    end

    local all = hook.GetTable()
    local counts = {}

    for i, event in ipairs(OBS_EVENTS) do counts[i] = table.Count(all[event] or {}) end

    local created = modelsCreated
    modelsCreated = 0

    return math.Round(collectgarbage("count")), ents.GetCount(), live, created, timers, counts
end

local function reset()
    calls, callsTalking, callsVehicle, perSpeaker = 0, 0, 0, {}
    frames, frameMax, hitches, unfocused, elapsed = 0, 0, 0, 0, 0
    talkTime, talkFrames = 0, 0
end

-- Un résumé toutes les SEND_EVERY s, le premier SEND_EVERY s après l'apparition du joueur. Envoyé même jeu en
-- arrière-plan (la part de temps hors focus est un champ). La durée vient de l'horloge réelle, pas du Think :
-- un résumé part même si aucune image n'a été comptée (images/s = 0), et rien n'est abandonné en silence.
local CHECK_EVERY = 5
local windowStart, firstSent

local function sendSummary()
    local now = RealTime()
    local span = now - windowStart

    if span <= 0 then return end

    -- Images/s sur le temps mesuré image par image ; part hors focus sur la durée réelle de la fenêtre.
    local measured = elapsed > 0 and elapsed or span

    local top = {}

    for uid, c in pairs(perSpeaker) do top[#top + 1] = {uid, c} end

    table.sort(top, function(a, b) return a[2] > b[2] end)

    net.Start(NET)
    net.WriteUInt(0, 2)
    net.WriteUInt(math.min(1023, math.Round(frames / measured)), 10)
    net.WriteUInt(math.min(4095, math.Round(frameMax * 1000)), 12)
    net.WriteUInt(math.min(1023, hitches), 10)
    net.WriteUInt(math.min(100, math.Round(100 * math.min(unfocused, span) / span)), 7)
    net.WriteUInt(math.min(63, math.Round(talkTime)), 6)
    net.WriteUInt(talkTime > 0 and math.min(1023, math.Round(talkFrames / talkTime)) or 0, 10)
    net.WriteUInt(math.min(4095, calls), 12)
    net.WriteUInt(math.min(4095, callsTalking), 12)
    net.WriteUInt(math.min(4095, callsVehicle), 12)

    local n = math.min(#top, 8)
    net.WriteUInt(n, 6)

    for i = 1, n do
        net.WriteUInt(top[i][1] % 65536, 16)
        net.WriteUInt(math.min(4095, top[i][2]), 12)
    end

    local repair = repairDeltas()
    net.WriteBool(repair ~= nil)

    if repair then
        for i = 1, #REPAIR_KEYS do net.WriteUInt(math.min(255, repair[i]), 8) end
    end

    local luaKb, entities, live, created, timers, counts = observe()
    net.WriteUInt(math.min(4194303, luaKb), 22)
    net.WriteUInt(math.min(65535, entities), 16)
    net.WriteUInt(math.min(65535, live), 16)
    net.WriteUInt(math.min(65535, created), 16)
    net.WriteUInt(math.min(16383, timers), 14)
    net.WriteUInt(#counts, 5)

    for i = 1, #counts do net.WriteUInt(math.min(1023, counts[i]), 10) end

    net.SendToServer()
    reset()
    windowStart = now

    if not firstSent then
        firstSent = true
        MsgN("[Relevé vocal] premier résumé envoyé au serveur.")
    end
end

timer.Create("MRP.VocalReleve.Send", CHECK_EVERY, 0, function()
    if not enabled:GetBool() then
        reset()
        windowStart = nil
        return
    end

    -- Joueur pas encore prêt : on réessaie au passage suivant, la fenêtre commence quand il l'est.
    if not IsValid(LocalPlayer()) then return end

    if not windowStart then
        reset()
        windowStart = RealTime()
        return
    end

    -- Le premier part au plus tard SEND_EVERY s après l'apparition (la fenêtre a pu démarrer jusqu'à CHECK_EVERY s après).
    if RealTime() - windowStart >= (firstSent and SEND_EVERY or SEND_EVERY - CHECK_EVERY) - 0.5 then sendSummary() end
end)

-- Facultatif (personne n'est obligé) : « mrp_gresille » en console note l'heure d'un grésillement entendu.
concommand.Add("mrp_gresille", function()
    if not enabled:GetBool() then return end

    net.Start(NET)
    net.WriteUInt(1, 2)
    net.SendToServer()
    chat.AddText(Color(218, 179, 89), "[Voix] ", Color(235, 240, 246), "Grésillement noté, merci.")
end)

