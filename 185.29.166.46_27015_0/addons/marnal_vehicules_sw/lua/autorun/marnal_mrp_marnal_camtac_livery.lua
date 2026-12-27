-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_mrp_marnal_camtac_livery.lua
if SERVER then AddCSLuaFile() end

local skins = {
    marnal_mrp_lvs_wheeldrive_upd_vab127 = {{0, "Livrée d’origine"}, {3, "CAMTAC Europe"}, {4, "CAMTAC désert"}, {5, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_vabm = {{0, "Livrée d’origine"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_vbl = {{0, "Livrée d’origine"}, {1, "Sable"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_peugeotp4 = {{0, "Livrée d’origine"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_panhard_vps = {{0, "Livrée d’origine"}, {1, "CAMTAC Europe"}, {2, "CAMTAC désert"}, {3, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_vbci = {{0, "Livrée d’origine"}, {3, "CAMTAC Europe"}, {4, "CAMTAC désert"}, {5, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_amx = {{0, "Livrée d’origine"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_vbmr = {{0, "Livrée d’origine"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_lvs_wheeldrive_upd_vbmr_unarmed = {{0, "Livrée d’origine"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_sw_jaguar = {{0, "Livrée d’origine"}, {2, "CAMTAC Europe"}, {3, "CAMTAC désert"}, {4, "CAMTAC neige"}},
    marnal_mrp_sw_crab = {{0, "Livrée d’origine"}, {1, "CAMTAC Europe"}, {2, "CAMTAC désert"}, {3, "CAMTAC neige"}, {4, "Brun sable"}},
}
local function supported(ent)
    return IsValid(ent) and skins[ent:GetClass()] ~= nil and ent:SkinCount() > 1
end

properties.Add("marnal_camtac_livery", {
    MenuLabel = "Livrée CAMTAC",
    Order = 1101,
    MenuIcon = "icon16/palette.png",
    Filter = function(_, ent, ply)
        return supported(ent) and gamemode.Call("CanProperty", ply, "skin", ent) ~= false
    end,
    Action = function() end,
    MenuOpen = function(self, option, ent)
        local submenu = option:AddSubMenu()
        for _, row in ipairs(skins[ent:GetClass()]) do
            submenu:AddOption(row[2], function()
                self:MsgStart()
                net.WriteEntity(ent)
                net.WriteUInt(row[1], 8)
                self:MsgEnd()
            end)
        end
    end,
    Receive = function(self, _, ply)
        local ent, selected = net.ReadEntity(), net.ReadUInt(8)
        if not properties.CanBeTargeted(ent, ply) or not self:Filter(ent, ply) or selected >= ent:SkinCount() then return end
        for _, row in ipairs(skins[ent:GetClass()]) do
            if selected == row[1] then
                ent:SetSkin(selected)
                return
            end
        end
    end,
})

if SERVER then return end

local tigreSkins = {{0, "Vert d’origine"}, {1, "Centre-Europe"}, {2, "Brun terre"}, {3, "Sable intégral"}, {4, "Sable trois tons"}, {5, "Noir brun sable"}, {6, "Bundeswehr"}, {7, "CAMTAC Europe"}, {8, "CAMTAC désert"}, {9, "CAMTAC neige"}}
local mi28Skins = {{0, "Origine"}, {2, "Livr\195\169e 2"}, {4, "Livr\195\169e 3"},
    {6, "Livr\195\169e 4"}, {8, "Livr\195\169e 5"}, {10, "Livr\195\169e 6"}}

local function installHelicopterAppearances()
    local skin = properties.List.skin
    if not skin or skin.MenuOpen == skin.MarnalHelicopterMenuOpen then return end
    local nativeMenuOpen = skin.MenuOpen
    local function menuOpen(self, option, ent, trace)
        local target = IsValid(ent.AttachedEntity) and ent.AttachedEntity or ent
        local class = target:GetClass()
        local choices, current
        if class == "marnal_mrp_sw_ec665" then
            choices, current = tigreSkins, target:GetSkin()
        elseif class == "marnal_mrp_sw_mi28" or string.StartWith(class, "marnal_mrp_sw_mi28_") then
            choices = mi28Skins
            current = target:GetSkin()
            current = current - current % 2
        else
            return nativeMenuOpen(self, option, ent, trace)
        end
        local submenu = option:AddSubMenu()
        for _, row in ipairs(choices) do
            local id, label = row[1], row[2]
            if id < target:SkinCount() then
                local entry = submenu:AddOption(label)
                entry:SetRadio(true)
                entry:SetChecked(current == id)
                entry:SetIsCheckable(true)
                entry.OnChecked = function(_, checked)
                    if checked then self:SetSkin(ent, id) end
                end
            end
        end
    end
    skin.MenuOpen = menuOpen
    skin.MarnalHelicopterMenuOpen = menuOpen
end
installHelicopterAppearances()
hook.Add("InitPostEntity", "MarnalHelicopterAppearances", installHelicopterAppearances)

