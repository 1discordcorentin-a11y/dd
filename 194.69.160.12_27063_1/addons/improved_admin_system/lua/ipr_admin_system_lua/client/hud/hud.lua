-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/hud/hud.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_HUD = {}
ipr_HUD.BlackListVehicle = {
    ["prop_vehicle_prisoner_pod"] = true,
}

-- ===========================================================================
-- LBDH : comptage des constructions (props) posees par chaque joueur, affiche
-- dans l'overlay du mode admin. On met en cache et on rafraichit toutes les
-- secondes plutot que de parcourir ents.GetAll() a chaque frame (trop lourd).
-- ===========================================================================
ipr_HUD.PropCounts = ipr_HUD.PropCounts or {}

local ipr_BuildClasses = {
    ["prop_physics"] = true,
    ["prop_physics_multiplayer"] = true,
    ["prop_dynamic"] = true,
}

local function ipr_IsBuildEntity(class)
    if ipr_BuildClasses[class] then return true end
    if string.StartWith(class, "gmod_") then return true end
    return false
end

local function ipr_RefreshPropCounts()
    local counts = {}
    local all = ents.GetAll()
    for i = 1, #all do
        local e = all[i]
        if IsValid(e) and e.CPPIGetOwner and ipr_IsBuildEntity(e:GetClass()) then
            local owner = e:CPPIGetOwner()
            if IsValid(owner) then
                counts[owner] = (counts[owner] or 0) + 1
            end
        end
    end
    ipr_HUD.PropCounts = counts
end

local function ipr_AdminStateHud()
    local ipr_CurTime = CurTime()
    local ipr_ColorAbs = math.abs(math.sin(ipr_CurTime * 1.5) * 170)
    local ipr_LocalPlayer = LocalPlayer()
    local ipr_LocalPlayerPos = ipr_LocalPlayer:GetPos()
    
    local ipr_Players = player.GetAll()
    local ipr_PlayersCount = #ipr_Players

    if (ipr_PlayersCount > 0) then
        local ipr_PlayerColorAbs = Color(0, 0, ipr_ColorAbs)

        for i = 1, ipr_PlayersCount do
            local ipr_Player = ipr_Players[i]
            if not IsValid(ipr_Player) then
               continue
            end
            if (ipr_Player == ipr_LocalPlayer) or (Improved_Admin_System.HudAdminPlayer) and Improved_Admin_System.HudAdminBypass[ipr_Player:GetUserGroup()] then
               continue
            end

            local ipr_PlayerPos = ipr_Player:GetPos()
            local ipr_PlayerInVehicle = ipr_Player:InVehicle()
            local ipr_PlayerPosToScreenMove = (ipr_PlayerInVehicle) and ipr_Player:OBBMins() / ipr_Player:OBBMaxs() + Vector(0, 0, 10) or ipr_Player:OBBMins() + ipr_Player:OBBMaxs()
            local ipr_PlayerPosToScreen = ipr_PlayerPos + ipr_PlayerPosToScreenMove
            
            ipr_PlayerPosToScreen = ipr_PlayerPosToScreen:ToScreen()
            if not ipr_PlayerPosToScreen.visible then
               continue
            end
            draw.SimpleText(ipr_HUD.Target, ipr_HUD.Font, ipr_PlayerPosToScreen.x, (ipr_PlayerInVehicle) and ipr_PlayerPosToScreen.y or ipr_PlayerPosToScreen.y - 15, ipr_PlayerColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            
            local ipr_PlayerDistToSqr = ipr_PlayerPos:DistToSqr(ipr_LocalPlayerPos)

            local ipr_DistVehPl = (ipr_PlayerDistToSqr < ipr_HUD.DistanceInVehicle)
            if (ipr_DistVehPl) then
                local ipr_PlayerNick = ipr_Player:Nick()
                draw.SimpleTextOutlined(ipr_PlayerNick, ipr_HUD.Font, ipr_PlayerPosToScreen.x, (ipr_PlayerInVehicle) and ipr_PlayerPosToScreen.y - 15 or ipr_PlayerPosToScreen.y - 35, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            end
            local ipr_DistInVehPl = (ipr_PlayerDistToSqr > ((ipr_PlayerInVehicle) and ipr_HUD.DistanceVehicle or ipr_HUD.DistancePlayer))
            if (ipr_DistInVehPl) then
                continue
            end

            local ipr_DistState = (ipr_PlayerDistToSqr < ipr_HUD.AdminState)
            local ipr_Team = team.GetName(ipr_Player:Team())

            if (ipr_DistState) then
                local ipr_NwPlayer = Improved_Admin_System:ReturnTargetNw(ipr_Player, nil, true)
                if (ipr_NwPlayer) then
                    draw.SimpleTextOutlined("Mode Admin", ipr_HUD.Font, ipr_PlayerPosToScreen.x, (ipr_PlayerInVehicle) and ipr_PlayerPosToScreen.y - 65 or ipr_PlayerPosToScreen.y - 155, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_NwPlayer["State"] and ipr_HUD.Color.green or ipr_HUD.Color.red)
                end

                if not ipr_PlayerInVehicle then
                    local ipr_PlayerStreamer = Improved_Admin_System:ReturnTargetNw(ipr_Player, "Streamer")
                    if (ipr_PlayerStreamer) then
                        draw.SimpleTextOutlined("Mode Streamer", ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 170, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.green)
                    end
                else
                    draw.SimpleTextOutlined(ipr_Team, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 50, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
                end
            end
            if not (ipr_PlayerInVehicle) then
                draw.SimpleTextOutlined(ipr_Team, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 50, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            end

            if (ipr_PlayerInVehicle) then
                local ipr_Passenger = (ipr_Player:GetVehicle():GetClass() == "prop_vehicle_jeep")
                draw.SimpleTextOutlined((ipr_Passenger) and "Conducteur" or "Passager", ipr_HUD.Font, ipr_PlayerPosToScreen.x, (ipr_PlayerInVehicle) and ipr_PlayerPosToScreen.y - 30 or ipr_PlayerPosToScreen.y - 40, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, (ipr_Passenger) and ipr_HUD.Color.orange or ipr_HUD.Color.yellow)
                continue
            end
            
            local ipr_PlayerFrags = ipr_Player:Frags()
            local ipr_PlayerDeath = ipr_Player:Deaths()
            local ipr_PlayerAlive = ipr_Player:Alive()
            local ipr_PlayerHealth = (ipr_PlayerAlive) and ipr_Player:Health() or 0
            local ipr_PlayerArmor = (ipr_PlayerAlive) and ipr_Player:Armor() or 0
            local ipr_PlayerMoney = (DarkRP) and (ipr_Player.getDarkRPVar) and ipr_Player:getDarkRPVar("money") and string.Comma(ipr_Player:getDarkRPVar("money")) ..Improved_Admin_System:ReturnLang("remb_moneysymb") or Improved_Admin_System:ReturnLang("hudunknown")

            local ipr_PlayerProps = ipr_HUD.PropCounts[ipr_Player] or 0
            draw.SimpleTextOutlined("Constructions : " ..ipr_PlayerProps, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 150, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudmoney") ..ipr_PlayerMoney, ipr_HUD.Font, ipr_PlayerPosToScreen.x , ipr_PlayerPosToScreen.y - 135, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudhealth") ..ipr_PlayerHealth, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 120, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudarmor") ..ipr_PlayerArmor, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 105, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudkilled") ..ipr_PlayerFrags, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 85, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("huddeath") ..ipr_PlayerDeath, ipr_HUD.Font, ipr_PlayerPosToScreen.x, ipr_PlayerPosToScreen.y - 70, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
        end
    end

    local ipr_Vehicles = ents.FindByClass("prop_vehicle_*")
    local ipr_VehicleCount = #ipr_Vehicles

    if (ipr_VehicleCount > 0) then
        local ipr_VehicleColorAbs = Color(ipr_ColorAbs, 0, 0)

        for i = 1, ipr_VehicleCount do
            local ipr_Vehicle = ipr_Vehicles[i]
            if not IsValid(ipr_Vehicle) then
               continue
            end
            local ipr_Class = ipr_Vehicle:GetClass()
            if (ipr_HUD.BlackListVehicle[ipr_Class]) then
                continue
            end

            local ipr_VehiclePos = ipr_Vehicle:GetPos()
            local ipr_VehiclePosToScreen = ipr_VehiclePos + ipr_Vehicle:OBBMins() + ipr_Vehicle:OBBMaxs()

            ipr_VehiclePosToScreen = ipr_VehiclePosToScreen:ToScreen()
            if not ipr_VehiclePosToScreen.visible then
               continue
            end

            local ipr_Owner = (ipr_Vehicle.CPPIGetOwner) and IsValid(ipr_Vehicle:CPPIGetOwner()) and ipr_Vehicle:CPPIGetOwner()
            if (Improved_Admin_System.HudAdminVehicle) and (ipr_Owner) and Improved_Admin_System.HudAdminBypass[ipr_Owner:GetUserGroup()] and (ipr_Owner ~= ipr_LocalPlayer) then
               continue
            end
            draw.SimpleText(ipr_HUD.Target, ipr_HUD.Font, ipr_VehiclePosToScreen.x, ipr_VehiclePosToScreen.y - 15, ipr_VehicleColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            
            local ipr_VehicleDistToSqr = ipr_VehiclePos:DistToSqr(ipr_LocalPlayerPos)
        
            local ipr_DistInVeh = (ipr_VehicleDistToSqr < ipr_HUD.DistanceInVehicle)
            if (ipr_DistInVeh) then
                local ipr_VehClass = ipr_HUD.GetVehicles[ipr_Vehicle:GetVehicleClass()]
                draw.SimpleTextOutlined(ipr_VehClass or Improved_Admin_System:ReturnLang("hudunknown"), ipr_HUD.Font, ipr_VehiclePosToScreen.x, ipr_VehiclePosToScreen.y - 50, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            end
            local ipr_DistOwner = (ipr_VehicleDistToSqr < ipr_HUD.DistanceOwner)
            if (ipr_DistOwner) then
                local ipr_VehNick = (ipr_Owner) and (ipr_Owner.Nick) and Improved_Admin_System:ReturnLang("hud_owner") ..ipr_Owner:Nick() or Improved_Admin_System:ReturnLang("hudunknown")
                draw.SimpleTextOutlined(ipr_VehNick, ipr_HUD.Font, ipr_VehiclePosToScreen.x, ipr_VehiclePosToScreen.y - 35, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            end
            local ipr_DistVeh = (ipr_VehicleDistToSqr > ipr_HUD.DistanceVehicle)
            if (ipr_DistVeh) then
               continue
            end
            
            local ipr_CarHealth = (ipr_Vehicle.SV_GetPercentHealth and ipr_Vehicle:SV_GetPercentHealth()) or (ipr_Vehicle.VC_getHealth and math.Round(ipr_Vehicle:VC_getHealth(true))) or Improved_Admin_System:ReturnLang("hudunknown")
            local ipr_CarFuel = (ipr_Vehicle.VC_fuelGet and math.Round(ipr_Vehicle:VC_fuelGet(true))) or (ipr_Vehicle.SV_GetFuel and ipr_Vehicle:SV_GetFuel()) or Improved_Admin_System:ReturnLang("hudunknown")
            local ipr_CarVelocity = ipr_Vehicle:GetVelocity():LengthSqr()
            local ipr_CarSpeed = math.Round(ipr_CarVelocity / ipr_HUD.CarSpeed)

            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudhealth") ..ipr_CarHealth, ipr_HUD.Font, ipr_VehiclePosToScreen.x, ipr_VehiclePosToScreen.y - 110, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudfuel") ..ipr_CarFuel, ipr_HUD.Font, ipr_VehiclePosToScreen.x, ipr_VehiclePosToScreen.y - 95, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
            draw.SimpleTextOutlined(Improved_Admin_System:ReturnLang("hudspeed") ..ipr_CarSpeed, ipr_HUD.Font, ipr_VehiclePosToScreen.x, ipr_VehiclePosToScreen.y - 80, ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, ipr_HUD.Outline, ipr_HUD.Color.blue)
        end
    end

    local ipr_HudEnabled = Improved_Admin_System.HudState

    if (ipr_HudEnabled) then
        local ipr_StateCloak = ipr_LocalPlayer:GetNoDraw() and (ipr_LocalPlayer:GetRenderMode() == RENDERMODE_TRANSALPHA) and (ipr_LocalPlayer:GetMaterial() == "Models/effects/vol_light001")
        local ipr_StateGod = ipr_LocalPlayer:IsFlagSet(FL_GODMODE)
        local ipr_StateNoClip = (ipr_LocalPlayer:GetMoveType() == MOVETYPE_NOCLIP)
        local ipr_LocalColorAbs = Color(ipr_ColorAbs, 0, 0)

        local ipr_PosHud = Improved_Admin_System.PosHud
        draw.SimpleText(ipr_PosHud[1][1].. " " ..Improved_Admin_System:ReturnLang("adminmode_text").. " " ..ipr_PosHud[1][1], ipr_HUD.Font, ipr_PosHud[1].w[Improved_Admin_System.HudWide], ipr_PosHud[1].h[Improved_Admin_System.HudHeight], ipr_HUD.Color.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(ipr_PosHud[2][1], ipr_HUD.Font, ipr_PosHud[2].w[Improved_Admin_System.HudWide], ipr_PosHud[2].h[Improved_Admin_System.HudHeight], (ipr_StateCloak) and (ipr_HUD.Color.green) or ipr_LocalColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(ipr_PosHud[3][1], ipr_HUD.Font,  ipr_PosHud[3].w[Improved_Admin_System.HudWide], ipr_PosHud[3].h[Improved_Admin_System.HudHeight],  (ipr_StateGod) and (ipr_HUD.Color.green) or ipr_LocalColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(ipr_PosHud[4][1], ipr_HUD.Font, ipr_PosHud[4].w[Improved_Admin_System.HudWide], ipr_PosHud[4].h[Improved_Admin_System.HudHeight], (ipr_StateNoClip) and (ipr_HUD.Color.green) or  ipr_LocalColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
        local ipr_Streamer = Improved_Admin_System:ReturnTargetNw(ipr_LocalPlayer, "Streamer")
        if (ipr_Streamer) then
            local ipr_StreamerColorAbs = Color(0, ipr_ColorAbs, 0)
            draw.SimpleText(ipr_PosHud[5][1], ipr_HUD.Font, Improved_Admin_System:ScreenWide() / 2, ipr_PosHud[2].h[Improved_Admin_System.HudHeight], ipr_StreamerColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end
end

hook.Add("ipr_AdminStateEvent", "Improved_Admin_System:ManageHud", function(bool)
    if not Improved_Admin_System.HudDisplay then
        return
    end

    if (bool) then
        if not ipr_HUD.InitList then
            ipr_HUD.GetVehicles = {}
            ipr_HUD.Font = "Admin_Sys_Font_T1"
            ipr_HUD.Target = "♦"
            ipr_HUD.Outline = 1
            ipr_HUD.CarSpeed = 10936.132983
            ipr_HUD.AdminState = 400^2
            ipr_HUD.DistancePlayer = 1000^2
            ipr_HUD.DistanceVehicle = 2000^2
            ipr_HUD.DistanceInVehicle = 7000^2
            ipr_HUD.DistanceOwner = 35000^2
            ipr_HUD.Color = {
                white = Color(236, 240, 241),
                green = Color(39, 174, 96),
                yellow = Color(131, 125, 44),
                blue = Color(52, 73, 94),
                orange = Color(199, 96, 28),
                red = Color(211, 0, 0),
            }

            local ipr_GetListVehicles = list.Get("Vehicles")
            for k, v in pairs(ipr_GetListVehicles) do
                if (ipr_HUD.BlackListVehicle[v.Class]) then
                    continue
                end

                ipr_HUD.GetVehicles[k] = v.Name
            end

            ipr_HUD.InitList = true
        end

        hook.Add("HUDPaint", "Improved_Admin_System:AdminStateHud", ipr_AdminStateHud)

        ipr_RefreshPropCounts()
        timer.Create("Improved_Admin_System:PropCounts", 1, 0, ipr_RefreshPropCounts)
    else
        hook.Remove("HUDPaint", "Improved_Admin_System:AdminStateHud")

        timer.Remove("Improved_Admin_System:PropCounts")
        ipr_HUD.PropCounts = {}
    end
end)

hook.Add("PostDrawOpaqueRenderables", "Improved_Admin_System:ForcedLockVehicle", function()
    local ipr_FindVehicle = Improved_Admin_System:ReturnNw()["Object"]
    local ipr_Length = table.Count(ipr_FindVehicle)
    if (ipr_Length < 1) then
        return
    end

    local ipr_LocalPlayer = LocalPlayer()
    local ipr_LocalPlayerPos = ipr_LocalPlayer:GetPos()
    local ipr_MaxDist = 1000^2
    local ipr_ColorIntensity = 255
    local ipr_ColorAlpha = 255

    local ipr_Max = 2
    local ipr_ColorCur = math.sin(CurTime() * 1.4) / 1 * ipr_Max
    local ipr_CMax = ipr_Max / 2
    local ipr_CTransition = ipr_CMax / 2

    if (ipr_ColorCur < ipr_CTransition) then
        ipr_LockedColorAbs = Color(ipr_ColorIntensity * (ipr_CMax - ipr_ColorCur * ipr_Max), 0, 0, ipr_ColorAlpha)
    else
        ipr_ColorCur = (ipr_ColorCur - ipr_CTransition) * ipr_Max
        ipr_LockedColorAbs = Color(ipr_ColorIntensity * ipr_ColorCur, ipr_ColorIntensity * ipr_ColorCur, ipr_ColorIntensity * ipr_ColorCur, ipr_ColorAlpha)
    end

    for k, v in pairs(ipr_FindVehicle) do
        if not IsValid(k) then
            continue
        end
        local ipr_Class = k:GetClass()
        if (ipr_HUD.BlackListVehicle[ipr_Class]) then
            continue
        end
        local ipr_VehLocked = v["VehLocked"]
        if not ipr_VehLocked then
            continue
        end

        local ipr_Pos = k:GetPos() + k:OBBMins() + k:OBBMaxs() + Vector(0, 0, 10)
        local ipr_DistSqr = k:GetPos():DistToSqr(ipr_LocalPlayerPos)
        if (ipr_DistSqr > ipr_MaxDist) then
            continue
        end
        
        local ipr_GSteamID64 = player.GetBySteamID64(ipr_VehLocked)
        ipr_GSteamID64 = (ipr_GSteamID64) and " par l'administrateur " ..ipr_GSteamID64:Nick() or " par un administrateur "
        local ipr_EyeAngle = ipr_LocalPlayer:EyeAngles().y - 90

        cam.Start3D2D(ipr_Pos, Angle(0, ipr_EyeAngle, 90), 0.3)
            draw.SimpleText("[Improved Admin System]", "Admin_Sys_Font_T1", 0, 0, ipr_LockedColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            draw.SimpleText("Véhicule verrouillé" ..ipr_GSteamID64.. " !", "Admin_Sys_Font_T1", 0, 15, ipr_LockedColorAbs, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        cam.End3D2D()
    end
end)
