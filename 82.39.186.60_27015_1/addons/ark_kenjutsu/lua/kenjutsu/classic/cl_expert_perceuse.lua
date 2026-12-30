-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_expert_perceuse.lua
-- ═══════════════════════════════════════════════════════════════
--  LA PERCEUSE — ce que les joueurs voient
-- ═══════════════════════════════════════════════════════════════
--
-- Le serveur dit quand la ruee part (et combien de temps elle peut durer), qui
-- est emporte, chaque contact et l'arret (sv_expert_perceuse.lua). Le reste se
-- fait ici :
--  · pendant la ruee seulement : la poussee derriere le torse, les deux forets
--    devant (aspiration, etincelles) et l'aura, tous attaches au lanceur ;
--  · la marque de chaque contact, au ventre de la victime ;
--  · l'orientation des deux corps : le lanceur suit sa direction de ruee,
--    inclinaison comprise, et la victime lui fait face.
--
-- ETAT BORNE. Le depart porte ses durees : la ruee s'eteint d'elle-meme a son
-- echeance, meme si l'arret se perd en route.
-- AUCUNE ALLOCATION PAR IMAGE. Vecteurs et angles de travail au niveau du
-- fichier, mutes en place ; les tables d'un lanceur naissent a son depart.

if not CLIENT then return end
local K=ARK_KEN_CLASSIC
if not K or not K.Expert then return end
local X=K.Expert
-- Rechargement a chaud : l'ancien module eteint d'abord ce qu'il avait allume.
if X.PerceuseVisuel and X.PerceuseVisuel.Clear then X.PerceuseVisuel.Clear() end
local V={Porteurs={},Faces={},Sauves=setmetatable({},{__mode="k"})}
X.PerceuseVisuel=V
local NET="arkaia_ken_expert_perceuse"

-- ── LES DEUX GESTES DE LA PERCEUSE ────────────────────────────────────────
-- Meme declaration que dans sv_expert_perceuse.lua (le lecteur de gestes joue
-- le meme nom des deux cotes ; le banc verifie qu'elles sont identiques).
local GESTE="arkaia_ken_classic_action_"
local BOUCLE={nom="expert_perceuse_boucle",seq=X.Prefixe.."attack_dash_air_attack_loop",debut=0,fin=1,periode=.26,tenue=4,fondu=.035}
local VICTIME={nom="expert_perceuse_victime",seq="arkaia_naruto_juk_a_hitbody_f_ip",debut=.28,fin=.5,periode=.36,tenue=4,fondu=.045}
local function Geste(g,courbe)
    return {classicTechnique=true,allowMovement=false,duration=g.tenue,events={},
        clips={{seq=g.seq,layer=1,start=0,dur=g.tenue,rate=1,playDuration=g.periode,repeatCycle=true,
            cycleIn=g.debut,cycleOut=g.fin,blendIn=g.fondu,cancelAt=1,phaseCurve=courbe}}}
end
local function DeclarerGestes()
    if not ARK_COMBOS then return end
    local allerRetour={}
    for i=0,8 do allerRetour[i+1]={i/8,.5-.5*math.cos(i/8*math.pi*2)} end
    ARK_COMBOS[GESTE..BOUCLE.nom]=Geste(BOUCLE)
    ARK_COMBOS[GESTE..VICTIME.nom]=Geste(VICTIME,allerRetour)
end
DeclarerGestes()
hook.Add("Initialize","ArkaiaKenExpertPerceuseGestes",DeclarerGestes)

-- ── LES EFFETS ────────────────────────────────────────────────────────────
local NOMS={
    poussee=X.Particule.Arkaia_Expert_RearBoost_v1,
    aspiration=X.Particule.Arkaia_Drill_Edit_v2_2_4_0,
    etincelles=X.Particule.Arkaia_Drill_Edit_v2_4_5_0,
    aura=X.Particule.ark_e_aura_v1,
    contactA=X.Particule["[16]_gpymousss_hitpack_4"],
    contactB=X.Particule["[15]_gpymousss_hitpack_4"],
    final=X.Particule["[17]_gpymousss_hitpack_4"],
}
local ENFANTS_AURA=2
local PCF={"arkaia_kenexpert_drill_editor_v2","arkaia_kenexpert_expert_rearboost_v1","arkaia_classic_ark_e_user_v3"}

-- Reglages valides des deux forets, en repere de la ruee : decalage (avant,
-- droite, haut) depuis le centre du corps, puis lacet, tangage et roulis
-- appliques dans cet ordre, chacun autour de l'axe du precedent.
local FORETS={
    {cle="aspiration",avant=121.7,droite=0,haut=20,lacet=0,tangage=-82.1,roulis=175.2},
    {cle="etincelles",avant=20,droite=0,haut=0,lacet=180,tangage=0,roulis=678.9},
}
local RECUL_POUSSEE=18      -- la poussee part derriere le torse, tournee vers l'arriere
local PORTEE=2500           -- au-dela, aucun effet ne s'allume
local MAX_LANCEURS=8        -- ruees allumees en meme temps chez un client
local MARGE_FIN=.5          -- sans arret recu, l'orientation tient encore ce temps
local VENTRE=7              -- la marque avance de ce qu'il faut pour sortir du ventre
local DUREE_CONTACT=.18
local DUREE_FINAL=.35
local SANS_TRAINE={traine=0}
local OS_VENTRE="ValveBiped.Bip01_Spine"

-- Monte les .pcf que le chargeur de particules n'aurait pas encore vus, et
-- precache ce que la Perceuse allume (enfants de l'aura compris).
local function Preparer()
    if V.pret then return end
    V.pret=true
    for _,nom in ipairs(PCF) do
        local fichier=nom..".pcf"
        if not (ArkParticles_LoadedPCFs and ArkParticles_LoadedPCFs[fichier]) and file.Exists("particles/"..fichier,"GAME") then
            game.AddParticles("particles/"..fichier)
        end
    end
    for _,nom in pairs(NOMS) do PrecacheParticleSystem(nom) end
    for i=1,ENFANTS_AURA do PrecacheParticleSystem(NOMS.aura.."_child_"..i) end
end
Preparer()

-- ── TRAVAIL EN PLACE ──────────────────────────────────────────────────────
local W_BF,W_BR,W_BU=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)   -- axes de la ruee
local W_F,W_R,W_U=Vector(0,0,0),Vector(0,0,0),Vector(0,0,0)      -- axes de travail
local W_POS,W_TMP=Vector(0,0,0),Vector(0,0,0)
local W_ANG=Angle(0,0,0)
local sin,cos,rad=math.sin,math.cos,math.rad

--- Les trois axes d'un angle, ecrits dans f, r, u (memes formules que le moteur).
local function Axes(a,f,r,u)
    local sp,cp=sin(rad(a.p)),cos(rad(a.p))
    local sy,cy=sin(rad(a.y)),cos(rad(a.y))
    local sr,cr=sin(rad(a.r)),cos(rad(a.r))
    f:SetUnpacked(cp*cy,cp*sy,-sp)
    r:SetUnpacked(-sr*sp*cy+cr*sy,-sr*sp*sy-cr*cy,-sr*cp)
    u:SetUnpacked(cr*sp*cy+sr*sy,cr*sp*sy-sr*cy,cr*cp)
end
--- W_POS = centre + decalage dans le repere de la ruee (W_BF, W_BR, W_BU).
local function Placer(centre,avant,droite,haut)
    W_POS:Set(centre)
    W_TMP:Set(W_BF);W_TMP:Mul(avant);W_POS:Add(W_TMP)
    W_TMP:Set(W_BR);W_TMP:Mul(droite);W_POS:Add(W_TMP)
    W_TMP:Set(W_BU);W_TMP:Mul(haut);W_POS:Add(W_TMP)
end
--- W_ANG = angle de la ruee tourne du lacet, du tangage puis du roulis du foret.
local function Tourner(a,f)
    W_ANG:SetUnpacked(a.p,a.y,a.r)
    Axes(W_ANG,W_F,W_R,W_U);W_ANG:RotateAroundAxis(W_U,f.lacet)
    Axes(W_ANG,W_F,W_R,W_U);W_ANG:RotateAroundAxis(W_R,f.tangage)
    Axes(W_ANG,W_F,W_R,W_U);W_ANG:RotateAroundAxis(W_F,f.roulis)
end

-- ── ALLUMER, ETEINDRE ─────────────────────────────────────────────────────
local function Eteindre(st)
    local fx=st.fx
    for cle,e in pairs(fx) do
        if IsValid(e) then e:StopEmission(false,true) end
        fx[cle]=nil
    end
end
local function LacherFace(st)
    if st.victime then V.Faces[st.victime]=nil;st.victime=nil end
end
local function Oublier(p)
    local st=V.Porteurs[p]
    if not st then return end
    Eteindre(st);LacherFace(st)
    V.Porteurs[p]=nil;V.Faces[p]=nil
end

--- Un systeme attache au lanceur, pose et oriente a la main a chaque image.
local function Poser(p,fx,cle,pos,ang)
    local e=fx[cle]
    if not IsValid(e) then
        e=CreateParticleSystem(p,NOMS[cle],PATTACH_CUSTOMORIGIN,0)
        fx[cle]=e
        if not IsValid(e) then return end
    end
    e:SetControlPoint(0,pos)
    e:SetControlPointOrientation(0,ang)
end
local function Allumer(p,st,centre)
    local a,fx=st.angle,st.fx
    Axes(a,W_BF,W_BR,W_BU)
    -- L'aura suit le corps d'elle-meme.
    if not IsValid(fx.aura) then
        local e=CreateParticleSystem(p,NOMS.aura,PATTACH_ABSORIGIN_FOLLOW,0)
        fx.aura=e
        if IsValid(e) then e:SetControlPointEntity(0,p) end
    end
    Placer(centre,-RECUL_POUSSEE,0,0)
    W_ANG:SetUnpacked(-a.p,a.y+180,0)
    Poser(p,fx,"poussee",W_POS,W_ANG)
    for i=1,#FORETS do
        local f=FORETS[i]
        Placer(centre,f.avant,f.droite,f.haut)
        Tourner(a,f)
        Poser(p,fx,f.cle,W_POS,W_ANG)
    end
end

--- La direction de la ruee suit la visee a la vitesse de braquage du serveur ;
--- la victime regarde le lanceur.
local function Suivre(p,st,dt)
    local vise=p:EyeAngles()
    local pas=st.rotation*dt
    local a=st.angle
    a.p=math.ApproachAngle(a.p,math.Clamp(vise.p,-st.inclinaison,st.inclinaison),pas)
    a.y=math.ApproachAngle(a.y,vise.y,pas)
    st.face.y=a.y+180
end

hook.Add("Think","ArkaiaKenExpertPerceuseFX",function()
    if not next(V.Porteurs) then return end
    local now,dt=CurTime(),FrameTime()
    local oeil=EyePos()
    local vfx=K.VFX
    local allumes=0
    for p,st in pairs(V.Porteurs) do
        if not IsValid(p) or not p:Alive() or now>=st.finFace then Oublier(p)
        else
            if now>=st.finRuee then
                if st.victime or next(st.fx) then Eteindre(st);LacherFace(st) end
            elseif now>=st.debutRuee then
                Suivre(p,st,dt)
                local centre=p:WorldSpaceCenter()
                if allumes<MAX_LANCEURS and (not vfx or vfx:GetBool()) and centre:DistToSqr(oeil)<=PORTEE*PORTEE then
                    allumes=allumes+1
                    Allumer(p,st,centre)
                elseif next(st.fx) then Eteindre(st) end
            end
        end
    end
end)

-- ── ORIENTATION DES CORPS ─────────────────────────────────────────────────
hook.Add("PrePlayerDraw","ArkaiaKenExpertPerceuseFace",function(p)
    if not next(V.Faces) then return end
    local a=V.Faces[p]
    local sauve=a and V.Sauves[p]
    if not sauve then return end
    sauve:Set(p:GetRenderAngles())
    p:SetRenderAngles(a)
end)
-- Nom distinct du PrePlayerDraw : le repartiteur du dessin des joueurs
-- (cl_ark_dessin_joueur.lua) range les hooks repris par leur seul nom.
hook.Add("PostPlayerDraw","ArkaiaKenExpertPerceuseFaceFin",function(p)
    if not next(V.Faces) or not V.Faces[p] then return end
    local sauve=V.Sauves[p]
    if sauve then p:SetRenderAngles(sauve) end
end)
local function Suivi(e)
    if not V.Sauves[e] then V.Sauves[e]=Angle(0,0,0) end
end

-- ── LES CONTACTS ──────────────────────────────────────────────────────────
local osVentre=setmetatable({},{__mode="k"})
--- Le ventre de la victime (os du bassin, avance vers le lanceur), ou le point
--- du serveur si le squelette ne repond pas.
local function Ventre(v,repli)
    local m=v:GetModel()
    local c=osVentre[v]
    if not c or c.modele~=m then c={modele=m,os=v:LookupBone(OS_VENTRE) or false};osVentre[v]=c end
    local matrice=c.os~=false and v:GetBoneMatrix(c.os)
    if not matrice then return repli end
    local face=V.Faces[v] or v:GetAngles()
    return matrice:GetTranslation()+face:Forward()*VENTRE
end
local function Marquer(v,pos,final)
    local P=ARK_PARTICULES
    if not P or not P.PoserLocal then return end
    local vfx=K.VFX
    if vfx and not vfx:GetBool() then return end
    if EyePos():DistToSqr(pos)>PORTEE*PORTEE then return end
    if IsValid(v) then pos=Ventre(v,pos) end
    if final then
        P.PoserLocal(NOMS.final,pos,angle_zero,DUREE_FINAL,SANS_TRAINE)
    else
        P.PoserLocal(NOMS.contactA,pos,angle_zero,DUREE_CONTACT,SANS_TRAINE)
        P.PoserLocal(NOMS.contactB,pos,angle_zero,DUREE_CONTACT,SANS_TRAINE)
    end
end

-- ── MESSAGES ──────────────────────────────────────────────────────────────
-- 0 depart, 1 contact, 2 arret de la ruee, 3 prise.
net.Receive(NET,function()
    local genre=net.ReadUInt(2)
    if genre==0 then
        local p=net.ReadEntity()
        local armement,duree,rotation,inclinaison=net.ReadFloat(),net.ReadFloat(),net.ReadFloat(),net.ReadFloat()
        if not IsValid(p) then return end
        Oublier(p);Preparer()
        local now=CurTime();local vise=p:EyeAngles()
        local st={debutRuee=now+armement,finRuee=now+armement+duree,finFace=now+armement+duree+MARGE_FIN,
            rotation=rotation,inclinaison=inclinaison,fx={},
            angle=Angle(math.Clamp(vise.p,-inclinaison,inclinaison),vise.y,0),face=Angle(0,vise.y+180,0)}
        V.Porteurs[p]=st;V.Faces[p]=st.angle;Suivi(p)
    elseif genre==1 then
        local v=net.ReadEntity();local pos=net.ReadVector();local final=net.ReadBool()
        Marquer(v,pos,final)
    elseif genre==2 then
        local p=net.ReadEntity();local recuperation=net.ReadFloat()
        local st=V.Porteurs[p]
        if not st then return end
        local now=CurTime()
        st.finRuee=math.min(st.finRuee,now);st.finFace=now+recuperation
        Eteindre(st);LacherFace(st)
        if recuperation<=0 then Oublier(p) end
    elseif genre==3 then
        local p,v=net.ReadEntity(),net.ReadEntity()
        local st=V.Porteurs[p]
        if not st or not IsValid(v) then return end
        LacherFace(st)
        st.victime=v;V.Faces[v]=st.face;Suivi(v)
    end
end)

-- ── LA CAMERA ─────────────────────────────────────────────────────────────
--- Le recul de camera du joueur local pendant SA Perceuse, de l'armement a la
--- fin du geste de fin (`finFace`), ou 0. Lu par ark_core/cam/cl_ark_camera.lua
--- a chaque image (meme chemin que le recul d'Excalibur). La distance est au
--- panel, ligne `perceuse_cam_recul` du coup special ; 0 rend la camera d'avant.
function V.CameraRecule(ply)
    local st=V.Porteurs[ply]
    if not st or CurTime()>=st.finFace then return 0 end
    local cfg=ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig("ark_ken_expert_perceuse")
    local ab=cfg and cfg.ability
    return tonumber(ab and ab.perceuse_cam_recul) or 0
end

-- ── LA PREDICTION DU JOUEUR LOCAL ─────────────────────────────────────────
-- Le serveur ignore les touches de deplacement du lanceur et de sa victime
-- (R.Input) et pilote leur vitesse lui-meme. Le client, lui, les appliquait
-- encore a sa prediction : il avancait de son cote, se faisait corriger, et
-- recommencait — un « rollback en boucle » (9 octobre 2026). Il les ignore
-- desormais aussi, le temps de la ruee seulement : la borne est l'heure de fin
-- connue du client, rien ne peut rester colle.
hook.Add("StartCommand","ArkaiaKenExpertPerceuseCommande",function(p,cmd)
    if not next(V.Porteurs) or p~=LocalPlayer() then return end
    local now=CurTime()
    local st=V.Porteurs[p]
    local porte=st~=nil and now<st.finRuee
    if not porte then
        for _,o in pairs(V.Porteurs) do
            if o.victime==p and now<o.finRuee then porte=true break end
        end
    end
    if porte then
        cmd:ClearMovement()
        cmd:RemoveKey(IN_JUMP)
    end
end)

function V.Clear()
    for p in pairs(V.Porteurs) do Oublier(p) end
    for e in pairs(V.Faces) do V.Faces[e]=nil end
end
hook.Add("PostCleanupMap","ArkaiaKenExpertPerceuseFX",V.Clear)
hook.Add("ShutDown","ArkaiaKenExpertPerceuseFX",V.Clear)

