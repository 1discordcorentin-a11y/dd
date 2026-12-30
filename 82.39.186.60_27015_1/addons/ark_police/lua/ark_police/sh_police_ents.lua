-- oink.industries
-- lua source: addons/ark_police/lua/ark_police/sh_police_ents.lua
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

-- Comportement partagé des entités Keisatsu (bureau, greffier, cellule).
-- Les entités elles-mêmes n'héritent QUE des bases natives (base_anim /
-- base_ai) : une base scriptée maison n'est pas garantie chargée avant ses
-- dérivées, et une seule erreur d'héritage fait disparaître toutes les
-- entités du spawnmenu. Ici la logique est appelée au runtime, sans risque.

ARK_POLICE_ENT = ARK_POLICE_ENT or {}

-- ── Bureau d'enquête ────────────────────────────────────────────────────────

function ARK_POLICE_ENT.DeskInit(ent)
    ent:SetModel((ARK_POLICE_CONFIG and ARK_POLICE_CONFIG.DeskModel)
        or "models/props_c17/FurnitureTable002a.mdl")
    ent:PhysicsInit(SOLID_VPHYSICS)
    ent:SetMoveType(MOVETYPE_VPHYSICS)
    ent:SetSolid(SOLID_VPHYSICS)
    ent:SetUseType(SIMPLE_USE)

    local phys = ent:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)   -- posé par le staff : ne bouge pas tout seul
        phys:Wake()
    end
end

function ARK_POLICE_ENT.DeskUse(ent, activator, faction)
    if not IsValid(activator) or not activator:IsPlayer() then return end
    if (ent.ArkNextUse or 0) > CurTime() then return end
    ent.ArkNextUse = CurTime() + 0.5
    if activator:GetNWInt("CharacterId", 0) <= 0 then return end

    if not ARK_POLICE.IsOfficer(activator)
        or activator:GetNWString("CharacterFaction", "") ~= faction then
        ARK_POLICE.Notify(activator, "Keisatsu", "Ce bureau est réservé à la police du village.", "error")
        return
    end

    -- La grille des pouvoirs part AVANT l'ouverture : elle porte le droit
    -- d'edition, et le menu construit sa barre d'onglets des la reception
    -- d'ArkPolice_OpenPost (les messages arrivent dans l'ordre d'envoi).
    if SERVER and ARK_POLICE.SendPerms then
        ARK_POLICE.SendPerms(activator, faction)
    end

    net.Start("ArkPolice_OpenPost")
        net.WriteString(faction)
    net.Send(activator)
end

-- ── Greffier d'accueil ──────────────────────────────────────────────────────

function ARK_POLICE_ENT.NPCInit(ent)
    local cfg = ARK_POLICE_CONFIG
    local mdl = cfg and cfg.NPCModels and cfg.NPCModels[ent.PoliceFaction]
    ent:SetModel(mdl or (cfg and cfg.NPCModel) or "models/Humans/Group01/male_02.mdl")
    ent:SetHullType(HULL_HUMAN)
    ent:SetHullSizeNormal()
    ent:SetNPCState(NPC_STATE_SCRIPT)
    ent:SetSolid(SOLID_BBOX)
    ent:SetMoveType(MOVETYPE_NONE)
    ent:SetUseType(SIMPLE_USE)
    ent:DropToFloor()
end

-- ── Marqueur de cellule ─────────────────────────────────────────────────────

function ARK_POLICE_ENT.CellInit(ent)
    ent:SetModel("models/hunter/blocks/cube025x025x025.mdl")
    ent:PhysicsInit(SOLID_VPHYSICS)          -- nécessaire pour la poser au physgun
    ent:SetMoveType(MOVETYPE_VPHYSICS)
    ent:SetSolid(SOLID_VPHYSICS)
    -- Le détenu doit pouvoir se tenir sur le marqueur : pas de collision avec
    -- les joueurs (le rendu est réservé au staff, cf. CellDraw).
    ent:SetCollisionGroup(COLLISION_GROUP_WEAPON)
    ent:DrawShadow(false)

    local phys = ent:GetPhysicsObject()
    if IsValid(phys) then
        phys:EnableMotion(false)
        phys:Wake()
    end
end

if not CLIENT then return end

-- ── Rendu (client) ──────────────────────────────────────────────────────────

surface.CreateFont("ArkPolice_EntName", {
    font = "Chinese Rocks Rg", size = 42, weight = 500, antialias = true,
})
surface.CreateFont("ArkPolice_EntSub", {
    font = "Poppins", size = 22, weight = 500, antialias = true,
})

local COL_TITLE = Color(255, 199, 88)
local COL_SUB   = Color(220, 228, 238)
local COL_BG    = Color(10, 14, 20, 175)
local ANG_SCRATCH = Angle(0, 0, 90)
local OFF_NPC  = Vector(0, 0, 78)
local OFF_DESK = Vector(0, 0, 46)
local OFF_CELL = Vector(0, 0, 60)

-- Panneau flottant. maxDistSqr borne le coût : au-delà on ne dessine rien.
local function Billboard(ent, offset, title, sub, maxDistSqr, scale)
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if ent:GetPos():DistToSqr(lp:GetPos()) > maxDistSqr then return end

    local pos = ent:GetPos() + offset
    ANG_SCRATCH.y = lp:EyeAngles().y - 90

    cam.Start3D2D(pos, ANG_SCRATCH, scale or 0.06)
        draw.RoundedBox(12, -190, -46, 380, 92, COL_BG)
        draw.SimpleText(title, "ArkPolice_EntName", 0, -18, COL_TITLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(sub, "ArkPolice_EntSub", 0, 22, COL_SUB, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

function ARK_POLICE_ENT.DeskDraw(ent, faction)
    ent:DrawModel()
    -- Réservé à la police du village : personne d'autre n'a à voir ce panneau.
    local lp = LocalPlayer()
    if not IsValid(lp) or not ARK_POLICE.IsOfficer(lp) then return end
    if lp:GetNWString("CharacterFaction", "") ~= faction then return end
    Billboard(ent, OFF_DESK, "BUREAU D'ENQUÊTE", "E — dossiers, effectif, cellules", 250000)
end

function ARK_POLICE_ENT.NPCDraw(ent)
    ent:DrawModel()
    Billboard(ent, OFF_NPC, "KEISATSU", "Accueil — E pour parler", 640000)
end

-- La cellule est invisible en jeu : seul le staff outillé voit le repère.
function ARK_POLICE_ENT.CellDraw(ent, faction)
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:IsSuperAdmin() then return end
    local wep = lp:GetActiveWeapon()
    local class = IsValid(wep) and wep:GetClass() or ""
    if class ~= "gmod_tool" and class ~= "weapon_physgun" then return end
    Billboard(ent, OFF_CELL, "CELLULE", string.upper(faction), 1000000, 0.07)
end

