-- oink.industries
-- lua source: addons/ark_equilibreur/lua/autorun/client/cl_equilibreur.lua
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

-- LE BOUTON « EQUILIBRAGE » DE L'ECRAN DE SELECTION (10/11/2026, pas 2).
--
-- Le client ne decide de rien : a chaque ouverture de l'ecran il DEMANDE au serveur s'il doit
-- montrer le bouton ; le clic demande le personnage, et la selection qui suit repasse par la
-- porte du serveur (equilibreur reconnu en base, heures d'ouverture).

if not CLIENT then return end

local EQ = {}
ARK_EQUILIBRAGE_CL = EQ

local dernierMenu, reconnu, ouvert = nil, false, false

-- Meme geometrie que l'ecran de selection (1920x1080 mis a l'echelle par le plus petit
-- rapport) : juste au-dessus du bouton animateur (x 1579, y 993, 210 x 50).
local function Echelle()
    local s = math.min(ScrW() / 1920, ScrH() / 1080)
    return s, (ScrH() - 1080 * s) / 2
end

local function Toast(texte)
    if ARK_UI and ARK_UI.Toast then ARK_UI.Toast(texte) return end
    notification.AddLegacy(texte, NOTIFY_ERROR, 4)
end

local function PoserBouton(menu)
    if not IsValid(menu) or IsValid(menu.ArkEqBouton) or not reconnu then return end
    local UI = ARK_UI
    if not (UI and UI.Button) then return end
    local s, oy = Echelle()
    local b = UI.Button(menu, ouvert and "ÉQUILIBRAGE" or "ÉQUILIBRAGE · FERMÉ", {
        style = ouvert and "primary" or "ghost",
        onClick = function()
            if not ouvert then Toast("Personnage d'équilibrage fermé de 18h à 5h") return end
            surface.PlaySound("ark_sound/ark_click.wav")
            net.Start("Ark_Equilibrage_Jouer")
            net.SendToServer()
        end,
    })
    b:SetSize(math.Round(210 * s), math.Round(50 * s))
    b:SetPos(math.Round(ScrW() - (1920 - 1579) * s), math.Round(oy + (993 - 62) * s))
    -- caché pendant une création, comme le bouton animateur
    b.Think = function(self)
        local montrer = not (ArkCreator and IsValid(ArkCreator._frame))
        if self.ArkVisible ~= montrer then self.ArkVisible = montrer self:SetVisible(montrer) end
    end
    menu.ArkEqBouton = b
end

net.Receive("Ark_Equilibrage_Statut", function()
    reconnu, ouvert = net.ReadBool(), net.ReadBool()
    PoserBouton(_G.ARK_CharacterSelectMenu)
end)

net.Receive("Ark_Equilibrage_Pret", function()
    local cid = net.ReadUInt(32)
    if not (_G.ARK_CharSelect_SelectionnerId and _G.ARK_CharSelect_SelectionnerId(cid)) then
        Toast("Sélection impossible pour l'instant")
    end
end)

-- ── Pas 3 : le niveau lance, choisi par les fleches du menu de combat ────────

EQ.Niveaux = EQ.Niveaux or {}

function EQ.Actif()
    local lp = LocalPlayer()
    return IsValid(lp) and lp:GetNWBool("Ark_PersoEquilibrage", false)
end

-- Le serveur borne et garde le niveau ; ici, l'affichage (menu de combat : tout appris, au
-- niveau choisi). Plusieurs clics rapides sur la meme technique ne partent qu'une fois.
local envoi = {}
function EQ.ChoisirNiveau(key, niveau)
    if not EQ.Actif() or not isstring(key) or #key > 96 then return end
    niveau = math.Clamp(math.floor(tonumber(niveau) or 1), 1, 63)
    EQ.Niveaux[key] = niveau
    hook.Run("Ark_JutsusUpdated")
    envoi[key] = niveau
    timer.Create("ArkEq_Niveau_Envoi", 0.25, 1, function()
        for k, n in pairs(envoi) do
            net.Start("Ark_Equilibrage_Niveau")
                net.WriteString(k)
                net.WriteUInt(n, 6)
            net.SendToServer()
        end
        envoi = {}
    end)
end

-- Entree ou sortie du personnage : les niveaux repartent au maximum, le menu se refait.
local etaitActif = false
timer.Create("ArkEq_Etat", 0.5, 0, function()
    local actif = EQ.Actif()
    if actif == etaitActif then return end
    etaitActif = actif
    EQ.Niveaux = {}
    hook.Run("Ark_JutsusUpdated")
    -- a la selection du personnage d'equilibrage : choix de la faction (19/12/2026)
    if actif then timer.Simple(1.5, function() if EQ.Actif() and EQ.OuvrirFaction then EQ.OuvrirFaction() end end) end
end)

-- ── Pas 4 : le kit (clan, Kekkei Genkai, Mangekyou, classe, grade, epee) ─────

EQ.Kit = EQ.Kit or { clan = "", kg = "", ms = "", classe = "", grade = "kage", arme = "" }

local MS_LISTE = { { "", "Aucun" }, { "itachi", "Itachi" }, { "shisui", "Shisui" }, { "sasuke", "Sasuke" },
    { "madara", "Madara" }, { "obito", "Obito" }, { "sarada", "Sarada" } }

local function Trier(t) table.sort(t, function(a, b) return a[2] < b[2] end) return t end

local function Options(champ)
    local o = {}
    if champ == "clan" then
        for k, c in pairs(ARK_CLANS or {}) do o[#o + 1] = { k, (istable(c) and c.name) or k } end
    elseif champ == "kg" then
        for k in pairs(ARK_KEKKEI_GENKAI_TREES or {}) do o[#o + 1] = { k, k } end
    elseif champ == "classe" then
        for k, c in pairs(CLASS_SKILL_TREES or {}) do o[#o + 1] = { k, (istable(c) and c.name) or k } end
    elseif champ == "arme" then
        for k, c in pairs(ArkItemConfig or {}) do
            if istable(c) and c.isSword and c.swordSWEP then o[#o + 1] = { k, c.name or k } end
        end
    elseif champ == "grade" then
        for _, g in ipairs(ARK_GRADES_ORDERED or {}) do o[#o + 1] = { g, g } end
        return o
    elseif champ == "ms" then
        return MS_LISTE
    end
    Trier(o)
    table.insert(o, 1, { "", "Aucun" })
    return o
end

local CHAMPS = { { "clan", "Clan" }, { "kg", "Kekkei Genkai" }, { "ms", "Mangekyou" },
    { "classe", "Classe" }, { "grade", "Grade" }, { "arme", "Épée (kenjutsu)" } }

function EQ.OuvrirKit()
    if not EQ.Actif() then return end
    local UI = ARK_UI
    if not (UI and UI.Frame and UI.Button) then return end
    if IsValid(EQ.FenetreKit) then EQ.FenetreKit:Remove() end
    local f = UI.Frame{ title = "KIT D'ÉQUILIBRAGE", sub = "Un clan, un Kekkei Genkai, un Mangekyou, une classe à la fois",
        w = 560, h = 610, accent = UI.VIOLET }
    EQ.FenetreKit = f
    local choix = table.Copy(EQ.Kit)
    for _, c in ipairs(CHAMPS) do
        local champ, titre = c[1], c[2]
        local l = vgui.Create("DLabel", f.Body)
        l:Dock(TOP) l:DockMargin(0, 6, 0, 2)
        l:SetFont("ArkUI_Small") l:SetText(titre) l:SizeToContentsY()
        local cb = vgui.Create("DComboBox", f.Body)
        cb:Dock(TOP) cb:SetTall(30)
        for _, opt in ipairs(Options(champ)) do
            cb:AddChoice(opt[2], opt[1], opt[1] == (choix[champ] or ""))
        end
        cb.OnSelect = function(_, _, _, valeur) choix[champ] = valeur or "" end
    end
    local b = UI.Button(f.Body, "APPLIQUER (RESPAWN SUR PLACE)", { style = "primary", onClick = function()
        EQ.Kit = choix
        net.Start("Ark_Equilibrage_Kit")
            for _, c in ipairs(CHAMPS) do net.WriteString(choix[c[1]] or "") end
        net.SendToServer()
        if IsValid(f) then f:Remove() end
    end })
    b:Dock(BOTTOM)
    -- changer d'epee sans respawn : toutes les epees du jeu, une en main a la fois
    local be = UI.Button(f.Body, "PRENDRE L'ÉPÉE CHOISIE (SANS RESPAWN)", { onClick = function()
        EQ.Kit.arme = choix.arme or ""
        net.Start("Ark_Equilibrage_Epee")
            net.WriteString(choix.arme or "")
        net.SendToServer()
    end })
    be:Dock(BOTTOM)
    be:DockMargin(0, 0, 0, 6)
    local bf = UI.Button(f.Body, "FACTION", { onClick = function()
        if IsValid(f) then f:Remove() end
        EQ.OuvrirFaction()
    end })
    bf:Dock(BOTTOM)
    bf:DockMargin(0, 0, 0, 6)
end
concommand.Add("ark_equilibrage_kit", function() EQ.OuvrirKit() end)

-- ── Faction (19/12/2026) ─────────────────────────────────────────────────────
-- Slayn : « c'est la faction qui doit décider avant tout ». Meme faction = allies, autre faction = ennemis ;
-- le serveur reverifie le personnage d'equilibrage et la faction (sv_equilibreur_kit.lua).
local function FactionsListe()
    local t, vu = {}, {}
    local cfg = ARK_VILLAGE_CONFIG and ARK_VILLAGE_CONFIG.Factions
    if istable(cfg) then
        for _, v in pairs(cfg) do
            if isstring(v) and v ~= "" and not vu[v] then vu[v] = true t[#t + 1] = v end
        end
    end
    if #t == 0 then t = { "Kiri", "Konoha", "Suna" } end
    table.sort(t)
    table.insert(t, 1, "")
    return t
end

function EQ.OuvrirFaction()
    if not EQ.Actif() then return end
    local UI = ARK_UI
    if not (UI and UI.Frame and UI.Button) then return end
    if IsValid(EQ.FenetreFaction) then EQ.FenetreFaction:Remove() end
    local liste = FactionsListe()
    local f = UI.Frame{ title = "FACTION", w = 360, h = 96 + 46 * #liste }
    EQ.FenetreFaction = f
    local actuelle = LocalPlayer():GetNWString("CharacterFaction", "")
    for _, fac in ipairs(liste) do
        local b = UI.Button(f.Body, fac == "" and "SANS FACTION" or string.upper(fac), {
            style = (fac == actuelle) and "primary" or "ghost",
            onClick = function()
                surface.PlaySound("ark_sound/ark_click.wav")
                net.Start("Ark_Equilibrage_Faction")
                    net.WriteString(fac)
                net.SendToServer()
                if IsValid(f) then f:Remove() end
            end,
        })
        b:Dock(TOP)
        b:SetTall(38)
        b:DockMargin(0, 0, 0, 8)
    end
end
concommand.Add("ark_equilibrage_faction", function() EQ.OuvrirFaction() end)

-- La touche du kit : visible au menu des touches seulement sur le personnage d'equilibrage.
local function DeclarerTouche()
    if not (ARK_KEYBINDINGS and istable(ARK_KEYBINDINGS.Binds)) then return false end
    for _, b in ipairs(ARK_KEYBINDINGS.Binds) do if b.id == "equilibrage_kit" then return true end end
    table.insert(ARK_KEYBINDINGS.Binds, {
        id = "equilibrage_kit", name = "Kit d'équilibrage", default = "f4", cmd = "ark_equilibrage_kit",
        visible = function() return EQ.Actif() end,
    })
    hook.Run("ARK_KeybindsChanged")
    return true
end
-- sans valeur de retour : un ecouteur qui renvoie true/false coupe tous les suivants (21/11/2026)
if not DeclarerTouche() then hook.Add("InitPostEntity", "ArkEq_ToucheKit", function() DeclarerTouche() end) end

-- Une demande par ouverture d'ecran (jamais en boucle) : la reponse pose le bouton.
timer.Create("ArkEq_EcranSelection", 0.3, 0, function()
    local menu = _G.ARK_CharacterSelectMenu
    if not IsValid(menu) then dernierMenu = nil return end
    if menu == dernierMenu then return end
    dernierMenu = menu
    net.Start("Ark_Equilibrage_Statut")
    net.SendToServer()
end)

