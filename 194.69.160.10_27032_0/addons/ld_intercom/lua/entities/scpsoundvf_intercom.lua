-- oink.industries
-- lua source: addons/ld_intercom/lua/entities/scpsoundvf_intercom.lua
if SERVER then AddCSLuaFile() end

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Système d'intercom"
ENT.Category = "SCP SOUND VF"
ENT.Spawnable = true
ENT.AdminOnly = false

ENT.MaxDistance = 100

--- Initialise le modèle et la physique du microphone.
function ENT:Initialize()
    if SERVER then
        self:SetModel("models/cod/bo1/interrogation_room/p_int_microphone.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        self:DropToFloor()
        local phys = self:GetPhysicsObject()

        if IsValid(phys) then
            phys:Wake()
        end

        local timerSuffix = self:EntIndex()
        self.IntercomStartTimer = "SCPSoundVF_IntercomStart_" .. timerSuffix
        self.IntercomCheckTimer = "SCPSoundVF_IntercomCheck_" .. timerSuffix
    end
end

--- Place le microphone au point visé par le joueur (Player, TraceResult). Retourne l'entité créée.
function ENT:SpawnFunction(ply, tr)
    if not tr.Hit then return end

    local SpawnPos = tr.HitPos + tr.HitNormal

    local ent = ents.Create("scpsoundvf_intercom")
    if not IsValid(ent) then return end
    ent:SetPos(SpawnPos)
    ent:SetAngles(ply:GetAngles() + Angle(0, -90, 0))
    ent:Spawn()
    ent:Activate()

    return ent
end

if not SERVER then return end

-- Garder les réservations et le routage lors d'un rafraîchissement Lua.
SCPSNDVF = SCPSNDVF or {}
SCPSNDVF.IntercomPending = SCPSNDVF.IntercomPending or {}
SCPSNDVF.IntercomActive = SCPSNDVF.IntercomActive or {}
local pendingIntercoms = SCPSNDVF.IntercomPending
local activeIntercoms = SCPSNDVF.IntercomActive
local startDelay = 2.5
local voiceEvent = "PlayerCanHearPlayersVoice"
local voiceHook = "SCPSoundVF_Intercom"
local voiceHooks

-- Réutiliser les refus du serveur aussi quand l'intercom répond avant ces hooks.
local voiceRestrictions = {
    "SAM.Chat.Gag",
    "FAdmin_Voicemute",
    "GlorifiedHandcuffs.PlayerMeta.PlayerCanHearPlayersVoice",
    "LD.Spectateur",
    "LD.SCP.Deaf",
    "sR:PreventHearingOutsideSit",
}

--- Diffuse une annonce (Player, Player). Retourne la décision et la spatialisation.
local function CanHearIntercom(listener, talker)
    if not activeIntercoms[talker] then return end

    for i = 1, #voiceRestrictions do
        local restriction = voiceHooks[voiceRestrictions[i]]
        if restriction and restriction(listener, talker) == false then return false end
    end
    return true, false
end

--- Enregistre le routage pour la première annonce active.
local function EnableIntercomVoice()
    hook.Add(voiceEvent, voiceHook, CanHearIntercom)
    -- Garder la table des hooks, dont les callbacks peuvent être remplacés à chaud.
    voiceHooks = hook.GetTable()[voiceEvent]
end

-- Nettoyage du routage spatial lors d'un rafraîchissement Lua.
hook.Remove("PCMStream", "LD.Intercom.Speakers")
hook.Remove("PlayerUse", "LD.Intercom.Capture")
hook.Remove("PlayerDeath", "SCPSoundVF_IntercomDeath")

--- Vérifie qu'un joueur (Player) est encore à portée du micro (Entity).
--- Retourne un booléen.
local function IsInRange(microphone, ply)
    return IsValid(ply)
        and ply:Alive()
        and microphone:GetPos():DistToSqr(ply:GetPos()) <= microphone.MaxDistance * microphone.MaxDistance
end

--- Réserve le micro au joueur (Player), ou annule son annonce.
function ENT:Use(activator)
    if not IsValid(activator) or not activator:IsPlayer() then return end
    if self.IntercomPlayer == activator then
        self:StopIntercom()
        return
    end
    if self.IntercomPlayer or pendingIntercoms[activator] or activeIntercoms[activator] then return end
    if not IsInRange(self, activator) then return end

    local firstAnnouncement = not next(pendingIntercoms) and not next(activeIntercoms)
    self.IntercomPlayer = activator
    pendingIntercoms[activator] = self

    if firstAnnouncement then
        net.Start("BENPRS:SCPSOUNDVF::INTERCOM_HUD")
        net.WriteBool(true)
        net.Broadcast()
    end

    local startsAt = CurTime() + startDelay
    net.Start("BENPRS:SCPSOUNDVF::INTERCOM_HUD_SPEAK")
    net.WriteBool(true)
    net.WriteFloat(startsAt)
    net.Send(activator)

    timer.Create(self.IntercomStartTimer, startDelay, 1, function()
        if not IsValid(self) or pendingIntercoms[activator] ~= self then return end
        if not IsInRange(self, activator) then
            self:StopIntercom()
            return
        end

        local firstActive = not next(activeIntercoms)
        pendingIntercoms[activator] = nil
        activeIntercoms[activator] = self
        if firstActive then EnableIntercomVoice() end

        timer.Create(self.IntercomCheckTimer, 0.5, 0, function()
            if IsValid(self) and not IsInRange(self, activator) then
                self:StopIntercom()
            end
        end)

        if LDVoiceFX then LDVoiceFX.Refresh(activator) end
    end)
end

--- Libère le micro et retire le joueur du routage.
--- disconnected (boolean, facultatif) indique de ne plus lui envoyer de HUD.
function ENT:StopIntercom(disconnected)
    local ply = self.IntercomPlayer
    if not ply then return end

    self.IntercomPlayer = nil
    timer.Remove(self.IntercomStartTimer)
    timer.Remove(self.IntercomCheckTimer)

    local wasActive = activeIntercoms[ply] == self
    pendingIntercoms[ply] = nil
    activeIntercoms[ply] = nil
    local noActiveIntercom = not next(activeIntercoms)
    if wasActive and noActiveIntercom then
        hook.Remove(voiceEvent, voiceHook)
    end

    if noActiveIntercom and not next(pendingIntercoms) then
        net.Start("BENPRS:SCPSOUNDVF::INTERCOM_HUD")
        net.WriteBool(false)
        net.Broadcast()
    end

    if IsValid(ply) then
        if not disconnected then
            net.Start("BENPRS:SCPSOUNDVF::INTERCOM_HUD_SPEAK")
            net.WriteBool(false)
            net.Send(ply)
        end
        if wasActive and not disconnected and LDVoiceFX then
            LDVoiceFX.Refresh(ply)
        end
    end
end

--- Libère le routage et les timers lors de la suppression du micro.
function ENT:OnRemove()
    self:StopIntercom()
end

-- Reprendre une annonce active après un rafraîchissement Lua.
if next(activeIntercoms) then
    EnableIntercomVoice()
else
    hook.Remove(voiceEvent, voiceHook)
end

hook.Add("PlayerDisconnected", "SCPSoundVF_IntercomDisconnect", function(ply)
    local microphone = activeIntercoms[ply] or pendingIntercoms[ply]
    if microphone then microphone:StopIntercom(true) end
end)


