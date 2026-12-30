-- oink.industries
-- lua source: addons/ark_cahier/lua/autorun/ark_cahier_init.lua
-- © Copyright 2026 Arkaïa Community : Naruto Roleplay Server. Développé par Slayn. Tous droits réservés.
-- Le cahier ninja : l'interrupteur et le chargement. Éteint (0), rien n'est dessiné, aucune demande n'est lue ni envoyée.
ARK_CAHIER = ARK_CAHIER or {}
local cvActif = CreateConVar("ark_cahier_actif", "0", { FCVAR_ARCHIVE, FCVAR_REPLICATED },
    "Cahier ninja : 0 éteint, 1 personnages d'équilibrage et staff, 2 ouvert à tous.", 0, 2)

local PARTAGES = { "sh_voies", "sh_lecons", "sh_lettres", "sh_texte", "sh_tuiles" }
local CLIENT_ = { "cl_dessin", "cl_scene", "cl_registre", "cl_saisie", "cl_page_suivis", "cl_page_recit", "cl_page_ouvrir", "cl_page_ninja", "cl_page_notes" }
local SERVEUR = { "sv_session", "sv_registre" }

-- Un seul compte, pour un essai cahier éteint : son SteamID64, tapé à la console du serveur. Jamais gardé (un redémarrage
-- l'efface), jamais envoyé aux joueurs : le jeu de ce joueur, et lui seul, reçoit « oui ».
local cvEssai = SERVER and CreateConVar("ark_cahier_essai", "", bit.bor(FCVAR_PROTECTED, FCVAR_UNLOGGED),
    "Cahier ninja : SteamID64 du seul compte à qui il s'ouvre, même éteint. Vide : personne.")
local function Essai(ply)
    if CLIENT then return ARK_CAHIER.essai == true end      -- ouvre ses pages, rien de plus : le serveur ne le croit jamais
    local seul = cvEssai:GetString()
    return seul ~= "" and ply:SteamID64() == seul
end

--- Le cahier est-il ouvert à ce joueur ? Le serveur le revérifie à chaque demande et à chaque réponse.
function ARK_CAHIER.OuvertA(ply)
    if not IsValid(ply) then return false end
    local n = cvActif:GetInt()
    return n >= 2 or n == 1 and (ply.ArkEq_Perso == true or ply:IsAdmin()) or Essai(ply)
end

if SERVER then
    AddCSLuaFile()
    for _, f in ipairs(PARTAGES) do AddCSLuaFile("ark_cahier/" .. f .. ".lua") end
    for _, f in ipairs(CLIENT_) do AddCSLuaFile("ark_cahier/" .. f .. ".lua") end
    include("ark_cahier/sh_voies.lua")
    include("ark_cahier/sh_lettres.lua")
    include("ark_cahier/sh_texte.lua")
    for _, f in ipairs(SERVEUR) do include("ark_cahier/" .. f .. ".lua") end
    util.AddNetworkString("ark_cahier_essai")
    local dits = setmetatable({}, { __mode = "k" })      -- [joueur] = true : son jeu a reçu « oui »
    local function Dire(ply)
        if not IsValid(ply) then return end
        local oui = Essai(ply)
        if not oui and not dits[ply] then return end      -- les autres ne reçoivent rien
        dits[ply] = oui or nil
        net.Start("ark_cahier_essai") net.WriteBool(oui) net.Send(ply)
    end
    -- le jeu n'appelle aucun rappel pour un réglage protégé (vu en jeu le 29/12) : on relit donc sa valeur
    local vu = cvEssai:GetString()
    timer.Create("ArkCahier_Essai", 2, 0, function()
        local v = cvEssai:GetString()
        if v == vu then return end
        vu = v
        for _, p in ipairs(player.GetHumans()) do Dire(p) end
    end)
    hook.Add("ARK_OnCharacterSelected", "ArkCahier_Essai", Dire)
    return
end

if CLIENT then net.Receive("ark_cahier_essai", function() ARK_CAHIER.essai = net.ReadBool() end) end

--- Charge le cahier à la première ouverture seulement : un joueur qui ne l'ouvre pas ne paie rien.
function ARK_CAHIER.Charger()
    if ARK_CAHIER.charge then return end
    for _, f in ipairs(PARTAGES) do include("ark_cahier/" .. f .. ".lua") end
    for _, f in ipairs(CLIENT_) do include("ark_cahier/" .. f .. ".lua") end
    ARK_CAHIER.charge = true
end

--- La touche du joueur (menu des touches, ark_keybindings) : ouvre le cahier sur « Mes suivis », ou le referme.
function ARK_CAHIER.Basculer()
    if ARK_MENU then ARK_MENU.PendingAction = nil end      -- le menu suivant n'est pas le cahier
    local S = ARK_CAHIER.Scene
    if S and S.EstOuvert() then return S.Fermer() end
    local j = LocalPlayer()
    if not ARK_CAHIER.OuvertA(j) or j:GetNWInt("CharacterId", 0) <= 0 then return end
    ARK_CAHIER.Charger()
    ARK_CAHIER.MesSuivis()
end

-- Qui a déjà ouvert son cahier le rouvrira : les images de sa dernière page sont lues d'avance, une à la fois, un moment
-- après son arrivée. Les autres ne lisent rien.
ARK_CAHIER.SOUVENIR = "ark_cahier_images"
hook.Add("InitPostEntity", "ArkCahier_Avance", function()
    local liste = util.JSONToTable(cookie.GetString(ARK_CAHIER.SOUVENIR, "") or "")
    if not istable(liste) or #liste == 0 or #liste > 300 then return end
    for _, q in ipairs(liste) do if not istable(q) or not isstring(q[1]) or q[2] ~= nil and not isstring(q[2]) then return end end
    timer.Create("ark_cahier_attente", 5, 0, function()
        local j = LocalPlayer()
        if not ARK_CAHIER.OuvertA(j) or j:GetNWInt("CharacterId", 0) <= 0 or not j:Alive() then return end
        timer.Remove("ark_cahier_attente")
        ARK_CAHIER.Charger()
        ARK_CAHIER.Scene.Avancer("suivis", liste)
    end)
end)

