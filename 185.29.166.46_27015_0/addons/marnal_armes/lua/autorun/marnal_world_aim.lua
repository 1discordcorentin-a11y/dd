-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/marnal_world_aim.lua
if SERVER then AddCSLuaFile() return end
-- Render-only alignment. Player rigs, firing direction and first-person poses
-- remain owned by their native animation systems.
MARNAL_WORLD_AIM=util.JSONToTable("{\"423gl3\": {\"model\": \"models/marnal/armes/w_models/weapons/w_423gl3.mdl\", \"axis\": \"Up\", \"sign\": 1}, \"tfa_akm_advnd\": {\"model\": \"models/marnal/armes/weapons/w_akm_adv.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_custom_aug\": {\"model\": \"models/marnal/armes/weapons/w_custom_aug.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_ak103\": {\"model\": \"models/marnal/armes/weapons/w_ins2_rif_ak103.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_ak12\": {\"model\": \"models/marnal/armes/ak12/ea0a8918/w_ak12.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_akalfa\": {\"model\": \"models/marnal/armes/weapons/w_akalfa.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_akz\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_akz.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_barrett_m98_bravo\": {\"model\": \"models/marnal/armes/weapons/w_ins2_warface_barret_m98b.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_cz805\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_cz805.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_ddm4v5\": {\"model\": \"models/marnal/armes/weapons/w_ddm4v5.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_deagle\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_deagle.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_g28\": {\"model\": \"models/marnal/armes/weapons/w_g28_cas.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_g36a1\": {\"model\": \"models/marnal/armes/weapons/w_g36a1_ins.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_glock17\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_glock17.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_hecateii\": {\"model\": \"models/marnal/armes/sentry/weapons/w_hecateii.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_hk416d\": {\"model\": \"models/marnal/armes/tfa_416/e6e20a04/w_ins2_hk416d.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_hk_mg36\": {\"model\": \"models/marnal/armes/weapons/w_ins2_hk_mg36.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_m9\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_m9.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_mk12\": {\"model\": \"models/marnal/armes/weapons/w_mk12.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_moe_akm\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_moe_akm.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_mosin_nagant\": {\"model\": \"models/marnal/armes/weapons/w_ins2_mosin_nagant.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_mr96\": {\"model\": \"models/marnal/armes/weapons/w_ins2_revolver_mr96.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_norinco_qbz97\": {\"model\": \"models/marnal/armes/qbz97/cdc4649e/w_warface_t97.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_ots_33_pernach\": {\"model\": \"models/marnal/armes/weapons/w_ins2_pist_ots33.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_p320\": {\"model\": \"models/marnal/armes/weapons/w_p320.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_panzerfaust3\": {\"model\": \"models/marnal/armes/weapons/w_panzerfaust3_sandstorm.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_pm\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_pm.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_remington_m870\": {\"model\": \"models/marnal/armes/r870/aad121b2/w_remington_m870.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_rpg7_scoped\": {\"model\": \"models/marnal/armes/weapons/w_rpg7_scoped.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_rpk_74m\": {\"model\": \"models/marnal/armes/weapons/w_ins2_rpk_74m.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_scarl\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_scarl.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_sks\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_sks.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_sr25_eft\": {\"model\": \"models/marnal/armes/weapons/w_sr25_ins2_eft.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_sv98\": {\"model\": \"models/marnal/armes/weapons/w_sv98_tfa.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_thanez_cobra\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_thanez_cobra.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_ultimax100\": {\"model\": \"models/marnal/armes/weapons/w_ins2_ultimax100.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_ump45\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_ump45.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_volk\": {\"model\": \"models/marnal/armes/weapons/tfa_ins2/w_volk.mdl\", \"axis\": \"Up\", \"sign\": 1}, \"tfa_ins2_warface_cheytac_m200\": {\"model\": \"models/marnal/armes/weapons/w_ins2_warface_cheytac_m200.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_warface_orsis_t5000\": {\"model\": \"models/marnal/armes/weapons/w_ins2_warface_orsis_t5000.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_ins2_wpn_akms\": {\"model\": \"models/marnal/armes/tfa_ins2_wpns/akms/w_akm.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_inss2_hk_mp5a5\": {\"model\": \"models/marnal/armes/weapons/w_inss2_mp5a5.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_inss_asval\": {\"model\": \"models/marnal/armes/weapons/tfa_inss/w_asval.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_inss_g36k\": {\"model\": \"models/marnal/armes/weapons/g36k/w_m4a1.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_inss_mk14ebr\": {\"model\": \"models/marnal/armes/weapons/mk14ebr/w_m14.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_inss_wpn_m110sass\": {\"model\": \"models/marnal/armes/inss_wpns/m110sass/w_m14.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_fn_maximi_mk1\": {\"model\": \"models/marnal/armes/minimi/49ae42eb/w_ins2_squad_fn_maximi_mk1.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_fn_minimi_mk1\": {\"model\": \"models/marnal/armes/minimi/49ae42eb/w_ins2_squad_fn_minimi_mk1.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_fn_minimi_mk3\": {\"model\": \"models/marnal/armes/minimi/49ae42eb/w_ins2_squad_fn_minimi_mk3.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_fn_scarh_pr\": {\"model\": \"models/marnal/armes/scar_hpr/4c2183bf/w_ins2_squad_fn_scarh_pr.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_giat_famas_f1\": {\"model\": \"models/marnal/armes/famas/220168a1/w_ins2_squad_giat_famas_f1.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_giat_famas_felin\": {\"model\": \"models/marnal/armes/famas/220168a1/w_ins2_squad_giat_famas_felin.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_giat_famas_inf\": {\"model\": \"models/marnal/armes/famas/220168a1/w_ins2_squad_giat_famas_inf.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_giat_famas_valorise\": {\"model\": \"models/marnal/armes/w_ins2_squad_giat_famas_valori_a461f75b.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_giat_frf2\": {\"model\": \"models/marnal/armes/frf2/32639b6d/w_ins2_squad_giat_frf2.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_giat_pamas_g1\": {\"model\": \"models/marnal/armes/pamas/bba5e435/w_ins2_squad_giat_pamas_g1.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_glock17_gen5\": {\"model\": \"models/marnal/armes/glock/29cf2641/w_ins2_squad_glock17_gen5.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_hk416_fc\": {\"model\": \"models/marnal/armes/hk416/3f9b0e4c/w_ins2_squad_hk416_fc.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_hk416_fs\": {\"model\": \"models/marnal/armes/hk416/3f9b0e4c/w_ins2_squad_hk416_fs.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_hk417_dmr\": {\"model\": \"models/marnal/armes/hk417/d6d20767/w_ins2_squad_hk417_dmr.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_tom_pgm_hecate_2\": {\"model\": \"models/marnal/armes/hecate/827e67c3/w_ins2_squad_pgm_hecate_2.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_eft_svd\": {\"model\": \"models/marnal/armes/weapons/w_tarkov_svd.mdl\", \"axis\": \"Forward\", \"sign\": 1}, \"tfa_mw_pkm\": {\"model\": \"models/marnal/armes/weapons/w_mw_pkm.mdl\", \"axis\": \"Forward\", \"sign\": 1, \"bone\": 2, \"boneAxis\": [1.0, 0.0, 0.0]}}")
-- forward, left, up along the aim: no WorldModelOffset on this one, its bones are moved
if MARNAL_WORLD_AIM.tfa_mw_pkm then MARNAL_WORLD_AIM.tfa_mw_pkm.shift = {-0.898, 0.414, 0.207} end
local allowedHolds={ar2=true,smg=true,rpg=true,shotgun=true,crossbow=true,pistol=true,revolver=true,duel=true}
-- Everything below runs for every visible weapon on every frame: positions and axes are plain numbers, because vectors, angles
-- and matrices thrown away on every frame freeze the game when it cleans its memory.
-- Rotations are 9 numbers, line by line (xx,xy,xz,yx...), the three axes being the columns.
local sqrt, sin, cos, atan2, rad, deg = math.sqrt, math.sin, math.cos, math.atan2, math.rad, math.deg
local drawPos, drawAng = Vector(), Angle() -- only read by the calls that receive them, which keep a copy
local function axes(p,y,r)
    p, y, r = rad(p), rad(y), rad(r)
    local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)
    return cp * cy, sp * sr * cy - cr * sy, sp * cr * cy + sr * sy, cp * sy, sp * sr * sy + cr * cy, sp * cr * sy - sr * cy, -sp, sr * cp, cr * cp
end
-- Rotation that brings one direction (length 1) onto another, `dot` being their dot product. Nothing when they are too close
-- to give an axis.
local function turnTowards(x,y,z,tx,ty,tz,dot)
    local ax, ay, az = y * tz - z * ty, z * tx - x * tz, x * ty - y * tx
    local length = ax * ax + ay * ay + az * az
    if length < .00000001 then return end
    length = sqrt(length) ax, ay, az = ax / length, ay / length, az / length
    local s = sqrt(math.max(1 - dot * dot, 0)) local t = 1 - dot
    return t * ax * ax + dot, t * ax * ay - s * az, t * ax * az + s * ay, t * ax * ay + s * az, t * ay * ay + dot, t * ay * az - s * ax, t * ax * az - s * ay, t * ay * az + s * ax, t * az * az + dot
end
local function eligible(self,owner)
    if not IsValid(owner) or not owner:IsPlayer() or not owner:Alive() or owner:GetActiveWeapon()~=self then return false end
    -- The wounded clips aim the hands and gun together. A second rotation
    -- about the trigger would move the stock through the vest on looking up.
    if MarnalMedical and (MarnalMedical.IsDown(owner) or MarnalMedical.IsDragging(owner)) then return false end
    -- Crawling: the rifle lies in both hands, placed by the animation.
    if MARNAL_POSTURE and MARNAL_POSTURE.Crawling and MARNAL_POSTURE.Crawling(owner) then return false end
    if not allowedHolds[self:GetHoldType()] or (self.IsSafety and self:IsSafety()) then return false end
    local status=self:GetStatus()
    return TFA.Enum.ReadyStatus[status] or status==TFA.Enum.STATUS_SHOOTING or status==TFA.GetStatus("draw")
end
local function nativeWeaponBones(self,record)
    if self.MarnalAimBoneCallback then return end
    local recordModel=record.model:lower()
    self.MarnalAimBoneCallback=self:AddCallback("BuildBonePositions",function(entity)
        if entity.MarnalAimBuilding then return end
        local owner=entity:GetOwner()
        if not eligible(entity,owner) or entity:GetModel():lower()~=recordModel then return end
        entity.MarnalAimBuilding=true
        local muzzle=entity:GetBoneMatrix(record.bone)
        local index=owner:LookupBone("ValveBiped.Bip01_R_Finger12") or owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local hand=index and owner:GetBoneMatrix(index)
        if not muzzle or not hand then entity.MarnalAimBuilding=nil return end
        local xx, xy, xz, yx, yy, yz, zx, zy, zz = axes(muzzle:GetAngles():Unpack())
        local bx, by, bz = unpack(record.boneAxis)
        local x, y, z = xx * bx + xy * by + xz * bz, yx * bx + yy * by + yz * bz, zx * bx + zy * by + zz * bz
        local length = sqrt(x * x + y * y + z * z) x, y, z = x / length, y / length, z / length
        local tx, ty, tz = owner:GetAimVector():Unpack()
        local dot = math.Clamp(x * tx + y * ty + z * tz, -1, 1)
        local degrees = deg(math.acos(dot))
        if degrees>35 then entity.MarnalAimBuilding=nil return end
        local a,b,c,d,e,f,g,h,i
        if degrees > .001 then a, b, c, d, e, f, g, h, i = turnTowards(x, y, z, tx, ty, tz, dot) end
        if not a then a, b, c, d, e, f, g, h, i = 1, 0, 0, 0, 1, 0, 0, 0, 1 end
        -- the hand on the trigger does not move
        local _, _, _, px, _, _, _, py, _, _, _, pz = hand:Unpack()
        local ox, oy, oz = px - (a * px + b * py + c * pz), py - (d * px + e * py + f * pz), pz - (g * px + h * py + i * pz)
        local shift = record.shift
        if shift then
            local flat = sqrt(tx * tx + ty * ty)
            local lx, ly = -ty / flat, tx / flat -- left of the aim; up is (-tz*ly,tz*lx,flat)
            local sx, sy, sz = unpack(shift)
            ox, oy, oz = ox + tx * sx + lx * sy - tz * ly * sz, oy + ty * sx + ly * sy + tz * lx * sz, oz + tz * sx + flat * sz
        end
        for bone = 0, entity:GetBoneCount() - 1 do
            local m = entity:GetBoneMatrix(bone)
            if m then
                local m1, m2, m3, m4, m5, m6, m7, m8, m9, m10, m11, m12, m13, m14, m15, m16 = m:Unpack()
                m:SetUnpacked(a * m1 + b * m5 + c * m9, a * m2 + b * m6 + c * m10, a * m3 + b * m7 + c * m11, a * m4 + b * m8 + c * m12 + ox,
                    d * m1 + e * m5 + f * m9, d * m2 + e * m6 + f * m10, d * m3 + e * m7 + f * m11, d * m4 + e * m8 + f * m12 + oy,
                    g * m1 + h * m5 + i * m9, g * m2 + h * m6 + i * m10, g * m3 + h * m7 + i * m11, g * m4 + h * m8 + i * m12 + oz, m13, m14, m15, m16)
                entity:SetBoneMatrix(bone,m)
            end
        end
        entity.MarnalWorldAimFrame = FrameNumber()
        entity.MarnalWorldAimCorrection = degrees
        entity.MarnalAimBuilding=nil
    end)
end
local function applyWeapon(swep,cls)
    local record=MARNAL_WORLD_AIM[cls]
    if not record then return end
    if not rawget(swep,"MarnalWorldAimInstalled") then
        swep.MarnalWorldAimPrevious=rawget(swep,"WorldModelOffsetUpdate")
        swep.MarnalWorldAimInstalled=true
    end
    local recordModel=record.model:lower()
    function swep:WorldModelOffsetUpdate(owner)
        local previous=self.MarnalWorldAimPrevious or weapons.GetStored("tfa_gun_base").WorldModelOffsetUpdate
        local xx, xy, xz, yx, yy, yz, zx, zy, zz, x, y, z = previous(self, owner)
        self.MarnalWorldAimFrame=nil
        if IsValid(owner) and MarnalMedical and MarnalMedical.IsDragging(owner) then
            if self.MarnalDragBarrelModel~=self:GetModel() then
                local handID=owner:LookupBone("ValveBiped.Bip01_R_Hand")
                local hand=handID and owner:GetBoneMatrix(handID)
                self:InvalidateBoneCache() self:SetupBones()
                local axis
                if record.bone then
                    local bone=self:GetBoneMatrix(record.bone)
                    if bone then axis=Vector(unpack(record.boneAxis)) axis:Rotate(bone:GetAngles()) end
                else
                    local id=self:LookupAttachment("muzzle")
                    if id<=0 then id=self:LookupAttachment("muzzle_flash") end
                    local at=id>0 and self:GetAttachment(id)
                    if at then axis=at.Ang[record.axis](at.Ang)*record.sign end
                end
                if axis and hand then
                    local _,relative=WorldToLocal(vector_origin,axis:Angle(),vector_origin,hand:GetAngles())
                    self.MarnalDragBarrel=relative:Forward()
                    self.MarnalDragBarrelModel=self:GetModel()
                end
            end
            return
        end
        if not eligible(self,owner) then return end
        if record.bone then nativeWeaponBones(self,record) self:InvalidateBoneCache() return end
        local offset=self:GetStatRawL("WorldModelOffset")
        if not offset or not offset.Ang or not offset.Pos then return end
        local model=self:GetModel()
        if not model or model:lower()~=recordModel then return end
        if not z then
            xx, xy, xz, yx, yy, yz, zx, zy, zz = axes((self:GetRenderAngles() or self:GetAngles()):Unpack())
            x, y, z = (self:GetRenderOrigin() or self:GetPos()):Unpack()
        end
        if self.MarnalAimAxisModel~=model or not self.MarnalAimAxisLocal or (self.MarnalAimAxisSamples or 0)<3 then
            local id=self:LookupAttachment("muzzle")
            if id==0 then id=self:LookupAttachment("muzzle_flash") end
            if id==0 then id=1 end
            self:UpdateWMBonePositions()
            self:InvalidateBoneCache() self:SetupBones()
            local at=self:GetAttachment(id)
            if not at then return end
            local direction=at.Ang[record.axis](at.Ang)*record.sign
            local _, localAngle = WorldToLocal(vector_origin, direction:Angle(), vector_origin, self:GetRenderAngles() or self:GetAngles())
            self.MarnalAimAxisLocal=localAngle:Forward()
            self.MarnalAimAxisModel=model
            self.MarnalAimAttachment=id
            if self.MarnalAimAxisSampleFrame~=FrameNumber() then
                self.MarnalAimAxisSamples=(self.MarnalAimAxisSamples or 0)+1
                self.MarnalAimAxisSampleFrame=FrameNumber()
            end
        end
        local lx, ly, lz = self.MarnalAimAxisLocal:Unpack()
        local dx, dy, dz = xx * lx + xy * ly + xz * lz, yx * lx + yy * ly + yz * lz, zx * lx + zy * ly + zz * lz
        local tx, ty, tz = owner:GetAimVector():Unpack()
        local dot = math.Clamp(dx * tx + dy * ty + dz * tz, -1, 1)
        local degrees = deg(math.acos(dot))
        if degrees>35 then return end -- Do not turn intentionally lowered/invalid poses upside down.
        local bone=owner:LookupBone("ValveBiped.Bip01_R_Finger12") or owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local matrix=bone and owner:GetBoneMatrix(bone)
        if not matrix then return end
        if degrees>.001 then
            local a, b, c, d, e, f, g, h, i = turnTowards(dx, dy, dz, tx, ty, tz, dot)
            if a then
                -- the weapon turns around the finger on the trigger
                local _, _, _, px, _, _, _, py, _, _, _, pz = matrix:Unpack()
                local rx, ry, rz = x - px, y - py, z - pz
                x, y, z = px + a * rx + b * ry + c * rz, py + d * rx + e * ry + f * rz, pz + g * rx + h * ry + i * rz
                xx, xy, xz, yx, yy, yz, zx, zy, zz = a * xx + b * yx + c * zx, a * xy + b * yy + c * zy, a * xz + b * yz + c * zz,
                    d * xx + e * yx + f * zx, d * xy + e * yy + f * zy, d * xz + e * yz + f * zz, g * xx + h * yx + i * zx, g * xy + h * yy + i * zy, g * xz + h * yz + i * zz
            end
        end
        local flat = sqrt(xx * xx + yx * yx)
        if flat > .001 then drawAng:SetUnpacked(deg(atan2(-zx, flat)), deg(atan2(yx, xx)), deg(atan2(zy, zz)))
        else drawAng:SetUnpacked(deg(atan2(-zx,flat)),deg(atan2(-xy,yy)),0) end
        drawPos:SetUnpacked(x,y,z)
        self:SetRenderAngles(drawAng) self:SetRenderOrigin(drawPos)
        self:InvalidateBoneCache()
        self.MarnalWorldAimFrame=FrameNumber()
        self.MarnalWorldAimCorrection=degrees
    end
end
hook.Add("PreRegisterSWEP","MarnalWorldAim",applyWeapon)
hook.Add("InitPostEntity","MarnalWorldAim",function()
    for cls in pairs(MARNAL_WORLD_AIM) do local swep=weapons.GetStored(cls) if swep then applyWeapon(swep,cls) end end
end)

