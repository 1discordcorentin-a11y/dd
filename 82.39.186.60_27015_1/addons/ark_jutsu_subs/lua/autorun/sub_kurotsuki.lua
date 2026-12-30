-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_kurotsuki.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("subjutsu/cl_kurotsuki.lua")
end
ARK_KUROTSUKI = ARK_KUROTSUKI or {}
local K = ARK_KUROTSUKI
K.JID = "sub_kurotsuki"
K.Class = "ent_ark_kurotsuki"
K.JUMP, K.CHARGE, K.FLIGHT, K.GROUND, K.BURST = 0, 1, 2, 3, 4
for _, phase in ipairs({"charge", "lancement", "impact", "explosion"}) do
    util.PrecacheSound("slayn/arkaia/kurotsuki/"..phase..".wav")
end
-- Le panel d'equilibrage ne voit que `levels`. Tout le rendu et les constantes
-- moteur vivent dans `interne`, et sont recolles ici : le code lit une seule
-- table, les equilibreurs n'en voient qu'une fraction.
function K.Config(level)
    local entry = SUB_JUTSU_TREE and SUB_JUTSU_TREE[K.JID]
    local base = entry and entry.levels and entry.levels[level or 1]
    if not base then return end
    -- Cote serveur, la config passe par la copie serveur (ARK_SUBJUTSU_SV) :
    -- c'est elle qui fait foi, pas la table partagee.
    if SERVER and ARK_SUBJUTSU_SV and ARK_SUBJUTSU_SV.GetJutsuConfig then
        base = ARK_SUBJUTSU_SV.GetJutsuConfig(K.JID, level or 1) or base
        local copie = ARK_SUBJUTSU_SV.Config and ARK_SUBJUTSU_SV.Config[K.JID]
        if copie and copie.interne then entry = copie end
    elseif ARK_EQ and ARK_EQ.ApplyToConfig then
        base = ARK_EQ.ApplyToConfig(base, K.JID, level or 1)
    end
    local cfg = {}
    for k, v in pairs(base) do cfg[k] = v end
    for k, v in pairs(entry.interne or {}) do if cfg[k] == nil then cfg[k] = v end end
    return cfg
end

if CLIENT then include("subjutsu/cl_kurotsuki.lua"); return end

local active = {}
K.Active = active
local zero = Vector()
-- Ce qu'on laisse entre la tete du lanceur et le plafond quand la montee est
-- rabotee : sans cette marge, il finit encastre dans le toit.
local MARGE_PLAFOND = 24
-- Ecart garde entre la sphere et le ciel ou un toit.
local MARGE_CIEL = 8
local function usable(p)
    return IsValid(p) and p:IsPlayer() and p:Alive() and not p:InVehicle()
        and not p:GetNWBool("Ark_KO", false) and not (ARK_IsKO and ARK_IsKO(p))
end
local function bounded(pos, cfg)
    return math.abs(pos.x)<cfg.world_limit and math.abs(pos.y)<cfg.world_limit
        and math.abs(pos.z)<cfg.world_limit and util.IsInWorld(pos)
end
local function animate(p, key, rate, r)
    local dur = ARK_ANIM and ARK_ANIM:Play(p, key, false, rate)
    if dur and dur>0 then r.animUntil=CurTime()+dur; p.Ark_AnimLocked=r.animUntil end
end
local function release(p,r)
    if not IsValid(p) then return end
    if r.movementOwned then
        r.movementOwned=false
        if p:GetMoveType()==MOVETYPE_NONE then p:SetMoveType(r.oldMoveType) end
    end
end
function K.Cleanup(p)
    local r=active[p]
    if not r then return end
    active[p]=nil
    timer.Remove(r.timer)
    release(p,r)
    if IsValid(p) then
        if p.Ark_AnimLocked==r.animUntil then
            p.Ark_AnimLocked=nil
            if ARK_ANIM and r.animUntil>CurTime() then ARK_ANIM:Stop(p,true) end
        end
        ARK_StopDuration(p,K.JID)
    end
    if IsValid(r.entity) then r.entity:Remove() end
end
local function setPhase(r,phase)
    r.phase=phase; r.phaseAt=CurTime()
    r.entity:SetNWInt("ArkKuroPhase",phase)
    r.entity:SetNWFloat("ArkKuroPhaseAt",r.phaseAt)
end
local function validRecord(p,r)
    if active[p]~=r then return false end
    if not usable(p) or not IsValid(r.entity) then K.Cleanup(p); return false end
    return true
end
local function hit(p,r,damage)
    local pos=r.contact
    -- Chaque vague refait sa selection : entrer/sortir de la zone entre les deux est possible.
    for _,target in ipairs(ents.FindInSphere(pos,r.cfg.radius)) do
        if not validRecord(p,r) then return end
        if target~=p and IsValid(target) and (target:IsPlayer() or target:IsNPC() or target:IsNextBot())
            and target:Health()>0 then
            local center=target:WorldSpaceCenter()
            local trace=util.TraceLine({start=pos+Vector(0,0,r.cfg.ground_inset),endpos=center,
                filter={p,r.entity},mask=MASK_SHOT})
            if center:DistToSqr(pos)<=r.cfg.radius*r.cfg.radius and (not trace.Hit or trace.Entity==target) then
                -- Un mannequin d'entrainement prend le chemin d'un joueur.
                if ARK_EstCibleCombat(target) then
                    CombatDamage:Apply(target,damage,"jutsu",p,nil,nil,r.damageOptions)
                else
                    local info=DamageInfo()
                    info:SetDamage(damage);info:SetDamageType(DMG_ENERGYBEAM)
                    info:SetAttacker(p);info:SetInflictor(r.entity);info:SetDamagePosition(center)
                    target:TakeDamageInfo(info)
                end
            end
        end
    end
end
local function contact(p,r,pos)
    if r.phase~=K.FLIGHT then return end
    r.contact=pos
    -- Le reste du compte a rebours part de l'impact, pas du lancer : le vol a
    -- dure ce qu'il a dure, et l'explosion doit avoir son temps complet.
    r.deadline=CurTime()+r.cfg.ground_duration+r.cfg.burst_duration+1
    r.entity:SetPos(pos+Vector(0,0,r.cfg.ground_inset))
    setPhase(r,K.GROUND)
    util.ScreenShake(pos,r.cfg.shake_contact,r.cfg.shake_frequency,r.cfg.shake_duration,r.cfg.screen_radius)
    hit(p,r,r.cfg.damage)
end
-- LA SPHERE SE JETTE, ELLE NE SE POSE PLUS.
--
-- Le tir visait le sol a `target_range` devant le lanceur : peu importe ce
-- qu'on regardait, la sphere tombait cinq cents unites plus loin, et si le sol
-- de ce point-la n'etait pas assez plat la technique s'annulait en emportant
-- chakra et cooldown. Elle part desormais la ou on vise, comme la Comete
-- Electrique : un rayon depuis les yeux, ce qu'il touche devient la cible, et
-- rien au bout du rayon veut dire le bout du rayon.
local function cible(p,r)
    local cfg=r.cfg
    local depart=p:GetShootPos()
    local aim=p:GetAimVector()
    if aim:LengthSqr()<1e-8 then return end

    local portee=math.max(1,tonumber(cfg.throw_range) or 6000)
    local trace=util.TraceLine({start=depart,endpos=depart+aim*portee,
        filter={p,r.entity},mask=MASK_SOLID})

    -- Viser le ciel envoyait la sphere au bout du rayon, donc a travers le
    -- ciel : elle s'y effacait en plein vol. Le ciel est une cible comme une
    -- autre, on s'arrete juste avant lui.
    local but=depart+aim*portee
    if trace.HitSky then but=trace.HitPos-aim*MARGE_CIEL
    elseif trace.Hit then but=trace.HitPos end
    if not bounded(but,cfg) then return end
    return but
end
-- Hauteur du centre de la sphere au-dessus des pieds du lanceur, charge finie.
local function hauteurSphere(cfg)
    return cfg.sphere_offset+cfg.growth_lift+cfg.sphere_radius-cfg.initial_radius
end
-- La sphere flotte trois cents unites au-dessus de la tete : sous un toit ou
-- un ciel bas, elle se retrouvait DANS le decor, et le vol partait du solide.
-- On la garde sous le premier obstacle au-dessus du lanceur.
local function sousLePlafond(p,r,tete,voulu)
    local tr=util.TraceLine({start=tete,endpos=voulu,filter={p,r.entity},mask=MASK_SOLID_BRUSHONLY})
    if not tr.Hit then return voulu end
    return Vector(tr.HitPos.x,tr.HitPos.y,math.max(tete.z,tr.HitPos.z-MARGE_CIEL))
end
function K.Tick(p,r)
    if not validRecord(p,r) then return end
    local cfg,now=r.cfg,CurTime()
    if now>=r.deadline then K.Cleanup(p); return end
    if r.phase<=K.CHARGE then
        if p:GetMoveType()~=MOVETYPE_NONE then K.Cleanup(p); return end
        local age=now-r.start
        local hauteur=r.rise or 0
        local f=math.Clamp(age/cfg.rise_duration,0,1)
        local nextPos=r.origin+Vector(0,0,hauteur*(1-(1-f)^2))

        -- Le sondage du chemin ne vaut QUE si le lanceur s'eleve. A hauteur
        -- nulle il testerait une boite de zero unite de long sur ses propres
        -- pieds : une marche, une pente, et la technique s'annulait au premier
        -- tick alors que personne ne bouge.
        if hauteur > 0 then
            local mins,maxs=p:GetHull()
            local tr=util.TraceHull({start=p:GetPos(),endpos=nextPos,mins=mins,maxs=maxs,
                filter={p,r.entity},mask=MASK_PLAYERSOLID})
            if tr.Hit or tr.StartSolid then K.Cleanup(p); return end
        end
        if not bounded(nextPos,cfg) then K.Cleanup(p); return end
        p:SetPos(nextPos);p:SetLocalVelocity(zero)
        if r.phase==K.JUMP and age>=cfg.jump_duration then
            setPhase(r,K.CHARGE)
            -- Sans montee, l'animation de charge tourne DEJA depuis le debut :
            -- la relancer ici la ferait repartir de zero en plein milieu, un
            -- a-coup a la demi-seconde.
            if hauteur > 0 then animate(p,cfg.charge_anim,cfg.charge_anim_rate,r) end
        end
        local growth=math.Clamp((age-cfg.jump_duration)/cfg.charge_duration,0,1)
        local ease=growth*growth*(3-2*growth)
        local radius=cfg.initial_radius+(cfg.sphere_radius-cfg.initial_radius)*ease
        local _,maxs=p:GetHull()
        r.entity:SetPos(sousLePlafond(p,r,nextPos+Vector(0,0,maxs.z),
            nextPos+Vector(0,0,cfg.sphere_offset+cfg.growth_lift*ease+radius-cfg.initial_radius)))
        if age>=cfg.jump_duration+cfg.charge_duration then
            local goal=cible(p,r)
            if not goal then K.Cleanup(p); return end
            r.from=r.entity:GetPos();r.destination=goal
            -- Le vol dure le temps qu'il faut, a vitesse constante, et pas une
            -- duree fixe : sinon un jet de cinq mille unites se ferait dans le
            -- meme temps qu'un jet de cinq cents.
            local distance=r.from:Distance(goal)
            local vitesse=math.max(1,tonumber(cfg.throw_speed) or 2200)
            r.flightTime=math.Clamp(distance/vitesse,0.05,tonumber(cfg.flight_max) or 4)
            setPhase(r,K.FLIGHT)
            -- L'echeance suit le vol : une sphere partie loin ne doit pas se
            -- faire effacer en plein ciel par le compte a rebours d'origine.
            r.deadline=now+(tonumber(cfg.flight_max) or 4)+1
            release(p,r)
            animate(p,cfg.throw_anim,cfg.anim_rate,r)
        end
    elseif r.phase==K.FLIGHT then
        local f=math.Clamp((now-r.phaseAt)/(r.flightTime or 1.2),0,1)
        local nextPos=LerpVector(f,r.from,r.destination)
        local radius=cfg.collision_radius
        local tr=util.TraceHull({start=r.entity:GetPos(),endpos=nextPos,
            mins=Vector(-radius,-radius,-radius),maxs=Vector(radius,radius,radius),
            filter={p,r.entity},mask=MASK_SOLID_BRUSHONLY})
        -- Une sphere lancee ne s'efface plus jamais en l'air : le ciel, le bord
        -- du monde ou un depart coince l'arretent comme un mur, et elle explose
        -- la ou elle est. Avant, ces trois cas la supprimaient sans explosion,
        -- chakra et cooldown perdus.
        if tr.StartSolid or not bounded(nextPos,cfg) then
            contact(p,r,r.entity:GetPos())
        elseif tr.Hit or tr.HitSky then
            -- Un mur arrete la sphere comme le sol : elle explose contre lui.
            -- Avant, une pente ou une paroi annulait la technique en plein vol.
            contact(p,r,tr.HitPos)
        elseif f>=1 then
            contact(p,r,r.destination)
        else r.entity:SetPos(nextPos) end
    elseif r.phase==K.GROUND and now-r.phaseAt>=cfg.ground_duration then
        setPhase(r,K.BURST)
        r.deadline=now+cfg.burst_duration
        r.entity:SetNWFloat("ArkKuroEnd",r.deadline)
        util.ScreenShake(r.contact,cfg.shake_explosion,cfg.shake_frequency,cfg.shake_duration,cfg.screen_radius)
        hit(p,r,cfg.explosion_damage)
    end
end
ARK_JUTSU_HANDLER=ARK_JUTSU_HANDLER or {}
ARK_JUTSU_HANDLER[K.JID]=function(p)
    if not usable(p) or active[p] or not p:OnGround() or p:GetMoveType()~=MOVETYPE_WALK then return end
    if ARK_IsOnCooldown(p,K.JID) or p:GetNWBool("Ark_BlockActions",false)
        or p:GetNWBool("IsMudrasActive",false) or (ARK_CC and ARK_CC.IsBlocked(p,"jutsu")) then return end
    local level=ARK_GetSubJutsuLevel(p,K.JID)
    if not level or level<=0 then return end
    local cfg=K.Config(level)
    if not cfg or not CombatDamage then return end
    local origin=p:GetPos()
    local voulue=math.max(0,tonumber(cfg.rise_height) or 0)

    -- LE PLAFOND RABOTE LA MONTEE, IL NE REFUSE PLUS LA TECHNIQUE.
    --
    -- Tant qu'on montait de six cents unites, exiger six cents unites libres
    -- passait encore. En demander mille rendrait la technique inutilisable des
    -- qu'il y a un toit : on monte donc aussi haut que la place le permet, et
    -- s'il n'y a pas de place du tout on charge au sol.
    -- La place a trouver n'est pas celle du lanceur seul : la sphere flotte
    -- au-dessus de sa tete. Sous un ciel bas, monter les mille unites la
    -- mettait dans le ciel, et elle s'effacait au moment du jet.
    local hauteur=voulue
    if voulue > 0 then
        local mins,maxs=p:GetHull()
        local sphere=hauteurSphere(cfg)
        local tr=util.TraceHull({start=origin,endpos=origin+Vector(0,0,voulue+sphere),
            mins=mins,maxs=maxs,filter=p,mask=MASK_PLAYERSOLID})
        if tr.StartSolid then return end
        if tr.Hit then
            hauteur=math.Clamp((tr.HitPos.z-origin.z)-sphere-MARGE_PLAFOND,0,voulue)
        end
    end

    local top=origin+Vector(0,0,hauteur)
    if not bounded(top,cfg) then return end
    local ent=ents.Create(K.Class)
    if not IsValid(ent) then return end
    if not ARK_TryConsumeChakra(p,cfg.chakra_cost) then ent:Remove();return end
    local now=CurTime()
    local total=cfg.jump_duration+cfg.charge_duration+(tonumber(cfg.flight_max) or 4)+cfg.ground_duration+cfg.burst_duration
    local r={entity=ent,cfg=cfg,start=now,deadline=now+total,origin=origin,rise=hauteur,oldMoveType=p:GetMoveType(),
        movementOwned=true,phase=K.JUMP,phaseAt=now,timer="ArkKuroWatch_"..p:EntIndex(),damageOptions={jutsu_id=K.JID}}
    active[p]=r
    ent.KuroRecord=r;ent.KuroCaster=p
    ent:SetOwner(p);ent:SetPos(origin);ent:Spawn()
    ent:SetNWFloat("ArkKuroStart",now+cfg.jump_duration)
    ent:SetNWFloat("ArkKuroEnd",r.deadline)
    setPhase(r,K.JUMP)
    p:SetMoveType(MOVETYPE_NONE);p:SetLocalVelocity(zero)
    ARK_SetJutsuCooldown(p,K.JID,cfg.cooldown)
    ARK_StartDuration(p,K.JID,"Kurotsuki",total,cfg.impact_color)
    -- Sans montee, l'animation de saut n'aurait aucun sens : le lanceur ouvre
    -- directement sur la charge, les pieds au sol.
    animate(p,(hauteur > 0) and cfg.jump_anim or cfg.charge_anim,
        (hauteur > 0) and cfg.anim_rate or cfg.charge_anim_rate,r)
    timer.Create(r.timer,cfg.think_interval,0,function() validRecord(p,r) end)
end
hook.Add("CanPlayerUseJutsu","ArkKuroCasting",function(p)
    local r=active[p]
    if r and r.phase<=K.CHARGE then return false end
end)
-- La chute imposee par cette technique ne blesse pas son lanceur.
hook.Add("GetFallDamage","ArkKuroLanding",function(p)
    local r=active[p]
    if r and r.phase>=K.FLIGHT and not r.landed then r.landed=true;return 0 end
end)
for _,event in ipairs({"PlayerDeath","PlayerDisconnected","ARK_OnCharacterSelected","PlayerSpawn","EntityRemoved"}) do
    hook.Add(event,"ArkKuroCleanup",K.Cleanup)
end
local function cleanupAll() for p in pairs(active) do K.Cleanup(p) end end
hook.Add("PreCleanupMap","ArkKuroCleanup",cleanupAll)
hook.Add("ShutDown","ArkKuroCleanup",cleanupAll)

