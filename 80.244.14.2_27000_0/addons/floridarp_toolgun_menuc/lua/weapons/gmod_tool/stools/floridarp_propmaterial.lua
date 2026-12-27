-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/weapons/gmod_tool/stools/floridarp_propmaterial.lua
TOOL.Category="DarkRP"
TOOL.Name="#tool.floridarp_propmaterial.name"
TOOL.ClientConVar={override="models/debug/debugwhite"}
if CLIENT then
    language.Add("tool.floridarp_propmaterial.name","Structure - Textures")
    language.Add("tool.floridarp_propmaterial.desc","17 textures visibles pour vos propres props.")
    language.Add("tool.floridarp_propmaterial.0","Gauche : appliquer | Droite : copier | R : restaurer")
end
local function target(self,tr)
    local T=FRPToolContext; local ent=tr and tr.Entity
    if not T or not T.ModelProp(ent,true) or SERVER and not T.Texturable(self:GetOwner(),ent) then return nil end
    return ent
end
function TOOL:LeftClick(tr)
    local ent=target(self,tr); if not ent then return false end
    if CLIENT then return true end
    local mat=FRPToolContext.Material(self:GetClientInfo("override"))
    if mat==nil then return false end
    ent:SetMaterial(mat); return true
end
function TOOL:RightClick(tr)
    local ent=target(self,tr); if not ent then return false end
    if CLIENT then return true end
    local mat=FRPToolContext.Material(ent:GetMaterial())
    if mat==nil then return false end
    self:GetOwner():ConCommand('floridarp_propmaterial_override "'..mat..'"'); return true
end
function TOOL:Reload(tr)
    local ent=target(self,tr); if not ent then return false end
    if SERVER then ent:SetMaterial("") end; return true
end
if CLIENT then
    function TOOL.BuildCPanel(panel)
        panel:Help("Uniquement les 17 textures d'origine. Les voitures sont protegees.")
        local mats={}
        for _,name in ipairs(FRPToolContext.Config.Materials) do
            local m=Material(name)
            if m and not m:IsError() then mats[#mats+1]=name end
        end
        panel:MatSelect("floridarp_propmaterial_override",mats,true,0.25,0.25)
    end
end

