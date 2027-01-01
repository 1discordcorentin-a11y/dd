-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/shop/cl_shop.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Shop = zgo2.Shop or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9478aecd34313751b9c3c759678f9c2812a750c073795cd99ab38b68b399f0a6
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

/*
	Called from the server to tell the client what category and itemid this entity is bound to
*/
net.Receive("zgo2.Shop.Update", function(len,ply)
    zclib.Debug_Net("zgo2.Shop.Update", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

	local ent = net.ReadEntity()
	if not IsValid(ent) then return end
	if not ent:IsValid() then return end

	local price = net.ReadUInt(32)
	if not price then return end

	ent.zgo2_shop_price = price
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

