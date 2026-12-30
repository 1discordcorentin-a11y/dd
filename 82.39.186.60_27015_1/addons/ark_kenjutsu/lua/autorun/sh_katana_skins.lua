-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/sh_katana_skins.lua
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

ArkKatanaSkins = ArkKatanaSkins or {}

-- LES QUATRE PLACES DU KATANA, REGLEES A L'OEIL PAR SLAYN (28 septembre 2026).
--
-- Ce sont les valeurs qu'il a posees dans l'editeur puis relevees a l'ecran :
-- elles servent de point de depart a tout le monde. Un joueur qui a deja son
-- propre reglage garde le sien — la table perso passe toujours devant.
--
-- `Hand2` et `Back2` sont la SECONDE lame du Kenjutsu Expert. Avant elles, la
-- gauche n'etait qu'un miroir calcule de la droite, et le miroir tombait a
-- cote : c'est ce qui faisait flotter un katana dans le vide.
ArkKatanaSkins.DefaultHandPos = Vector(-34.45, -0.29, -5.03)
ArkKatanaSkins.DefaultHandAng = Angle(9.55, 326.98, 144.02)
ArkKatanaSkins.DefaultBackPos = Vector(15, -31.23, -7.34)
ArkKatanaSkins.DefaultBackAng = Angle(30, 267.5, 46.49)
ArkKatanaSkins.DefaultHand2Pos = Vector(-34.65, 2.03, 4.02)
ArkKatanaSkins.DefaultHand2Ang = Angle(-158.76, 201.32, 161.46)
ArkKatanaSkins.DefaultBack2Pos = Vector(5.58, -26.65, 22.79)
ArkKatanaSkins.DefaultBack2Ang = Angle(-13.33, 259.77, -257.75)

ArkKatanaSkins.List = {
    { name = "Défaut", model = "models/slayn/arkaia/arkaia_epee13_bane/arkaia_epee13_bane.mdl", boutique_id = nil },
    { name = "Skin 1", model = "models/slayn/arkaia/arkaia_epee_bane/arkaia_epee_bane.mdl", boutique_id = "ark_katana_skin_1" },
    { name = "Skin 2", model = "models/slayn/arkaia/arkaia_epee_bane_12/arkaia_epee_bane_12.mdl", boutique_id = "ark_katana_skin_2" },
    { name = "Skin 3", model = "models/slayn/arkaia/arkaia_epee_bane_23/arkaia_epee_bane_23.mdl", boutique_id = "ark_katana_skin_3" },
    { name = "Skin 4", model = "models/slayn/arkaia/arkaia_epee_bane_34/arkaia_epee_bane_34.mdl", boutique_id = "ark_katana_skin_4" },
    { name = "Skin 5", model = "models/slayn/arkaia/arkaia_epee_bane_43/arkaia_epee_bane_43.mdl", boutique_id = "ark_katana_skin_5" },
    { name = "Skin 6", model = "models/slayn/arkaia/arkaia_epee_bane_44/arkaia_epee_bane_44.mdl", boutique_id = "ark_katana_skin_6" },
    { name = "Skin 7", model = "models/slayn/arkaia/arkaia_epee_bane_45/arkaia_epee_bane_45.mdl", boutique_id = "ark_katana_skin_7" },
    { name = "Skin 8", model = "models/slayn/arkaia/arkaia_epee_bane_46/arkaia_epee_bane_46.mdl", boutique_id = "ark_katana_skin_8" },
    { name = "Skin 9", model = "models/slayn/arkaia/arkaia_epee_bane_47/arkaia_epee_bane_47.mdl", boutique_id = "ark_katana_skin_9" },
    { name = "Skin 10", model = "models/slayn/arkaia/arkaia_epee_bane_2/arkaia_epee_bane_2.mdl", boutique_id = "ark_katana_skin_10" },
    { name = "Skin 11", model = "models/slayn/arkaia/arkaia_epee_bane_3/arkaia_epee_bane_3.mdl", boutique_id = "ark_katana_skin_11" },
    { name = "Skin 12", model = "models/slayn/arkaia/arkaia_epee_bane_4/arkaia_epee_bane_4.mdl", boutique_id = "ark_katana_skin_12" },
    { name = "Skin 13", model = "models/slayn/arkaia/arkaia_epee_bane_5/arkaia_epee_bane_5.mdl", boutique_id = "ark_katana_skin_13" },
    { name = "Skin 14", model = "models/slayn/arkaia/arkaia_epee_bane_6/arkaia_epee_bane_6.mdl", boutique_id = "ark_katana_skin_14" },
    { name = "Skin 15", model = "models/slayn/arkaia/arkaia_epee_bane_7/arkaia_epee_bane_7.mdl", boutique_id = "ark_katana_skin_15" },
    { name = "Skin 16", model = "models/slayn/arkaia/arkaia_epee_bane_8/arkaia_epee_bane_8.mdl", boutique_id = "ark_katana_skin_16" },
    { name = "Skin 17", model = "models/slayn/arkaia/arkaia_epee_bane_9/arkaia_epee_bane_9.mdl", boutique_id = "ark_katana_skin_17" },
    { name = "Skin 18", model = "models/slayn/arkaia/arkaia_epee_bane_10/arkaia_epee_bane_10.mdl", boutique_id = "ark_katana_skin_18" },
    { name = "Skin 19", model = "models/slayn/arkaia/arkaia_epee_bane_11/arkaia_epee_bane_11.mdl", boutique_id = "ark_katana_skin_19" },
    { name = "Skin 20", model = "models/slayn/arkaia/arkaia_epee_bane_13/arkaia_epee_bane_13.mdl", boutique_id = "ark_katana_skin_20" },
    { name = "Skin 21", model = "models/slayn/arkaia/arkaia_epee_bane_14/arkaia_epee_bane_14.mdl", boutique_id = "ark_katana_skin_21" },
    { name = "Skin 22", model = "models/slayn/arkaia/arkaia_epee_bane_15/arkaia_epee_bane_15.mdl", boutique_id = "ark_katana_skin_22" },
    { name = "Skin 23", model = "models/slayn/arkaia/arkaia_epee_bane_16/arkaia_epee_bane_16.mdl", boutique_id = "ark_katana_skin_23" },
    { name = "Skin 24", model = "models/slayn/arkaia/arkaia_epee_bane_17/arkaia_epee_bane_17.mdl", boutique_id = "ark_katana_skin_24" },
    { name = "Skin 25", model = "models/slayn/arkaia/arkaia_epee_bane_18/arkaia_epee_bane_18.mdl", boutique_id = "ark_katana_skin_25" },
    { name = "Skin 26", model = "models/slayn/arkaia/arkaia_epee_bane_19/arkaia_epee_bane_19.mdl", boutique_id = "ark_katana_skin_26" },
    -- 27, 30 et 31 manquaient (27/11/2026) : vendus par la boutique, le serveur ne les
    -- trouvait pas ici et refusait l'equipement en silence, la lame restait celle de base.
    { name = "Skin 27", model = "models/slayn/arkaia/arkaia_epee_bane_20/arkaia_epee_bane_20.mdl", boutique_id = "ark_katana_skin_27" },
    { name = "Skin 28", model = "models/slayn/arkaia/arkaia_epee_bane_21/arkaia_epee_bane_21.mdl", boutique_id = "ark_katana_skin_28" },
    { name = "Skin 29", model = "models/slayn/arkaia/arkaia_epee_bane_22/arkaia_epee_bane_22.mdl", boutique_id = "ark_katana_skin_29" },
    { name = "Skin 30", model = "models/slayn/arkaia/arkaia_epee_bane_24/arkaia_epee_bane_24.mdl", boutique_id = "ark_katana_skin_30" },
    { name = "Skin 31", model = "models/slayn/arkaia/arkaia_epee_bane_25/arkaia_epee_bane_25.mdl", boutique_id = "ark_katana_skin_31" },
    { name = "Skin 32", model = "models/slayn/arkaia/arkaia_epee_bane_26/arkaia_epee_bane_26.mdl", boutique_id = "ark_katana_skin_32" },
    { name = "Skin 33", model = "models/slayn/arkaia/arkaia_epee_bane_27/arkaia_epee_bane_27.mdl", boutique_id = "ark_katana_skin_33" },
    { name = "Skin 34", model = "models/slayn/arkaia/arkaia_epee_bane_28/arkaia_epee_bane_28.mdl", boutique_id = "ark_katana_skin_34" },
    { name = "Skin 35", model = "models/slayn/arkaia/arkaia_epee_bane_29/arkaia_epee_bane_29.mdl", boutique_id = "ark_katana_skin_35" },
    { name = "Skin 36", model = "models/slayn/arkaia/arkaia_epee_bane_30/arkaia_epee_bane_30.mdl", boutique_id = "ark_katana_skin_36" },
    { name = "Skin 37", model = "models/slayn/arkaia/arkaia_epee_bane_31/arkaia_epee_bane_31.mdl", boutique_id = "ark_katana_skin_37" },
    { name = "Skin 38", model = "models/slayn/arkaia/arkaia_epee_bane_32/arkaia_epee_bane_32.mdl", boutique_id = "ark_katana_skin_38" },
    { name = "Skin 39", model = "models/slayn/arkaia/arkaia_epee_bane_33/arkaia_epee_bane_33.mdl", boutique_id = "ark_katana_skin_39" },
    { name = "Skin 40", model = "models/slayn/arkaia/arkaia_epee_bane_35/arkaia_epee_bane_35.mdl", boutique_id = "ark_katana_skin_40" },
    { name = "Skin 41", model = "models/slayn/arkaia/arkaia_epee_bane_36/arkaia_epee_bane_36.mdl", boutique_id = "ark_katana_skin_41" },
    { name = "Skin 42", model = "models/slayn/arkaia/arkaia_epee_bane_37/arkaia_epee_bane_37.mdl", boutique_id = "ark_katana_skin_42" },
    { name = "Skin 43", model = "models/slayn/arkaia/arkaia_epee_bane_38/arkaia_epee_bane_38.mdl", boutique_id = "ark_katana_skin_43" },
    { name = "Skin 44", model = "models/slayn/arkaia/arkaia_epee_bane_39/arkaia_epee_bane_39.mdl", boutique_id = "ark_katana_skin_44" },
    { name = "Skin 45", model = "models/slayn/arkaia/arkaia_epee_bane_40/arkaia_epee_bane_40.mdl", boutique_id = "ark_katana_skin_45" },
    { name = "Skin 46", model = "models/slayn/arkaia/arkaia_epee_bane_41/arkaia_epee_bane_41.mdl", boutique_id = "ark_katana_skin_46" },
    { name = "Skin 47", model = "models/slayn/arkaia/arkaia_epee_bane_42/arkaia_epee_bane_42.mdl", boutique_id = "ark_katana_skin_47" },
    { name = "Early Access", model = "models/arkaia/slayn/686/epee_props/katana_early/katana_early.mdl", boutique_id = "ark_katana_skin_early" },
}

-- BEGIN WEB KATANAS
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_5e63a3cef3", name="Lame 001", model="models/slayn/arkaia/arkaia_lame_5e63a3cef3/arkaia_lame_5e63a3cef3.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_3331e8a68d", name="Lame 002", model="models/slayn/arkaia/arkaia_lame_3331e8a68d/arkaia_lame_3331e8a68d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b9ca6fd6fa", name="Lame 003", model="models/slayn/arkaia/arkaia_lame_b9ca6fd6fa/arkaia_lame_b9ca6fd6fa.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1ad52bab6c", name="Lame 004", model="models/slayn/arkaia/arkaia_lame_1ad52bab6c/arkaia_lame_1ad52bab6c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_142c8c3895", name="Lame 005", model="models/slayn/arkaia/arkaia_lame_142c8c3895/arkaia_lame_142c8c3895.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_d2dcf87c3c", name="Lame 007", model="models/slayn/arkaia/arkaia_lame_d2dcf87c3c/arkaia_lame_d2dcf87c3c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c3090c40c2", name="Lame 008", model="models/slayn/arkaia/arkaia_lame_c3090c40c2/arkaia_lame_c3090c40c2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b0b15e0b92", name="Lame 009", model="models/slayn/arkaia/arkaia_lame_b0b15e0b92/arkaia_lame_b0b15e0b92.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_6727b8748c", name="Lame 010", model="models/slayn/arkaia/arkaia_lame_6727b8748c/arkaia_lame_6727b8748c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a122982631", name="Lame 011", model="models/slayn/arkaia/arkaia_lame_a122982631/arkaia_lame_a122982631.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a9e2d667b2", name="Lame 012", model="models/slayn/arkaia/arkaia_lame_a9e2d667b2/arkaia_lame_a9e2d667b2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2b5f3104cf", name="Lame 013", model="models/slayn/arkaia/arkaia_lame_2b5f3104cf/arkaia_lame_2b5f3104cf.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_25c9c23cee", name="Lame 014", model="models/slayn/arkaia/arkaia_lame_25c9c23cee/arkaia_lame_25c9c23cee.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c89842e771", name="Lame 015", model="models/slayn/arkaia/arkaia_lame_c89842e771/arkaia_lame_c89842e771.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_53fa8089ca", name="Lame 016", model="models/slayn/arkaia/arkaia_lame_53fa8089ca/arkaia_lame_53fa8089ca.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c2d95cd4b9", name="Lame 017", model="models/slayn/arkaia/arkaia_lame_c2d95cd4b9/arkaia_lame_c2d95cd4b9.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_8ba592f448", name="Lame 018", model="models/slayn/arkaia/arkaia_lame_8ba592f448/arkaia_lame_8ba592f448.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_69d091d12d", name="Lame 019", model="models/slayn/arkaia/arkaia_lame_69d091d12d/arkaia_lame_69d091d12d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_5ab8922dcc", name="Lame 020", model="models/slayn/arkaia/arkaia_lame_5ab8922dcc/arkaia_lame_5ab8922dcc.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b0601bc5cb", name="Lame 021", model="models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b0601bc5cb_skin_1", name="Lame 021 · Variante 2", model="models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin=1 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b0601bc5cb_skin_2", name="Lame 021 · Variante 3", model="models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin=2 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b0601bc5cb_skin_3", name="Lame 021 · Variante 4", model="models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin=3 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b0601bc5cb_skin_4", name="Lame 021 · Variante 5", model="models/slayn/arkaia/arkaia_lame_b0601bc5cb/arkaia_lame_b0601bc5cb.mdl", skin=4 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_0e613c600d", name="Lame 022", model="models/slayn/arkaia/arkaia_lame_0e613c600d/arkaia_lame_0e613c600d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a6ac72bb84", name="Lame 023", model="models/slayn/arkaia/arkaia_lame_a6ac72bb84/arkaia_lame_a6ac72bb84.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_fc382b4b48", name="Lame 024", model="models/slayn/arkaia/arkaia_lame_fc382b4b48/arkaia_lame_fc382b4b48.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b7034fe1ce", name="Lame 025", model="models/slayn/arkaia/arkaia_lame_b7034fe1ce/arkaia_lame_b7034fe1ce.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_612c873e5e", name="Lame 026", model="models/slayn/arkaia/arkaia_lame_612c873e5e/arkaia_lame_612c873e5e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1ad9902b0f", name="Lame 027", model="models/slayn/arkaia/arkaia_lame_1ad9902b0f/arkaia_lame_1ad9902b0f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_4cb8eba919", name="Lame 031", model="models/slayn/arkaia/arkaia_lame_4cb8eba919/arkaia_lame_4cb8eba919.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_053084aec8", name="Lame 032", model="models/slayn/arkaia/arkaia_lame_053084aec8/arkaia_lame_053084aec8.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_733d774580", name="Lame 033", model="models/slayn/arkaia/arkaia_lame_733d774580/arkaia_lame_733d774580.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2a350efb09", name="Lame 034", model="models/slayn/arkaia/arkaia_lame_2a350efb09/arkaia_lame_2a350efb09.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_55c479819c", name="Lame 035", model="models/slayn/arkaia/arkaia_lame_55c479819c/arkaia_lame_55c479819c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c4c88fd05e", name="Lame 036", model="models/slayn/arkaia/arkaia_lame_c4c88fd05e/arkaia_lame_c4c88fd05e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b2830d3b2f", name="Lame 037", model="models/slayn/arkaia/arkaia_lame_b2830d3b2f/arkaia_lame_b2830d3b2f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a97312444d", name="Lame 038", model="models/slayn/arkaia/arkaia_lame_a97312444d/arkaia_lame_a97312444d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_5998dfb7b9", name="Lame 039", model="models/slayn/arkaia/arkaia_lame_5998dfb7b9/arkaia_lame_5998dfb7b9.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_70ebb5fcd5", name="Lame 040", model="models/slayn/arkaia/arkaia_lame_70ebb5fcd5/arkaia_lame_70ebb5fcd5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_24f7baebe6", name="Lame 041", model="models/slayn/arkaia/arkaia_lame_24f7baebe6/arkaia_lame_24f7baebe6.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c55ba7a180", name="Lame 042", model="models/slayn/arkaia/arkaia_lame_c55ba7a180/arkaia_lame_c55ba7a180.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b4a63c78d7", name="Lame 043", model="models/slayn/arkaia/arkaia_lame_b4a63c78d7/arkaia_lame_b4a63c78d7.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_d2dbb2d904", name="Lame 044", model="models/slayn/arkaia/arkaia_lame_d2dbb2d904/arkaia_lame_d2dbb2d904.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f025d8b11c", name="Lame 045", model="models/slayn/arkaia/arkaia_lame_f025d8b11c/arkaia_lame_f025d8b11c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_eb24a86e54", name="Lame 046", model="models/slayn/arkaia/arkaia_lame_eb24a86e54/arkaia_lame_eb24a86e54.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c4825c8f1c", name="Lame 047", model="models/slayn/arkaia/arkaia_lame_c4825c8f1c/arkaia_lame_c4825c8f1c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2b1c45927f", name="Lame 048", model="models/slayn/arkaia/arkaia_lame_2b1c45927f/arkaia_lame_2b1c45927f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ed41644519", name="Lame 049", model="models/slayn/arkaia/arkaia_lame_ed41644519/arkaia_lame_ed41644519.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2ccc49deb2", name="Lame 050", model="models/slayn/arkaia/arkaia_lame_2ccc49deb2/arkaia_lame_2ccc49deb2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_d44b943909", name="Lame 051", model="models/slayn/arkaia/arkaia_lame_d44b943909/arkaia_lame_d44b943909.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_7de985a42e", name="Lame 053", model="models/slayn/arkaia/arkaia_lame_7de985a42e/arkaia_lame_7de985a42e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c9d41f3fd0", name="Lame 054", model="models/slayn/arkaia/arkaia_lame_c9d41f3fd0/arkaia_lame_c9d41f3fd0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_059644c31c", name="Lame 055", model="models/slayn/arkaia/arkaia_lame_059644c31c/arkaia_lame_059644c31c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_14d5a6978a", name="Lame 056", model="models/slayn/arkaia/arkaia_lame_14d5a6978a/arkaia_lame_14d5a6978a.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2d0b931df6", name="Lame 057", model="models/slayn/arkaia/arkaia_lame_2d0b931df6/arkaia_lame_2d0b931df6.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_cc9dc3931a", name="Lame 058", model="models/slayn/arkaia/arkaia_lame_cc9dc3931a/arkaia_lame_cc9dc3931a.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_526f930b04", name="Lame 059", model="models/slayn/arkaia/arkaia_lame_526f930b04/arkaia_lame_526f930b04.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1f1fbbcb4d", name="Lame 060", model="models/slayn/arkaia/arkaia_lame_1f1fbbcb4d/arkaia_lame_1f1fbbcb4d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_18573675ab", name="Lame 061", model="models/slayn/arkaia/arkaia_lame_18573675ab/arkaia_lame_18573675ab.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_fea7a53e45", name="Lame 062", model="models/slayn/arkaia/arkaia_lame_fea7a53e45/arkaia_lame_fea7a53e45.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_be7077e340", name="Lame 063", model="models/slayn/arkaia/arkaia_lame_be7077e340/arkaia_lame_be7077e340.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_af6fea898c", name="Lame 064", model="models/slayn/arkaia/arkaia_lame_af6fea898c/arkaia_lame_af6fea898c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f110ea09b5", name="Lame 065", model="models/slayn/arkaia/arkaia_lame_f110ea09b5/arkaia_lame_f110ea09b5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_8e925a66a0", name="Lame 067", model="models/slayn/arkaia/arkaia_lame_8e925a66a0/arkaia_lame_8e925a66a0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_3d98cbb909", name="Lame 069", model="models/slayn/arkaia/arkaia_lame_3d98cbb909/arkaia_lame_3d98cbb909.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_83af8539c4", name="Lame 070", model="models/slayn/arkaia/arkaia_lame_83af8539c4/arkaia_lame_83af8539c4.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b78d05f68a", name="Lame 071", model="models/slayn/arkaia/arkaia_lame_b78d05f68a/arkaia_lame_b78d05f68a.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c949c7d870", name="Lame 073", model="models/slayn/arkaia/arkaia_lame_c949c7d870/arkaia_lame_c949c7d870.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_23fa7c6e79", name="Lame 074", model="models/slayn/arkaia/arkaia_lame_23fa7c6e79/arkaia_lame_23fa7c6e79.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1186bb2415", name="Lame 075", model="models/slayn/arkaia/arkaia_lame_1186bb2415/arkaia_lame_1186bb2415.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1b51d97992", name="Lame 076", model="models/slayn/arkaia/arkaia_lame_1b51d97992/arkaia_lame_1b51d97992.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1a217684d8", name="Lame 077", model="models/slayn/arkaia/arkaia_lame_1a217684d8/arkaia_lame_1a217684d8.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_422292b8c5", name="Lame 078", model="models/slayn/arkaia/arkaia_lame_422292b8c5/arkaia_lame_422292b8c5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_91cc3005fc", name="Lame 079", model="models/slayn/arkaia/arkaia_lame_91cc3005fc/arkaia_lame_91cc3005fc.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_0f0721ff78", name="Lame 080", model="models/slayn/arkaia/arkaia_lame_0f0721ff78/arkaia_lame_0f0721ff78.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1659914ef5", name="Lame 081", model="models/slayn/arkaia/arkaia_lame_1659914ef5/arkaia_lame_1659914ef5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_9c82b09681", name="Lame 082", model="models/slayn/arkaia/arkaia_lame_9c82b09681/arkaia_lame_9c82b09681.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ed9bf84539", name="Lame 083", model="models/slayn/arkaia/arkaia_lame_ed9bf84539/arkaia_lame_ed9bf84539.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_35b904a4c0", name="Lame 084", model="models/slayn/arkaia/arkaia_lame_35b904a4c0/arkaia_lame_35b904a4c0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a6d853c99f", name="Lame 085", model="models/slayn/arkaia/arkaia_lame_a6d853c99f/arkaia_lame_a6d853c99f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_818e610b58", name="Lame 086", model="models/slayn/arkaia/arkaia_lame_818e610b58/arkaia_lame_818e610b58.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b4eed96f0d", name="Lame 087", model="models/slayn/arkaia/arkaia_lame_b4eed96f0d/arkaia_lame_b4eed96f0d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_e6fdab19e3", name="Lame 088", model="models/slayn/arkaia/arkaia_lame_e6fdab19e3/arkaia_lame_e6fdab19e3.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b8f8eb4e97", name="Lame 089", model="models/slayn/arkaia/arkaia_lame_b8f8eb4e97/arkaia_lame_b8f8eb4e97.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_7d074dad30", name="Lame 090", model="models/slayn/arkaia/arkaia_lame_7d074dad30/arkaia_lame_7d074dad30.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_24a2fc79b7", name="Lame 091", model="models/slayn/arkaia/arkaia_lame_24a2fc79b7/arkaia_lame_24a2fc79b7.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f672a935d0", name="Lame 092", model="models/slayn/arkaia/arkaia_lame_f672a935d0/arkaia_lame_f672a935d0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_da8d194a8e", name="Lame 093", model="models/slayn/arkaia/arkaia_lame_da8d194a8e/arkaia_lame_da8d194a8e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ae7bd8cfbe", name="Lame 094", model="models/slayn/arkaia/arkaia_lame_ae7bd8cfbe/arkaia_lame_ae7bd8cfbe.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a3d7f5891e", name="Lame 095", model="models/slayn/arkaia/arkaia_lame_a3d7f5891e/arkaia_lame_a3d7f5891e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_5253f59325", name="Lame 096", model="models/slayn/arkaia/arkaia_lame_5253f59325/arkaia_lame_5253f59325.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f4454f2ec8", name="Lame 097", model="models/slayn/arkaia/arkaia_lame_f4454f2ec8/arkaia_lame_f4454f2ec8.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_57884a1a47", name="Lame 098", model="models/slayn/arkaia/arkaia_lame_57884a1a47/arkaia_lame_57884a1a47.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b42785b4d2", name="Lame 099", model="models/slayn/arkaia/arkaia_lame_b42785b4d2/arkaia_lame_b42785b4d2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c25cbd0d5e", name="Lame 100", model="models/slayn/arkaia/arkaia_lame_c25cbd0d5e/arkaia_lame_c25cbd0d5e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_57500161ba", name="Lame 101", model="models/slayn/arkaia/arkaia_lame_57500161ba/arkaia_lame_57500161ba.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_11281ad6e8", name="Lame 102", model="models/slayn/arkaia/arkaia_lame_11281ad6e8/arkaia_lame_11281ad6e8.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_715b215616", name="Lame 103", model="models/slayn/arkaia/arkaia_lame_715b215616/arkaia_lame_715b215616.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_29a1c93edb", name="Lame 105", model="models/slayn/arkaia/arkaia_lame_29a1c93edb/arkaia_lame_29a1c93edb.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_d8b8a784a4", name="Lame 106", model="models/slayn/arkaia/arkaia_lame_d8b8a784a4/arkaia_lame_d8b8a784a4.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_785cbc8a12", name="Lame 107", model="models/slayn/arkaia/arkaia_lame_785cbc8a12/arkaia_lame_785cbc8a12.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_314fb71319", name="Lame 108", model="models/slayn/arkaia/arkaia_lame_314fb71319/arkaia_lame_314fb71319.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_da047c9eb1", name="Lame 110", model="models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_da047c9eb1_skin_1", name="Lame 110 · Variante 2", model="models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin=1 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_da047c9eb1_skin_2", name="Lame 110 · Variante 3", model="models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin=2 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_da047c9eb1_skin_3", name="Lame 110 · Variante 4", model="models/slayn/arkaia/arkaia_lame_da047c9eb1/arkaia_lame_da047c9eb1.mdl", skin=3 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2b1095e579", name="Lame 112", model="models/slayn/arkaia/arkaia_lame_2b1095e579/arkaia_lame_2b1095e579.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c6ced4cf2d", name="Lame 113", model="models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c6ced4cf2d_skin_1", name="Lame 113 · Variante 2", model="models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin=1 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c6ced4cf2d_skin_2", name="Lame 113 · Variante 3", model="models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin=2 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c6ced4cf2d_skin_3", name="Lame 113 · Variante 4", model="models/slayn/arkaia/arkaia_lame_c6ced4cf2d/arkaia_lame_c6ced4cf2d.mdl", skin=3 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_d14fb89e77", name="Lame 114", model="models/slayn/arkaia/arkaia_lame_d14fb89e77/arkaia_lame_d14fb89e77.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f5b12d9e09", name="Lame 115", model="models/slayn/arkaia/arkaia_lame_f5b12d9e09/arkaia_lame_f5b12d9e09.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_fbae15fd2b", name="Lame 116", model="models/slayn/arkaia/arkaia_lame_fbae15fd2b/arkaia_lame_fbae15fd2b.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ab7ebfc4f0", name="Lame 117", model="models/slayn/arkaia/arkaia_lame_ab7ebfc4f0/arkaia_lame_ab7ebfc4f0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_4c21682da9", name="Lame 118", model="models/slayn/arkaia/arkaia_lame_4c21682da9/arkaia_lame_4c21682da9.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_d75e4052f4", name="Lame 119", model="models/slayn/arkaia/arkaia_lame_d75e4052f4/arkaia_lame_d75e4052f4.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a270cf3073", name="Lame 120", model="models/slayn/arkaia/arkaia_lame_a270cf3073/arkaia_lame_a270cf3073.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_790e2ae357", name="Lame 121", model="models/slayn/arkaia/arkaia_lame_790e2ae357/arkaia_lame_790e2ae357.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_30d972b738", name="Lame 122", model="models/slayn/arkaia/arkaia_lame_30d972b738/arkaia_lame_30d972b738.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a38e80b8d7", name="Lame 123", model="models/slayn/arkaia/arkaia_lame_a38e80b8d7/arkaia_lame_a38e80b8d7.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_33dff06949", name="Lame 124", model="models/slayn/arkaia/arkaia_lame_33dff06949/arkaia_lame_33dff06949.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_06577e20fe", name="Lame 125", model="models/slayn/arkaia/arkaia_lame_06577e20fe/arkaia_lame_06577e20fe.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_dd3e312362", name="Lame 126", model="models/slayn/arkaia/arkaia_lame_dd3e312362/arkaia_lame_dd3e312362.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_6c06784a5c", name="Lame 127", model="models/slayn/arkaia/arkaia_lame_6c06784a5c/arkaia_lame_6c06784a5c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_e9a0f476b0", name="Lame 129", model="models/slayn/arkaia/arkaia_lame_e9a0f476b0/arkaia_lame_e9a0f476b0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_64396dbf9c", name="Lame 130", model="models/slayn/arkaia/arkaia_lame_64396dbf9c/arkaia_lame_64396dbf9c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_dc6fe14b60", name="Lame 131", model="models/slayn/arkaia/arkaia_lame_dc6fe14b60/arkaia_lame_dc6fe14b60.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_301ba16a1d", name="Lame 132", model="models/slayn/arkaia/arkaia_lame_301ba16a1d/arkaia_lame_301ba16a1d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f9b651a689", name="Lame 133", model="models/slayn/arkaia/arkaia_lame_f9b651a689/arkaia_lame_f9b651a689.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c4b1c61898", name="Lame 134", model="models/slayn/arkaia/arkaia_lame_c4b1c61898/arkaia_lame_c4b1c61898.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_6e4ce7c492", name="Lame 135", model="models/slayn/arkaia/arkaia_lame_6e4ce7c492/arkaia_lame_6e4ce7c492.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_b3de581f17", name="Lame 136", model="models/slayn/arkaia/arkaia_lame_b3de581f17/arkaia_lame_b3de581f17.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_54af4a78bf", name="Lame 137", model="models/slayn/arkaia/arkaia_lame_54af4a78bf/arkaia_lame_54af4a78bf.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_16da9601a9", name="Lame 138", model="models/slayn/arkaia/arkaia_lame_16da9601a9/arkaia_lame_16da9601a9.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_929994c7b5", name="Lame 139", model="models/slayn/arkaia/arkaia_lame_929994c7b5/arkaia_lame_929994c7b5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1366f68490", name="Lame 140", model="models/slayn/arkaia/arkaia_lame_1366f68490/arkaia_lame_1366f68490.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_94cb89b177", name="Lame 141", model="models/slayn/arkaia/arkaia_lame_94cb89b177/arkaia_lame_94cb89b177.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2b2dac57c2", name="Lame 142", model="models/slayn/arkaia/arkaia_lame_2b2dac57c2/arkaia_lame_2b2dac57c2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_355f1ad2b5", name="Lame 143", model="models/slayn/arkaia/arkaia_lame_355f1ad2b5/arkaia_lame_355f1ad2b5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_6735ab556e", name="Lame 144", model="models/slayn/arkaia/arkaia_lame_6735ab556e/arkaia_lame_6735ab556e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_238005347e", name="Lame 145", model="models/slayn/arkaia/arkaia_lame_238005347e/arkaia_lame_238005347e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_8162f64d96", name="Lame 146", model="models/slayn/arkaia/arkaia_lame_8162f64d96/arkaia_lame_8162f64d96.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_2b683a3a78", name="Lame 147", model="models/slayn/arkaia/arkaia_lame_2b683a3a78/arkaia_lame_2b683a3a78.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_54a59e0988", name="Lame 148", model="models/slayn/arkaia/arkaia_lame_54a59e0988/arkaia_lame_54a59e0988.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f5750a78ec", name="Lame 149", model="models/slayn/arkaia/arkaia_lame_f5750a78ec/arkaia_lame_f5750a78ec.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_200e87f24d", name="Lame 150", model="models/slayn/arkaia/arkaia_lame_200e87f24d/arkaia_lame_200e87f24d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_925e2d1d0d", name="Lame 151", model="models/slayn/arkaia/arkaia_lame_925e2d1d0d/arkaia_lame_925e2d1d0d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f61ed1a6a1", name="Lame 152", model="models/slayn/arkaia/arkaia_lame_f61ed1a6a1/arkaia_lame_f61ed1a6a1.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ca660db6dd", name="Lame 153", model="models/slayn/arkaia/arkaia_lame_ca660db6dd/arkaia_lame_ca660db6dd.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_82d4196d0c", name="Lame 154", model="models/slayn/arkaia/arkaia_lame_82d4196d0c/arkaia_lame_82d4196d0c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_e3cd18403f", name="Lame 155", model="models/slayn/arkaia/arkaia_lame_e3cd18403f/arkaia_lame_e3cd18403f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_90c4a360f0", name="Lame 156", model="models/slayn/arkaia/arkaia_lame_90c4a360f0/arkaia_lame_90c4a360f0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ed06b88a4d", name="Lame 157", model="models/slayn/arkaia/arkaia_lame_ed06b88a4d/arkaia_lame_ed06b88a4d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_25f98502fc", name="Lame 158", model="models/slayn/arkaia/arkaia_lame_25f98502fc/arkaia_lame_25f98502fc.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c0d19446b5", name="Lame 159", model="models/slayn/arkaia/arkaia_lame_c0d19446b5/arkaia_lame_c0d19446b5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_fd63144042", name="Lame 160", model="models/slayn/arkaia/arkaia_lame_fd63144042/arkaia_lame_fd63144042.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_4226afac4f", name="Lame 161", model="models/slayn/arkaia/arkaia_lame_4226afac4f/arkaia_lame_4226afac4f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_8c170dadd0", name="Lame 162", model="models/slayn/arkaia/arkaia_lame_8c170dadd0/arkaia_lame_8c170dadd0.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ed0c4609d7", name="Lame 163", model="models/slayn/arkaia/arkaia_lame_ed0c4609d7/arkaia_lame_ed0c4609d7.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_758ad01fcd", name="Lame 164", model="models/slayn/arkaia/arkaia_lame_758ad01fcd/arkaia_lame_758ad01fcd.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_82d758ddd5", name="Lame 165", model="models/slayn/arkaia/arkaia_lame_82d758ddd5/arkaia_lame_82d758ddd5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_3cfb3d8869", name="Lame 166", model="models/slayn/arkaia/arkaia_lame_3cfb3d8869/arkaia_lame_3cfb3d8869.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a770d8cfd7", name="Lame 167", model="models/slayn/arkaia/arkaia_lame_a770d8cfd7/arkaia_lame_a770d8cfd7.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_49e9b1f385", name="Lame 168", model="models/slayn/arkaia/arkaia_lame_49e9b1f385/arkaia_lame_49e9b1f385.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ae840b9ad8", name="Lame 169", model="models/slayn/arkaia/arkaia_lame_ae840b9ad8/arkaia_lame_ae840b9ad8.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1d3d5bcf44", name="Lame 170", model="models/slayn/arkaia/arkaia_lame_1d3d5bcf44/arkaia_lame_1d3d5bcf44.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_f01299f911", name="Lame 171", model="models/slayn/arkaia/arkaia_lame_f01299f911/arkaia_lame_f01299f911.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_75883f7e91", name="Lame 172", model="models/slayn/arkaia/arkaia_lame_75883f7e91/arkaia_lame_75883f7e91.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_e962ac5df2", name="Lame 173", model="models/slayn/arkaia/arkaia_lame_e962ac5df2/arkaia_lame_e962ac5df2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_5e8d829e86", name="Lame 174", model="models/slayn/arkaia/arkaia_lame_5e8d829e86/arkaia_lame_5e8d829e86.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a205b9fe5a", name="Lame 175", model="models/slayn/arkaia/arkaia_lame_a205b9fe5a/arkaia_lame_a205b9fe5a.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1519454d60", name="Lame 176", model="models/slayn/arkaia/arkaia_lame_1519454d60/arkaia_lame_1519454d60.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_0a3d9d566c", name="Lame 177", model="models/slayn/arkaia/arkaia_lame_0a3d9d566c/arkaia_lame_0a3d9d566c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_35aab57fbb", name="Lame 178", model="models/slayn/arkaia/arkaia_lame_35aab57fbb/arkaia_lame_35aab57fbb.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ce14bc870c", name="Lame 179", model="models/slayn/arkaia/arkaia_lame_ce14bc870c/arkaia_lame_ce14bc870c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_9f6cd7484f", name="Lame 180", model="models/slayn/arkaia/arkaia_lame_9f6cd7484f/arkaia_lame_9f6cd7484f.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_82e803ebe2", name="Lame 181", model="models/slayn/arkaia/arkaia_lame_82e803ebe2/arkaia_lame_82e803ebe2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_be1ab6ec8c", name="Lame 182", model="models/slayn/arkaia/arkaia_lame_be1ab6ec8c/arkaia_lame_be1ab6ec8c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_bb65793676", name="Lame 183", model="models/slayn/arkaia/arkaia_lame_bb65793676/arkaia_lame_bb65793676.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_def61ad36d", name="Lame 184", model="models/slayn/arkaia/arkaia_lame_def61ad36d/arkaia_lame_def61ad36d.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_029c9d1031", name="Lame 185", model="models/slayn/arkaia/arkaia_lame_029c9d1031/arkaia_lame_029c9d1031.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_59be349554", name="Lame 186", model="models/slayn/arkaia/arkaia_lame_59be349554/arkaia_lame_59be349554.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_7e0edf9687", name="Lame 187", model="models/slayn/arkaia/arkaia_lame_7e0edf9687/arkaia_lame_7e0edf9687.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a697189071", name="Lame 188", model="models/slayn/arkaia/arkaia_lame_a697189071/arkaia_lame_a697189071.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_c630c373cc", name="Lame 189", model="models/slayn/arkaia/arkaia_lame_c630c373cc/arkaia_lame_c630c373cc.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_a05fb954bf", name="Lame 190", model="models/slayn/arkaia/arkaia_lame_a05fb954bf/arkaia_lame_a05fb954bf.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_8fd28be334", name="Lame 191", model="models/slayn/arkaia/arkaia_lame_8fd28be334/arkaia_lame_8fd28be334.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_39af0e2263", name="Lame 192", model="models/slayn/arkaia/arkaia_lame_39af0e2263/arkaia_lame_39af0e2263.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_7df6fc0239", name="Lame 193", model="models/slayn/arkaia/arkaia_lame_7df6fc0239/arkaia_lame_7df6fc0239.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_47138a1c30", name="Lame 194", model="models/slayn/arkaia/arkaia_lame_47138a1c30/arkaia_lame_47138a1c30.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_670b5ff61c", name="Lame 195", model="models/slayn/arkaia/arkaia_lame_670b5ff61c/arkaia_lame_670b5ff61c.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_cb54add61e", name="Lame 196", model="models/slayn/arkaia/arkaia_lame_cb54add61e/arkaia_lame_cb54add61e.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_98348472e9", name="Lame 197", model="models/slayn/arkaia/arkaia_lame_98348472e9/arkaia_lame_98348472e9.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_07d3aaa4d2", name="Lame 198", model="models/slayn/arkaia/arkaia_lame_07d3aaa4d2/arkaia_lame_07d3aaa4d2.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_7d99e2d67b", name="Lame 199", model="models/slayn/arkaia/arkaia_lame_7d99e2d67b/arkaia_lame_7d99e2d67b.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_52919d2820", name="Lame 200", model="models/slayn/arkaia/arkaia_lame_52919d2820/arkaia_lame_52919d2820.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1ce019163b", name="Lame 201", model="models/slayn/arkaia/arkaia_lame_1ce019163b/arkaia_lame_1ce019163b.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_99299f75e5", name="Lame 202", model="models/slayn/arkaia/arkaia_lame_99299f75e5/arkaia_lame_99299f75e5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_679936f461", name="Lame 203", model="models/slayn/arkaia/arkaia_lame_679936f461/arkaia_lame_679936f461.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_8639313ad5", name="Lame 204", model="models/slayn/arkaia/arkaia_lame_8639313ad5/arkaia_lame_8639313ad5.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_0ddfa66d06", name="Lame 205", model="models/slayn/arkaia/arkaia_lame_0ddfa66d06/arkaia_lame_0ddfa66d06.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_ab6adc4603", name="Lame 206", model="models/slayn/arkaia/arkaia_lame_ab6adc4603/arkaia_lame_ab6adc4603.mdl", skin=0 }
ArkKatanaSkins.List[#ArkKatanaSkins.List + 1] = { boutique_id="arkaia_lame_1b6bf60ff6", name="Lame 207", model="models/slayn/arkaia/arkaia_lame_1b6bf60ff6/arkaia_lame_1b6bf60ff6.mdl", skin=0 }
-- END WEB KATANAS
ArkKatanaSkins._byModel = {}
ArkKatanaSkins._byBoutiqueId = {}

for _, v in ipairs(ArkKatanaSkins.List) do
    ArkKatanaSkins._byModel[v.model] = v
    if v.boutique_id then
        ArkKatanaSkins._byBoutiqueId[v.boutique_id] = v
    end
end

-- ────────────────────────────────────────────────────────────────────────────
--  QUELLES LAMES PORTENT CES SKINS
--
--  Les katanas forgés T1 à T4 sont le katana de base avec de meilleures stats :
--  même modèle, même SWEP (`ark_swep_katana`), mêmes animations. Il n'y avait
--  donc aucune raison qu'ils n'acceptent pas les mêmes skins — sauf que le test
--  `itemID == "katana_1"` était écrit EN DUR à huit endroits (les deux
--  inventaires, le modèle porté dans le dos, ses décalages, l'éditeur de
--  position). Un joueur qui montait son katana en T2 perdait son skin.
--
--  La liste vit ICI, et nulle part ailleurs. La prochaine lame de la famille
--  s'ajoute sur une ligne, sans repartir à la chasse aux comparaisons.
-- ────────────────────────────────────────────────────────────────────────────
ArkKatanaSkins.PorteursDeSkins = {
    ["katana_1"]      = true,   -- le katana de base
    ["ark_katana_t1"] = true,
    ["ark_katana_t2"] = true,
    ["ark_katana_t3"] = true,
    ["ark_katana_t4"] = true,
}

--- Cet objet accepte-t-il les skins de katana ?
---
--- APPELE DEPUIS `ark_inventory`, QUI SE CHARGE AVANT `ark_kenjutsu` (ordre
--- alphabétique). Les appels partent tous d'un `Paint` ou d'un clic, donc bien
--- après le chargement — mais chaque site garde quand même son `ArkKatanaSkins
--- and`, pour que l'inventaire s'ouvre même si ce fichier venait à manquer.
function ArkKatanaSkins:PorteDesSkins(itemID)
    return self.PorteursDeSkins[itemID] == true
end

function ArkKatanaSkins:GetByModel(modelStr)
    return self._byModel[modelStr] or self.List[1]
end

function ArkKatanaSkins:GetByBoutiqueId(boutiqueId)
    if not boutiqueId then return nil end
    return self._byBoutiqueId[boutiqueId]
end

ArkKatanaSkins.GlobalOffsets = ArkKatanaSkins.GlobalOffsets or {}

-- ────────────────────────────────────────────────────────────────────────────
--  LE PLACEMENT DE RÉFÉRENCE D'UNE LAME À SKIN
--
--  Chaque skin est un MODÈLE différent, avec sa propre origine : le défaut du
--  katana de base, réglé à l'œil par Slayn pour SON modèle, tombe à côté sur
--  presque toutes les autres lames. Un joueur qui achetait une skin sans la
--  régler lui-même la voyait donc flotter loin de sa main ou de son dos.
--
--  Un joueur sans réglage perso pour la skin qu'il porte prend donc, dans
--  l'ordre :
--    1. la place de RÉFÉRENCE de ce modèle, apprise des joueurs qui l'ont déjà
--       réglée (sv_katana_reference.lua garde, par modèle, les derniers
--       réglages de joueurs différents et retient le plus représentatif — un
--       réglage farfelu isolé ne s'impose pas aux autres). « Lame 021 » et ses
--       variantes de couleur partagent un modèle, donc une place ;
--    2. le calage du STAFF pour cette skin (éditeur global), puis pour une
--       autre variante du même modèle. Il passe APRÈS les joueurs : de juin à
--       octobre le rendu ne le lisait plus, personne ne l'a donc vu en jeu,
--       alors qu'un réglage de joueur a été regardé par celui qui l'a posé.
--       Le staff qui veut imposer le sien vide la référence du modèle
--       (ark_katana_reference_vider) ;
--    3. la place déclarée par la skin, puis le défaut commun.
--
--  Le katana de base (sans boutique_id) garde le défaut réglé par Slayn : la
--  référence ne sert qu'aux skins.
--
--  Le réglage PERSO d'un joueur passe toujours devant tout ça (voir
--  GetEffective*) : on ne fait que choisir un bon point de départ.
-- ────────────────────────────────────────────────────────────────────────────

-- [modele] = { hand = {x,y,z,p,w,r,s}, back = ..., hand2 = ..., back2 = ... }
-- Écrite par le serveur (sv_katana_reference.lua), diffusée aux clients.
ArkKatanaSkins.References = ArkKatanaSkins.References or {}

--- Les boutique_id qui partagent un modèle, pour retrouver le calage staff posé
--- sur une autre variante. Construit à la première demande : les lames web
--- s'ajoutent à la liste plus bas dans ce fichier.
function ArkKatanaSkins:Freres(model)
    local idx = self._freres
    if not idx then
        idx = {}
        for _, s in ipairs(self.List) do
            if s.boutique_id and s.model then
                idx[s.model] = idx[s.model] or {}
                idx[s.model][#idx[s.model] + 1] = s.boutique_id
            end
        end
        self._freres = idx
    end
    return idx[model]
end

--- Ce modèle est-il celui d'une skin (et donc concerné par la référence) ?
function ArkKatanaSkins:EstModeleDeSkin(model)
    return isstring(model) and self:Freres(model) ~= nil
end

--- La place de référence brute de `cle` ("hand", "back", "hand2", "back2")
--- pour cette skin, ou nil. Table à LIRE, jamais à muter.
function ArkKatanaSkins:Reference(skinData, cle)
    local bid = skinData and skinData.boutique_id
    local model = skinData and skinData.model or self.DEFAULT_MODEL
    local defaults = ArkBladeDefaults and ArkBladeDefaults[model]
    if not bid then return defaults and defaults[cle] or nil end

    -- Un calage mesure remplace l'ancienne deduction depuis d'autres joueurs.
    -- Le staff reste prioritaire, y compris entre couleurs d'un meme modele.
    -- Les reglages personnels sont resolus avant cet appel et restent intacts.
    if defaults and defaults[cle] then
        local staff = self.GlobalOffsets[bid]
        if staff and istable(staff[cle]) then return staff[cle] end
        for _, id in ipairs(self:Freres(model) or {}) do
            staff = self.GlobalOffsets[id]
            if staff and istable(staff[cle]) then return staff[cle] end
        end
        return defaults[cle]
    end

    local r = model and self.References[model]
    r = r and r[cle]
    if istable(r) then return r end

    local g = self.GlobalOffsets[bid]
    g = g and g[cle]
    if istable(g) then return g end

    local freres = model and self:Freres(model)
    if freres then
        for i = 1, #freres do
            local f = self.GlobalOffsets[freres[i]]
            f = f and f[cle]
            if istable(f) then return f end
        end
    end
    -- Les calages livres avec le modele ne modifient aucune sauvegarde : ils
    -- ne servent qu'en l'absence de reference et de reglage staff.
    return defaults and defaults[cle] or nil
end

-- Vector/Angle d'une place de référence, mémorisés par IDENTITÉ de la table
-- (une mise à jour remplace toujours la table entière) : appelé par le rendu
-- de chaque porteur à chaque image, il ne doit rien allouer. Valeurs PARTAGÉES.
local CacheRef = setmetatable({}, { __mode = "k" })
local function VecteursDe(t)
    local c = CacheRef[t]
    if not c then
        c = {
            pos   = Vector(tonumber(t.x) or 0, tonumber(t.y) or 0, tonumber(t.z) or 0),
            ang   = Angle(tonumber(t.p) or 0, tonumber(t.w) or 0, tonumber(t.r) or 0),
            scale = tonumber(t.s) or 1,
        }
        CacheRef[t] = c
    end
    return c
end

--- La taille de référence de `cle` pour cette skin (1 sans référence).
function ArkKatanaSkins:GetReferenceScale(skinData, cle)
    local ref = self:Reference(skinData, cle)
    return ref and VecteursDe(ref).scale or 1
end

local function Place(self, skinData, cle, champPos, champAng, defPos, defAng)
    local ref = self:Reference(skinData, cle)
    if ref then
        local c = VecteursDe(ref)
        return c.pos, c.ang
    end
    local pos = (skinData and skinData[champPos]) or defPos
    local ang = (skinData and skinData[champAng]) or defAng
    return pos, ang
end

function ArkKatanaSkins:GetHandOffsets(skinData)
    return Place(self, skinData, "hand", "handPos", "handAng",
        self.DefaultHandPos, self.DefaultHandAng)
end

function ArkKatanaSkins:GetBackOffsets(skinData)
    return Place(self, skinData, "back", "backPos", "backAng",
        self.DefaultBackPos, self.DefaultBackAng)
end

--- Les deux places de la SECONDE lame (Kenjutsu Expert). Une skin peut les
--- declarer comme les deux premieres ; sinon c'est le defaut commun.
function ArkKatanaSkins:GetHand2Offsets(skinData)
    return Place(self, skinData, "hand2", "hand2Pos", "hand2Ang",
        self.DefaultHand2Pos, self.DefaultHand2Ang)
end

function ArkKatanaSkins:GetBack2Offsets(skinData)
    return Place(self, skinData, "back2", "back2Pos", "back2Ang",
        self.DefaultBack2Pos, self.DefaultBack2Ang)
end

if CLIENT then
    -- La table complète à la connexion (gros envoi, découpé), puis une entrée
    -- par modèle à chaque réglage d'un joueur.
    ARK_BIGNET.Receive("ARK_KatanaRef_Sync", function(tbl)
        if not istable(tbl) then return end
        -- une photo vide ne remplace pas un état déjà rempli
        if next(tbl) == nil and next(ArkKatanaSkins.References) ~= nil then return end
        ArkKatanaSkins.References = tbl
    end)

    net.Receive("ARK_KatanaRef_Update", function()
        local model = net.ReadString()
        local data = util.JSONToTable(net.ReadString() or "")
        -- « * » : le staff a tout oublié (ark_katana_reference_vider tout)
        if model == "*" then
            ArkKatanaSkins.References = {}
        elseif model ~= "" and istable(data) then
            ArkKatanaSkins.References[model] = data
        end
    end)
end

-- LES LAMES IMPOSEES A CHAQUE JOUEUR QUI ENTRE (16/12/2026, duree du chargement).
--
-- Un modele precache par le serveur est charge en entier, textures comprises, par chaque joueur pendant l'ecran de
-- chargement. Toutes les apparences de la boutique l'etaient (244 lames, 1 272 fichiers, 330 Mo) alors que 57 sont
-- portees par un personnage joue ce mois-ci. On n'impose plus que :
--   * la lame par defaut, ici ;
--   * celles des personnages recents, des que la base repond (sv_katana_skin.lua, avant les premiers joueurs) ;
--   * celle qu'un joueur equipe, au moment ou il l'equipe (ARK_Katana_ApplySkin).
-- Une lame portee reste donc connue du serveur, comme avant ; les autres (inventaire, boutique) se chargent a
-- l'affichage, comme les accessoires.
-- Retour en arriere : console serveur `ark_katana_precache_tout 1`, puis redemarrage.
if SERVER then
    local imposees, demarre = {}, false
    function ArkKatanaSkins:Imposer(modele)
        if not isstring(modele) or modele == "" or imposees[modele] then return end
        imposees[modele] = true
        util.PrecacheModel(modele)
        -- Huit lames sont dessinees avec la geometrie d'une autre (DessinerPlace) : elle doit etre connue aussi.
        local geometrie = ArkBladeUnitGeometry and ArkBladeUnitGeometry[modele]
        if geometrie and geometrie.model then self:Imposer(geometrie.model) end
        -- Chaque ligne = un chargement d'une vingtaine de ms chez tous les connectes. Nombreuses en soiree : elargir la
        -- liste du demarrage (sv_katana_skin.lua).
        if demarre then print("[ARK Katana] lame chargee en cours de partie : " .. modele) end
    end
    function ArkKatanaSkins:FinDuDemarrage() demarre = true end

    local tout = CreateConVar("ark_katana_precache_tout", "0", FCVAR_ARCHIVE,
        "1 = toutes les lames de la boutique sont chargees par chaque joueur a la connexion (ancien comportement ; au demarrage)", 0, 1)
    tout = tout ~= nil and tout:GetBool()
    ArkKatanaSkins.ToutImposer = tout
    for _, v in ipairs(ArkKatanaSkins.List) do
        if tout or not v.boutique_id then ArkKatanaSkins:Imposer(v.model) end
    end
end

-- Le marqueur appartient au placement, comme son echelle. Une ancienne
-- sauvegarde (meme globale) garde donc exactement son modele et son repere.
function ArkKatanaSkins:GeometrieDePlace(skin, mode, ply, place)
    local profil = skin and ArkBladeUnitGeometry and ArkBladeUnitGeometry[skin.model]
    if not profil then return nil end
    if not place and IsValid(ply) then
        if CLIENT and ply == LocalPlayer() and ArkKatanaEditing then
            place = ArkKatanaEditing[mode]
        else
            local perso = self.PlayerOffsets[ply.ArkSID64 or ply:SteamID64()]
            local choix = perso and (perso[skin.model] or perso._legacy)
            place = choix and choix[mode]
        end
    end
    place = place or self:Reference(skin, mode)
    return place and place.unitaire == true and profil or nil
end

if CLIENT then
    local cacheMaillages = {}
    local transformation
    local echelle = Vector()
    local function MaillageDuKatana(modele, profil)
        if cacheMaillages[modele] ~= nil then return cacheMaillages[modele] end
        local parties = util.GetModelMeshes(modele, 0, 0)
        local partie = parties and parties[profil.meshIndex]
        if not partie or partie.material ~= profil.material then
            cacheMaillages[modele] = false
            return false
        end
        local rendu = {materiau = Material(partie.material), morceaux = {}}
        -- Une IMesh est limitee en nombre de sommets. Garder des triangles
        -- entiers et ne construire les buffers qu'une fois pour tous les porteurs.
        for debut = 1, #partie.triangles, 30000 do
            local triangles = {}
            for i = debut, math.min(debut + 29999, #partie.triangles) do
                triangles[#triangles + 1] = partie.triangles[i]
            end
            local morceau = Mesh(rendu.materiau)
            morceau:BuildFromTriangles(triangles)
            rendu.morceaux[#rendu.morceaux + 1] = morceau
        end
        cacheMaillages[modele] = rendu
        return rendu
    end

    function ArkKatanaSkins:DessinerPlace(ent, skin, mode, ply, place)
        if not skin or not ArkBladeUnitGeometry or not ArkBladeUnitGeometry[skin.model] then
            ent:DrawModel()
            return
        end
        local profil = self:GeometrieDePlace(skin, mode, ply, place)
        local modele = profil and profil.model or skin.model
        if ent:GetModel() ~= modele then
            local taille, couleur = ent:GetModelScale(), ent:GetSkin()
            ent:SetModel(modele)
            ent:SetModelScale(taille, 0)
            ent:SetSkin(couleur)
            ent:SetupBones()
        end
        local rendu = profil and profil.meshIndex and MaillageDuKatana(modele, profil)
        if not rendu then ent:DrawModel() return end
        local taille = ent:GetModelScale()
        echelle:SetUnpacked(taille, taille, taille)
        transformation = transformation or Matrix()
        transformation:Identity()
        transformation:SetTranslation(ent:GetPos())
        transformation:SetAngles(ent:GetAngles())
        transformation:SetScale(echelle)
        render.SetMaterial(rendu.materiau)
        cam.PushModelMatrix(transformation)
        for _, morceau in ipairs(rendu.morceaux) do morceau:Draw() end
        cam.PopModelMatrix()
    end
end

function ArkKatanaSkins:IsUnlocked(ply, skinData)
    if not skinData or not skinData.boutique_id then return true end
    if CLIENT then
        return ArkBoutique and ArkBoutique.Unlocks and ArkBoutique.Unlocks[skinData.boutique_id]
    end
    if SERVER then
        return ArkBoutique and ArkBoutique.HasUnlock and ArkBoutique.HasUnlock(ply, skinData.boutique_id)
    end
    return false
end

ArkKatanaSkins.PlayerOffsets = ArkKatanaSkins.PlayerOffsets or {}

-- Modèle du katana de base (sans skin). Clé de stockage perso dédiée.
ArkKatanaSkins.DEFAULT_MODEL = "models/slayn/arkaia/arkaia_c_katana/arkaia_c_katana.mdl"

-- PlayerOffsets[sid] = { [modelPath] = { hand={x,y,z,p,w,r}, back={...} }, _legacy = {...} }
-- Chaque joueur a une position PAR MODÈLE (katana de base + chaque skin séparément)
-- pour ne pas qu'un réglage du katana de base décale les skins, et inversement.
-- _legacy = ancien format plat (un seul jeu) : fallback universel pour les
-- joueurs migrés tant qu'ils n'ont pas re-réglé par modèle.

function ArkKatanaSkins:GetModelKey(skinData)
    return (skinData and skinData.model) or self.DEFAULT_MODEL
end

function ArkKatanaSkins:GetEffectiveHandOffsets(ply, skinData)
    local sid = IsValid(ply) and ply:SteamID64()
    local po  = sid and self.PlayerOffsets[sid]
    if po then
        local entry = po[self:GetModelKey(skinData)] or po._legacy
        if entry and entry.hand then
            return Vector(entry.hand.x or 0, entry.hand.y or 0, entry.hand.z or 0),
                   Angle(entry.hand.p or 0, entry.hand.w or 0, entry.hand.r or 0)
        end
    end
    return self:GetHandOffsets(skinData)
end

function ArkKatanaSkins:GetEffectiveBackOffsets(ply, skinData)
    local sid = IsValid(ply) and ply:SteamID64()
    local po  = sid and self.PlayerOffsets[sid]
    if po then
        local entry = po[self:GetModelKey(skinData)] or po._legacy
        if entry and entry.back then
            return Vector(entry.back.x or 0, entry.back.y or 0, entry.back.z or 0),
                   Angle(entry.back.p or 0, entry.back.w or 0, entry.back.r or 0)
        end
    end
    return self:GetBackOffsets(skinData)
end

-- Échelle visuelle du modèle (clé "s" des offsets, 1 = taille normale), même
-- résolution par modèle que les positions. Les offsets enregistrés avant
-- l'ajout de la taille n'ont pas la clé : ils valent donc 1, taille d'origine.
function ArkKatanaSkins:GetEffectiveHandScale(ply, skinData)
    local sid = IsValid(ply) and ply:SteamID64()
    local po  = sid and self.PlayerOffsets[sid]
    if po then
        local entry = po[self:GetModelKey(skinData)] or po._legacy
        if entry and entry.hand then
            return tonumber(entry.hand.s) or 1
        end
    end
    return self:GetReferenceScale(skinData, "hand")
end

function ArkKatanaSkins:GetEffectiveBackScale(ply, skinData)
    local sid = IsValid(ply) and ply:SteamID64()
    local po  = sid and self.PlayerOffsets[sid]
    if po then
        local entry = po[self:GetModelKey(skinData)] or po._legacy
        if entry and entry.back then
            return tonumber(entry.back.s) or 1
        end
    end
    return self:GetReferenceScale(skinData, "back")
end

-- Position, angle ET taille du dos en UN appel, pour le rendu par frame.
--
-- GetEffectiveBackOffsets + GetEffectiveBackScale font chacun leur SteamID64()
-- et le premier reconstruit un Vector et un Angle a chaque appel, pour des
-- valeurs qui ne bougent qu'a la sauvegarde. Le SteamID64 est memorise sur
-- l'entite (convention ArkSID64, OPTIMISATION §2 : il ne change jamais pour une
-- entite donnee) et la conversion est memorisee par IDENTITE de la table
-- `back` : chaque sync reseau ou merge remplace la table entiere
-- (SetPlayerOffsets, SetPlayerModelOffset, MigrateOffsets), jamais un champ en
-- place, donc une nouvelle table = une nouvelle entree et l'ancienne part avec
-- le ramasse-miettes (cles faibles). Aucune invalidation a maintenir.
--
-- Le Vector et l'Angle rendus sont PARTAGES (comme DefaultBackPos/Ang deja
-- rendus par GetBackOffsets) : les lire, jamais les muter.
local CacheBack = setmetatable({}, { __mode = "k" })

function ArkKatanaSkins:GetEffectiveBack(ply, skinData)
    if IsValid(ply) then
        local sid = ply.ArkSID64
        if not sid then
            sid = ply:SteamID64()
            if sid and sid ~= "0" then ply.ArkSID64 = sid end   -- un "0" (joueur pas encore authentifie) n'est pas garde : on relit au prochain appel
        end
        local po = sid and self.PlayerOffsets[sid]
        if po then
            local entry = po[self:GetModelKey(skinData)] or po._legacy
            local back = entry and entry.back
            if back then
                local c = CacheBack[back]
                if not c then
                    c = {
                        pos   = Vector(back.x or 0, back.y or 0, back.z or 0),
                        ang   = Angle(back.p or 0, back.w or 0, back.r or 0),
                        scale = tonumber(back.s) or 1,
                    }
                    CacheBack[back] = c
                end
                return c.pos, c.ang, c.scale
            end
        end
    end
    local pos, ang = self:GetBackOffsets(skinData)
    return pos, ang, self:GetReferenceScale(skinData, "back")
end

-- Remplace la table complète (sync réseau)
function ArkKatanaSkins:SetPlayerOffsets(sid, data)
    self.PlayerOffsets[sid] = data
end

-- Set l'offset d'UN modèle pour un joueur (merge)
function ArkKatanaSkins:SetPlayerModelOffset(sid, modelKey, data)
    self.PlayerOffsets[sid] = self.PlayerOffsets[sid] or {}
    self.PlayerOffsets[sid][modelKey] = data
end

-- Migration : ancien format plat { hand, back } -> { _legacy = {hand,back} }
function ArkKatanaSkins:MigrateOffsets(data)
    if type(data) ~= "table" then return nil end
    if data.hand or data.back then
        return { _legacy = { hand = data.hand, back = data.back } }
    end
    return data
end

if SERVER then
    hook.Add("PlayerDisconnected", "ArkKatanaSkins_CleanupOffsets", function(ply)
        local sid = ply:SteamID64()
        if sid then
            ArkKatanaSkins.PlayerOffsets[sid] = nil
        end
    end)

    -- (Retire) `ark_katana_migrate_inmem` : migration en memoire de l'ancien format
    -- plat, utile au seul deploiement du format par modele. Tout chargement passe
    -- aujourd'hui par MigrateOffsets.
end

