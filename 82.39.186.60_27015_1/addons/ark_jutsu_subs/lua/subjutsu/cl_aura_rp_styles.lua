-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_aura_rp_styles.lua
-- Pression de chakra (sub_aura_rp) : les quatre ornements animes (orage, sakura, cendre, aurore). Prototype de Toshi (v35), 19/12/2026.
-- Ces éléments sont placés autour du joueur dans le monde, avec le test
-- de profondeur du décor. Les quatre teintes simples n'empruntent pas ce chemin.
local A=ARK_AURA_RP
local sin,cos,pi=math.sin,math.cos,math.pi
local Z=Vector(0,0,1)
local function mat(n,add)
    return CreateMaterial("ArkAuraRP_"..n.."_1","UnlitGeneric",{
        ["$basetexture"]="ark_aura_rp/"..n,["$translucent"]="1",["$vertexcolor"]="1",
        ["$vertexalpha"]="1",["$ignorez"]="0",["$nocull"]="1",["$additive"]=add and "1" or "0"})
end
local arc,petale,etoile,feu=mat("arc",true),mat("fleur",false),mat("astre",true),mat("feu",true)
local function h(s) return (sin(s*75.143+17.27)*17312.841)%1 end
local function c(r,g,b,a) return Color(r,g,b,math.Clamp(math.floor(a+.5),0,255)) end
local function cyl(origine,angle,rayon,z)
    return origine+Vector(cos(angle)*rayon,sin(angle)*rayon,z)
end

local function trait(points,w,teinte)
    local n=#points
    render.StartBeam(n)
    for k=1,n do
        local u=(k-1)/(n-1)
        render.AddBeam(points[k],w*(.15+.85*sin(u*pi)^.5),u,teinte)
    end
    render.EndBeam()
end
local function fulgure(p,w,force)
    trait(p,w*4.8,c(20,86,255,109*force))
    trait(p,w*1.83,c(20,202,255,202*force))
    trait(p,w,c(211,250,255,248*force))
end
local function orage(o,t,e,p,g)
    render.SetMaterial(arc)
    for k=0,3 do
        local u=t*(3.25+.51*h(g+k))+k*.64
        local phase=u%1
        local s=math.floor(u)*17.1+g+12.33*k
        local force=math.min(1,phase*9)*math.min(1,(1-phase)*3)*e*(.47+.56*p)
        if force>.04 and (k==0 or k==1 or h(s)>.44 or p>.77) then
            local angle=k*1.57+t*2.83+h(s+7)*1.41
            local depart=3+27*h(s+91)
            local longueur=32+37*h(s+54)+12*p
            local points={}
            for i=0,16 do
                local a=i/16
                local rayon=13+(13+p*12)*sin(a*pi)+9*(h(s+i)-.5)
                local z=depart+longueur*a+2.7*(h(i+s+64)-.5)
                points[i+1]=cyl(o,angle+(.53-a)*1.48+.38*(h(s+i+21)-.5),rayon,z)
            end
            fulgure(points,1.08+.31*p,force)
            local m=5+math.floor(h(s+35)*5)
            local base=points[m]
            local fin=cyl(o,angle+.87,39+11*h(s),depart+9+longueur*.67)
            local branche={base}
            for i=1,6 do
                branche[i+1]=base+(fin-base)*(i/6)+Vector(4*h(s+i)-2,5*h(s+i+11)-2.5,6*h(s+i+47)-3)
            end
            fulgure(branche,.74,force*.84)
        end
    end
end
local function sakura(o,t,e,p,g)
    render.SetMaterial(petale)
    for i=1,43 do
        local s=g+i*6.92
        local k=t*(.26+.2*h(s))+h(s+4)
        local f=k%1
        local angle=s+f*(3.5+3*h(s+13))+sin(t*2.3+s)*.16
        local ray=12+f*(20+44*h(s+18))+6*sin(s+5*f)
        local z=4+f*(72+39*h(s+70))+8*sin(angle+4*f)
        local pos=cyl(o,angle,ray,z)
        local taille=(1.03+1.59*h(s+34))*(1.+.11*p)
        local a=angle+f*10.+sin(2.7*t+s)
        local u=Vector(cos(a),sin(a),.69*sin(t*4+s)):GetNormalized()
        local v=u:Cross(Vector(cos(a+1.39),sin(a+1.39),1.27*cos(7*t+s))):GetNormalized()
        u=u*taille*.76 v=v*taille
        local alpha=e*math.min(1,f*7,(1-f)*5)
        render.DrawQuad(pos-u-v,pos+u-v,pos+u+v,pos-u+v,c(255,131+118*h(s+2),171+83*h(s+39),255*alpha))
    end
end
local function braises(o,t,e,p,g)
    render.SetMaterial(feu)
    for i=1,63 do
        local s=g+i*8.371
        local f=(h(s)+t*(.56+.47*h(s+9)))%1
        local a=s+1.43*f+sin(7*f+s)*.16
        local r=12+f*(24+23*h(s+1))+9*sin(s+f*4)
        local pos=cyl(o,a,r,3+(65+54*h(s+18))*f)
        local size=(.61+2*h(s+17))*(1+.18*p)
        local alpha=e*math.min(1,f*6,(1-f)*3)*(.71+.29*sin(15*t+s))
        render.DrawSprite(pos,3*size,4*size,c(255,62,7,128*alpha))
        local fin=pos+Vector(cos(a+1.57)*size,sin(a+1.57)*size,-size*(1.9+3.1*h(s+4)))
        render.DrawBeam(pos,fin,1.32*size,0,1,c(255,110+85*h(s+23),22,244*alpha))
    end
end
local function aurore(o,t,e,p,g)
    render.SetMaterial(etoile)
    for i=1,32 do
        local s=g+i*1.471
        local f=(h(s)+t*(.17+.24*h(s+9)))%1
        local a=s+f*4.21
        local r=19+28*h(s+34)+7*sin(f*6+s)
        local pos=cyl(o,a,r,5+f*(74+42*h(s+8)))
        local scint=(.5+.5*sin(t*(3+3*h(s+8))+s))^4
        local alpha=e*math.min(1,f*5,(1-f)*5)*(.6+.4*p)
        local size=2.1+(4+7*h(s+48))*scint
        render.DrawSprite(pos,size,1.42*size,c(247,255,169,240*alpha))
    end
end
local dessins={orage,sakura,braises,aurore}
function A.Ornement(l)
    local style=A.Palette(l.p).style
    if not style or not dessins[style] or l.e<.012 or l.d>1150 then return end
    local moi=LocalPlayer()
    if l.p==moi and not moi:ShouldDrawLocalPlayer() then return end
    local o=l.p:GetPos()
    if (o+Z*42-EyePos()):Dot(EyeAngles():Forward())<0 then return end
    local g=l.p:EntIndex()*3.7
    local e=l.e*math.Clamp((1150-l.d)/390,0,1)
    dessins[style](o,l.t,e,math.min(1,A.Pulsation(l.t,g)),g)
end

