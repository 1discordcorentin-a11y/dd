-- oink.industries
-- lua source: addons/ld_intranet/lua/ld_intranet/shared/sh_stock.lua
-- LD Intranet · stocks / logistique (shared)
LD_Intranet = LD_Intranet or {}

LD_Intranet.NET_STOCK = "ld_intranet_stock"

function LD_Intranet.CanManageStock(ply)
	if not LD_Intranet.IsModuleEnabled("stock") then return false end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.StockManageStems, cfg.StockManageAdmins)
end

function LD_Intranet.CanRequestStock(ply)
	if not LD_Intranet.IsModuleEnabled("stock") then return false end
	if LD_Intranet.CanManageStock(ply) then return true end
	local cfg = LD_Intranet.Config or {}
	return LD_Intranet.AllowStems(ply, cfg.StockRequestStems, false)
end

