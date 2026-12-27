-- oink.industries
-- lua source: lua/flex_lib/shared/networking.lua
if SERVER then util.AddNetworkString("FlexLib") end

FlexLib.NetsList = FlexLib.NetsList or {}

function FlexLib:NetReceive(strName, fnCallback, intDelay)
	self.NetsList[strName] = {
		callback = fnCallback,
		delay = intDelay or 0.2
	}
end

function FlexLib:NetStart(strName, tblToSend, pTo)
	local tbl, intLength = self:Compress(tblToSend)

	net.Start("FlexLib")
		net.WriteString(strName)
		net.WriteUInt(intLength, 32)
		net.WriteData(tbl, intLength)
	if ( SERVER ) then
		if pTo then
			net.Send(pTo)
		elseif tblToSend:IsPlayer() then
			net.Send(tblToSend)
		else
			net.Broadcast()
		end
	else
		net.SendToServer()
	end
end

net.Receive("FlexLib", function(_, pSender)
	local strName = net.ReadString()

	if not FlexLib.NetsList[strName] then return end
	
	if ( SERVER ) then
        pSender.tblFlexLibNets = pSender.tblFlexLibNets or {}
        if pSender.tblFlexLibNets[strName] and pSender.tblFlexLibNets[strName] > CurTime() then return end
        pSender.tblFlexLibNets[strName] = CurTime() + (FlexLib.NetsList[strName].delay or 0.2)
    end

	local intLength = net.ReadUInt(32)
	local tCompressed = net.ReadData(intLength)
	local tblToSend = FlexLib:Decompress(tCompressed)


	if ( SERVER ) then
		FlexLib.NetsList[strName].callback(pSender, tblToSend)
	else
		FlexLib.NetsList[strName].callback(tblToSend)
	end
end)
