-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/interaction/client/main.lua
Aeris.Interaction.Client = Aeris.Interaction.Client or {}

local function GetLocalCharacterKey()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local iSlot = ply.GetCharacterSlot and ply:GetCharacterSlot()
    if iSlot then return tostring(iSlot) end

    local sId = ply.GetCharacterID and ply:GetCharacterID()
    if sId and sId ~= "" then return tostring(sId) end
end

local function GetIntroducedFile(charKey)
    return "aeris_interaction/character_" .. charKey .. ".json"
end

local function AddIntroduced(data, charKey, sSteamID, sName)
    if not istable(data[sSteamID]) then data[sSteamID] = {} end
    data[sSteamID][sName] = true

    file.CreateDir("aeris_interaction")
    file.Write(GetIntroducedFile(charKey), util.TableToJSON(data, true))
end

net.Receive("AerisInteraction:Introduce", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    local charKey, sName = GetLocalCharacterKey(), ply:getDarkRPVar("rpname")
    if not charKey or not sName then return end

    AddIntroduced(LocalPlayer():GetIntroducedPlayers(), charKey, ply:SteamID(), sName)
end)

hook.Add("Aeris:CharacterCreator:TrainerCreated", "aeris/interaction/forget-introduced", function(iSlot)
    file.Delete(GetIntroducedFile(iSlot))
    LocalPlayer().IntroducedPlayers = nil
end)

local RY = function(x) return ScrH() * (x / 1080) end

local function GetStopBeingCarriedBind()
    if Aeris.Bind and Aeris.Bind.GetBindCode then
        return Aeris.Bind:GetBindCode("aeris_stop_being_carried", KEY_X)
    end
    return KEY_X
end

local function RegisterCarriedBind()
    if not Aeris.Bind or not Aeris.Bind.RegisterAction then return end

    Aeris.Bind:RegisterAction("aeris_stop_being_carried", function()
        local ply = LocalPlayer()
        if not IsValid(ply) or not ply:GetNW2Bool("Aeris:Carried") then return end

        net.Start("AerisInteraction:StopBeingCarried")
        net.SendToServer()
    end)
end

RegisterCarriedBind()
hook.Add("Aeris:Loaded", "Aeris.Interaction:CarriedBind", RegisterCarriedBind)

local CARRIER_CHASE_DISTANCE = 130
local CARRIER_CHASE_HEIGHT = 25
local CARRIER_CHASE_HULL = Vector(4, 4, 4)

local function GetCarrier()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:GetNW2Bool("Aeris:Carried") then return end

    local carrier = ply:GetNW2Entity("Aeris:Carrier")
    if IsValid(carrier) and carrier:IsPlayer() then return carrier end
end

hook.Add("CalcView", "AerisInteraction:CarrierChaseCam", function(ply, _, _, fov)
    if ply ~= LocalPlayer() then return end

    local carrier = GetCarrier()
    if not carrier then return end

    local viewAng = carrier:EyeAngles()
    local targetPos = carrier:EyePos()
    local desiredPos = targetPos - viewAng:Forward() * CARRIER_CHASE_DISTANCE + Vector(0, 0, CARRIER_CHASE_HEIGHT)

    local tr = util.TraceHull({
        start = targetPos,
        endpos = desiredPos,
        mins = -CARRIER_CHASE_HULL,
        maxs = CARRIER_CHASE_HULL,
        filter = {ply, carrier},
        mask = MASK_SOLID
    })

    local viewPos = desiredPos
    if tr.Hit then
        viewPos = tr.HitPos + (targetPos - desiredPos):GetNormalized() * 4
    end

    return {
        origin = viewPos,
        angles = viewAng,
        fov = fov,
        drawviewer = true
    }
end)

hook.Add("CreateMove", "AerisInteraction:CarrierSyncView", function(cmd)
    local carrier = GetCarrier()
    if not carrier then return end

    cmd:SetViewAngles(carrier:EyeAngles())
end)

hook.Add("HUDPaint", "AerisInteraction:CarriedHUD", function()
    if not Aeris.HUD.ShouldDraw() then return end
    if not GetCarrier() then return end

    local iBind = GetStopBeingCarriedBind()
    local sBind = input.GetKeyName(iBind)
    sBind = sBind and sBind:upper() or "X"

    local sText = "Appuyez sur " .. sBind .. " pour descendre"
    draw.SimpleText(sText, Aeris:Font(33, "SemiBold", 4), ScrW() / 2, ScrH() - RY(20), color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
    draw.SimpleText(sText, Aeris:Font(33, "SemiBold"), ScrW() / 2, ScrH() - RY(20), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end)

net.Receive("AerisInteraction:CarryRequest", function()
    local carrier = net.ReadEntity()
    if not IsValid(carrier) then return end
    if not Aeris.Modals then return end

    Aeris.Modals:CreateModal({
        title = "Demande de portage",
        content = carrier:Nick() .. " souhaite vous porter. Accepter ?",
        confirm = "Accepter",
        callback = function()
            net.Start("AerisInteraction:CarryResponse")
            net.WriteEntity(carrier)
            net.WriteBool(true)
            net.SendToServer()
        end,
        type = "two-choices",
        second_choice_callback = function()
            net.Start("AerisInteraction:CarryResponse")
            net.WriteEntity(carrier)
            net.WriteBool(false)
            net.SendToServer()
        end,
        second_choice_text = "Refuser",
        second_choice_text_color = Color(255, 50, 71),
        second_choice_color = Color(100, 43, 36),
    })
end)

local meta = FindMetaTable("Player")

function meta:GetIntroducedPlayers()
    local charKey = self == LocalPlayer() and GetLocalCharacterKey()
    if not charKey then return {} end

    if not self.IntroducedPlayers or self.IntroducedCharacter ~= charKey then
        local sData = file.Read(GetIntroducedFile(charKey), "DATA") or ""
        self.IntroducedPlayers = util.JSONToTable(sData, false, true) or {}
        self.IntroducedCharacter = charKey
    end

    return self.IntroducedPlayers
end

function meta:HasIntroducedPlayer(ply)
    if not IsValid(ply) then return false end

    local sSteamID, sName = ply:SteamID(), ply:getDarkRPVar("rpname")
    local data = self:GetIntroducedPlayers()
    if not sName or not data[sSteamID] then return false end

    if data[sSteamID] == true then
        AddIntroduced(data, GetLocalCharacterKey(), sSteamID, sName)
    end

    return data[sSteamID][sName] == true
end

net.Receive("AerisInteraction:Message", function()
    local message = net.ReadString()
    local color = net.ReadColor()

    chat.AddText(color, "[Interaction] ", Color(255, 255, 255), message)
end)

if GetConVar("developer"):GetInt() > 0 then
    hook.Add("HUDPaint", "AerisInteraction:Debug", function()
        if not Aeris.HUD.ShouldDraw() then return end
        local target = Aeris.Interaction.GetTargetPlayer()
        if not target then return end

        local distance = Aeris.Interaction.GetDistance(LocalPlayer(), target)
        draw.SimpleText("Joueur ciblé: " .. target:Nick(), "DermaDefault", 10, 10, Color(255, 255, 255))
        draw.SimpleText("Distance: " .. math.Round(distance), "DermaDefault", 10, 25, Color(255, 255, 255))
    end)
end

properties.Add("copy_steamid", {
    MenuLabel = "#steamid",
    Order = 999,
    MenuIcon = "icon16/page_copy.png",
    Filter = function(self, ent, ply)
        if not IsValid(ent) then return false end
        return ent:IsPlayer()
    end,
    Action = function(self, ent)
        SetClipboardText(ent:SteamID64())
        notification.AddLegacy("SteamID copied", NOTIFY_GENERIC, 5)
        surface.PlaySound("buttons/button15.wav")
    end,
})

