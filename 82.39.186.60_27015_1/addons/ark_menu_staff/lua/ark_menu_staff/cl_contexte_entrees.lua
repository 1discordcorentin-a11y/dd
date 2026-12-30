-- oink.industries
-- lua source: addons/ark_menu_staff/lua/ark_menu_staff/cl_contexte_entrees.lua
-- ============================================================================
--  MENU STAFF ARKAIA — entrées du clic droit sur un joueur (client)
--
--  Ordre : « Signaler le joueur | ID », Administration › (staff), interactions,
--  Copier ›. Les interactions RP viennent de MS.Interactions : un addon en ajoute
--  avec MS.AjouterInteraction{ t = "Porter", ic = "icon16/…", visible = fn(cible), run = fn(cible) }.
-- ============================================================================

ARK_MS = ARK_MS or {}
local MS = ARK_MS

MS.Interactions = MS.Interactions or {}
function MS.AjouterInteraction(def)
    for i, d in ipairs(MS.Interactions) do
        if d.t == def.t then MS.Interactions[i] = def return end
    end
    MS.Interactions[#MS.Interactions + 1] = def
end

local function Copier(texte, quoi)
    SetClipboardText(texte)
    notification.AddLegacy(quoi .. " copié.", NOTIFY_GENERIC, 3)
end

-- Interactions présentes sur Arkaia aujourd'hui (menu C d'ark_core) ; les autres se branchent ici.
MS.AjouterInteraction({
    t = "Se présenter",
    run = function(cible)
        net.Start("ARK_KL_RequestKnow")
        net.WriteEntity(cible)
        net.SendToServer()
    end,
    visible = function() return util.NetworkStringToID("ARK_KL_RequestKnow") ~= 0 end,
})

-- action du menu staff depuis le clic droit (même net, même contrôle serveur)
local function Act(t, id, cible, opts)
    opts = opts or {}
    local def = MS.Actions[id]
    local e = { t = t, rouge = opts.rouge }
    if def and not MS.Peut(LocalPlayer(), def.perm) then
        e.dim = true
        e.t = t .. "  (rang insuffisant)"
        return e
    end
    e.run = function()
        if not IsValid(cible) then return end
        if opts.saisie then
            -- le motif / le message s'écrit dans le menu staff, ouvert sur la bonne ligne
            MS.OuvrirFicheSur(cible, id)
            return
        end
        MS.Envoyer(id, cible, opts.idx or 0, "")
    end
    return e
end

-- commande SAM depuis le clic droit : ouvre le menu staff sur sa ligne (valeur et motif s'y choisissent)
local function ActSam(t, cmd, cible)
    local c = MS.SAM and MS.SAM.Commande(cmd)
    if not c then return nil end
    if c.permission and LocalPlayer().HasPermission and not LocalPlayer():HasPermission(c.permission) then
        return { t = t .. "  (rang insuffisant)", dim = true }
    end
    return { t = t, run = function() if IsValid(cible) then MS.OuvrirFicheSur(cible, cmd) end end }
end

local function Infos(cible)
    local nomRP = MS.NomRP(cible)
    local faction = cible:GetNWString("CharacterFaction", "")
    local function L(t, v, copie)
        return { t = t, droite = v, droiteCouleur = Color(200, 205, 212), run = copie and function() Copier(copie, t) end or nil }
    end
    return {
        L("Personnage", nomRP), L("Faction", faction ~= "" and faction or "—"),
        L("ID du personnage", tostring(cible:GetNWInt("CharacterId", 0)), tostring(cible:GetNWInt("CharacterId", 0))),
        L("Rang", cible:GetUserGroup()), L("Ping", tostring(cible:Ping())),
        "-",
        L("SteamID", cible:SteamID(), cible:SteamID()),
    }
end

local function Autres(cible)
    return {
        Act("Lui envoyer un message", "message", cible, { saisie = true }),
        Act("Avertir", "avertir", cible, { saisie = true }),
        Act("Le renvoyer à sa place", "renvoyer", cible),
        Act("Le regarder (caméra)", "regarder", cible),
        "-",
        ActSam("Donner un objet…", "giveitem", cible),
        ActSam("Donner des ryos…", "addryos", cible),
    }
end

local function Administration(cible)
    return {
        { t = "Joueur :", droite = MS.NomRP(cible), info = true },
        "-",
        { t = "Informations du joueur", cat = true, sous = function() return Infos(cible) end },
        { t = "Autres", cat = true, sous = function() return Autres(cible) end },
        { t = "Ouvrir sa fiche staff", run = function()
            MS.Afficher(true) MS.Ouvrir("joueurs") MS.Ouvrir("joueur", cible)
        end },
        Act("Réanimer", "reanimer", cible),
        Act("Soigner", "soigner", cible),
        Act("Nourrir", "nourrir", cible),
        "-",
        Act("Aller vers lui", "aller", cible),
        Act("L'amener vers moi", "amener", cible),
        Act(cible:GetNWBool("ArkMS_Gele", false) and "Dégeler" or "Geler", "geler", cible),
        "-",
        Act("Expulser…", "expulser", cible, { rouge = true, saisie = true }),
        Act("Bannir…", "bannir", cible, { rouge = true, saisie = true }),
    }
end

local function Copie(cible)
    return {
        { t = "Pseudo", run = function() Copier(cible:Nick(), "Pseudo") end },
        { t = "Nom RP", run = function() Copier(MS.NomRP(cible), "Nom RP") end },
        { t = "SteamID", run = function() Copier(cible:SteamID(), "SteamID") end },
        { t = "SteamID64", run = function() Copier(cible:SteamID64() or "", "SteamID64") end },
    }
end

function MS.EntreesContexte(cible)
    local t = {
        { t = "Signaler le joueur", droite = "ID : " .. cible:UserID(), tete = true, run = function()
            -- ouvre un ticket (ark_tickets_v2) ; le nom RP est copié pour le coller dans la demande
            SetClipboardText(MS.NomRP(cible) .. " (ID " .. cible:UserID() .. ", " .. cible:SteamID() .. ")")
            if concommand.GetTable()["ark_ticket"] then RunConsoleCommand("ark_ticket") end
            notification.AddLegacy("Ticket ouvert : nom du joueur copié (Ctrl+V).", NOTIFY_HINT, 4)
        end },
        "-",
    }
    if MS.EstStaff(LocalPlayer()) then
        t[#t + 1] = { t = "Administration", cat = true, sous = function() return Administration(cible) end }
    end
    for _, d in ipairs(MS.Interactions) do
        if not d.visible or d.visible(cible) then
            t[#t + 1] = { t = d.t, ic = d.ic, run = function() if IsValid(cible) then d.run(cible) end end }
        end
    end
    t[#t + 1] = { t = "Copier", sous = function() return Copie(cible) end }
    t[#t + 1] = { t = "Ouvrir son profil Steam", run = function()
        if cible:SteamID64() then gui.OpenURL("https://steamcommunity.com/profiles/" .. cible:SteamID64()) end
    end }
    return t
end

