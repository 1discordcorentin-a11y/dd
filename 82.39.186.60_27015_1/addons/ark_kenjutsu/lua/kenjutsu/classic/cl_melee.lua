-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/cl_melee.lua
-- Ruban bleu validé en local : échantillonne les os déjà dessinés, sans
-- particule détachée de la lame ni second calcul complet du squelette.
local K=ARK_KEN_CLASSIC
local material=Material("sprites/physbeam")
local tipOffset=Vector(8.4882412,1.4389367,-46.9244919)
-- A DEUX LAMES, LA MAIN GAUCHE TRANCHE AUSSI. Sa pointe est la meme, en miroir
-- de la main (l'axe z de l'os gauche est oppose a celui du droit).
local tipOffsetGauche=Vector(8.4882412,1.4389367,46.9244919)
local trails=setmetatable({},{__mode="k"})
--- Un M1 du style (classique ou a deux lames) ?
local function EstM1(nom)
    if K.EstComboM1 then return K.EstComboM1(nom) end
    return nom==K.Combo
end
local blue=Color(35,135,255,145)
local core=Color(150,220,255,225)

-- LE SLASH DU COUP. Le montage d'entrainement (weapon_ark_combo_test) emet
-- depuis toujours `ark_combo_m1_trail` au depart de chaque geste
-- (ark_combo/cl_ark_combo_presentation.lua) ; l'enchainement de COMBAT, lui,
-- n'emettait rien : le joueur voyait la marque d'impact sur sa victime, mais
-- aucun tranchant (17 septembre 2026). Le systeme vit dans le pack Classic
-- (`particles/ark_combo_m1_trail.pcf`), il est monte ou il ne l'est pas : sans
-- lui, le ruban dessine plus bas reste le seul tranchant, comme avant.
local trailName="ark_combo_m1_trail"
local trailReady=false
local function TrailReady()
    if trailReady then return true end
    if not file.Exists("particles/"..trailName..".pcf","GAME") then return false end
    game.AddParticles("particles/"..trailName..".pcf")
    PrecacheParticleSystem(trailName)
    trailReady=true;return true
end
local flying={}
-- LE TRANCHANT EST UN SEGMENT QUI SUIT LA LAME. Deux points de controle : d'ou
-- la pointe vient (0) et ou elle est (1). Premiere version : les deux valaient
-- le meme point — un segment de longueur nulle, donc rien a l'ecran (17
-- septembre 2026). On echantillonne donc la pointe AVANT le depart du geste,
-- et le point 1 continue de suivre la lame pendant 120 ms, comme le fait le
-- montage d'entrainement.
local SUIVI=.12
-- `gauche` : ce tranchant suit la pointe de la lame gauche (deux lames).
local function EmitTrail(p,depuis,tip,gauche)
    if K.VFX and not K.VFX:GetBool() then return end
    if #flying>=24 or not TrailReady() then return end
    if not depuis or depuis:DistToSqr(tip)<1 then return end -- rien a tracer
    local fx=CreateParticleSystemNoEntity(trailName,tip,Angle(0,p:EyeAngles().y,0))
    if not fx or not fx:IsValid() then return end
    fx:SetControlPoint(0,depuis)
    fx:SetControlPoint(1,tip)
    flying[#flying+1]={fx=fx,owner=p,expires=CurTime()+.35,suit=CurTime()+SUIVI,gauche=gauche or nil}
    K.__tranchants=(K.__tranchants or 0)+1
end
hook.Add("Think","ArkaiaKenClassicBladeTrailCleanup",function()
    if #flying==0 then return end
    local now=CurTime()
    for i=#flying,1,-1 do
        local t=flying[i]
        if now>=t.expires or not t.fx:IsValid() then
            if t.fx:IsValid() then t.fx:StopEmissionAndDestroyImmediately() end
            table.remove(flying,i)
        elseif now<=t.suit then
            local r=trails[t.owner]
            local pointe=r and (t.gauche and r.lastTipL or r.lastTip)
            if pointe then t.fx:SetControlPoint(1,pointe) end
        end
    end
end)

--- Releve la pointe de la lame pour ce joueur, et lache le tranchant au
--- depart du geste. Appele au rendu du joueur ; pour soi-meme en vue
--- subjective, personne ne dessine le corps, d'ou le repli plus bas.
local function Sample(p,prepare)
    local st=p.ArkCombo
    -- Le cas courant (aucun coup en cours) sort sur une lecture de table,
    -- avant les appels moteur ; memes conditions, autre ordre.
    if not st or not EstM1(st.name) or not st.clip then trails[p]=nil;return end
    local viewer=LocalPlayer()
    if not K.Selected(p) or not IsValid(viewer) or viewer:EyePos():DistToSqr(p:GetPos())>1200^2 then trails[p]=nil;return end
    local clip=st.clip
    local elapsed=ARK_COMBO.Elapsed(st,CurTime())
    -- On commence a relever AVANT le depart du geste : sans point de depart,
    -- le tranchant n'a pas de longueur. Un coup a plusieurs contacts (deux
    -- lames) se releve jusqu'a son dernier contact (`trailEnd`).
    local depart=math.min(clip.swingAt or clip.hitAt,clip.hitAt)
    if elapsed<depart-.12 or elapsed>(clip.trailEnd or clip.hitAt)+4/30 then trails[p]=nil;return end
    local r=trails[p]
    if not r or r.model~=p:GetModel() or r.start~=st.start or r.index~=st.index then
        r={model=p:GetModel(),start=st.start,index=st.index,bone=p:LookupBone("ValveBiped.Bip01_R_Hand") or false,history={}}
        if clip.hits then
            -- Deux lames : la main gauche est relevee aussi, un tranchant par contact.
            r.boneL=p:LookupBone("ValveBiped.Bip01_L_Hand") or false
            r.historyL={};r.prochain=1
        end
        trails[p]=r
    end
    if r.frame==FrameNumber() then return end
    if prepare then p:SetupBones() end
    local m=r.bone and p:GetBoneMatrix(r.bone)
    if not m then return end
    r.frame=FrameNumber()
    local tip=m*tipOffset
    local mL=r.boneL and p:GetBoneMatrix(r.boneL)
    local tipL=mL and mL*tipOffsetGauche
    if clip.hits then
        -- Un tranchant par contact et par lame, lache avec la meme avance que
        -- le depart du geste classique sur son contact.
        local avance=clip.hitAt-depart
        local h=clip.hits[r.prochain]
        while h and elapsed>=h.at-avance do
            EmitTrail(p,r.lastTip,tip)
            if tipL then EmitTrail(p,r.lastTipL,tipL,true) end
            r.prochain=r.prochain+1;h=clip.hits[r.prochain]
        end
    -- Un seul tranchant par coup, au depart du geste.
    elseif not r.slashed and elapsed>=depart then
        r.slashed=true
        EmitTrail(p,r.lastTip,tip)
    end
    r.lastTip=tip
    r.history[#r.history+1]={base=LerpVector(.35,m:GetTranslation(),tip),tip=tip,time=CurTime()}
    if #r.history>5 then table.remove(r.history,1) end
    if tipL then
        -- Cinq releves au plus, et les memes tables d'une image a l'autre.
        local hL=r.historyL
        local e=#hL>=5 and table.remove(hL,1) or {}
        e.base=LerpVector(.35,mL:GetTranslation(),tipL);e.tip=tipL;e.time=CurTime()
        hL[#hL+1]=e
        r.lastTipL=tipL
    end
end
hook.Add("PostPlayerDraw","ArkaiaKenClassicBladeSample",function(p) Sample(p,false) end)
-- DIRE POURQUOI IL N'Y A PAS DE TRANCHANT. Quatre choses peuvent manquer : le
-- fichier de particules, le relevé de la pointe (le corps n'est pas dessiné),
-- l'enchainement lui-meme, ou l'emission. On les affiche plutot que de deviner.
concommand.Add("ark_ken_classic_fx",function()
    local p=LocalPlayer();if not IsValid(p) then return end
    local r=trails[p]
    print("[Kenjutsu Classic FX] pcf monte : "..tostring(file.Exists("particles/"..trailName..".pcf","GAME"))
        .." | charge : "..tostring(trailReady))
    print("  arme classique : "..tostring(K.Selected(p))
        .." | enchainement : "..tostring(p.ArkCombo and p.ArkCombo.name or "aucun"))
    print("  corps dessine : "..tostring(p:ShouldDrawLocalPlayer())
        .." | pointe relevee : "..tostring(r~=nil and r.lastTip~=nil)
        .." | tranchant lache pour ce coup : "..tostring(r~=nil and r.slashed==true))
    print("  tranchants vivants : "..#flying.."  (emis depuis le chargement : "..tostring(K.__tranchants or 0)..")")
end)
-- EN VUE SUBJECTIVE, SON PROPRE CORPS N'EST PAS DESSINE : `PostPlayerDraw` ne
-- passe jamais, et le porteur ne voyait aucun tranchant sur ses propres coups.
-- On prepare alors la pose nous-memes, uniquement pendant un enchainement.
hook.Add("Think","ArkaiaKenClassicBladeSampleSelf",function()
    local p=LocalPlayer()
    if not IsValid(p) or p:ShouldDrawLocalPlayer() then return end
    if not p.ArkCombo or not EstM1(p.ArkCombo.name) then return end
    Sample(p,true)
end)
--- Le ruban d'une lame : ses derniers releves, et le trait de la lame.
local function DessinerRuban(h,now)
    for i=2,#h do
        local a,b=h[i-1],h[i];local age=now-a.time
        if age>=0 and age<.11 and a.tip:DistToSqr(b.tip)<=4096 and a.base:DistToSqr(b.base)<=4096 then
            blue.a=145*(1-age/.11)
            render.DrawQuad(a.base,a.tip,b.tip,b.base,blue)
            render.DrawQuad(b.base,b.tip,a.tip,a.base,blue)
        end
    end
    local last=h[#h]
    if last then
        blue.a=190;render.DrawBeam(last.base,last.tip,3.2,0,1,blue)
        render.DrawBeam(last.base,last.tip,.85,0,1,core)
    end
end
hook.Add("PostDrawTranslucentRenderables","ArkaiaKenClassicBladeDraw",function(depth,sky,sky3D)
    if depth or sky or sky3D then return end
    if next(trails)==nil then return end
    local now=CurTime()
    render.SetMaterial(material)
    for p,r in pairs(trails) do
        if not IsValid(p) or r.frame~=FrameNumber() then trails[p]=nil
        else
            DessinerRuban(r.history,now)
            if r.historyL then DessinerRuban(r.historyL,now) end
        end
    end
end)
-- DEUX MARQUES PAR COUP, PAS UNE. Le contact porte le tranchant choisi par
-- Slayn (`arkaia_15_hitpack_4`, et `arkaia_17_hitpack_4` sur le dernier coup)
-- ET l'impact du pack Classic, qui creuse le point de contact. En remplacant
-- l'un par l'autre, le coup avait perdu la moitie de sa presence
-- (18 septembre 2026). Les deux partent au meme endroit, au meme instant.
local TRANCHANTS={[0]="arkaia_15_hitpack_4",[1]="arkaia_15_hitpack_4",
    [2]="arkaia_17_hitpack_4"}
local IMPACTS={[0]="arkaia_classic_ark_e_hit_v1",[1]="arkaia_classic_ark_e_hit_alt_v1",
    [2]="arkaia_classic_ark_e_final_v1"}
net.Receive("arkaia_ken_classic_contact",function()
    local pos=net.ReadVector();local normal=net.ReadVector();local genre=net.ReadUInt(2)
    local p=LocalPlayer()
    if not IsValid(p) or p:EyePos():DistToSqr(pos)>=1500^2 then return end
    local ang=normal:Angle()
    ParticleEffect(TRANCHANTS[genre] or TRANCHANTS[0],pos,ang)
    -- L'impact du pack Classic vient par-dessus. Son pack est monte par la
    -- Danse des Lames ; s'il ne l'est pas encore, on le monte ici.
    if K.ZoneVisual and K.ZoneVisual.Preload and K.ZoneVisual.Preload() then
        ParticleEffect(IMPACTS[genre] or IMPACTS[0],pos,ang)
    end
end)

