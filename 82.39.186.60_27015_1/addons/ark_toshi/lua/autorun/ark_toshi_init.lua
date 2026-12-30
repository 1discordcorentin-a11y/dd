-- oink.industries
-- lua source: addons/ark_toshi/lua/autorun/ark_toshi_init.lua
-- ───────────────────────────────────────────────────────────────
-- Ark_Toshi : combat Kenjutsu (une lame) et Taijutsu expert
-- Chorégraphies coup par coup, anims, hitbox, réactions, garde, parade, brise-garde.
--  * Kenjutsu : toute lame du kenjutsu classique, dégainée. Remplace l'enchaînement, la garde et le rangement du
--    classique ; ses techniques et le coup spécial (R) restent les siens. Le Kenjutsu Expert à deux lames garde le sien.
--  * Taijutsu : en mode combat du serveur (B), mains nues, art Taijutsu + voie de l'expert (ARK_TAI_EXPERT).
--  F garde · garde + clic gauche parade · clic droit brise-garde. Dash et double saut : ceux du serveur.
-- Tests (superadmins) : ark_toshi_style [Style] [stade], ark_toshi_attaque, ark_toshi_coup <Style_1_Ground_3>
-- ───────────────────────────────────────────────────────────────

Ark_Toshi = Ark_Toshi or {}

local function Partage(f)
    if SERVER then AddCSLuaFile(f) end
    include(f)
end

Partage("ark_toshi/sh_ark_toshi_config.lua")
Partage("ark_toshi/sh_ark_toshi_durees.lua")
Partage("ark_toshi/sh_ark_toshi_anim.lua")
Partage("ark_toshi/sh_ark_toshi_mouvement.lua")
-- combat : modes (B), garde (F), parade, dash (Ctrl), postures, caméra
Partage("ark_toshi/sh_ark_toshi_combat.lua")
-- valeurs du combat publiées au panneau d'équilibrage (ARK_EQ)
Partage("ark_toshi/sh_ark_toshi_equilibrage.lua")

if SERVER then
    AddCSLuaFile("ark_toshi/cl_ark_toshi_fx.lua")
    AddCSLuaFile("ark_toshi/cl_ark_toshi_combat.lua")
    -- 21/11 : poings du nouveau combat (prédiction du coup, corps qui suit la caméra)
    AddCSLuaFile("ark_toshi/cl_ark_toshi_poings.lua")
    -- 22/11 : l'équipement porté (masque, chapeau, dos, accessoires) suit le corps du proxy
    AddCSLuaFile("ark_toshi/cl_ark_toshi_equipement.lua")
    -- 18/11 : les chorégraphies vont aussi au client (prédiction du coup du joueur local, cl_ark_toshi_combat.lua)
    AddCSLuaFile("ark_toshi/sh_ark_toshi_donnees.lua")
else
    include("ark_toshi/cl_ark_toshi_fx.lua")
    include("ark_toshi/cl_ark_toshi_combat.lua")
    include("ark_toshi/cl_ark_toshi_poings.lua")
    include("ark_toshi/cl_ark_toshi_equipement.lua")
    -- 18/11 : chorégraphies chez le client, pour prédire le coup du joueur local (quel geste, quelle durée). Leurs durées
    -- de séquences restent à part (Ark_Toshi.DureeSeqCoups) : la lecture des anims du client (DureeSeq_) lit toujours
    -- le modèle, comme avant.
    local durees = Ark_Toshi.DureeSeq
    include("ark_toshi/sh_ark_toshi_donnees.lua")
    Ark_Toshi.DureeSeqCoups = Ark_Toshi.DureeSeq
    Ark_Toshi.DureeSeq = durees
end

if SERVER then
    -- les chorégraphies servent au serveur ; le client ne s'en sert que pour prédire le coup du joueur local
    include("ark_toshi/sh_ark_toshi_donnees.lua")
    include("ark_toshi/sv_ark_toshi.lua")
    include("ark_toshi/sv_ark_toshi_combat.lua")
    -- couche commune (garde, parade, brise-garde, endurance) pour les autres styles
    include("ark_toshi/sv_ark_toshi_pvp.lua")
end

