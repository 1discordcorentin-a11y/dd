-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_yamanaka_telepathie.lua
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

-- Télépathie Yamanaka : état du réseau côté client, et sélection des esprits.
--
-- L'affichage vit dans le cadre d'escouade du HUD (« Lien télépathique »,
-- vie de chaque esprit, résistance à côté du titre) : ce fichier ne dessine
-- plus rien, il tient l'état et la fenêtre de sélection.
-- ───────────────────────────────────────────────────────────────

if not CLIENT then return end

local COL_DIM    = Color(205, 195, 225)

local COL_BG     = Color(28, 28, 34, 250)
local COL_HEADER = Color(38, 38, 46)
local COL_PANEL  = Color(22, 22, 27)
local COL_BORDER = Color(58, 58, 68)
local COL_ACCENT = Color(150, 120, 220)
local COL_ACC_H  = Color(172, 142, 240)
local COL_RED    = Color(190, 70, 70)
local COL_RED_H  = Color(215, 88, 88)
local COL_UI_TXT = Color(232, 232, 238)

-- Etat courant du reseau, tel que le serveur le decrit.
-- members : { { ply = Entity, name = string } } — l'entite sert au menu des
-- escouades pour poser un curseur de volume par personne.
_G.ARK_TELEPATHIE_STATE = _G.ARK_TELEPATHIE_STATE
    or { active = false, names = {}, members = {}, resist = 0, isCaster = false, caster = nil }
local State = _G.ARK_TELEPATHIE_STATE

local function CreateFonts()
    local s = math.min(ScrW() / 1920, ScrH() / 1080)
    surface.CreateFont("ArkTelepathie_Title", {
        font = "FOT-Reggae Std B", size = math.floor(26 * s), weight = 700, antialias = true,
    })
    surface.CreateFont("ArkTelepathie_Name", {
        font = "FOT-Reggae Std B", size = math.floor(24 * s), weight = 500, antialias = true,
    })
    surface.CreateFont("ArkTelepathie_Small", {
        font = "FOT-Reggae Std B", size = math.floor(17 * s), weight = 500, antialias = true,
    })
end
CreateFonts()
hook.Add("OnScreenSizeChanged", "ARK_Telepathie_Fonts", CreateFonts)

-- ── Affichage ──────────────────────────────────────────────────────────────
--
--  PLUS RIEN ICI. Le bloc « Vous communiquez avec : » doublait le cadre
--  d'escouade du HUD, qui affiche deja « Lien telepathique » et les esprits
--  relies (cl_hud_liaisons.lua). Slayn l'a retire le 12 septembre : la vie de
--  chaque esprit s'affiche dans ce cadre, et la resistance partagee monte a
--  cote du titre « Escouade ». `State` reste la source : c'est lui que le
--  cadre lit.

-- ── Reception ──────────────────────────────────────────────────────────────

net.Receive("ARK_Telepathie_Sync", function()
    if not net.ReadBool() then
        State.active   = false
        State.names    = {}
        State.members  = {}
        State.resist   = 0
        State.isCaster = false
        State.caster   = nil
        return
    end

    local caster = net.ReadEntity()
    local resist = net.ReadUInt(8)

    local members = {}
    local n = net.ReadUInt(8)
    for _ = 1, n do
        -- Lus dans deux variables : l'ordre d'evaluation des arguments n'est
        -- pas garanti en Lua, et le flux avance a chaque lecture.
        local p  = net.ReadEntity()
        local nm = net.ReadString()
        members[#members + 1] = { ply = IsValid(p) and p or nil, name = nm }
    end

    local lp        = LocalPlayer()
    local wasActive = State.active
    local wasCaster = State.isCaster

    State.active   = true
    State.resist   = resist
    State.caster   = IsValid(caster) and caster or nil
    State.isCaster = IsValid(caster) and IsValid(lp) and caster == lp
    State.members  = members

    -- On ne se liste pas soi-meme : l'ecran dit avec QUI on communique.
    State.names = {}
    for _, m in ipairs(members) do
        if m.ply ~= lp then State.names[#State.names + 1] = m.name end
    end

    -- La fenetre de selection, si elle est ouverte, redemande la liste : elle
    -- vient d'etre invalidee par ce changement d'effectif (quelqu'un a ete
    -- relie ou delie, et il change donc de colonne).
    if ARK_TELEPATHIE_RefreshPicker then ARK_TELEPATHIE_RefreshPicker() end

    -- Le reseau vient de s'ouvrir et c'est le notre : on propose tout de suite
    -- de choisir les esprits, sinon le lanceur se retrouve seul dans son propre
    -- reseau sans savoir comment y ajouter quelqu'un.
    if State.isCaster and not (wasActive and wasCaster) then
        timer.Simple(0.1, function()
            if State.isCaster then ARK_TELEPATHIE_OpenPicker() end
        end)
    end
end)

-- (Plus de fenetre d'invitation : le lien telepathique s'impose, la cible est
-- reliee d'office et le voit dans le cadre d'escouade du HUD.)

-- Rouvrir le menu sur ordre du serveur (re-lancement de la technique).
--
-- Ce receveur avait ete EMPORTE par la suppression du circuit d'invitation :
-- la decoupe du bloc voisin l'avait avale, et relancer la technique ne
-- rouvrait plus jamais le menu. L'ordre du serveur FAIT FOI : il n'envoie ce
-- message qu'au lanceur d'un reseau ouvert, on aligne l'etat local dessus au
-- lieu de le soupconner.
net.Receive("ARK_Telepathie_OpenMenu", function()
    State.active   = true
    State.isCaster = true
    ARK_TELEPATHIE_OpenPicker()
end)

-- ── Selection des esprits ──────────────────────────────────────────────────

local picker = nil

-- Passerelle vers la fenetre ouverte, s'il y en a une. Remise a jour a chaque
-- ouverture, ignoree quand la fenetre est fermee.
local _ApplyRoster = nil

net.Receive("ARK_Telepathie_Roster", function()
    local maxN = net.ReadUInt(8)
    local list = {}
    local n = net.ReadUInt(8)
    for _ = 1, n do
        local p  = net.ReadEntity()
        local nm = net.ReadString()
        if IsValid(p) then list[#list + 1] = { ply = p, name = nm } end
    end
    if IsValid(picker) and _ApplyRoster then _ApplyRoster(list, maxN) end
end)

local function MakeButton(parent, text, base, hover)
    local b = vgui.Create("DButton", parent)
    b:SetText(""); b:SetCursor("hand")
    b.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and hover or base)
        draw.SimpleText(text, "DermaDefaultBold", w / 2, h / 2, COL_UI_TXT,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    return b
end

function ARK_TELEPATHIE_OpenPicker()
    if IsValid(picker) then picker:Remove() end

    picker = vgui.Create("DFrame")
    picker:SetSize(460, 520)
    picker:Center()
    picker:SetTitle("")
    picker:ShowCloseButton(false)
    picker:MakePopup()
    picker.Paint = function(_, w, h)
        draw.RoundedBox(10, 0, 0, w, h, COL_BG)
        draw.RoundedBoxEx(10, 0, 0, w, 38, COL_HEADER, true, true, false, false)
        draw.SimpleText("TÉLÉPATHIE — RELIER UN ESPRIT", "DermaLarge", 14, 19,
            COL_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(COL_BORDER)
        surface.DrawLine(0, 38, w, 38)
    end

    local close = MakeButton(picker, "X", COL_HEADER, Color(190, 70, 70))
    close:SetSize(28, 28); close:SetPos(460 - 36, 5)
    close.DoClick = function() picker:Remove() end

    local search = vgui.Create("DTextEntry", picker)
    search:SetPos(14, 48); search:SetSize(432, 28)
    search:SetPlaceholderText("Rechercher un nom...")

    local list = vgui.Create("DScrollPanel", picker)
    list:SetPos(14, 84); list:SetSize(432, 380)

    local info = vgui.Create("DLabel", picker)
    info:SetPos(14, 472); info:SetSize(240, 18)
    info:SetFont("DermaDefault"); info:SetTextColor(COL_DIM)

    -- Fin du lien : c'est ici et nulle part ailleurs. Relancer la technique
    -- rouvre ce menu, ce n'est plus un interrupteur qui coupe tout d'un coup.
    local endBtn = MakeButton(picker, "TERMINER LA TÉLÉPATHIE", COL_RED, COL_RED_H)
    endBtn:SetSize(190, 30)
    endBtn:SetPos(256, 468)
    endBtn.DoClick = function()
        Derma_Query("Rompre le lien avec tous les esprits reliés ?", "TÉLÉPATHIE",
            "TERMINER", function()
                net.Start("ARK_Telepathie_Close") net.SendToServer()
                if IsValid(picker) then picker:Remove() end
            end,
            "ANNULER")
    end

    local roster, maxMembers = {}, 6

    local function AddRow(label, name, btnText, btnCol, btnHover, onClick)
        local row = list:Add("DPanel")
        row:Dock(TOP); row:SetTall(38); row:DockMargin(0, 0, 4, 4)
        row.Paint = function(_, w, h)
            draw.RoundedBox(6, 0, 0, w, h, COL_PANEL)
            draw.SimpleText(name, "DermaDefaultBold", 12, h / 2, COL_UI_TXT,
                TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            if label then
                draw.SimpleText(label, "DermaDefault", 12, h / 2 + 11, COL_DIM,
                    TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end
        end

        local btn = MakeButton(row, btnText, btnCol, btnHover)
        btn:SetSize(110, 26)
        row.PerformLayout = function(_, w, h) btn:SetPos(w - 118, (h - 26) / 2) end
        btn.DoClick = function()
            onClick()
            if IsValid(row) then row:Remove() end
        end
        return row
    end

    local function Rebuild()
        if not IsValid(list) then return end
        list:Clear()

        local filter = string.lower(IsValid(search) and search:GetValue() or "")
        local lp = LocalPlayer()

        -- Les esprits DEJA relies en premier : c'est aussi d'ici qu'on en
        -- retire, le menu servant autant a delier qu'a relier.
        for _, m in ipairs(State.members or {}) do
            if IsValid(m.ply) and m.ply ~= lp then
                if filter == "" or string.find(string.lower(m.name), filter, 1, true) then
                    AddRow("relié", m.name, "DÉLIER", COL_RED, COL_RED_H, function()
                        net.Start("ARK_Telepathie_Connect")
                            net.WriteEntity(m.ply)
                        net.SendToServer()
                    end)
                end
            end
        end

        for _, e in ipairs(roster) do
            if filter ~= "" and not string.find(string.lower(e.name), filter, 1, true) then
                continue
            end

            -- Le serveur decide : meme village = lien immediat, sinon il
            -- demande son accord a la personne. La ligne disparait pour ne pas
            -- etre relancee en boucle en attendant la reponse.
            AddRow(nil, e.name, "RELIER", COL_ACCENT, COL_ACC_H, function()
                net.Start("ARK_Telepathie_Connect")
                    net.WriteEntity(e.ply)
                net.SendToServer()
            end)
        end

        info:SetText(string.format("Reliés : %d / %d", #State.names + 1, maxMembers))
    end

    search.OnChange = function() Rebuild() end

    -- Le receveur reseau vit au niveau du fichier (plus bas) : l'enregistrer
    -- ici le reposerait a chaque ouverture, et les anciennes fenetres
    -- laisseraient des fermetures mortes derriere elles.
    _ApplyRoster = function(list, maxN)
        roster, maxMembers = list, maxN
        Rebuild()
    end

    -- Point d'entree pour le rafraichissement demande par la synchronisation.
    ARK_TELEPATHIE_RefreshPicker = function()
        if not IsValid(picker) then return end
        net.Start("ARK_Telepathie_Roster") net.SendToServer()
    end

    picker.OnRemove = function() ARK_TELEPATHIE_RefreshPicker = nil end

    net.Start("ARK_Telepathie_Roster") net.SendToServer()
end

-- Reservee au lanceur : un relie ne choisit ni les autres, ni de partir. Le
-- lien se subit, c'est le principe de la technique.
concommand.Add("ark_telepathie", function()
    if State.active and State.isCaster then ARK_TELEPATHIE_OpenPicker() end
end)

