-- oink.industries
-- lua source: addons/ark_staff/lua/ark_mode/sh_staff_modewheel.lua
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

-- ============================================================================
-- ROUE DE MODES STAFF — physgun / toolgun / caméra / mains.
-- ----------------------------------------------------------------------------
-- Molette (scroll) ouvre + navigue la roue, clic gauche confirme. Reserve au
-- staff. Remplace l'ancienne commande !builder (supprimee). Chaque mode equipe
-- l'outil correspondant ; "mains" retire tout et repart en jeu normal.
-- ============================================================================

ARK_STAFF_MODEWHEEL = ARK_STAFF_MODEWHEEL or {}

-- Ordre = ordre d'affichage dans la roue.
-- `builder` : outil de construction (passe le joueur en BuilderMode, qui ouvre
-- le spawn de props). La caméra n'en est pas un : elle sert aux photos et aux
-- vidéos des scènes RP.
ARK_STAFF_MODEWHEEL.Modes = {
    { id = "physgun", label = "Physics Gun", weapon = "weapon_physgun", builder = true },
    { id = "toolgun", label = "Tool Gun",    weapon = "gmod_tool",      builder = true },
    { id = "camera",  label = "Caméra",      weapon = "gmod_camera" },
    { id = "mains",   label = "Mains",       weapon = nil },
}

--- Les armes que la roue donne (retirées au changement de mode et au reset).
function ARK_STAFF_MODEWHEEL.Armes()
    local t = {}
    for _, m in ipairs(ARK_STAFF_MODEWHEEL.Modes) do
        if m.weapon then t[#t + 1] = m.weapon end
    end
    return t
end

function ARK_STAFF_MODEWHEEL.GetMode(id)
    for _, m in ipairs(ARK_STAFF_MODEWHEEL.Modes) do
        if m.id == id then return m end
    end
end

-- Liste EFFECTIVE pour un joueur donne : les outils staff, plus ceux de la
-- Keisatsu s'il est aussi policier en service. Un staff-policier n'a ainsi
-- qu'UNE seule roue (la sienne), avec tout dedans — sans ca la roue staff
-- masquait la roue police et il n'avait jamais acces a ses menottes.
-- "mains" reste unique et en dernier : il range TOUT.
function ARK_STAFF_MODEWHEEL.GetModesFor(ply)
    local staff = ARK_STAFF_MODEWHEEL.IsStaff(ply)
    local police = ARK_POLICE_WHEEL and ARK_POLICE_WHEEL.CanUse(ply)
    if not police then return ARK_STAFF_MODEWHEEL.Modes end

    local out = {}
    if staff then
        for _, m in ipairs(ARK_STAFF_MODEWHEEL.Modes) do
            if m.weapon then out[#out + 1] = m end   -- physgun / toolgun / caméra
        end
    end
    for _, m in ipairs(ARK_POLICE_WHEEL.Modes) do
        if m.weapon then out[#out + 1] = m end       -- menottes / calepin
    end
    out[#out + 1] = { id = "mains", label = "Mains", weapon = nil }
    return out
end

-- Detection staff : canonique (ARK_STAFF_SV.IsStaff cote serveur) avec repli sur
-- la table de rangs partagee ARK_STAFF.Ranks (usergroup replique cote client).
function ARK_STAFF_MODEWHEEL.IsStaff(ply)
    if not IsValid(ply) then return false end
    if SERVER and ARK_STAFF_SV and ARK_STAFF_SV.IsStaff then
        return ARK_STAFF_SV.IsStaff(ply) and true or false
    end
    if ARK_STAFF and ARK_STAFF.Ranks then
        return ARK_STAFF.Ranks[ply:GetUserGroup()] and true or false
    end
    return false
end

if SERVER then
    util.AddNetworkString("ARK_StaffModeWheel_Set")
end

