-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/kenjutsu/miroir/sh_miroir.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- LE MIROIR DU SOUVERAIN (artefact d'Uma Sabaku), PARTAGE. Un ARTEFACT qu'on equipe comme un katana (case de l'arme),
-- pas une technique. Version finale (v4, 25/11/2026), tiree des retours de sa porteuse : « une technique basee sur la
-- RESISTANCE ».
--   au repos          porte a sa place (ceinture par defaut, tout petit ; dos, reins, hanche droite), place et taille
--                     reglables au gizmo de l'inventaire (« Modifier la position », cl_miroir.lua MI.Editeur)
--   degainer          il disparait de sa place dans le sable et se forme au bras gauche, de bas en haut ; ranger : le
--                     chemin inverse. Pendant une course de chakra, il retourne a sa place (les bras partent en arriere).
--   en main           RESISTANCE : tant qu'il est sorti, le porteur encaisse moins (resistance_main, au panel)
--   clic droit tenu   la garde : arrete coups ET techniques sur un large front, et le sable de la garde suit
--                     l'adversaire le plus proche (on ne la contourne pas en tournant autour) ; chaque coup pare vide
--                     la jauge ; jauge vide = garde brisee (etourdi) et le reste du coup passe. On avance ralenti.
--                     Lever juste avant l'impact = parade parfaite (rien de perdu, l'attaquant repousse et etourdi).
--   clic gauche       coups de bouclier ; pendant la garde, poussee du bouclier (repousse au contact, coute de la jauge)
--   les pierres       chaque coup pare et chaque technique lancee chargent les quatre grandes pierres
--   E (coup special)  pendant la garde : Couronne Imperiale, un dome de sable qui ENCAISSE une vraie reserve de degats
--                     (fixe + part des PV max) et tient longtemps : c'est sa reserve qui le limite ; hors garde, pierres
--                     pleines : Sable Reflechi, la vague qui chasse loin tout ce qui est devant (peu de degats)
-- Tous les nombres sont dans l'entree ark_swep_miroir d'ARK_SWORD_CONFIG (panel : onglet sword_ark_swep_miroir).
-- Modele : construit pour Arkaia (Labo_GMod/miroir_lab), planche de Slayn.
ARK_MIROIR = ARK_MIROIR or {}
local MI = ARK_MIROIR

MI.CLASSE = "ark_swep_miroir"
MI.OBJET = "miroir_souverain"
MI.MODELE = "models/slayn/arkaia/arkaia_miroir_souverain/arkaia_miroir_souverain.mdl"
MI.SON = "slayn/arkaia/arkaia_miroir_souverain/"

function MI.Num(t, k, d) return tonumber(t and t[k]) or d end
function MI.Cfg() return ARK_SWORD_CONFIG and ARK_SWORD_CONFIG.GetConfig and ARK_SWORD_CONFIG:GetConfig(MI.CLASSE) end
-- un nombre de l'entree (N) ou de son coup special (A), valeur du panel si elle existe
function MI.N(k, d) return MI.Num(MI.Cfg(), k, d) end
function MI.A(k, d)
    local c = MI.Cfg()
    return MI.Num(c and c.ability, k, d)
end

-- l'objet est-il equipe (case de l'arme) ? C'est lui qui dessine le bouclier a sa place de repos.
function MI.Equipe(ply)
    if not IsValid(ply) then return false end
    if ply:GetNWString("ArkMainItem", "") == MI.OBJET then return true end
    if SERVER then
        local inv = ply.ark_char_id and ArkInventory and ArkInventory.Get and ArkInventory.Get(ply.ark_char_id)
        if inv and inv.main == MI.OBJET then return true end
        local kit = ply.ArkEq_Kit
        if kit and kit.arme == MI.OBJET then return true end
    end
    return false
end
MI.Possede = MI.Equipe

-- le bouclier est-il en main (arme active) ?
function MI.EnMain(ply)
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and w:GetClass() == MI.CLASSE
end

-- degainer : il se forme dans la main (sable qui converge, de bas en haut) ; pret (garde, coups) une fois forme
function MI.DureeDegainer() return MI.N("degainer_duree", 0.75) end
function MI.Pret(ply)
    return CurTime() - ply:GetNWFloat("ArkMiroir_Sortie", 0) >= MI.DureeDegainer()
end

-- course de chakra : les bras partent en arriere, le bouclier retourne a sa place de repos (cl_miroir.lua), on ne
-- garde pas et il ne protege pas
function MI.CourseChakra(ply) return ply:GetNWBool("IsNarutoRunning", false) end

-- le bouclier est-il SORTI (en main, forme, pas rendu a sa place par une course) ?
function MI.Sorti(ply)
    return MI.EnMain(ply) and MI.Pret(ply) and not MI.CourseChakra(ply)
end

-- RESISTANCE du bouclier en main : part des degats retiree tant qu'il est sorti (sv_damage.lua, CombatDamage:Apply,
-- avec les autres reductions). Bornee a 90 %.
function MI.ResistanceMain(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not MI.Sorti(ply) then return 0 end
    return math.Clamp(MI.N("resistance_main", 0.15), 0, 0.9)
end

-- la charge des pierres : 0 .. pierres_charge
function MI.Charge(ply) return IsValid(ply) and ply:GetNWInt("ArkMiroir_Charge", 0) or 0 end
function MI.ChargeMax() return math.max(1, math.floor(MI.N("pierres_charge", 5))) end

-- ── tenue a la main gauche (sangle sur l'avant-bras) : cl_miroir.lua, MI.PoseBras (le gizmo y ajoute un decalage et
-- une taille, poignee « En main »). Reglage au banc. ─────────────────────────────────────────────────────────────
MI.TENUE = {
    os = "ValveBiped.Bip01_L_Hand",
    os_bras = "ValveBiped.Bip01_L_Forearm",
    avant = 6.2,          -- du poing au centre du bouclier, le long de sa face (la poignee est 4,75 u derriere)
    gauche = 1.0,         -- vers la gauche du porteur
    haut = 0,
    yaw_repos = 40,       -- face voulue : tant de degres vers la gauche du porteur, au repos
    yaw_garde = 0,        -- en garde : devant
    tangage = 0,
}

-- ── LES PLACES DE REPOS (cl_miroir.lua, MI.PoseRepos ; choix et reglage au gizmo, MI.Editeur) ───────────────────
-- Chaque place a son repere : l'os `os` (position), le haut de `os` vers `os_haut` (il suit le corps quand on se
-- penche), l'avant = le regard du porteur a plat. Dans ce repere, la pose par defaut (x en avant, y a droite, z en
-- haut ; w lacet, p tangage, r roulis, meme composition "fru" que cl_ark_gizmo3d.lua) et la taille `s` (1 = la taille
-- tenue en main). Face du modele = son +x (les pierres), haut = son +z. Reglage au banc (25/11/2026).
-- Par defaut : a la ceinture, tout petit (demande de sa porteuse).
MI.LIEUX = {
    { nom = "Ceinture (hanche gauche)", os = "ValveBiped.Bip01_Pelvis", os_haut = "ValveBiped.Bip01_Spine1",
        x = 0.5, y = -9.5, z = -1.5, p = 0, w = 90, r = 0, s = 0.35 },
    { nom = "Dos", os = "ValveBiped.Bip01_Spine2", os_haut = "ValveBiped.Bip01_Spine4",
        x = -12, y = 0, z = 2, p = 0, w = 180, r = 0, s = 1 },
    { nom = "Reins", os = "ValveBiped.Bip01_Pelvis", os_haut = "ValveBiped.Bip01_Spine1",
        x = -8, y = 0, z = 3, p = 0, w = 180, r = 0, s = 0.45 },
    { nom = "Hanche droite", os = "ValveBiped.Bip01_Pelvis", os_haut = "ValveBiped.Bip01_Spine1",
        x = 0.5, y = 9.5, z = -1.5, p = 0, w = -90, r = 0, s = 0.35 },
}
MI.LIEU_DEFAUT = 1
function MI.Lieu(i)
    i = math.floor(tonumber(i) or MI.LIEU_DEFAUT)
    return MI.LIEUX[i] and i or MI.LIEU_DEFAUT
end

-- ── gestes (montages ARK_COMBO, couche du corps). Seules des sequences existantes (jamais d'anim maison). ──────
-- Plus de geste pour degainer ou ranger : il se forme et se defait dans le sable (cl_miroir.lua).
--   bloque   : le recul du bouclier a chaque coup pare ; vague : fente en avant, bouclier projete devant.
-- Instants en fraction de la duree du geste.
MI.GESTES = {
    bloque = { seq = "tcook_frank_rpg_warrior_block", dur = 0.43, c0 = 0.0, c1 = 1.0 },
    couronne = { seq = "arkaia_m_ni_def_ninjutsu_sandshield", dur = 1.1, c0 = 0.0, c1 = 0.8 },
    vague = { seq = "tcook_frank_rpg_warrior_shieldskill02", dur = 0.95, c0 = 0.05, c1 = 0.55 },
}
function MI.Geste(k) return "arkaia_miroir_" .. k end
ARK_COMBOS = ARK_COMBOS or {}
for k, g in pairs(MI.GESTES) do
    ARK_COMBOS[MI.Geste(k)] = { duration = g.dur, events = {},
        clips = { { seq = g.seq, layer = 1, start = 0, dur = g.dur, cycleIn = g.c0, cycleOut = g.c1, blendIn = 0.08, cancelAt = 1 } } }
end

-- postures, bouclier en main : au repos, l'avant-bras gauche le tient pret au cote ; en garde, leve devant tout le
-- corps ; en marchant en garde, il reste leve (la marche du jeu guerrier, pas celle de l'arme)
MI.POSTURE_REPOS = "tcook_frank_rpg_warrior_equip_idle"
MI.POSTURE_GARDE = "tcook_frank_rpg_warrior_guard"
MI.POSTURE_GARDE_MARCHE = "tcook_frank_rpg_warrior_4way_guard_walk_f"

-- ── garde levee : on avance ralenti (predit des deux cotes : NWBool) ────────────────────────────────────────────
hook.Add("SetupMove", "ArkMiroir_GardeRalentie", function(ply, mv)
    if not ply:GetNWBool("ArkMiroirGarde", false) then return end
    local k = MI.N("garde_ralenti", 0.55)
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * k)
    mv:SetMaxSpeed(mv:GetMaxSpeed() * k)
end)

