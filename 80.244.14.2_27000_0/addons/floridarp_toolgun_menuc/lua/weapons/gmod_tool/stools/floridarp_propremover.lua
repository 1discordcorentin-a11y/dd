-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/weapons/gmod_tool/stools/floridarp_propremover.lua
TOOL.Category="DarkRP"
TOOL.Name="#tool.floridarp_propremover.name"
if CLIENT then
    language.Add("tool.floridarp_propremover.name","Remover (props)")
    language.Add("tool.floridarp_propremover.desc","Suppression des propres objets uniquement.")
    language.Add("tool.floridarp_propremover.0","Gauche : un prop | Droite : props relies | R deux fois : tous ses props")
end
local confirm=setmetatable({},{__mode="k"})
local function remove(ply,items)
    local T=FRPToolContext
    local pending,seen={},{}
    for _,ent in pairs(items) do
        if IsValid(ent) and not seen[ent] and T.Removable(ply,ent) then
            pending[#pending+1]=ent; seen[ent]=true
        end
    end
    local count=0
    for _,ent in ipairs(pending) do
        if IsValid(ent) and T.Removable(ply,ent) then SafeRemoveEntity(ent); count=count+1 end
    end
    return count
end
function TOOL:LeftClick(tr)
    if CLIENT then return FRPToolContext.ModelProp(tr and tr.Entity,false) end
    return remove(self:GetOwner(),{tr and tr.Entity})>0
end
function TOOL:RightClick(tr)
    if CLIENT then return FRPToolContext.ModelProp(tr and tr.Entity,false) end
    local p,ent=self:GetOwner(),tr and tr.Entity
    if not FRPToolContext.Removable(p,ent) then return false end
    local list={ent}
    if constraint and isfunction(constraint.GetAllConstrainedEntities) then
        for _,e in pairs(constraint.GetAllConstrainedEntities(ent) or {}) do list[#list+1]=e end
    end
    local n=remove(p,list); FRPToolContext.Notify(p,"Objets personnels supprimes : "..n); return n>0
end
function TOOL:Reload()
    if CLIENT then return true end
    local p=self:GetOwner(); if not IsValid(p) or not p:KeyPressed(IN_RELOAD) then return false end
    local now=CurTime(); local last=confirm[p]
    if not last or now-last>5 then
        confirm[p]=now; FRPToolContext.Notify(p,"Appuyez de nouveau sur R dans les 5 secondes pour tout supprimer."); return true
    end
    if now-last<0.25 then return false end
    confirm[p]=nil
    local n=remove(p,ents.GetAll()); FRPToolContext.Notify(p,"Objets personnels supprimes : "..n); return n>0
end
if CLIENT then
    function TOOL.BuildCPanel(panel)
        panel:Help("Gauche : supprimer un objet personnel. Droite : objets personnels relies.")
        panel:Help("R puis R dans les 5 secondes : suppression en masse de vos props. Jamais de vehicules, objets RP ou props des autres.")
    end
end

