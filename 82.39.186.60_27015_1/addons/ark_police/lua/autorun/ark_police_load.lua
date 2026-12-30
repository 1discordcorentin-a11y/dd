-- oink.industries
-- lua source: addons/ark_police/lua/autorun/ark_police_load.lua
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

--
-- Chargeur manifeste ark_police (Keisatsu) — pas de file.Find, ordre explicite.
-- Système de police RP par village : registre (qui est policier), poste avec
-- PNJ d'accueil (plaintes), dossiers d'enquête, amendes tracées vers le coffre
-- KEISATSU du village, garde à vue capée. Konoha + Kiri.

-- Enregistrement explicite des SWEP (même pattern que ark_kenjutsu) : ne pas
-- compter sur l'auto-chargement de lua/weapons, le reste du projet ne le fait
-- pas non plus.
local function LoadArkWeapon(name)
    local path = "weapons/" .. name .. ".lua"
    SWEP = { Primary = {}, Secondary = {}, Base = "weapon_base" }
    if SERVER then AddCSLuaFile(path) end
    include(path)
    if SWEP.PrintName then
        weapons.Register(SWEP, name)
    else
        print("[KEISATSU] Echec d'enregistrement du SWEP : " .. name)
    end
    SWEP = nil
end

local function LoadFiles()
    AddCSLuaFile("ark_police/sh_police_config.lua")
    include("ark_police/sh_police_config.lua")
    AddCSLuaFile("ark_police/sh_police.lua")
    include("ark_police/sh_police.lua")
    -- Comportement des entités (bureau / greffier / cellule) : partagé, appelé
    -- au runtime par les entités qui n'héritent que des bases natives.
    AddCSLuaFile("ark_police/sh_police_ents.lua")
    include("ark_police/sh_police_ents.lua")
    -- Roue d'outils (molette) : shared d'abord, la config est lue des deux cotes.
    AddCSLuaFile("ark_police/sh_police_wheel.lua")
    include("ark_police/sh_police_wheel.lua")

    if SERVER then
        -- Ouvertures / états
        util.AddNetworkString("ArkPolice_OpenPost")      -- S->C : menu du poste (officiers)
        util.AddNetworkString("ArkPolice_OpenDialogue")  -- S->C : dialogue plainte (civils)
        util.AddNetworkString("ArkPolice_OpenField")     -- S->C : menu terrain (!police)
        util.AddNetworkString("ArkPolice_Oath")          -- S->C : cinématique de serment
        util.AddNetworkString("ArkPolice_Notify")        -- S->C : toast générique

        -- Dialogue PNJ (plainte)
        util.AddNetworkString("ArkPolice_DlgSay")        -- C->S : ligne du joueur
        util.AddNetworkString("ArkPolice_DlgLine")       -- S->C : réponse du greffier
        util.AddNetworkString("ArkPolice_DlgForm")       -- C->S : plainte via formulaire

        -- Registre / effectif
        util.AddNetworkString("ArkPolice_Duty")          -- C->S : prise/fin de service
        util.AddNetworkString("ArkPolice_ForceReq")      -- C->S : liste effectif
        util.AddNetworkString("ArkPolice_MembersReq")    -- C->S : candidats au recrutement
        util.AddNetworkString("ArkPolice_Recruit")       -- C->S : recruter
        util.AddNetworkString("ArkPolice_SetRank")       -- C->S : changer le rang
        util.AddNetworkString("ArkPolice_Kick")          -- C->S : renvoyer

        -- Dossiers d'enquête
        util.AddNetworkString("ArkPolice_CasesReq")      -- C->S : liste dossiers
        util.AddNetworkString("ArkPolice_CaseReq")       -- C->S : détail dossier
        util.AddNetworkString("ArkPolice_CaseEntry")     -- C->S : ajouter un élément
        util.AddNetworkString("ArkPolice_CaseStatus")    -- C->S : changer le statut
        util.AddNetworkString("ArkPolice_CaseAssign")    -- C->S : s'assigner

        -- Amendes
        util.AddNetworkString("ArkPolice_Fine")          -- C->S : émettre une amende
        util.AddNetworkString("ArkPolice_FinePrompt")    -- S->C : proposition à la cible
        util.AddNetworkString("ArkPolice_FineAnswer")    -- C->S : réponse de la cible
        util.AddNetworkString("ArkPolice_FinesReq")      -- C->S : registre des amendes
        util.AddNetworkString("ArkPolice_DebtsReq")      -- C->S : liste des impayés
        util.AddNetworkString("ArkPolice_DebtAction")    -- C->S : relancer / annuler
        util.AddNetworkString("ArkPolice_DebtPrompt")    -- S->C : relance au débiteur
        util.AddNetworkString("ArkPolice_DebtAnswer")    -- C->S : réponse du débiteur

        -- Accès (grille réglée par le chef)
        util.AddNetworkString("ArkPolice_PermsReq")      -- C->S : demander la grille
        util.AddNetworkString("ArkPolice_Perms")         -- S->C : grille rangs x capacités
        util.AddNetworkString("ArkPolice_SetPerm")       -- C->S : basculer une case
        util.AddNetworkString("ArkPolice_SetCommission") -- C->S : régler la prime sur amende
        util.AddNetworkString("ArkPolice_SetTunable")    -- C->S : régler un délai / une limite
        -- Barème d'amendes (le S->C passe par ARK_BIGNET : liste de longueur
        -- variable, pas de nom réseau à déclarer).
        util.AddNetworkString("ArkPolice_FineScaleReq")  -- C->S : demander le barème
        util.AddNetworkString("ArkPolice_SetFineMotif")  -- C->S : créer / modifier un motif
        util.AddNetworkString("ArkPolice_DelFineMotif")  -- C->S : retirer un motif
        util.AddNetworkString("ArkPolice_ToggleCuffs")   -- C->S : sortir/ranger les menottes
        util.AddNetworkString("ArkPolice_OpenFineOn")    -- S->C : formulaire d'amende sur une cible

        -- Garde à vue
        util.AddNetworkString("ArkPolice_GAV")           -- C->S : placer en cellule
        util.AddNetworkString("ArkPolice_Release")       -- C->S : libérer
        util.AddNetworkString("ArkPolice_GAVState")      -- S->C : countdown du détenu
        util.AddNetworkString("ArkPolice_DetaineesReq")  -- C->S : détenus seuls (RAM, sans DB)

        -- Bureau des Kages (onglet Police)
        util.AddNetworkString("ArkPolice_BureauReq")     -- C->S : données bureau
        util.AddNetworkString("ArkPolice_SetChief")      -- C->S : nommer/révoquer le chef

        AddCSLuaFile("ark_police/cl_police_wheel.lua")
        AddCSLuaFile("ark_police/cl_police_cuffs_fx.lua")
        AddCSLuaFile("ark_police/cl_police_theme.lua")
        AddCSLuaFile("ark_police/cl_police_menu.lua")
        AddCSLuaFile("ark_police/cl_police_dialogue.lua")
        AddCSLuaFile("ark_police/cl_police_hud.lua")

        include("ark_police/sv_police_db.lua")
        include("ark_police/sv_police_force.lua")
        include("ark_police/sv_police_cases.lua")
        include("ark_police/sv_police_fines.lua")
        include("ark_police/sv_police_custody.lua")
        include("ark_police/sv_police_npc.lua")
        include("ark_police/sv_police_wheel.lua")
    end

    if CLIENT then
        include("ark_police/cl_police_theme.lua")
        include("ark_police/cl_police_wheel.lua")
        include("ark_police/cl_police_cuffs_fx.lua")
        include("ark_police/cl_police_menu.lua")
        include("ark_police/cl_police_dialogue.lua")
        include("ark_police/cl_police_hud.lua")
    end
end

LoadFiles()

-- Le SWEP est enregistre APRES les fichiers du addon : son code client
-- (formulaire d'amende, registre) doit deja exister quand il est utilise.
LoadArkWeapon("ark_swep_calepin")

