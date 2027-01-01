-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/sh_actions.lua
--[[-------------------------------------------------------------------------
    LP HUD : actions contextuelles (partagé)

    En visant un joueur, une porte ou un objet et en MAINTENANT la touche (G),
    les boutons restent fixes à droite du viseur. Clic = action ; relâcher la
    touche valide uniquement les actions joueur. Les actions staff (staff = true
    ou identifiant commençant par staff_) nécessitent un clic dans leur onglet.

    Ajouter une action depuis un autre addon (fichier partagé) :
      LPHud.Actions.Ajouter("fouiller", {
          nom = "Fouiller",            -- ou function(ply, ent) return "…" end
          icone = "search", ordre = 30, couleur = nil (neutre) ou { r, g, b },
          cible = "joueur",            -- "joueur" | "porte" | "entite" | function(ent) → bool
          disponible = function(ply, ent) return true end,   -- client ET serveur
          executer = function(ply, ent) … end,               -- SERVEUR (réseau validé)
          -- ou client = function(ent) … end : exécutée chez le joueur (ex. commande ULX,
          --    dont les droits sont vérifiés par ULX côté serveur)
      })
    Le serveur revérifie : action existante, cible valide, distance, joueur
    vivant, personnage chargé, disponible(), délai entre deux actions.
---------------------------------------------------------------------------]]

LPHud.Actions = LPHud.Actions or { liste = {}, ordre = {} }
local A = LPHud.Actions

function A.Ajouter(id, def)
    def.id = id
    if string.sub(id, 1, 6) == "staff_" then def.staff = true end
    if not A.liste[id] then A.ordre[#A.ordre + 1] = id end
    A.liste[id] = def
    table.sort(A.ordre, function(a, b) return (A.liste[a].ordre or 50) < (A.liste[b].ordre or 50) end)
end

function A.Type(ent)
    if not IsValid(ent) then return nil end
    if ent:IsPlayer() then return "joueur" end
    if ent.isDoor and ent:isDoor() then return "porte" end
    return "entite"
end

local function cibleOk(def, ent, typ)
    if isfunction(def.cible) then return def.cible(ent) == true end
    return def.cible == typ
end

-- actions proposées à ply pour ent (même calcul côté client et serveur)
function A.Pour(ply, ent, sortie)
    sortie = sortie or {}
    for i = #sortie, 1, -1 do sortie[i] = nil end
    local typ = A.Type(ent)
    if not typ then return sortie end
    for _, id in ipairs(A.ordre) do
        local def = A.liste[id]
        if cibleOk(def, ent, typ) then
            local ok = true
            if def.disponible then
                local bon, res = pcall(def.disponible, ply, ent)
                ok = bon and res == true
            end
            if ok then sortie[#sortie + 1] = def end
        end
    end
    return sortie
end

function A.Nom(def, ply, ent)
    if isfunction(def.nom) then return tostring(def.nom(ply, ent) or def.id) end
    return def.nom or def.id
end

---------------------------------------------------------------- actions fournies
local rouge = { 229, 72, 77 }

-- carte d'identité (addon lp_roleplay)
A.Ajouter("carte", {
    nom = "Montrer ma carte d'identité", icone = "card", ordre = 10, cible = "joueur",
    disponible = function(ply, ent) return LPRP ~= nil and ent:Alive() end,
    executer = function(ply, ent) if LPRP and LPRP.MontrerCarte then LPRP.MontrerCarte(ply, ent) end end,
})

-- portes DarkRP (droits : canKeysLock / canKeysUnlock de DarkRP)
-- 2.3.3 : + portes des logements lp_ghomes (non achetables DarkRP, droits donnés par lp_ghomes : NW2 « LPGh_Maison »)
local function estPorte(ent)
    if not (ent.isDoor and ent:isDoor()) then return false end
    return (ent.isKeysOwnable and ent:isKeysOwnable()) or ent:GetNW2Int("LPGh_Maison", 0) > 0
end
A.Ajouter("porte_verrouiller", {
    nom = "Verrouiller", icone = "lock", ordre = 20, cible = estPorte,
    disponible = function(ply, ent) return ply.canKeysLock ~= nil and ply:canKeysLock(ent) == true end,
    executer = function(ply, ent) ent:keysLock() ent:EmitSound("doors/door_latch3.wav", 60) end,
})
A.Ajouter("porte_deverrouiller", {
    nom = "Déverrouiller", icone = "unlock", ordre = 21, cible = estPorte,
    disponible = function(ply, ent) return ply.canKeysUnlock ~= nil and ply:canKeysUnlock(ent) == true end,
    executer = function(ply, ent) ent:keysUnLock() ent:EmitSound("doors/door_latch1.wav", 60) end,
})

-- staff (ULX) : la commande part du joueur, ULX vérifie ses droits côté serveur
local function ulx(cmd) return function(ply) return ULib ~= nil and ULib.ucl ~= nil and ULib.ucl.query(ply, "ulx " .. cmd) == true end end
local function cibleId(ent) return "$" .. ent:UserID() end
A.Ajouter("staff_goto", { nom = "Staff · Aller vers", icone = "arrow", couleur = rouge, ordre = 90, cible = "joueur",
    disponible = ulx("goto"), client = function(ent) RunConsoleCommand("ulx", "goto", cibleId(ent)) end })
A.Ajouter("staff_bring", { nom = "Staff · Ramener", icone = "back", couleur = rouge, ordre = 91, cible = "joueur",
    disponible = ulx("bring"), client = function(ent) RunConsoleCommand("ulx", "bring", cibleId(ent)) end })
A.Ajouter("staff_freeze", { nom = "Staff · Geler", icone = "freeze", couleur = rouge, ordre = 92, cible = "joueur",
    disponible = ulx("freeze"), client = function(ent) RunConsoleCommand("ulx", "freeze", cibleId(ent)) end })
A.Ajouter("staff_unfreeze", { nom = "Staff · Dégeler", icone = "freeze", ordre = 93, cible = "joueur",
    -- 2.3.13 : « ulx unfreeze » = commande opposée de « ulx freeze », même droit ULX (« ulx freeze »)
    disponible = ulx("freeze"), client = function(ent) RunConsoleCommand("ulx", "unfreeze", cibleId(ent)) end })

