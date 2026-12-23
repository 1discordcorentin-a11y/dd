-- oink.industries
-- lua source: addons/zeros_oilrush/lua/zrush/sv/zrush_f4owner.lua
if !SERVER then return end

local entTable = {
  ["zrush_barrel"] = true,
  ["zrush_drillpipe_holder"] = true,
  ["zrush_machinecrate"] = true,
}

hook.Add("playerBoughtCustomEntity", "zrush_SetOwnerOnEntBuy", function(ply, enttbl, ent, price)
    if entTable[ent:GetClass()] then
        zrush.f.SetOwnerID(ent, ply)
    end
end)

