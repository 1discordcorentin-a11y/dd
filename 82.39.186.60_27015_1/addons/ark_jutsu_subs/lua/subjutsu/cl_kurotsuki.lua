-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_kurotsuki.lua
local K=ARK_KUROTSUKI
local active,meshes={},{}
local path="slayn/arkaia/arkaia_rasengan_v2/"
local surfaceMat,blackMat=Material(path.."surface"),Material(path.."black")
local ribbonMat,haloMat=Material(path.."filament"),Material(path.."halo")
-- LE CARRE ROSE. `render.DrawSprite` dessine un carre face camera : ce qui le
-- rend invisible autour du halo, c'est le melange ADDITIF, ou le noir de la
-- texture ne s'ajoute a rien. Sans lui, le carre entier se voit — c'est ce que
-- voyaient les joueurs autour du lanceur.
--
-- On force donc le melange le temps des deux sprites, plutot que de dependre
-- du `.vmt` : le meme materiau sert ailleurs, et un fichier republie ne doit
-- pas pouvoir ramener le carre.
local function spriteAdditif(pos, taille, couleur)
    render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
    render.DrawSprite(pos, taille, taille, couleur)
    render.OverrideBlend(false)
end

local function sphere(inward)
    local obj = Mesh()
    mesh.Begin(obj, MATERIAL_TRIANGLES, 48 * 24 * 2)
    local function vertex(i,j)
        local lat, lon = i/24*math.pi, j/48*math.pi*2
        local p = Vector(math.sin(lat)*math.cos(lon),math.sin(lat)*math.sin(lon),math.cos(lat))
        mesh.Position(p)
        mesh.Normal(p)
        mesh.TexCoord(0,j/48,i/24)
        local light = inward and 255 or math.floor(170 + 85 * (.5 + .5*p.z))
        mesh.Color(light,light,light,255)
        mesh.AdvanceVertex()
    end
    for i=0,23 do for j=0,47 do
        if not inward then
            vertex(i,j); vertex(i,j+1); vertex(i+1,j+1)
            vertex(i,j); vertex(i+1,j+1); vertex(i+1,j)
        else
            vertex(i,j); vertex(i+1,j+1); vertex(i,j+1)
            vertex(i,j); vertex(i+1,j); vertex(i+1,j+1)
        end
    end end
    mesh.End()
    return obj
end
local function ribbons(group)
    local obj=Mesh()
    mesh.Begin(obj,MATERIAL_TRIANGLES,16*72*2)
    local function vertex(t,side,k)
        local fine=k>3
        local phase=(fine and (k-3)*2.399+1.05 or k*2.1)+group
        local angle=t*math.pi*(fine and 2.2 or 1.45)+phase
        local inclination=fine and (.42+.14*(k%6)) or .66
        local frequency=fine and (.9+.15*(k%4)) or 1.35
        local lat=inclination*math.sin(angle*frequency+phase)
        local width=(fine and .042 or .072)*(math.sin(t*math.pi)^.65)
        lat=lat+side*width
        local radius=(fine and 1.035 or 1.07)+(fine and .12 or .23)*math.sin(t*math.pi)^.7+.02*math.sin(angle*4+phase)
        mesh.Position(Vector(radius*math.cos(lat)*math.cos(angle),radius*math.cos(lat)*math.sin(angle),radius*math.sin(lat)))
        mesh.TexCoord(0,t,side*.5+.5)
        mesh.Color(255,255,255,math.floor(210*math.sin(t*math.pi)^.35))
        mesh.AdvanceVertex()
    end
    for k=1,16 do for i=0,71 do
        local a,b=i/72,(i+1)/72
        vertex(a,-1,k);vertex(b,-1,k);vertex(b,1,k)
        vertex(a,-1,k);vertex(b,1,k);vertex(a,1,k)
    end end
    mesh.End()
    return obj
end
local function prepare()
    if meshes.core then return end
    meshes.core=sphere(false)
    meshes.outline=sphere(true)
    meshes.ribbon1=ribbons(0)
    meshes.ribbon2=ribbons(1.8)
end
local function stopElectric(d)
    for i,fx in pairs(d.electric) do
        if fx:IsValid() then fx:StopEmissionAndDestroyImmediately() end
        d.electric[i]=nil
    end
end
--- Ce joueur charge-t-il sa sphere (saut ou charge, avant le jet) ?
--- Lu par la camera (ark_core, cl_ark_camera) pour reculer hors de la boule.
function K.LanceurCharge(ply)
    if not next(active) then return false end
    for ent,d in pairs(active) do
        if d.phase and d.phase<=K.CHARGE and IsValid(ent) and ent:GetOwner()==ply then return true end
    end
    return false
end
function K.RemoveVisual(ent)
    local d=active[ent]
    if not d then return end
    for _,snd in ipairs(d.sounds) do snd:Stop() end
    stopElectric(d)
    if d.burst and d.burst:IsValid() then d.burst:StopEmissionAndDestroyImmediately() end
    active[ent]=nil
end
local function dataFor(ent)
    local d=active[ent]
    if d then return d end
    local cfg=K.Config(1)
    if not cfg then return end
    d={cfg=cfg,electric={},electricPos={},wave={},streaks={},sounds={},pos=Vector(),angle=Angle(),scale=Vector(),matrix=Matrix(),
        beamA=Vector(),beamB=Vector(),color=Color(cfg.impact_color.r,cfg.impact_color.g,cfg.impact_color.b)}
    for i=1,cfg.electric_count do d.electricPos[i]=Vector() end
    for i=0,96 do local a=i*math.pi/48;d.wave[i+1]=Vector(math.cos(a),math.sin(a),0) end
    for i=1,32 do
        local z=1-2*(i-.5)/32;local a=i*2.39996;local q=math.sqrt(1-z*z)
        d.streaks[i]=Vector(q*math.cos(a),q*math.sin(a),z)
    end
    local bounds=cfg.wave_radius+cfg.sphere_radius
    ent:SetRenderBounds(Vector(-bounds,-bounds,-bounds),Vector(bounds,bounds,bounds))
    active[ent]=d
    prepare()
    return d
end
function K.Update(ent)
    local owner=ent:GetOwner()
    local now=CurTime()
    local deadline=ent:GetNWFloat("ArkKuroEnd",0)
    if deadline<=now or not IsValid(owner) or not owner:Alive() or ent:IsDormant() then
        K.RemoveVisual(ent);return
    end
    local d=dataFor(ent)
    if not d then return end
    local cfg=d.cfg
    d.pos:Set(ent:GetPos())
    local visible=EyePos():DistToSqr(d.pos)<=cfg.visual_distance*cfg.visual_distance
    local phase=ent:GetNWInt("ArkKuroPhase",K.JUMP)
    local at=ent:GetNWFloat("ArkKuroPhaseAt",now)
    local age=now-at
    if d.phase~=phase then
        d.phase=phase;d.phaseAt=at;d.burstStarted=false
        if visible and age>=0 and age<=cfg.sound_catchup_window then
            local snd=phase==K.CHARGE and cfg.sound_charge or phase==K.FLIGHT and cfg.sound_throw
                or phase==K.GROUND and cfg.sound_contact or phase==K.BURST and cfg.sound_explosion
            if snd then
                local patch=CreateSound(ent,snd)
                if patch then
                    d.sounds[#d.sounds+1]=patch
                    patch:SetSoundLevel(phase>=K.GROUND and cfg.impact_sound_level or cfg.sound_level)
                    patch:PlayEx(cfg.sound_volume,cfg.sound_pitch)
                end
            end
        end
    end
    d.visible=visible and phase~=K.JUMP
    local growth=math.Clamp((now-ent:GetNWFloat("ArkKuroStart",now))/cfg.charge_duration,0,1)
    d.energy=phase==K.BURST and math.Clamp(1-age/cfg.dissipate_duration,0,1) or 1
    d.radius=phase==K.BURST and cfg.sphere_radius*d.energy^cfg.shrink_power
        or cfg.initial_radius+(cfg.sphere_radius-cfg.initial_radius)*(growth*growth*(3-2*growth))
    if not d.visible then
        stopElectric(d)
        if d.burst and d.burst:IsValid() then d.burst:StopEmissionAndDestroyImmediately();d.burst=nil end
        return
    end
    local stage=d.radius<cfg.electric_small_radius and cfg.fx_small
        or d.radius<cfg.electric_medium_radius and cfg.fx_medium or cfg.fx_large
    if d.stage~=stage then stopElectric(d);d.stage=stage end
    local count=math.ceil(cfg.electric_count*d.energy)
    for i=count+1,cfg.electric_count do
        local fx=d.electric[i]
        if fx and fx:IsValid() then fx:StopEmissionAndDestroyImmediately() end
        d.electric[i]=nil
    end
    local spin=now-ent:GetNWFloat("ArkKuroStart",now)+(phase>=K.GROUND and age*cfg.ground_spin_multiplier or 0)
    for i=1,count do
        local z=1-2*(i-.5)/cfg.electric_count
        local a=i*2.39996+spin*cfg.electric_speed
        local q=math.sqrt(1-z*z);local radius=d.radius*cfg.electric_offset
        local pos=d.electricPos[i]
        pos:SetUnpacked(d.pos.x+q*math.cos(a)*radius,d.pos.y+q*math.sin(a)*radius,d.pos.z+z*radius)
        local fx=d.electric[i]
        if not fx or not fx:IsValid() then
            d.electric[i]=CreateParticleSystemNoEntity(stage,pos,angle_zero)
        else fx:SetControlPoint(0,pos) end
    end
    if phase==K.BURST and not d.burstStarted then
        d.burstStarted=true
        if age<=cfg.sound_catchup_window then d.burst=CreateParticleSystemNoEntity(cfg.fx_burst,d.pos,angle_zero) end
    end
end
local function drawMesh(d,obj,mat,radius,pitch,yaw,roll)
    d.angle.p=pitch;d.angle.y=yaw;d.angle.r=roll
    d.scale:SetUnpacked(radius,radius,radius)
    d.matrix:Identity();d.matrix:SetTranslation(d.pos);d.matrix:SetAngles(d.angle);d.matrix:SetScale(d.scale)
    render.SetMaterial(mat);cam.PushModelMatrix(d.matrix);obj:Draw();cam.PopModelMatrix()
end
function K.Draw(ent)
    local d=active[ent]
    if not d or not d.visible then return end
    local cfg,now=d.cfg,CurTime()
    local t=now-ent:GetNWFloat("ArkKuroStart",now)
    local age=now-d.phaseAt
    local spin=t+(d.phase>=K.GROUND and age*cfg.ground_spin_multiplier or 0)
    local radius=d.radius*(1+cfg.pulse_amplitude*math.sin(t*cfg.pulse_speed))
    if radius>0 then
        drawMesh(d,meshes.outline,blackMat,radius*cfg.outline_scale,0,0,0)
        drawMesh(d,meshes.core,surfaceMat,radius,cfg.core_pitch,spin*cfg.core_spin,cfg.core_roll)
        drawMesh(d,meshes.ribbon1,ribbonMat,radius,cfg.ribbon_pitch,spin*cfg.ribbon_spin,spin*cfg.ribbon_roll)
        drawMesh(d,meshes.ribbon2,ribbonMat,radius,cfg.ribbon2_pitch,spin*cfg.ribbon2_spin,cfg.ribbon2_roll)
        render.SetMaterial(haloMat);spriteAdditif(d.pos,radius*cfg.halo_scale,cfg.halo_color)
    end
    if d.phase~=K.BURST then return end
    local f=math.Clamp(age/cfg.burst_duration,0,1)
    d.color.a=255*(1-f)^2
    render.SetMaterial(haloMat)
    local flash=cfg.flash_radius*math.max(0,1-age/cfg.flash_duration)
    if flash>0 then spriteAdditif(d.pos,flash,d.color) end
    local wave=cfg.wave_start+cfg.wave_radius*f^cfg.wave_power
    for i=1,#d.wave-1 do
        d.beamA:Set(d.wave[i]);d.beamA:Mul(wave);d.beamA:Add(d.pos)
        d.beamB:Set(d.wave[i+1]);d.beamB:Mul(wave);d.beamB:Add(d.pos)
        render.DrawBeam(d.beamA,d.beamB,cfg.wave_width*(1-f),0,1,d.color)
    end
    local distance=(cfg.streak_start+cfg.streak_length*f^cfg.wave_power)*cfg.burst_scale
    for _,direction in ipairs(d.streaks) do
        d.beamA:Set(direction);d.beamA:Mul(distance*cfg.streak_inner);d.beamA:Add(d.pos)
        d.beamB:Set(direction);d.beamB:Mul(distance);d.beamB:Add(d.pos)
        render.DrawBeam(d.beamA,d.beamB,cfg.streak_width*cfg.burst_scale*(1-f),0,1,d.color)
    end
end
local colorModify={ ["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
    ["$pp_colour_brightness"]=0,["$pp_colour_contrast"]=1,["$pp_colour_colour"]=1,
    ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0 }
hook.Add("RenderScreenspaceEffects","ArkKuroSaturation",function()
    if not next(active) then return end
    local now,eye=CurTime(),EyePos()
    local strongest,cfg,burst=0,nil,false
    for ent,d in pairs(active) do
        if IsValid(ent) and d.visible and d.phase>=K.GROUND and eye:DistToSqr(d.pos)<=d.cfg.screen_radius*d.cfg.screen_radius then
            local isBurst=d.phase==K.BURST
            local duration=isBurst and d.cfg.screen_explosion_duration or d.cfg.screen_contact_duration
            local age=now-d.phaseAt
            if age>=0 and age<duration then
                local strength=isBurst and (1-age/duration)^2 or math.min(age/d.cfg.screen_rise,1)*d.cfg.screen_contact_strength
                if strength>strongest then strongest=strength;cfg=d.cfg;burst=isBurst end
            end
        end
    end
    if not cfg then return end
    colorModify["$pp_colour_addr"]=cfg.screen_red*strongest
    colorModify["$pp_colour_addb"]=cfg.screen_blue*strongest
    colorModify["$pp_colour_brightness"]=(burst and cfg.screen_burst_brightness or cfg.screen_contact_brightness)*strongest
    colorModify["$pp_colour_contrast"]=1+cfg.screen_contrast*strongest
    colorModify["$pp_colour_colour"]=1+cfg.screen_colour*strongest
    colorModify["$pp_colour_mulr"]=cfg.screen_mul_red*strongest
    colorModify["$pp_colour_mulb"]=cfg.screen_mul_blue*strongest
    DrawColorModify(colorModify)
end)
local function cleanup()
    for ent in pairs(active) do K.RemoveVisual(ent) end
    for _,obj in pairs(meshes) do obj:Destroy() end
    meshes={}
end
hook.Add("PreCleanupMap","ArkKuroVisualCleanup",cleanup)
hook.Add("ShutDown","ArkKuroVisualCleanup",cleanup)

