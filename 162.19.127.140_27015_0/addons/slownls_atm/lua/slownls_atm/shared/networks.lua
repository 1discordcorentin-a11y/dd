-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/shared/networks.lua
--[[  
    Addon: ATM
    By: SlownLS
]]


if SERVER then
	util.AddNetworkString("SlownLS:ATM:Net")
end

SlownLS.ATM.Net = SlownLS.ATM.Net or {}
SlownLS.ATM.Net.list = SlownLS.ATM.Net.list or {}

local tblDelays = {}

--[[
	desc: Receives when a net is started
	return: nil
]]--

function SlownLS.ATM.Net:Receive(strAction, fnCallback, intDelay)
	self.list[strAction] = fnCallback

	if( intDelay != nil ) then
		tblDelays[strAction] = intDelay
	end
end

--[[
	desc: Starts a net
	return: nil
]]--

function SlownLS.ATM.Net:Start(strAction, tblToSend, pTo)
	net.Start("SlownLS:ATM:Net")
    net.WriteString(strAction)
    net.WriteTable(tblToSend or {})

	if SERVER then
		if pTo then
			net.Send(pTo)
		else
			net.Broadcast()
		end
	else
		net.SendToServer()
	end
end

net.Receive("SlownLS:ATM:Net", function(_, pSender)
	local strName = net.ReadString() or ""
	local tblToSend = net.ReadTable() or {}

	if ( not SlownLS.ATM.Net.list[strName] ) then return end

	if ( SERVER ) then
		if ( tblDelays[strName] ) then
			pSender.SlownLS_ATM_Delays = pSender.SlownLS_ATM_Delays or {}
			pSender.SlownLS_ATM_Delays[strName] = pSender.SlownLS_ATM_Delays[strName] or 0

			if ( pSender.SlownLS_ATM_Delays[strName] > CurTime() ) then
				return
			end

			pSender.SlownLS_ATM_Delays[strName] = CurTime() + tblDelays[strName]
		end
	end

	if SERVER then
		SlownLS.ATM.Net.list[strName](pSender, tblToSend)
	else
		SlownLS.ATM.Net.list[strName](tblToSend)
	end
end)
