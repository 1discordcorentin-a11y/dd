-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_mrp_marnal_caesar_liveries.lua
local french = {
    [0] = "CE trois tons", "Brun uni", "CAMTAC Europe", "CAMTAC désert", "CAMTAC neige", "Sable uni"
}
local kamaz = {
    [0] = "Peinture d’origine", "Camouflage KamAZ", "Sable numérique"
}
local truck = {
    -- La peau 0 est le camouflage KamAZ russe : elle n'est pas proposée sur ces camions français.
    [1] = "CE trois tons"
}
local choices = {
    marnal_mrp_sw_caesar = french, marnal_mrp_sw_caesar_ru = kamaz, marnal_mrp_sw_caesar_kp = kamaz,
    marnal_caesar_cab = truck, marnal_caesar_cargo = truck,
    marnal_caesar_fuel = truck, marnal_caesar_troop = truck
}
local property = "marnal_caesar_paint"

local function palette(ent)
    if not IsValid(ent) or ent:GetModel() ~= ent.MDL then return end
    return choices[ent:GetClass()]
end

local function canChange(ply, ent)
    return IsValid(ply) and palette(ent) and gamemode.Call("CanProperty", ply, property, ent) ~= false
end

local function apply(ent, skin)
    local names = palette(ent)
    if not names or not names[skin] or skin >= ent:SkinCount() then return end
    ent:SetSkin(skin)
    duplicator.StoreEntityModifier(ent, "MarnalCaesarPaint", {skin = skin})
end

if SERVER then AddCSLuaFile() end
properties.Add(property, {
    MenuLabel = "Camouflage CAESAR",
    Order = 601,
    MenuIcon = "icon16/palette.png",
    Filter = function(_, ent, ply) return canChange(ply, ent) and ent:SkinCount() > 1 and table.Count(palette(ent)) > 1 end,
    Action = function() end,
    MenuOpen = function(self, option, ent)
        local names = palette(ent)
        if not names then return end
        local sub = option:AddSubMenu()
        for i = 0, math.min(#names, ent:SkinCount() - 1) do
            local skin = i
            if not names[skin] then continue end
            local item = sub:AddOption(names[skin], function()
                self:MsgStart()
                net.WriteEntity(ent)
                net.WriteUInt(skin, 3)
                self:MsgEnd()
            end)
            item:SetChecked(ent:GetSkin() == skin)
        end
    end,
    Receive = function(self, _, ply)
        local ent, skin = net.ReadEntity(), net.ReadUInt(3)
        if not properties.CanBeTargeted(ent, ply) or not self:Filter(ent, ply) then return end
        local owner = ent.CPPIGetOwner and ent:CPPIGetOwner()
        if not ply:IsAdmin() and ply ~= owner and ply ~= ent:GetCreator() and ply ~= ent:GetDriver() then return end
        apply(ent, skin)
    end
})

hook.Add("CanProperty", "MarnalCaesar.LockNation", function(_, name, ent)
    if not IsValid(ent) then return end
    if name == "skin" and (ent.MarnalArtillery or palette(ent)) then return false end
    if name == "bodygroups" and ent.MarnalArtillery then return false end
end)
hook.Add("CanTool", "MarnalCaesar.LockNation", function(_, tr, tool)
    if IsValid(tr.Entity) and tr.Entity.MarnalArtillery and (tool == "material" or tool == "submaterial") then return false end
end)

if SERVER then
    duplicator.RegisterEntityModifier("MarnalCaesarPaint", function(_, ent, data)
        apply(ent, tonumber(data.skin))
    end)
end


