-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_kenjutsu_load.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

KENJUTSU_TREE = KENJUTSU_TREE or {}




local KenjutsuFiles = {

    {path = "kenjutsu/sh_kenjutsu_config.lua", realm = "shared"},
    {path = "kenjutsu/sh_kenjutsu_expert_config.lua", realm = "shared"},
    -- La voie de l'expert : APRES l'arbre expert, dont elle lit le marquage.
    {path = "kenjutsu/sh_kenjutsu_expert.lua", realm = "shared"},
    {path = "kenjutsu/sv_kenjutsu_expert.lua", realm = "server"},
    {path = "kenjutsu/cl_kenjutsu_menu.lua",   realm = "client"},
    {path = "kenjutsu/sv_kenjutsu_handler.lua", realm = "server"},
    {path = "kenjutsu/sv_kenjutsu_db.lua",      realm = "server"},
    {path = "kenjutsu/sv_kenjutsu_logic.lua",   realm = "server"},

    {path = "kenjutsu/sh_weapon_hit_effects.lua", realm = "shared"},

    -- AVANT sv_sword_core : c'est lui qui interroge ARK_SWORD_SPECIAL au moment d'activer
    -- un coup special. Chargé après, la table serait nil au premier appel.
    {path = "kenjutsu/sv_sword_special.lua",    realm = "server"},
    {path = "kenjutsu/sv_sword_core.lua",       realm = "server"},
    {path = "kenjutsu/sv_kenjutsu_mode.lua",    realm = "server"},
    {path = "kenjutsu/sv_katana_skin.lua",      realm = "server"},
    {path = "kenjutsu/sv_katana_global_offsets.lua", realm = "server"},
    {path = "kenjutsu/sv_katana_reference.lua", realm = "server"},
    {path = "kenjutsu/sv_sword_global_offsets.lua",  realm = "server"},

    {path = "kenjutsu/abilities/sv_katana.lua",          realm = "server"},
    {path = "kenjutsu/abilities/sv_kotetsu.lua",         realm = "server"},
    {path = "kenjutsu/abilities/sv_corail.lua",          realm = "server"},
    {path = "kenjutsu/abilities/sv_nuibari.lua",         realm = "server"},
    {path = "kenjutsu/abilities/sv_persee.lua",         realm = "server"},
    {path = "kenjutsu/abilities/sv_jashin_ritual.lua",   realm = "server"},
    {path = "kenjutsu/abilities/sv_jashin_reflect.lua",  realm = "server"},
    {path = "kenjutsu/abilities/sv_kabutowari.lua",      realm = "server"},
    {path = "kenjutsu/abilities/sv_kubikiribocho.lua",   realm = "server"},
    {path = "kenjutsu/abilities/sv_shibuki.lua",         realm = "server"},
    {path = "kenjutsu/abilities/sv_enma.lua",            realm = "server"},
    {path = "kenjutsu/abilities/sv_lame_hashira.lua",   realm = "server"},
    {path = "kenjutsu/abilities/sv_gunbai.lua",          realm = "server"},
    {path = "kenjutsu/abilities/sv_griffes.lua",         realm = "server"},
    {path = "kenjutsu/abilities/sv_hiramekarei.lua",     realm = "server"},
    {path = "kenjutsu/abilities/sv_samehada.lua",        realm = "server"},
    {path = "kenjutsu/abilities/sv_kiba.lua",            realm = "server"},
    {path = "kenjutsu/abilities/sv_eventail.lua",        realm = "server"},
    {path = "kenjutsu/abilities/sv_flute.lua",           realm = "server"},
    {path = "kenjutsu/abilities/sv_madara_sword.lua",   realm = "server"},
    {path = "kenjutsu/abilities/sv_epee_brume.lua",     realm = "server"},
    {path = "kenjutsu/abilities/sv_epee_flamme.lua",    realm = "server"},
    {path = "kenjutsu/abilities/sv_lame_chakra.lua",    realm = "server"},
    {path = "kenjutsu/abilities/sv_faux_saiya.lua",     realm = "server"},
    {path = "kenjutsu/abilities/sv_epee_foudre.lua",    realm = "server"},
    {path = "kenjutsu/abilities/sv_epee_foudre_rare.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_fuma_shuriken.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_yoko_wave.lua",      realm = "server"},
    {path = "kenjutsu/abilities/sv_scellement_de_feu.lua", realm = "server"},

    -- Ryusetsuka (Zero Absolu) : le partage d'abord (terrain couvert, couronne), puis serveur et rendu.
    {path = "kenjutsu/ryusetsuka/sh_ryusetsuka.lua", realm = "shared"},
    {path = "kenjutsu/ryusetsuka/sv_ryusetsuka.lua", realm = "server"},
    {path = "kenjutsu/ryusetsuka/cl_ryusetsuka.lua", realm = "client"},

    -- Les lames ailees : le partage d'abord (cadence, gestes), puis serveur et rendu.
    {path = "kenjutsu/lames_ailees/sh_lames_ailees.lua", realm = "shared"},
    {path = "kenjutsu/lames_ailees/sv_lames_ailees.lua", realm = "server"},
    {path = "kenjutsu/lames_ailees/cl_lames_ailees.lua", realm = "client"},

    -- La Chastiefol : le partage d'abord (cadence, gestes, eventail), puis serveur et rendu.
    {path = "kenjutsu/chastiefol/sh_chastiefol.lua", realm = "shared"},
    {path = "kenjutsu/chastiefol/sv_chastiefol.lua", realm = "server"},
    {path = "kenjutsu/chastiefol/cl_chastiefol.lua", realm = "client"},

    -- Rita : le partage d'abord (techniques, possession, gestes), puis serveur, rendu du soleil et rendu des sorts.
    {path = "kenjutsu/rita/sh_rita.lua", realm = "shared"},
    {path = "kenjutsu/rita/sv_rita.lua", realm = "server"},
    {path = "kenjutsu/rita/cl_rita_soleil.lua", realm = "client"},
    {path = "kenjutsu/rita/cl_rita_flammes.lua", realm = "client"},
    {path = "kenjutsu/rita/cl_rita.lua", realm = "client"},
    -- 28/11 : cl_rita_cinema.lua retire (demande de Slayn : la cinematique n'a pas plu et faisait un flashbang)

    -- Le pilon de poulet : le partage d'abord (reglages), puis la bouchee (serveur). Le dessin est celui de la base.
    {path = "kenjutsu/pilon/sh_pilon.lua", realm = "shared"},
    {path = "kenjutsu/pilon/sv_pilon.lua", realm = "server"},

    -- Le Miroir du Souverain : le partage d'abord (techniques, possession, tenue, gestes), puis serveur et rendu.
    {path = "kenjutsu/miroir/sh_miroir.lua", realm = "shared"},
    {path = "kenjutsu/miroir/sv_miroir.lua", realm = "server"},
    {path = "kenjutsu/miroir/cl_miroir.lua", realm = "client"},

    {path = "kenjutsu/abilities/sv_ken_voie.lua",            realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_percee.lua",          realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_rite.lua",            realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_smash.lua",           realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_blade_storm.lua",     realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_ligne_tranchante.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_carre_iris.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_finisseur.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_rafale.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_voie_fer.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_kakunin.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_tkj.lua", realm = "server"},
    {path = "kenjutsu/abilities/sv_ken_expert_excalibur.lua", realm = "server"},

    -- La piece d'Avarice : le partage d'abord (reglages, vol), puis le tirage et le jet (serveur), puis le rendu.
    {path = "kenjutsu/piece/sh_piece.lua", realm = "shared"},
    {path = "kenjutsu/piece/sv_piece.lua", realm = "server"},
    {path = "kenjutsu/piece/cl_piece.lua", realm = "client"},

    -- Les Dagues Maudites : le partage d'abord (techniques, coups, possession, gestes, panel), puis serveur et rendu.
    {path = "kenjutsu/dagues/sh_dagues.lua", realm = "shared"},
    {path = "kenjutsu/dagues/sv_dagues.lua", realm = "server"},
    {path = "kenjutsu/dagues/cl_dagues.lua", realm = "client"},

    -- Les faucilles de la salamandre : le partage d'abord (coups, gestes, venin), puis serveur et rendu.
    {path = "kenjutsu/kusarigama/sh_kusarigama.lua", realm = "shared"},
    {path = "kenjutsu/kusarigama/sv_kusarigama.lua", realm = "server"},
    {path = "kenjutsu/kusarigama/cl_kusarigama.lua", realm = "client"},
}

local function loadFile(f)
    if f.realm == "shared" then
        if SERVER then AddCSLuaFile(f.path) end
        include(f.path)
    elseif f.realm == "client" then
        if SERVER then
            AddCSLuaFile(f.path)
        else
            include(f.path)
        end
    elseif f.realm == "server" and SERVER then
        include(f.path)
    end
end

for _, f in ipairs(KenjutsuFiles) do
    loadFile(f)
end



