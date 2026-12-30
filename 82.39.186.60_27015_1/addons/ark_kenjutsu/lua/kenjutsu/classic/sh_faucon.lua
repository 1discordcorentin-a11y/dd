-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_faucon.lua
local P=ARK_KEN_CLASSIC
-- Effets de la Percee du Faucon sans damier (cl_native_tech_vfx.lua) : 1 =
-- v6 repare s'il est publie, sinon des effets complets du meme pack ; 0 =
-- toujours ces derniers. Secours de session : jamais archive (OPTIMISATION §8 bis).
if CreateConVar then
    CreateConVar("ark_ken_faucon_effets","1",FCVAR_REPLICATED,
        "Percee du Faucon : 1 effets sans damier, 0 effets de remplacement",0,1)
end
-- Déplacement Classic ; coût et cooldown sont imposés par le serveur.
-- Jusqu'ou le corps peut s'arreter avant le point vise et compter comme arrive.
P.FauconTolerance=160
-- `range` : portee max au sol depuis le point de depart (HU). Viser plus loin
-- fait tomber court, a cette distance (4 octobre 2026). 0 = sans limite.
P.FauconConfig={height=480,range=1000,radius=400,damage=20,
    charge=.10,rise=.55,airSpeed=300,aimTime=2.5,recovery=.18,diveSpeed=850,maxDrop=0,maxDuration=4.65}
-- LES PERSONNAGES NE SONT PAS DU SOL, ET PAS UN MUR NON PLUS. Viser un
-- adversaire touchait son corps : « Sol invalide ». Un joueur debout sur la
-- trajectoire la bloquait : « Trajet bloque ». Les traces de destination les
-- ignorent ; viser un personnage, c'est viser le sol juste devant lui.
local function PasUnPersonnage(p)
    return function(x)
        return x~=p and not (x:IsPlayer() or x:IsNPC() or x.ArkPilotDummy)
    end
end
local function EstPersonnage(e)
    return IsValid(e) and (e:IsPlayer() or e:IsNPC() or e.ArkPilotDummy)
end
-- Ecart entre les deux centres a l'atterrissage devant un personnage : les
-- deux corps (32 de large) ne se chevauchent pas, la plongee ne passe pas
-- par sa tete.
P.FauconDevantCible=40
--- Le point vise, a partir de la trace du regard (client ou serveur).
--- Un personnage vise renvoie le sol a ses pieds, recule vers le lanceur.
function P.FauconPointVise(p,tr,anchor)
    if not tr or not tr.Hit or tr.HitSky then return nil end
    local e=tr.Entity
    if not EstPersonnage(e) or e==p then return tr.HitPos end
    local pieds=e:GetPos()
    local d=Vector(anchor.x-pieds.x,anchor.y-pieds.y,0)
    if d:LengthSqr()<1 then return pieds end
    d:Normalize()
    return pieds+d*P.FauconDevantCible
end
-- Shared preview calculation. Server repeats it on confirmation and sweeps every move.
function P.FauconDestination(p,anchor,origin,c,wish)
    for _,n in ipairs({wish.x,wish.y,wish.z}) do
        if n~=n or n==math.huge or n==-math.huge then return nil,"Point invalide" end
    end
    -- PORTEE MAX, AVEC CHUTE. Viser plus loin ne refuse pas : le saut tombe
    -- court, sur le sol a la portee max dans la direction visee, comme une
    -- balle qui retombe. L'anneau de visee montre ce point-la.
    local portee=tonumber(c and c.range) or 0
    if portee>0 then
        local dx,dy=wish.x-origin.x,wish.y-origin.y
        local h=math.sqrt(dx*dx+dy*dy)
        if h>portee then
            local k=portee/h
            local x,y=origin.x+dx*k,origin.y+dy*k
            local chute=util.TraceLine({start=Vector(x,y,anchor.z),endpos=Vector(x,y,anchor.z-4096),
                filter=PasUnPersonnage(p),mask=MASK_PLAYERSOLID})
            if not chute.Hit or chute.StartSolid then return nil,"Sol invalide" end
            wish=chute.HitPos
        end
    end
    if util.IsInWorld and not util.IsInWorld(wish) then return nil,"Sol hors carte" end
    if anchor.z-wish.z<4 then return nil,"Vise un sol plus bas" end
    local function floorOK(tr)
        return tr.Hit and not tr.StartSolid and not tr.AllSolid and tr.HitNormal.z>=.7
            and not EstPersonnage(tr.Entity)
    end
    local ignore=PasUnPersonnage(p)
    local ground=util.TraceLine({start=wish+Vector(0,0,12),endpos=wish-Vector(0,0,16),filter=ignore,mask=MASK_PLAYERSOLID})
    if not floorOK(ground) then
        -- UN MUR OU UNE PENTE RAIDE VISES : on cherche le sol en dessous, un
        -- pas en retrait vers le lanceur. Avant, c'etait un refus sec.
        local d=Vector(anchor.x-wish.x,anchor.y-wish.y,0)
        if d:LengthSqr()>1 then d:Normalize() end
        local depart=wish+d*24+Vector(0,0,12)
        ground=util.TraceLine({start=depart,endpos=depart-Vector(0,0,512),filter=ignore,mask=MASK_PLAYERSOLID})
        if not floorOK(ground) then return nil,"Sol invalide" end
    end
    if anchor.z-ground.HitPos.z<4 then return nil,"Vise un sol plus bas" end
    -- LE CORPS ARRIVE OU LE RELIEF L'ARRETE. La trace en volume (32 x 32 x 72)
    -- part de 480 unites de haut vers le point vise : sur un sol en pente ou
    -- irregulier, le bord du corps touche le sol AVANT que les pieds n'atteignent
    -- le point exact, et la premiere version refusait tout contact a plus de
    -- 24 unites du point : « Trajet bloque » presque partout sur la map, alors
    -- que le laboratoire, plat, passait. On accepte desormais le point de
    -- contact lui-meme comme atterrissage, tant qu'il est un sol valide et
    -- qu'il reste a moins de TOLERANCE du point vise ; l'anneau se dessine a cet
    -- endroit-la, le joueur voit ou il tombera vraiment. Au-dela, c'est un mur.
    local path=util.TraceHull({start=anchor,endpos=ground.HitPos+(ground.HitPos-anchor):GetNormalized()*2,
        mins=p:OBBMins(),maxs=p:OBBMaxs(),filter=ignore,mask=MASK_PLAYERSOLID})
    if not floorOK(path) or path.HitPos:DistToSqr(ground.HitPos)>P.FauconTolerance^2 then return nil,"Trajet bloque" end
    local support=util.TraceLine({start=path.HitPos+Vector(0,0,3),endpos=path.HitPos-Vector(0,0,6),filter=ignore,mask=MASK_PLAYERSOLID})
    if not floorOK(support) then return nil,"Appui absent" end
    return path.HitPos,path.HitNormal
end

