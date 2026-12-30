-- oink.industries
-- lua source: addons/ark_core/lua/autorun/ark_nlr.lua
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

-- Anti-NLR : a la mort d'un joueur, une zone grise apparait a l'endroit du
-- deces. Tant qu'il est DANS sa zone, il ne peut pas activer son mode combat,
-- et s'il l'a deja actif il est desactive de force (comme un terrain
-- d'entrainement ferme). Il devient spectateur : ni combat, ni participation a
-- la scene. Duree + rayon configurables (panel equilibrage : nlr_duration /
-- nlr_radius). Toggle : /antinlr on|off.
--
-- Ne s'applique JAMAIS dans une zone d'entrainement.
--
-- Optimise : le blocage passe par le hook ARK_CanEnterCombatMode (event) ; un
-- seul sweep 1s tourne uniquement s'il existe des zones ; expiration par timer
-- par zone. Client : dome gris doux (cull distance) + message fade a l'entree.
-- ───────────────────────────────────────────────────────────────

ARK_NLR = ARK_NLR or {}

if SERVER then

    ARK_NLR.Zones   = ARK_NLR.Zones or {}
    ARK_NLR._nextId = ARK_NLR._nextId or 1

    util.AddNetworkString("ARK_NLR_Add")
    util.AddNetworkString("ARK_NLR_Remove")

    local nlrEnabledCV = CreateConVar("ark_nlr_enabled", "1", FCVAR_ARCHIVE,
        "Systeme anti-NLR actif (1) ou non (0)", 0, 1)
    function ARK_NLR.IsEnabled() return nlrEnabledCV:GetBool() end

    -- ── Config ARK_EQ (tunable dans le panel equilibrage) ──
    -- Les cles ARK_EQ (nlr_duration / nlr_radius) + la categorie "nlr" vivent
    -- desormais dans le LITERAL de base d'ARK_EQ (sh_equilibrage.lua) +
    -- RegisterStaticGroup("nlr") dans EnsureRegistered. Elles ne peuvent donc
    -- plus disparaitre du panel (l'ancien enregistrement DYNAMIQUE etait efface
    -- a chaque rebuild de ARK_EQ.Definitions). Ici on lit juste les valeurs.

    local function NLRDuration() return math.max(0, (E and tonumber(E("nlr_duration"))) or 600) end
    local function NLRRadius()   return math.max(50, (E and tonumber(E("nlr_radius")))   or 500) end

    local function InTraining(pos, ply)
        return ARK_IsInTrainingZone and ARK_IsInTrainingZone(pos, ply) or false
    end

    local function OwnerPly(sid)
        return sid and player.GetBySteamID64 and player.GetBySteamID64(sid) or nil
    end

    -- Zone NLR = PERSONNELLE : envoyee UNIQUEMENT au joueur concerne (l'owner),
    -- jamais aux autres. Si l'owner est hors ligne, personne ne la voit.
    local function SendAdd(z, targetPly)
        local dst = (IsValid(targetPly) and targetPly) or OwnerPly(z.owner)
        if not IsValid(dst) then return end
        net.Start("ARK_NLR_Add")
            net.WriteUInt(z.id, 32)
            net.WriteVector(z.pos)
            net.WriteFloat(z.radius)
            net.WriteFloat(z.expire)
            net.WriteString(z.owner or "")
        net.Send(dst)
    end

    function ARK_NLR.CreateZone(pos, radius, duration, ownerSid)
        if duration <= 0 then return end
        local id = ARK_NLR._nextId
        ARK_NLR._nextId = id + 1

        local z = {
            id     = id,
            pos    = pos,
            radius = radius,
            expire = CurTime() + duration,
            owner  = ownerSid,
        }
        ARK_NLR.Zones[#ARK_NLR.Zones + 1] = z
        SendAdd(z)

        timer.Create("ARK_NLR_Expire_" .. id, duration, 1, function()
            ARK_NLR.RemoveZone(id)
        end)
    end

    function ARK_NLR.RemoveZone(id)
        local owner
        for i = #ARK_NLR.Zones, 1, -1 do
            if ARK_NLR.Zones[i].id == id then
                owner = ARK_NLR.Zones[i].owner
                table.remove(ARK_NLR.Zones, i)
                break
            end
        end
        timer.Remove("ARK_NLR_Expire_" .. id)

        local ply = OwnerPly(owner)
        if IsValid(ply) then
            net.Start("ARK_NLR_Remove")
                net.WriteUInt(id, 32)
            net.Send(ply)
        end
    end

    function ARK_NLR.SetEnabled(on)
        RunConsoleCommand("ark_nlr_enabled", on and "1" or "0")
        if not on then
            for _, z in ipairs(table.Copy(ARK_NLR.Zones)) do
                ARK_NLR.RemoveZone(z.id)
            end
        end
    end

    -- Le joueur est-il DANS une de SES zones NLR encore actives ?
    -- (jamais dans un terrain d'entrainement)
    function ARK_NLR.BlocksCombat(ply)
        if not ARK_NLR.IsEnabled() then return false end
        if not IsValid(ply) then return false end
        if ply:IsSuperAdmin() then return false end -- superadmins exemptes de NLR
        if InTraining(ply:GetPos(), ply) then return false end

        local sid = ply:SteamID64()
        local now = CurTime()
        local pos = ply:GetPos()
        for _, z in ipairs(ARK_NLR.Zones) do
            if z.owner == sid and now < z.expire
               and pos:DistToSqr(z.pos) <= z.radius * z.radius then
                return true
            end
        end
        return false
    end

    -- Refuse l'activation du mode combat dans sa zone (choke point propre).
    hook.Add("ARK_CanEnterCombatMode", "ARK_NLR_BlockCombat", function(ply)
        if ARK_NLR.BlocksCombat(ply) then
            if ARK_SendNotification then
                ARK_SendNotification(ply, "Zone NLR", "Combat impossible ici.", "error")
            end
            return false
        end
    end)

    -- Sweep 1s : desactive de force le mode combat des joueurs dans leur zone
    -- (meme comportement qu'un terrain d'entrainement ferme). Ne tourne que s'il
    -- existe des zones.
    timer.Create("ARK_NLR_SweepCombat", 1, 0, function()
        if #ARK_NLR.Zones == 0 then return end
        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:Alive() then continue end
            if ply:GetNWBool("InCombatMode", false) and ARK_NLR.BlocksCombat(ply) then
                if ARK_ApplyCombatModeState then
                    ARK_ApplyCombatModeState(ply, false)
                else
                    ply:SetNWBool("InCombatMode", false)
                end
            end
        end
    end)

    -- Cree une zone a la mort (jamais dans un terrain d'entrainement).
    hook.Add("PlayerDeath", "ARK_NLR_OnDeath", function(victim)
        if not ARK_NLR.IsEnabled() then return end
        if not IsValid(victim) or not victim:IsPlayer() then return end
        if victim:IsSuperAdmin() then return end -- pas de zone NLR pour les superadmins
        if InTraining(victim:GetPos(), victim) then return end

        local dur = NLRDuration()
        if dur <= 0 then return end
        ARK_NLR.CreateZone(victim:GetPos(), NLRRadius(), dur, victim:SteamID64())
    end)

    hook.Add("PlayerInitialSpawn", "ARK_NLR_SyncFull", function(ply)
        timer.Simple(4, function()
            if not IsValid(ply) then return end
            local sid = ply:SteamID64()
            local now = CurTime()
            for _, z in ipairs(ARK_NLR.Zones) do
                if z.owner == sid and now < z.expire then SendAdd(z, ply) end
            end
        end)
    end)

else -- ─────────────────────────── CLIENT ───────────────────────────

    ARK_NLR.Zones = ARK_NLR.Zones or {}

    local function CreateNLRFonts()
        local s = math.min(ScrW() / 1920, ScrH() / 1080)
        surface.CreateFont("ArkNLR_Title", {
            font = "Chinese Rocks Rg", size = math.floor(48 * s), weight = 800, antialias = true,
        })
        surface.CreateFont("ArkNLR_Body", {
            font = "Poppins", size = math.floor(22 * s), weight = 500, antialias = true, extended = true,
        })
    end
    CreateNLRFonts()
    hook.Add("OnScreenSizeChanged", "ARK_NLR_Fonts", CreateNLRFonts)

    net.Receive("ARK_NLR_Add", function()
        local id     = net.ReadUInt(32)
        local pos    = net.ReadVector()
        local radius = net.ReadFloat()
        local expire = net.ReadFloat()
        local owner  = net.ReadString()
        ARK_NLR.Zones[id] = { pos = pos, radius = radius, expire = expire, owner = owner }
    end)

    net.Receive("ARK_NLR_Remove", function()
        ARK_NLR.Zones[net.ReadUInt(32)] = nil
    end)

    -- ── Detection d'entree dans SA zone (throttle 0.25s) ──
    local _insideOwn = false
    local _nextCheck = 0
    hook.Add("Think", "ARK_NLR_EnterCheck", function()
        local t = CurTime()
        if t < _nextCheck then return end
        _nextCheck = t + 0.25

        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local sid = lp:SteamID64()
        local pos = lp:GetPos()

        local inside = false
        for id, z in pairs(ARK_NLR.Zones) do
            if t >= z.expire then
                ARK_NLR.Zones[id] = nil
            elseif z.owner == sid and pos:DistToSqr(z.pos) <= z.radius * z.radius then
                inside = true
            end
        end

        if inside and not _insideOwn then
            ARK_NLR._msgStart = t -- declenche le message fade
        end
        _insideOwn = inside
    end)

    -- ── Message fade a l'entree (style avertissement epilepsie) ──
    local MSG_TOTAL, MSG_IN, MSG_OUT = 6.5, 0.6, 1.3
    local NLR_LINES = {
        "Tu ne peux ni combattre, ni participer à une scène ici.",
        "Tu n'es que spectateur — oublie ce qu'il s'y déroule.",
    }
    hook.Add("HUDPaint", "ARK_NLR_Message", function()
        local st = ARK_NLR._msgStart
        if not st then return end
        local e = CurTime() - st
        if e > MSG_TOTAL then ARK_NLR._msgStart = nil return end

        local a = 255
        if e < MSG_IN then
            a = math.floor((e / MSG_IN) * 255)
        elseif e > MSG_TOTAL - MSG_OUT then
            a = math.floor((1 - (e - (MSG_TOTAL - MSG_OUT)) / MSG_OUT) * 255)
        end

        local cx = ScrW() / 2
        local cy = ScrH() * 0.30

        draw.SimpleText("ZONE NLR", "ArkNLR_Title", cx + 2, cy + 2,
            Color(0, 0, 0, math.floor(a * 0.85)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("ZONE NLR", "ArkNLR_Title", cx, cy,
            Color(210, 210, 210, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        for i, line in ipairs(NLR_LINES) do
            local ly = cy + 48 + (i - 1) * 30
            draw.SimpleText(line, "ArkNLR_Body", cx + 1, ly + 1,
                Color(0, 0, 0, math.floor(a * 0.8)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(line, "ArkNLR_Body", cx, ly,
                Color(235, 235, 235, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end)

    -- Aucun rendu de zone ni effet d'ecran : la zone NLR est invisible.
    -- Vue normale, seul le mode combat est verrouille (cote serveur) + le
    -- message d'entree ci-dessus informe le joueur.

end

