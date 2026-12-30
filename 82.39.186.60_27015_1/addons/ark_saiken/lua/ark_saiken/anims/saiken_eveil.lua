-- oink.industries
-- lua source: addons/ark_saiken/lua/ark_saiken/anims/saiken_eveil.lua
-- saiken_eveil.lua (26/11/2026, Toshi : « j aime pas les mouvement du perso il fait pas demon reprend ceux de Kyubi ») :
-- anims Storm de Naruto enfant en manteau de Kyubi (1nrv), reprises du kit Matatabi (D:\ss_matatabi\p_mode_partiel\anims_eveil.py),
-- modele copie sous un nom Saiken (nom interne du MDL change, sequences inchangees). Jouees par le proxy (cl_proxy_anim).
ARK_SAIKEN.AjouterAnims("models/slayn/arkaia/arkaia_saiken/anims/arkaia_saiken_eveil.mdl", {
    ["arkaia_matatabi_eveil_cmb00"] = { duree = 0.7667, boucle = false },
    ["arkaia_matatabi_eveil_cmb01"] = { duree = 0.9667, boucle = false },
    ["arkaia_matatabi_eveil_cmb02"] = { duree = 0.9333, boucle = false },
    ["arkaia_matatabi_eveil_cmb03"] = { duree = 0.9667, boucle = false },
    ["arkaia_matatabi_eveil_cmb04"] = { duree = 1.0333, boucle = false },
    ["arkaia_matatabi_eveil_awa00"] = { duree = 0.6333, boucle = false },
    ["arkaia_matatabi_eveil_nut0"] = { duree = 8.0000, boucle = true },
    ["arkaia_matatabi_eveil_run1"] = { duree = 0.4333, boucle = true },
})
-- fin de l'eveil tenue (la garde enchaine depuis cette pose, sans repasser debout)
ARK_SAIKEN.PROXY_TENIR_FIN = ARK_SAIKEN.PROXY_TENIR_FIN or {}
ARK_SAIKEN.PROXY_TENIR_FIN["arkaia_matatabi_eveil_awa00"] = 0.45
-- 26/11 (« ameliore les anim que ce soie fluide ») : course dont la cadence suit la vitesse image par image (480 u/s = cycle
-- normal), rotation du corps lissee (course : direction reelle du deplacement ; garde, eveil, combos : regard)
ARK_SAIKEN.PROXY_CADENCE_VITESSE = ARK_SAIKEN.PROXY_CADENCE_VITESSE or {}
ARK_SAIKEN.PROXY_CADENCE_VITESSE["arkaia_matatabi_eveil_run1"] = 480
ARK_SAIKEN.PROXY_LACET_LISSE = ARK_SAIKEN.PROXY_LACET_LISSE or {}
for _, s in ipairs({ "nut0", "run1", "awa00", "cmb00", "cmb01", "cmb02", "cmb03", "cmb04" }) do ARK_SAIKEN.PROXY_LACET_LISSE["arkaia_matatabi_eveil_" .. s] = true end

