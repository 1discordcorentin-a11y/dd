-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_locomotion.lua
local K=ARK_KEN_CLASSIC
local states=setmetatable({},{__mode="k"})
-- Angle de travail PROPRE a K.Locomotion (ne pas le partager) : p et r a 0.
local LOCO_ANG=Angle(0,0,0)
-- DrivesAnimation, memorise par image cote client (voir plus bas).
local drives=setmetatable({},{__mode="k"})
local function direction(f,r)
    local af,ar=math.abs(f),math.abs(r)
    if af<8 and ar<8 then return end
    if af>ar*2.41421356 then return f>=0 and "forward" or "back" end
    if ar>af*2.41421356 then return r>=0 and "right" or "left" end
    return (f>=0 and "forward" or "back")..(r>=0 and "right" or "left")
end
-- LES PAS A DEUX LAMES. Le joueur du Kenjutsu Expert (K.Expert, voie ouverte
-- et katana de forge degaine) a ses propres poses : repos, marche, course et
-- sauts de la famille « dual ». Pas de sprint. La cadence de marche se cale
-- sur leurs propres vitesses de reference.
-- 22/11/2026 (« une seule garde ») : SEUL LE KENJUTSU EXPERT passe encore par
-- ici. Ses poses de garde (ancienne garde du classique au clic droit) et toute
-- la posture du classique a une lame (combat_idle, move_*, guard_walk_*, block,
-- sauts « single ») sont retirees : une lame est animee par ark_toshi seul
-- (repos, marche, course, parade sur F), jamais par ce relais.
local EXPERT_REF_COURSE,EXPERT_REF_MARCHE=220,95
local function NomExpert(p,dir,speed)
    -- 23/11/2026 : MARCHE FLUIDE d'ark_toshi (C.MARCHE_FLUIDE) : le vrai
    -- modele prend l'allure que montre le corps de remplacement (direction,
    -- marche, course, arret), tenue avec ses marges ; sans elle, a l'arret, il
    -- restait sur un pas (7,99 u/s contre 15) pendant que le corps revenait a
    -- la garde, et ce pas ressortait dans le fondu de retour.
    local T=Ark_Toshi
    local dA,aA
    if T and T.AllureAffichee then dA,aA=T.AllureAffichee(p) end
    if aA=="arret" then return "expert_idle" end
    if aA then return (aA=="marche" and "expert_walk_" or "expert_run_")..dA end
    if not dir then return "expert_idle" end
    -- 22/11/2026 : DEPLACEMENTS EN GARDE d'ark_toshi (C.DEPLACEMENTS_GARDE) :
    -- la course commence au meme seuil que celle du corps de remplacement
    -- (vcourse, au panel) ; la marche du jeu (200 u/s) reste une marche. Sans
    -- ark_toshi, ou cle ken_expert a 0 : 135 u/s, comme avant.
    local T=Ark_Toshi
    local seuil=T and T.SeuilCourseGarde and T.SeuilCourseGarde(p) or 135
    return (speed>=seuil and "expert_run_" or "expert_walk_")..dir
end
-- LA COURSE CHAKRA PASSE DEVANT. Le katana en main, la locomotion classique
-- repondait avant le test de course chakra de sh_movement_anims (elle est
-- consultee plus haut dans CalcMainActivity) : un coureur chakra gardait le
-- sprint sabre au poing. Meme seuil de mouvement que la-bas (10 u/s) : a
-- l'arret, le sabre garde sa pose de combat.
function K.Locomotion(p,v)
    if not K.Selected(p) or (K.PiloteToshi and K.PiloteToshi(p)) or p.ArkCombo or p:GetNWBool("Ark_KO",false)
        or (ARK_CC and ARK_CC.IsBlocked(p,"move")) or p:GetMoveType()~=MOVETYPE_WALK
        or (p:GetNWBool("IsNarutoRunning",false) and v:Length2D()>10) then
        states[p]=nil;K.AirCrouch.Reset(p);return
    end
    local X=K.Expert
    local expert=X and X.ActifCetteImage and X.ActifCetteImage(p) or false
    if not expert then states[p]=nil;K.AirCrouch.Reset(p);return end
    local extra=K.AirCrouch.Select(p,v,"dual")
    -- 18/11 : LE DOUBLE SAUT DU SERVEUR PASSE DEVANT NOS SAUTS, LE TEMPS DE SON
    -- SALTO. Nos sauts (une lame ou deux lames) repondaient avant la cascade
    -- d'ark_anims : on ne voyait jamais le salto, seulement notre boucle en
    -- l'air. Pendant le salto (ARK_ANIM_DoubleSaut, phase 1), la cascade joue ;
    -- ensuite notre boucle en l'air reprend (elle boucle), puis la reception.
    -- L'etat de nos sauts continue d'etre tenu par Select juste au-dessus.
    if extra and ARK_ANIM_DoubleSaut and not p:OnGround() and ARK_ANIM_DoubleSaut(p)==1 then states[p]=nil;return end
    local speed=v:Length2D();local name=extra
    local dir
    if not name then
        -- A l'arret, pas d'Angle ni de Vector : sous 8 u/s au sol, aucune des
        -- deux composantes ne peut atteindre 8 (avant et droite sont des
        -- vecteurs unitaires horizontaux), direction() rendrait nil.
        if speed>=7.99 then
            LOCO_ANG.y=p:EyeAngles().y
            dir=direction(v:Dot(LOCO_ANG:Forward()),v:Dot(LOCO_ANG:Right()))
        end
        name=NomExpert(p,dir,speed)
    end
    local d=K.Data[name];if not d then return end
    local s=states[p]
    if not s or s.model~=p:GetModel() or s.name~=name then
        local seq=K.SequenceId(p,d)
        if seq<0 then states[p]=nil;return end
        local phase=s and s.phase or 0
        -- L'entree en garde se joue depuis son debut, pas a la phase du pas.
        if expert and not d.loop and not d.supplemental_movement then phase=0 end
        -- 23/11/2026 : la garde de repos reprend la phase de la garde que
        -- portait le corps de remplacement (couche du haut du corps d'ark_toshi)
        if name=="expert_idle" and Ark_Toshi and Ark_Toshi.PhaseGarde then
            phase=Ark_Toshi.PhaseGarde(p,d.sequence,d.duration) or phase
        end
        s={name=name,model=p:GetModel(),seq=seq,data=d,phase=phase,last=CurTime()}
        if expert and d.locomotion then
            s.ref=name:find("expert_run_",1,true)==1 and EXPERT_REF_COURSE or EXPERT_REF_MARCHE
        end
        states[p]=s
    end
    return ACT_MP_STAND_IDLE,s.seq
end
function K.DrivesAnimation(p)
    if not IsValid(p) then return false end
    local st=p.ArkCombo
    if st and st.name:find("arkaia_ken_classic_",1,true)==1 then return true end
    local s=states[p]
    if s==nil then return false end
    -- UNE FOIS PAR IMAGE, COTE CLIENT. Huit hooks UpdateAnimation d'ark_anims
    -- posent la meme question pour le meme joueur dans la meme image : dix-sept
    -- appels moteur a chaque fois. Rien de ce qu'elle lit ne change en cours
    -- d'image (aucun de ces hooks ne change la sequence). La cle inclut l'etat :
    -- K.Locomotion peut le remplacer entre deux appels. Pas de FrameNumber cote
    -- serveur : il recalcule, comme avant.
    local f=CLIENT and FrameNumber()
    local m=drives[p]
    if f and m and m.f==f and m.s==s then return m.v end
    local v=K.Selected(p) and p:GetSequence()==s.seq
        and not p:GetNWBool("IsChargingChakra",false) and not p.Ark_PredictCharging
        and not p:GetNWBool("Ark_KO",false) and not p:GetNWBool("KibutsujiArmureActive",false)
        and p:GetNWFloat("Ark_AttackEnd",0)<=CurTime()
    if f then
        if not m then m={};drives[p]=m end
        m.f,m.s,m.v=f,s,v
    end
    return v
end
-- 16/11/2026 : cadence des foulees plafonnee (toshi_cadence_max au panel, 1,4 par defaut) : avant x3, les jambes
-- moulinaient a grande vitesse (buffs, modes). Meme plafond que le nouveau combat d'ark_toshi.
local function CadenceMax()
    local c=ARK_E and tonumber((ARK_E("toshi_cadence_max")))
    return (c and c>=1) and c or 1.4
end
function K.UpdateLocomotion(p,v)
    local s=states[p]
    if not s or not K.DrivesAnimation(p) or p.ArkCombo then return end
    if K.PiloteToshi and K.PiloteToshi(p) then states[p]=nil return end
    if s.data.supplemental_movement then return K.AirCrouch.Update(p) end
    local now=CurTime();local d=s.data
    local rate=d.locomotion and math.Clamp(v:Length2D()/(s.ref or 80),0,CadenceMax()) or 1
    s.phase=(s.phase+math.max(0,now-s.last)*rate/d.duration)%1;s.last=now
    p:SetCycle(s.phase);p:SetPlaybackRate(0);return true
end
hook.Add("UpdateAnimation","ArkaiaKenClassicLocomotion",K.UpdateLocomotion)

