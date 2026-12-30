-- oink.industries
-- lua source: addons/ark_ost/lua/entities/ent_ark_ostsound.lua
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

-- Zone OST : diffuse une musique aux joueurs autour.
--
-- Points importants (audit 2026-07-30) :
--  * RENDU VOULU : lecture 2D, PLEIN VOLUME dans toute la zone, exactement comme
--    une ecoute locale/preview. Pas de spatialisation 3D, pas d'attenuation par la
--    distance (le rendu positionnel etait moche et donnait une impression de
--    portee minuscule). Dans la zone -> on entend ; dehors -> le serveur coupe.
--  * Les messages sont cibles PAR DISTANCE (jamais SendPVS) : le rayon d'ecoute
--    depasse largement le PVS, sinon les stops ne partent jamais et les auditeurs
--    distants voyaient leur son coupe sans jamais le voir revenir.
--  * Un joueur peut se rendre sourd durablement (ply.Ark_OST_OptOut).

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "OST Sound Zone"
ENT.Spawnable = false

local OST_ENFORCED_MIN_DISTANCE = 500
local OST_ENFORCED_MAX_DISTANCE = 26000   -- aligne sur OST_ALLOWED_MAX_DISTANCE (sv_ost)
-- Plafond de validation != portee par defaut : retomber sur le plafond faisait
-- porter la zone sur toute la map quand maxDistance n'etait pas transmise.
local OST_DEFAULT_DISTANCE = 80 * 52.5    -- 80m, aligne sur zoneRange (cl_ost)

if SERVER then
    util.AddNetworkString("ARK_OST_PlaySound")
    util.AddNetworkString("ARK_OST_StopSound")

    -- Duree sure : SoundDuration renvoie 0 (pas nil) sur les .mp3, et 0 est
    -- truthy en Lua -> tout "or 300" etait inoperant et la zone mourait au
    -- premier Think. On sanitise donc explicitement.
    local function SafeDuration(d)
        d = tonumber(d)
        if not d or d <= 0 then return 300 end
        return d
    end

    function ENT:CanHear(ply)
        if not IsValid(ply) then return false end
        if ply.Ark_OST_OptOut then return false end   -- opt-out persistant du joueur
        return true
    end

    -- `ply` : un joueur ou une liste de joueurs. Le message est le meme pour
    -- tous ceux qui entrent au meme instant : un seul envoi pour toute la liste
    -- (ARK_NET_GUARD compte les envois, pas les destinataires).
    function ENT:SendPlayTo(ply)
        if not self.soundPath then return end
        if istable(ply) then
            if #ply == 0 then return end
        elseif not IsValid(ply) then
            return
        end
        net.Start("ARK_OST_PlaySound")
        net.WriteString(self.soundPath)
        net.WriteUInt(self:EntIndex(), 16)
        net.WriteFloat(self.minDistance)
        net.WriteFloat(self.maxDistance)
        net.WriteFloat(math.max(0, CurTime() - self.creationTime))
        net.WriteVector(self:GetPos())   -- le client en a besoin hors PVS (falloff)
        net.WriteFloat(self.duration or 300)
        net.Send(ply)
    end

    function ENT:SendStopTo(target)
        net.Start("ARK_OST_StopSound")
        net.WriteUInt(self:EntIndex(), 16)
        net.Send(target)
    end

    -- Tous les auditeurs actuels (cible par DISTANCE, pas par PVS).
    function ENT:Listeners()
        local t = {}
        for ply in pairs(self.playersInRange or {}) do
            if IsValid(ply) then t[#t + 1] = ply end
        end
        return t
    end

    -- (Re)planifie la mort de la zone. Appele au spawn ET apres pause/resume/seek
    -- (avant : timer.Simple pose une seule fois, jamais annule -> une zone en
    -- pause etait tuee de force et le resume devenait impossible).
    function ENT:ScheduleKill()
        local name = "ARK_OST_Kill_" .. self:EntIndex()
        timer.Remove(name)
        if self.isPaused then return end
        local left = math.max(1, (self.stopTime or CurTime()) - CurTime()) + 5
        timer.Create(name, left, 1, function()
            if IsValid(self) then
                self:BroadcastStop()
                self:Remove()
            end
        end)
    end

    function ENT:Initialize()
        self:SetModel("models/props_junk/garbage_metalcan001a.mdl")
        self:SetNoDraw(true)
        self:PhysicsInit(SOLID_NONE)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)

        self.duration    = SafeDuration(self.duration)
        self.minDistance = self.minDistance or OST_ENFORCED_MIN_DISTANCE
        self.maxDistance = self.maxDistance or OST_DEFAULT_DISTANCE
        self.playersInRange = {}
        self.isPaused = false
        self.creationTime = CurTime()
        self.stopTime = CurTime() + self.duration

        self:SetNWString("OST_SongName", self.songName or "Musique inconnue")
        self:SetNWString("OST_OwnerName", self.ownerName or "Inconnu")
        self:SetNWString("OST_OwnerSID", self.ownerSID or "")
        self:SetNWString("OST_SoundPath", self.soundPath or "")
        self:SetNWFloat("OST_Duration", self.duration)
        self:SetNWFloat("OST_MaxDistance", self.maxDistance)
        self:SetNWBool("OST_Paused", false)
        self:SetNWInt("OST_EntIndex", self:EntIndex())

        if self.soundPath then
            local pos = self:GetPos()
            local entrants = {}
            for _, ply in ipairs(player.GetAll()) do
                if self:CanHear(ply) and ply:GetPos():Distance(pos) <= self.maxDistance then
                    self.playersInRange[ply] = true
                    entrants[#entrants + 1] = ply
                end
            end
            self:SendPlayTo(entrants)
        end

        self:ScheduleKill()
    end

    function ENT:Think()
        -- Tick plus rapide qu'avant (2s) : a portee reduite un joueur en sprint
        -- traversait la zone sans presque rien entendre.
        self:NextThink(CurTime() + 0.5)

        if not self.isPaused and self.stopTime and CurTime() >= self.stopTime then
            self:BroadcastStop()
            self:Remove()
            return true
        end

        local pos = self:GetPos()
        local enterSqr = (self.maxDistance * 0.95) ^ 2
        local exitSqr  = (self.maxDistance * 1.05) ^ 2

        -- Entrees et sorties de ce passage partent chacune en UN envoi : un groupe
        -- qui arrive ensemble (teleport, evenement) faisait un message par joueur.
        local entrants, sortants
        for _, ply in ipairs(player.GetAll()) do
            if IsValid(ply) then
                local distSqr = ply:GetPos():DistToSqr(pos)
                local inside  = self.playersInRange[ply]

                -- La SORTIE est traitee meme en pause (avant : Think coupe net en
                -- pause -> un joueur qui s'eloignait gardait une station fantome).
                if inside and (distSqr > exitSqr or not self:CanHear(ply)) then
                    self.playersInRange[ply] = nil
                    sortants = sortants or {}
                    sortants[#sortants + 1] = ply
                elseif not inside and not self.isPaused and distSqr <= enterSqr and self:CanHear(ply) then
                    self.playersInRange[ply] = true
                    entrants = entrants or {}
                    entrants[#entrants + 1] = ply
                end
            else
                -- Purge les joueurs deconnectes (fuite memoire lente).
                self.playersInRange[ply] = nil
            end
        end
        if sortants then self:SendStopTo(sortants) end
        if entrants then self:SendPlayTo(entrants) end

        return true
    end

    function ENT:BroadcastStop()
        if not self.soundPath then return end
        local listeners = self:Listeners()
        if #listeners > 0 then self:SendStopTo(listeners) end
    end

    function ENT:OnRemove()
        timer.Remove("ARK_OST_Kill_" .. self:EntIndex())
        self:BroadcastStop()
    end
end

if CLIENT then
    ARK_OST_ActiveSounds = ARK_OST_ActiveSounds or {}
    ARK_OST_SoundInfo    = ARK_OST_SoundInfo or {}    -- [entIndex] = { pos, min, max, expire }
    local ARK_OST_Gen    = {}                          -- [entIndex] = jeton anti-callback perime

    local function StopIndex(entIndex)
        local st = ARK_OST_ActiveSounds[entIndex]
        if st and IsValid(st) then st:Stop() end
        ARK_OST_ActiveSounds[entIndex] = nil
        ARK_OST_SoundInfo[entIndex] = nil
        -- Previent le menu si c'etait SA zone (evite un pause/seek sur une zone morte).
        if ARK_OST and ARK_OST.NotifyZoneGone then ARK_OST.NotifyZoneGone(entIndex) end
    end
    ARK_OST_StopIndex = StopIndex

    net.Receive("ARK_OST_PlaySound", function()
        local soundPath = net.ReadString()
        local entIndex = net.ReadUInt(16)
        local minDist = net.ReadFloat()
        local maxDist = net.ReadFloat()
        local elapsed = net.ReadFloat()
        local zonePos = net.ReadVector()
        local duration = net.ReadFloat()

        if minDist < 0 or maxDist > OST_ENFORCED_MAX_DISTANCE * 2 then
            print("[ARK_OST] SECURITY: Invalid distance received from server!")
            return
        end

        -- Jeton de generation : sound.PlayFile est ASYNCHRONE. Deux PlaySound pour
        -- le meme index (ex: spawn + sync de connexion) creaient deux stations dont
        -- une seule restait referencee -> l'autre etait inarretable (musique en
        -- double impossible a couper). Le callback perime se suicide maintenant.
        local gen = (ARK_OST_Gen[entIndex] or 0) + 1
        ARK_OST_Gen[entIndex] = gen

        StopIndex(entIndex)

        ARK_OST_SoundInfo[entIndex] = {
            pos = zonePos,
            min = minDist,
            max = maxDist,
            expire = CurTime() + math.max(1, (duration or 300) - (elapsed or 0)) + 10,
        }

        local fullPath = "sound/" .. soundPath

        local function ApplyAndPlay(st)
            if ARK_OST_Gen[entIndex] ~= gen then st:Stop() return end
            if not ARK_OST_SoundInfo[entIndex] then st:Stop() return end  -- stoppe entre-temps
            ARK_OST_ActiveSounds[entIndex] = st
            st:SetVolume(ARK_OST and ARK_OST.LocalVolume or 0.7)
            if elapsed and elapsed > 0 then st:SetTime(elapsed) end
            st:Play()
        end

        -- Variantes de chemin testées en dernier recours (basename, extension).
        local attempts = {
            fullPath,
            "sound/ark_ost/" .. (string.match(soundPath, "([^/]+)$") or ""),
            (fullPath:gsub("%.wav$", ".mp3")),
            (fullPath:gsub("%.mp3$", ".wav")),
        }

        -- Lecture 2D UNIQUEMENT (jamais "3d") : on veut le meme rendu qu'une ecoute
        -- locale/preview, plein volume, sans spatialisation. Le mode 3D de BASS
        -- exigeait du mono (nos OST sont stereo) et rendait un son positionnel juge
        -- moche, avec une impression de portee minuscule.
        local function TryNext(idx, lastErr)
            local p = attempts[idx]
            if not p then
                print(string.format("[ARK_OST] Echec lecture zone '%s' (err %s)",
                    fullPath, tostring(lastErr)))
                return
            end
            sound.PlayFile(p, "noplay", function(s, e)
                if IsValid(s) then ApplyAndPlay(s) else TryNext(idx + 1, e) end
            end)
        end
        TryNext(1, nil)
    end)

    net.Receive("ARK_OST_StopSound", function()
        local entIndex = net.ReadUInt(16)
        ARK_OST_Gen[entIndex] = (ARK_OST_Gen[entIndex] or 0) + 1   -- tue un callback en vol
        StopIndex(entIndex)
    end)

    net.Receive("ARK_OST_ZoneUpdate", function()
        local entIndex = net.ReadUInt(16)
        local opcode = net.ReadUInt(3)

        local station = ARK_OST_ActiveSounds[entIndex]
        local info = ARK_OST_SoundInfo[entIndex]

        if opcode == 1 then
            if IsValid(station) then station:Pause() end

        elseif opcode == 2 then
            local elapsed = net.ReadFloat()
            if IsValid(station) then
                station:SetTime(elapsed)
                station:Play()
            end

        elseif opcode == 3 then
            local newTime = net.ReadFloat()
            if IsValid(station) then station:SetTime(newTime) end

        elseif opcode == 4 then
            local newMaxDist = net.ReadFloat()
            local newMinDist = math.min(newMaxDist * 0.3, OST_ENFORCED_MIN_DISTANCE)
            if info then
                info.min = newMinDist
                info.max = newMaxDist
            end
            -- Set3DFadeDistance ne fait rien sur une station 2D, donc dans les faits
            -- rien ici : la nouvelle portee est appliquee par le serveur, qui ajoute
            -- ou retire les auditeurs selon la distance.
            if IsValid(station) then station:Set3DFadeDistance(newMinDist, newMaxDist) end
        end
    end)

    -- Volume + backstop temporel. On ne se fie plus a Entity(entIndex) : une zone
    -- hors PVS est NULL cote client alors qu'elle existe serveur -> l'ancien code
    -- coupait le son des auditeurs distants et ne le relancait jamais.
    -- Plus aucun calcul de distance ici : l'appartenance a la zone est decidee par
    -- le serveur (ENT:Think, avec hysteresis), le client se contente d'obeir.
    hook.Add("Think", "ARK_OST_UpdateSoundPositions", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local baseVol = (ARK_OST and ARK_OST.LocalVolume) or 0.7

        for entIndex, station in pairs(ARK_OST_ActiveSounds) do
            if not IsValid(station) then
                ARK_OST_ActiveSounds[entIndex] = nil
                ARK_OST_SoundInfo[entIndex] = nil
            else
                local info = ARK_OST_SoundInfo[entIndex]

                -- Backstop TEMPOREL (et non plus "entite invalide") : si le stop
                -- reseau n'arrive jamais, le son s'arrete a la fin annoncee.
                if info and info.expire and CurTime() > info.expire then
                    StopIndex(entIndex)
                else
                    -- RENDU "PREVIEW" VOULU (Slayn) : la musique s'entend PARTOUT dans
                    -- la zone au VOLUME PLEIN, exactement comme un ecoute locale. Pas
                    -- d'attenuation par la distance, pas de spatialisation 3D (le rendu
                    -- positionnel etait juge moche et donnait une impression de portee
                    -- minuscule). On est dans la zone -> on entend normalement ; on en
                    -- sort -> le serveur coupe.
                    station:SetVolume(baseVol)
                end
            end
        end
    end)

    function ENT:Draw()

    end
end

