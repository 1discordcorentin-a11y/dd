-- oink.industries
-- lua source: addons/ld_scp079_portable/lua/ld079/zones.lua
local P = LD079
---@type table<Entity, boolean>
P.zones = P.zones or {}
local home = "ld079_home"
local sizes = {ld079_home = Vector(6,22,18), ld079_terminal = Vector(4,16,12)}

-- Protéger la cible de l'interaction et le lieu de retour de la disquette (Entity -> bool).
function P.zoneLocked(ent)
    return ent == GetGlobalEntity("079.BusyZone")
        or (ent:GetClass()==home and GetGlobalString("079.Mode","safe")~="safe")
end

-- Renvoie l'outil d'édition actif (Player -> string ou nil).
function P.editor(p)
    if not IsValid(p) or not p:IsSuperAdmin() or not p:Alive() then return end
    local w = p:GetActiveWeapon()
    if not IsValid(w) then return end
    if w:GetClass() == "weapon_physgun" then return "physgun" end
    if w:GetClass() == "gmod_tool" and w:GetMode() == "permaprops" then return "permaprops" end
    if w:GetClass() == "gmod_tool" and w:GetMode() == "remover" then return "remover" end
end

-- Le rayon s'arrête au premier obstacle. Vérifier aussi le centre contre les cloisons fines.
-- Player, TraceResult, portée, confinement seul -> Entity ou nil.
function P.aimZone(p,tr,reach,onlyHome)
    if tr.StartSolid then return end
    local eye = p:EyePos()
    local delta = p:GetAimVector()*reach
    local best = tr.Hit and math.min(reach^2,tr.HitPos:DistToSqr(eye)) or reach^2
    local target
    for ent in pairs(P.zones) do
        if IsValid(ent) and (not CLIENT or not ent:IsDormant()) then
            local class,pos = ent:GetClass(),ent:GetPos()
            if (not onlyHome or class==home) and pos:DistToSqr(eye) <= (reach+32)^2 then
                local half = sizes[class]
                local hit = util.IntersectRayWithOBB(eye,delta,pos,ent:GetAngles(),-half,half)
                if hit and hit:DistToSqr(eye) <= best then
                    local sight = util.TraceLine({start=eye,endpos=pos,filter=p,mask=MASK_SHOT})
                    if not sight.StartSolid and (not sight.Hit or sight.HitPos:DistToSqr(pos) < 0.25) then
                        best,target = hit:DistToSqr(eye),ent
                    end
                end
            end
        end
    end
    return target
end

local cyan,red,gold = Color(111,215,230),Color(239,110,102),Color(255,209,116)
-- Enregistre une SENT sans solide, détectée uniquement par le rayon ci-dessus (string, string).
local function register(class,title)
    local half = sizes[class]
    ---@class LD079Zone : Entity
    local def = {
        Type="anim", Base="base_anim", PrintName=title, Category="LockDown · SCP-079",
        Spawnable=true, AdminOnly=true, DoNotDuplicate=true, DisableDuplicator=true,
        RenderGroup=RENDERGROUP_TRANSLUCENT
    }
    function def:Initialize()
        if SERVER then
            self:SetModel("models/hunter/blocks/cube025x025x025.mdl")
            self:SetMoveType(MOVETYPE_NONE)
            self:SetSolid(SOLID_NONE)
            self:DrawShadow(false)
        else
            self:SetRenderBounds(-half,half)
        end
        P.zones[self] = true
    end
    function def:OnRemove()
        P.zones[self] = nil
    end
    if SERVER then
        -- La zone appartient à la carte, sans rattachement au nettoyage personnel du joueur.
        function def:SpawnFunction(p,tr)
            P.placeZone(p,tr,class)
        end
    else
        function def:Draw() end
        function def:DrawTranslucent()
            local p = LocalPlayer()
            if not IsValid(p) or not p:IsSuperAdmin() or p:EyePos():DistToSqr(self:GetPos()) > 352^2 then return end
            if self:GetNWFloat("079.Preview",0)<=CurTime() and not P.editor(p) then return end
            local tint = self:GetNWBool("079.Editing") and gold or class == home and red or cyan
            render.DrawWireframeBox(self:GetPos(),self:GetAngles(),-half,half,tint,false)
            render.DrawLine(self:GetPos(),self:GetPos()+self:GetForward()*12,tint,true)
        end
    end
    scripted_ents.Register(def,class)
end
register(home,"Confinement SCP-079")
register("ld079_terminal","Terminal SCP-079")

