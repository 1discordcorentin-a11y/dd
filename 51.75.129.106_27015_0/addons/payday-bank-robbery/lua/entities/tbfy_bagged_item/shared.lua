-- oink.industries
-- lua source: addons/payday-bank-robbery/lua/entities/tbfy_bagged_item/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName		= ""
ENT.Author			= ""
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions	= ""

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "ItemName")
	self:NetworkVar("Int", 0, "Amount")
    if SERVER then
        self:SetAmount(0)
    end
end
