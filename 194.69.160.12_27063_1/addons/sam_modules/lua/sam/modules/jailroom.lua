-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/jailroom.lua
if SAM_LOADED then return end

local sam, command, language = sam, sam.command, sam.language   

if SERVER then
    --util.AddNetworkString( "SAMFriendsCheck" )        
end

function samJailRoom(ply, length)
    if not IsValid(ply) then return end
    if not isnumber(length) or length < 0 then
        length = 0
    end

    if ply:sam_get_nwvar("frozen") then
        RunConsoleCommand("sam", "unfreeze", "#" .. ply:EntIndex())
    end

    if ply.sam_jail_props then
        for k, v in ipairs(ply.sam_jail_props) do
            if IsValid(v) then
                v:Remove()
            end
        end
        local ply_jail_props = {}
        ply.sam_jail_props = ply_jail_props

        ply:sam_set_nwvar("jailed", nil)
        ply:sam_set_exclusive(nil)
        ply:Spawn()
        timer.Remove("SAM.Unjail." .. ply:SteamID())
        timer.Remove("SAM.Jail.Watch." .. ply:SteamID())
    end
        ply:ExitVehicle()
        ply:SetMoveType(MOVETYPE_WALK)
        ply:sam_set_nwvar("jailed", true)
        ply:sam_set_exclusive("in jail")
        ply:SetPos(Vector(-1570.913940, 868.845825, -82.649582))
        local steamid = ply:SteamID()

        if length == 0 then
            timer.Remove("SAM.Unjail2." .. steamid)
        else
            timer.Create("SAM.Unjail2." .. steamid, length, 1, function()
                if IsValid(ply) then
                    samUnJail(ply)
                end
            end)
        end

        timer.Create("SAM.Jail.Watch2." .. steamid, 0.5, 0, function()
            if not IsValid(ply) then
                return timer.Remove("SAM.Jail.Watch2." .. steamid)
            end

            --if ply:GetPos():DistToSqr(ply.sam_jail_pos) > 4900 then
                --ply:SetPos(ply.sam_jail_pos)
            --end
        end)
    end

function samUnJail(ply)
    if not IsValid(ply) then return end
	if not ply:sam_get_nwvar("jailed") then return end
    ply:sam_set_nwvar("jailed", nil)
    ply:sam_set_exclusive(nil)
    ply:Spawn()
    timer.Remove("SAM.Unjail2." .. ply:SteamID())
    timer.Remove("SAM.Jail.Watch2." .. ply:SteamID())
end

hook.Add("CanPlayerSuicide","SAMJailSuicide",function (ply)
	if ply:sam_get_exclusive(ply) == "You are in jail!" then
		return false
	end
end)

hook.Add("PlayerSpawnProp","SAMJailPropSpawn",function (ply)
	if ply:sam_get_exclusive(ply) == "You are in jail!" then
		return false
	end
end)

hook.Add("PlayerCanPickupWeapon","SAMJailWeaponPickup",function (ply)
	if ply:sam_get_exclusive(ply) == "You are in jail!" then
		return false
	end
end)

hook.Add("PlayerCanPickupItem","SAMJailPickupEnts",function (ply)
	if ply:sam_get_exclusive(ply) == "You are in jail!" then
		return false
	end
end)

hook.Add("playerCanChangeTeam","SAMJailTeamChange",function (ply)
	if ply:sam_get_exclusive(ply) == "You are in jail!" then
		return false
	end
end)


