-- oink.industries
-- lua source: addons/ark_combo/lua/ark_combo/sh_ark_combo_data.lua
--[[
    Combos produits par le banc de montage (ark_animtool).

    Colle ici le bloc "3. Table complete" de l'export, TEL QUEL. Rien a editer.

    Le runtime ne lit que ce qui concerne l'animation : seq, layer, start, dur,
    rate, cycleIn, cycleOut, weight, cancelAt. Les champs dmgMult et events sont
    ignores ici - les degats se reglent ailleurs. Les laisser ne coute rien et
    evite d'avoir a retoucher l'export a chaque fois.

    Les durees viennent de SequenceDuration : ne les reecris jamais a la main.
]]

ARK_COMBOS = ARK_COMBOS or {}

-- Copie de test séparée du montage sauvegardé demo_fondu_epee_20260905.
-- Durées mesurées dans l'éditeur ; aucun événement de dégâts.
ARK_COMBOS["epee_fluide_test"] = {
    duration = 2.266666735,
    clips = {
        {seq = "arkaia_m_sd_attack_2edgesword_cmb_01", layer = 1,
         start = 0, dur = 1.333333373, cycleIn = 0, cycleOut = 1,
         cancelAt = 0.7, blendIn = 0.14, blendCurve = "smooth"},
        {seq = "arkaia_m_sd_attack_2edgesword_cmb_03", layer = 1,
         start = 0.933333362, dur = 1.333333373, cycleIn = 0, cycleOut = 1,
         cancelAt = 0.7, blendIn = 0.14, blendCurve = "smooth", finisher = true},
    },
    events = {},
}

ARK_COMBOS["kenjutsu_test"] = {
    duration = 3.962,
    clips = {
        { anim = "ark_kenjutsu_test_1", seq = "toshi_arkaia_chudan_attack_upslash_attacker", layer = 1, start = 0.000, dur = 1.191, rate = 1.00, cycleIn = 0.000, cycleOut = 0.700, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
        { anim = "ark_kenjutsu_test_2", seq = "toshi_arkaia_chudan_attack_downslash_attacker", layer = 1, start = 0.833, dur = 1.194, rate = 1.00, cycleIn = 0.000, cycleOut = 0.703, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
        { anim = "ark_kenjutsu_test_3", seq = "toshi_arkaia_chudan_attack_dragonsweep_attacker", layer = 1, start = 1.670, dur = 1.721, rate = 1.00, cycleIn = 0.000, cycleOut = 0.567, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
        { anim = "ark_kenjutsu_test_4", seq = "toshi_arkaia_chudan_attack_pushkick_attacker", layer = 1, start = 2.874, dur = 1.087, rate = 1.00, cycleIn = 0.000, cycleOut = 0.510, weight = 1.00, cancelAt = 0.70, dmgMult = 1.00 },
    },
    events = {
        { t = 0.481, clip = 1, atFrac = 0.404, kind = "hit", dmgMult = 1.00 },
        { t = 1.280, clip = 2, atFrac = 0.374, kind = "hit", dmgMult = 1.00 },
        { t = 2.141, clip = 3, atFrac = 0.274, kind = "hit", dmgMult = 1.00 },
        { t = 3.441, clip = 4, atFrac = 0.521, kind = "hit", dmgMult = 1.00 },
    },
}


