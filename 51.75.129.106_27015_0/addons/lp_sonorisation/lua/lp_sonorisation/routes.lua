-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/routes.lua
local S=LP_Sono
S.RouteMax=12
S.RouteKeys={"lp_cable_signal","lp_cable_power"}
function S.RouteTarget(e,k)
    if k==2 then return e:GetSupply() end
    if e.LPKind~="desk" then return e:GetDesk() end
    if e.LPProduct=="dmx" then return e:GetClockDesk() end
end
function S.RouteLimit(e,d,k)
    return (k==2 or e.LPKind=="desk") and S.Stage.cable or S.Product(d).reach
end
-- 16 caractères par attache, coordonnées au huitième d'unité.
-- Dernier chiffre : 0 suspendu, 1 au sol, 2 tendu le long d'une structure.
local function quant(n) return math.floor(n*8+.5)+262144 end
function S.EncodeRoute(points)
    local t={}
    for i,a in ipairs(points) do
        local p=a.pos
        t[i]=string.format("%05x%05x%05x%d",quant(p.x),quant(p.y),quant(p.z),a.taut and 2 or a.floor and 1 or 0)
    end
    return table.concat(t)
end
function S.DecodeRoute(data)
    if type(data)~="string" or #data>16*S.RouteMax or #data%16~=0 or data:find("[^0-9a-f]") then return end
    local points={}
    local function read(i) return (tonumber(data:sub(i,i+4),16)-262144)/8 end
    for i=1,#data,16 do
        local tag=data:sub(i+15,i+15)
        local pos=Vector(read(i),read(i+5),read(i+10))
        if (tag~="0" and tag~="1" and tag~="2") or math.max(math.abs(pos.x),math.abs(pos.y),math.abs(pos.z))>32767 then return end
        points[#points+1]={pos=pos,floor=tag=="1",taut=tag=="2"}
    end
    return points
end
function S.RouteLength(e,d,points)
    local p,total=e:GetPos(),0
    for _,a in ipairs(points) do total=total+p:Distance(a.pos) p=a.pos end
    return total+p:Distance(d:GetPos())
end
local cableFloors={
    podium=true,steps=true,deck_160=true,rampe_20=true,passage_cable=true,
    xs_plateau=true,xs_marche=true,s_plateau=true,s_marches=true,m_plateau=true,m_escalier=true,m_cabine=true,
    l_plateau=true,l_aile_gauche=true,l_aile_droite=true,l_escalier=true,l_rampe=true,
    xl_plateau=true,xl_escalier=true,xl_rampe=true,
    xxl_plateau=true,xxl_praticable=true,xxl_passerelle=true,xxl_regie=true,xxl_escalier=true
}
function S.IsCableFloor(e)
    return e.LPKind=="rig" and cableFloors[e.LPProduct]==true
end
function S.RouteAnchor(tr)
    if not tr.Hit or tr.HitSky or tr.StartSolid or tr.HitNoDraw then return end
    if not tr.HitWorld and (not IsValid(tr.Entity)) then return end
    local floor=tr.HitNormal.z>.68
    if not tr.HitWorld then
        local e=tr.Entity
        if e:IsPlayer() or e:IsNPC() or e:IsVehicle() or (e.LPDevice and not (floor and S.IsCableFloor(e))) then return end
    end
    return {pos=tr.HitPos+tr.HitNormal*(floor and .62 or .72),floor=floor}
end

