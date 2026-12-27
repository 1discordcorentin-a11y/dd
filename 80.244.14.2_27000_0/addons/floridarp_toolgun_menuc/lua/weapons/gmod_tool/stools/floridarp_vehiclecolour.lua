-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/weapons/gmod_tool/stools/floridarp_vehiclecolour.lua
TOOL.Category="DarkRP"
TOOL.Name="#tool.floridarp_vehiclecolour.name"
TOOL.ClientConVar={r="255",g="255",b="255"}
if CLIENT then
    language.Add("tool.floridarp_vehiclecolour.name","Couleur vehicule")
    language.Add("tool.floridarp_vehiclecolour.desc","Peinture RGB sur votre vehicule uniquement.")
    language.Add("tool.floridarp_vehiclecolour.0","Gauche : peindre | Droite : copier | R : blanc")
end
local function target(self,tr)
    local T=FRPToolContext; local ent=tr and tr.Entity
    if not T or not T.Car(ent) or SERVER and not T.Paintable(self:GetOwner(),ent) then return nil end
    return ent
end
function TOOL:LeftClick(tr)
    local ent=target(self,tr); if not ent then return false end
    if CLIENT then return true end
    local function n(key) return math.Clamp(math.floor(self:GetClientNumber(key) or 255),0,255) end
    ent:SetColor(Color(n("r"),n("g"),n("b"),255)); return true
end
function TOOL:RightClick(tr)
    local ent=target(self,tr); if not ent then return false end
    if CLIENT then return true end
    local c=ent:GetColor(); local p=self:GetOwner()
    p:ConCommand("floridarp_vehiclecolour_r "..c.r); p:ConCommand("floridarp_vehiclecolour_g "..c.g); p:ConCommand("floridarp_vehiclecolour_b "..c.b)
    return true
end
function TOOL:Reload(tr)
    local ent=target(self,tr); if not ent then return false end
    if SERVER then ent:SetColor(Color(255,255,255,255)) end; return true
end
if CLIENT then
    function TOOL.BuildCPanel(panel)
        panel:Help("Couleur RGB opaque. Aucun changement de texture, de taille ou de structure.")
        panel:NumSlider("Rouge","floridarp_vehiclecolour_r",0,255,0)
        panel:NumSlider("Vert","floridarp_vehiclecolour_g",0,255,0)
        panel:NumSlider("Bleu","floridarp_vehiclecolour_b",0,255,0)
    end
end

