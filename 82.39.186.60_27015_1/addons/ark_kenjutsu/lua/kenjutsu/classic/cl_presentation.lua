-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_presentation.lua
local K=ARK_KEN_CLASSIC
function K.BeginZoneCamera(p,center,life)
    if p~=LocalPlayer() then return end
    K.ZoneCamera={owner=p,center=center,yaw=p:EyeAngles().y,expires=CurTime()+math.min(life,8)}
end
function K.EndZoneCamera(p)
    if K.ZoneCamera and K.ZoneCamera.owner==p then K.ZoneCamera=nil end
end
function K.Camera(p,fov)
    local s=K.ZoneCamera
    if not s or s.owner~=p then return end
    if not K.TechniqueSelected(p) or CurTime()>=s.expires then K.ZoneCamera=nil;return end
    local focus=s.center+Vector(0,0,40)
    local desired=focus-Angle(0,s.yaw,0):Forward()*220+Vector(0,0,850)
    local tr=util.TraceHull({start=focus,endpos=desired,filter=p,
        mins=Vector(-8,-8,-8),maxs=Vector(8,8,8),mask=MASK_SOLID})
    if tr.StartSolid then return end
    local pos=tr.Hit and tr.HitPos+tr.HitNormal*8 or desired
    return {origin=pos,angles=(focus-pos):Angle(),fov=fov,drawviewer=true}
end
local root="slayn/arkaia/arkaia_ken_classic/"
local zoneSounds={blink="zone_blink.wav",contact="zone_slash.wav",final="zone_final.wav",release="zone_final.wav"}
K.CombatAudio={}
function K.CombatAudio.Zone(role,pos)
    local name=zoneSounds[role]
    -- recu pendant la connexion : LocalPlayer n'existe pas encore
    local lp=LocalPlayer()
    if name and IsValid(lp) and lp:EyePos():DistToSqr(pos)<1800^2 then sound.Play(root..name,pos,80,100,.8) end
end
function K.CombatAudio.BeginZone(_,pos)K.CombatAudio.Zone("blink",pos)end
function K.CombatAudio.EndZone()end
function K.CombatAudio.ActivateZone()return false end
function K.CombatAudio.Contact(pos)K.CombatAudio.Zone("contact",pos)end
hook.Add("PostCleanupMap","ArkaiaKenClassicCameraClear",function()K.ZoneCamera=nil end)

