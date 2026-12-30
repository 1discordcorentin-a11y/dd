-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_tombeau.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.TombeauVisual then P.TombeauVisual.Clear() end
local F={Active={}};P.TombeauVisual=F
F.SlashDefaults={pitch=175.9,yaw=180.0,roll=137.4,size=.50,forward=-85.5,right=-9.2,up=3.1}
function F.GetSlashPosition(center,yaw)
    local a=math.rad(yaw);local d=F.SlashDefaults
    return center+Vector(math.cos(a)*d.forward+math.sin(a)*d.right,math.sin(a)*d.forward-math.cos(a)*d.right,d.up)
end
function F.GetSlashSizeIndex()return 2 end
function F.GetSlashAngle(yaw)return Angle(175.9,yaw+180,137.4) end
local counts={up=1,jump=4,rise=9,smoke=0,aura=2,ground=2,dust=0,debris=0}
local sounds={launch={'tombeau_launch.wav',78,100,.8},jump={'tombeau_jump.wav',78,96,.8},slash={'tombeau_slash.wav',89,92,1},ground={'tombeau_ground.wav',88,95,1},debris={'tombeau_debris.wav',78,100,.55}}
function F.PlaySound(role,pos)
    local cv=nil;if cv and not cv:GetBool() then return end
    local viewer=LocalPlayer();local row=sounds[role]
    if not row or not IsValid(viewer) or viewer:EyePos():DistToSqr(pos)>1800^2 then return end
    local path='slayn/arkaia/arkaia_ken_classic/'..row[1]
    if file.Exists('sound/'..path,'GAME') then sound.Play(path,pos,row[2],row[3],row[4]) end
end
for _,row in pairs(sounds) do util.PrecacheSound('slayn/arkaia/arkaia_ken_classic/'..row[1]) end
-- « UNIMPLEMENTED SPRITE RENDERER » A CHAQUE IMAGE (Toshi, 21/11/2026). Dans le
-- v6, l'envol (rise), la fumee sur la cible (smoke) et la poussiere d'impact
-- (dust) renvoient a des copies `arkaia_ken_classic/dependencies/<nom>_<empreinte>`
-- jamais publiees : rien ne s'affiche et la console se plaint a chaque image.
-- Le v7 (scripts/reparer_pcf_dependances.py) renvoie chacun au materiau
-- d'origine, deja livre sous son nom arkaia ; ses systemes finissent en _v2.
--
-- Tant que le v7 n'est pas publie dans l'item du kenjutsu classique, ces trois
-- roles prennent un effet COMPLET : l'aura du meme pack pour l'envol, et pour
-- la fumee et la poussiere les deux systemes livres dont elles sont la copie
-- (meme materiau, memes emetteurs). Les autres roles, entiers, gardent le v6.
-- `ark_ken_tombeau_effets 0` remet ces effets de remplacement (retour en arriere).
local V6,V7='particles/arkaia_classic_ark_tombeau_v6.pcf','particles/arkaia_classic_ark_tombeau_v7.pcf'
local REPLI={
    rise={'arkaia_classic_ark_tombeau_aura_v1',2},
    smoke={'arkaia_smoke_jump_2',0,'arkaia_particles_base_2.pcf'},
    dust={'arkaia_kami_03_ground_jump',0,'arkaia_devimport.pcf'},
}
F.Repli=REPLI
local effets=GetConVar('ark_ken_tombeau_effets')
--- Le systeme joue pour ce role : v7 publie, sinon un effet complet, sinon le v6.
function F.Nom(role)
    if not effets then effets=GetConVar('ark_ken_tombeau_effets') end
    if F.v7 then
        if not effets or effets:GetBool() then return 'arkaia_classic_ark_tombeau_'..role..'_v2' end
        F.ChargerRepli()
    end
    local r=REPLI[role]
    return r and r[1] or 'arkaia_classic_ark_tombeau_'..role..'_v1'
end
--- Charge les effets de remplacement, une seule fois : au premier usage si le v7 est publie.
function F.ChargerRepli()
    if F.repliCharge then return end
    F.repliCharge=true
    for _,r in pairs(REPLI) do
        local pcf=r[3]
        if pcf and not (ArkParticles_LoadedPCFs and ArkParticles_LoadedPCFs[pcf]) and file.Exists('particles/'..pcf,'GAME') then
            game.AddParticles('particles/'..pcf)
        end
        PrecacheParticleSystem(r[1])
        for i=1,r[2] do PrecacheParticleSystem(r[1]..'_child_'..i) end
    end
end
function F.Preload()
    if F.loaded then return true end
    if not file.Exists(V6,'GAME') then return false end
    game.AddParticles(V6)
    F.v7=file.Exists(V7,'GAME')
    if F.v7 then game.AddParticles(V7) end
    for role,n in pairs(counts) do
        local name='arkaia_classic_ark_tombeau_'..role..'_v1';PrecacheParticleSystem(name)
        for i=1,n do PrecacheParticleSystem(name..'_child_'..i) end
        if F.v7 then
            name='arkaia_classic_ark_tombeau_'..role..'_v2';PrecacheParticleSystem(name)
            for i=1,n do PrecacheParticleSystem(name..'_child_'..i) end
        end
    end
    if not F.v7 then F.ChargerRepli() end
    if not file.Exists('particles/arkaia_classic_ark_tombeau_sizes_v1.pcf','GAME') then return false end
    game.AddParticles('particles/arkaia_classic_ark_tombeau_sizes_v1.pcf')
    for i=1,16 do
        local name='arkaia_classic_ark_tombeau_slash_size_'..i;PrecacheParticleSystem(name)
        for child=1,4 do PrecacheParticleSystem(name..'_child_'..child) end
    end
    F.loaded=true;return true
end
function F.Clear(owner,flightOnly,preserveSlash)
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if (not owner or r.owner==owner) and (not flightOnly or not r.ground) and not (preserveSlash and r.role=='slash') then
            if IsValid(r.fx) then r.fx:StopEmission(false,true) end;table.remove(F.Active,i)
        end
    end
end
function F.Emit(owner,target,role,pos,angle,life,attached)
    if #F.Active>=48 or not IsValid(owner) or not counts[role] or (P.VFX and not P.VFX:GetBool()) then return end
    local viewer=LocalPlayer();if not IsValid(viewer) or viewer:EyePos():DistToSqr(pos)>1800^2 or not F.Preload() then return end
    local name=F.Nom(role);local fx
    if role=='slash' then name='arkaia_classic_ark_tombeau_slash_size_'..F.GetSlashSizeIndex() end
    if attached and IsValid(target) then fx=CreateParticleSystem(target,name,PATTACH_ABSORIGIN_FOLLOW,0) else fx=CreateParticleSystemNoEntity(name,pos,angle) end
    if not IsValid(fx) then return end
    fx:SetControlPoint(0,pos);fx:SetControlPoint(1,pos+angle:Forward()*50);fx:SetControlPointOrientation(0,angle)
    if attached then fx:SetControlPointEntity(0,target) end
    local r={owner=owner,target=target,role=role,fx=fx,expires=CurTime()+life,born=CurTime(),pos=pos,attached=attached,ground=role=='ground' or role=='dust' or role=='debris'}
    F.Active[#F.Active+1]=r;return r
end
net.Receive('arkaia_ken_classic_tombeau_v1',function()
    local kind=net.ReadUInt(3);local owner,target=net.ReadEntity(),net.ReadEntity();local pos,dir=net.ReadVector(),net.ReadVector()
    if kind==5 then F.Clear(owner);return end
    if kind==4 then F.Clear(owner,true,true);return end
    if kind==7 then
        for i=#F.Active,1,-1 do
            local r=F.Active[i]
            if r.owner==owner and r.target==target and r.role=='slash' and not r.editorPreview then
                if IsValid(r.fx) then r.fx:StopEmission(false,true) end
                table.remove(F.Active,i)
            end
        end
        return
    end
    if not IsValid(owner) or not IsValid(target) then return end
    local angle=Angle(0,dir:Angle().y,0)
    if kind==0 then
        F.PlaySound('launch',pos)
        F.Clear(owner);F.Emit(owner,target,'up',target:GetPos(),angle,.6,true)
    elseif kind==1 then
        F.PlaySound('jump',pos)
        F.Emit(owner,owner,'jump',pos,Angle(0,0,0),.8)
        F.Emit(owner,owner,'rise',owner:GetPos(),angle,1.15,true)
    elseif kind==2 then
        F.Clear(owner,true)
        F.PlaySound('slash',pos)
        local slashAngle=F.GetSlashAngle(angle.y)
        local slash=F.Emit(owner,target,'slash',F.GetSlashPosition(target:WorldSpaceCenter(),angle.y),slashAngle,10)
        if slash then slash.followBody=true;slash.angle=slashAngle;slash.baseYaw=angle.y end
        F.Emit(owner,target,'smoke',target:GetPos(),angle,.65,true)
        F.Emit(owner,target,'aura',target:GetPos(),angle,.65,true)
        F.Emit(owner,owner,'aura',owner:GetPos(),angle,.65,true)
    elseif kind==6 then
        F.PlaySound('ground',pos);F.Clear(owner,true,true)
    elseif kind==3 then
        F.PlaySound('ground',pos);F.PlaySound('debris',pos)
        F.Clear(owner,true)
        for _,role in ipairs({'ground','dust','debris'}) do F.Emit(owner,target,role,pos,Angle(0,0,0),1.5) end
    end
end)
hook.Add('Think','ArkaiaKenClassic_TombeauFX',function()
    if P.VFX and not P.VFX:GetBool() then F.Clear();return end
    local now=CurTime()
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if now>=r.expires or not IsValid(r.owner) or not r.owner:Alive() or not IsValid(r.fx) or ((r.attached or r.followBody) and not IsValid(r.target)) then
            if IsValid(r.fx) then r.fx:StopEmission(false,true) end;table.remove(F.Active,i)
        elseif r.followBody then
            if r.baseYaw then r.angle=F.GetSlashAngle(r.baseYaw) end
            local center=F.GetSlashPosition(r.target:WorldSpaceCenter(),r.baseYaw or 0)
            r.fx:SetControlPoint(0,center);r.fx:SetControlPoint(1,center+r.angle:Forward()*50)
            r.fx:SetControlPointOrientation(0,r.angle)
        end
    end
end)
hook.Add('PostCleanupMap','ArkaiaKenClassic_TombeauFX',function()F.Clear()end)
hook.Add('ShutDown','ArkaiaKenClassic_TombeauFX',function()F.Clear()end)
F.Preload()

