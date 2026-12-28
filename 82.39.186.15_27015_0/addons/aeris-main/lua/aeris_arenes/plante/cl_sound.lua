-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/plante/cl_sound.lua
local DIR = "sound/pokemon/turffield/"
local FADE = 1.5
local volume = CreateClientConVar("turffield_volume", "0.7", true, false, "Volume des sons de Turffield (0-1)")

local ZONE_LAYERS = {
    hall = { { intro = "hall_musique_intro", loop = "hall_musique_boucle", vol = 1 },
             { intro = "hall_fond_intro", loop = "hall_fond_boucle", vol = 0.8 } },
    epreuve = { { intro = "epreuve_musique_intro", loop = "epreuve_musique_boucle", vol = 1 },
                { intro = "hall_fond_intro", loop = "hall_fond_boucle", vol = 0.8 },
                { loop = "epreuve_ambiance", vol = 0.9 } },
    stade = { { loop = "stade_foule_a", vol = 0.7 },
              { loop = "stade_foule_b", vol = 0.6 } },
}
local BATTLE_LAYERS = {
    combat = { intro = "combat_intro", loop = "combat_boucle", vol = 1 },
    final = { intro = "combat_final_intro", loop = "combat_final_boucle", vol = 1 },
    victoire = { intro = "victoire_intro", loop = "victoire_boucle", vol = 1 },
}
local CHEERS = { "stade_acclamation_1", "stade_acclamation_2", "stade_acclamation_3", "stade_acclamation_4" }

local playing = {}
local battle = nil
local nextCheer = 0

local function open(file, looping, cb)
    sound.PlayFile(DIR .. file .. ".ogg", "noplay noblock", function(ch)
        if not IsValid(ch) then return end
        ch:EnableLooping(looping)
        cb(ch)
    end)
end

local function startLayer(key, def)
    local st = { def = def, gain = 0, target = 1 }
    playing[key] = st
    local function playLoop()
        open(def.loop, true, function(ch)
            if playing[key] ~= st then ch:Stop() return end
            st.ch, st.phase = ch, "loop"
            ch:SetVolume(0) ch:Play()
        end)
    end
    if def.intro then
        open(def.intro, false, function(ch)
            if playing[key] ~= st then ch:Stop() return end
            st.ch, st.phase = ch, "intro"
            st.onEnd = playLoop
            ch:SetVolume(0) ch:Play()
        end)
    else
        playLoop()
    end
end

local function wanted()
    local pos = LocalPlayer():GetPos()
    local zone
    for name, box in pairs(AerisArenes.TURFFIELD_ZONES or {}) do
        if pos:WithinAABox(box[1], box[2]) then zone = name break end
    end
    local want = {}
    for i, def in ipairs(ZONE_LAYERS[zone] or {}) do
        want[zone .. i] = def
    end
    if zone == "stade" and battle then want["battle_" .. battle] = BATTLE_LAYERS[battle] end
    return want, zone
end

local nextCheck = 0
hook.Add("Think", "aeris/arenes/plante/sound", function()
    if game.GetMap() ~= AerisArenes.MAP or not IsValid(LocalPlayer()) then return end
    local now = RealTime()
    if now >= nextCheck then
        nextCheck = now + 0.5
        local want = wanted()
        for key, st in pairs(playing) do
            if not want[key] then st.target = 0 end
        end
        for key, def in pairs(want) do
            if not playing[key] then startLayer(key, def) else playing[key].target = 1 end
        end
    end
    local master = math.Clamp(volume:GetFloat(), 0, 1)
    for key, st in pairs(playing) do
        st.gain = math.Approach(st.gain, st.target, FrameTime() / FADE)
        local ch = st.ch
        if IsValid(ch) then
            if st.phase == "intro" and ch:GetState() == GMOD_CHANNEL_STOPPED and st.onEnd then
                local f = st.onEnd
                st.onEnd = nil
                f()
            end
            ch:SetVolume(st.gain * st.def.vol * master)
        end
        if st.target == 0 and st.gain == 0 then
            if IsValid(ch) then ch:Stop() end
            playing[key] = nil
        end
    end
    if playing.stade1 and now >= nextCheer then
        nextCheer = now + math.Rand(8, 20)
        open(CHEERS[math.random(#CHEERS)], false, function(ch)
            ch:SetVolume(math.Rand(0.4, 0.8) * master)
            ch:Play()
        end)
    end
end)

net.Receive("aeris/arenes/plante/combat", function()
    local mode = net.ReadString()
    battle = BATTLE_LAYERS[mode] and mode or nil
    for key, st in pairs(playing) do
        if key:sub(1, 7) == "battle_" and key ~= "battle_" .. tostring(battle) then st.target = 0 end
    end
end)

