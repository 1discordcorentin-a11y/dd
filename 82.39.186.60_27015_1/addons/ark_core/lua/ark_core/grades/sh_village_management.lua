-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/grades/sh_village_management.lua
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

ARK_VILLAGE_CONFIG = ARK_VILLAGE_CONFIG or {}

ARK_VILLAGE_CONFIG.AllowedGrades = {
    ["kage"] = true,
    ["commandant_jonin"] = true,
    ["jonin"] = true,
    ["tokubetsu_jonin"] = true
}

ARK_VILLAGE_CONFIG.Quotas = {
    ["commandant_jonin"] = 2,
    ["kage"] = 1,
    ["jonin"] = 5,
    ["tokubetsu_jonin"] = 8,
    ["genin"] = 999,
    ["chunin"] = 999,
    ["genin_confirme"] = 999,
    ["kakunin"] = 100,

}

ARK_VILLAGE_CONFIG.PromoteCooldowns = {
    ["default"] = 604800,
    ["genin"] = 0,
}

ARK_VILLAGE_CONFIG.DeskModel = "models/slayn/arkaia/arkaia_bureau_hokage/arkaia_bureau_hokage.mdl"

ARK_VILLAGE_CONFIG.Factions = {
    konoha = "Konoha",
    kiri = "Kiri",
    suna = "Suna"
}

-- ── SECTIONS (par village) ─────────────────────────────────────────────────
-- Chaque village a SA propre liste de sections (clés capitalisées comme la
-- faction en BDD : "Konoha"/"Kiri"/"Suna"). Un membre peut être dans plusieurs
-- sections ; chaque section a un responsable + des membres.
ARK_VILLAGE_CONFIG.Sections = {
    Konoha = {
        { key = "affaires_externes", label = "Affaires Externes" },
        { key = "medical",           label = "Médical / Scientifique" },
        { key = "kesatsu",           label = "Kesatsu" },
        { key = "academie",          label = "Académie" },
        { key = "fs",                label = "Force Spéciale" },
        { key = "logistique",        label = "Logistique" },
    },
    Kiri = {
        { key = "affaires_externes", label = "Affaires Externes" },
        { key = "medical",           label = "Médical / Scientifique" },
        { key = "kesatsu",           label = "Kesatsu" },
        { key = "academie",          label = "Académie" },
        { key = "fs",                label = "Force Spéciale" },
        { key = "dojo",              label = "Dojo" },
        { key = "logistique",        label = "Logistique" },
    },
    Suna = {
        { key = "affaires_externes", label = "Affaires Externes" },
        { key = "medical",           label = "Médical / Scientifique" },
        { key = "kesatsu",           label = "Kesatsu" },
        { key = "academie",          label = "Académie" },
        { key = "fs",                label = "Force Spéciale" },
        { key = "logistique",        label = "Logistique" },
    },
}

-- Le Kage de CE village (ou un superadmin, qui compte comme Kage). Seul à
-- nommer le chef des forces spéciales (ark_forces_speciales, sv_fs.lua) et à
-- ouvrir leur catégorie du bureau ; les autres y lisent « ACCÈS CONFIDENTIEL ».
function ARK_Village_EstKage(ply, faction)
    if not IsValid(ply) then return false end
    if ply:IsSuperAdmin() then return true end
    return ply:GetNWString("CharacterFaction", "") == faction
        and ply:GetNWString("CharacterGrade", "") == "kage"
end

-- ── ACCÈS configurables par grade ──────────────────────────────────────────
-- Capacités que le haut commandement peut régler par grade (onglet Accès).
ARK_VILLAGE_CONFIG.Capabilities = {
    -- `court` : en-tete de colonne de la grille (le libelle complet sert d'infobulle).
    { key = "open",     label = "Ouvrir le bureau",                         court = "OUVRIR" },
    { key = "promote",  label = "Promouvoir / rétrograder",                 court = "GRADES" },
    { key = "sections", label = "Gérer les sections",                       court = "SECTIONS" },
    { key = "repli",    label = "Lancer un repli (alerte village)",         court = "REPLI" },
    { key = "access",   label = "Gérer les accès",                          court = "ACCÈS" },
    { key = "police",   label = "Gérer la police (Keisatsu)",               court = "POLICE" },
    { key = "barriere", label = "Gérer la barrière du village",             court = "BARRIÈRE" },
    { key = "sanction", label = "Sanctionner (rétrogradation temporaire)",  court = "SANCTIONS" },
}

-- Permissions PAR DÉFAUT (un override JSON par village peut les remplacer).
-- Un grade absent = aucun accès. Pour ajouter une capacité réglable, il suffit
-- de l'ajouter dans Capabilities + ici (et de l'appeler via ARK_Village_CanAccess).
ARK_VILLAGE_CONFIG.DefaultPermissions = {
    kage             = { open = true, promote = true,  sections = true, repli = true,  access = true,  police = true,  barriere = true,  sanction = true  },
    commandant_jonin = { open = true, promote = true,  sections = true, repli = true,  access = true,  police = true,  barriere = true,  sanction = true  },
    jonin            = { open = true, promote = true,  sections = true, repli = true,  access = false, police = false, barriere = false, sanction = true  },
    tokubetsu_jonin  = { open = true, promote = true,  sections = true, repli = false, access = false, police = false, barriere = false, sanction = false },
}

-- Anti self-lockout : ces grades gardent TOUJOURS la capacité "access"
-- (impossible de la leur retirer depuis l'UI). Garantit qu'un village ne se
-- verrouille jamais hors de la gestion des accès.
ARK_VILLAGE_CONFIG.AccessLockGrades = {
    kage = true,
    commandant_jonin = true,
}

-- Grades qui peuvent mettre un ninja a la retraite (passage Sannin), en plus
-- de la capacite "promote". Volontairement hors de l'onglet Acces : le Sannin
-- est le rang le plus fort du jeu, la decision ne se delegue pas depuis le
-- bureau.
ARK_VILLAGE_CONFIG.RetireGrades = {
    kage = true,
}

-- ── Sanctions : retrogradation temporaire (16/10/2026) ──────────────────────
-- Durees proposees au bureau, en heures. Le serveur accepte tout entier entre
-- la premiere et la derniere valeur.
ARK_VILLAGE_CONFIG.SanctionDurees = { 1, 3, 6, 12, 24, 48, 72, 120, 168, 336 }
-- SANCTION DÉFINITIVE (Slayn, 19/11/2026, carte #1071) : durée 0 = jusqu'à ce qu'on la lève. C'est la
-- rétrogradation durable, sans passer par une baisse de grade « à la main » (retirée : elle lançait des délais
-- de promotion). Levée : le grade d'avant est rendu, sans délai (ark_last_promotion n'est jamais touché).
ARK_VILLAGE_CONFIG.SanctionDefinitive = 0
ARK_VILLAGE_CONFIG.SanctionMotifMin = 5
ARK_VILLAGE_CONFIG.SanctionMotifMax = 200

-- ── Examens automatiques de l'Academie (07/10/2026) ───────────────────────────
-- Les seules montees que donne un examen reussi (grade de depart -> grade obtenu).
ARK_VILLAGE_CONFIG.ExamTransitions = {
    genin          = "genin_confirme",
    genin_confirme = "chunin",
}
-- Quand le systeme est actif (hub), ces grades ne se donnent plus au bureau ni dans
-- l'onglet Effectifs : seulement par l'examen (setgrade retire le 16/10/2026 : plus de porte staff qui leve le delai).
ARK_VILLAGE_CONFIG.ExamGrades = {
    genin_confirme = true,
    chunin         = true,
}

-- ── Diplomatie (chat privé entre chefs de village) ─────────────────────────
-- Grades autorisés à voir/écrire dans le canal privé inter-villages.
ARK_VILLAGE_CONFIG.DiploGrades = {
    kage = true,
}

