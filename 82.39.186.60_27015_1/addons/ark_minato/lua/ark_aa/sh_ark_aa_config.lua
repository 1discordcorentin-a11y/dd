-- oink.industries
-- lua source: addons/ark_minato/lua/ark_aa/sh_ark_aa_config.lua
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

ARK_AA = ARK_AA or {}
local C = ARK_AA.Config or {}
ARK_AA.Config = C

C.ECHELLE = 0.453

C.FENETRE_COMBO = 1.5
C.DELAI_MIN = 0.32

C.ENDURANCE = {max = 140, cout = 8, delai = 3, regen = 40, pas = 0.75}
C.AMORTI_ELAN = 0.5

C.FREIN_FIN_ELAN = 0.55

C.RECUL_COMBO = 0.65
C.ASSISTANCE = {
    portee = 170,
    angle = 55,
    ecart = 40,
    bonus = 70,
}
C.DERNIERE_CIBLE = 2.5

C.DEGATS = 1.0

C.STYLE_DEFAUT, C.STADE_DEFAUT = "Academic", 1

C.RECHARGE_MULTI = 0.12

C.MODELE_LAME = "models/slayn/arkaia/arkaia_swordprop_katana/arkaia_swordprop_katana.mdl"
C.ARMES = {
    Katana = {prise = "melee2", {main = "R", echelle = 0.85}},
    Sword = {prise = "melee", {main = "R", echelle = 0.8}},
    BigSword = {prise = "melee2", {main = "R", echelle = 1.2}},
    DoubleSword = {prise = "melee", {main = "R", echelle = 0.75}, {main = "L", echelle = 0.75}},
}

C.FONDU_ENTREE = 0.2
C.FONDU_SORTIE = 0.2

C.FONDU_NATIF = 0.2

C.MODELES_ANIM = {
    "models/ark_aa/ark_aa_combos.mdl",
    "models/player/wiltos/anim_extension_cancer.mdl",
}

C.EFFETS = {
    ARK_ImpactHit_V2 = {effet = "ark_impact_coup", echelle = 1.2},
    ARK_GroundImpact = {effet = "ark_impact_sol", echelle = 1},
    ARK_Landing_Smoke_higher_OP = {effet = "ark_impact_sol", echelle = 0.6},
    ARK_Disparition_Final = {effet = "ark_disparition", echelle = 1},
}

C.EFFET_SLASH = "ark_slash_kenjutsu"

local AB, TAI, KEN = "slayn/arkaia/arkaia_ab_battle/", "slayn/arkaia/arkaia_taijutsu/", "slayn/arkaia/arkaia_kenjutsu_autoattacks/"
C.SONS_EXACTS = {
    Dans_le_vent_1 = TAI .. "swing1.wav", Dans_le_vent_2 = TAI .. "swing2.wav",
    Dans_le_vent_3 = TAI .. "swing3.wav", Dans_le_vent_4 = TAI .. "swing4.wav",
    Touche_1 = AB .. "hitse_blow_1.wav", Touche_2 = AB .. "hitse_blow_2.wav", Touche_3 = AB .. "hitse_blow_3.wav",
    Touche_4 = AB .. "hitse_impact_a.wav", Touche_5 = AB .. "hitse_impact_b.wav", Touche_6 = AB .. "hitse_blow_finish.wav",
    taijutsu_impact_7 = AB .. "hitse_impact_c.wav", taijutsu_impact_9 = AB .. "landingse_heavy.wav",
    taijutsu_4 = AB .. "attackse_martial_1.wav", taijutsu_6 = AB .. "attackse_martial_2.wav", taijutsu_8 = AB .. "attackse_martial_3.wav",
    ArkaiaCore__ArkaiaAssets__SFX__Dash__Dash_2 = AB .. "dashse_air.wav",
}
C.SONS = {
    Dans_le_vent = {TAI .. "swing1.wav", TAI .. "swing2.wav", TAI .. "swing3.wav", TAI .. "swing4.wav"},
    Touche = {AB .. "hitse_blow_1.wav", AB .. "hitse_blow_2.wav", AB .. "hitse_blow_3.wav"},
    taijutsu_impact = {AB .. "hitse_impact_c.wav", AB .. "downse_blow.wav"},
    taijutsu = {AB .. "attackse_martial_1.wav", AB .. "attackse_martial_2.wav", AB .. "attackse_martial_3.wav"},

    _defaut_lame = {KEN .. "sword_autoattack_01.wav", KEN .. "sword_autoattack_02.wav", KEN .. "sword_autoattack_03.wav", KEN .. "sword_autoattack_04.wav"},
    _touche_lame = {KEN .. "sword_autoattack_01_hit.wav", KEN .. "sword_autoattack_02_hit.wav", KEN .. "sword_autoattack_03_hit.wav", KEN .. "sword_autoattack_04_hit.wav"},
}

C.PITCH_REMPLACEMENT = {90, 112}

C.GAIN_SONS = {["slayn/arkaia/arkaia_kenjutsu_autoattacks"] = 0.45}

C.PCF = {"particles/arkaia_hitpack_4.pcf", "particles/arkaia_hit_ken.pcf", "particles/arkaia_hit_ken_2.pcf", "particles/arkaia_impact_fxx.pcf"}
C.PARTICULES = {
    coup = {choix = {{"arkaia_16_hitpack_4", 0.65}, {"arkaia_15_hitpack_4", 0.65}}},
    lourd = {tous = {{"arkaia_17_hitpack_4", 0.65}}},
    coup_lame = {choix = {{"arkaia_hit_01", 0.4}, {"arkaia_hit_01_v2", 0.4}}},
    lourd_lame = {tous = {{"arkaia_hit_01_v3_2", 0.65}, {"arkaia_hit_blood_add_new", 1.3}}},
    sol = {sol = true, tous = {{"arkaia_impact_sol", 1.2}}},
}
for _, f in ipairs(C.PCF) do if file.Exists(f, "GAME") then game.AddParticles(f) end end
for _, g in pairs(C.PARTICULES) do
    for _, p in ipairs(g.choix or g.tous) do ARK_AA.PrecacheSysteme(p[1]) end
end

C.VFX_PCF = true

local IMP = "particles/arkaia_aavfx_impact.pcf"
local KD, KL = "particles/arkaia_aavfx_kenjutsu_doubles.pcf", "particles/arkaia_aavfx_kenjutsu_lourde.pcf"
local SLASHS = "particles/arkaia_aavfx_sword_slashes.pcf"
C.FX_PCF = {
    ARK_Hit = {pcf = "particles/arkaia_aavfx_hit.pcf", systeme = "arkaia_aavfx_hit", repli = "coup"},
    ARK_ImpactHit_V2 = {pcf = IMP, systeme = "arkaia_aavfx_impacthit_v2", repli = "lourd"},
    ARK_GroundImpact = {pcf = "particles/arkaia_aavfx_groundimpact.pcf", systeme = "arkaia_aavfx_groundimpact", repli = "sol"},
    ARK_Disparition_Final = {pcf = "particles/arkaia_aavfx_disparition.pcf", systeme = "arkaia_aavfx_disparition_final"},
    ARK_Landing_Smoke_higher_OP = {pcf = "particles/arkaia_aavfx_landing.pcf", systeme = "arkaia_aavfx_landing_smoke_higher_op"},
    ARK_Kenjutsu_slash_right = {pcf = KD, systeme = "arkaia_aavfx_kenjutsu_slash_right"},
    ARK_Kenjutsu_slash_Left = {pcf = KD, systeme = "arkaia_aavfx_kenjutsu_slash_left"},
    ARK_Kenjutsu_slash_Doublelame_left = {pcf = KD, systeme = "arkaia_aavfx_kenjutsu_slash_doublelame_left"},
    ARK_Kenjutsu_slash_Doublelame_Right = {pcf = KD, systeme = "arkaia_aavfx_kenjutsu_slash_doublelame_right"},
    ARK_Kenjutsu_Double_Slash = {pcf = KD, systeme = "arkaia_aavfx_kenjutsu_double_slash"},
    ARK_Kenjutsu_slash_EpeeLourde_Right_speed = {pcf = KL, systeme = "arkaia_aavfx_kenjutsu_slash_epeelourde_right_speed"},
    ARK_Kenjutsu_slash_EpeeLourde_Left = {pcf = KL, systeme = "arkaia_aavfx_kenjutsu_slash_epeelourde_left"},
    ARK_Kenjutsu_slash_EpeeLourde_Rang_D_Spin = {pcf = KL, systeme = "arkaia_aavfx_kenjutsu_slash_epeelourde_rang_d_spin"},
    ARK_Kenjutsu_EpeeLourde_End = {pcf = KL, systeme = "arkaia_aavfx_kenjutsu_epeelourde_end"},
    ARK_Kenjutsu_slash_EpeeLourde_End = {pcf = KL, systeme = "arkaia_aavfx_kenjutsu_slash_epeelourde_end"},
    ARK_Kenjutsu_Epee1main_slash_spin = {pcf = "particles/arkaia_aavfx_kenjutsu_epee1main.pcf", systeme = "arkaia_aavfx_kenjutsu_epee1main_slash_spin"},

    ARK_Sword_Slash_04_03 = {pcf = SLASHS, systeme = "arkaia_aavfx_sword_slash_04_03", variantes = {"pm30_r180", "p30_r180", "p0_r180"}},
    ARK_Sword_Slash_17_03 = {pcf = SLASHS, systeme = "arkaia_aavfx_sword_slash_17_03", variantes = {"p0_r180"}},
}

C.FX_PCF_FINAL = {pcf = IMP, systeme = "arkaia_aavfx_impacthit_v2_lourd", repli = "lourd", duree = 3}

C.FX_PCF_DEFAUT = "ARK_Hit"
C.FX_PCF_DUREE = 2
C.FX_PCF_DUREE_IMPACT = 3

C.FX_PCF_AVANCE_IMPACT = 0
C.FX_PCF_MAX = 24

C.FX_PCF_DISPO = {}
if C.VFX_PCF then
    local tous = {C.FX_PCF_FINAL}
    for _, fx in pairs(C.FX_PCF) do
        tous[#tous + 1] = fx
        for _, v in ipairs(fx.variantes or {}) do tous[#tous + 1] = {pcf = fx.pcf, systeme = fx.systeme .. "_" .. v} end
    end
    table.sort(tous, function(a, b) return a.systeme < b.systeme end)
    local contenus, fichiersAbsents, systemesAbsents = {}, {}, {}
    for _, fx in ipairs(tous) do
        local f = fx.pcf
        if contenus[f] == nil then
            contenus[f] = file.Exists(f, "GAME") and (file.Read(f, "GAME") or true) or false
            if contenus[f] then game.AddParticles(f) else fichiersAbsents[#fichiersAbsents + 1] = f end
        end
        local c = contenus[f]

        if c == true or (c and (c:find(fx.systeme .. "\0", 1, true) or c:find('"' .. fx.systeme .. '"', 1, true))) then
            if not C.FX_PCF_DISPO[fx.systeme] then
                ARK_AA.PrecacheSysteme(fx.systeme)
                C.FX_PCF_DISPO[fx.systeme] = true
            end
        elseif c then
            systemesAbsents[#systemesAbsents + 1] = fx.systeme
        end
    end
    if (#fichiersAbsents > 0 or #systemesAbsents > 0) and not ARK_AA.PCFPcfSignales and GetConVar("developer"):GetInt() > 0 then
        ARK_AA.PCFPcfSignales = true
        local l = {}
        if #fichiersAbsents > 0 then l[#l + 1] = "PCF " .. table.concat(fichiersAbsents, ", ") end
        if #systemesAbsents > 0 then l[#l + 1] = "systèmes " .. table.concat(systemesAbsents, ", ") end
        MsgN("[ark_aa] VFX pcf absents (repli sur les particules Expert) : " .. table.concat(l, " ; "))
    end
end

C.FINAL = {
    son = AB .. "hitse_itigeki_finish.wav",
    secousse = 14,
    arret = 0.09,
    recup = 0.35,
}

C.GARDES = {
    _defaut = {"arkaia_m_hand_idle_loop", "arkaia_m_idle_loop"},
    Katana = {"arkaia_m_idle_loop"},
    Sword = {"arkaia_m_idle_loop"},
    DoubleSword = {"arkaia_m_hand_idle_loop", "arkaia_m_idle_loop"},
    BigSword = {"arkaia_m_bigsword_idle_loop", "arkaia_m_idle_loop"},
}

function ARK_AA.Endurance(ply, t)
    local E = C.ENDURANCE
    local e = ply:GetNW2Float("ArkAA_Endu", E.max)
    local attente = (t or CurTime()) - ply:GetNW2Float("ArkAA_EnduT", -1000) - E.delai
    if attente >= E.pas then e = e + E.regen * math.floor(attente / E.pas) end
    return math.min(E.max, e)
end

