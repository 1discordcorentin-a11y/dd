-- oink.industries
-- lua source: addons/sam_modules/lua/sam/modules/extra.lua
if SAM_LOADED then return end

local sam, command, language = sam, sam.command, sam.language   
local add = not GAMEMODE and hook.Add or function(_, _, fn)
	fn()
end
 
if SERVER then
    util.AddNetworkString( "SAMFriendsCheck" )        
	util.AddNetworkString( "sam_blind" )
	util.AddNetworkString( "sam_unblind" )

    hook.Add( "EntityTakeDamage", "DBanCode", function( target, dmginfo )
        if not IsValid( target ) or not target:IsPlayer() then return end

        local attacker = dmginfo:GetAttacker()
        if not IsValid( attacker ) or not attacker:IsPlayer() then return end

        if attacker:sam_get_nwvar( "dban", false ) == true then
            dmginfo:ScaleDamage( 0 )
        end
    end )
end

local find_empty_pos -- https://github.com/FPtje/DarkRP/blob/b147d6fa32799136665a9fd52d35c2fe87cf7f78/gamemode/modules/base/sv_util.lua#L149
do
	local is_empty = function(vector, ignore)
		local point = util.PointContents(vector)
		local a = point ~= CONTENTS_SOLID
			and point ~= CONTENTS_MOVEABLE
			and point ~= CONTENTS_LADDER
			and point ~= CONTENTS_PLAYERCLIP
			and point ~= CONTENTS_MONSTERCLIP
		if not a then return false end

		local ents_found = ents.FindInSphere(vector, 35)
		for i = 1, #ents_found do
			local v = ents_found[i]
			if (v:IsNPC() or v:IsPlayer() or v:GetClass() == "prop_physics" or v.NotEmptyPos) and v ~= ignore then
				return false
			end
		end

		return true
	end

	local distance, step, area = 600, 30, Vector(16, 16, 64)
	local north_vec, east_vec, up_vec = Vector(0, 0, 0), Vector(0, 0, 0), Vector(0, 0, 0)

	find_empty_pos = function(pos, ignore)
		if is_empty(pos, ignore) and is_empty(pos + area, ignore) then
			return pos
		end

		for j = step, distance, step do
			for i = -1, 1, 2 do
				local k = j * i

				-- North/South
				north_vec.x = k
				if is_empty(pos + north_vec, ignore) and is_empty(pos + north_vec + area, ignore) then
					return pos + north_vec
				end

				-- East/West
				east_vec.y = k
				if is_empty(pos + east_vec, ignore) and is_empty(pos + east_vec + area, ignore) then
					return pos + east_vec
				end

				-- Up/Down
				up_vec.z = k
				if is_empty(pos + up_vec, ignore) and is_empty(pos + up_vec + area, ignore) then
					return pos + up_vec
				end
			end
		end

		return pos
	end
end

    command.set_category("Fun")

    /*---------------------------------------------------------------------------
	    Disable Damage for Players		
    ---------------------------------------------------------------------------*/

        command.new("dban")
        :SetPermission("dban", "superadmin")

        :AddArg("player", {allow_higher_target = false, single_target = true})
        :AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})
        :AddArg("number", {hint = "minutes", optional = true, default = 10, round = true})

        :Help("Disables the ability for the Player to Deal Damage")

        :OnExecute(function(ply, targets, reason, length)
            for i = 1, #targets do
                targets[i]:sam_set_nwvar("dban", true)
                timer.Create("SAM.DBan." .. targets[i]:SteamID(), length*60, 1, function()
                    if IsValid(targets[i]) then
                        targets[i]:sam_set_nwvar("dban", false)
                    end
                end)
            end

            if sam.is_command_silent then return end
            
            ply:sam_send_message("{A} Disabled Damage for {T} for reason: {V}", {
                A = ply, T = targets, V = reason
            })
        end)
    :End()

    command.new("undban")
        :SetPermission("undban", "superadmin")

        :AddArg("player", {allow_higher_target = false, single_target = true})

        :Help("Re-Enables the ability for the Player to Deal Damage")

        :OnExecute(function(ply, targets)
            for i = 1, #targets do
                targets[i]:sam_set_nwvar("dban", false)
                timer.Remove("SAM.DBan." .. ply:SteamID())
            end

            if sam.is_command_silent then return end
            
            ply:sam_send_message("{A} Re-Enabled Damage for {T}", {
                A = ply, T = targets
            })
        end)
    :End()
	
	/*---------------------------------------------------------------------------
	    Blind	
    ---------------------------------------------------------------------------*/
    command.new("blind")
        :SetPermission("blind", "superadmin")

        :AddArg("player")
        
        :Help("Blinds the Players")

        :OnExecute(function(ply, targets)
            for i = 1, #targets do
				local target = targets[i]
				net.Start( "eventsystem_blind" )
					net.Send( target )
            end

            if sam.is_command_silent then return end

            ply:sam_send_message("{A} Blinded {T}", {
                A = ply, T = targets
            })
        end) 
    :End()
	
	/*---------------------------------------------------------------------------
	    Unblind	
    ---------------------------------------------------------------------------*/
    command.new("unblind")
        :SetPermission("unblind", "superadmin")

        :AddArg("player")
        
        :Help("Unblinds the Players")

        :OnExecute(function(ply, targets)
            for i = 1, #targets do
				local target = targets[i]
				net.Start( "eventsystem_unblind" )
					net.Send( target )
            end

            if sam.is_command_silent then return end

            ply:sam_send_message("{A} UnBlinded {T}", {
                A = ply, T = targets
            })
        end) 
    :End()
	
	if CLIENT then
		function blindUser()
			local function blind()
				draw.RoundedBox( 0, 0, 0, ScrW(), ScrH(), Color( 0, 0, 0, 255) )
			end
			hook.Add( "HUDPaint", "sam_blind", blind )
		end

		function unblindUser()
			hook.Remove( "HUDPaint", "sam_blind" )
		end

		net.Receive( "sam_blind", function()
			blindUser()
		end )

		net.Receive( "sam_unblind", function()
			unblindUser()
		end )
	end
	
    /*---------------------------------------------------------------------------
	    Set Run Speed	
    ---------------------------------------------------------------------------*/
    command.new("setrunspeed")
        :SetPermission("setrunspeed", "superadmin")

        :AddArg("player")
        :AddArg("number", {hint = "amount", optional = true, min = 100, max = 600, default = 280})
        :AddArg("length", {optional = true, default = 0, min = 0})
        
        :Help("Sets the Players Run Speed")

        :OnExecute(function(ply, targets, amount, length)
            local current_time = SysTime()
            
            for i = 1, #targets do
                targets[i]:SetRunSpeed(amount)
                timer.Create("SAM.RunSpeed." .. targets[i]:SteamID(), length ~= 0 and (current_time + length * 60) or 0, 1, function()
                    if IsValid(targets[i]) then
                        for i = 1, #targets do
                            targets[i]:SetRunSpeed(240)
                        end
                    end
                end) 
            end

            if sam.is_command_silent then return end

            ply:sam_send_message("{A} set the Run Speed for {T} to {V}", {
                A = ply, T = targets, V = amount
            })
        end) 
    :End()

    /*---------------------------------------------------------------------------
	    Set Walk Speed	
    ---------------------------------------------------------------------------*/
    command.new("setwalkspeed")
        :SetPermission("setwalkspeed", "superadmin")

        :AddArg("player")
        :AddArg("number", {hint = "amount", optional = true, min = 100, max = 600, default = 160})
        :AddArg("length", {optional = true, default = 0, min = 0})

        :Help("Sets the Players Walk Speed")

        :OnExecute(function(ply, targets, amount, length) 
            local current_time = SysTime()
            
            for i = 1, #targets do
                targets[i]:SetWalkSpeed(amount)
                timer.Create("SAM.WalkSpeed." .. targets[i]:SteamID(), length ~= 0 and (current_time + length * 60) or 0, 1, function()
                    if IsValid(targets[i]) then
                        for i = 1, #targets do
                            targets[i]:SetWalkSpeed(160)
                        end
                    end
                end)
            end

            if sam.is_command_silent then return end
            ply:sam_send_message("{A} set the Walk Speed for {T} to {V}", {
                A = ply, T = targets, V = amount
            })
        end)
    :End()

    /*---------------------------------------------------------------------------
	    Set Jump Power
    ---------------------------------------------------------------------------*/
    command.new("setjumppower")
        :SetPermission("setjumppower", "superadmin")

        :AddArg("player")
        :AddArg("number", {hint = "amount", optional = true, min = 100, max = 600, default = 200})
        :AddArg("length", {optional = true, default = 0, min = 0})

        :Help("Sets the Players Jump Power")

        :OnExecute(function(ply, targets, amount, length)
            local current_time = SysTime()
            for i = 1, #targets do
                targets[i]:SetJumpPower(amount)
                timer.Create("SAM.JumpPower." .. targets[i]:SteamID(), length ~= 0 and (current_time + length * 60) or 0, 1, function()
                    if IsValid(targets[i]) then
                        for i = 1, #targets do
                            targets[i]:SetJumpPower(200)
                        end
                    end
                end)
            end

            if sam.is_command_silent then return end
            ply:sam_send_message("{A} set the Jump Power for {T} to {V}", {
                A = ply, T = targets, V = amount
            })
        end)
    :End()

    /*---------------------------------------------------------------------------
	    Bhops	
    ---------------------------------------------------------------------------*/
    if CLIENT then
        hook.Add("CreateMove", "BHop", function(ucmd)
            if LocalPlayer():GetNWInt("bhop") == 1 and IsValid(LocalPlayer()) and bit.band(ucmd:GetButtons(), IN_JUMP) > 0 then
                ucmd:SetButtons( ucmd:GetButtons() - IN_JUMP )
                if LocalPlayer():OnGround() then
                    ucmd:SetButtons( ucmd:GetButtons() + IN_JUMP )
                end
            end
        end)
    end

    command.new("givebhop")
        :SetPermission("givebhop", "superadmin")

        :AddArg("player")
        :AddArg("number", {hint = "amount", optional = true, min = 0, max = 1, default = 0, round = true})

        :Help("Gives the Players Bhops")

        :OnExecute(function(ply, targets, amount)
            for i = 1, #targets do
                targets[i]:SetNWInt("bhop",amount)
            end

            if sam.is_command_silent then return end
            
            if amount == 1 then
                ply:sam_send_message("{A} gave {T} Bhops", {
                    A = ply, T = targets, V = amount
                })
            else
                ply:sam_send_message("{A} disabled {T}'s Bhops", {
                    A = ply, T = targets, V = amount
                })
            end
        end)
    :End()
    
    command.set_category("Utility")
    /*---------------------------------------------------------------------------
	    PlaySound		
    ---------------------------------------------------------------------------*/

    command.new("playsound")
        :SetPermission("playsound", "admin")

        :AddArg("text", {hint = "sound"})

        :Help("Plays a sound on all Clients")

        :OnExecute(function(ply, text)
            if not file.Exists("sound/"..text, "GAME") then
                if IsValid(ply) then
                    sam.player.send_message(ply, "The sound "..text.." doesn't exist on the Server!")
                end
                return
            end
            BroadcastLua('surface.PlaySound("'..text..'")')
            
            if sam.is_command_silent then return end
            if IsValid(ply) then
                ply:sam_send_message("{A} played '{V}' on all Players", {
                    A = ply, V = text
                })
            end
        end)
    :End()

    /*---------------------------------------------------------------------------
	    Steam Profile
    ---------------------------------------------------------------------------*/
    command.new("steamprofile")
        :SetPermission("steamprofile", "admin")

        :AddArg("player", {optional = true})

        :Help("Opens the Players Steam Profile")

        :OnExecute(function(ply, targets)
            for i = 1, #targets do
                ply:SendLua("gui.OpenURL('http://steamcommunity.com/profiles/"..targets[i]:SteamID64() .."')")
            end
        end)
    :End()

    /*---------------------------------------------------------------------------
	    Get IP		
    ---------------------------------------------------------------------------*/	
	command.new("getip")
		:SetPermission("getip", "superadmin")

		:AddArg("player", {optional = true, single_target = true})

		:OnExecute(function(ply, targets)
            for i = 1, #targets do

                ply:SendLua([[SetClipboardText( "]] .. tostring(string.sub( tostring( targets[i]:IPAddress() ), 1, string.len( tostring(targets[i]:IPAddress() ) ) - 6 )) ..  [[" )
                    chat.AddText( Color(151, 211, 255), "IP: '", Color(0, 255, 0), "]] .. tostring(string.sub( tostring( targets[i]:IPAddress() ), 1, string.len( tostring(targets[i]:IPAddress() ) ) - 6 )) ..  [[" , Color(151, 211, 255), "' successfully copied!")
                ]])
            end
	    end)
	:End()

    /*---------------------------------------------------------------------------
	    Friends Check		
    ---------------------------------------------------------------------------*/
	command.new("friends")
		:SetPermission("friends", "superadmin")

		:AddArg("player", {optional = true, single_target = true})

		:OnExecute(function(ply, targets)
		for i = 1, #targets do
            net.Start( "SAMFriendsCheck" )
                net.WriteEntity( ply )
                net.Send( targets[i] )

		end
	end)
	:End()

	if ( CLIENT ) then
		
		local friendstab = {}

        net.Receive( "SAMFriendsCheck", function( len, ply )
            local caller = net.ReadEntity()
        	for k, v in pairs( player.GetAll() ) do
				if v:GetFriendStatus() == "friend" then
					table.insert( friendstab, v:Nick() )
				end
			end
			
			net.Start( "friends_check" )
				net.WriteEntity( caller )
				net.WriteTable( friendstab )
			net.SendToServer()
			
			table.Empty( friendstab )
        end)

	
	end
	
	if ( SERVER ) then

		util.AddNetworkString( "friends_check" )
		
		net.Receive( "friends_check", function( len, ply )
		
			local calling, tabl = net.ReadEntity(), net.ReadTable() 
			local tab = table.concat( tabl, ", " )
			
			if ( string.len( tab ) == 0 and table.Count( tabl ) == 0 ) then	
                calling:ChatPrint(ply:Nick().."("..ply:SteamID()..") is not Friends with anyone on the Server")		
			else
                calling:ChatPrint(ply:Nick().."("..ply:SteamID()..") is Friends with "..tab)					

			end
			
		end )
		
	end

    /*---------------------------------------------------------------------------
	    Get Ent Owner		
    ---------------------------------------------------------------------------*/
    command.new("entid")
		:SetPermission("entid", "admin")

		:Help("Gets the Owner of the Entity that you're looking at")

		:OnExecute(function(ply)
			local ent = ply:GetEyeTrace().Entity
			if not IsValid(ent) then
				return ply:sam_send_message("Not looking at a Valid Entity")
			end
			local ent_owner = tostring(FPP.entGetOwner(ent))-- Add GProtect Support

			ply:sam_send_message("Owned by "..ent_owner, {
                A = ent_class
            })
		end)
	:End()

    /*---------------------------------------------------------------------------
	    Check if Banned	
    ---------------------------------------------------------------------------*/
    --[[ LBDH — checkban reecrit.

         Ce que faisait l'ancienne version (et pourquoi elle ne rendait rien) :

           - `os.date(fmt, banned["unban_date"])` : SQL renvoie unban_date en
             CHAINE. Sur un ban PERMANENT elle vaut "0", et os.date affichait
             alors le 1er janvier 1970 — reponse incomprehensible, d'ou
             l'impression que la commande ne marche pas. SAM lui-meme passe
             toujours par tonumber() (cf. sam.format_ban_message).
           - `banned["reason"]` concatene sans garde : une ligne de ban sans
             raison (colonne NULL) faisait planter la commande AVANT l'envoi du
             message, donc silence complet cote joueur.
           - `%I:%M:%S` = heure sur 12 h SANS AM/PM : « 09:30 » pouvait aussi
             bien etre le matin que le soir.
           - Le callback SQL est asynchrone : l'admin pouvait s'etre deconnecte
             entre-temps, et `ply:sam_send_message` levait une erreur.

         `banned` porte aussi admin_name / admin (cf. la requete de
         sam.player.is_banned), on s'en sert pour dire QUI a banni.          ]]
    command.new("checkban")
		:SetPermission("checkban", "admin")
        :AddArg("steamid")
		:Help("Checks if the SteamID is banned")

		:OnExecute(function(ply, promise)

            promise:done(function(data)
                local steamid = data[1]

                sam.player.is_banned(steamid, function(banned)
                    -- Console serveur : sam.isconsole reste vrai, IsValid non.
                    if not sam.isconsole(ply) and not IsValid(ply) then return end

                    if not banned then
                        ply:sam_send_message("{S} n'est pas banni.", { S = steamid })
                        return
                    end

                    local reason = banned.reason
                    if not sam.isstring(reason) or reason == "" then
                        reason = sam.language.get("default_reason")
                    end

                    -- 0 = permanent (convention SAM).
                    local unban = tonumber(banned.unban_date) or 0
                    local until_text = unban == 0 and "définitif"
                        or ("jusqu'au " .. os.date("%d/%m/%Y à %H:%M", unban))

                    local by = banned.admin_name
                    if not sam.isstring(by) or by == "" then
                        by = sam.isstring(banned.admin) and banned.admin or "Console"
                    end

                    ply:sam_send_message("{S} est banni (" .. until_text ..
                        ") par " .. by .. " — motif : " .. reason, { S = steamid })
                end)
            end)
		end)
	:End()

    command.set_category("Teleport")
    /*---------------------------------------------------------------------------
	    Bring & Freeze	
    ---------------------------------------------------------------------------*/
    command.new("fbring")
        :DisallowConsole()
        :SetPermission("fbring", "admin")

        :AddArg("player", {cant_target_self = true})

        :Help("Teleports the Player to you and Freezes them")

        :OnExecute(function(ply, targets)
            if not ply:Alive() then
                return ply:sam_send_message("dead")
            end

            if ply:InVehicle() then
                return ply:sam_send_message("leave_car")
            end

            if ply:sam_get_exclusive(ply) then
                return ply:sam_send_message(ply:sam_get_exclusive(ply))
            end

            local teleported = {admin = ply}
            local all = targets.input == "*"

            for i = 1, #targets do
                local target = targets[i]

                if target:sam_get_exclusive(ply) then
                    if not all then
                        ply:sam_send_message(target:sam_get_exclusive(ply))
                    end
                    continue
                end

                if not target:Alive() then
                    target:Spawn()
                end

                target.sam_tele_pos, target.sam_tele_ang = target:GetPos(), target:EyeAngles()

                target:ExitVehicle()
                target:SetVelocity(Vector(0, 0, 0))
                target:SetPos(find_empty_pos(ply:GetPos(), target))
                target:SetEyeAngles((ply:EyePos() - target:EyePos()):Angle())

                table.insert(teleported, target)

                timer.Simple(1, function()
                    if SERVER then
                        target:Lock()
                    end
                    target:SetMoveType(MOVETYPE_NONE)
                    target:SetCollisionGroup(COLLISION_GROUP_WORLD)
                    target:sam_set_nwvar("frozen", true)
                    target:sam_set_exclusive("frozen")
                end)
            end

            if #teleported > 0 then
                ply:sam_send_message("bring", {
                    A = ply, T = teleported
                })
            end
        end)
    :End()
    
    command.set_category("Chat")
    /*---------------------------------------------------------------------------
        Mute & Gag
    ---------------------------------------------------------------------------*/
    do
        command.new("mutegag")
            :SetPermission("mutegag", "admin")
    
            :AddArg("player")
            :AddArg("length", {optional = true, default = 0, min = 0})
            :AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})
    
            :GetRestArgs()
    
            :Help("Mutes and Gags Player")
    
            :OnExecute(function(ply, targets, length, reason)
                local current_time = SysTime()
    
                for i = 1, #targets do
                    local target = targets[i]
				    target:sam_set_pdata("unmute_time", length ~= 0 and (current_time + length * 60) or 0)

                    target.sam_gagged = true
                    if length ~= 0 then
                        timer.Create("SAM.UnGag" .. target:SteamID64(), length * 60, 1, function()
                            RunConsoleCommand("sam", "ungag", "#" .. target:EntIndex())
                        end)
                    end
                end
                ply:sam_send_message("{A} Muted and Gagged {T} for {V} Reason: {V_2}", {
                    A = ply, T = targets, V = sam.format_length(length), V_2 = reason
                })
            end)
        :End()
    
    end
	
add("PostGamemodeLoaded", "SAM.DarkRP2", function()
	if not DarkRP then return end
	command.set_category("DarkRP")
    /*---------------------------------------------------------------------------
	    Job Ban		
    ---------------------------------------------------------------------------*/
    command.new("jobban")
        :SetPermission("jobban", "admin")

        :AddArg("player", {single_target = true})
        :AddArg("text", {hint = "job"})
        :AddArg("number", {hint = "minutes", optional = true, default = 60, round = true})
        :AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})

        :Help("Bans the Player from a Certain Job for set amount of time")

        :OnExecute(function(ply, targets, job, length, reason)
            for i = 1, #targets do
                local jobName = string.lower(job)
                local jobID
                for _, job in pairs(RPExtraTeams) do
                    if (string.lower(job["name"]) == jobName) then
                        jobID = job["team"] or nil
                    end
                end
                if (jobID) then
                    targets[i]:teamBan(jobID, length*60)
                end
            end

            if sam.is_command_silent then return end
            ply:sam_send_message("{A} banned {T} from the "..tostring(job).." Job for "..length.." Minutes for Reason: "..reason, {
                A = ply, T = targets
            })
        end) 
    :End()

    /*---------------------------------------------------------------------------
	    Job UnBan		
    ---------------------------------------------------------------------------*/
    command.new("jobunban")
        :SetPermission("jobunban", "admin")

        :AddArg("player", {single_target = true})
        :AddArg("text", {hint = "job"})

        :Help("Bans the Player from a Certain Job for set amount of time")

        :OnExecute(function(ply, targets, job)
            for i = 1, #targets do
                local jobName = string.lower(job)
                local jobID
                for _, job in pairs(RPExtraTeams) do
                    if (string.lower(job["name"]) == jobName) then
                        jobID = job["team"] or nil
                    end
                end
                if (jobID) then
                    targets[i]:teamUnBan(jobID)
                end
            end

            if sam.is_command_silent then return end
            ply:sam_send_message("{A} unbanned {T} from the "..tostring(job).." Job", {
                A = ply, T = targets
            })
        end) 
    :End()

    /*---------------------------------------------------------------------------
	    cpban	
    ---------------------------------------------------------------------------*/
    command.new("cpban")
        :SetPermission("cpban", "admin")

        :Help("Bans the Player from a All CP Jobs for set amount of time")

        :AddArg("player", {single_target = true})
        :AddArg("number", {hint = "minutes", optional = true, default = 60, round = true})
        :AddArg("text", {hint = "reason", optional = true, default = sam.language.get("default_reason")})

        :OnExecute(function(ply, targets, length, reason)
            for i = 1, #targets do
                for _, job in pairs(GAMEMODE.CivilProtection) do
                    targets[i]:teamBan(_, length*60)
                end
            end

            if sam.is_command_silent then return end
            ply:sam_send_message("{A} banned {T} from the Police Jobs for "..length.." Minutes for Reason: "..reason, {
                A = ply, T = targets
            })
        end) 
    :End()

    /*---------------------------------------------------------------------------
	    Set Door Owner
    ---------------------------------------------------------------------------*/
    command.new("doorowner")
		:SetPermission("doorowner", "superadmin")
        :AddArg("player")

		:Help("Sets the Owner of the Door you're looking at")

		:OnExecute(function(ply, targets)
			local ent = ply:GetEyeTrace().Entity
			if not IsValid(ent) or not ent.keysUnOwn then
				return ply:sam_send_message("Door is Invalid")
			end
			local door_owner = ent:getDoorOwner()
			if not IsValid(door_owner) then
                for i = 1, #targets do
                    ent:keysOwn(targets[i])
                end
            else
                ent:keysUnOwn(door_owner)
                for i = 1, #targets do
                    ent:keysOwn(targets[i])
                end
			end
		

			ply:sam_send_message("{T} Owns this Door Now", {
				A = ply, T = targets
			})
		end)
	:End()
end)
