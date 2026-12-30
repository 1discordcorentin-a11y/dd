-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_rafale.lua
-- ═══════════════════════════════════════════════════════════════
--  RAFALE — ce que voient les joueurs (ken_expert_rafale)
-- ═══════════════════════════════════════════════════════════════
--
-- Le serveur envoie trois choses : le debut (lanceur, duree, portee), chaque
-- contact (point, angle, dernier coup ou non) et l'arret quand la rafale est
-- coupee. Tout le reste se calcule ici, sans message par image :
--  · les arcs : un arc tous les 25 ms pendant la rafale, place autour du
--    lanceur et qui suit sa visee, chacun vit un quart de seconde ; un mur
--    devant le lanceur les eteint ;
--  · les marques de contact : deux marques par coup, une marque lourde pour
--    le dernier, posees par ARK_PARTICULES (fin garantie).
-- Plafonds : 8 lanceurs suivis, 12 arcs vivants par lanceur, 32 marques ;
-- rien au-dela de 2500 unites.

if not CLIENT then return end
local K=ARK_KEN_CLASSIC
local X=K and K.Expert
if not X or not X.Particule then return end
-- Rechargement a chaud : les arcs deja poses s'eteignent avec l'ancienne table.
if X.RafaleVisuel and X.RafaleVisuel.Clear then X.RafaleVisuel.Clear() end
local V={Lanceurs={},nLanceurs=0};X.RafaleVisuel=V

local NET="arkaia_ken_expert_rafale"
local ARC=X.Particule.Arkaia_Genin_Arcs_Trial_v3
local MARQUE_A=X.Particule["[16]_gpymousss_hitpack_4"]
local MARQUE_B=X.Particule["[15]_gpymousss_hitpack_4"]
local MARQUE_LOURDE=X.Particule["[17]_gpymousss_hitpack_4"]
for _,nom in ipairs({ARC,MARQUE_A,MARQUE_B,MARQUE_LOURDE}) do PrecacheParticleSystem(nom) end

local INTERVALLE=.025
local VIE=.24
local PLAFOND_ARCS=12
local PLAFOND_LANCEURS=8
local PLAFOND_MARQUES=32
local VIE_MARQUE=.18
local VIE_MARQUE_LOURDE=.35
local DISTANCE2=2500*2500
local TORSE=48
-- Places des arcs autour du lanceur, dans l'ordre : avant, cote, hauteur,
-- roulis (degres). Elles tournent d'un arc a l'autre.
local PLACES={{100,-22,48,-55},{108,22,62,55},{116,0,76,5},{104,16,47,-25},{112,-16,67,30},{120,0,58,80}}
local MARQUE_OPTS={traine=0}

-- Tables et objets de travail : rien n'est cree dans le Think.
local POS,ANG,AXE=Vector(),Angle(),Vector()
local ORIGINE,BOUT=Vector(),Vector()
local lanceurTrace
local function Acteur(e)
    return IsValid(e) and (e:IsPlayer() or e:IsNPC() or e.ArkDamageableSummon==true)
end
local function FiltreMur(e)
    if e==lanceurTrace or Acteur(e) or Acteur(e:GetParent()) then return false end
    return true
end
local RESULTAT={}
local TRACE={start=ORIGINE,endpos=BOUT,mask=MASK_SHOT,filter=FiltreMur,output=RESULTAT}

local function Eteindre(fx)
    if fx and fx:IsValid() then fx:StopEmission(false,true) end
end
local function Arreter(p)
    local s=V.Lanceurs[p]
    if not s then return end
    for i=1,s.n do Eteindre(s.fx[i]);s.fx[i]=nil end
    s.n=0
    V.Lanceurs[p]=nil
    V.nLanceurs=math.max(0,V.nLanceurs-1)
end
function V.Clear()
    for p in pairs(V.Lanceurs) do Arreter(p) end
    V.Lanceurs={};V.nLanceurs=0
end
function V.Compter()
    local n=0
    for _,s in pairs(V.Lanceurs) do n=n+s.n end
    return n
end

--- Place l'arc n°k autour de (bx,by,bz) pour la visee `yaw` (dans POS, ANG).
local function Placer(bx,by,bz,k,yaw)
    local o=PLACES[(k-1)%#PLACES+1]
    local r=math.rad(yaw)
    local cy,sy=math.cos(r),math.sin(r)
    -- avant = (cos, sin, 0), droite = (sin, -cos, 0)
    POS:SetUnpacked(bx+cy*o[1]+sy*o[2],by+sy*o[1]-cy*o[2],bz+o[3])
    ANG:SetUnpacked(0,yaw,0)
    AXE:SetUnpacked(cy,sy,0)
    ANG:RotateAroundAxis(AXE,o[4])
end

local function Retirer(s,i)
    local n=s.n
    s.fx[i],s.idx[i],s.fin[i]=s.fx[n],s.idx[n],s.fin[n]
    s.fx[n],s.idx[n],s.fin[n]=nil,nil,nil
    s.n=n-1
end

local function Suivre(p,s,now,age)
    local base=p:GetPos()
    local bx,by,bz=base.x,base.y,base.z
    local yaw=p:EyeAngles().y
    -- Un mur a portee devant le lanceur : pas d'arc qui le traverse.
    local r=math.rad(yaw)
    ORIGINE:SetUnpacked(bx,by,bz+TORSE)
    BOUT:SetUnpacked(bx+math.cos(r)*s.portee,by+math.sin(r)*s.portee,bz+TORSE)
    lanceurTrace=p
    local tr=util.TraceLine(TRACE) or RESULTAT
    lanceurTrace=nil
    local libre=not tr.Hit
    for i=s.n,1,-1 do
        local fx=s.fx[i]
        if now>=s.fin[i] or not (fx and fx:IsValid()) or not libre then
            Eteindre(fx);Retirer(s,i)
        else
            Placer(bx,by,bz,s.idx[i],yaw)
            fx:SetControlPoint(0,POS);fx:SetControlPointOrientation(0,ANG)
        end
    end
    while (s.prochain-1)*INTERVALLE<s.duree and age>=(s.prochain-1)*INTERVALLE do
        local fin=s.debut+(s.prochain-1)*INTERVALLE+VIE
        if libre and now<fin and s.n<PLAFOND_ARCS then
            Placer(bx,by,bz,s.prochain,yaw)
            local fx=CreateParticleSystemNoEntity(ARC,POS,ANG)
            if fx and fx:IsValid() then
                fx:SetControlPoint(0,POS);fx:SetControlPointOrientation(0,ANG)
                local i=s.n+1
                s.n=i;s.fx[i]=fx;s.idx[i]=s.prochain;s.fin[i]=fin
            end
        end
        s.prochain=s.prochain+1
    end
end

local function EffetsCoupes()
    return K.VFX~=nil and not K.VFX:GetBool()
end

hook.Add("Think","ArkaiaKenExpertRafaleVisuel",function()
    if not next(V.Lanceurs) then return end
    if EffetsCoupes() then V.Clear();return end
    local now=CurTime()
    local vue=LocalPlayer()
    local oeil=IsValid(vue) and vue:GetPos()
    for p,s in pairs(V.Lanceurs) do
        local age=now-s.debut
        if not oeil or not IsValid(p) or not p:Alive() or age>s.duree+VIE or oeil:DistToSqr(p:GetPos())>DISTANCE2 then
            Arreter(p)
        else
            Suivre(p,s,now,age)
        end
    end
end)

-- Marques de contact : ARK_PARTICULES les eteint seul a l'echeance. On en
-- garde seulement le compte, pour le plafond.
local finsMarques={}
local function Marquer(nom,pos,ang,vie,now)
    local AP=ARK_PARTICULES
    if not AP or not AP.PoserLocal then return end
    for i=1,PLAFOND_MARQUES do
        local f=finsMarques[i]
        if not f or f<=now then
            if AP.PoserLocal(nom,pos,ang,vie,MARQUE_OPTS) then finsMarques[i]=now+vie end
            return
        end
    end
end

net.Receive(NET,function()
    local genre=net.ReadUInt(2)
    if genre==0 then
        local p=net.ReadEntity();local duree=net.ReadFloat();local portee=net.ReadFloat()
        if not IsValid(p) or EffetsCoupes() then return end
        Arreter(p)
        if V.nLanceurs>=PLAFOND_LANCEURS then return end
        V.Lanceurs[p]={debut=CurTime(),duree=duree,portee=portee,prochain=1,n=0,fx={},idx={},fin={}}
        V.nLanceurs=V.nLanceurs+1
    elseif genre==1 then
        local pos=net.ReadVector();local ang=net.ReadAngle();local final=net.ReadBool()
        local vue=LocalPlayer()
        if EffetsCoupes() or not IsValid(vue) or vue:GetPos():DistToSqr(pos)>DISTANCE2 then return end
        local now=CurTime()
        if final then Marquer(MARQUE_LOURDE,pos,ang,VIE_MARQUE_LOURDE,now)
        else
            Marquer(MARQUE_A,pos,ang,VIE_MARQUE,now)
            Marquer(MARQUE_B,pos,ang,VIE_MARQUE,now)
        end
    elseif genre==2 then
        Arreter(net.ReadEntity())
    end
end)

hook.Add("PostCleanupMap","ArkaiaKenExpertRafaleVisuel",V.Clear)
hook.Add("ShutDown","ArkaiaKenExpertRafaleVisuel",V.Clear)

