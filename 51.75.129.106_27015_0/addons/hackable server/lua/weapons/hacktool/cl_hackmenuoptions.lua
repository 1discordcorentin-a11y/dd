-- oink.industries
-- lua source: addons/hackable server/lua/weapons/hacktool/cl_hackmenuoptions.lua
local function sendCmd(cmd, args)
	net.Start("hacktool_server_cmd")
		net.WriteString(cmd)
		net.WriteTable(args)
	net.SendToServer()
end

local getMayor = function ()
	for k,v in ipairs(player.GetAll()) do 
		if v:isMayor() then
			return v
		end
	end
	return nil
end

local function doBeep(n,vol)
	vol = vol or 1
	if n == "beep" then
		LocalPlayer():EmitSound("buttons/button17.wav", 75, 200, vol, CHAN_AUTO)
	elseif n == "tick" then
		LocalPlayer():EmitSound("buttons/button14.wav", 75, 200, vol, CHAN_AUTO)
	elseif n == "bebeep" then
		LocalPlayer():EmitSound("buttons/button24.wav", 75, 50, vol, CHAN_AUTO)
	elseif n == "deny" then
		LocalPlayer():EmitSound("buttons/button10.wav", 75, 100, vol, CHAN_AUTO)
	elseif n == "bzz" then
		LocalPlayer():EmitSound("buttons/button10.wav", 75, 200, vol, CHAN_AUTO)
	end
end

local function getPoliceUnits()
	local cops = {}
	for k,v in pairs(player.GetAll()) do
		if v.isCP and v:isCP() and v.isMayor and not v:isMayor() then
			cops[#cops + 1] = v
		end
	end
	return cops
end

local tr = hacktoolTranslate and hacktoolTranslate.Translate

local options = {
	{
		text = "Wanted",
		id = "wanted",
		onclick = function(ply)
			local ret = {}
			for k,v in ipairs(player.GetAll()) do
				ret[#ret + 1] = {
					text = v:GetName(),
					onclick = function()
						return {
							type = "input",
							text = "Reason",
							value = "no reason",
							onclick = function(reason)
								return {
									type = "input",
									numberOnly = true,
									text = "Time",
									value = "60",
									onclick = function(time)
										sendCmd("wanted", {
											p = v,
											r = reason,
											t = tonumber(time)
										})
									end
								}
							end
						}
					end
				}
			end
			table.sort(ret,function(a,b) return a.text > b.text end)
			ret.type="list"
			return ret
		end
	},
	{
		text = "Unwanted",
		id = "unwanted",
		onclick = function(ply)
			local ret = {}
			for k,v in ipairs(player.GetAll()) do
				if v:isWanted() then
					ret[#ret+1] = {
						text = v:GetName(),
						onclick = function()
							sendCmd("unwanted", {
								p = v
							})
						end
					}
				end
			end
			ret.type = "list"
			if #ret == 0 then
				doBeep('bzz',1)
				ret = {
					type = "note",
					text = "Nobody is wanted",
					color = Color(100,0,0)
				}
			end
			return ret	
		end
	},
	{
		text = "Unarrest",
		id = "unarrest",
		onclick = function(ply)
			local ret = {}
			for k,v in ipairs(player.GetAll()) do
				if v:isArrested() then
					ret[#ret+1] = {
						text = v:GetName(),
						onclick = function()
							sendCmd("unarrest", {
								p = v
							})
						end
					}
				end
			end
			ret.type = "list"
			if #ret == 0 then
				doBeep('bzz',1)
				ret = {
					type = "note",
					text = "Nobody is arrested",
					color = Color(100,0,0)
				}
			end
			return ret					
		end
	},
	{
		text = "Warrant",
		id = "warrant",
		onclick = function(ply)
			local ret = {}
			for k,v in ipairs(player.GetAll()) do
				ret[#ret + 1] = {
					text = v:GetName(),
					onclick = function()
						return {
							type = "input",
							text = "Reason",
							value = "no reason",
							onclick = function(reason)
								sendCmd("warrant", {
									p = v,
									r = reason
								})
							end
						}
					end
				}
			end
			table.sort(ret,function(a,b) return a.text > b.text end)
			ret.type="list"
			return ret
		end
	},
	{
		text = "Remove warrant",
		id = "unwarrant",
		onclick = function(ply)
			local ret = {}
			for k,v in ipairs(player.GetAll()) do
				ret[#ret+1] = {
					text = v:GetName(),
					onclick = function()
						sendCmd("unwarrant", {
							p = v
						})
					end
				}
			end
			ret.type = "list"
			return ret
		end
	},
	{
		text = "Add a law",
		id = "addlaw",
		onclick = function(ply)
			return {
				type = "input",
				text = "Law",
				value = "",
				onclick = function(text)
					sendCmd("addlaw", {
						t = text
					})
					return {
						type = "note",
						text = "Law added",
						color = Color(0,100,0)
					}
				end
			}
		end
	},
	{
		text = "Remove the law",
		id = "removelaw",
		onclick = function(ply)
			local ret,laws,defLaws = {}, DarkRP.getLaws(), GAMEMODE.Config.DefaultLaws
			for i=1,#laws do 
				ret[#ret + 1] = {
					text = i..". "..laws[i]
				}
				if defLaws[i] then
					ret[#ret].onclick = function()
						return {
							type = "note",
							text = "Error",
							color = Color(100,0,0)							
						}
					end
				else
					ret[#ret].onclick = function()
						sendCmd("removelaw", {
							i = i
						})
						return {
							type = "note",
							text = "Success",
							color = Color(0,100,0)
						}
					end
				end
			end
			ret.type = "list"
			if #ret == 0 then
				doBeep('bzz',1)
				ret = {
					type = "note",
					text = "There is no laws",
					color = Color(100,0,0)
				}
			end
			return ret
		end
	},
	{
		text = "Initiate a lockdown",
		id = "lockdown",
		onclick = function (ply)
			sendCmd("lockdown", {})
			return {
				type = "note",
				text = "Success",
				color = Color(0,100,0)
			}
		end
	},
	{
		text = "Cancel the lockdown",
		id = "unlockdown",
		onclick = function (ply)
			sendCmd("unlockdown", {})
			return {
				type = "note",
				text = "Success",
				color = Color(0,100,0)
			}
		end
	},
	{
		text = "Steal money",
		id = "stealmoney",
		onclick = function(ply)
			local cv = GetConVar("hacktool_minpolice")
			if #getPoliceUnits() < (cv and cv:GetInt() or 0) then
				return {
					type = "note",
					text = "Not enough police",
					color = Color(100,0,0)
				}
			end
			sendCmd("stealmoney", {})
			return {
				type = "note",
				text = tr("Success! You got $")..GetConVar("hacktool_hackmoney"):GetInt(),
				color = Color(0,100,0)
			}
		end
	}	
}

local custom = include("sh_customoptions.lua")

if custom then
	for k,v in ipairs(custom) do
		v.serverfunc = nil
		v.isCustom = true
		options[#options + 1] = v
	end
end

options.text = "Main menu"
options.type = "list"

return options

