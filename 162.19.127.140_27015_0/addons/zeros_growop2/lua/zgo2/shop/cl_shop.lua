-- oink.industries
-- lua source: addons/zeros_growop2/lua/zgo2/shop/cl_shop.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Shop = zgo2.Shop or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7604e6f927f18ad65b54aa3239acb3b9d86c4ada4dd4affc589de8f95b139392
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

/*
	Called from the server to tell the client what category and itemid this entity is bound to
*/
net.Receive("zgo2.Shop.Update", function(len,ply)
    zclib.Debug_Net("zgo2.Shop.Update", len)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768

	local ent = net.ReadEntity()
	if not IsValid(ent) then return end
	if not ent:IsValid() then return end

	local price = net.ReadUInt(32)
	if not price then return end

	ent.zgo2_shop_price = price
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 367b8f45bcaf5440f857b4bf8f020a2edea98a6d183ae4a9560e42564c3461d9

