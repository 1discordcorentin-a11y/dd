-- oink.industries
-- lua source: addons/marnal_lanceurs_fr/lua/weapons/marnal_rpg26.lua
if SERVER then AddCSLuaFile() end
SWEP.Base = "tfa_gun_base"
SWEP.Gun = "marnal_rpg26"
SWEP.Author = "Shtormer, Shermann Wolf"
SWEP.PrintName = "RPG-26"
SWEP.Category = "Armes russes"
SWEP.SubCategory = "Lance-roquettes"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.HoldType = "rpg"
SWEP.UseHands = true -- mains du personnage ; celles du modèle sont cachées plus bas
SWEP.ViewModel = "models/marnal/v_rpg26.mdl"
SWEP.WorldModel = "models/marnal/w_rpg26.mdl"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ShowWorldModel = true
SWEP.Offset = {
    Pos = {Up=-2.5, Right=1.1, Forward=8.295},
    Ang = {Up=-1.043, Right=0, Forward=180}, Scale=1
}
SWEP.IronSightsPos = Vector(-2,-1,-1)
SWEP.IronSightsAng = Vector(0.65,-0.02,0)
SWEP.RunSightsPos = Vector(0,-5,0)
SWEP.RunSightsAng = Vector(20,0,0)
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_LUA
SWEP.Secondary.IronFOV = 54
SWEP.DrawCrosshair = false
SWEP.FiresUnderwater = false
SWEP.DisableChambering = true
SWEP.Primary.Sound = Sound("marnal/at4/at4_fp.wav")
SWEP.Primary.Automatic = false
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.NumShots = 1
SWEP.Primary.Ammo = "RPG_Round"
SWEP.Primary.RPM = 30
SWEP.Primary.Damage = 240
SWEP.Primary.Spread = .005
SWEP.Primary.IronAccuracy = .005
SWEP.ProjectileEntity = "tfa_exp_contact"
SWEP.ProjectileVelocity = 8000
SWEP.ProjectileModel = "models/marnal/armes/weapons/tfa_ins/w_rpg7_projectile.mdl"
-- Tube a usage unique. Le tube vide reste en main jusqu'au lacher ; l'armurerie donne le second a l'echange.
local TIME = MARNAL_TUBE.Times.marnal_rpg26
local function base() return weapons.GetStored("tfa_gun_base") end
function SWEP:Reload() return false end
function SWEP:Deploy()
    if self.MarnalSpent then return false end
    self.MarnalReady = CurTime()+TIME.ready
    local ok = base().Deploy(self)
    self:SetNextPrimaryFire(math.max(self:GetNextPrimaryFire(),self.MarnalReady))
    return ok
end
function SWEP:ChooseDrawAnim()
    self:SetLastDeployAnim(CurTime())
    self.LastDeployAnim = CurTime()
    return MARNAL_TUBE.Ready(self,"first_draw",0.11,4.17)
end
function SWEP:CanPrimaryAttack()
    if self.MarnalSpent or self:GetNW2Bool("MRP.TubeSpent",false) or self:Clip1() < 1 or CurTime() < (self.MarnalReady or 0) then return false end
    return base().CanPrimaryAttack(self)
end
function SWEP:Holster(target)
    if CLIENT then self:MarnalFreeView() end
    if self.MarnalSpent or self:GetNW2Bool("MRP.TubeSpent",false) then return CLIENT or self.MarnalMayLeave == true end
    return base().Holster(self,target)
end
local function animate(w,owner)
    w.MarnalThrowStart = CurTime()
    timer.Simple(TIME.lower,function()
        if not IsValid(w) or not IsValid(owner) or owner:GetActiveWeapon() ~= w then return end
        w:SetIronSightsRaw(false)
        w:SetNextIdleAnim(CurTime()+TIME.swap+1)
    end)
end
if CLIENT then
    -- Le modèle a ses propres bras (gants Nomex, montre, manches) : cachés le temps de son dessin, puis rendus,
    -- car le modèle de vue est partagé avec toutes les autres armes.
    local HIDDEN = "engine/occlusionproxy"
    local function showArms(w,vm)
        w.MarnalArmsHidden = nil
        if not IsValid(vm) then return end
        for slot = 1, 11 do
            vm:SetSubMaterial(slot,"") -- sans relire : GetSubMaterial rend une valeur vide ici
        end
    end
    -- Le squelette de vue a une main plus petite que les mains du jeu, et des phalanges encore plus courtes.
    -- Bras et épaisseur à SCALE ; doigts posés sur les articulations de l'animation, chacun à la longueur voulue.
    -- Rotations de l'animation inchangées.
    local SCALE = 0.6
    local SIDES = {"ValveBiped.Bip01_R_","ValveBiped.Bip01_L_"}
    local rigs = {}
    local function rigOf(model)
        if rigs[model] then return rigs[model] end
        local e = ClientsideModel(model,RENDERGROUP_OPAQUE)
        if not IsValid(e) then return end
        e:SetNoDraw(true)
        e:SetupBones()
        local rig, shared = {}, {}
        for _, side in ipairs(SIDES) do
            local upper, fore, hand = e:LookupBone(side.."UpperArm"), e:LookupBone(side.."Forearm"), e:LookupBone(side.."Hand")
            local a, b, c = upper and e:GetBoneMatrix(upper), fore and e:GetBoneMatrix(fore), hand and e:GetBoneMatrix(hand)
            if not a or not b or not c then e:Remove() return end
            local part = {upper=upper,fore=fore,hand=hand,rest={},lengths={},above={},
                foreOffset=a:GetInverseTR()*b:GetTranslation(), handOffset=b:GetInverseTR()*c:GetTranslation()}
            local known = {[upper]=true,[fore]=true,[hand]=true}
            for id = 0, e:GetBoneCount()-1 do
                local parent = e:GetBoneParent(id)
                local m, p = e:GetBoneMatrix(id), known[parent] and e:GetBoneMatrix(parent)
                if m and p and not known[id] then
                    known[id] = true
                    local name, offset = e:GetBoneName(id), p:GetInverseTR()*m:GetTranslation()
                    local finger = string.find(name,"_Finger",1,true) ~= nil
                    part.rest[#part.rest+1] = {id=id,parent=parent,offset=offset,finger=finger}
                    -- Longueur au repos : de la main au majeur, puis de phalange en phalange.
                    if finger and (parent ~= hand or name == side.."Finger2") and offset:Length() > 0.1 then
                        part.lengths[#part.lengths+1] = {from=parent,to=id,rest=offset:Length()}
                    end
                end
            end
            -- Clavicule et haut du dos : absents du squelette de vue, mais des manches y sont accrochées (GIGN).
            -- Ils suivent le bras, sinon la manche s'étire à travers l'écran.
            local up = e:GetBoneParent(upper)
            while up and up >= 0 do
                local m = e:GetBoneMatrix(up)
                if not m then break end
                if not shared[up] then
                    shared[up] = true
                    local rel = a:GetInverseTR()*m
                    part.above[#part.above+1] = {id=up,offset=rel:GetTranslation(),turn=rel:GetAngles()}
                end
                up = e:GetBoneParent(up)
            end
            rig[#rig+1] = part
        end
        e:Remove()
        rigs[model] = rig
        return rig
    end
    local function place(origin,angles)
        local m = Matrix()
        m:SetTranslation(origin) m:SetAngles(angles)
        return m
    end
    local function follow(w)
        return function(hands)
            if not IsValid(w) or w.MarnalHands ~= hands or w.MarnalHandsFrame ~= FrameNumber() then return end
            local rig, vm = rigs[hands:GetModel()], hands:GetParent()
            if not rig or not IsValid(vm) or vm ~= w.MarnalHandsParent then return end
            for _, part in ipairs(rig) do
                local upper, fore, hand = hands:GetBoneMatrix(part.upper), hands:GetBoneMatrix(part.fore), hands:GetBoneMatrix(part.hand)
                if upper and fore and hand then
                    local new = {[part.hand]=place(hand:GetTranslation(),hand:GetAngles())}
                    local f = place(vector_origin,fore:GetAngles())
                    f:SetTranslation(hand:GetTranslation()-f*(part.handOffset*SCALE))
                    local u = place(vector_origin,upper:GetAngles())
                    u:SetTranslation(f:GetTranslation()-u*(part.foreOffset*SCALE))
                    new[part.fore], new[part.upper] = f, u
                    for _, bone in ipairs(part.rest) do
                        local m, parent = hands:GetBoneMatrix(bone.id), new[bone.parent]
                        if m and parent then
                            new[bone.id] = place(bone.finger and m:GetTranslation() or parent*(bone.offset*SCALE),m:GetAngles())
                        end
                    end
                    for _, bone in ipairs(part.above) do
                        new[bone.id] = place(u*(bone.offset*SCALE),(place(vector_origin,upper:GetAngles())*place(vector_origin,bone.turn)):GetAngles())
                    end
                    local long = {}
                    for _, l in ipairs(part.lengths) do
                        if new[l.from] and new[l.to] then
                            long[l.from] = math.Clamp(new[l.from]:GetTranslation():Distance(new[l.to]:GetTranslation())/l.rest,0.3,1)
                        end
                    end
                    for id, m in pairs(new) do
                        m:Scale(Vector(long[id] or SCALE,SCALE,SCALE))
                        hands:SetBoneMatrix(id,m)
                    end
                end
            end
        end
    end
    local function freeHands(w)
        local hands, id = w.MarnalHands, w.MarnalHandsCallback
        w.MarnalHands, w.MarnalHandsCallback = nil, nil
        if id and IsValid(hands) then
            hands:RemoveCallback("BuildBonePositions",id)
            hands:InvalidateBoneCache()
        end
    end
    function SWEP:MarnalFreeView()
        local owner = self:GetOwner()
        local vm = self.MarnalHandsParent
        if not IsValid(vm) and IsValid(owner) and owner.GetViewModel then vm = owner:GetViewModel() end
        if self.MarnalArmsHidden then showArms(self,vm) end
        freeHands(self)
    end
    function SWEP:PreDrawViewModel(vm,wep,ply,flags)
        local BaseClass = base()
        local stop = BaseClass.PreDrawViewModel(self,vm,wep,ply,flags)
        if stop or not IsValid(vm) then return stop end
        local hands = IsValid(ply) and ply:GetHands()
        -- Sans mains de personnage, celles du modèle restent : jamais d'arme tenue par personne.
        if not IsValid(hands) or not rigOf(hands:GetModel()) then return stop end
        self.MarnalArmsHidden = true
        for slot = 1, 11 do vm:SetSubMaterial(slot,HIDDEN) end
        if self.MarnalHands ~= hands then
            freeHands(self)
            self.MarnalHands = hands
            self.MarnalHandsCallback = hands:AddCallback("BuildBonePositions",follow(self))
        end
        self.MarnalHandsParent, self.MarnalHandsFrame = vm, FrameNumber()
        hands:InvalidateBoneCache()
        return stop
    end
    function SWEP:PostDrawViewModel(vm)
        if self.MarnalArmsHidden then showArms(self,vm) end
    end
    function SWEP:OnRemove()
        self:MarnalFreeView()
        return base().OnRemove(self)
    end
    function SWEP:OnDrop()
        self:MarnalFreeView()
        return base().OnDrop(self)
    end
    function SWEP:DrawWorldModel() MARNAL_TUBE.DrawWorldModel(self,base().DrawWorldModel) end
    function SWEP:TubeThrow() animate(self,self:GetOwner()) end
    -- Le tube vide sort par le bas a droite, le second entre par la droite de l'epaule.
    function SWEP:GetViewModelPosition(pos,ang)
        local p, a = base().GetViewModelPosition(self,pos,ang)
        if not p or not a then return pos, ang end
        local t = self.MarnalThrowStart and math.Clamp((CurTime()-self.MarnalThrowStart-TIME.lower)/(TIME.release-TIME.lower),0,1) or 0
        t = t*t
        if t > 0 then
            p = p+ang:Right()*7*t-ang:Up()*13*t-ang:Forward()*3*t
            a:RotateAroundAxis(ang:Right(),-24*t)
            a:RotateAroundAxis(ang:Forward(),22*t)
        end
        return p, a
    end
end
-- Appele par l'armurerie juste avant de donner le second tube, ou par le tube lui-meme.
function SWEP:MarnalLeave()
    if self.MarnalGone then return end
    self.MarnalGone, self.MarnalMayLeave = true, true
    local owner = self:GetOwner()
    if IsValid(owner) and owner:IsPlayer() and owner:GetWeapon(self:GetClass()) == self then owner:StripWeapon(self:GetClass())
    else self:Remove() end
end
-- TFA appelle ceci quand la roquette existe et a recu sa vitesse.
local tubeHit = SERVER and include("marnal_mrp/sv_vehicle_hits.lua").tube
function SWEP:PostSpawnProjectile(projectile)
    if not SERVER or self.MarnalSpent then return end
    tubeHit(projectile)
    local owner = self:GetOwner()
    self.MarnalSpent = true
    self:SetNW2Bool("MRP.TubeSpent",true)
    self:SetNextPrimaryFire(CurTime()+60)
    self:SetClip1(0)
    if not IsValid(owner) then return end
    self:CallOnClient("TubeThrow","")
    animate(self,owner)
    timer.Simple(TIME.release,function()
        if not IsValid(self) or not IsValid(owner) or not owner:Alive() or owner:GetActiveWeapon() ~= self then return end
        self:EmitSound("marnal/at4_uc/toss.wav",65,100,0.75)
        MARNAL_TUBE.Release(self,owner)
    end)
    -- Sans second tube, ou si l'armurerie a renonce : mains libres.
    timer.Simple(TIME.swap+0.1,function()
        if not IsValid(self) or self.MarnalGone then return end
        local held = IsValid(owner) and owner:GetActiveWeapon() == self
        self:MarnalLeave()
        if held and owner:Alive() and owner:HasWeapon("mrp_hands") then owner:SelectWeapon("mrp_hands") end
    end)
end

