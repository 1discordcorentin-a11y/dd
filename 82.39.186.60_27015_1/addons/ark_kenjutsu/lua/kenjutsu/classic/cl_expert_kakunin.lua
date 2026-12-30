-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_kakunin.lua
-- ═══════════════════════════════════════════════════════════════
--  KAKUNIN — ce que voient les joueurs (ken_expert_kakunin)
-- ═══════════════════════════════════════════════════════════════
--
-- Un message a la disparition (lanceur, cible, depart, arrivee, centre de la
-- coupe, angle, duree), un message si la technique est coupee. Ici :
--  · le son du depart : sans distance pour le lanceur (il vient de quitter
--    ce point), au point de depart pour les autres ;
--  · l'eclat au depart et la trainee aux deux bouts ;
--  · le mur de coupe sur la cible, 80 ms apres la disparition ;
--  · les etoiles sur la cible, attachees a elle, jusqu'a la fin.
-- Les poses dans le monde passent par ARK_PARTICULES (fin garantie). Rien
-- au-dela de 2500 unites ; 16 techniques suivies au plus.

if not CLIENT then return end
local K=ARK_KEN_CLASSIC
local X=K and K.Expert
if not X or not X.Particule then return end
-- Rechargement a chaud : les etoiles deja posees s'eteignent avec l'ancienne table.
if X.KakuninVisuel and X.KakuninVisuel.Clear then X.KakuninVisuel.Clear() end
local V={Suivis={},nSuivis=0};X.KakuninVisuel=V

local NET="arkaia_ken_expert_kakunin"
local MUR=X.Particule.Arkaia_Kakunin_Wall_v6
local ETOILES=X.Particule.Arkaia_Kakunin_Stars_v2
local ECLAT=X.Particule.kak_jump_02
local TRAINEE=X.Particule.Arkaia_Kakunin_Dash_v1
for _,nom in ipairs({MUR,ETOILES,ECLAT,TRAINEE}) do PrecacheParticleSystem(nom) end
local SON_DEPART=X.Son.kakunin_departure
util.PrecacheSound(SON_DEPART)

local DEBUT_MUR=.08
local VIE_MUR=.7
local VIE_ECLAT=3
local VIE_TRAINEE=1
local HAUTEUR_TRAINEE=Vector(0,0,36)
local MILIEU_CORPS=Vector(0,0,36)
local PLAFOND=16
local DISTANCE2=2500*2500
local SANS_TRAINE={traine=0}
local ANG_MUR=Angle()

local function EffetsCoupes()
    return K.VFX~=nil and not K.VFX:GetBool()
end
local function Eteindre(fx)
    if fx and fx:IsValid() then fx:StopEmission(false,true) end
end
local function Oublier(p)
    local s=V.Suivis[p]
    if not s then return end
    Eteindre(s.etoiles)
    V.Suivis[p]=nil
    V.nSuivis=math.max(0,V.nSuivis-1)
end
function V.Clear()
    for p in pairs(V.Suivis) do Oublier(p) end
    V.Suivis={};V.nSuivis=0
end
local function Poser(nom,pos,ang,vie)
    local AP=ARK_PARTICULES
    if AP and AP.PoserLocal then AP.PoserLocal(nom,pos,ang,vie,SANS_TRAINE) end
end

net.Receive(NET,function()
    local genre=net.ReadUInt(1)
    if genre==1 then Oublier(net.ReadEntity());return end
    local p,cible=net.ReadEntity(),net.ReadEntity()
    local depart,arrivee,centre=net.ReadVector(),net.ReadVector(),net.ReadVector()
    local yaw,duree=net.ReadFloat(),net.ReadFloat()
    local vue=LocalPlayer()
    if IsValid(p) and p==vue then p:EmitSound(SON_DEPART,0,100,.75,CHAN_AUTO)
    else sound.Play(SON_DEPART,depart,76,100,.75) end
    if EffetsCoupes() or not IsValid(vue) or vue:GetPos():DistToSqr(arrivee)>DISTANCE2 then return end
    local direction=(arrivee-depart):Angle()
    Poser(ECLAT,depart,angle_zero,VIE_ECLAT)
    Poser(TRAINEE,depart+HAUTEUR_TRAINEE,direction,VIE_TRAINEE)
    Poser(TRAINEE,arrivee+HAUTEUR_TRAINEE,direction,VIE_TRAINEE)
    if not IsValid(p) then return end
    Oublier(p)
    if V.nSuivis>=PLAFOND then return end
    local now=CurTime()
    local s={fin=now+duree,mur=now+DEBUT_MUR,centre=centre,yaw=yaw}
    if IsValid(cible) then
        local fx=CreateParticleSystem(cible,ETOILES,PATTACH_ABSORIGIN_FOLLOW,0,MILIEU_CORPS)
        if fx and fx:IsValid() then s.etoiles=fx end
    end
    V.Suivis[p]=s
    V.nSuivis=V.nSuivis+1
end)

hook.Add("Think","ArkaiaKenExpertKakuninVisuel",function()
    if not next(V.Suivis) then return end
    if EffetsCoupes() then V.Clear();return end
    local now=CurTime()
    for p,s in pairs(V.Suivis) do
        if not IsValid(p) or now>=s.fin then Oublier(p)
        elseif s.mur and now>=s.mur then
            s.mur=nil
            ANG_MUR:SetUnpacked(0,s.yaw,0)
            Poser(MUR,s.centre,ANG_MUR,VIE_MUR)
        end
    end
end)

hook.Add("PostCleanupMap","ArkaiaKenExpertKakuninVisuel",V.Clear)
hook.Add("ShutDown","ArkaiaKenExpertKakuninVisuel",V.Clear)

