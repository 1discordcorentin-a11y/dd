-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/netvar/cl_ark_netvar.lua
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

local T_BOOL   = ARK_NV.T_BOOL
local T_INT    = ARK_NV.T_INT
local T_FLOAT  = ARK_NV.T_FLOAT
local T_STRING = ARK_NV.T_STRING
local T_ENTITY = ARK_NV.T_ENTITY
local T_VECTOR = ARK_NV.T_VECTOR
local T_ANGLE  = ARK_NV.T_ANGLE
local ID_BITS  = ARK_NV.ID_BITS
local COUNT_BITS = ARK_NV.COUNT_BITS

-- Tables de registre hoistees : creees une fois dans sh_ark_netvar.lua et
-- jamais reassignees (mutation en place) — evite 2 chaines global+champ par
-- var par message dans les 3 handlers ci-dessous.
local ID2KEY  = ARK_NV._idToKey
local REG_TBL = ARK_NV._reg

local function ReadValue(vtype)
    if vtype == T_BOOL then
        return net.ReadBool()
    elseif vtype == T_INT then
        return net.ReadInt(32)
    elseif vtype == T_FLOAT then
        return net.ReadFloat()
    elseif vtype == T_STRING then
        return net.ReadString()
    elseif vtype == T_ENTITY then
        return net.ReadEntity()
    elseif vtype == T_VECTOR then
        return net.ReadVector()
    elseif vtype == T_ANGLE then
        return net.ReadAngle()
    end
end

net.Receive("ARK_NV", function()
    local ent   = net.ReadEntity()
    local count = net.ReadUInt(COUNT_BITS)

    if not IsValid(ent) then

        for i = 1, count do
            local id  = net.ReadUInt(ID_BITS)
            local key = ID2KEY[id]
            local reg = key and REG_TBL[key]
            if reg then ReadValue(reg.type) else return end
        end
        return
    end

    ent._arkNV = ent._arkNV or {}
    for i = 1, count do
        local id  = net.ReadUInt(ID_BITS)
        local key = ID2KEY[id]
        local reg = key and REG_TBL[key]

        if not reg then
            ErrorNoHalt("[ARK_NV] ID inconnu : " .. id .. " — batch corrompu, abandon\n")
            return
        end

        local value = ReadValue(reg.type)
        ent._arkNV[key] = value
    end
end)

net.Receive("ARK_NV_S", function()
    local count = net.ReadUInt(COUNT_BITS)
    local ply   = LocalPlayer()

    if not IsValid(ply) then
        for i = 1, count do
            local id  = net.ReadUInt(ID_BITS)
            local key = ID2KEY[id]
            local reg = key and REG_TBL[key]
            if reg then ReadValue(reg.type) else return end
        end
        return
    end

    ply._arkNV = ply._arkNV or {}
    for i = 1, count do
        local id  = net.ReadUInt(ID_BITS)
        local key = ID2KEY[id]
        local reg = key and REG_TBL[key]

        if not reg then
            ErrorNoHalt("[ARK_NV_S] ID inconnu : " .. id .. " — batch corrompu, abandon\n")
            return
        end

        local value = ReadValue(reg.type)
        ply._arkNV[key] = value
    end
end)

net.Receive("ARK_NV_F", function()
    local isLocal = net.ReadBool()
    local ent

    if isLocal then
        ent = LocalPlayer()
    else
        ent = net.ReadEntity()
    end

    local count = net.ReadUInt(COUNT_BITS)
    for i = 1, count do
        local id  = net.ReadUInt(ID_BITS)
        local key = ID2KEY[id]
        local reg = key and REG_TBL[key]

        if not reg then

            ErrorNoHalt("[ARK_NV_F] ID inconnu : " .. id .. " — batch corrompu, abandon\n")
            return
        end

        local val = ReadValue(reg.type)

        if IsValid(ent) and key then
            ent._arkNV = ent._arkNV or {}
            ent._arkNV[key] = val
        end
    end
end)

local _pvsSyncReady = false
local _pvsReqCooldown = {}
local PVS_REQ_COOLDOWN = 3

hook.Add("InitPostEntity", "ARK_NV_PVSEnableAfterLoad", function()
    timer.Simple(15, function()
        _pvsSyncReady = true
    end)
end)

-- LA DEMANDE EST CONFIRMEE UNE FOIS, QUELQUES SECONDES PLUS TARD.
--
-- Une seule demande au retour dans le champ ne suffisait pas : elle peut etre
-- refusee (arrivee en foule, rattrapage apres un gel du serveur) ou arriver
-- quand le serveur ne compte pas encore ce client dans le PVS du joueur — il
-- ne renvoie alors que les variables diffusees a tous. Rien ne la relancait :
-- la valeur perimee (pose couchee, PV) restait jusqu'au prochain changement.
-- On redemande donc une fois, si le joueur est toujours la. Au-dela du delai
-- serveur entre deux demandes pour la meme paire (2 s).
local PVS_REQ_CONFIRME = 2.5

local function DemanderEtat(ent)
    net.Start("ARK_NV_PVSReq")
        net.WriteEntity(ent)
    net.SendToServer()
end

hook.Add("NotifyShouldTransmit", "ARK_NV_PVSResyncReq", function(ent, shouldTransmit)
    if ARK_RETOUR_PVS and ARK_RETOUR_PVS.Actif() then return end   -- demande groupee, confirmation comprise
    if not _pvsSyncReady then return end
    if not shouldTransmit then return end
    if not IsValid(ent) or not ent:IsPlayer() then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or ent == lp then return end

    local now = CurTime()
    local eidx = ent:EntIndex()
    local last = _pvsReqCooldown[eidx]
    if last and now - last < PVS_REQ_COOLDOWN then return end
    _pvsReqCooldown[eidx] = now

    DemanderEtat(ent)

    timer.Simple(PVS_REQ_CONFIRME, function()
        -- Reparti entre-temps (simple passage, mise a jour complete) : la
        -- prochaine entree dans le champ redemandera d'elle-meme.
        if not IsValid(ent) or ent:IsDormant() then return end
        DemanderEtat(ent)
    end)
end)

hook.Add("EntityRemoved", "ARK_NV_PVSReqCleanup", function(ent)
    if not IsValid(ent) then return end
    _pvsReqCooldown[ent:EntIndex()] = nil
end)

hook.Add("InitPostEntity", "ARK_NV_RequestSync", function()

    gameevent.Listen("OnRequestFullUpdate")
    hook.Add("OnRequestFullUpdate", "ARK_NV_Resync", function(data)
        if data.userid ~= LocalPlayer():UserID() then return end
        net.Start("ARK_NV_Resync")
        net.SendToServer()
    end)

    timer.Simple(2, function()
        net.Start("ARK_NV_Resync")
        net.SendToServer()
    end)
end)

timer.Simple(0, function()
    local META = FindMetaTable("Player")
    if not META then return end

    local ENT_META = FindMetaTable("Entity")

    local origGetBool   = META._ARK_OrigGetNWBool   or META.GetNWBool   or ENT_META.GetNWBool
    local origGetInt    = META._ARK_OrigGetNWInt     or META.GetNWInt    or ENT_META.GetNWInt
    local origGetFloat  = META._ARK_OrigGetNWFloat   or META.GetNWFloat  or ENT_META.GetNWFloat
    local origGetString = META._ARK_OrigGetNWString  or META.GetNWString or ENT_META.GetNWString
    local origGetEntity = META._ARK_OrigGetNWEntity  or META.GetNWEntity or ENT_META.GetNWEntity
    local origGetVector = META._ARK_OrigGetNWVector  or META.GetNWVector or ENT_META.GetNWVector
    local origGetAngle  = META._ARK_OrigGetNWAngle   or META.GetNWAngle  or ENT_META.GetNWAngle

    local origSetBool   = META._ARK_OrigSetNWBool   or META.SetNWBool   or ENT_META.SetNWBool
    local origSetInt    = META._ARK_OrigSetNWInt     or META.SetNWInt    or ENT_META.SetNWInt
    local origSetFloat  = META._ARK_OrigSetNWFloat   or META.SetNWFloat  or ENT_META.SetNWFloat
    local origSetString = META._ARK_OrigSetNWString  or META.SetNWString or ENT_META.SetNWString
    local origSetEntity = META._ARK_OrigSetNWEntity  or META.SetNWEntity or ENT_META.SetNWEntity
    local origSetVector = META._ARK_OrigSetNWVector  or META.SetNWVector or ENT_META.SetNWVector
    local origSetAngle  = META._ARK_OrigSetNWAngle   or META.SetNWAngle  or ENT_META.SetNWAngle

    META._ARK_OrigGetNWBool   = origGetBool
    META._ARK_OrigGetNWInt    = origGetInt
    META._ARK_OrigGetNWFloat  = origGetFloat
    META._ARK_OrigGetNWString = origGetString
    META._ARK_OrigGetNWEntity = origGetEntity
    META._ARK_OrigGetNWVector = origGetVector
    META._ARK_OrigGetNWAngle  = origGetAngle

    META._ARK_OrigSetNWBool   = origSetBool
    META._ARK_OrigSetNWInt    = origSetInt
    META._ARK_OrigSetNWFloat  = origSetFloat
    META._ARK_OrigSetNWString = origSetString
    META._ARK_OrigSetNWEntity = origSetEntity
    META._ARK_OrigSetNWVector = origSetVector
    META._ARK_OrigSetNWAngle  = origSetAngle

    local REG = ARK_NV._reg

    local function MakeGetNW(origFn, defaultVal)
        return function(self, key, fallback)

            local reg = REG[key]
            -- Cle migree et migration coupee (ark_nv_migres 0, replique) : le NW natif fait foi.
            if not reg or (reg.migre and not ARK_NV.migresActifs) then
                return origFn(self, key, fallback)
            end
            -- 06/12 (FPS, ~1 800 lectures par image dans les crochets par joueur) : self._arkNV passait par le __index Lua
            -- de player.lua (méta Player, méta Entity, puis Entity.GetTable). On fait directement ce dernier pas.
            local tab = ENT_META.GetTable(self)
            local nv = tab and tab._arkNV
            if nv then
                local v = nv[key]
                if v ~= nil then return v end
            end
            if fallback ~= nil then return fallback end
            return defaultVal
        end
    end

    -- Variante Vector/Angle : le defaut est alloue FRAIS dans la branche
    -- "var jamais recue" (rare : pre-sync/PVS). Un singleton Vector(0,0,0)
    -- partage etait retourne PAR REFERENCE : un appelant qui le mutait
    -- corrompait le defaut pour tous les acces suivants. Le chemin chaud
    -- (valeur presente dans _arkNV) est inchange.
    local function MakeGetNWVecAng(origFn, isAngle)
        return function(self, key, fallback)

            local reg = REG[key]
            if not reg or (reg.migre and not ARK_NV.migresActifs) then
                return origFn(self, key, fallback)
            end
            local tab = ENT_META.GetTable(self)      -- 06/12 : comme MakeGetNW
            local nv = tab and tab._arkNV
            if nv then
                local v = nv[key]
                if v ~= nil then return v end
            end
            if fallback ~= nil then return fallback end
            if isAngle then return Angle(0, 0, 0) end
            return Vector(0, 0, 0)
        end
    end

    local function MakeSetNW(origFn)
        return function(self, key, value)
            local reg = REG[key]
            if not reg or (reg.migre and not ARK_NV.migresActifs) then
                return origFn(self, key, value)
            end
            local nv = self._arkNV
            if not nv then
                nv = {}
                self._arkNV = nv
            end
            nv[key] = value
        end
    end

    META.GetNWBool   = MakeGetNW(origGetBool,   false)
    META.GetNWInt    = MakeGetNW(origGetInt,     0)
    META.GetNWFloat  = MakeGetNW(origGetFloat,   0)
    META.GetNWString = MakeGetNW(origGetString,  "")
    META.GetNWEntity = MakeGetNW(origGetEntity,  NULL)
    META.GetNWVector = MakeGetNWVecAng(origGetVector, false)
    META.GetNWAngle  = MakeGetNWVecAng(origGetAngle,  true)

    META.SetNWBool   = MakeSetNW(origSetBool)
    META.SetNWInt    = MakeSetNW(origSetInt)
    META.SetNWFloat  = MakeSetNW(origSetFloat)
    META.SetNWString = MakeSetNW(origSetString)
    META.SetNWEntity = MakeSetNW(origSetEntity)
    META.SetNWVector = MakeSetNW(origSetVector)
    META.SetNWAngle  = MakeSetNW(origSetAngle)

    print("[ARKAIA] NetVar system installed (client) — " .. ARK_NV._count .. " vars intercepted")
end)

-- Le reglage `ark_nv_migres` est replique par le serveur : on relit sa valeur chaque seconde (un changement de
-- convar repliquee ne previent pas toujours le client), plutot que de la lire a chaque GetNW*.
timer.Create("ARK_NV_Migres", 1, 0, function()
    local cv = ARK_NV.cvMigres
    if cv then ARK_NV.migresActifs = cv:GetBool() end
end)

