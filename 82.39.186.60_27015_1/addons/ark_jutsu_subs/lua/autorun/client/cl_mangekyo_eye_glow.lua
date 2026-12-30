-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_mangekyo_eye_glow.lua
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

--
-- Lueur d'yeux commune à TOUS les Mangekyou Sharingan.
-- Deux systèmes posés sur les attachments ark_eye_l / ark_eye_r de la tête,
-- tant qu'un MS est actif. Ils s'ajoutent au skin d'œil (submaterial), ils
-- ne le remplacent pas.
--
-- La tête (ply.ARKHead) est un ClientsideModel : le serveur ne la connaît
-- pas, un ParticleEffectAttach serveur ne l'atteindrait jamais. Tout se fait
-- donc ici, piloté par ARK_FxScan (scan 5 Hz partagé) — aucun hook par frame,
-- aucun NWBool lu à chaque image. Le FX tombe de lui-même à la désactivation,
-- à la mort, à la déconnexion et au changement de personnage.
--
-- Décalage : l'attache est posée pile sur la cornée, les deux systèmes s'y
-- retrouvent pris dans la géométrie du crâne. ParticleEffectAttach ne prend
-- aucun offset, et info_particle_system n'a PAS de factory côté client
-- (« Can't find factory for entity ») : la pose décalée passe donc par une
-- ancre invisible parentée à l'attache. Chaque système a SON décalage.
--
-- Réglage en jeu : ark_ms_eye_fx_edit (flèches). Voir le bas du fichier.

if not CLIENT then return end

-- key = suffixe des cvars de décalage.
local PFX = {
    { name = "arkaia_ms_light_notrail", key = "notrail" },
    { name = "arkaia_ms_light_trail",   key = "trail"   },
}

local EYE_ATTACHMENTS = { "ark_eye_l", "ark_eye_r" }

-- Modèle de l'ancre : jamais dessiné, il ne sert que de repère décalé.
local ANCHOR_MDL = "models/error.mdl"

-- Décalage local depuis l'attache, en unités, par système. Réglé en jeu puis
-- figé ici en valeur par défaut.
local cv = {}
for _, p in ipairs(PFX) do
    cv[p.key] = {
        x = CreateClientConVar("ark_ms_eye_fx_" .. p.key .. "_x", "0", true, false, "Lueur MS " .. p.key .. " : decalage X"),
        y = CreateClientConVar("ark_ms_eye_fx_" .. p.key .. "_y", "0", true, false, "Lueur MS " .. p.key .. " : decalage Y"),
        z = CreateClientConVar("ark_ms_eye_fx_" .. p.key .. "_z", "0", true, false, "Lueur MS " .. p.key .. " : decalage Z"),
    }
end

local function OffsetOf(key)
    local c = cv[key]
    return Vector(c.x:GetFloat(), c.y:GetFloat(), c.z:GetFloat())
end

-- Liste canonique des Mangekyou. Même ensemble que ARK_SUSANO.MS_ORDER
-- (sv_uchiha_susano_core.lua) et cl_sharingan_aura.lua. Un nouveau MS
-- s'ajoute ICI et nulle part ailleurs pour cette lueur.
local MS_FLAGS = {
    "Ark_ItachiMSJ_Active",
    "Ark_SasukeMSJ_Active",
    "Ark_ShisuiMSJ_Active",
    "Ark_IndraMSJ_Active",
    "Ark_ObitoMSJ_Active",
    "Ark_SaradaMSJ_Active",
    -- 22/12 (Toshi : « pour les Chinoike, un rendu comme ça au niveau des yeux, comme les Uchiha ») : le Ketsuryugan
    -- (chinoike_ketsuryugan.lua) prend la meme lueur rouge.
    "KetsuryuganActive",
}

-- LookupAttachment est un scan linéaire de chaînes : cache par tête, invalidé
-- au changement de modèle (sinon on garde les index de l'ancienne tête).
-- LookupAttachment rend 0 quand le nom n'existe pas, jamais nil : sur une tête
-- non republiée la liste reste vide et la pose ne fait rien — dégradation propre.
local function EyeAttachments(head)
    local model = head:GetModel()
    if head._ArkEyeAttModel ~= model then
        head._ArkEyeAtt = {}
        head._ArkEyeAttModel = model
        for _, name in ipairs(EYE_ATTACHMENTS) do
            local id = head:LookupAttachment(name)
            if id and id > 0 then table.insert(head._ArkEyeAtt, id) end
        end
    end
    return head._ArkEyeAtt
end

-- eid -> { head = <tête>, anchors = { [key] = { entités } } }
local live = {}

-- Toutes les ancres créées, suivies à part (clés faibles). Le 15/11/2026, 8 ancres ont
-- échappé à Detach chez Slayn : leur tête avait disparu, elles sont restées en
-- « ERROR » rouge à l'origine de la map. Le balayage du minuteur de réparation les retire.
local ancres = setmetatable({}, { __mode = "k" })

local function Detach(eid)
    local rec = live[eid]
    if not rec then return end

    if IsValid(rec.head) and rec.head.StopParticlesNamed then
        for _, p in ipairs(PFX) do rec.head:StopParticlesNamed(p.name) end
    end
    for _, list in pairs(rec.anchors) do
        for _, a in ipairs(list) do
            if IsValid(a) then a:Remove() end
        end
    end

    live[eid] = nil
end

local function Attach(ply)
    local eid = ply:EntIndex()
    Detach(eid)

    local head = ply.ARKHead
    if not IsValid(head) then return end

    local atts = EyeAttachments(head)
    if #atts == 0 then return end

    local rec = { head = head, anchors = {} }

    for _, p in ipairs(PFX) do
        rec.anchors[p.key] = {}
        local offset = OffsetOf(p.key)

        for _, attId in ipairs(atts) do
            local anchor = ClientsideModel(ANCHOR_MDL, RENDERGROUP_OPAQUE)
            if IsValid(anchor) then
                -- Rendu vide plutot que SetNoDraw : l'ancre reste dans la liste
                -- de rendu, donc sa transformee suit l'attache image par image
                -- pendant les animations. Un NoDraw la sort de cette liste et
                -- la particule peut se figer sur la pose de depart.
                anchor.RenderOverride = function() end
                ancres[anchor] = true
                anchor:SetParent(head, attId)
                anchor:SetLocalPos(offset)
                anchor:SetLocalAngles(angle_zero)
                ParticleEffectAttach(p.name, PATTACH_ABSORIGIN_FOLLOW, anchor, 0)
                table.insert(rec.anchors[p.key], anchor)
            else
                -- Ancre refusée : on ne perd pas l'effet, juste son décalage.
                ParticleEffectAttach(p.name, PATTACH_POINT_FOLLOW, head, attId)
            end
        end
    end

    live[eid] = rec
end

-- Déplace les ancres DEJA posées : pas de repose, donc pas de relance du burst
-- initial. C'est ce qui rend le réglage aux flèches fluide.
local function PushOffsets()
    for _, rec in pairs(live) do
        for key, list in pairs(rec.anchors) do
            local offset = OffsetOf(key)
            for _, a in ipairs(list) do
                if IsValid(a) then a:SetLocalPos(offset) end
            end
        end
    end
end

for _, p in ipairs(PFX) do
    for _, axis in ipairs({ "x", "y", "z" }) do
        cvars.AddChangeCallback("ark_ms_eye_fx_" .. p.key .. "_" .. axis,
            PushOffsets, "ark_ms_eye_fx")
    end
end

-- ARK_FxScan peut charger APRÈS ce fichier : on met en file d'attente,
-- !_cl_ark_fx_scan.lua rejoue _pending au chargement.
ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
local function _fxstub(k)
    return function(...) table.insert(ARK_FxScan._pending, { kind = k, args = { ... } }) end
end
ARK_FxScan.RegisterCustom = ARK_FxScan.RegisterCustom or _fxstub("custom")

local glowSet = {}   -- rempli/vidé par ARK_FxScan

-- Toutes les conditions vivent ici : ARK_FxScan les réévalue à 5 Hz, donc la
-- bascule 1ère/3ème personne et la mort passent par onAdd/onRemove.
local function ShouldGlow(ply)
    if not ply:Alive() then return false end
    if ply:GetNoDraw() then return false end
    -- Invisible pour ce client (technique, autre monde) : aucune lueur ne le trahit.
    if ply ~= LocalPlayer() and ARK_IsPlayerInvisible and ARK_IsPlayerInvisible(ply) then return false end

    -- 1ère personne : les attachments sont juste devant la cornée, la
    -- particule serait dans la caméra du porteur.
    if ply == LocalPlayer() and InFirstPerson and InFirstPerson() then return false end

    for i = 1, #MS_FLAGS do
        if ply:GetNWBool(MS_FLAGS[i], false) then return true end
    end
    return false
end

ARK_FxScan.RegisterCustom(ShouldGlow, glowSet, Attach, function(ply)
    Detach(ply:EntIndex())
end)

-- La tête est détruite puis recréée par le correcteur de tête flottante
-- (cl_characters_ui.lua). Sans ça la lueur disparaîtrait en silence, le set
-- la croyant toujours posée. On repose UNIQUEMENT quand la tête a changé,
-- jamais à l'aveugle : une repose gratuite relance le burst du système.
timer.Create("Ark_MSEyeGlow_Repair", 1, 0, function()
    -- Une tête disparue : on détache son enregistrement (la boucle du dessous repose
    -- la lueur si le joueur l'a toujours), puis on retire toute ancre restée sans parent.
    for eid, rec in pairs(live) do
        if not IsValid(rec.head) then Detach(eid) end
    end
    for a in pairs(ancres) do
        if not IsValid(a) then
            ancres[a] = nil
        elseif not IsValid(a:GetParent()) then
            ancres[a] = nil
            a:Remove()
        end
    end
    for ply in pairs(glowSet) do
        if IsValid(ply) and ply:Alive() then
            local rec = live[ply:EntIndex()]
            if not rec or rec.head ~= ply.ARKHead then
                Attach(ply)
            end
        end
    end
end)

-- Purge au recyclage d'EntIndex : sans ça un NOUVEAU joueur qui reprend
-- l'index hériterait des ancres de l'ancien.
hook.Add("EntityRemoved", "Ark_MSEyeGlow_Cleanup", function(ent)
    if not ent:IsPlayer() then return end
    Detach(ent:EntIndex())
    glowSet[ent] = nil
end)

-- ─────────────────────────────────────────────────────────────────────
-- Mode réglage : flèches. Hooks posés UNIQUEMENT pendant l'édition,
-- rien ne tourne en jeu normal.
-- ─────────────────────────────────────────────────────────────────────

local editing = false
local target  = 0        -- 0 = les deux, sinon index dans PFX
local step    = 0.5
local nextKey = 0

surface.CreateFont("ArkEyeFxEdit", { font = "Montserrat", size = 17, weight = 600, extended = true })
surface.CreateFont("ArkEyeFxEditS", { font = "Montserrat", size = 14, weight = 400, extended = true })

local function TargetKeys()
    if target == 0 then
        local t = {}
        for _, p in ipairs(PFX) do t[#t + 1] = p.key end
        return t
    end
    return { PFX[target].key }
end

local function Nudge(axis, delta)
    for _, key in ipairs(TargetKeys()) do
        local c = cv[key][axis]
        RunConsoleCommand(c:GetName(), tostring(math.Round(c:GetFloat() + delta, 2)))
    end
end

local function PrintValues()
    MsgN("── Lueur d'yeux MS : decalages ──")
    for _, p in ipairs(PFX) do
        local c = cv[p.key]
        MsgN(("  %-8s  x=%s  y=%s  z=%s"):format(p.key, c.x:GetString(), c.y:GetString(), c.z:GetString()))
    end
    MsgN("─────────────────────────────────")
end

local function StopEdit()
    if not editing then return end
    editing = false
    hook.Remove("Think", "ArkEyeFxEdit_Keys")
    hook.Remove("HUDPaint", "ArkEyeFxEdit_HUD")
    PrintValues()
end

local function StartEdit()
    if editing then return end
    editing = true

    -- Repose une fois pour garantir des ancres : les flèches bougent ensuite
    -- ces ancres en direct, sans jamais recréer la particule.
    for ply in pairs(glowSet) do
        if IsValid(ply) then Attach(ply) end
    end

    hook.Add("Think", "ArkEyeFxEdit_Keys", function()
        if CurTime() < nextKey then return end

        local moved = false
        if input.IsKeyDown(KEY_LEFT)  then Nudge("x", -step) moved = true end
        if input.IsKeyDown(KEY_RIGHT) then Nudge("x",  step) moved = true end
        if input.IsKeyDown(KEY_UP)    then Nudge("y",  step) moved = true end
        if input.IsKeyDown(KEY_DOWN)  then Nudge("y", -step) moved = true end
        if input.IsKeyDown(KEY_PAGEUP)   then Nudge("z",  step) moved = true end
        if input.IsKeyDown(KEY_PAGEDOWN) then Nudge("z", -step) moved = true end

        if input.IsKeyDown(KEY_HOME) then
            target = (target + 1) % (#PFX + 1)
            moved = true
        end
        if input.IsKeyDown(KEY_INSERT) then step = math.min(step * 2, 8)    moved = true end
        if input.IsKeyDown(KEY_DELETE) then step = math.max(step / 2, 0.05) moved = true end
        if input.IsKeyDown(KEY_END) then PrintValues() moved = true end

        if moved then nextKey = CurTime() + 0.12 end
    end)

    hook.Add("HUDPaint", "ArkEyeFxEdit_HUD", function()
        local x, y, w = 24, ScrH() * 0.30, 340
        draw.RoundedBox(6, x, y, w, 176, Color(14, 14, 18, 235))

        local name = (target == 0) and "les deux" or PFX[target].key
        draw.SimpleText("Lueur d'yeux — reglage", "ArkEyeFxEdit", x + 14, y + 14, Color(235, 235, 240))
        draw.SimpleText("cible : " .. name .. "   pas : " .. step, "ArkEyeFxEditS", x + 14, y + 38,
            Color(235, 90, 90))

        local ly = y + 62
        for _, p in ipairs(PFX) do
            local c = cv[p.key]
            local hot = (target == 0) or (PFX[target].key == p.key)
            draw.SimpleText(("%-8s x %6.2f   y %6.2f   z %6.2f"):format(
                p.key, c.x:GetFloat(), c.y:GetFloat(), c.z:GetFloat()),
                "ArkEyeFxEditS", x + 14, ly,
                hot and Color(235, 235, 240) or Color(120, 120, 130))
            ly = ly + 20
        end

        draw.SimpleText("fleches = X / Y      PgUp,PgDn = Z", "ArkEyeFxEditS", x + 14, y + 112, Color(155, 155, 165))
        draw.SimpleText("Home = cible    Ins,Suppr = pas", "ArkEyeFxEditS", x + 14, y + 132, Color(155, 155, 165))
        draw.SimpleText("Fin = afficher    ark_ms_eye_fx_edit = quitter", "ArkEyeFxEditS", x + 14, y + 152, Color(155, 155, 165))
    end)
end

concommand.Add("ark_ms_eye_fx_edit", function()
    if editing then StopEdit() else StartEdit() end
end)

concommand.Add("ark_ms_eye_fx_reset", function()
    for _, p in ipairs(PFX) do
        for _, axis in ipairs({ "x", "y", "z" }) do
            RunConsoleCommand("ark_ms_eye_fx_" .. p.key .. "_" .. axis, "0")
        end
    end
end)

