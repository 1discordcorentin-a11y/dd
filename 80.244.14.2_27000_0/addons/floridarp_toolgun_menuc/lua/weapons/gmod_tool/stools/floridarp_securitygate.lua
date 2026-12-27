-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/weapons/gmod_tool/stools/floridarp_securitygate.lua
TOOL.Category="DarkRP"
TOOL.Name="#tool.floridarp_securitygate.name"
if CLIENT then
    language.Add("tool.floridarp_securitygate.name","Grille de securite")
    language.Add("tool.floridarp_securitygate.desc","Place une grille aux dimensions de votre porte DarkRP.")
    language.Add("tool.floridarp_securitygate.0","Gauche : sol interieur au pied de la porte | Droite : retirer")
end
function TOOL:LeftClick(tr)
    local G=FRPToolContext.Gates
    if CLIENT then return (G.Door(tr and tr.Entity) or G.Floor(tr)) and true or false end
    return G.Place(self:GetOwner(),tr,false)
end
function TOOL:RightClick(tr)
    local G=FRPToolContext.Gates
    if CLIENT then return G.Part(tr and tr.Entity) end
    return G.Remove(self:GetOwner(),tr)
end
function TOOL:Reload() return false end
if CLIENT then
    function TOOL.BuildCPanel(panel)
        panel:Help("10 grilles maximum de ce type par joueur. Une seule par porte.")
        panel:Help("Achetez/copossedez la porte, fermez-la et visez le sol au pied de la porte, cote interieur.")
        panel:Help("E devant/derriere : ouvrir/fermer manuellement. Physgun : le poseur peut deplacer sa propre grille.")
        panel:Help("Crochetage RP et belier de police avec mandat. Clic droit : retirer.")
    end
end

