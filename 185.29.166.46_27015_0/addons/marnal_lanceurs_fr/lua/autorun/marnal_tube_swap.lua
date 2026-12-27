-- oink.industries
-- lua source: addons/marnal_lanceurs_fr/lua/autorun/marnal_tube_swap.lua
if SERVER then AddCSLuaFile() end
-- Second tube AT4 / RPG-26 : une seule table de temps pour le serveur, la vue subjective et la vue exterieure.
-- Secondes depuis le tir. lower : le tireur abaisse le tube vide. release : il le lache. grab : la main droite saisit
-- le second tube dans le dos. swap : le serveur donne le second tube. seat : le tube est a l'epaule. ready : delai
-- entre la prise en main et le premier tir (total inchange : 5,6 s pour l'AT4, 6,7 s pour le RPG-26).
local T = MARNAL_TUBE or {}
MARNAL_TUBE = T
local at4 = {lower=0.38, release=1.28, grab=2.06, swap=2.1, seat=2.95, ready=3.5}
T.Times = {
    marnal_at4 = at4, marnal_at4_2 = at4,
    marnal_rpg26 = {lower=0.3, release=1.05, grab=1.98, swap=2.1, seat=2.9, ready=4.57}
}
-- Centre du cylindre dans l'entite. L'animation des deux modeles tourne le maillage de 90 degres : en jeu, le tube suit l'axe X.
-- w_at4_uc.mdl a ete tire du modele en vue subjective : 30,90 u. Le premier AT4 du serveur en faisait 42,36, sa vraie taille
-- par rapport au personnage. L'agrandissement est fait a l'affichage, le modele ne change pas.
T.Scale = {marnal_at4=1.371, marnal_at4_2=1.371}
T.Pivot = {marnal_at4=Vector(-11.93,-0.04,1.78)*T.Scale.marnal_at4, marnal_rpg26=Vector(-1.17,0,7.11)}
T.Pivot.marnal_at4_2 = T.Pivot.marnal_at4
local event = "MarnalSpentTube"
-- Vue subjective : la mise en place commence quand le tube entre dans le champ et remplit tout le delai ready.
function T.Ready(w,seq,skip,length)
    local ready = T.Times[w:GetClass()].ready
    -- Le debut de la sequence est hors champ : on la fait commencer plus tot en reculant son heure de depart
    -- (le client deduit la position de la sequence de cette heure, SetCycle seul est sans effet).
    local rate = (1-skip)*length/ready
    local ok, id = w:SendViewModelSeq(seq,rate)
    w:SetNextIdleAnim(CurTime()+ready)
    local owner = w:GetOwner()
    local vm = IsValid(owner) and owner:IsPlayer() and owner:GetViewModel()
    if IsValid(vm) then
        vm:SetCycle(skip)
        if CLIENT then vm:SetAnimTime(CurTime()-skip*length/rate) end
    end
    return ok, id, TFA.Enum.ANIMATION_SEQ
end

if SERVER then
    util.AddNetworkString(event)
    -- Le tube vide quitte la main : les clients le font tomber depuis la position ou ils le dessinent.
    function T.Release(w,ply)
        net.Start(event)
        net.WriteEntity(w)
        net.SendPVS(ply:GetShootPos())
        timer.Simple(0.2,function() if IsValid(w) then w:SetNoDraw(true) end end)
    end
    return
end

local HALF = {marnal_at4=21.2, marnal_at4_2=21.2, marnal_rpg26=18}
local function ease(t) t = math.Clamp(t,0,1) return t*t*(3-2*t) end
local function span(t,a,b) return ease((t-a)/(b-a)) end
-- w_rpg26 porte un os R_Hand : le moteur le soude a la main du joueur et ignore le decalage TFA.
local welds, tubeBones = {}, {}
local function weld(class)
    if welds[class] ~= nil then return welds[class] end
    local mdl = ClientsideModel(weapons.GetStored(class).WorldModel)
    if not IsValid(mdl) then return end
    mdl:SetNoDraw(true)
    mdl:SetPos(vector_origin)
    mdl:SetAngles(angle_zero)
    mdl:SetupBones()
    local bone = mdl:LookupBone("ValveBiped.Bip01_R_Hand")
    local matrix = bone and mdl:GetBoneMatrix(bone)
    welds[class] = matrix and matrix:GetInverseTR() or false
    tubeBones[class] = {}
    for i = 0,mdl:GetBoneCount()-1 do tubeBones[class][i] = mdl:GetBoneMatrix(i) end
    mdl:Remove()
    return welds[class]
end
-- Pose de l'arme dans la main droite : os soude, sinon meme calcul que WorldModelOffsetUpdate. Renvoie le centre du tube.
local function weaponPose(class,hand)
    local welded = weld(class)
    if welded then
        local matrix = hand*welded
        local ang = matrix:GetAngles()
        return LocalToWorld(T.Pivot[class],angle_zero,matrix:GetTranslation(),ang), ang
    end
    local offset = weapons.GetStored(class).Offset
    local pos, ang = hand:GetTranslation(), hand:GetAngles()
    pos = pos+ang:Forward()*offset.Pos.Forward+ang:Right()*offset.Pos.Right+ang:Up()*offset.Pos.Up
    ang:RotateAroundAxis(ang:Up(),offset.Ang.Up)
    ang:RotateAroundAxis(ang:Right(),offset.Ang.Right)
    ang:RotateAroundAxis(ang:Forward(),offset.Ang.Forward)
    return LocalToWorld(T.Pivot[class],angle_zero,pos,ang), ang
end
local function turn(a,b)
    local axis, ang = a:Cross(b), Angle()
    if axis:LengthSqr() > 0.00000001 then
        axis:Normalize()
        ang:RotateAroundAxis(axis,math.deg(math.acos(math.Clamp(a:Dot(b),-1,1))))
    end
    return ang
end
-- Prise relevee sur photos et manuels (FM 3-23.25, manuel RPG-26 de 1993). Repere du tube : X bouche, Y gauche, Z haut, origine au centre.
-- at : poignet, x : sens des doigts, y : dos de la main, flex : flexion cumulee des trois phalanges depuis le plat de la main.
-- AT4 : gauche au poing sur la poignee avant, droite sur le flanc droit a hauteur du mecanisme, doigts par-dessus.
-- RPG-26 : gauche paume dessous entre guidon et hausse, droite sur le flanc droit, index vers le levier.
-- head : centre du tube devant la tete. hip : sans viser, tete droite. aim : en visant, la tete vient sur le viseur.
-- side : tube a droite de la tete, rest : au-dessus de l'epaule, roll : roulis du tube.
-- neck : roulis et flexion du cou, tilt : roulis, flexion et rotation de la tete vers le tube.
T.Grip = {
    marnal_at4 = {on=2.6, head=2.5,
        hip={side=7.8, rest=3.5, roll=0, neck={0,0}, tilt={0,0,0}},
        aim={side=6.5, rest=3.15, roll=-2, neck={5,1}, tilt={5,6,18}},
        R={at=Vector(1.68,-3.32,-2.17), x=Vector(0.241,0.116,0.964), y=Vector(-0.089,-0.986,0.141), flex={{60,70,75}, {60,70,75}, {60,70,75}, {60,70,75}}},
        L={at=Vector(13.3,2.65,-5.08), x=Vector(0.935,-0.327,0.14), y=Vector(0.33,0.944,0), flex={{80,90,145}, {80,90,145}, {80,90,145}, {80,90,145}}}},
    marnal_rpg26 = {on=1.6, head=2.5,
        hip={side=7.8, rest=4, roll=0, neck={0,0}, tilt={0,0,0}},
        aim={side=5.75, rest=4, roll=-18, neck={6,-7}, tilt={8,0,18}},
        R={at=Vector(0.692,-3.17,-2.19), x=Vector(0.241,0.116,0.964), y=Vector(-0.089,-0.986,0.141), flex={{65,70,75}, {65,70,75}, {65,70,75}, {65,70,75}}},
        L={at=Vector(8.55,2.46,-3.6), x=Vector(0.279,-0.931,0.233), y=Vector(0,-0.243,-0.97), flex={{35,60,85}, {35,60,85}, {35,60,85}, {35,60,85}, thumb=true}}}
}
T.Grip.marnal_at4_2 = T.Grip.marnal_at4
local function hand(g)
    local x = g.x:GetNormalized()
    local y = (g.y-x*g.y:Dot(x)):GetNormalized()
    local m = Matrix()
    m:SetForward(x)
    m:SetRight(-y)
    m:SetUp(x:Cross(y))
    m:SetTranslation(g.at)
    return m
end
local function gripOf(class)
    local g = T.Grip[class]
    if not g.right then
        g.right, g.left = hand(g.R), hand(g.L)
        g.inverse = g.right:GetInverseTR()
    end
    return g
end
-- Posture entre les deux, selon l'avancee de la visee.
local function posture(ply,class)
    local g, k = T.Grip[class], ease(ply.mrpTubeAim or 0)
    if k <= 0 then return g.hip end
    if k >= 1 then return g.aim end
    local a, b, neck, tilt = g.hip, g.aim, {}, {}
    for i = 1,2 do neck[i] = Lerp(k,a.neck[i],b.neck[i]) end
    for i = 1,3 do tilt[i] = Lerp(k,a.tilt[i],b.tilt[i]) end
    return {side=Lerp(k,a.side,b.side), rest=Lerp(k,a.rest,b.rest), roll=Lerp(k,a.roll,b.roll), neck=neck, tilt=tilt}
end
local function rigid(pos,ang)
    local m = Matrix()
    m:SetAngles(ang)
    m:SetTranslation(pos)
    return m
end
-- Portion k de la rotation qui amene la matrice a sur la matrice b, sans deplacement.
local function partial(a,b,k)
    local full = b*a:GetInverseTR()
    local f, l, u = full:GetForward(), -full:GetRight(), full:GetUp()
    local axis = Vector(l.z-u.y,u.x-f.z,f.y-l.x)
    local size = axis:Length()
    local ang = Angle()
    if size > 0.0001 then ang:RotateAroundAxis(axis/size,k*math.deg(math.atan2(size,f.x+l.y+u.z-1))) end
    local m = Matrix()
    m:SetAngles(ang)
    return m
end
-- Rotation de from vers to : l'axe du tube bascule par-dessus l'epaule, puis le roulis restant est reparti.
local function swing(k,from,to)
    local a, b = from:Forward(), to:Forward()
    local axis = a:Cross(b)
    local total = math.deg(math.acos(math.Clamp(a:Dot(b),-1,1)))
    if axis:LengthSqr() < 0.0001 then axis = from:Right() end
    axis:Normalize()
    local full = Angle(from.p,from.y,from.r)
    full:RotateAroundAxis(axis,total)
    local roll = math.deg(math.atan2(full:Up():Cross(to:Up()):Dot(b),full:Up():Dot(to:Up())))
    local ang = Angle(from.p,from.y,from.r)
    ang:RotateAroundAxis(axis,total*k)
    ang:RotateAroundAxis(ang:Forward(),roll*k)
    return ang
end

local ARMS = {}
for _,side in ipairs({"R","L"}) do
    ARMS[side] = {"ValveBiped.Bip01_"..side.."_UpperArm","ValveBiped.Bip01_"..side.."_Forearm","ValveBiped.Bip01_"..side.."_Hand","ValveBiped.Bip01_"..side.."_Clavicle"}
end
local rigs = {}
-- Le jeu repond "pas de parent" (-1) pour un os qu'il n'a pas calcule dans la passe en cours : un squelette lu a ce moment laisse les doigts en arriere.
-- On ne garde donc qu'un squelette complet, et on verifie que ses os sont bien ceux du joueur.
local function same(ply,known)
    for bone,probe in pairs(known.probes) do
        local parent = ply:GetBoneParent(bone)
        if ply:GetBoneName(bone) ~= probe[1] or parent ~= probe[2] and parent ~= -1 then return false end
    end
    return true
end
local function rig(ply)
    local model = ply:GetModel()
    local known = rigs[model]
    if known and known.count == ply:GetBoneCount() and same(ply,known) then return known end
    local sure = true
    known = {probes={}, count=ply:GetBoneCount(), spine=ply:LookupBone("ValveBiped.Bip01_Spine2")}
    if not known.spine then return end
    for side,names in pairs(ARMS) do
        local arm = {upper=ply:LookupBone(names[1]), elbow=ply:LookupBone(names[2]), hand=ply:LookupBone(names[3]), clavicle=ply:LookupBone(names[4]), bones={}}
        if not arm.upper or not arm.elbow or not arm.hand then return end
        for bone = 0,known.count-1 do
            local parent = bone
            while parent and parent >= 0 do
                if parent == arm.hand then arm.bones[bone] = 3 break end
                if parent == arm.elbow then arm.bones[bone] = 2 break end
                if parent == arm.upper then arm.bones[bone] = 1 break end
                if parent == arm.clavicle then arm.bones[bone] = 0 break end
                parent = ply:GetBoneParent(parent)
            end
        end
        arm.fingers = {}
        for finger = 1,4 do
            local name = "ValveBiped.Bip01_"..side.."_Finger"..finger
            local a, b, c = ply:LookupBone(name), ply:LookupBone(name.."1"), ply:LookupBone(name.."2")
            if a and b then arm.fingers[#arm.fingers+1] = {a,b,c} end
        end
        local thumb = "ValveBiped.Bip01_"..side.."_Finger0"
        for finger = 0,4 do
            local name = "ValveBiped.Bip01_"..side.."_Finger"..finger
            local bone = ply:LookupBone(name)
            if bone then
                known.probes[bone] = {name,ply:GetBoneParent(bone)}
                if arm.bones[bone] ~= 3 then sure = false end
            end
        end
        arm.thumb = {ply:LookupBone(thumb), ply:LookupBone(thumb.."1"), ply:LookupBone(thumb.."2")}
        known[side] = arm
    end
    local neck, head = ply:LookupBone("ValveBiped.Bip01_Neck1"), ply:LookupBone("ValveBiped.Bip01_Head1")
    known.neck, known.head, known.above = neck, head, {}
    for bone = 0,known.count-1 do
        local parent = bone
        while parent and parent >= 0 do
            if parent == head then known.above[bone] = 2 break end
            if parent == neck then known.above[bone] = 1 break end
            parent = ply:GetBoneParent(parent)
        end
    end
    if not sure then rigs[model] = nil return end
    rigs[model] = known
    return known
end
-- Rotation qui amene le repere (direction, charniere) d'un segment sur un autre.
local function frame(dir,hinge)
    hinge = hinge-dir*hinge:Dot(dir)
    hinge:Normalize()
    local m = Matrix()
    m:SetForward(dir)
    m:SetUp(hinge)
    m:SetRight(-hinge:Cross(dir))
    return m
end
local function around(rotation,from,to)
    rotation:SetTranslation(vector_origin)
    rotation:SetTranslation(to-rotation*from)
    return rotation
end
-- Bras anatomique : la clavicule accompagne, le coude plie autour de sa seule charniere, le poignet revient dans l'axe.
-- pole est le cote ou part le coude, bend son poids, shrug la rotation de la clavicule, wrist le redressement du poignet,
-- curl la fermeture des doigts en degres par phalange, palm la direction du tube depuis le poignet.
-- Rien n'est garde d'une image a l'autre.
-- Pouce de la main ouverte, le long du tube : direction et charniere de chaque phalange dans la main.
local THUMB = {{Vector(0.82,-0.27,0.5), Vector(0.26,0.96,0.1)}, {Vector(0.54,-0.22,0.81), Vector(0.25,0.96,0.09)}, {Vector(0.97,-0.23,-0.1), Vector(0.24,0.97,0.1)}}
local function reach(ply,arm,target,pole,bend,shrug,wrist,curl,palm,final,hold,flex)
    local upper, elbow, hand = ply:GetBoneMatrix(arm.upper), ply:GetBoneMatrix(arm.elbow), ply:GetBoneMatrix(arm.hand)
    if not upper or not elbow or not hand then return end
    local s, e, h = upper:GetTranslation(), elbow:GetTranslation(), hand:GetTranslation()
    local l1, l2 = (e-s):Length(), (h-e):Length()
    local d1, d2 = (e-s):GetNormalized(), (h-e):GetNormalized()
    local own = elbow:GetUp()
    local cross = d1:Cross(d2)
    if cross:LengthSqr() > 0.04 then arm.sign = cross:Dot(own) < 0 and -1 or 1 end
    own = own*(arm.sign or -1)
    local collar
    local clavicle = arm.clavicle and ply:GetBoneMatrix(arm.clavicle)
    local from = s
    if clavicle and shrug then
        collar = Matrix()
        collar:SetAngles(shrug)
        around(collar,clavicle:GetTranslation(),clavicle:GetTranslation())
        s = collar*s
    end
    local delta = target-s
    local dist = math.Clamp(delta:Length(),(l1+l2)*0.36,(l1+l2)*0.985)
    local dir = delta:GetNormalized()
    local axis = own*(1-bend)+pole:Cross(dir):GetNormalized()*bend
    local side = dir:Cross(axis)
    if side:LengthSqr() < 0.0001 then side = dir:Cross(own) end
    side:Normalize()
    axis = side:Cross(dir)
    local along = (l1*l1-l2*l2+dist*dist)/(2*dist)
    local newE = s+dir*along+side*math.sqrt(math.max(0,l1*l1-along*along))
    local newH = s+dir*dist
    -- Le bras ne prend que la moitie de la torsion, l'avant-bras le reste : la manche ne se vrille pas a l'epaule.
    local n1 = (newE-s):GetNormalized()
    local swung = Matrix()
    swung:SetAngles(turn(d1,n1))
    local plain = swung*own
    local twist = Angle()
    twist:RotateAroundAxis(n1,math.deg(math.atan2(plain:Cross(axis):Dot(n1),plain:Dot(axis)))*(1-0.5*bend))
    local first = Matrix()
    first:SetAngles(twist)
    first = around(first*swung,from,s)
    local second = around(frame((newH-newE):GetNormalized(),axis)*frame(d2,own):GetInverseTR(),e,newE)
    local third = second
    if wrist and wrist > 0 then
        local bent = (second*hand):GetForward()
        local toward = (newH-newE):GetNormalized()
        if palm then toward = (toward+palm):GetNormalized() end
        local straight = LerpVector(wrist,bent,toward):GetNormalized()
        third = Matrix()
        third:SetAngles(turn(bent,straight))
        third = around(third*second,h,newH)
    end
    if final and hold > 0 then
        -- La main prend l'orientation de la prise ; l'avant-bras absorbe la moitie de sa rotation sur lui-meme.
        local fix = partial(third*hand,final,hold)
        local n2 = (newH-newE):GetNormalized()
        local spun = fix*own
        local flat, spunFlat = (own-n2*own:Dot(n2)):GetNormalized(), (spun-n2*spun:Dot(n2)):GetNormalized()
        local roll = Angle()
        roll:RotateAroundAxis(n2,0.5*math.deg(math.atan2(flat:Cross(spunFlat):Dot(n2),flat:Dot(spunFlat))))
        local rolled = Matrix()
        rolled:SetAngles(roll)
        third = around(fix*third,h,newH)
        second = around(rolled*second,e,newE)
    end
    local moved = {}
    for bone,segment in pairs(arm.bones) do
        local matrix = ply:GetBoneMatrix(bone)
        local by = segment == 3 and third or segment == 2 and second or segment == 1 and first or collar
        if matrix and by then moved[bone] = by*matrix end
    end
    if curl and curl > 0 then
        for _,finger in ipairs(arm.fingers) do
            local a, b = moved[finger[1]], moved[finger[2]]
            local flex = a and b and a:GetUp()
            if flex then
                if a:GetForward():Cross(b:GetForward()):Dot(flex) < 0 then flex = -flex end
                local bend = Matrix()
                for i,bone in ipairs(finger) do
                    local matrix = moved[bone]
                    if not matrix then break end
                    matrix = bend*matrix
                    local ang = Angle()
                    ang:RotateAroundAxis(flex,curl)
                    local own = Matrix()
                    own:SetAngles(ang)
                    around(own,matrix:GetTranslation(),matrix:GetTranslation())
                    moved[bone] = own*matrix
                    bend = own*bend
                end
            end
        end
    end
    if flex and hold > 0 and moved[arm.hand] then
        -- Doigts poses autour du tube : flexion autour de Z de la main, vers la paume (-Y).
        local palmar = moved[arm.hand]
        local inverse = palmar:GetInverseTR()
        for i,finger in ipairs(arm.fingers) do
            local at
            for j,bone in ipairs(finger) do
                local matrix = moved[bone]
                if not matrix then break end
                local own = inverse*matrix
                local a = math.rad(flex[i] and flex[i][j] or flex[1][j])
                local f, u = Vector(math.cos(a),-math.sin(a),0), own:GetUp()
                u = (u-f*u:Dot(f)):GetNormalized()
                local want = Matrix()
                want:SetForward(f)
                want:SetUp(u)
                want:SetRight(-u:Cross(f))
                local bent = partial(own,want,hold)*own
                bent:SetTranslation(at or own:GetTranslation())
                local after = finger[j+1] and moved[finger[j+1]]
                if after then at = bent*(own:GetInverseTR()*(inverse*after:GetTranslation())) end
                moved[bone] = palmar*bent
            end
        end
    end
    if flex and flex.thumb and hold > 0 and moved[arm.hand] then
        local palmar = moved[arm.hand]
        local inverse = palmar:GetInverseTR()
        local at
        for j,part in ipairs(THUMB) do
            local bone = arm.thumb[j]
            local matrix = bone and moved[bone]
            if not matrix then break end
            local own = inverse*matrix
            local f, u = part[1]:GetNormalized(), part[2]
            u = (u-f*u:Dot(f)):GetNormalized()
            local want = Matrix()
            want:SetForward(f)
            want:SetUp(u)
            want:SetRight(-u:Cross(f))
            local bent = partial(own,want,hold)*own
            bent:SetTranslation(at or own:GetTranslation())
            local after = arm.thumb[j+1] and moved[arm.thumb[j+1]]
            if after then at = bent*(own:GetInverseTR()*(inverse*after:GetTranslation())) end
            moved[bone] = palmar*bent
        end
    end
    for bone,matrix in pairs(moved) do ply:SetBoneMatrix(bone,matrix) end
    return newH
end

-- Reperes dans Spine2 : X vers la tete, -Y vers le dos, -Z vers la droite.
local LOW_R, LOW_L = Vector(-10,10,-13), Vector(-13,7,10)
-- Points de passage de la main : devant l'epaule, puis au-dessus et a l'exterieur, jamais au ras du corps.
local FRONT, OVER = Vector(8,18,-19), Vector(28,8,-19)
-- Cote ou part le coude : le long du corps, puis sur le cote a hauteur de tete, puis devant en redescendant.
local DOWN_R, DOWN_L = Vector(-1,-0.3,-0.25), Vector(-0.6,-0.6,0.5)
local BACK_R, FORE_R = Vector(0.5,0.25,-0.83), Vector(-0.4,0.5,-0.75)
local function bezier(k,a,b,c,d)
    local n = 1-k
    return a*(n*n*n)+b*(3*n*n*k)+c*(3*n*k*k)+d*(k*k*k)
end
-- Quand le jeu vise un joueur ou le dessine de loin, il ne prepare qu'une partie des os : les autres sont illisibles et
-- refusent l'ecriture. Il faut les huit os des bras, sinon l'image garde la pose du jeu. Doigts et manches illisibles
-- ne servent pas a cette passe : reach les saute.
local function ready(ply,bones)
    for _,side in ipairs({"R","L"}) do
        local arm = bones[side]
        if not ply:GetBoneMatrix(arm.upper) or not ply:GetBoneMatrix(arm.elbow) or not ply:GetBoneMatrix(arm.hand) then return false end
        if arm.clavicle and not ply:GetBoneMatrix(arm.clavicle) then return false end
    end
    return true
end
-- Place voulue du tube a l'epaule. L'axe vient de l'animation de visee, la hauteur de l'epaule, le recul et l'ecart de la tete.
-- Dessus de l'epaule droite dans Spine2 : fixe sur le buste, l'articulation descend quand le joueur s'accroupit.
local SHOULDER = Vector(10.3,2.4,-7.9)
local function shouldered(ply,bones,class,weight,right)
    local pos, ang = weaponPose(class,right)
    if weight <= 0 then return pos, ang end
    local head, arm = ply:GetBoneMatrix(bones.head or -1), ply:GetBoneMatrix(bones.spine)
    if not head or not arm then return pos, ang end
    local g, stance = gripOf(class), posture(ply,class)
    local level = Angle(ang.p,ang.y,0)
    local f, l, u = level:Forward(), -level:Right(), level:Up()
    local h, a = head:GetTranslation(), arm*SHOULDER
    local low = math.Clamp((T.HeadOver-(h-a):Dot(u))*1.8,0,1.1)
    local want = f*(h:Dot(f)+g.head)+l*(h:Dot(l)-stance.side)+u*(a:Dot(u)+stance.rest-low)
    level = Angle(ang.p,ang.y,stance.roll)
    if weight >= 1 then return want, level end
    local old = rigid(pos,ang)
    return LerpVector(weight,pos,want), (partial(old,rigid(want,level),weight)*old):GetAngles()
end
-- En visant, le cou puis la tete viennent vers le viseur : roulis autour du tube, flexion vers l'avant, rotation vers le tube.
local function lean(ply,bones,ang,weight,class)
    local neck, head = bones.neck and ply:GetBoneMatrix(bones.neck), bones.head and ply:GetBoneMatrix(bones.head)
    local stance = posture(ply,class)
    if not neck or not head or weight <= 0 or stance == T.Grip[class].hip then return end
    local level = Angle(ang.p,ang.y,0)
    local f, r, u = level:Forward(), level:Right(), level:Up()
    local first, second = Angle(), Angle()
    first:RotateAroundAxis(f,stance.neck[1]*weight)
    first:RotateAroundAxis(r,-stance.neck[2]*weight)
    second:RotateAroundAxis(u,-stance.tilt[3]*weight)
    second:RotateAroundAxis(f,stance.tilt[1]*weight)
    second:RotateAroundAxis(r,-stance.tilt[2]*weight)
    local low, high = Matrix(), Matrix()
    low:SetAngles(first)
    around(low,neck:GetTranslation(),neck:GetTranslation())
    high:SetAngles(second)
    local top = low*head:GetTranslation()
    high = around(high,top,top)*low
    local moved = {}
    for bone,part in pairs(bones.above) do
        local matrix = ply:GetBoneMatrix(bone)
        if matrix then moved[bone] = (part == 2 and high or low)*matrix end
    end
    for bone,matrix in pairs(moved) do ply:SetBoneMatrix(bone,matrix) end
end
local ELBOW_R, ELBOW_L = Vector(-0.15,-0.55,-0.85), Vector(-0.1,0.35,-0.95)
-- Le tube dessine suit la main droite : on retient sa place par rapport a la main posee.
local function attach(ply,bones,tube,want,got,palm)
    local hand = ply:GetBoneMatrix(bones.R.hand)
    if not hand then return end
    local placed = rigid(tube:GetTranslation()+(got and got-want or vector_origin),tube:GetAngles())
    if palm then
        -- La paume a tourne autour du tube : il reste au creux de la main.
        local g = T.Grip[palm]
        local on = Vector(g.on,0,0)
        placed:SetTranslation(placed:GetTranslation()+hand*(g.inverse*on)-placed*on)
    end
    ply.mrpTubeRel = hand:GetInverseTR()*placed
end
-- La radio, les soins ou un salut prennent la main gauche : on la leur laisse.
local function leftTaken(ply)
    if ply:GetNW2Bool("ParadoxMRP:RadioTx") then return true end
    local radio = ParadoxMRP and ParadoxMRP.Radio
    return radio and radio.InHand and radio.InHand(ply) or false
end
-- Les deux mains sur le tube, hors du geste.
local function keep(ply,class,weight)
    local bones = rig(ply)
    if not bones or not ready(ply,bones) then return end
    local g = gripOf(class)
    local pos, ang = shouldered(ply,bones,class,weight,ply:GetBoneMatrix(bones.R.hand))
    local tube = rigid(pos,ang)
    lean(ply,bones,ang,weight,class)
    for side,elbow in pairs({R=ELBOW_R,L=ELBOW_L}) do
        if side == "R" or not leftTaken(ply) then
            local arm = bones[side]
            local now = ply:GetBoneMatrix(arm.hand)
            local want = tube*(side == "R" and g.right or g.left)
            local at = LerpVector(weight,now:GetTranslation(),want:GetTranslation())
            local got = reach(ply,arm,at,tube*elbow-pos,weight,nil,0,0,nil,want,weight,g[side].flex)
            if side == "R" then attach(ply,bones,tube,at,got) end
        end
    end
end
T.Keep = keep
-- Calcul des bras, repris par la tenue de l'Igla (marnal_antiaerien).
T.Bras = {rig=rig, ready=ready, reach=reach}
local function build(ply,state)
    local t = CurTime()-state.start
    local time = T.Times[state.class]
    if t < time.lower or t > time.seat then state.carry = nil return end
    local bones = rig(ply)
    local spine = bones and ply:GetBoneMatrix(bones.spine)
    if not spine or not ready(ply,bones) then return end
    state.carry = nil
    local sp, sa = spine:GetTranslation(), spine:GetAngles()
    local function world(v) return (LocalToWorld(v,angle_zero,sp,sa)) end
    local right, left = ply:GetBoneMatrix(bones.R.hand), ply:GetBoneMatrix(bones.L.hand)
    local rh, lh = right:GetTranslation(), left:GetTranslation()
    -- weight : part de la vraie tenue des deux mains dans la visee d'ou part le geste et ou il finit.
    local grips, weight = gripOf(state.class), ply.mrpTubeHold or 0
    local gunPos, gunAng = shouldered(ply,bones,state.class,weight,right)
    local function holds()
        local tube = rigid(gunPos,gunAng)
        rh = LerpVector(weight,rh,tube*grips.right:GetTranslation())
        lh = LerpVector(weight,lh,tube*grips.left:GetTranslation())
    end
    holds()
    -- A l'echange, l'animation du joueur passe un instant par une pose sans arme : la visee d'avant sert de but.
    local aim = state.aim
    if t < time.swap-0.05 or not aim then
        aim = aim or {}
        state.aim = aim
        aim.gun, aim.ang = WorldToLocal(gunPos,gunAng,sp,sa)
        aim.right = WorldToLocal(rh,angle_zero,sp,sa)
        aim.left = WorldToLocal(lh,angle_zero,sp,sa)
    else
        local live = span(t,time.swap+0.3,time.seat)
        local pos, ang = LocalToWorld(aim.gun,aim.ang,sp,sa)
        gunPos, gunAng = LerpVector(live,pos,gunPos), swing(live,ang,gunAng)
        rh, lh = LerpVector(live,world(aim.right),rh), LerpVector(live,world(aim.left),lh)
    end
    local down = span(t,time.lower,time.release-0.1)
    local wantR, wantL = LerpVector(down,rh,world(LOW_R)), LerpVector(down,lh,world(LOW_L))
    local cheek = 1-span(t,time.lower,time.lower+0.35)
    if state.spare then cheek = cheek+span(t,time.seat-0.3,time.seat) end
    lean(ply,bones,gunAng,weight*cheek,state.class)
    -- Le tube vide descend avec la main droite, qui garde sa prise jusqu'au lacher.
    local held = weight*(1-span(t,time.release,time.release+0.25))
    -- Bras baisse, la paume tourne autour du tube : le poignet reste droit.
    local firm = held*(1-T.Loose*down)
    local elbowR = LerpVector(down,rigid(vector_origin,gunAng)*ELBOW_R,world(DOWN_R)-sp)
    local elbowL = LerpVector(down,rigid(vector_origin,gunAng)*ELBOW_L,world(DOWN_L)-sp)
    local final
    if held > 0 then
        local ang = swing(down,gunAng,frame((world(T.LowAxis[state.class])-sp):GetNormalized(),sa:Forward()):GetAngles())
        local tube = rigid(vector_origin,ang)
        -- Il s'ecarte du corps en passant l'epaule.
        local at = LerpVector(down,rh,world(T.Low[state.class]))+(world(T.Drop[state.class])-sp)*math.sin(math.pi*down)
        tube:SetTranslation(at-tube*grips.right:GetTranslation())
        wantR = LerpVector(held,wantR,at)
        final = tube
    end
    local function lowered(got)
        -- Le message du lacher arrive un peu apres : le tube reste en main jusque-la.
        if t > time.release+0.3 then ply.mrpTubeRel = nil end
        if final and t <= time.release+0.25 then attach(ply,bones,final,wantR,got,state.class) end
    end
    if not state.spare then
        -- Aucun second tube : les bras reviennent a l'animation du joueur.
        local back = 1-span(t,time.swap+0.05,time.swap+0.5)
        wantR = LerpVector(back,rh,wantR)
        lowered(reach(ply,bones.R,wantR,elbowR,math.max(down*back,held),nil,0,0,nil,final and final*grips.right,firm,grips.R.flex))
        reach(ply,bones.L,LerpVector(back,lh,wantL),elbowL,math.max(down*back,weight*(1-span(t,time.lower,time.lower+0.3))),nil,0,0,nil,rigid(gunPos,gunAng)*grips.left,weight*(1-span(t,time.lower,time.lower+0.3)),grips.L.flex)
        return
    end
    local class = state.class
    local fit, fitAng = T.BackPose(ply,class)
    local backPos, backAng = LocalToWorld(fit,fitAng,sp,sa)
    -- Prise pres du bout du haut, aussi haut que le bras l'atteint sans se tendre. Choisie une fois.
    local side = world(T.GripSide)-sp
    if not state.grip then
        local top = ply:GetBoneMatrix(bones.R.upper)
        local fore = ply:GetBoneMatrix(bones.R.elbow)
        local s, e = top:GetTranslation(), fore:GetTranslation()
        local long = (e-s):Length()+(rh-e):Length()
        state.grip = 0.4
        for k = 0.8,0.4,-0.04 do
            if (backPos+backAng:Forward()*(HALF[class]*k)+side-s):Length() < long*T.Stretch then state.grip = k break end
        end
    end
    local gripBack = WorldToLocal(backPos+backAng:Forward()*(HALF[class]*state.grip)+side,angle_zero,backPos,backAng)
    local grab = LocalToWorld(gripBack,angle_zero,backPos,backAng)
    local along = math.Clamp((t-time.grab-0.02)/(time.seat-time.grab-0.02),0,1)
    local lift = ease(along)
    -- La clavicule monte et recule avec la main, puis revient.
    local raise = span(t,time.release+0.15,time.grab)*(1-ease((lift-0.25)/0.75))
    local shrug = Angle()
    shrug:RotateAroundAxis(sa:Right(),T.Shrug*raise)
    if t < time.grab then
        -- La main part franchement et ralentit derriere l'epaule, la ou le poignet tourne le plus.
        local k = math.Clamp((t-time.release+0.05)/(time.grab-time.release+0.05),0,1)
        k = Lerp(T.Even,ease(k),1-(1-k)^T.Brake)
        local want = bezier(k,wantR,world(FRONT),world(OVER),grab)
        local got = reach(ply,bones.R,want,LerpVector(k,elbowR,world(BACK_R)-sp),math.max(down,held),shrug,k,T.Curl*span(k,0.85,1),side:GetNormalized()*(-T.Palm*k),final and final*grips.right,firm,grips.R.flex)
        lowered(got and got+wantR-want)
    else
        -- Le tube glisse vers le haut, puis passe par-dessus l'epaule. La main ne le quitte pas.
        local top = backPos+backAng:Forward()*T.Slide[class]
        local pos = LerpVector(lift,LerpVector(lift,backPos,top),LerpVector(lift,top,gunPos))+(world(T.Clear[class])-sp)*math.sin(math.pi*lift)
        local ang = swing(lift,backAng,gunAng)
        local gripGun = WorldToLocal(rh,angle_zero,gunPos,gunAng)
        -- La main droite ne bouge pas sur le tube tant que la gauche ne le soutient pas, puis descend a la poignee.
        local hold = ease((along-T.Hold)/(1-T.Hold))
        local palm = WorldToLocal(side,angle_zero,vector_origin,backAng)
        palm = LocalToWorld(palm,angle_zero,vector_origin,ang):GetNormalized()*(-T.Palm*(1-hold))
        local grip = LerpVector(hold,gripBack,gripGun)
        -- La main contourne le tube par l'exterieur, pas devant le visage.
        local want = LocalToWorld(grip,angle_zero,pos,ang)+(world(T.Around)-sp)*math.sin(math.pi*hold)
        local got = reach(ply,bones.R,want,LerpVector(hold*weight,world(LerpVector(ease(lift/0.7),BACK_R,FORE_R))-sp,rigid(vector_origin,gunAng)*ELBOW_R),math.max(1-hold,weight),shrug,1-hold,T.Curl*(1-hold),palm,rigid(pos,ang)*grips.right,weight*hold,grips.R.flex)
        if got then pos = pos+got-want end
        -- Des qu'il quitte le dos, le tube vient au creux de la paume et y reste.
        local palmar = got and weight > 0 and ply:GetBoneMatrix(bones.R.hand)
        if palmar then
            local gap = palmar*(grips.inverse*Vector(grips.on,0,0))-pos
            local axis = ang:Forward()
            pos = pos+(gap-axis*gap:Dot(axis))*(weight*math.max(ease(along/0.35),ease(hold*T.Press)))
        end
        state.carry, state.carryAng = pos, ang
    end
    -- La main gauche recoit le tube des qu'il passe l'epaule, avant que la droite ne descende a la poignee.
    local join = ease(along/T.Join)
    local left = wantL
    if state.carry then
        left = LocalToWorld(WorldToLocal(lh,angle_zero,gunPos,gunAng),angle_zero,state.carry,state.carryAng)
        final = rigid(state.carry,state.carryAng)
        left = LerpVector(join,wantL,left)+(world(T.Front)-sp)*math.sin(math.pi*join)
    end
    local palm = state.carry and weight*ease((join-0.5)*2) or weight*(1-span(t,time.lower,time.lower+0.3))
    local on = state.carry and final or rigid(gunPos,gunAng)
    reach(ply,bones.L,left,LerpVector(join*weight,elbowL,rigid(vector_origin,gunAng)*ELBOW_L),math.max(down*(1-join),palm),nil,0,0,nil,on*grips.left,palm,grips.L.flex)
end
-- building evite qu'un calcul d'os en relance un autre. Il retombe toujours, meme apres une erreur, signalee une seule fois.
local function pose(ply)
    if ply.mrpTubeBuilding or ply.mrpTubeFailed then return end
    local state, weight = ply.mrpTube, ply.mrpTubeHold or 0
    if not state and weight <= 0 then ply.mrpTubeRel = nil return end
    ply.mrpTubeBuilding = true
    local ok, err
    local time = state and T.Times[state.class]
    local t = state and CurTime()-state.start
    if state and t >= time.lower and t <= time.seat then ok, err = pcall(build,ply,state)
    else
        if state then state.carry = nil end
        ok = true
        if weight <= 0 then ply.mrpTubeRel = nil end
        if weight > 0 and T.Grip[ply.mrpTubeClass] then ok, err = pcall(keep,ply,ply.mrpTubeClass,weight) end
    end
    ply.mrpTubeBuilding = nil
    if ok then return end
    ply.mrpTubeFailed, ply.mrpTubeRel = true, nil
    if state then state.carry = nil end
    if not T.Warned then T.Warned = true ErrorNoHalt("[MRP] tenue du tube : "..tostring(err).."\n") end
end
-- Poignet par rapport au tube, portee du bras a la prise, montee de l'epaule, doigts, contour du visage.
T.GripSide, T.Stretch, T.Shrug = Vector(2,0.5,-3.5), 0.56, 22
T.Curl, T.Around, T.Palm = 22, Vector(-1,0,-1.5), 0.7
T.Front = Vector(-6,10,2)
T.Even, T.Brake, T.Hold, T.Join = 0.6, 1.8, 0.5, 1
T.Slide = {marnal_at4=14, marnal_rpg26=11}

-- Tete au-dessus de l'epaule, debout.
T.Press = 3
T.HeadOver = 4.4
T.Loose = 1
T.Clear = {marnal_at4=Vector(2,0,-8), marnal_rpg26=Vector(6,-4,-8)}
-- Tube vide abaisse : poignet a la ceinture, axe du tube, ecart pris en passant l'epaule.
T.Low = {marnal_at4=Vector(-4,8,-13), marnal_rpg26=Vector(-4,8,-13)}
T.LowAxis = {marnal_at4=Vector(0.2,1,0.8), marnal_rpg26=Vector(0.2,1,0.8)}
T.Drop = {marnal_at4=Vector(6,4,-9), marnal_rpg26=Vector(6,4,-9)}

-- L'arme dessinee dans la vraie prise : ses os suivent la main droite, la bouche et l'ombre avec eux.
local function place(w)
    local ply = w:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() or ply:GetActiveWeapon() ~= w then return end
    local rel, class = ply.mrpTubeRel, w:GetClass()
    if not rel or not tubeBones[class] then return end
    local hand = ply:GetBoneMatrix(ply:LookupBone("ValveBiped.Bip01_R_Hand") or -1)
    if not hand then return end
    local origin = Matrix()
    origin:SetTranslation(-T.Pivot[class])
    origin = hand*rel*origin
    local scale = T.Scale[class]
    if scale then origin:Scale(Vector(scale,scale,scale)) end
    for bone,matrix in pairs(tubeBones[class]) do
        if w:GetBoneMatrix(bone) then w:SetBoneMatrix(bone,origin*matrix) end
    end
end
-- La tenue vient et part en un quart de seconde : elle s'efface en course, arme baissee, a terre ou pendant un soin.
local HOLDS = {rpg=true, ar2=true}
local function holding(ply,w,class,state)
    if not ply:Alive() or ply:InVehicle() then return 0 end
    local medical = MarnalMedical
    if medical and (medical.IsPhysical and medical.IsPhysical(ply) or medical.IsDown and medical.IsDown(ply) or medical.IsDragging and medical.IsDragging(ply)) then return 0 end
    if state then
        local t = CurTime()-state.start
        if not state.spare and t > T.Times[state.class].release then return 0 end
        -- Pendant l'echange, l'arme passe un instant par une pose vide : la tenue ne bouge pas.
        if state.spare and t > T.Times[state.class].release then return ply.mrpTubeHold or 0 end
    end
    if not T.Grip[class] or not HOLDS[w:GetHoldType()] or w.mrpTubeDropped then return 0 end
    return 1
end
local function settle(ply,w,class,state)
    local now = CurTime()
    local goal = holding(ply,w,class,state)
    local last, seen = ply.mrpTubeHold or 0, ply.mrpTubeSeen or 0
    -- Joueur vu pour la premiere fois ou apres une absence : pas de fondu.
    local step = now-seen > 0.5 and 1 or math.max(0,now-seen)*4
    ply.mrpTubeSeen = now
    ply.mrpTubeHold = math.Approach(last,goal,step)
    -- Visee de l'arme, transmise a tous les joueurs. Des que le tireur abaisse le tube, elle retombe jusqu'a la fin de la prise.
    local sight = goal > 0 and w.GetIronSightsRaw and w:GetIronSightsRaw() and not (w.GetSprinting and w:GetSprinting())
    if state and CurTime()-state.start >= T.Times[state.class].lower then sight = false end
    ply.mrpTubeAim = math.Approach(ply.mrpTubeAim or 0,sight and 1 or 0,step)
    if T.Grip[class] then ply.mrpTubeClass = class end
    if ply.mrpTubeModel ~= ply:GetModel() then ply.mrpTubeModel, ply.mrpTubeFailed = ply:GetModel(), nil end
    if (ply.mrpTubeHold > 0 or state) and not ply.mrpTubeCallback then ply.mrpTubeCallback = ply:AddCallback("BuildBonePositions",pose) end
    if goal > 0 and IsValid(w) and T.Grip[class] and not w.mrpTubePlace then
        weld(class)
        w.mrpTubePlace = w:AddCallback("BuildBonePositions",place)
    end
end
local function stop(ply) ply.mrpTube = nil end
local function follow(ply)
    local state = ply.mrpTube
    local w = ply:GetActiveWeapon()
    local class = IsValid(w) and w:GetClass()
    local time = class and T.Times[class]
    if time or state or ply.mrpTubeHold and ply.mrpTubeHold > 0 then settle(ply,w,class,state) end
    if not state then
        if not time or not w:GetNW2Bool("MRP.TubeSpent",false) or w.mrpTubeSeen then return end
        w.mrpTubeSeen = true
        local start = ply:GetNW2Float("MRP.DrawTube",0)
        state = {class=class=="marnal_at4_2" and "marnal_at4" or class, start=start > 0 and start or CurTime(),
            spare=start > 0, weapon=w, model=ply:GetModel()}
        ply.mrpTube = state
        ply.mrpTubeFailed = nil
    end
    if state.model ~= ply:GetModel() or not ply:Alive() or ply:InVehicle() then return stop(ply) end
    if MarnalMedical and MarnalMedical.IsPhysical and MarnalMedical.IsPhysical(ply) then return stop(ply) end
    local limit = T.Times[state.class]
    local t = CurTime()-state.start
    if t > limit.seat then return stop(ply) end
    if not state.spare and ply:GetNW2Float("MRP.DrawTube",0) > 0 then
        state.spare, state.start = true, ply:GetNW2Float("MRP.DrawTube",0)
    end
    -- L'arme attendue : le tube vide jusqu'a l'echange, puis le second. Tout autre cas arrete le mouvement.
    if w == state.weapon then
        if t > limit.swap+0.5 then return stop(ply) end
    elseif time and t > limit.swap-0.3 and state.spare then
        state.taken = true
    elseif t < limit.swap-0.3 or t > limit.swap+0.5 or state.taken then
        return stop(ply)
    end
end
hook.Add("UpdateAnimation","MRP.TubeSwap",follow)

-- Vrai du tir jusqu'a la fin de l'epaulement. Ne depend que de l'heure : ne reste jamais bloque hors du champ de vision.
function T.Busy(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local now, state = CurTime(), ply.mrpTube
    if state then
        local time = T.Times[state.class]
        local t = now-state.start
        if t >= 0 and t <= (state.spare and time.seat or time.swap+0.5) then return true end
    end
    local start = ply:GetNW2Float("MRP.DrawTube",0)
    return start > 0 and now >= start and now-start <= at4.seat
end
-- Le second tube est dessine par l'armurerie tant qu'il n'est pas a l'epaule.
function T.Carried(ply)
    local state = ply.mrpTube
    if state and state.carry and CurTime()-state.start <= T.Times[state.class].seat then return state.carry, state.carryAng, state.class end
end
function T.DrawWorldModel(w,base)
    if w.mrpTubeDropped then return end
    local ply = w:GetOwner()
    local state = IsValid(ply) and ply.mrpTube
    if state and state.weapon ~= w and state.carry then return end
    base(w)
    if not w:GetNW2Bool("MRP.TubeSpent",false) or not IsValid(ply) then return end
    local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
    local hand = bone and ply:GetBoneMatrix(bone)
    if not hand then return end
    local pos, ang = weaponPose(w:GetClass(),hand)
    if ply.mrpTubeRel then
        local tube = hand*ply.mrpTubeRel
        pos, ang = tube:GetTranslation(), tube:GetAngles()
    end
    w.mrpTubePos, w.mrpTubeAng, w.mrpTubeDrawn = LocalToWorld(-T.Pivot[w:GetClass()],angle_zero,pos,ang), ang, CurTime()
end

local tubes, slot = {}, 0
net.Receive(event,function()
    local w = net.ReadEntity()
    if not IsValid(w) or w.mrpTubeDropped then return end
    w.mrpTubeDropped = true
    local ply, class = w:GetOwner(), w:GetClass()
    if not IsValid(ply) or not T.Pivot[class] then return end
    local pos, ang = w.mrpTubePos, w.mrpTubeAng
    local eyes = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
    if eyes then
        local look = Angle(0,ply:EyeAngles().y,0)
        ang = Angle(20,look.y-12,180)
        pos = ply:GetShootPos()+look:Forward()*16+look:Right()*15-Vector(0,0,26)
        pos = LocalToWorld(-T.Pivot[class],angle_zero,pos,ang)
    elseif not pos or CurTime()-(w.mrpTubeDrawn or 0) > 0.25 or EyePos():DistToSqr(pos) > 2500*2500 then return end
    local tube = ents.CreateClientProp(w:GetModel())
    if not IsValid(tube) then return end
    slot = slot%12+1
    if IsValid(tubes[slot]) then tubes[slot]:Remove() end
    tubes[slot] = tube
    local scale = T.Scale[class] or 1
    if scale ~= 1 then tube:SetModelScale(scale,0) end
    tube:SetPos(pos)
    tube:SetAngles(ang)
    tube:Spawn()
    local c, half = T.Pivot[class], HALF[class]
    tube:PhysicsInitBox(c-Vector(half,1.6*scale,1.6*scale),c+Vector(half,1.6*scale,1.6*scale))
    tube:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    local phys = tube:GetPhysicsObject()
    if not IsValid(phys) then tube:Remove() return end
    phys:SetMass(6)
    phys:SetMaterial("metal")
    phys:Wake()
    phys:SetVelocity(ply:GetVelocity()+Angle(0,ply:EyeAngles().y,0):Right()*22)
    phys:AddAngleVelocity(Vector(0,25,8))
    timer.Simple(6,function() if IsValid(tube) then tube:Remove() end end)
end)

