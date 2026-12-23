-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/marketplace/cl_marketplace.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Marketplace = zgo2.Marketplace or {}

/*

	The Marketplace manages which players has what weed in which Marketplace in the world
	Players can sell large amounts of weed from here

*/

/*
	Updates buy_rate of the marketplaces
*/
zgo2.Marketplace.LastUpdateRate = CurTime()
net.Receive("zgo2.Marketplace.UpdateRate", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.UpdateRate", len)
	local MarketID = net.ReadUInt(10)
	local BuyRate = net.ReadUInt(10)

	zgo2.Marketplace.List[MarketID].buy_rate = BuyRate
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a8f37760d2bdad129bec4d9806402bda615a4c59389983ebaecffb7abcfbc94e

	zgo2.Marketplace.LastUpdateRate = net.ReadUInt(32)
end)

/*
	Updates what cargo the player has in the specified marketplace
*/
net.Receive("zgo2.Marketplace.UpdateCargo", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.UpdateCargo", len)

	local id = net.ReadUInt(10)

	local dataLength = net.ReadUInt(16)
    local dataDecompressed = util.Decompress(net.ReadData(dataLength))
    local list = util.JSONToTable(dataDecompressed)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	zgo2.Marketplace.List[id].Cargo = list or {}

	hook.Run("zgo2.Marketplace.OnCargoUpdate",id)
end)

/*
	Adds a newly created transfer to the transfer list
*/
zgo2.Marketplace.Transfers = {
	/*
		[TransferID] = {StartID = NUMBER,DestinationID = NUMBER, WeedList = TABLE}
	*/
}
net.Receive("zgo2.Marketplace.SendCargo", function(len,ply)
    zclib.Debug_Net("zgo2.Marketplace.SendCargo", len)

	local Ply64 = net.ReadString()
	local TransferID = net.ReadString()
	local StartID = net.ReadUInt(10)
	local DestinationID = net.ReadUInt(10)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

	local TravelDuration = net.ReadUInt(32)
	local MuleID = net.ReadUInt(32)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d79e4ed59b1d2a9cf5f5a6250df2711ba800cba9b0ee7e04d9a1c479680ba782

	zgo2.Marketplace.Transfers[TransferID] = {
		PlayerName = PlyName,
		Player64 = Ply64,
		MuleID = MuleID,
		StartID = StartID,
		DestinationID = DestinationID,
		TravelDuration = TravelDuration,
		TravelStart = CurTime(),
		// This will be used to auto remove the transfer item later
		ArivalTime = CurTime() + TravelDuration
	}

	zclib.Avatar.GetMaterial(Ply64, function(mat)
		zgo2.Marketplace.Transfers[ TransferID ].PlayerAvatar = mat
	end)

	steamworks.RequestPlayerInfo(Ply64, function(steamName)
		zgo2.Marketplace.Transfers[ TransferID ].PlayerName = steamName
	end)

	hook.Run("zgo2.Marketplace.OnTransferCreated",TransferID)
end)

