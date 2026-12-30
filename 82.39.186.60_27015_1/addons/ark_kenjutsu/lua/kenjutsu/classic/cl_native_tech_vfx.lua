-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_native_tech_vfx.lua
if not CLIENT then return end
local P=ARK_KEN_CLASSIC
if P.NativeTechVFX then P.NativeTechVFX.Clear() end
local F={Active={}};P.NativeTechVFX=F
local names={h_jump=15,h_aura=2,h_dive=9,h_ground=4,h_offer=8,h_hit=12,h_debris=0}
-- LE DAMIER ROSE ET NOIR (18/11/2026). Le v5 renvoie 37 de ses 57 systemes a
-- des copies `arkaia_ken_classic/dependencies/<nom>_<empreinte>` jamais
-- publiees : envol, plongee, impact et coups s'affichaient en damier. Le v6
-- (scripts/reparer_pcf_dependances.py) renvoie chacun au materiau d'origine,
-- deja livre sous son nom arkaia ; ses systemes s'appellent hfix6.
--
-- Tant que le v6 n'est pas publie dans l'item Workshop du kenjutsu classique,
-- chaque role casse prend un effet COMPLET du meme pack (Tombeau, Triple
-- Entaille) ; l'aura, entiere dans le v5, reste la sienne.
-- `ark_ken_faucon_effets 0` remet ces effets de remplacement (retour en arriere).
local V5,V6="particles/arkaia_classic_ark_h_user_selection_v5.pcf","particles/arkaia_classic_ark_h_user_selection_v6.pcf"
local REPLI={
    h_jump={"arkaia_classic_ark_tombeau_jump_v1",4},
    h_dive={"arkaia_classic_ark_hfix5_h_aura",2},
    h_ground={"arkaia_classic_ark_tombeau_ground_v1",2},
    h_offer={"arkaia_classic_ark_t_offer_v2",4},
    h_hit={"arkaia_classic_ark_t_hit_v2",0},
    h_debris={"arkaia_classic_ark_tombeau_debris_v1",0},
}
F.Repli=REPLI
local REPLI_PCF={"arkaia_classic_ark_tombeau_v6.pcf","arkaia_classic_ark_t_user_v2.pcf"}
local effets=GetConVar("ark_ken_faucon_effets")
local function prefix()return F.v6 and "arkaia_classic_ark_hfix6_" or "arkaia_classic_ark_hfix5_" end
--- Le systeme joue pour ce role : v6 publie, sinon un effet complet, sinon le v5.
function F.Nom(role)
    if not effets then effets=GetConVar("ark_ken_faucon_effets") end
    if F.v6 then
        if not effets or effets:GetBool() then return "arkaia_classic_ark_hfix6_"..role end
        F.ChargerRepli()
    end
    local r=REPLI[role]
    return r and r[1] or "arkaia_classic_ark_hfix5_"..role
end
--- Charge les effets de remplacement, une seule fois : au premier usage si le v6 est publie.
function F.ChargerRepli()
    if F.repliCharge then return end
    F.repliCharge=true
    for _,pcf in ipairs(REPLI_PCF) do
        if not (ArkParticles_LoadedPCFs and ArkParticles_LoadedPCFs[pcf]) and file.Exists("particles/"..pcf,"GAME") then
            game.AddParticles("particles/"..pcf)
        end
    end
    for _,r in pairs(REPLI) do
        PrecacheParticleSystem(r[1])
        for i=1,r[2] do PrecacheParticleSystem(r[1].."_child_"..i) end
    end
end
function F.Preload()
    if F.loaded then return true end
    if not file.Exists(V5,"GAME") then return false end
    game.AddParticles(V5)
    F.v6=file.Exists(V6,"GAME")
    if F.v6 then game.AddParticles(V6) end
    for role,n in pairs(names) do
        PrecacheParticleSystem("arkaia_classic_ark_hfix5_"..role)
        for i=1,n do PrecacheParticleSystem("arkaia_classic_ark_hfix5_"..role.."_child_"..i) end
        if F.v6 then
            PrecacheParticleSystem(prefix()..role)
            for i=1,n do PrecacheParticleSystem(prefix()..role.."_child_"..i) end
        end
    end
    if not F.v6 then F.ChargerRepli() end
    F.loaded=true;return true
end
function F.Visible(pos)
    local p=LocalPlayer()
    return (not P.VFX or P.VFX:GetBool()) and IsValid(p) and p:EyePos():DistToSqr(pos)<1800^2
end
function F.Stop(r,grace)
    if not r or r.dead then return end
    if IsValid(r.fx) then r.fx:StopEmission(false,not grace) end
    if grace then r.ending=true;r.expires=math.min(r.expires,CurTime()+.65)
    else r.dead=true end
end
function F.Orientation(role,angle)
    if role=="projectile" or role=="release" then return Angle(0,angle.y,0) end
    return angle
end
function F.Move(r,pos,angle)
    if not r or r.dead or r.ending or not IsValid(r.fx) then return end
    r.fx:SetControlPoint(0,pos)
    r.fx:SetControlPoint(1,pos+angle:Forward()*80)
    r.fx:SetControlPointOrientation(0,F.Orientation(r.role,angle))
end
function F.Emit(owner,role,pos,angle,life)
    if #F.Active>=48 or not names[role] or not IsValid(owner) or not F.Visible(pos) or not F.Preload() then return end
    local attached=role=="h_aura" or role=="h_dive"
    local fx
    local nom=F.Nom(role)
    if attached then fx=CreateParticleSystem(owner,nom,PATTACH_ABSORIGIN_FOLLOW,0)
    else fx=CreateParticleSystemNoEntity(nom,pos,F.Orientation(role,angle)) end
    if not IsValid(fx) then return end
    if attached or role=="h_jump" then fx:SetControlPointEntity(0,owner) end
    local r={owner=owner,weapon=owner:GetActiveWeapon(),role=role,fx=fx,expires=CurTime()+life}
    F.Active[#F.Active+1]=r;F.Move(r,pos,angle);return r
end
function F.Clear(owner)
    for i=#F.Active,1,-1 do
        local r=F.Active[i]
        if not owner or r.owner==owner then F.Stop(r);table.remove(F.Active,i) end
    end
end
hook.Add("Think","ArkaiaKenClassic_NativeTechVFX",function()
    if P.VFX and not P.VFX:GetBool() then F.Clear();return end
    local now=CurTime()
    for i=#F.Active,1,-1 do
        local r=F.Active[i];local p=r.owner;local w=r.weapon
        if r.dead or now>=r.expires or not IsValid(r.fx) or not IsValid(p) or not p:Alive()
            or not IsValid(w) or p:GetActiveWeapon()~=w or w.PilotHolster or w:GetNWBool("ArkPilotHidden",false) then
            F.Stop(r);table.remove(F.Active,i)
        end
    end
end)
hook.Add("EntityRemoved","ArkaiaKenClassic_NativeTechVFX",function(e)F.Clear(e)end)
hook.Add("PostCleanupMap","ArkaiaKenClassic_NativeTechVFX",function()F.Clear()end)
hook.Add("ShutDown","ArkaiaKenClassic_NativeTechVFX",function()F.Clear()end)

