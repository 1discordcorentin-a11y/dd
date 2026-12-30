-- oink.industries
-- lua source: addons/ark_ost/lua/ark_ost/sh_ost.lua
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

ARK_OST = ARK_OST or {}

-- Ordre d'affichage des categories dans le menu (le client itere cette liste ;
-- toute categorie absente d'ici est ajoutee a la suite, ordre non garanti).
ARK_OST.CategoryOrder = {
    "Nouveau", "Combat", "Triste", "Thème", "Épique", "Ambiance", "Divers",
}

ARK_OST.Music = {
    -- 07/11/2026 : 47 OST, en OGG Vorbis (item Workshop 8). Le commentaire de chaque ligne dit
    -- la categorie ou la ranger quand elle ne sera plus « nouvelle ».
    ["Nouveau"] = {
        { name = "Bleach - Showing Off", path = "ark_ost/ark_bleach_showingoff.ogg", duration = 226 },   -- Combat
        { name = "Demon Slayer - Akaza vs Rengoku", path = "ark_ost/ark_ds_akaza_rengoku.ogg", duration = 229 },   -- Combat
        { name = "Naruto - Main Theme (Musashi Project)", path = "ark_ost/ark_naruto_maintheme_mp.ogg", duration = 265 },   -- Combat
        { name = "Naruto - Rising Fighting Spirit (Musashi Project)", path = "ark_ost/ark_naruto_risingspirit_mp.ogg", duration = 97 },   -- Combat
        { name = "Sawano Hiroyuki - Mobile Suit", path = "ark_ost/ark_sawano_mobilesuit.ogg", duration = 166 },   -- Combat
        { name = "Crescent Sun - Saika", path = "ark_ost/ark_crescentsun_saika.ogg", duration = 148 },   -- Exploration
        { name = "Rurouni Kenshin - Departure", path = "ark_ost/ark_kenshin_departure.ogg", duration = 120 },   -- Exploration
        { name = "Saint Seiya - The Legendary God Warriors", path = "ark_ost/ark_ss_godwarriors.ogg", duration = 252 },   -- Héroïque
        { name = "Yuki Hayashi - Go Straight!", path = "ark_ost/ark_hayashi_gostraight.ogg", duration = 113 },   -- Héroïque
        { name = "Synce - Romance Garbage (Slowed)", path = "ark_ost/ark_romancegarbage.ogg", duration = 181 },   -- Romance
        { name = "Expedition 33 - Lumière", path = "ark_ost/ark_e33_lumiere.ogg", duration = 222 },   -- Rêverie
        { name = "Game of Thrones - A Lannister Always Pays His Debts", path = "ark_ost/ark_got_lannister.ogg", duration = 171 },   -- Tension
        { name = "Hunter x Hunter - Legend of the Martial Artist", path = "ark_ost/ark_hxh_martialartist.ogg", duration = 78 },   -- Tension
        { name = "Shiro Sagisu - Paris", path = "ark_ost/ark_sagisu_paris.ogg", duration = 233 },   -- Tension
        { name = "Warsaw Philharmonic - Dance of Curse", path = "ark_ost/ark_danceofcurse.ogg", duration = 249 },   -- Tension
        { name = "Demon Slayer - Nezuko Theme", path = "ark_ost/ark_ds_nezuko.ogg", duration = 213 },   -- Triste
        { name = "Evan Call - Rust", path = "ark_ost/ark_evancall_rust.ogg", duration = 171 },   -- Triste
        { name = "Evangelion - Rei I", path = "ark_ost/ark_eva_rei.ogg", duration = 180 },   -- Triste
        { name = "Game of Thrones - The Last of the Starks", path = "ark_ost/ark_got_laststarks.ogg", duration = 292 },   -- Triste
        { name = "Hunter x Hunter - The Assassin Family's Mansion", path = "ark_ost/ark_hxh_zoldyck.ogg", duration = 138 },   -- Triste
        { name = "Interstellar - S.T.A.Y.", path = "ark_ost/ark_interstellar_stay.ogg", duration = 384 },   -- Triste
        { name = "Kensuke Ushio - In The Sea", path = "ark_ost/ark_ushio_inthesea.ogg", duration = 66 },   -- Triste
        { name = "Naruto - Minato Saves Kushina", path = "ark_ost/ark_minato_kushina.ogg", duration = 182 },   -- Triste
        { name = "Saint Seiya - Shuushou, Sekaiju no Ki no Shita de", path = "ark_ost/ark_ss_shuushou.ogg", duration = 195 },   -- Triste
        { name = "Saint Seiya - Tristes Souvenirs", path = "ark_ost/ark_ss_tristessouvenirs.ogg", duration = 139 },   -- Triste
        { name = "The Promised Neverland - Isabella's Lullaby", path = "ark_ost/ark_tpn_isabella.ogg", duration = 149 },   -- Triste
        { name = "The Promised Neverland - Theme (Piano)", path = "ark_ost/ark_tpn_piano.ogg", duration = 169 },   -- Triste
        { name = "Two Steps from Hell - Heart of Courage", path = "ark_ost/ark_tsfh_heartofcourage.ogg", duration = 118 },   -- Triste
        { name = "Akira Senju - Far East Suite", path = "ark_ost/ark_akirasenju_fareast.ogg", duration = 97 },   -- Épique
        { name = "Attack on Titan - YouSeeBIGGIRL/T:T", path = "ark_ost/ark_snk_youseebiggirl.ogg", duration = 359 },   -- Épique
        { name = "Bleach - 1130 (Full Orchestra)", path = "ark_ost/ark_bleach_1130.ogg", duration = 161 },   -- Épique
        { name = "Demon Slayer - Kamado Tanjiro no Uta", path = "ark_ost/ark_ds_tanjiro.ogg", duration = 218 },   -- Épique
        { name = "Demon Slayer - Rengoku Theme", path = "ark_ost/ark_ds_rengoku.ogg", duration = 197 },   -- Épique
        { name = "Demon Slayer - Zenitsu Theme", path = "ark_ost/ark_ds_zenitsu.ogg", duration = 226 },   -- Épique
        { name = "Ennio Morricone - The Ecstasy of Gold", path = "ark_ost/ark_ecstasyofgold.ogg", duration = 203 },   -- Épique
        { name = "Evangelion - Angel of Doom", path = "ark_ost/ark_eva_angelofdoom.ogg", duration = 232 },   -- Épique
        { name = "Frieren - Zoltraak", path = "ark_ost/ark_frieren_zoltraak.ogg", duration = 141 },   -- Épique
        { name = "Game of Thrones - Mhysa", path = "ark_ost/ark_got_mhysa.ogg", duration = 235 },   -- Épique
        { name = "My Hero Academia - Jet Set Run", path = "ark_ost/ark_mha_jetsetrun.ogg", duration = 226 },   -- Épique
        { name = "Saint Seiya - Hilda of Polaris", path = "ark_ost/ark_ss_hilda.ogg", duration = 314 },   -- Épique
        { name = "Saint Seiya - Pegasus Forever", path = "ark_ost/ark_ss_pegasusforever.ogg", duration = 239 },   -- Épique
        { name = "Saint Seiya - The Gold Cloth Appears", path = "ark_ost/ark_ss_goldcloth.ogg", duration = 159 },   -- Épique
        { name = "Saint Seiya - Tobe Pegasus", path = "ark_ost/ark_ss_tobepegasus.ogg", duration = 271 },   -- Épique
        { name = "Star Wars - Darth Revan", path = "ark_ost/ark_sw_revan.ogg", duration = 112 },   -- Épique
        { name = "The Promised Neverland - Main Theme (Battle)", path = "ark_ost/ark_tpn_battle.ogg", duration = 141 },   -- Épique
        { name = "Tyler Bates - Returns a King", path = "ark_ost/ark_returnsaking.ogg", duration = 143 },   -- Épique
        { name = "X-Men - First Class", path = "ark_ost/ark_xmen_firstclass.ogg", duration = 204 },   -- Épique
    },

    ["Combat"] = {
        { name = "Aku", path = "ark_ost/ark_aku.mp3", duration = 160 },
        { name = "Blood", path = "ark_ost/ark_blood.mp3", duration = 78 },
        { name = "Chain", path = "ark_ost/ark_chain.mp3", duration = 383 },
        { name = "Chikara", path = "ark_ost/ark_chikara.mp3", duration = 94 },
        { name = "Chunin 5th", path = "ark_ost/ark_chunin_5th.mp3", duration = 124 },
        { name = "Clash", path = "ark_ost/ark_clash.mp3", duration = 168 },
        { name = "Confrontment", path = "ark_ost/ark_confrontment.mp3", duration = 115 },
        { name = "Denkousekka", path = "ark_ost/ark_denkousekka.mp3", duration = 137 },
        { name = "Douten", path = "ark_ost/ark_douten.mp3", duration = 184 },
        { name = "Face", path = "ark_ost/ark_face.mp3", duration = 61 },
        { name = "Fight", path = "ark_ost/ark_fight.mp3", duration = 246 },
        { name = "Invasion", path = "ark_ost/ark_invasion.mp3", duration = 172 },
        { name = "Junkyou", path = "ark_ost/ark_junkyou.mp3", duration = 195 },
        { name = "Kishuu", path = "ark_ost/ark_kishuu.mp3", duration = 119 },
        { name = "Moujuu", path = "ark_ost/ark_moujuu.mp3", duration = 173 },
        { name = "Neppuu", path = "ark_ost/ark_neppuu.mp3", duration = 147 },
        { name = "Omen", path = "ark_ost/ark_omen.mp3", duration = 158 },
        { name = "Rasetsu", path = "ark_ost/ark_rasetsu.mp3", duration = 245 },
        { name = "Recapture", path = "ark_ost/ark_recapture.mp3", duration = 120 },
        { name = "Run", path = "ark_ost/ark_run.mp3", duration = 530 },
        { name = "Run Deserte", path = "ark_ost/ark_rundeserte.mp3", duration = 211 },
        { name = "Shippuuden", path = "ark_ost/ark_shippuden.mp3", duration = 127 },
        { name = "Shutsujin", path = "ark_ost/ark_shutsujin.mp3", duration = 130 },
        { name = "Attack on Titan - Attack", path = "ark_ost/ark_snk_attack.mp3", duration = 202 },
        { name = "Stalemate", path = "ark_ost/ark_stalemate.mp3", duration = 152 },
        { name = "Ultimate Secret", path = "ark_ost/ark_ultimate_secret.mp3", duration = 128 },
        { name = "Bleach - Number One (Instrumental)", path = "ark_ost/ark_numberone.mp3", duration = 296 },
        { name = "Dark Souls 3 - Vordt", path = "ark_ost/ark_vordt.mp3", duration = 245 },
        { name = "Hunter x Hunter - Kingdom Of Predators", path = "ark_ost/ark_hxh_kingdomofpredators.mp3", duration = 181 },
    },

    ["Triste"] = {
        { name = "Alone", path = "ark_ost/ark_alone.mp3", duration = 104 },
        { name = "Bond", path = "ark_ost/ark_bond.mp3", duration = 161 },
        { name = "Despair", path = "ark_ost/ark_despair.mp3", duration = 124 },
        { name = "Faint", path = "ark_ost/ark_faint.mp3", duration = 176 },
        { name = "Hokage's Death", path = "ark_ost/ark_hokage_dead.mp3", duration = 196 },
        { name = "Hotaru", path = "ark_ost/ark_hotaru.mp3", duration = 243 },
        { name = "Keisei", path = "ark_ost/ark_keisei.mp3", duration = 241 },
        { name = "Loneliness", path = "ark_ost/ark_lonelyless.mp3", duration = 127 },
        { name = "Lost", path = "ark_ost/ark_lost.mp3", duration = 217 },
        { name = "Maisou", path = "ark_ost/ark_maisou.mp3", duration = 316 },
        { name = "Owari", path = "ark_ost/ark_owari.mp3", duration = 190 },
        { name = "Parting", path = "ark_ost/ark_parting.mp3", duration = 78 },
        { name = "Rainy Day", path = "ark_ost/ark_rainyday.mp3", duration = 118 },
        { name = "Rakujitsu", path = "ark_ost/ark_rakujitsu.mp3", duration = 114 },
        { name = "Saika", path = "ark_ost/ark_saika.mp3", duration = 386 },
        { name = "Samidare", path = "ark_ost/ark_samidare.mp3", duration = 208 },
        { name = "Shirohae", path = "ark_ost/ark_shirohae.mp3", duration = 164 },
        { name = "Todokanu", path = "ark_ost/ark_todokanu.mp3", duration = 208 },
        { name = "Tragic", path = "ark_ost/ark_tragic.mp3", duration = 151 },
        { name = "Bleach - Never Meant To Belong", path = "ark_ost/ark_nevermeant.mp3", duration = 327 },
        { name = "Dark Souls - Gwyn", path = "ark_ost/ark_gwyn.mp3", duration = 1301 },
    },

    ["Thème"] = {
        { name = "Akatsuki's Theme", path = "ark_ost/ark_akatsuki.mp3", duration = 123 },
        { name = "Black Clover - Asta's Theme", path = "ark_ost/ark_bl_astatheme.mp3", duration = 113 },
        { name = "Daidara's Theme", path = "ark_ost/ark_daidara.mp3", duration = 151 },
        { name = "Death Note - Light's Theme", path = "ark_ost/ark_light_theme.mp3", duration = 199 },
        { name = "Gaara's Theme", path = "ark_ost/ark_gaara.mp3", duration = 138 },
        { name = "Gojo's Theme", path = "ark_ost/ark_gojo.mp3", duration = 147 },
        { name = "Guren's Theme", path = "ark_ost/ark_guren.mp3", duration = 239 },
        { name = "Itachi's Theme", path = "ark_ost/ark_itachi.mp3", duration = 130 },
        { name = "Kabuto's Theme", path = "ark_ost/ark_kabuto.mp3", duration = 118 },
        { name = "Kaguya's Theme", path = "ark_ost/ark_kaguya.mp3", duration = 238 },
        { name = "Kankoro's Theme", path = "ark_ost/ark_kankoro.mp3", duration = 140 },
        { name = "Killer Bee's Theme", path = "ark_ost/ark_kilerbee.mp3", duration = 172 },
        { name = "Kimimaro's Theme", path = "ark_ost/ark_kimimaro.mp3", duration = 219 },
        { name = "Kuroro's Theme", path = "ark_ost/ark_kuroro.mp3", duration = 201 },
        { name = "Kyubi's Theme", path = "ark_ost/ark_kyubi.mp3", duration = 93 },
        { name = "Main Theme", path = "ark_ost/ark_main_theme.mp3", duration = 266 },
        { name = "Naruto's Theme", path = "ark_ost/ark_naruto.mp3", duration = 178 },
        { name = "Obito's Theme", path = "ark_ost/ark_obito_theme.mp3", duration = 155 },
        { name = "Orochimaru's Theme", path = "ark_ost/ark_orochimaru.mp3", duration = 271 },
        { name = "Otsutsuki's Theme", path = "ark_ost/ark_ototsuki.mp3", duration = 409 },
        { name = "Pain's Theme", path = "ark_ost/ark_pain.mp3", duration = 120 },
        { name = "Sasuke's Theme", path = "ark_ost/ark_sasuke.mp3", duration = 102 },
        { name = "Sasuke Taka's Theme", path = "ark_ost/ark_sasuke_taka.mp3", duration = 274 },
        { name = "Attack on Titan - Antagonist", path = "ark_ost/ark_snk_antagoniste.mp3", duration = 368 },
        { name = "The Last Theme", path = "ark_ost/ark_the_last.mp3", duration = 259 },
        { name = "Tsunade's Theme", path = "ark_ost/ark_tsuna.mp3", duration = 99 },
        { name = "Bleach - Treachery", path = "ark_ost/ark_treachery.mp3", duration = 357 },
        { name = "Jujutsu Kaisen - Malevolent Shrine", path = "ark_ost/ark_malevolentshrine.mp3", duration = 319 },
    },

    ["Épique"] = {
        { name = "DBZ Golden", path = "ark_ost/ark_dbz_golden.mp3", duration = 145 },
        { name = "Eiyuu", path = "ark_ost/ark_eiyuu.mp3", duration = 97 },
        { name = "Green Wild Beast", path = "ark_ost/ark_grean_wild_beast.mp3", duration = 117 },
        { name = "Himetaru Chikara", path = "ark_ost/ark_himetaru.mp3", duration = 116 },
        { name = "Himetaru Chikara 2", path = "ark_ost/ark_himetaru_2.mp3", duration = 111 },
        { name = "Isami", path = "ark_ost/ark_isami.mp3", duration = 133 },
        { name = "Kenkon", path = "ark_ost/ark_kenkon.mp3", duration = 139 },
        { name = "Kotoamatsukami", path = "ark_ost/ark_kotoamatsukami.mp3", duration = 134 },
        { name = "Kyukyou", path = "ark_ost/ark_kykyou.mp3", duration = 107 },
        { name = "My Hero", path = "ark_ost/ark_myhero.mp3", duration = 97 },
        { name = "Nankou", path = "ark_ost/ark_nankou.mp3", duration = 136 },
        { name = "Rising 4th", path = "ark_ost/ark_rising_4th.mp3", duration = 144 },
        { name = "Royality", path = "ark_ost/ark_royality.mp3", duration = 230 },
        { name = "Sawano", path = "ark_ost/ark_sawano.mp3", duration = 391 },
        { name = "Unison", path = "ark_ost/ark_unison.mp3", duration = 116 },
        { name = "Bleach - On The Precipice Of Defeat", path = "ark_ost/ark_precipice.mp3", duration = 177 },
        { name = "JoJo - Stand Proud (Instrumental)", path = "ark_ost/ark_standproud.mp3", duration = 277 },
        { name = "My Hero Academia - You Can Become A Hero", path = "ark_ost/ark_mha_becomeahero.mp3", duration = 177 },
        { name = "My Hero Academia - You Say Run", path = "ark_ost/ark_mha_yousayrun.mp3", duration = 232 },
        { name = "One Piece - To The Grand Line", path = "ark_ost/ark_op_grandline.mp3", duration = 225 },
    },

    ["Ambiance"] = {
        { name = "Afternoon", path = "ark_ost/ark_afernoon.mp3", duration = 94 },
        { name = "Affection", path = "ark_ost/ark_affection.mp3", duration = 193 },
        { name = "Black Clover - Carefree", path = "ark_ost/ark_bl_carefree.mp3", duration = 124 },
        { name = "Ceremony", path = "ark_ost/ark_ceremony.mp3", duration = 197 },
        { name = "Chichi", path = "ark_ost/ark_chichi.mp3", duration = 203 },
        { name = "Clouds", path = "ark_ost/ark_clouds.mp3", duration = 100 },
        { name = "Compagnons", path = "ark_ost/ark_compagnons.mp3", duration = 120 },
        { name = "Daymare", path = "ark_ost/ark_daymare.mp3", duration = 119 },
        { name = "Disaster", path = "ark_ost/ark_disaster.mp3", duration = 122 },
        { name = "Dokushinjutsu", path = "ark_ost/ark_dokushinjutsu.mp3", duration = 112 },
        { name = "Explanation", path = "ark_ost/ark_explanation.mp3", duration = 119 },
        { name = "Feeling", path = "ark_ost/ark_feeling.mp3", duration = 119 },
        { name = "Fooling", path = "ark_ost/ark_fooling.mp3", duration = 99 },
        { name = "Friend", path = "ark_ost/ark_friend.mp3", duration = 84 },
        { name = "Friendly", path = "ark_ost/ark_friendly.mp3", duration = 100 },
        { name = "Gracefully", path = "ark_ost/ark_gracefully.mp3", duration = 102 },
        { name = "Hands", path = "ark_ost/ark_hands.mp3", duration = 196 },
        { name = "Incident", path = "ark_ost/ark_incident.mp3", duration = 125 },
        { name = "Inherit", path = "ark_ost/ark_inherit.mp3", duration = 198 },
        { name = "Kokon", path = "ark_ost/ark_kokon.mp3", duration = 167 },
        { name = "Lights", path = "ark_ost/ark_lights.mp3", duration = 205 },
        { name = "Me Myself", path = "ark_ost/ark_memyself.mp3", duration = 253 },
        { name = "Missions", path = "ark_ost/ark_missions.mp3", duration = 104 },
        { name = "Nube", path = "ark_ost/ark_nube.mp3", duration = 113 },
        { name = "Obito Fooling", path = "ark_ost/ark_obito_fooling.mp3", duration = 82 },
        { name = "Orochimaru Réfléchis", path = "ark_ost/ark_orochimaru_reflechis.mp3", duration = 223 },
        { name = "Peace Kushina", path = "ark_ost/ark_peace_kushina.mp3", duration = 152 },
        { name = "Promise", path = "ark_ost/ark_promise.mp3", duration = 197 },
        { name = "Somewhere", path = "ark_ost/ark_somewhere.mp3", duration = 269 },
        { name = "Strategy", path = "ark_ost/ark_strategy.mp3", duration = 99 },
        { name = "Student", path = "ark_ost/ark_student.mp3", duration = 192 },
        { name = "Suzume", path = "ark_ost/ark_suzume.mp3", duration = 273 },
        { name = "Tomoyo", path = "ark_ost/ark_tomoyo.mp3", duration = 137 },
        { name = "Town", path = "ark_ost/ark_town.mp3", duration = 111 },
        { name = "Training", path = "ark_ost/ark_training.mp3", duration = 124 },
        { name = "Waste", path = "ark_ost/ark_waste.mp3", duration = 201 },
        { name = "Way", path = "ark_ost/ark_way.mp3", duration = 118 },
        { name = "Wind", path = "ark_ost/ark_wind.mp3", duration = 213 },
        { name = "Wishy", path = "ark_ost/ark_wishy.mp3", duration = 124 },
        { name = "JoJo - Cheerful Journey", path = "ark_ost/ark_cheerfuljourney.mp3", duration = 106 },
        { name = "Hunter x Hunter - In The Palace", path = "ark_ost/ark_hxh_inthepalace.mp3", duration = 208 },
        { name = "Hunter x Hunter - The World Of Adventurers", path = "ark_ost/ark_hxh_worldofadventurers.mp3", duration = 161 },
    },

    ["Divers"] = {
        { name = "Inaya - Adem", path = "ark_ost/arkadam.mp3", duration = 307 },
        { name = "Aka 2", path = "ark_ost/ark_aka_2.mp3", duration = 175 },
        { name = "Amour Plastique", path = "ark_ost/ark_amourplastique.mp3", duration = 280 },
        { name = "Andor", path = "ark_ost/ark_andor.mp3", duration = 166 },
        { name = "Ankartic AL", path = "ark_ost/ark_ankartic_al.mp3", duration = 200 },
        { name = "Assassination Classroom", path = "ark_ost/ark_assclassroom.mp3", duration = 108 },
        { name = "Assassin's Creed", path = "ark_ost/ark_asscreed.mp3", duration = 240 },
        { name = "Beanie", path = "ark_ost/ark_beanie.mp3", duration = 155 },
        { name = "Black Clover - Meant", path = "ark_ost/ark_meant_bl.mp3", duration = 327 },
        { name = "Dante", path = "ark_ost/ark_dante.mp3", duration = 143 },
        { name = "Das Zweite Kapitel", path = "ark_ost/ark_daszweitekapitel.mp3", duration = 190 },
        { name = "Death Kyrie", path = "ark_ost/ark_death_kyrie.mp3", duration = 84 },
        { name = "Elu World", path = "ark_ost/ark_elu_world.mp3", duration = 173 },
        { name = "Ezio's Family", path = "ark_ost/ark_ezio.mp3", duration = 242 },
        { name = "Giadja", path = "ark_ost/ark_giadja.mp3", duration = 143 },
        { name = "Halo 1", path = "ark_ost/ark_halow1.mp3", duration = 148 },
        { name = "Halo 2", path = "ark_ost/ark_halow2.mp3", duration = 178 },
        { name = "Lacrimosa", path = "ark_ost/ark_lacri_ldsprime.mp3", duration = 201 },
        { name = "Magical", path = "ark_ost/ark_magical.mp3", duration = 164 },
        { name = "Monster", path = "ark_ost/ark_monster.mp3", duration = 223 },
        { name = "Mother Sea", path = "ark_ost/ark_mothersea_op.mp3", duration = 205 },
        { name = "Parasyte", path = "ark_ost/ark_parasyte.mp3", duration = 214 },
        { name = "Rhapsody", path = "ark_ost/ark_rhapsody_hh.mp3", duration = 159 },
        { name = "Roma AGK", path = "ark_ost/ark_roma_agk.mp3", duration = 287 },
        { name = "Sogeki", path = "ark_ost/ark_sogeki_op.mp3", duration = 137 },
        { name = "World", path = "ark_ost/ark_world.mp3", duration = 90 },
        { name = "Loading", path = "ark_ost/ark_ostloading.mp3", duration = 239 },
    }
}

function ARK_OST.IsValidMusicPath(path)
    for category, songs in pairs(ARK_OST.Music) do
        for _, songData in ipairs(songs) do
            if songData.path == path then
                return true
            end
        end
    end
    return false
end

function ARK_OST.GetSongByPath(path)
    for _, songs in pairs(ARK_OST.Music) do
        for _, songData in ipairs(songs) do
            if songData.path == path then return songData end
        end
    end
end

function ARK_OST.IsValidYouTubeID(id)
    if type(id) ~= "string" then return false end
    if #id ~= 11 then return false end

    return string.match(id, "^[%w%-_]+$") ~= nil
end

function ARK_OST.FormatTime(seconds)
    if not seconds or seconds <= 0 then return "00:00" end
    seconds = math.floor(seconds)
    local m = math.floor(seconds / 60)
    local s = seconds % 60
    return string.format("%02d:%02d", m, s)
end

function ARK_OST.ExtractYouTubeID(url)
    if type(url) ~= "string" then return nil end

    local id

    id = string.match(url, "youtube%.com/watch%?.*v=([%w%-_]+)")
    if id and ARK_OST.IsValidYouTubeID(id) then return id end

    id = string.match(url, "youtu%.be/([%w%-_]+)")
    if id and ARK_OST.IsValidYouTubeID(id) then return id end

    id = string.match(url, "youtube%.com/embed/([%w%-_]+)")
    if id and ARK_OST.IsValidYouTubeID(id) then return id end

    id = string.match(url, "youtube%.com/shorts/([%w%-_]+)")
    if id and ARK_OST.IsValidYouTubeID(id) then return id end

    return nil
end

