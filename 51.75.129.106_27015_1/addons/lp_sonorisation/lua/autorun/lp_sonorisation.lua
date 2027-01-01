-- oink.industries
-- lua source: addons/lp_sonorisation/lua/autorun/lp_sonorisation.lua
local internetPrompted=CLIENT and LP_Sono and LP_Sono.InternetPrompted
if CLIENT and LP_Sono then
    if LP_Sono.CloseGuide then LP_Sono.CloseGuide() end
    if LP_Sono.ReleaseCables then LP_Sono.ReleaseCables() end
    if LP_Sono.ResetVoices then LP_Sono.ResetVoices() end
    if LP_Sono.StopAll then LP_Sono.StopAll() end
    if LP_Sono.StopVisuals then LP_Sono.StopVisuals() end
    if LP_Sono.StopRadioBrowsers then LP_Sono.StopRadioBrowsers() end
    if IsValid(LP_Sono.Frame) then LP_Sono.Frame:Remove() end
end
LP_Sono = {}
local S = LP_Sono
if CLIENT then S.InternetPrompted=internetPrompted end
local base = "lp_sonorisation/"
if SERVER then
    AddCSLuaFile()
    for _, name in ipairs({"config", "catalogue", "stage", "songs", "cl_stage", "cl_ui", "cl_guide", "scene_data", "scene", "diff_data", "diffusion", "cl_scene", "cl_diffusion", "cl_service", "cl_motion", "cl_visual", "routes", "cl_sockets", "ports", "cl_routes", "dsp", "cl_radio_eq", "acoustics", "client", "effects", "panel", "bench"}) do
        AddCSLuaFile(base .. name .. ".lua")
    end
    AddCSLuaFile(base .. "light_program.lua")
    AddCSLuaFile(base .. "cl_light_program.lua")
end
include(base .. "config.lua")

include(base .. "catalogue.lua")
if SERVER and resource then
    if type(S.WorkshopID)=="string" and S.WorkshopID:match("^[1-9]%d*$") then
        resource.AddWorkshop(S.WorkshopID)
    else
        print("[LP Sono] WorkshopID vide ou invalide. Les fichiers déclarés doivent être disponibles en FastDL.")
        if resource.AddSingleFile then
            local extensions={mdl=true,vvd=true,vtx=true,phy=true,vmt=true,vtf=true,png=true,mp3=true,ogg=true,wav=true}
            local function declare(dir)
                local files,dirs=file.Find(dir.."/*","GAME")
                for _,name in ipairs(files or {}) do
                    if extensions[name:match("%.([%w]+)$")] then resource.AddSingleFile(dir.."/"..name) end
                end
                for _,name in ipairs(dirs or {}) do declare(dir.."/"..name) end
            end
            for _,dir in ipairs({"models/lp_sonorisation","materials/models/lp_sonorisation","materials/lp_sonorisation","sound/lp_sonorisation"}) do
                declare(dir)
            end
        end
    end
end
include(base .. "stage.lua")
include(base .. "light_program.lua")
include(base .. "scene_data.lua")
include(base .. "scene.lua")
include(base .. "diff_data.lua")
include(base .. "diffusion.lua")
include(base .. "routes.lua")
include(base .. "cl_sockets.lua")
include(base .. "ports.lua")
for id, product in pairs(S.Products) do
    local kind = product.kind
    local brand = S.Brands[product.line]
    local ent = {
        Type = "anim", Base = "base_anim", PrintName = product.ref.." • "..product.style.." • "..product.rating,
        Category = "LP Sono • "..brand.name.." / "..brand.style, LPProduct = id, Spawnable = true,
        AdminOnly = true, LPKind = kind, LPDevice = true, DoNotDuplicate = true
    }
    if kind=="desk" then
        -- Les deux programmes partagent la chaîne réseau réservée au spectacle.
        function ent:GetSequencePlan() return self:GetShowPrograms():match("^[^|]*") end
        function ent:GetLightPlan() return self:GetShowPrograms():match("|(.*)$") or "" end
        function ent:SetSequencePlan(plan) self:SetShowPrograms(plan.."|"..self:GetLightPlan()) end
        function ent:SetLightPlan(plan) self:SetShowPrograms(self:GetSequencePlan().."|"..plan) end
    end
    function ent:SetupDataTables()
        self:NetworkVar("Entity", 1, "Supply")
        self:NetworkVar("Bool", 9, "BranchB")
        if self.LPKind=="ledwall" then self:NetworkVar("String",0,"VisualProgram") end
        if self.LPKind=="fog" or self.LPKind=="supply" then self:NetworkVar("Int", 8, "Reserve") end
        if self.LPKind=="fog" then
            self:NetworkVar("Float", 0, "FogPulseUntil")
            self:NetworkVar("Float", 1, "FogTestUntil")
            self:NetworkVar("Entity", 4, "FogPulseDesk")
        end
        if S.StageFX[self.LPKind] then
            self:NetworkVar("Float",0,"StageFXUntil")
            self:NetworkVar("Entity",4,"StageFXDesk")
        end
        self:NetworkVar("Bool", 5, "Unpowered")
        self:NetworkVar("Bool", 6, "Wired")
        if self.LPKind == "supply" then
            self:NetworkVar("Int", 7, "LoadWatts")
            self:NetworkVar("Int", 9, "LoadB")
            self:NetworkVar("Bool", 10, "TripA")
            self:NetworkVar("Bool", 11, "TripB")
            self:NetworkVar("Bool", 7, "Running")
            self:NetworkVar("Bool", 8, "Tripped")
        elseif self.LPKind == "mic" then
            self:NetworkVar("Int", 7, "MicLevel")
            if self.LPProduct=="voxhf" then self:NetworkVar("Int",8,"Reserve") end
            self:NetworkVar("Int", 9, "VoiceDB")
            self:NetworkVar("Int",10,"VoiceCut")
            self:NetworkVar("Int",11,"VoicePriority")
            self:NetworkVar("Int",12,"VoiceSafe")
            self:NetworkVar("Bool",10,"VoiceLive")
            self:NetworkVar("Bool",11,"VoiceReceived")
            self:NetworkVar("Bool",12,"VoiceRouted")
            self:NetworkVar("Entity", 2, "Announcer")
            if self.LPProduct=="voxhf" then self:NetworkVar("Entity",3,"Holder") end
        elseif self.LPProduct=="retour" then
            self:NetworkVar("Entity",2,"FoldSource")
            self:NetworkVar("Int",7,"FoldMusic")
            self:NetworkVar("Int",8,"FoldVoice")
            self:NetworkVar("Int",9,"FoldOther")
        end
        if self.LPKind == "desk" then
            self:NetworkVar("Entity", 2, "ClockDesk")
            self:NetworkVar("Entity", 3, "LightClock")
            self:NetworkVar("Entity", 4, "VideoScreen")
            self:NetworkVar("Float", 12, "VideoStart")
            self:NetworkVar("Float", 13, "VideoHold")
            self:NetworkVar("Int", 31, "VideoGain")
            self:NetworkVar("Bool", 13, "VideoMuted")
            self:NetworkVar("Float", 7, "RateA")
            self:NetworkVar("Float", 8, "RateB")
            self:NetworkVar("String", 0, "Source")
            self:NetworkVar("String", 1, "Scene")
            self:NetworkVar("String", 2, "SourceB")
            self:NetworkVar("Bool", 3, "LiveB")
            self:NetworkVar("Float", 2, "StartedB")
            self:NetworkVar("Float", 3, "FogUntil")
            self:NetworkVar("String", 3, "ShowPrograms")
            self:NetworkVar("Float", 9, "LightStart")
            self:NetworkVar("Float", 10, "LightRevision")
            self:NetworkVar("Float", 11, "LightMode")
            self:NetworkVar("Int", 29, "ShowStep")
            self:NetworkVar("Float", 6, "StepEnd")
            self:NetworkVar("Int", 30, "MemoryMask")
            self:NetworkVar("Float", 4, "HoldA")
            self:NetworkVar("Float", 5, "HoldB")
            self:NetworkVar("Float", 0, "Started")
            self:NetworkVar("Float", 1, "BeatStart")
            self:NetworkVar("Bool", 0, "Live")
            self:NetworkVar("Bool", 1, "Blackout")
            self:NetworkVar("Bool", 2, "Reactive")
            for i, key in ipairs(S.MixKeys) do self:NetworkVar("Int", i-1, key) end
        else
            self:NetworkVar("Entity", 0, "Desk")
            self:NetworkVar("Bool", 0, "Muted")
            self:NetworkVar("Bool", 1, "LockedAim")
            self:NetworkVar("Int", 5, "SoundZone")
            self:NetworkVar("Int", 6, "Address")
            for i,k in ipairs(S.PatchKeys) do self:NetworkVar("Int", i-1, k) end
        end
    end
    if SERVER then
        function ent:UpdateTransmitState() return TRANSMIT_ALWAYS end
        function ent:Initialize()
            if SERVER and S.TrackDevice then S.TrackDevice(self) end
            if self.LPKind=="mic" then self:SetMicLevel(100) end
            local controls=self.LPKind=="mic" and S.VoiceControls or self.LPProduct=="retour" and S.FoldControls
            for key,range in pairs(controls or {}) do self["Set"..key](self,range[3]) end
            if self.SetReserve then self:SetReserve(100) end
            local cfg = S.Gear[self.LPKind]
            local p = S.Product(self)
            local path = p.model
            if self.lpStand and self.LPProduct~="dmx" then
                local raised = "models/lp_sonorisation/"..p.line.."/desk_stand.mdl"
                if util.IsValidModel(raised) then path=raised else self.lpStand=false end
            end
            local custom = util.IsValidModel(path)
            self.lpFeet=custom
            local generic = not custom and util.IsValidModel(cfg.model)
            self:SetModel(custom and path or generic and cfg.model or cfg.fallback)
            local series = S.Brands[p.line]
            if not custom then self:SetColor(Color(unpack(series.rgb))) end
            self:PhysicsInit(SOLID_VPHYSICS)
            self:SetMoveType(MOVETYPE_VPHYSICS)
            self:SetSolid(SOLID_VPHYSICS)
            self:SetUseType(SIMPLE_USE)
            if not custom and not generic and series.scale~=1 then
                self:SetModelScale(series.scale,0)
                self:Activate()
            end
            local phys = self:GetPhysicsObject()
            if IsValid(phys) then phys:EnableMotion(false) end
            if self.LPKind == "desk" then
                self:SetRateA(1) self:SetRateB(1)
                self:SetScene(p.scene)
                self:SetBeatStart(CurTime())
                for key, range in pairs(S.Ranges) do self["Set"..key](self, range[3]) end
                self:SetRadius(p.radius)
            else
                for k,r in pairs(S.PatchRanges) do self["Set"..k](self,r[3]) end
                self:SetBank(S.GroupDefaults[self.LPKind])
            end
        end
        function ent:SpawnFunction(ply, tr, class)
            if not tr.Hit or not S.Staff(ply,"spawn") then return end
            return S.PlaceAligned(ply, self.LPProduct, tr, self.LPKind=="desk" and ply:KeyDown(IN_WALK))
        end
        function ent:Use(ply) S.Use(self, ply) end
    else
        function ent:Initialize()
            -- Le premier événement réseau peut précéder la définition de LPDevice.
            if S.Known then S.Known[self]=true end
        end
        function ent:Draw()
            if EyePos():DistToSqr(self:GetPos())<4800^2 then
                if S.DrawTilt then S.DrawTilt(self) end
                if S.MoveParts then S.MoveParts(self) end
                self:DrawModel()
                if S.DrawStatus then S.DrawStatus(self) end
                if self.LPKind=="ledwall" and S.DrawWall then S.DrawWall(self) end
            end
        end
    end
    scripted_ents.Register(ent, "lp_sono_" .. id)
end

if SERVER then
    local devices,positions,snapshot={},{}
    local function removeDevice(e)
        local at=positions[e]
        if not at then return end
        positions[e]=nil
        snapshot=nil
        table.remove(devices,at)
        for i=at,#devices do positions[devices[i]]=i end
    end
    function S.TrackDevice(e)
        if IsValid(e) and e.LPDevice and not positions[e] then
            devices[#devices+1]=e
            positions[e]=#devices
            snapshot=nil
        end
    end
    function S.DevicesList()
        if not snapshot then
            snapshot={}
            for i,e in ipairs(devices) do snapshot[i]=e end
        end
        return snapshot
    end
    function S.RefreshDevices()
        devices,positions,snapshot={},{},nil
        for _,e in ipairs(ents.FindByClass("lp_sono_*")) do S.TrackDevice(e) end
    end
    hook.Add("EntityRemoved","LPSono.Registry",removeDevice)
    hook.Add("PostCleanupMap","LPSono.Registry",S.RefreshDevices)
    S.RefreshDevices()
end
if SERVER then
    include(base .. "sv_routes.lua")
    include(base .. "server.lua")
    include(base .. "sv_company.lua")
    include(base .. "sv_service.lua")
    include(base .. "sv_scene.lua")
    include(base .. "sv_diffusion.lua")
    include(base .. "sv_stage.lua")
else
    include(base .. "acoustics.lua")
    include(base .. "dsp.lua")
    include(base .. "cl_radio_eq.lua")
    include(base .. "client.lua")
    include(base .. "cl_routes.lua")
    include(base .. "cl_stage.lua")
    include(base .. "cl_service.lua")
    include(base .. "cl_motion.lua")
    include(base .. "effects.lua")
    include(base .. "cl_ui.lua")
    include(base .. "cl_light_program.lua")
    include(base .. "cl_guide.lua")
    include(base .. "cl_scene.lua")
    include(base .. "cl_visual.lua")
    include(base .. "cl_diffusion.lua")
    include(base .. "panel.lua")
    include(base .. "bench.lua")
end

