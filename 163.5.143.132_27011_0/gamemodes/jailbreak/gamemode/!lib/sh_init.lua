-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!lib/sh_init.lua

JailBreak.Receiver = JailBreak.Receiver or {}
JailBreak.Limitations = JailBreak.Limitations or {}

--[[
	Start
]]

function JailBreak:Start(name, uniqueid)
	if !uniqueid then 
		uniqueid = name 
		name = "JailBreak:Main"
	end

	net.Start(name)
	net.WriteUInt(uniqueid,17)
end

--[[
	Receive
]]

function JailBreak:Receive(name, unique_id, callback)
	if !callback then 
		callback = unique_id
		unique_id = name 
		name = "JailBreak:Main"
	end
	self.Receiver[name:lower()] = self.Receiver[name:lower()] or {}
	self.Receiver[name:lower()][unique_id] = callback
    self.Limitations[name:lower()] = self.Limitations[name:lower()] or {}
    self = self or JailBreak
	
	net.Receive(name, function(len, ply)
	
		local id = net.ReadUInt(17)
		if not id then return end

		local nospam = self.Limitations[name:lower()][id]
		if nospam and nospam.ct > CurTime() and SERVER then return end
		
		if self.Receiver[name:lower()] then
			
			local func = self.Receiver[name:lower()][id]
			if isfunction(func) then
				func(self, len, ply)
			end
		end

		if SERVER and self.Limitations[name:lower()] and self.Limitations[name:lower()][id] then
			self.Limitations[name:lower()][id].ct = CurTime() + nospam.time
		end
	end)
end

--[[
	Limitations
]]

function JailBreak:AddLimitation(name, id, time)
    self.Limitations[name:lower()] = self.Limitations[name:lower()] or {}
    self.Limitations[name:lower()][id] = {time = time, ct = CurTime()}
end



function JailBreak:JSON(val)
    if isstring(val) then 
        return util.JSONToTable(val)
    else 
        return util.TableToJSON(val)
    end
end

function JailBreak.AddHook(event,func,iden)
	iden= iden or event
	iden= "JailBreak:"..iden
	hook.Add(event,iden,function(...)
		return func(JailBreak,...)
	end)	
end

function JailBreak.CreateFunctionAndCallMeta(func,meta)
	return function()
		func(meta)
	end
end

function JailBreak:CallHook(hook_name,...)
	return hook.Call("JailBreak:"..hook_name,GM,...)
end
