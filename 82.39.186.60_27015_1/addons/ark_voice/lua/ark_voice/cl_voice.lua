-- oink.industries
-- lua source: addons/ark_voice/lua/ark_voice/cl_voice.lua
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

if not CLIENT then return end

local showRangeUntil = 0
local currentRange = 350      
local currentModeName = "Normal"
local currentModeIndex = 2

local VOICE_MODES_CLIENT = {
    { name = "Chuchoter", range = 100,  color = Color(170, 170, 170) },
    { name = "Normal",    range = 350,  color = Color(255, 255, 255) },
    { name = "Crier",     range = 1700, color = Color(255, 100, 100) },
}

local MODE_COL_VEC = {
    [1] = Vector(135, 206, 250), 
    [2] = Vector(135, 206, 250), 
    [3] = Vector(255, 100, 100), 
}
local DOME_COL     = Color(135, 206, 250, 40)
local WALL_COL     = Color(135, 206, 250, 220)
local WALL_HEIGHT  = 48     
local ANIM_LERP    = 0.6    
local DISPLAY_TIME = 5      

local rangeAnim = nil

local function CopyColVec(v)
    return Vector(v.x, v.y, v.z)
end

local function ARK_VOICE_StartRangeAnim(oldRange, newRange, oldIndex, newIndex)
    local startR = (oldRange and oldRange > 0) and oldRange or newRange
    rangeAnim = {
        start     = SysTime(),
        duration  = ANIM_LERP,
        curRadius = startR,
        tgtRadius = newRange,
        curColor  = CopyColVec(MODE_COL_VEC[oldIndex] or MODE_COL_VEC[2]), 
        tgtColor  = MODE_COL_VEC[newIndex] or MODE_COL_VEC[2],           
    }
    timer.Create("ARK_VOICE_RangeAnimEnd", DISPLAY_TIME, 1, function()
        rangeAnim = nil
    end)
end

local RING_SEGMENTS = 48
local GROUND_RISE   = 2
local TRACE_REACH   = 16384

local ringCos, ringSin = {}, {}
for i = 0, RING_SEGMENTS do
    local a = math.rad((i / RING_SEGMENTS) * 360)
    ringCos[i] = math.cos(a)
    ringSin[i] = math.sin(a)
end

local ringBottom, ringTop = {}, {}
for i = 0, RING_SEGMENTS do
    ringBottom[i] = Vector()
    ringTop[i]    = Vector()
end

local _trOut   = {}
local _trData  = { output = _trOut, mask = MASK_SOLID_WORLD }
local _trStart = Vector()
local _trEnd   = Vector()
local _lastPos    = Vector()
local _lastRadius = -1

local function BuildGroundRing(center, radius)
    local cz = center.z
    for i = 0, RING_SEGMENTS do
        local x = center.x + ringCos[i] * radius
        local y = center.y + ringSin[i] * radius

        _trStart.x, _trStart.y, _trStart.z = x, y, cz + TRACE_REACH
        _trEnd.x,   _trEnd.y,   _trEnd.z   = x, y, cz - TRACE_REACH
        _trData.start  = _trStart
        _trData.endpos = _trEnd
        util.TraceLine(_trData)

        local gz = _trOut.Hit and _trOut.HitPos.z or cz
        local b = ringBottom[i]
        b.x, b.y, b.z = x, y, gz + GROUND_RISE
        local t = ringTop[i]
        t.x, t.y, t.z = x, y, gz + WALL_HEIGHT
    end
end

function ARK_VOICE_PredictSwitch()

    local oldIndex = currentModeIndex
    local oldRange = currentRange

    if currentModeIndex == 1 then
        currentModeIndex = 2
    elseif currentModeIndex == 2 then
        currentModeIndex = 3
    else
        currentModeIndex = 1
    end

    local mode = VOICE_MODES_CLIENT[currentModeIndex]
    if not mode then return end

    currentModeName = mode.name
    currentRange = mode.range
    showRangeUntil = CurTime() + DISPLAY_TIME

    ARK_VOICE_StartRangeAnim(oldRange, currentRange, oldIndex, currentModeIndex)

    chat.AddText(Color(255, 200, 0), "[VOIX] ", mode.color,
        "Mode vocal changé en : ", Color(255, 255, 255), mode.name,
        Color(180, 180, 180), " (" .. currentRange .. " unités)")

    net.Start("ARK_VOICE_ChangeMode")
    net.SendToServer()
end

surface.CreateFont("ARK_VoiceHUD_Range", {
    font = "Poppins SemiBold",
    size = 20,
    weight = 700,
    antialias = true,
})

net.Receive("ARK_VOICE_UpdateMode", function()
    local newMode = net.ReadTable()
    if not newMode or not newMode.name then return end

    local oldIndex = currentModeIndex
    local oldRange = currentRange
    local newRange = newMode.range or 350

    currentModeName = newMode.name or "Normal"
    currentRange = newRange

    for i, m in ipairs(VOICE_MODES_CLIENT) do
        if m.name == newMode.name then
            currentModeIndex = i
            break
        end
    end

    if oldRange ~= newRange then
        showRangeUntil = CurTime() + DISPLAY_TIME
        ARK_VOICE_StartRangeAnim(oldRange, newRange, oldIndex, currentModeIndex)
    end
end)

hook.Add("PostDrawTranslucentRenderables", "ARK_VOICE_DrawVoiceRange", function(bDepth, bSky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    if not istable(rangeAnim) then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- La couleur avance a chaque passage, ciel compris : son fondu garde sa vitesse.
    rangeAnim.curColor = LerpVector(FrameTime() * 6, rangeAnim.curColor, rangeAnim.tgtColor)
    -- Ciel 3D et passe de profondeur : rien a y dessiner. La vue de refraction de l'eau reste
    -- dessinee : le muret suit le fond, on ne le voit sous l'eau que par elle.
    if bDepth or bSky then return end

    local frac = (SysTime() - rangeAnim.start) / rangeAnim.duration
    if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end

    local radius
    if math.ceil(rangeAnim.curRadius) == math.ceil(rangeAnim.tgtRadius) then
        radius = rangeAnim.tgtRadius
    else
        radius = Lerp(frac, rangeAnim.curRadius, rangeAnim.tgtRadius)
    end

    local cv = rangeAnim.curColor
    local r = math.Clamp(cv.x, 0, 255)
    local g = math.Clamp(cv.y, 0, 255)
    local b = math.Clamp(cv.z, 0, 255)
    DOME_COL.r, DOME_COL.g, DOME_COL.b = r, g, b
    WALL_COL.r, WALL_COL.g, WALL_COL.b = r, g, b

    local pos = ply:GetPos()

    render.SetColorMaterial()
    render.SuppressEngineLighting(true)
        render.CullMode(MATERIAL_CULLMODE_CW)
        render.DrawSphere(pos, radius, 32, 32, DOME_COL)
        render.CullMode(MATERIAL_CULLMODE_CCW)
        render.DrawSphere(pos, radius, 32, 32, DOME_COL)
    render.SuppressEngineLighting(false)

    if math.abs(radius - _lastRadius) > 1 or pos:DistToSqr(_lastPos) > 256 then
        BuildGroundRing(pos, radius)
        _lastRadius = radius
        _lastPos.x, _lastPos.y, _lastPos.z = pos.x, pos.y, pos.z
    end

    render.SetColorMaterial()
    render.CullMode(MATERIAL_CULLMODE_CW)
    for pass = 1, 2 do
        for i = 0, RING_SEGMENTS - 1 do
            local b1, b2 = ringBottom[i], ringBottom[i + 1]
            local t1, t2 = ringTop[i],    ringTop[i + 1]
            render.DrawQuad(b1, b2, t2, t1, WALL_COL)
        end
        render.CullMode(MATERIAL_CULLMODE_CCW) 
    end
end)

hook.Add("HUDPaint", "ARK_VOICE_DrawRangeIndicator", function()
    if CurTime() > showRangeUntil then return end

    local alpha = math.Clamp((showRangeUntil - CurTime()) / 1.5 * 255, 0, 255)

    local text = currentModeName .. " - " .. currentRange .. " unités"
    surface.SetFont("ARK_VoiceHUD_Range")
    local tw, th = surface.GetTextSize(text)

    local x = ScrW() / 2
    local y = ScrH() * 0.82

    draw.RoundedBox(6, x - tw / 2 - 12, y - th / 2 - 4, tw + 24, th + 8, Color(0, 0, 0, alpha * 0.6))

    draw.SimpleText(text, "ARK_VoiceHUD_Range", x, y, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

local barWidth = 8
local BAR_COL = Color(255, 255, 255, 240)
local function drawBar(x, y, h)
    local clamped = math.max(h or 0, 0)
    draw.RoundedBox(barWidth / 2, x - barWidth/2, y - clamped/2, barWidth, clamped, BAR_COL)
end

local headBoneCache = {}
local nextRefresh   = 0
local cachedPlayers = {}
local scratchAng    = Angle(0, 0, 0)

hook.Add("EntityRemoved", "ARK_VOICE_CleanupBoneCache", function(ent)
    headBoneCache[ent] = nil
end)

hook.Add("PostDrawTranslucentRenderables", "ARK_VOICE_OverheadBars", function(bDepth, bSky)
    if ArkCam and ArkCam.Propre then return end   -- mode propre de l'outil de tournage (ark_tournage)
    -- Ciel 3D et passe de profondeur : rien a y dessiner. Reflet de l'eau :
    -- ce texte est au-dessus des tetes, la surface le couperait.
    if bDepth or bSky then return end
    if ARK_VueRefraction and ARK_VueRefraction() then return end
    if _G.ARK_CINEMA_ACTIVE then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local now = CurTime()
    if now > nextRefresh then
        cachedPlayers = {}
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p ~= lp and p:Alive() and not p:IsDormant() and not p:GetNoDraw() then
                if p:GetPos():DistToSqr(lp:GetPos()) < 4000000 then
                    table.insert(cachedPlayers, p)
                end
            end
        end
        nextRefresh = now + 1
    end

    local eyeYaw = lp:EyeAngles().y - 90

    for _, p in ipairs(cachedPlayers) do
        if not IsValid(p) then continue end
        if not p:IsSpeaking() then continue end

        local volume = p:VoiceVolume() or 0
        if volume <= 0 then continue end

        -- POSSESSION (Transposition Yamanaka) : l'indicateur doit flotter
        -- au-dessus du corps OCCUPE, pas au-dessus de la depouille du lanceur
        -- restee ailleurs. C'est ce corps-la qui semble parler, et c'est le
        -- signal le plus visible de tous — le laisser sur le lanceur revelait la
        -- possession a quiconque regardait son corps inerte.
        -- Tout ce qui suit (os de tete, matrice, position) travaille donc sur le
        -- corps redirige.
        local body = p:GetNWEntity("Ark_Yam_Body", NULL)
        if IsValid(body) and p:GetNWBool("Ark_Yam_Possessing", false) then
            p = body
        end

        -- LookupBone fait un lookup par string : on le cache par joueur+modèle
        local mdl = p:GetModel()
        local cached = headBoneCache[p]
        if not cached or cached.mdl ~= mdl then
            cached = { mdl = mdl, idx = p:LookupBone("ValveBiped.Bip01_Head1") or false }
            headBoneCache[p] = cached
        end
        local boneIdx = cached.idx
        if not boneIdx then continue end

        local mat = p:GetBoneMatrix(boneIdx)
        if not mat then continue end

        -- mutation du Vector frais de GetTranslation + Angle scratch : zero
        -- alloc supplementaire par parleur par frame
        local headPos = mat:GetTranslation()
        headPos.z = headPos.z + 20
        scratchAng.p, scratchAng.y, scratchAng.r = 0, eyeYaw, 90
        local viewAng = scratchAng

        cam.Start3D2D(headPos, viewAng, 0.05)

            drawBar(-32, -120, volume * 200)
            drawBar(-16, -120, volume * 300)
            drawBar(  0, -120, volume * 200)
            drawBar( 16, -120, volume * 100)
            drawBar( 32, -120, volume * 50)
        cam.End3D2D()
    end
end)

local matTalkIcon = Material("ark_voice/ark_talk_icon.png", "smooth")

hook.Add("HUDPaint", "ARK_VOICE_DrawSelfTalkIcon", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if not lp:IsSpeaking() then return end

    local volume = lp:VoiceVolume() or 0
    local pulse  = math.sin(CurTime() * 8) * 0.15 + 0.85

    local size = 56
    local x    = ScrW() - size - 28
    local y    = ScrH() / 2 - size / 2

    local haloSize = size + 16 + (volume * 24)
    surface.SetDrawColor(255, 200, 60, 60 + volume * 80)
    draw.NoTexture()
    draw.RoundedBox(haloSize / 2, x + size/2 - haloSize/2, y + size/2 - haloSize/2, haloSize, haloSize, Color(255, 200, 60, 30 + volume * 60))

    surface.SetMaterial(matTalkIcon)
    surface.SetDrawColor(255, 255, 255, 255 * pulse)
    surface.DrawTexturedRect(x, y, size, size)
end)

-- ── Qui parle : le HUD en bas a droite ──────────────────────────────────────
--
--  Minimaliste : pas de cadre. Pour chaque joueur qu'on entend, son nom, et
--  dessous son onde : une barre par vingtieme de seconde, qui glisse vers la
--  gauche. Le silence dessine de petits tirets, la voix fait monter les barres.
--  L'entree apparait en fondu, disparait en fondu apres la fin de la parole.
--
--  Place : au-dessus des buffs et du panneau de mission du HUD, qui occupent le
--  bas du coin (sinon on les recouvrirait).
--
--  COUT : rien quand personne ne parle (sortie des la premiere ligne). Aucune
--  allocation par image : l'entree et son historique sont crees a la prise de
--  parole, le nom est relu une fois par seconde, les couleurs sont des
--  brouillons modifies sur place.

local NB_BARRES   = 26          -- barres de l'onde
local PAS_ECHANT  = 0.05        -- secondes entre deux barres
local MAX_LIGNES  = 6           -- au-dela : « +N »
local FONDU_ENTREE, FONDU_SORTIE = 0.15, 0.4
local POLICE_NOM, POLICE_PLUS = "ARK_VoiceHUD_Parleur", "ARK_VoiceHUD_ParleurPlus"

local K = ScrH() / 1080
local function S(v) return math.max(1, math.floor(v * K + 0.5)) end
local function Polices()
    K = ScrH() / 1080
    surface.CreateFont(POLICE_NOM, { font = "Poppins", size = S(20), weight = 500, antialias = true, extended = true })
    surface.CreateFont(POLICE_PLUS, { font = "Poppins", size = S(16), weight = 500, antialias = true, extended = true })
end
Polices()
hook.Add("OnScreenSizeChanged", "ARK_VOICE_ParleursPolices", Polices)

local parleurs = {}     -- [ply] = entree
local ordre = {}        -- entrees, dans l'ordre d'arrivee
local plusTxt, plusN = "", -1

local COL_NOM, COL_OMBRE = Color(255, 255, 255, 255), Color(0, 0, 0, 150)

hook.Add("PlayerStartVoice", "ARK_VOICE_TrackSpeaker", function(ply)
    if not IsValid(ply) or ply == LocalPlayer() then return end
    local e = parleurs[ply]
    if e then
        e.fin = nil         -- il reprend avant la fin du fondu
        return
    end
    local now = RealTime()
    local hist = {}
    for i = 1, NB_BARRES do hist[i] = 0 end
    e = { ply = ply, debut = now, hist = hist, tete = NB_BARRES, prochain = now + PAS_ECHANT,
          nom = "", nomA = 0, y = nil }
    parleurs[ply] = e
    ordre[#ordre + 1] = e
end)

hook.Add("PlayerEndVoice", "ARK_VOICE_StopSpeaker", function(ply)
    local e = parleurs[ply]
    if e and not e.fin then e.fin = RealTime() end
end)

--- Le nom affiche. POSSESSION (Transposition Yamanaka) : c'est le corps occupe
--- qui parle, pas le marionnettiste — afficher le nom du lanceur trahirait la
--- technique. La netvar est connue de tous les temoins.
local function NomDe(ply)
    local qui = ply
    local corps = ply:GetNWEntity("Ark_Yam_Body", NULL)
    if IsValid(corps) and ply:GetNWBool("Ark_Yam_Possessing", false) then qui = corps end
    local nom = qui.GetNWString and qui:GetNWString("CharacterName", "") or ""
    -- masque : le staff voit qui parle, « Kenji (anonyme) » (sh_rp_display.lua)
    if ARK_EstMasque and ARK_EstMasque(qui) and ARK_EstStaffVue(LocalPlayer()) then
        return ARK_NomCachePourStaff(qui)
    end
    if nom == "" and qui.Nick then nom = qui:Nick() end
    return nom
end

hook.Add("HUDPaint", "ARK_VOICE_SpeakerHUD", function()
    local n = #ordre
    if n == 0 then return end
    if _G.ARK_CINEMA_ACTIVE then return end
    if ARK_PERSO and ARK_PERSO.Ouvert and ARK_PERSO.Ouvert() then return end
    local now = RealTime()

    -- mise a jour : fin de parole, fondu de sortie, echantillons, nom
    for i = n, 1, -1 do
        local e = ordre[i]
        local ply = e.ply
        if not IsValid(ply) or (e.fin and now - e.fin > FONDU_SORTIE) then
            table.remove(ordre, i)
            if parleurs[ply] == e then parleurs[ply] = nil end
        else
            -- filet : fin de parole jamais annoncee
            if not e.fin and now - e.debut > 0.5 and not ply:IsSpeaking() then e.fin = now end
            if now - e.prochain > 1 then e.prochain = now end
            while now >= e.prochain do
                local v = e.fin and 0 or math.Clamp((ply:VoiceVolume() or 0) * 2.4, 0, 1)
                e.tete = e.tete % NB_BARRES + 1
                e.hist[e.tete] = v ^ 0.75
                e.prochain = e.prochain + PAS_ECHANT
            end
            if now >= e.nomA then
                e.nomA = now + 1
                e.nom = NomDe(ply)
            end
        end
    end
    n = #ordre
    if n == 0 then return end

    local pas, largeurBarre = S(8), S(4)
    local hMin, hMax = math.max(2, S(2)), S(16)
    local largeur = NB_BARRES * pas
    local hauteurLigne = S(58)
    local x0 = ScrW() - S(30) - largeur
    local bas = ScrH() - S(214)
    -- un suivi pose dans le coin (accueil des nouveaux) : la voix monte au-dessus
    local pile = ARK_HUD_PILE_DROITE
    if pile and (ARK_HUD_PILE_IMAGE or 0) >= FrameNumber() - 1 then bas = math.min(bas, pile - S(16)) end
    local premier = math.max(1, n - MAX_LIGNES + 1)     -- les plus recents
    local dt = math.min(FrameTime(), 0.1)

    for i = premier, n do
        local e = ordre[i]
        local rang = n - i                              -- 0 = le plus bas
        local cibleY = bas - (rang + 1) * hauteurLigne
        e.y = e.y and (e.y + (cibleY - e.y) * math.min(1, dt * 12)) or cibleY

        local a = math.min(1, (now - e.debut) / FONDU_ENTREE)
        if e.fin then a = a * math.max(0, 1 - (now - e.fin) / FONDU_SORTIE) end
        if a > 0.01 then
            local y = e.y
            COL_OMBRE.a = 150 * a
            COL_NOM.a = 255 * a
            draw.SimpleText(e.nom, POLICE_NOM, x0 + 1, y + 1, COL_OMBRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText(e.nom, POLICE_NOM, x0, y, COL_NOM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

            -- l'onde, de la plus ancienne barre a la plus recente ; elle glisse
            -- d'une barre par echantillon, la plus ancienne s'efface en sortant
            local yc = y + S(34)
            local frac = math.Clamp(1 - (e.prochain - now) / PAS_ECHANT, 0, 1)
            local hist, tete = e.hist, e.tete
            for k = 1, NB_BARRES do
                local v = hist[(tete + k - 1) % NB_BARRES + 1]
                local h = math.floor(hMin + (hMax - hMin) * v + 0.5)
                local bx = math.floor(x0 + (k - 1 - frac) * pas + 0.5)
                local ab = (k == 1) and a * (1 - frac) or a
                surface.SetDrawColor(0, 0, 0, 110 * ab)
                surface.DrawRect(bx + 1, yc - math.floor(h / 2) + 1, largeurBarre, h)
                surface.SetDrawColor(255, 255, 255, 235 * ab)
                surface.DrawRect(bx, yc - math.floor(h / 2), largeurBarre, h)
            end
        end
    end

    -- trop de monde : combien d'autres, au-dessus
    local caches = premier - 1
    if caches > 0 then
        if caches ~= plusN then
            plusN = caches
            plusTxt = "+" .. caches .. " autre" .. (caches > 1 and "s" or "")
        end
        local y = bas - (n - premier + 1) * hauteurLigne - S(24)
        COL_OMBRE.a, COL_NOM.a = 150, 200
        draw.SimpleText(plusTxt, POLICE_PLUS, x0 + 1, y + 1, COL_OMBRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(plusTxt, POLICE_PLUS, x0, y, COL_NOM, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end)

print("[ARK - VOICE] Interface client chargée. Configurez la touche via le menu de keybinds.")

