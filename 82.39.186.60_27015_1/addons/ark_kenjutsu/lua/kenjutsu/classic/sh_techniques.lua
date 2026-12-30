-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/classic/sh_techniques.lua
local K=ARK_KEN_CLASSIC
K.Data=K.Data or {}
K.MobileActions={sword_draw=true,sword_sheathe=true,genin_cut=true,genin_cut_reverse=true}
-- LES TOUCHES QU'UNE ACTION ECOUTE PENDANT SON BLOCAGE. Une action non mobile
-- pose Ark_BlockActions, et le client (ark_combat, ARK_GlobalBlockActions)
-- efface alors clics et saut AVANT d'envoyer la commande : le serveur ne
-- voyait jamais le clic gauche de la visee du Faucon, ni l'espace qui
-- poursuit la frappe ascendante — « on ne peut pas la suivre », 17 septembre
-- 2026. Le client garde ces touches-la, le serveur les lit dans la commande
-- (sv_faucon.lua F.Input, sv_launcher.lua R.Input) puis les efface lui-meme.
K.KeptInputs={
    faucon_hover={[IN_ATTACK]=true,[IN_ATTACK2]=true},
    launcher={[IN_JUMP]=true},
}
--- Les touches a laisser passer pour ce joueur, ou nil.
function K.InputsToKeep(p)
    local st=IsValid(p) and p.ArkCombo
    if not st then return nil end
    local name=st.name:match("^arkaia_ken_classic_action_(.+)$")
    return name and K.KeptInputs[name] or nil
end
-- Vitesse des coupes : 900 -> 1600 (4 octobre 2026, « augmente la vitesse »).
K.GeninConfig={range=0,slashes=3,speed=1600,width=60,height=5}
-- Pente maximale d'une coupe : tan(15 degres). Au-dela, elle reste a 15 degres.
K.GeninPenteMax=math.tan(math.rad(15))
K.RueeConfig={range=1800,speed=1600,width=110,height=100,radius=450,damage=40,windup=.22,castDuration=.65}
-- Effets du Tombeau du Sabre (cl_tombeau.lua) : 1 = v7 repare s'il est publie,
-- sinon des effets complets a la place de l'envol, de la fumee et de la
-- poussiere ; 0 = toujours ces derniers. Secours de session : jamais archive
-- (OPTIMISATION §8 bis).
if CreateConVar then
    CreateConVar("ark_ken_tombeau_effets","1",FCVAR_REPLICATED,
        "Tombeau du Sabre : 1 effets aux materiaux livres, 0 effets de remplacement",0,1)
end
K.TombeauConfig={range=120,height=600,launchDamage=6,slamDamage=18,impactRadius=180,impactDamage=18,
    lift=.60,fall=.38,recovery=.25,maxDuration=4,throwRange=1000,throwSpeed=1600}

-- ── LA VITESSE DU STYLE ────────────────────────────────────────────────────
--
--  Le katana se degaine en trois quarts de seconde et se range en une seconde
--  et demie ; l'enchainement, lui, tient la cadence de ses clips. C'est juste,
--  mais c'est lourd a jouer : « on peut ameliorer la fluidite, genre quand tu
--  sors ton katana », 18 septembre 2026.
--
--  Plutot que de retoucher trente nombres, deux multiplicateurs : un pour le
--  style entier (gestes d'attaque), un pour le degainage/rangement seul. A 1
--  rien ne bouge ; a 1.5 tout va une fois et demie plus vite. Les deux se
--  reglent sur le site (categorie Kenjutsu Classic).
K.StyleConfig=K.StyleConfig or {vitesse=1,degainage=1,finisherStun=.35,hitbox=16}
local TRANSITIONS={sword_draw=true,sword_sheathe=true}
--- Le multiplicateur qui s'applique a ce geste.
function K.Vitesse(nom)
    local c=K.StyleConfig
    local v=(nom and TRANSITIONS[nom]) and c.degainage or c.vitesse
    v=tonumber(v) or 1
    return math.Clamp(v,0.5,3)
end

function K.GetVisualState(p)
    local st=IsValid(p) and p.ArkCombo
    if not st then return end
    local name=st.name:match("^arkaia_ken_classic_action_(.+)$")
    if name then return {name=name} end
end

local function Clip(name,sequence,frames,fps,hit)
    K.Data[name]={name=name,sequence=sequence,source_frames=frames+1,
        frame_start=0,frame_end=frames,frames=frames,fps=fps,duration=frames/fps,
        impact_frame=hit,blend=.045}
end
Clip("genin_cut","arkaia_m_attack_chakrakatana_a_rightslash",48,90,9)
Clip("genin_cut_reverse","arkaia_m_attack_chakrakatana_a_reversediagonalslash",42,78.75,9)

function K.RegisterTechniqueClips()
    if not ARK_COMBOS then return end
    for name,c in pairs(K.Data) do
        if c.source_frames then
        -- launcher : la pose tient tout le temps ou l'espace peut poursuivre
        -- (impact a 0.37 s puis 1.15 s de montee), sinon le blocage survit a
        -- l'action et le client ne sait plus quelle touche garder.
        local hold=({faucon_hover=4,faucon_bump=1,tombeau_fall=5,tombeau_victim=1,launcher=1.55})[name]
        -- Le geste joue plus vite ET dure moins longtemps : les deux vont
        -- ensemble, sinon la pose gele sur sa derniere image.
        local v=K.Vitesse(name)
        local duree=(hold or c.duration)/v
        ARK_COMBOS["arkaia_ken_classic_action_"..name]={classicTechnique=true,allowMovement=K.MobileActions[name]==true,duration=duree,
            clips={{seq=c.sequence,layer=1,start=0,dur=duree,rate=v,playDuration=c.duration/v,repeatCycle=c.loop,
                cycleIn=c.frame_start/(c.source_frames-1),cycleOut=c.frame_end/(c.source_frames-1),
                blendIn=c.blend,cancelAt=1}},events={}}
        end
    end
end
K.RegisterTechniqueClips()
hook.Add("Initialize","ArkaiaKenClassicTechniqueClips",K.RegisterTechniqueClips)

