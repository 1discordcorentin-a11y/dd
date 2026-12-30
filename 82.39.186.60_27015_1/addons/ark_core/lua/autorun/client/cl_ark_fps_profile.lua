-- oink.industries
-- lua source: addons/ark_core/lua/autorun/client/cl_ark_fps_profile.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- MINI-PROFILEUR FPS CLIENT
--
--   ark_fps_profile [secondes] [all]
--
--   * Mesure pendant N secondes (defaut 5, clamp 1-30) la duree inclusive
--     de CHAQUE hook nomme (event > nom) via un wrapper SysTime()
--     pose par hook.Add sous la MEME cle, puis restaure l'original.
--   * Print un top-20 en console : total ms, % fenetre, ms/frame,
--     calls, ms/call, peak — plus un agrege par event.
--   * "all" instrumente TOUS les events presents dans hook.GetTable()
--     (defaut : liste ciblee per-frame rendu/HUD/anim/logique).
--   * Relancer la commande pendant la mesure = arret anticipe + rapport.
--
--   ZERO COUT quand inactif : au repos ce fichier n'enregistre
--   qu'un concommand — aucun hook, aucun timer, aucune alloc.
--
--   Les durees des hooks incluent leurs appels moteur synchrones. Le GPU
--   n'est pas isole ; entites, timers et interfaces peuvent aussi couter
--   hors des hooks. Le rapport complet est conserve dans DATA/ark_fps_profiles.
-- ───────────────────────────────────────────────────────────────

if SERVER then return end

local TOP_N         = 20
local TOP_EVENTS    = 10
local PROFILE_TIMER = "ARK_FPSProfile_Stop"
local FRAME_HOOK    = "ARK_FPSProfile_Frames"

-- Events per-frame cibles par defaut (client)
local DEFAULT_EVENTS = {
    -- Logique per-frame
    "Think", "Tick", "PlayerTick",
    "CreateMove", "StartCommand", "FinishMove", "Move", "SetupMove",
    "CalcView", "CalcViewModelView", "InputMouseApply",
    -- Animation : fire PAR JOUEUR par frame -> scaling haut pop
    "CalcMainActivity", "TranslateActivity", "UpdateAnimation",
    "GrabEarAnimation", "MouthMoveAnimation", "DoAnimationEvent",
    -- Rendu monde
    "PreRender", "PostRender", "RenderScene", "NeedsDepthPass",
    "PreDrawSkyBox", "PostDraw2DSkyBox",
    "PreDrawOpaqueRenderables", "PostDrawOpaqueRenderables",
    "PreDrawTranslucentRenderables", "PostDrawTranslucentRenderables",
    "PreDrawEffects", "PostDrawEffects", "PreDrawHalos",
    "RenderScreenspaceEffects", "DrawMonitors",
    -- Rendu joueurs / viewmodel : fire PAR JOUEUR RENDU par frame
    "PrePlayerDraw", "PostPlayerDraw",
    "PreDrawViewModel", "PostDrawViewModel",
    "PreDrawPlayerHands", "PostDrawPlayerHands",
    -- HUD
    "HUDPaint", "HUDPaintBackground", "HUDShouldDraw",
    "HUDDrawTargetID", "HUDDrawScoreBoard", "DrawDeathNotice",
    "PreDrawHUD", "PostDrawHUD", "DrawOverlay",
}

local Active          = false
local Stats           = nil   -- { {event, label, time, calls, peak}, ... }
local Wrapped         = nil   -- { {event, key, wrapper, original}, ... }
local Frames          = 0
local PlyDraws        = 0
local UniquePlyDraws  = 0
local DrawnFrame      = {}
local WorstFrame      = 0
local T0              = 0
local PerCallOverhead = 0
local DrawRoutes, RouteNames, FrameDurations = {}, {}, {}
local SceneViews = {}   -- vues de scene (PreDrawOpaqueRenderables) par cible / profondeur
local SceneStart
local LastFrameTime, CountedFrame

local function SceneSnapshot()
    local snapshot = {map = game.GetMap(), width = ScrW(), height = ScrH(),
        players = player.GetCount(), classes = {}, settings = {}, states = {},
        lua_memory_kb = collectgarbage("count")}
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) then
            local class = ent:GetClass()
            snapshot.classes[class] = (snapshot.classes[class] or 0) + 1
        end
    end
    for _, name in ipairs({"fps_max", "mat_vsync", "gmod_mcore_test", "mat_queue_mode",
        "ark_personnages_lod", "ark_personnages_lod_distance", "ark_personnages_lod_distance2",
        "ark_cosmetic_cull_dist", "ark_hide_cosmetics", "ark_face_anim"}) do
        local cv = GetConVar(name)
        if cv then snapshot.settings[name] = cv:GetString() end
    end
    local lp = LocalPlayer()
    if IsValid(lp) then
        for _, name in ipairs({"ARK_InStaffMode", "KetsuryuganActive", "KibutsujiPupilleActive",
            "Ark_IzunoPupilleActive", "MugenPupilsActive"}) do
            snapshot.states[name] = lp:GetNWBool(name, false)
        end
    end
    return snapshot
end

-- Drapeaux STUDIO_* (studio.h du SDK Source) : ce que le moteur dessine a ce passage.
local band = bit.band
local PASSES = {
    {0x40000000, "ombre (profondeur)"},  -- STUDIO_SHADOWDEPTHTEXTURE
    {0x20000000, "ombre (texture)"},     -- STUDIO_SHADOWTEXTURE
    {0x08000000, "profondeur SSAO"},     -- STUDIO_SSAODEPTHTEXTURE
    {0x80000000, "translucide"},         -- STUDIO_TRANSPARENCY
}
local function NaturePassage(flags)
    flags = tonumber(flags) or 0
    for i = 1, #PASSES do
        if band(flags, PASSES[i][1]) ~= 0 then return PASSES[i][2] end
    end
    return band(flags, 0x01) ~= 0 and "opaque" or "sans STUDIO_RENDER"
end

local function CountPlayerRoute(ply, frame, flags)
    local kind = "scene / autre"
    if ARK_OutlinePass then
        kind = "contour pupille"
    elseif halo and halo.RenderedEntity and IsValid(halo.RenderedEntity()) then
        kind = "halo moteur"
    end
    local target = render.GetRenderTarget()
    if target then
        local name = RouteNames[target]
        if not name then name = string.sub(target:GetName(), 1, 96); RouteNames[target] = name end
        kind = kind .. " | " .. name
    end
    kind = kind .. " | " .. NaturePassage(flags) .. " 0x" .. bit.tohex(tonumber(flags) or 0, 8)
    local route = DrawRoutes[kind]
    if not route then
        route = {name = kind, calls = 0, unique = 0, seen = setmetatable({}, {__mode = "k"})}
        DrawRoutes[kind] = route
    end
    route.calls = route.calls + 1
    if route.seen[ply] ~= frame then
        route.seen[ply] = frame
        route.unique = route.unique + 1
    end
end

local function ViewsForReport()
    local result = {}
    for name, n in pairs(SceneViews) do result[#result + 1] = {name = name, calls = n} end
    table.sort(result, function(a, b) return a.calls > b.calls end)
    return result
end

local function RoutesForReport()
    local result = {}
    for _, route in pairs(DrawRoutes) do
        result[#result + 1] = {name = route.name, calls = route.calls, unique = route.unique}
    end
    table.sort(result, function(a, b) return a.calls > b.calls end)
    return result
end

local function Percentile(fraction)
    if #FrameDurations == 0 then return 0 end
    return FrameDurations[math.max(1, math.ceil(#FrameDurations * fraction))] * 1000
end

-- Estime le cout propre du wrapper (2x SysTime + compta) pour l'afficher
local function Calibrate()
    local dummy = { time = 0, calls = 0, peak = 0 }
    local n = 50000
    local t0 = SysTime()
    for _ = 1, n do
        local a  = SysTime()
        local dt = SysTime() - a
        dummy.time  = dummy.time + dt
        dummy.calls = dummy.calls + 1
        if dt > dummy.peak then dummy.peak = dt end
    end
    return (SysTime() - t0) / n
end

local function WrapAll(events)
    Stats, Wrapped = {}, {}
    local ht = hook.GetTable()

    for _, event in ipairs(events) do
        local hooks = ht[event]
        if hooks then
            for name, fn in pairs(hooks) do
                local info = debug.getinfo(fn, "S") or {}
                local stat = {
                    event = event,
                    label = isstring(name) and name or tostring(name),
                    time  = 0,
                    calls = 0,
                    peak  = 0,
                    source = info.short_src,
                    line = info.linedefined,
                }
                -- Wrapper sous la MEME cle (string OU objet) : semantique
                -- identique (auto-remove sur entite invalide preservee).
                local wrapper = function(...)
                    local t0 = SysTime()
                    local a, b, c, d, e, f = fn(...)
                    local dt = SysTime() - t0
                    stat.time  = stat.time + dt
                    stat.calls = stat.calls + 1
                    if dt > stat.peak then stat.peak = dt end
                    return a, b, c, d, e, f
                end

                Stats[#Stats + 1]     = stat
                Wrapped[#Wrapped + 1] = { event = event, key = name, wrapper = wrapper, original = fn }
                hook.Add(event, name, wrapper)
            end
        end
    end
end

local function RestoreAll()
    local ht = hook.GetTable()
    for _, w in ipairs(Wrapped) do
        local cur = ht[w.event] and ht[w.event][w.key]
        -- On ne restaure QUE si c'est encore notre wrapper : si l'addon a
        -- remove/re-add son hook pendant la fenetre, on ne l'ecrase pas.
        if cur == w.wrapper then
            hook.Add(w.event, w.key, w.original)
        end
    end
    hook.Remove("PostRender",     FRAME_HOOK)
    hook.Remove("PostPlayerDraw", FRAME_HOOK)
    hook.Remove("PreDrawOpaqueRenderables", FRAME_HOOK)
end

local function Report(elapsed)
    local fps     = Frames / math.max(elapsed, 0.001)
    local frameMs = Frames > 0 and (elapsed * 1000 / Frames) or 0

    table.sort(Stats, function(a, b) return a.time > b.time end)
    table.sort(FrameDurations)

    local totalCalls, totalTime, activeHooks = 0, 0, 0
    for _, s in ipairs(Stats) do
        totalCalls = totalCalls + s.calls
        totalTime  = totalTime + s.time
        if s.calls > 0 then activeHooks = activeHooks + 1 end
    end
    local overheadMs = PerCallOverhead * totalCalls * 1000

    local cHead = Color(255, 170, 60)
    local cRow  = Color(210, 210, 210)
    local cDim  = Color(130, 130, 130)

    MsgC(cHead, "\n=================================================================================================\n")
    MsgC(cHead, string.format(" ARK FPS PROFILE | fenetre %.2fs | %d frames | %.1f FPS moy | %.2f ms/frame | pire frame %.1f ms\n",
        elapsed, Frames, fps, frameMs, WorstFrame * 1000))
    MsgC(cHead, string.format(" passages joueurs/frame (moy) : %.1f | hooks instrumentes : %d (%d actifs) | temps cumule des hooks : %.1f ms (%.1f%% de la fenetre)\n",
        Frames > 0 and (PlyDraws / Frames) or 0, #Stats, activeHooks, totalTime * 1000,
        totalTime / math.max(elapsed, 0.001) * 100))
    MsgC(cDim, string.format(" joueurs distincts rendus/frame (moy) : %.1f | passages par joueur : %.2f\n",
        Frames > 0 and UniquePlyDraws / Frames or 0,
        UniquePlyDraws > 0 and PlyDraws / UniquePlyDraws or 0))
    MsgC(cDim, string.format(" overhead instrumentation estime : ~%.1f ms au total (%.2f us/appel, inclus dans les chiffres)\n",
        overheadMs, PerCallOverhead * 1e6))
    MsgC(cDim, string.format(" intervalles entre frames : mediane %.2f ms | p95 %.2f ms | p99 %.2f ms (%d echantillons)\n",
        Percentile(0.5), Percentile(0.95), Percentile(0.99), #FrameDurations))
    MsgC(cDim, string.format(" contexte : %s | %dx%d | %d joueurs connectes | staff %s\n",
        SceneStart.map, SceneStart.width, SceneStart.height, SceneStart.players,
        tostring(SceneStart.states.ARK_InStaffMode or false)))
    for _, route in ipairs(RoutesForReport()) do
        MsgC(cDim, string.format(" rendu %-48s : %.1f passages/frame | %.2f passages/joueur dans ce contexte\n",
            route.name, Frames > 0 and route.calls / Frames or 0,
            route.unique > 0 and route.calls / route.unique or 0))
    end
    for _, v in ipairs(ViewsForReport()) do
        MsgC(cDim, string.format(" vue de scene %-41s : %.2f par frame\n", v.name, Frames > 0 and v.calls / Frames or 0))
    end
    MsgC(cHead, "=================================================================================================\n")
    MsgC(cRow, string.format(" %-3s %9s %6s %9s %9s %8s %8s  %s\n",
        "#", "total ms", "%fen", "ms/frame", "calls", "ms/call", "peak ms", "event > nom"))

    local shown = 0
    for _, s in ipairs(Stats) do
        if s.calls > 0 then
            shown = shown + 1
            local label = s.event .. " > " .. s.label
            if #label > 72 then label = string.sub(label, 1, 69) .. "..." end
            MsgC(shown <= 5 and cHead or cRow, string.format(" %-3d %9.2f %6.2f %9.4f %9d %8.4f %8.3f  %s\n",
                shown,
                s.time * 1000,
                s.time / math.max(elapsed, 0.001) * 100,
                Frames > 0 and (s.time * 1000 / Frames) or 0,
                s.calls,
                s.time * 1000 / s.calls,
                s.peak * 1000,
                label))
            if shown >= TOP_N then break end
        end
    end
    if shown == 0 then
        MsgC(cDim, " (aucun hook appele pendant la fenetre)\n")
    end

    -- Agrege par event
    local byEvent, order = {}, {}
    for _, s in ipairs(Stats) do
        if s.calls > 0 then
            local e = byEvent[s.event]
            if not e then
                e = { event = s.event, time = 0, calls = 0, hooks = 0 }
                byEvent[s.event] = e
                order[#order + 1] = e
            end
            e.time  = e.time + s.time
            e.calls = e.calls + s.calls
            e.hooks = e.hooks + 1
        end
    end
    table.sort(order, function(a, b) return a.time > b.time end)

    MsgC(cDim, "-------------------------------------------------------------------------------------------------\n")
    MsgC(cRow, " PAR EVENT (agrege)\n")
    for i = 1, math.min(#order, TOP_EVENTS) do
        local e = order[i]
        MsgC(cRow, string.format(" %9.2f ms %6.2f%%fen %9.4f ms/frame  %-34s (%d hooks, %d calls)\n",
            e.time * 1000,
            e.time / math.max(elapsed, 0.001) * 100,
            Frames > 0 and (e.time * 1000 / Frames) or 0,
            e.event,
            e.hooks, e.calls))
    end

    MsgC(cDim, "-------------------------------------------------------------------------------------------------\n")
    MsgC(cDim, " Pre/PostPlayerDraw comptent les passages de rendu, y compris contours et vues secondaires.\n")
    MsgC(cDim, " CalcMainActivity/UpdateAnimation concernent aussi des joueurs du PVS hors ecran.\n")
    MsgC(cDim, " Durees inclusives : les appels moteur synchrones sont inclus ; les hooks imbriques peuvent compter deux fois.\n")
    MsgC(cDim, " GPU non isole. Hors hooks instrumentes : entites, net.Receive, timers et vgui Paint.\n")
    MsgC(cDim, " Les contextes de rendu ne prouvent pas la cause de chaque passe (notamment les reflets moteur).\n")
    MsgC(cDim, " Le cout supplementaire des compteurs de contexte n'est pas inclus dans l'estimation du wrapper.\n")
    MsgC(cHead, "=================================================================================================\n\n")
end

local function SaveLocalReport(elapsed)
    local data = {
        version = "2026-09-14", timestamp = os.time(), elapsed_s = elapsed,
        frames = Frames, fps = Frames / math.max(elapsed, 0.001),
        worst_frame_ms = WorstFrame * 1000, p50_ms = Percentile(0.5),
        p95_ms = Percentile(0.95), p99_ms = Percentile(0.99),
        player_draws = PlyDraws, unique_player_frames = UniquePlyDraws,
        routes = RoutesForReport(), views = ViewsForReport(), hooks = Stats,
        scene_start = SceneStart, scene_end = SceneSnapshot(),
        wrapper_us_per_call = PerCallOverhead * 1000000,
        timing = "inclusive; nested hooks may overlap; GPU not isolated"
    }
    local json = util.TableToJSON(data, true)
    if not json then print("[ARK Profile] Echec de la sauvegarde JSON locale.") return end
    local path = "ark_fps_profiles/ark_fps_" .. os.date("%Y%m%d_%H%M%S") .. "_" .. FrameNumber() .. ".json"
    file.CreateDir("ark_fps_profiles")
    file.Write(path, json)
    print("[ARK Profile] Rapport complet : garrysmod/data/" .. path)
end

-- Remontee du resume au serveur (-> data/ark_fps_profiles/*.jsonl, ingere par
-- le monitoring). Le profil complet reste dans le JSON client ; le serveur ne
-- recoit que le condense (~600 octets). Killswitch : ark_fps_profile_report 0.
local cvReport = CreateClientConVar("ark_fps_profile_report", "1", true, false,
    "1 = envoyer le resume de ark_fps_profile au serveur (monitoring)")

local function SendReport(elapsed)
    if not cvReport:GetBool() then return end
    if not Stats or Frames <= 0 then return end

    local totalTime = 0
    for _, s in ipairs(Stats) do totalTime = totalTime + s.time end

    -- Stats est deja trie par temps decroissant (Report). Top 10 actifs.
    local top, n = {}, 0
    for _, s in ipairs(Stats) do
        if s.calls > 0 then
            n = n + 1
            top[n] = s
            if n >= 10 then break end
        end
    end

    net.Start("ARK_FPSProfile_Report")
        net.WriteFloat(elapsed)
        net.WriteUInt(math.min(Frames, 65535), 16)
        net.WriteFloat(WorstFrame * 1000)
        net.WriteFloat(PlyDraws / Frames)
        net.WriteFloat(totalTime * 1000)
        net.WriteUInt(n, 4)
        for i = 1, n do
            local s = top[i]
            net.WriteString(string.sub(s.event, 1, 40))
            net.WriteString(string.sub(s.label, 1, 56))
            net.WriteFloat(s.time * 1000)
            net.WriteUInt(math.min(s.calls, 16777215), 24)
        end
    net.SendToServer()
end

local function StopProfile()
    if not Active then return end
    Active = false
    timer.Remove(PROFILE_TIMER)

    local elapsed = SysTime() - T0
    RestoreAll()
    Report(elapsed)
    SaveLocalReport(elapsed)
    SendReport(elapsed)

    Stats, Wrapped = nil, nil
    DrawRoutes, RouteNames, FrameDurations, DrawnFrame = {}, {}, {}, {}
    SceneViews = {}
    SceneStart = nil
end

concommand.Add("ark_fps_profile", function(_, _, args)
    if Active then
        print("[ARK Profile] Mesure en cours -> arret anticipe + rapport.")
        StopProfile()
        return
    end

    local dur  = math.Clamp(tonumber(args and args[1]) or 5, 1, 30)
    local mode = string.lower(args and args[2] or "")

    local events
    if mode == "all" then
        events = {}
        for event in pairs(hook.GetTable()) do
            events[#events + 1] = event
        end
    else
        events = DEFAULT_EVENTS
    end

    PerCallOverhead = Calibrate()
    Frames, PlyDraws, WorstFrame = 0, 0, 0
    UniquePlyDraws, DrawnFrame = 0, setmetatable({}, {__mode = "k"})
    DrawRoutes, RouteNames, FrameDurations = {}, {}, {}
    SceneViews = {}
    LastFrameTime, CountedFrame = nil, nil
    SceneStart = SceneSnapshot()

    WrapAll(events)

    -- Compteurs frame / joueurs rendus (ajoutes APRES WrapAll -> non instrumentes)
    hook.Add("PostRender", FRAME_HOOK, function()
        local frame = FrameNumber()
        if CountedFrame == frame then return end
        CountedFrame = frame
        Frames = Frames + 1
        local now = SysTime()
        if LastFrameTime then
            local ft = now - LastFrameTime
            FrameDurations[#FrameDurations + 1] = ft
            if ft > WorstFrame then WorstFrame = ft end
        end
        LastFrameTime = now
    end)
    -- Chaque rendu de la scene (vue principale, reflet/refraction d'eau, passe
    -- de profondeur, ciel 3D) : combien par image, et vers quelle cible.
    hook.Add("PreDrawOpaqueRenderables", FRAME_HOOK, function(depth, skybox, sky3d)
        local target = render.GetRenderTarget()
        local name = target and (RouteNames[target] or string.sub(target:GetName(), 1, 40)) or "ecran"
        if target and not RouteNames[target] then RouteNames[target] = name end
        name = name .. (depth and " | profondeur" or "") .. ((skybox or sky3d) and " | ciel 3D" or "")
        SceneViews[name] = (SceneViews[name] or 0) + 1
    end)
    hook.Add("PostPlayerDraw", FRAME_HOOK, function(ply, flags)
        PlyDraws = PlyDraws + 1
        local frame = FrameNumber()
        if DrawnFrame[ply] ~= frame then
            DrawnFrame[ply] = frame
            UniquePlyDraws = UniquePlyDraws + 1
        end
        CountPlayerRoute(ply, frame, flags)
    end)

    T0     = SysTime()
    Active = true

    print(string.format("[ARK Profile] Mesure %ds sur %d hooks (%s events)... Relancer ark_fps_profile pour arreter avant.",
        dur, #Stats, mode == "all" and "TOUS les" or tostring(#events)))

    timer.Create(PROFILE_TIMER, dur, 1, StopProfile)
end, nil, "Profile la duree des hooks pendant N secondes (defaut 5). Usage: ark_fps_profile [secondes] [all]")

