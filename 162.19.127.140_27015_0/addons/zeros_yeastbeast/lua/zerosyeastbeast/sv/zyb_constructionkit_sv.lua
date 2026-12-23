-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/zerosyeastbeast/sv/zyb_constructionkit_sv.lua
if not SERVER then return end
zyb = zyb or {}
zyb.f = zyb.f or {}
util.AddNetworkString("zyb_Constructionkit_Start_net")
util.AddNetworkString("zyb_Constructionkit_BuildEntity_net")
util.AddNetworkString("zyb_Constructionkit_Cancel_net")

function zyb.f.StartConstruction(ply, crate)
    net.Start("zyb_Constructionkit_Start_net")
    net.WriteEntity(crate)
    net.WriteInt(crate.ConstructionID, 16)
    net.Send(ply)
    zyb.f.debug("zyb.f.StartConstruction")
end

net.Receive("zyb_Constructionkit_BuildEntity_net", function(len, ply)
    if ply.ZYBNWTimeout and ply.ZYBNWTimeout > CurTime() then return end
    local ent = net.ReadEntity()
    -- SECU: uniquement un kit de construction a soi, pas deja consomme (Remove differe = double construction)
    if IsValid(ent) and (ent:GetClass() == "zyb_constructionkit_condenser" or ent:GetClass() == "zyb_constructionkit_cooler") and not ent.zyb_Built and IsValid(ply) and zyb.f.IsOwner(ply, ent) and zyb.f.InDistance(ply:GetPos(), ent:GetPos(), 200) then
        zyb.f.BuildEntity(ply, ent)
    end
    ply.ZYBNWTimeout = CurTime() + ZYB_NW_TIMEOUT
end)

net.Receive("zyb_Constructionkit_Cancel_net", function(len, ply)
    if ply.ZYBNWTimeout and ply.ZYBNWTimeout > CurTime() then return end
    local ent = net.ReadEntity()

    if IsValid(ent) and (ent:GetClass() == "zyb_constructionkit_condenser" or ent:GetClass() == "zyb_constructionkit_cooler") and IsValid(ply) and zyb.f.InDistance(ply:GetPos(), ent:GetPos(), zyb.config.ConstructionKit.BuildDistance) then
        zyb.f.CancelBuilding(ply, ent)
    end
    ply.ZYBNWTimeout = CurTime() + ZYB_NW_TIMEOUT
end)

function zyb.f.CancelBuilding(ply, crate)
    crate.InUse = false
    zyb.f.debug("zyb.f.CancelBuilding")
    zyb.f.Notify(ply, zyb.language.General["ConstrtuctionCancelled"], 1)
end

function zyb.f.BuildEntity(ply, crate)
    local tr = ply:GetEyeTrace()
    local trEnt, trHit = tr.Entity, tr.HitPos
    local validPos,validang = zyb.f.ConstructionKit_ValidPos(tr, ply, crate)
    local kitData = zyb.config.ConstructionKit.Data[crate.ConstructionID]

    -- SECU: on ne greffe un module que sur SA distillerie
    if trHit and trEnt:GetClass() == "zyb_distillery" and validPos and kitData and zyb.f.IsOwner(ply, trEnt) then
        crate.zyb_Built = true


        local m_phys = trEnt:GetPhysicsObject()
    	if IsValid(m_phys) then
    		m_phys:Wake()
    		m_phys:EnableMotion(false)
    	end

        local cooler =  trEnt:GetCooler()
        if IsValid(cooler) then
            local c_phys = cooler:GetPhysicsObject()
            if IsValid(c_phys) then
                c_phys:Wake()
                c_phys:EnableMotion(false)
            end
        end

        validPos = zyb.f.ConstructionKit_ValidPos(tr, ply, crate)

        local ent = ents.Create(kitData.class)
        ent:SetAngles(validang)
        ent:SetPos(validPos)
        ent:Spawn()
        ent:Activate()

        trEnt:DeleteOnRemove(ent)

        if crate.ConstructionID == 1 then
            trEnt:AddCondenser(ent)

            ent:SetPos(validPos)
            constraint.Axis(cooler, ent, 0, 0, cooler:WorldToLocal(cooler:GetPos() + cooler:GetUp() * 147  - cooler:GetRight() * 5), cooler:WorldToLocal(cooler:GetPos() + cooler:GetUp() * 150  - cooler:GetRight() * 5),0,0,0,1, cooler:GetUp(), false )
        elseif crate.ConstructionID == 2 then
            trEnt:AddCooler(ent)
            ent:SetPos(validPos)
            constraint.Axis(trEnt, ent, 0, 0, trEnt:WorldToLocal(trEnt:GetPos() + trEnt:GetUp() * 147), trEnt:GetPos() + trEnt:GetUp() * 150,0,0,0,1, trEnt:GetUp(), false )
        end

        zyb.f.CreateEffectTable(nil, "zyb_building", trEnt, Angle(0, 0, 0), trEnt:GetPos(), nil)

        zyb.f.SetOwner(ent, ply)
        ent.Distillery = trEnt

        crate:Remove()

        zyb.f.debug("zyb.f.BuildEntity")
    else
        zyb.f.CancelBuilding(ply, crate)
    end
end

