-- oink.industries
-- lua source: addons/marnal_armes/lua/tfa_tom/optics.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
if not CLIENT then return end
local function sightProgress(wep)
    -- Use the same prediction as TFA's viewmodel positioning. A replicated
    -- accessor alone can disagree with the view actually being drawn.
    local progress=wep.IronSightsProgressPredicted
    if not isnumber(progress) then progress=wep.GetIronSightsProgress and wep:GetIronSightsProgress() or 0 end
    return math.Clamp(progress,0,1)
end
local function lensWeapon(ent)
    if IsValid(ent) then
        local weapon=ent.TomLensWeapon or ent.tfa_gun_parent
        if IsValid(weapon) and weapon.IsTFAWeapon then return weapon end
        if ent.IsTFAWeapon then return ent end
        local owner=ent:GetOwner()
        if IsValid(owner) and owner.IsTFAWeapon then return owner end
    end
    local ply=LocalPlayer()
    return IsValid(ply) and ply:GetActiveWeapon() or nil
end
local hipTint=Vector(.07,.075,.085)
local lensTint=Vector()
local EMPTY={}
-- Material() resolves the name through the material system on every call.
-- These paths are fixed per weapon: resolve each one once per session.
local materialCache={}
local function cachedMaterial(path)
    local mat=materialCache[path]
    if not mat then
        mat=Material(MarnalPackChemins.Material(path))
        materialCache[path]=mat
    end
    return mat
end
local shadowMask
local function applyLens(mat,hip,progress)
    local aimed=progress>=.85
    local fade=aimed and 0 or (1-progress)^2
    mat:SetFloat("$alpha",hip and fade or (aimed and 1 or progress^2))
    if hip then
        -- Alpha does not extinguish every specular path in Source shaders.
        -- Set exact zero at ADS for reflection and phong as well.
        lensTint:Set(hipTint) lensTint:Mul(fade)
        mat:SetVector("$envmaptint",lensTint)
        mat:SetFloat("$phongboost",.6*fade)
    end
end
-- Re-register on refresh so already loaded material proxies receive the fix.
TFA_TOM_LENS_PROXY=2
matproxy.Add({name="TFA_TOM_LensAlpha",
    init=function(self,mat,values) self.hip=values.mode=="hip" end,
    bind=function(self,mat,ent)
        local weapon=lensWeapon(ent)
        applyLens(mat,self.hip,IsValid(weapon) and sightProgress(weapon) or 0)
    end})
SWEP.TomLensRevision=3
TFA_TOM_SCOPE_TARGETS_V3=TFA_TOM_SCOPE_TARGETS_V3 or {}
local targets=TFA_TOM_SCOPE_TARGETS_V3
local function scopeAimed(wep)
    return wep:GetIronSights() or sightProgress(wep)>=.85
end
local function targetFor(key)
    local size=math.Clamp(ScrH(),256,1024)
    local name=key.."_"..size
    if not targets[name] then targets[name]=GetRenderTarget("tom_tfa_scope_v3_"..name,size,size) end
    return targets[name],targets[name]:Width(),targets[name]:Height()
end
local function switchScope(wep,key,variant,aimed)
    local elements=wep:GetStatRawL("ViewModelElements")
    local element=elements and elements[key]
    if not element then return end
    local wanted=aimed and variant.ads or variant.hip
    if element.model==wanted and IsValid(element.curmodel) and element.curmodelname==wanted then return element.curmodel end
    local old=element.curmodel
    local state
    if IsValid(old) then
        state={sequence=old:GetSequence(),cycle=old:GetCycle(),rate=old:GetPlaybackRate(),skin=old:GetSkin(),body={},poses={},pos=old:GetPos(),ang=old:GetAngles(),parent=old:GetParent(),merge=old:IsEffectActive(EF_BONEMERGE)}
        for _,bg in ipairs(old:GetBodyGroups()) do state.body[bg.id]=old:GetBodygroup(bg.id) end
        for id=0,old:GetNumPoseParameters()-1 do
            local name=old:GetPoseParameterName(id) local lo,hi=old:GetPoseParameterRange(id)
            state.poses[name]=Lerp(old:GetPoseParameter(name),lo,hi)
        end
    end
    element.model=wanted
    wep:PrecacheElement(element,true)
    local model=element.curmodel
    if IsValid(model) and state then
        model:SetPos(state.pos) model:SetAngles(state.ang)
        if IsValid(state.parent) then model:SetParent(state.parent) end
        if state.merge then model:AddEffects(EF_BONEMERGE) model:AddEffects(EF_BONEMERGE_FASTCULL) end
        model:SetSequence(state.sequence) model:SetCycle(state.cycle) model:SetPlaybackRate(state.rate)
        model:SetSkin(state.skin)
        for id,value in pairs(state.body) do model:SetBodygroup(id,value) end
        for name,value in pairs(state.poses) do model:SetPoseParameter(name,value) end
        model:InvalidateBoneCache() model:SetupBones()
    end
    wep.SCKMaterialCached_V=wep.SCKMaterialCached_V or {} wep.SCKMaterialCached_V[key]=nil
    wep:ClearStatCacheL("ViewModelElements."..key)
    return model
end

-- Hoisted out of PreRender so xpcall does not allocate a closure every frame.
local ownScopeView={znear=.1,x=0,y=0,drawviewmodel=false,drawhud=false,dopostprocess=false,bloomtone=false,drawmonitors=false}
local function drawOwnScope(wep,key,variant,width,height)
    if not scopeAimed(wep) then return end
    local angles=EyeAngles()
    local elements=wep:GetStatRawL("ViewModelElements") local model=elements and elements[key] and elements[key].curmodel
    if IsValid(model) then
        local id=model:LookupAttachment("scope_origin") local origin=id>0 and model:GetAttachment(id)
        -- GetAttachment returns a fresh table each call, so its angle can be rotated in place.
        if origin then angles=origin.Ang angles:RotateAroundAxis(angles:Forward(),-90) end
    end
    local suffix=wep:GetStat("INS2_SightSuffix") local transform=suffix and wep:GetStat("ScopeAngleTransforms_"..suffix)
    if transform then
        angles:RotateAroundAxis(angles:Right(),transform.p) angles:RotateAroundAxis(angles:Up(),transform.y) angles:RotateAroundAxis(angles:Forward(),transform.r)
    end
    local fov=wep:GetStat("RTScopeFOV")
    if not isnumber(fov) or fov~=fov or fov<=0 then fov=70/(variant.zoom or 4)/2 end
    ownScopeView.origin=EyePos() ownScopeView.angles=angles
    ownScopeView.w=width ownScopeView.h=height ownScopeView.fov=math.Clamp(fov,1,120)
    render.RenderView(ownScopeView)
    cam.Start2D()
        surface.SetMaterial(cachedMaterial(variant.reticle)) surface.SetDrawColor(255,255,255,255)
        surface.DrawTexturedRect(0,0,width,height)
    cam.End2D()
    wep.TomScopeReticleFrame=FrameNumber()
end

-- These scopes own their image and reticle. Shared INS2 render targets or
-- material proxies cannot replace this texture with an old black target.
hook.Add("PreRender","TFA_TOM_OwnScopeV3",function()
    if targets.drawing then return end
    local ply=LocalPlayer() local wep=IsValid(ply) and ply:GetActiveWeapon()
    if not IsValid(wep) or not wep.TomScopeModels then return end
    local key=wep:GetStat("INS2_SightVElement") local variant=wep.TomScopeModels[key]
    if not variant then return end
    local rt,width,height=targetFor(key)
    targets.drawing=true
    local oldRT,oldDrawing=TFA.DrawingRenderTarget,TFA.RT_DRAWING
    local tone=render.GetToneMappingScaleLinear()
    local blend=render.GetBlend()
    local red,green,blue=render.GetColorModulation()
    TFA.DrawingRenderTarget=true TFA.RT_DRAWING=true
    render.PushRenderTarget(rt) render.Clear(0,0,0,255,true,true)
    local ok,err=xpcall(drawOwnScope,debug.traceback,wep,key,variant,width,height)
    render.PopRenderTarget()
    render.SetToneMappingScaleLinear(tone)
    render.SetBlend(blend) render.SetColorModulation(red,green,blue)
    TFA.DrawingRenderTarget=oldRT TFA.RT_DRAWING=oldDrawing targets.drawing=false
    wep.TomScopeRenderFrame=FrameNumber() wep.TomScopeTargetWidth=width wep.TomScopeTargetHeight=height
    wep.TomScopeRenderError=not ok and tostring(err) or nil
end)

-- Accessories otherwise sample world lighting at their animated model origin,
-- which can cross the floor when the player looks down. Share VM lighting.
function SWEP:ViewModelDrawn(vm,flags)
    local progress=sightProgress(self)
    local aimed=scopeAimed(self)
    self.TomLensExecutedRevision=3
    for key,layers in pairs(self.TomOpticLayers or EMPTY) do
        if self:GetStat("VElements."..key..".active") then
            local variant=self.TomScopeModels and self.TomScopeModels[key]
            local model=variant and switchScope(self,key,variant,aimed) or self:GetStat("VElements."..key..".curmodel")
            if IsValid(model) then model.TomLensWeapon=self end
            self.TomLensDrawMode=aimed and "ads" or "hip"
            self.TomLensDrawModel=IsValid(model) and model:GetModel() or "missing"
            self.TomLensDrawFrame=FrameNumber()
            for _,layer in ipairs(layers) do
                local material=cachedMaterial(aimed and layer.ads_material or layer.material)
                if layer.kind=="reflection" and not aimed then
                    applyLens(material,true,progress)
                elseif layer.kind=="reticle" and not aimed then
                    applyLens(material,false,progress)
                elseif layer.kind=="image" then
                    local texture=targetFor(key)
                    material:SetTexture("$basetexture",texture)
                end
            end
        end
    end
    render.SetLightingOrigin(EyePos())
    local light=render.ComputeLighting(EyePos())
    render.ResetModelLighting(light.x,light.y,light.z)
    local result=weapons.GetStored("tfa_gun_base").ViewModelDrawn(self,vm,flags)
    render.SuppressEngineLighting(false)
    render.ResetModelLighting(1,1,1)
    return result
end

-- Weapon-local renderer: the shared INS2 renderer mixes viewport width and
-- height for its eye-box mask, and its cached Euler offsets vary with pitch.
-- Keep the mask centred on the calibrated optical axis, including steep ADS.
local scopeView={x=0,y=0,drawviewmodel=false,drawhud=false,dopostprocess=false,bloomtone=false}
local function renderScope(wep,rt,w,h)
    local owner=wep:GetOwner()
    if not IsValid(owner) or not IsValid(wep.OwnerViewModel) then return end
    local base=TFA.Attachments.Atts.ins2_scope_base
    local origin=base:GetScopeOrigin(wep)
    if not origin then return end
    -- GetScopeOrigin returns a fresh attachment table; only Pos is read after this.
    local angles=origin.Ang
    local suffix=wep:GetStat("INS2_SightSuffix")
    local trans=suffix and wep:GetStat("ScopeAngleTransforms_"..suffix)
    if trans then
        angles:RotateAroundAxis(angles:Right(),trans.p)
        angles:RotateAroundAxis(angles:Up(),trans.y)
        angles:RotateAroundAxis(angles:Forward(),trans.r)
    end
    render.Clear(0,0,0,255,true,true)
    local key=wep:GetStat("INS2_SightVElement")
    local progress=(wep.TomOpticLayers or EMPTY)[key] and sightProgress(wep) or wep:GetIronSightsProgress()
    if progress>0.005 then
        scopeView.origin=origin.TracePos or origin.Pos scopeView.angles=angles scopeView.znear=origin.znear or 0.1
        scopeView.w=w scopeView.h=h scopeView.fov=wep:GetStat("RTScopeFOV")
        render.RenderView(scopeView)
    end
    shadowMask=shadowMask or Material("vgui/scope_shadowmask")
    cam.Start2D()
        surface.SetMaterial(shadowMask)
        surface.SetDrawColor(255,255,255,255)
        surface.DrawTexturedRect(-256,-256,w+512,h+512)
        surface.SetDrawColor(0,0,0,255*(1-math.Clamp(progress,0,1)))
        surface.DrawRect(0,0,w,h)
    cam.End2D()
end

function SWEP:CallAttFunc(name,...)
    if name=="RTCode" and self.TomScopeModels and self.TomScopeModels[self:GetStat("INS2_SightVElement")] then return end
    if name=="RTCode" and self:GetStat("INS2_SightSuffix") and not self.TomScopeOriginalQA then
        return renderScope(self,...)
    end
    return weapons.GetStored("tfa_gun_base").CallAttFunc(self,name,...)
end

