-- oink.industries
-- lua source: addons/zeros_trashman/lua/ztrashman/sh/ztm_debug.lua
ztm = ztm or {}
ztm.f = ztm.f or {}


// Used for Debug
function ztm.f.Debug(mgs)
	if (ztm.config.Debug) then
		if istable(mgs) then
			print("[    DEBUG    ] Table Start >")
			PrintTable(mgs)
			print("[    DEBUG    ] Table End <")
		else
			print("[    DEBUG    ] " .. mgs)
		end
	end
end

function ztm.f.Debug_Sphere(pos,size,lifetime,color,ignorez)
	// 416932157
	if ztm.config.Debug then
		debugoverlay.Sphere( pos, size, lifetime, color, ignorez )
	end
end


if CLIENT then

	local wMod = ScrW() / 1920
	local hMod = ScrH() / 1080
	ztm_Debug_Hints = {}

	net.Receive("ztm_debug_drawsphere", function(len)

		local _pos = net.ReadVector()

		if _pos then
			table.insert(ztm_Debug_Hints,{pos = _pos,time = 30})
		end
	end)

	net.Receive("ztm_debug_hideall", function(len)

		ztm_Debug_Hints = {}
	end)

	function ztm.f.Debug_DrawHints()
		for k, v in pairs(ztm_Debug_Hints) do
			if v and (v.time + CurTime()) < CurTime() then
				local pos = v.pos:ToScreen()
				local size = 10
				surface.SetDrawColor(ztm.default_colors["red02"])
				surface.DrawRect(pos.x - (size * wMod) / 2, pos.y - (size * hMod) / 2, size * wMod, size * hMod)
			end
		end
	end

	hook.Add("HUDPaint", "a_ztm_HUDPaint_Debug", ztm.f.Debug_DrawHints)
end

if SERVER then

	util.AddNetworkString("ztm_debug_drawsphere")
	function ztm.f.Debug_DrawSphere(ply,pos)

		net.Start("ztm_debug_drawsphere")
		net.WriteVector(pos)
		net.Send(ply)
	end

	util.AddNetworkString("ztm_debug_hideall")
	function ztm.f.Debug_HideAll(ply)

		net.Start("ztm_debug_hideall")
		net.Send(ply)
	end

	concommand.Add("ztm_debug_EntList", function(ply, cmd, args)
		if ztm.f.IsAdmin(ply) then
			PrintTable(ztm.EntList)
		end
	end)



	// Save function
	concommand.Add( "ztm_save_buyermachine", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Buyermachine entities have been saved for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Buyermachine_Save()
	    end
	end )

	concommand.Add( "ztm_remove_buyermachine", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Buyermachine entities have been removed for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Buyermachine_Remove()
	    end
	end )



	// Save function
	concommand.Add( "ztm_save_leafpile", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Leafpile entities have been saved for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Leafpile_Save()
	    end
	end )

	concommand.Add( "ztm_remove_leafpile", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Leafpile entities have been removed for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Leafpile_Remove()
	    end
	end )

	concommand.Add("ztm_debug_leafpile_refresh", function(ply, cmd, args)
	    if ztm.f.IsAdmin(ply) then
	        for k, v in pairs(ztm.EntList) do
	            if IsValid(v) and v:GetClass() == "ztm_leafpile" then
	                ztm.f.Leafpile_Refresh(v)
	            end
	        end
	    end
	end)



	// Save function
	concommand.Add( "ztm_save_trashburner", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Trashburner entities have been saved for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Trashburner_Save()
	    end
	end )

	concommand.Add( "ztm_remove_trashburner", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Trashburner entities have been removed for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Trashburner_Remove()
	    end
	end )



	concommand.Add( "ztm_lvlsys_reset", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then

	        ply.ztm_data = {
	            xp = 0,
	            lvl = 1
	        }
	        ztm.data.Save(ply)
	        ztm.data.UpdateSWEP(ply)
	    end
	end )

	concommand.Add( "ztm_lvlsys_max", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then

	        ply.ztm_data = {
	            xp = 0,
	            lvl = table.Count(ztm.config.TrashSWEP.level)
	        }
	        ztm.data.Save(ply)
	        ztm.data.UpdateSWEP(ply)
	    end
	end )

	concommand.Add( "ztm_data_purge", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then

	        for k, v in pairs(ztm_PlayerList) do

	            if IsValid(v) then
	                v.ztm_data = {
	                    xp = 0,
	                    lvl = 1
	                }
	            end
	        end

	        local files, dirs = file.Find("ztm/data/*", "DATA")
	        for k, v in pairs(files) do
	            if file.Exists("ztm/data/" .. v, "DATA") then
	                file.Delete("ztm/data/" .. v)
	            end
	        end
	    end
	end )



	// Save function
	concommand.Add( "ztm_save_manhole", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Manhole entities have been saved for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Manhole_Save()
	    end
	end )

	concommand.Add( "ztm_remove_manhole", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Manhole entities have been removed for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Manhole_Remove()
	    end
	end )



	// Dirty Players
	concommand.Add( "ztm_debug_addbots_to_playerlist", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then

	        for k, v in pairs(player.GetBots() ) do

	            if IsValid(v) and v:Alive() then
	                ztm.f.Add_Player(v)
	            end
	        end
	    end
	end )



	// Save function
	concommand.Add( "ztm_save_recycler", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Recycler entities have been saved for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Recycler_Save()
	    end
	end )

	concommand.Add( "ztm_remove_recycler", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Recycler entities have been removed for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Recycler_Remove()
	    end
	end )



	concommand.Add( "ztm_save_all", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.PublicEnt_SaveAll(ply)
	    end
	end )

	concommand.Add( "ztm_remove_all", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.PublicEnt_RemoveAll(ply)
	    end
	end )



	// Save function
	concommand.Add( "ztm_save_trash", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Trash spawns have been saved for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Trash_Save()
	    end
	end )

	concommand.Add( "ztm_remove_trash", function( ply, cmd, args )

	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Notify(ply, "Trash spawns have been removed for the map " .. game.GetMap() .. "!", 0)
	        ztm.f.Trash_Remove()
	        ztm.f.Trash_HideAll(ply)
	    end
	end )



	concommand.Add("ztm_debug_CatchTrashcans", function(ply, cmd, args)
	    if ztm.f.IsAdmin(ply) then
	        ztm.f.Trashcan_CatchEntities()
	    end
	end)

	concommand.Add("ztm_debug_GetModel", function(ply, cmd, args)
	    if ztm.f.IsAdmin(ply) then
	        local tr = ply:GetEyeTrace()

	        if tr.Hit and IsValid(tr.Entity) then
	            local model = tr.Entity:GetModel()
	            if model then
	                print("[ DEBUG ] Model: " .. model)
	            end
	        end

	    end
	end)

	concommand.Add("ztm_debug_SpawnTrashBlock", function(ply, cmd, args)
		if ztm.f.IsAdmin(ply) then
			local tr = ply:GetEyeTrace()

			if tr.Hit and tr.HitPos then
				local ent = ents.Create("ztm_recycled_block")
				ent:SetPos(tr.HitPos)
				ent:SetRecycleType(math.random(#ztm.config.Recycler.recycle_types))
				ent:Spawn()
				ent:Activate()
			end

		end
	end)
end

