-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/ports.lua
local S=LP_Sono
function S.Socket(e,k,source)
    local id=source and source:EntIndex()
    local key=(e:GetModel() or ""):match("^models/lp_sonorisation/(.+)%.mdl$")
    local ports=S.Sockets[key]
    if ports then
        local group="input"
        if k==2 then group="power"
        elseif source then
            group=source.LPKind=="mic" and "mic" or S.IsAudio(source) and "audio" or "dmx"
        end
        local set=ports[group]
        if set then
            local port=set[1+(id or 0)%#set]
            return e:LocalToWorld(port[1]),e:LocalToWorld(port[1]+port[2]*4)
        end
    end
    local lo,hi=e:OBBMins(),e:OBBMaxs()
    local rack=e.LPKind=="desk"
    local x=rack and hi.x or lo.x
    local z=math.Clamp(hi.z*.48,1.3,18)
    local y=k==2 and -1.05 or 1.05
    if rack then
        z=hi.z-(e.LPProduct=="dmx" and 2.8 or 5.7)
        if S.Product(e).line=="compact" then z=hi.z-3.5 end
        y=id and ((id%13)-6)*hi.y*.115 or (k==1 and hi.y*.83 or -hi.y*.83)
    elseif e.LPKind=="ledwall" then x=-3 y=k==2 and -2.5 or 2.5 z=8
    elseif e.LPKind=="supply" then
        y=9-4*(id%3) z=7+6*(math.floor(id/3)%2)
    elseif e.LPKind=="head" then z=2.1
    elseif e.LPProduct=="voxhf" then z=1 y=k==2 and -4 or 4
    elseif e.LPKind=="mic" then z=.8 y=0 x=lo.x*.84 end
    local pos=e:LocalToWorld(Vector(x,y,math.max(.6,z)))
    return pos,pos+e:GetForward()*(rack and 4 or -3)
end
-- Le serveur calcule lui-même le connecteur visé.
function S.AimedPort(p,e)
    if e.LPKind=="rig" or e.LPKind=="supply" then return end
    local aim,eye=p:GetAimVector(),p:EyePos()
    local best,chosen,point=1.65^2
    for k=1,2 do
        if (k==1 and (e.LPKind~="desk" or e.LPProduct=="dmx")) or (k==2 and (e.LPKind~="mic" or e.LPProduct=="voxhf")) then
            local pos,out=S.Socket(e,k)
            local dist=(pos-eye):Dot(aim)
            if dist>0 and dist<=155 and (out-pos):Dot(aim)<0 then
                local delta=(eye+aim*dist):DistToSqr(pos)
                if delta<best then best,chosen,point=delta,k,pos end
            end
        end
    end
    return chosen,point
end

