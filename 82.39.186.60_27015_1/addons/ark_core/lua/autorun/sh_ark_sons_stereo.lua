-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_sons_stereo.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- Sons STEREO joues en 3D (22/12/2026, axe « sons » du chantier Rendu visuel ; demande de Slayn : « on entend le cri de Shukaku à
-- travers toute la map »). Le moteur ne spatialise pas un wav stereo : il sort a plein volume, sans atténuation, chez tous ceux qui
-- le recoivent. Le prefixe « ) » (CHAR_SPATIALSTEREO) le spatialise. La vraie reparation est un wav MONO ; en attendant, ce fichier
-- ajoute « ) » aux sons stereo connus (releve du 22/12 : canaux de chaque wav des 102 articles du cache + chaines .wav du Lua de main).
--   - SERVEUR, EntityEmitSound : sons de LISTE_EMIT (EmitSound sans StopSound ni arret ailleurs). Un niveau de son 0 (« partout »)
--     et un son avec drapeaux (arret, changement de volume) ne sont pas touches.
--   - SERVEUR, sound.Play : sons de LISTE_AUTRES (le crochet ne les voit pas). CreateSound : voir sv_mondes.lua, rien ici.
--   - CLIENT, EntityEmitSound : les pas stereo (player/footsteps/, article 8) des AUTRES joueurs ; les siens restent tels quels.
-- Regle pour un nouveau son : le faire MONO, ou ecrire « ) » devant son chemin (jamais un wav stereo en 3D tel quel).
-- `ark_sons_stereo 0` coupe tout (serveur, replique), sans redemarrer. Le crochet a chaud du 22/12 (hk_sons_stereo) fait la meme chose.
local cvActif = CreateConVar("ark_sons_stereo", "1", bit.bor(FCVAR_ARCHIVE, FCVAR_REPLICATED),
    "1 = spatialise les wav stereo joues en 3D (prefixe ) ), 0 = coupe", 0, 1)

local LISTE_EMIT = {
    ["ambient/energy/newspark04.wav"] = true,
    ["ambient/energy/whiteflash.wav"] = true,
    ["ambient/levels/citadel/field_loop2.wav"] = true,
    ["ambient/levels/labs/teleport_postblast_thunder1.wav"] = true,
    ["ambient/wind/windgust_strong.wav"] = true,
    ["ark_cough.wav"] = true,
    ["ark_dragonmok.wav"] = true,
    ["ark_kirinexplode.wav"] = true,
    ["ark_kyubi.wav"] = true,
    ["ark_miriade.wav"] = true,
    ["ark_mokuferme.wav"] = true,
    ["ark_sound/ark_lame_foudre_start.wav"] = true,
    ["ark_sound/barret50.wav"] = true,
    ["ark_sound/chidori_hit.wav"] = true,
    ["ark_sound/chidori_sfx.wav"] = true,
    ["ark_sound/fragment_hit.wav"] = true,
    ["ark_sound/fragment_placement.wav"] = true,
    ["ark_sound/fuma/ark_fuma_concentration_start.wav"] = true,
    ["ark_sound/fuma/ark_instinct_activation.wav"] = true,
    ["ark_sound/fuma/ark_jump.wav"] = true,
    ["ark_sound/jikuton/chrono_boost.wav"] = true,
    ["ark_sound/jikuton/chrono_laser.wav"] = true,
    ["ark_sound/jikuton/chrono_slow_apply.wav"] = true,
    ["ark_sound/jikuton/chrono_zone.wav"] = true,
    ["ark_sound/jutsu_void_teleport.wav"] = true,
    ["ark_sound/katon/katon_bouledefeu_4.wav"] = true,
    ["ark_sound/katon/katon_destruction_celeste_test.wav"] = true,
    ["ark_sound/katon/katon_pluie_feu_smoke.wav"] = true,
    ["ark_sound/komyoton/explosion.wav"] = true,
    ["ark_sound/komyoton/genin_fire.wav"] = true,
    ["ark_sound/komyoton/genin_hit.wav"] = true,
    ["ark_sound/komyoton/heal_zone.wav"] = true,
    ["ark_sound/komyoton/ultimate.wav"] = true,
    ["ark_sound/raiton/raiton_boule_elec_test.wav"] = true,
    ["ark_sound/raiton/raiton_mode_foudre_test.wav"] = true,
    ["ark_sound/raiton/raiton_mode_foudre_test_explosion.wav"] = true,
    ["ark_sound/ranton/cloud_hit.wav"] = true,
    ["ark_sound/ranton/panther_spawn.wav"] = true,
    ["ark_sound/shakuton/shakuton_genin.wav"] = true,
    ["ark_sound/shinobu/flash_attack.wav"] = true,
    ["ark_sound/sokuton_dash.wav"] = true,
    ["ark_sound/void_explosion.wav"] = true,
    ["ark_sound/void_teleport.wav"] = true,
    ["ark_subjutsu/substitution/subs_sound_sub.wav"] = true,
    ["garrysmod/save_load1.wav"] = true,
    ["monkey/idle1.wav"] = true,
    ["player/footsteps/concrete1.wav"] = true,
    ["player/footsteps/concrete2.wav"] = true,
    ["player/footsteps/concrete3.wav"] = true,
    ["player/footsteps/concrete4.wav"] = true,
    ["player/footsteps/dirt1.wav"] = true,
    ["player/footsteps/dirt2.wav"] = true,
    ["player/footsteps/dirt3.wav"] = true,
    ["player/footsteps/dirt4.wav"] = true,
    ["player/footsteps/grass1.wav"] = true,
    ["player/footsteps/grass2.wav"] = true,
    ["player/footsteps/grass3.wav"] = true,
    ["player/footsteps/grass4.wav"] = true,
    ["player/footsteps/gravel1.wav"] = true,
    ["player/footsteps/gravel2.wav"] = true,
    ["player/footsteps/gravel3.wav"] = true,
    ["player/footsteps/gravel4.wav"] = true,
    ["player/footsteps/ice1.wav"] = true,
    ["player/footsteps/ice2.wav"] = true,
    ["player/footsteps/ice3.wav"] = true,
    ["player/footsteps/ice4.wav"] = true,
    ["player/footsteps/metal1.wav"] = true,
    ["player/footsteps/metal2.wav"] = true,
    ["player/footsteps/metal3.wav"] = true,
    ["player/footsteps/metal4.wav"] = true,
    ["player/footsteps/mud1.wav"] = true,
    ["player/footsteps/mud2.wav"] = true,
    ["player/footsteps/mud3.wav"] = true,
    ["player/footsteps/mud4.wav"] = true,
    ["player/footsteps/rubber.wav"] = true,
    ["player/footsteps/slosh1.wav"] = true,
    ["player/footsteps/slosh2.wav"] = true,
    ["player/footsteps/slosh3.wav"] = true,
    ["player/footsteps/slosh4.wav"] = true,
    ["player/footsteps/snow1.wav"] = true,
    ["player/footsteps/snow2.wav"] = true,
    ["player/footsteps/snow3.wav"] = true,
    ["player/footsteps/snow4.wav"] = true,
    ["player/footsteps/snow5.wav"] = true,
    ["player/footsteps/snow6.wav"] = true,
    ["player/footsteps/wade1.wav"] = true,
    ["player/footsteps/wade2.wav"] = true,
    ["player/footsteps/wade3.wav"] = true,
    ["player/footsteps/wade4.wav"] = true,
    ["player/footsteps/wade5.wav"] = true,
    ["player/footsteps/wade6.wav"] = true,
    ["player/footsteps/wade7.wav"] = true,
    ["player/footsteps/wade8.wav"] = true,
    ["player/footsteps/wood1.wav"] = true,
    ["player/footsteps/wood2.wav"] = true,
    ["player/footsteps/wood3.wav"] = true,
    ["player/footsteps/wood4.wav"] = true,
    ["player/footsteps/woodpanel1.wav"] = true,
    ["player/footsteps/woodpanel2.wav"] = true,
    ["player/footsteps/woodpanel3.wav"] = true,
    ["player/footsteps/woodpanel4.wav"] = true,
    ["slayn/arkaia/arkaia_ark_subjutsu_substitution/substitution.wav"] = true,
    ["slayn/arkaia/arkaia_doton/earth13.wav"] = true,
    ["slayn/arkaia/arkaia_doton/earth16.wav"] = true,
    ["slayn/arkaia/arkaia_doton/earth8.wav"] = true,
    ["slayn/arkaia/arkaia_futon/futon1.wav"] = true,
    ["slayn/arkaia/arkaia_hyoton/hyoton_dragon_start.wav"] = true,
    ["slayn/arkaia/arkaia_inkuton/inkuton_01_spawn_dog.wav"] = true,
    ["slayn/arkaia/arkaia_inkuton/inkuton_02_spawnv2.wav"] = true,
    ["slayn/arkaia/arkaia_inkuton/inkuton_03_jump.wav"] = true,
    ["slayn/arkaia/arkaia_inkuton/inkuton_03_monkey.wav"] = true,
    ["slayn/arkaia/arkaia_inkuton/inkuton_03_scream.wav"] = true,
    ["slayn/arkaia/arkaia_inuzuka/ark_bark.wav"] = true,
    ["slayn/arkaia/arkaia_inuzuka/ark_snif2.wav"] = true,
    ["slayn/arkaia/arkaia_itachi/deactivation.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu/marque_maudite.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu/shukaku.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_bakuton/bakuton_bigexplosion.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_doton/earth17.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_eveilciel/eveil_ciel_start.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_futon/futon3.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_futon/futon5.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_futon/futon6.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_jiton_spell05/jiton_fist_impact01.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_jiton_spell05/jiton_fist_start.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_jiton_spell05/jiton_fist_start02.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_kami/01_start.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_kami/03_wheel02.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_katon/katon_fire_dragon_start.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_katon/katon_fire_tornado_start.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_raiton/raiton1.wav"] = true,
    ["slayn/arkaia/arkaia_kaguya/ark_1.wav"] = true,
    ["slayn/arkaia/arkaia_karatachi/proc_isolement.wav"] = true,
    ["slayn/arkaia/arkaia_karatachi/smoke_2.wav"] = true,
    ["slayn/arkaia/arkaia_kenjutsu_nuibari/nuibari_end.wav"] = true,
    ["slayn/arkaia/arkaia_konoha_mokuton/dragon_loop.wav"] = true,
    ["slayn/arkaia/arkaia_miscellaneous/mudra_sound_2.wav"] = true,
    ["slayn/arkaia/arkaia_miscellaneous/mudra_sound_4.wav"] = true,
    ["slayn/arkaia/arkaia_movements/dash1.wav"] = true,
    ["slayn/arkaia/arkaia_movements/jump1.wav"] = true,
    ["slayn/arkaia/arkaia_movements/jump2.wav"] = true,
    ["slayn/arkaia/arkaia_obito/kamui.wav"] = true,
    ["slayn/arkaia/arkaia_obito/kamui_counter.wav"] = true,
    ["slayn/arkaia/arkaia_scor/ark_coupdepatte.wav"] = true,
    ["slayn/arkaia/arkaia_scor/ark_coupdequeu.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/bakuton_walk_2.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/kirin.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/meiton_sound.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/mokuton_shield.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/shukaku.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/shukaku_start.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/shukakuhurlement.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/dash2.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/feuille2.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/fire3.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/impact28.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/papier.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/papier2.wav"] = true,
    ["slayn/arkaia/arkaia_sfx_sounds/water9.wav"] = true,
    ["slayn/arkaia/arkaia_shoton/shoton_dragon_start.wav"] = true,
    ["slayn/arkaia/arkaia_sub_fuinjutsu_singe/rugissement_singe.wav"] = true,
    ["slayn/arkaia/arkaia_taijutsu/swing1.wav"] = true,
    ["slayn/arkaia/arkaia_taijutsu/swing3.wav"] = true,
    ["slayn/arkaia/arkaia_taijutsu/swing4.wav"] = true,
    ["slayn/arkaia/arkaia_taijutsu/tai_hit1.wav"] = true,
    ["slayn/arkaia/arkaia_taijutsu/tai_hit2.wav"] = true,
    ["slayn/arkaia/arkaia_taijutsu/tai_hit3.wav"] = true,
    ["slayn/arkaia/arkaia_toom/amaterasu.wav"] = true,
    ["slayn/arkaia/arkaia_x/dj.wav"] = true,
    ["slayn/arkaia/arkaia_x/pill_crack.wav"] = true,
    ["slayn/arkaia/arkaia_x/salamander_1.wav"] = true,
    ["slayn/arkaia/arkaia_x/salamander_2.wav"] = true,
    ["slayn/arkaia/arkaia_x/sfx_step.wav"] = true,
    ["slayn/arkaia/arkaia_yoton/42_xerath_ironforge_r_oc_02.wav"] = true,
    ["vj_base/impact/armor1.wav"] = true,
    ["vj_base/impact/armor10.wav"] = true,
    ["vj_base/impact/armor2.wav"] = true,
    ["vj_base/impact/armor3.wav"] = true,
    ["vj_base/impact/armor4.wav"] = true,
    ["vj_base/impact/armor5.wav"] = true,
    ["vj_base/impact/armor6.wav"] = true,
    ["vj_base/impact/armor7.wav"] = true,
    ["vj_base/impact/armor8.wav"] = true,
    ["vj_base/impact/armor9.wav"] = true,
    ["weapons/fx/rics/ric2.wav"] = true,
    ["weapons/physcannon/superphys_launch1.wav"] = true,
    ["weapons/physcannon/superphys_launch2.wav"] = true,
    ["weapons/physcannon/superphys_launch3.wav"] = true,
    ["weapons/physcannon/superphys_launch4.wav"] = true,
}

local LISTE_AUTRES = {
    ["ambient/explosions/explode_4.wav"] = true,
    ["ark_sound/kibutsuji/meteor_impact.wav"] = true,
    ["ark_sound/kibutsuji/sphere_noire.wav"] = true,
    ["ark_sound/shakuton/shakuton_fireball_idle.wav"] = true,
    ["ark_sound/taiton/genin_tornado.wav"] = true,
    ["ark_sound/taiton/taiton_buff.wav"] = true,
    ["ark_sound/teleport.wav"] = true,
    ["ark_sound/uchiha/hit/arkaia_impact_03.wav"] = true,
    ["slayn/arkaia/arkaia_ab_battle/water_explode_01.wav"] = true,
    ["slayn/arkaia/arkaia_ab_battle/water_splash_02.wav"] = true,
    ["slayn/arkaia/arkaia_ark_sound_katon/katon_fireball_03.wav"] = true,
    ["slayn/arkaia/arkaia_ark_sound_katon/katon_impact.wav"] = true,
    ["slayn/arkaia/arkaia_doton/earth19.wav"] = true,
    ["slayn/arkaia/arkaia_doton/earth6.wav"] = true,
    ["slayn/arkaia/arkaia_futon/cyclone_eye.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_doton/earth14.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_katon/katon_fireball_02.wav"] = true,
    ["slayn/arkaia/arkaia_jutsu_katon/katon_impact.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/crucial_rumble_rain.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/hmz_futon.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/shukaku_step.wav"] = true,
    ["slayn/arkaia/arkaia_sfx/suiton_shark_cast.wav"] = true,
    ["slayn/arkaia/arkaia_x/thunder_strike.wav"] = true,
}

local PREFIXES = { [")"] = true, ["^"] = true, ["#"] = true, ["*"] = true }

local sub, lower, gsub = string.sub, string.lower, string.gsub

local function Cle(nom)
    if type(nom) ~= "string" or PREFIXES[sub(nom, 1, 1)] then return end
    return lower((gsub(nom, "\\", "/")))
end

-- 29/12/2026 : ces crochets rendent une valeur, ce qui arrete la chaine. Les autres (mode staff, pas silencieux, monde
-- separe...) passent donc avant : un son qu'ils coupent reste coupe, quel que soit l'ordre d'appel.
local function Coupe(nomCrochet, t)
    local tous = hook.GetTable().EntityEmitSound
    if not tous then return false end
    for nom, f in pairs(tous) do
        if nom ~= nomCrochet and isstring(nom) and isfunction(f) and f(t) == false then return true end
    end
    return false
end

if SERVER then
    hook.Add("EntityEmitSound", "ARK_SonsStereo", function(t)
        if not cvActif:GetBool() then return end
        local nom = t.SoundName
        local cle = Cle(nom)
        if not cle or not LISTE_EMIT[cle] then return end
        -- niveau 0 = « partout » voulu ; drapeaux = arret / changement de volume d'un son deja lance
        if (tonumber(t.SoundLevel) or 0) <= 0 or (tonumber(t.Flags) or 0) ~= 0 then return end
        if Coupe("ARK_SonsStereo", t) then return false end
        t.SoundName = ")" .. nom
        return true
    end)

    -- sound.Play(nom, pos, niveau, hauteur, volume, dsp) ne passe pas par EntityEmitSound.
    if not sound.ArkStereoOrig then
        sound.ArkStereoOrig = sound.Play
        function sound.Play(nom, pos, niveau, ...)
            local cle = Cle(nom)
            if cle and LISTE_AUTRES[cle] and cvActif:GetBool() and (niveau == nil or niveau > 0) then nom = ")" .. nom end
            return sound.ArkStereoOrig(nom, pos, niveau, ...)
        end
    end
    -- CreateSound est deja enveloppe par ark_core/mondes/sv_mondes.lua : pas de seconde enveloppe ici (11 sons stereo restent a
    -- convertir en mono ou a prefixer a la main).
else
    -- Pas des autres joueurs (stereo dans l'article 8, mono dans le jeu de base) : spatialises chez chaque client.
    -- Les pas du joueur local ne sont pas touches (plein volume, comme avant).
    hook.Add("EntityEmitSound", "ARK_SonsStereo_Pas", function(t)
        if not cvActif:GetBool() then return end
        local nom = t.SoundName
        local cle = Cle(nom)
        if not cle or sub(cle, 1, 17) ~= "player/footsteps/" or not LISTE_EMIT[cle] then return end
        if (tonumber(t.Flags) or 0) ~= 0 or (tonumber(t.SoundLevel) or 0) <= 0 then return end
        local ent = t.Entity
        if not IsValid(ent) or ent == LocalPlayer() then return end
        if Coupe("ARK_SonsStereo_Pas", t) then return false end
        t.SoundName = ")" .. nom
        return true
    end)
end

