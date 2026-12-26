-- oink.industries
-- lua source: addons/closetter/lua/entities/ldt_closetter_closet/shared.lua
if LDT_Closetter.Config.ModelIsNPC then
    ENT.Base = "base_ai" 
    ENT.Type = "ai"
else 
    ENT.Type = "anim"
    ENT.Base = "base_anim"
end
ENT.AutomaticFrameAdvance = true
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PrintName = "Closetter Closet"
ENT.Category = "Closetter"
ENT.Author = "Lukyspore"
ENT.RenderGroup = RENDERGROUP_BOTH
