-- oink.industries
-- lua source: addons/marnal_miradors/lua/miradors/affut.lua
local AT = MarnalMiradors.buildAT
local rvb = "models/marnal/vehicules/rvb_emplacements/"
local shield = rvb .. "dshk_shield.mdl"
local upper = AT and "models/marnal/vehicules/mrp/4811df44d5571d81a998d856.mdl" or rvb .. "m2_tripod.mdl"

local muzzle = AT and Vector(24.677,-0.775,10.438) or Vector(39.45,-0.15,7.08)
-- Per-instance finishes. Keep the pack textures, normal maps and wear.
local function finish(name,texture,tint,flat)
    local path = "marnal/vehicules/rvb_emplacements/" .. texture
    local vars = {
        ["$basetexture"] = flat and texture or path .. "_d",
        ["$color2"] = tint
    }
    if not flat then
        vars["$bumpmap"] = path .. "_n"
        vars["$phong"] = "1"
        vars["$phongboost"] = "2"
        vars["$phongexponent"] = "28"
        vars["$phongfresnelranges"] = "[0.35 0.7 1]"
        vars["$phongalbedotint"] = "1"
    end
    CreateMaterial("mrp_affut_"..name,"VertexLitGeneric",vars)
end
if AT then
    finish("milan","marnal/vehicules/marder1a5/0c82b9be/m_atgm","[1.93 1.90 1.89]",true)
else
    finish("plaque","mi_dshk_shield","[2.46 2.53 2.06]")
    finish("corps","mi_m2a1","[1.80 1.92 1.45]")
    finish("support","mi_m2a1_tripod_woodland","[1.32 1.38 1.16]")
    finish("caisse","m_supplies","[1.34 1.72 1.58]")
end

-- Original models only. Clip at the joint to leave the tall legs and the M2 upper.
local function clipped(ent,normal,point,flags)
    local old = render.EnableClipping(true)
    render.PushCustomClipPlane(normal,normal:Dot(point))
    ent:DrawModel(flags)
    render.PopCustomClipPlane()
    render.EnableClipping(old)
end

-- Keep the Marder model intact. Only slot 4 (m_atgm) is visible on this client copy.
local function drawMilan(self,p,a,flags)
    if not IsValid(self.Marder) then
        local model = ClientsideModel(upper,RENDERGROUP_OPAQUE)
        if not IsValid(model) then return end
        self.Marder = model
        model:SetNoDraw(true)
        model:DrawShadow(false)
        for i=0,14 do
            if i ~= 4 then model:SetSubMaterial(i,"engine/occlusionproxy") end
        end
        for _,pose in ipairs({"yaw","pitch","atgm_yaw","atgm_pitch"}) do
            model:SetPoseParameter(pose,0)
        end
        model:SetSubMaterial(4,"!mrp_affut_milan")
        model:SetPlaybackRate(0)
        model:SetPos(vector_origin)
        model:SetAngles(angle_zero)
        model:SetupBones()
        local tip = model:GetAttachment(model:LookupAttachment("muzzle_atgm"))
        if not tip then model:Remove() return end
        self.InversePos,self.InverseAng = WorldToLocal(vector_origin,angle_zero,tip.Pos,tip.Ang)
    end
    local pos,ang = LocalToWorld(self.InversePos,self.InverseAng,p,a)
    self.Marder:SetPos(pos)
    self.Marder:SetAngles(ang)
    self.Marder:InvalidateBoneCache()
    self.Marder:SetupBones()
    self.Marder:DrawModel(flags)
end
return function(self,flags)
    local pivotPos = self:GetPos()+self:GetUp()*(self.pivotHeight-1.58*self.pivotHeight/41.50)
    clipped(self,-self:GetUp(),pivotPos+self:GetUp()*0.02,flags)
    local pos,ang = self:AffutPoint(Vector(0,0,-14.37))
    if AT then drawMilan(self,self:AffutPoint(muzzle),ang,flags) return end
    if not IsValid(self.Browning) then
        self.Browning = ClientsideModel(upper,RENDERGROUP_OPAQUE)
        if not IsValid(self.Browning) then return end
        self.Browning:SetNoDraw(true)
        self.Browning:DrawShadow(false)
        self.Browning:SetSubMaterial(0,"!mrp_affut_support")
        self.Browning:SetSubMaterial(1,"!mrp_affut_corps")
        self.Browning:SetSubMaterial(2,"!mrp_affut_caisse")
    end
    local gun = self.Browning
    gun:SetPos(pos)
    gun:SetAngles(ang)
    gun:SetupBones()
    clipped(gun,ang:Up(),pos+ang:Up()*14.34,flags)
end






