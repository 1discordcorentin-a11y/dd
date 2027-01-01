-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_motion.lua
local S=LP_Sono
local enabled=CreateClientConVar("lp_sono_motion","1",true,false,"Mouvements de proximité et écrans LED",0,1)
function S.MotionEnabled() return enabled:GetBool() end
local function move(e,id,name,value)
    local bones=e.lpParts
    if not bones then bones={} e.lpParts=bones end
    local part=bones[id]
    if not part then
        local index=e:LookupBone(name)
        part={index=index,value=0}
        bones[id]=part
    end
    if not part.index then return end
    -- Une resynchronisation du modèle peut rétablir les os côté moteur.
    if math.abs(value-part.value)<.001 and math.abs(e:GetManipulateBonePosition(part.index).x-value)<.001 then return end
    part.value=value
    e:ManipulateBonePosition(part.index,Vector(value,0,0))
    return true
end
function S.MoveParts(e)
    local dmx=e.LPProduct=="dmx"
    if not dmx and not S.IsAudio(e) then return end
    local active=enabled:GetBool() and IsValid(LocalPlayer()) and LocalPlayer():EyePos():DistToSqr(e:GetPos())<320^2
    if not active and not e.lpMoving then return end
    local now=CurTime()
    if active and (e.lpMoveTime or 0)>now then return end
    e.lpMoving=active
    e.lpMoveTime=now+(dmx and .1 or .024)
    local change=false
    if dmx then
        local totals,counts={},{}
        if active then
            for _,light in ipairs(S.Devices[e] or {}) do
                if IsValid(light) and S.IsLight(light) and light:GetDesk()==e then
                    local i=light:GetBank()
                    totals[i]=(totals[i] or 0)+light:GetTrim()
                    counts[i]=(counts[i] or 0)+1
                end
            end
        end
        for i=1,8 do
            local level=active and (totals[i] or 0)/(counts[i] or 1) or 50
            if move(e,i,"fader"..i,level*.06-3) then change=true end
        end
    else
        local d=e:GetDesk()
        local bus=S.Audio[d]
        local displacement=0
        if active and bus and IsValid(d) and S.On(e) and S.On(d) and not e:GetMuted() then
            local z=e:GetSoundZone()
            if d["GetZoneMute"..z](d)==0 then
                local route=d["GetZoneRoute"..z](d)
                local peak=0
                for k,level in pairs(bus.levels) do
                    local state=bus[k]
                    if state and state.hold==0 and (route==1 or (route==2 and k=="A") or (route==3 and k=="B")) then
                        peak=math.max(peak,(state.bass or 0)*level)
                    end
                end
                local gain=peak*e:GetTrim()/100*d["GetZoneLevel"..z](d)/100
                if e.LPKind=="sub" then gain=gain*d:GetBass()/100 end
                displacement=math.min(1,gain*2.5)*math.sin(now*math.pi*19)*(e.LPKind=="sub" and .28 or .16)
            end
        end
        change=move(e,1,"cone",displacement)
    end
    if change then e:InvalidateBoneCache() end
end
local palette={}
function S.DrawWall(e)
    if not S.EffectsEnabled() then return end
    if not enabled:GetBool() or e:GetMuted() or not S.On(e) or e:GetTrim()==0 then return end
    local d=e:GetDesk()
    if not IsValid(d) or not S.On(d) or d:GetBlackout() or d:GetPower()==0 then return end
    local eye=EyePos()-e:GetPos()
    if eye:Dot(e:GetForward())<=0 or eye:LengthSqr()>1800^2 then return end
    local clock=S.Clock(d)
    local beat=S.ShowBeat(d,CurTime())
    local gain,hue=S.LightWallLevel(e,d,CurTime())
    if gain<=0 then return end
    local a=e:GetAngles()
    a:RotateAroundAxis(a:Up(),90)
    a:RotateAroundAxis(a:Forward(),90)
    local origin=e:LocalToWorld(Vector(2.32,0,20))
    local bands=eye:LengthSqr()>500^2 and 4 or 12
    local fixed=d:GetScene()=="Fixe"
    local width=396/bands
    local phase=origin:Dot(e:GetRight())/40
    local audio=S.Audio[clock]
    local reactive=d:GetReactive() and d:GetScene()~="Fixe"
    cam.Start3D2D(origin,a,.1)
    for i=0,bands-1 do
        local t=phase+i/bands
        local h=fixed and 396 or reactive and 396*S.WallBand(audio,i,bands) or 210+119*math.sin(4*t+beat*1.57)+60*math.cos(9*t-beat*3.14)
        local key=math.floor(hue+45*t+.5)%360
        local c=palette[key]
        if not c then c=HSVToColor(key,.82,1) palette[key]=c end
        surface.SetDrawColor(c.r*gain,c.g*gain,c.b*gain,255)
        surface.DrawRect(-198+i*width,198-h,width-2,h)
    end
    cam.End3D2D()
end

