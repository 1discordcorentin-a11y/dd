-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_expert_kakunin.lua
-- ═══════════════════════════════════════════════════════════════
--  KAKUNIN — le geste de la coupe dans le dos (ken_expert_kakunin)
-- ═══════════════════════════════════════════════════════════════
--
-- La sequence d'execution (attack_exeution_01, 96 images a 60 i/s) commence
-- par une prise d'elan que la technique n'a pas : la disparition la remplace.
-- Le geste n'en garde que la coupe, du quart de la sequence a sa derniere
-- image, resserree sur 0,8 s, le temps de la technique a son premier niveau.
-- C'est une cadence d'image, pas une valeur de jeu : si le panneau allonge la
-- technique, le corps finit son geste et la technique continue sans lui.
--
-- Partage : le geste devient l'action « arkaia_ken_classic_action_
-- expert_kakunin_coupe », que le client doit connaitre sous le meme nom.
-- Charge APRES classic/sh_expert.lua.

local K=ARK_KEN_CLASSIC
local X=K and K.Expert
if not X or not X.Clip or not X.Sequences or not X.Sequences.attack_exeution_01 then return end

local DERNIERE=X.Sequences.attack_exeution_01[1]-1
local DEBUT,FIN,DUREE=.25*DERNIERE,.999*DERNIERE,.8
X.Clip("expert_kakunin_coupe","attack_exeution_01",{
    frame_start=DEBUT,frame_end=FIN,frames=FIN-DEBUT,fps=(FIN-DEBUT)/DUREE,duration=DUREE,blend=.045,
})
if K.RegisterTechniqueClips then K.RegisterTechniqueClips() end

