-- oink.industries
-- lua source: addons/ark_characters/lua/ark_characters/cl_characters_faction.lua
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

if not CLIENT then return end

local scale = 1
local offsetX = 0
local offsetY = 0

local ARK_FACTION_KEYS = {"konoha", "kiri", "suna", "akatsuki", "vagabond", "nukenin"}

net.Receive("ARK_SendFactionStatus", function()
    local status = {}
    for _, f in ipairs(ARK_FACTION_KEYS) do
        status[f] = net.ReadBool()
    end
    _G.ARK_ClientFactionStatus = status
    hook.Run("ARK_FactionStatusUpdated")
end)

function Ark_StartCreationWithFaction(faction)
    print("[Ark] Ark_StartCreationWithFaction called for: " .. tostring(faction))
    chat.AddText(Color(0, 255, 0), "[Ark] Lancement de la création : " .. string.upper(faction))

    if IsValid(_G.ARK_FactionMenu) then
        _G.ARK_FactionMenu:Remove()
    end
    _G.ARK_FactionMenu = nil

    LocalPlayer().ActiveCreationDraft = LocalPlayer().ActiveCreationDraft or {}
    LocalPlayer().ActiveCreationDraft.faction = faction
    LocalPlayer().ActiveCreationDraft.name = LocalPlayer().ActiveCreationDraft.name or ""
    LocalPlayer().ActiveCreationDraft.gender = LocalPlayer().ActiveCreationDraft.gender or "boy"

    net.Start("Ark_OpenCharCreation")
    net.SendToServer()
end

function Ark_OpenFactionSelector()
    -- Le nouveau createur porte son propre choix de village (etape Faction) :
    -- cet ecran intermediaire ferait choisir deux fois la meme chose.
    --
    -- Sauf pour l'ANIMATEUR : son personnage d'animation puise dans un autre
    -- pool de slots (CreateCharacter branche sur is_animation_character), et le
    -- nouveau createur ne connait pas ce drapeau. Il consommerait un vrai slot
    -- de joueur. L'animateur garde donc l'ancien parcours.
    if ArkCreator and ArkCreator.Open and not _G.ARK_CreatingAnimationChar then
        if IsValid(_G.ARK_FactionMenu) then _G.ARK_FactionMenu:Remove() end
        _G.ARK_FactionMenu = nil
        ArkCreator.Open()
        return
    end

    if IsValid(_G.ARK_CharacterSelectMenu) or IsValid(_G.ARK_CharacterCreator) or IsValid(_G.ARK_FactionMenu) then
        print("[Ark] Cannot open Faction Menu: Another menu is active.")
        return
    end

    _G.ARK_FactionMenu = vgui.Create("DFrame")
    local menu = _G.ARK_FactionMenu
    menu:SetSize(ScrW(), ScrH())
    menu:Center()
    menu:SetTitle("")
    menu:ShowCloseButton(false)
    menu:SetDraggable(false)
    menu:SetSizable(false)
    menu:SetDeleteOnClose(true)
    menu:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(menu, function(p) p:Remove() end)
    end
    menu.Paint = function(self, w, h) end

    local wRatio = ScrW() / 1920
    local hRatio = ScrH() / 1080
    scale = math.min(wRatio, hRatio)
    offsetX = (ScrW() - (1920 * scale)) / 2
    offsetY = (ScrH() - (1080 * scale)) / 2

    Ark_ShowPersistentBackground()
    menu.OnRemove = function()
        Ark_HidePersistentBackground()
    end

    local title = vgui.Create("DImage", menu)
    title:SetSize(1319 * scale, 170 * scale)
    title:SetPos(offsetX + (304 * scale), offsetY + (313 * scale))

    title:SetMaterial(Material("ark_characters_v2/factions/ark_faction_test.png", "smooth noclamp"))
    title:SetMouseInputEnabled(false)

    local imgGren = vgui.Create("DImage", menu)
    local grenW, grenH = 592 * scale, 465 * scale
    local grenX = ScrW() - ((1920 - 1328) * scale)
    local grenY = offsetY + (615 * scale)
    imgGren:SetPos(math.Round(grenX), math.Round(grenY))
    imgGren:SetSize(math.Round(grenW), math.Round(grenH))
    imgGren:SetMaterial(Material("ark_characters_v2/factions/ark_gren.png", "smooth noclamp"))
    imgGren:SetMouseInputEnabled(false)

    net.Start("ARK_RequestFactionStatus")
    net.SendToServer()

    local factions = {
        { id = "kiri",   pos = { x = 538, y = 503 }, dim = { w = 438, h = 332 }, path = "ark_characters_v2/factions/ark_kiri.png" },
        { id = "konoha", pos = { x = 963, y = 503 }, dim = { w = 420, h = 314 }, path = "ark_characters_v2/factions/ark_konoha.png" }
    }

    for _, f in ipairs(factions) do

        local factionOpen = not (_G.ARK_ClientFactionStatus and _G.ARK_ClientFactionStatus[f.id] == false)

        local btn = vgui.Create("DButton", menu)
        btn:SetSize(f.dim.w * scale, f.dim.h * scale)
        btn:SetPos(offsetX + (f.pos.x * scale), offsetY + (f.pos.y * scale))
        btn:SetText("")

        local mat = Material(f.path, "smooth noclamp")
        btn.Paint = function(self, w, h)
            if not factionOpen then

                surface.SetDrawColor(80, 80, 80, 200)
                surface.SetMaterial(mat)
                surface.DrawTexturedRect(0, 0, w, h)
                draw.RoundedBox(6, 0, 0, w, h, Color(0, 0, 0, 140))
                draw.SimpleText("FERMÉ", "ArkStaff_Title", w / 2, h / 2, Color(220, 60, 60, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                surface.SetDrawColor(255, 255, 255)
                surface.SetMaterial(mat)
                if self:IsHovered() then
                    local hw, hh = w * 1.05, h * 1.05
                    surface.DrawTexturedRect((w - hw)/2, (h - hh)/2, hw, hh)
                else
                    surface.DrawTexturedRect(0, 0, w, h)
                end
            end
        end

        btn.OnCursorEntered = function()
            if factionOpen then
                LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
            end
        end

        btn.DoClick = function()
            if not factionOpen then return end
            LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)
            Ark_StartCreationWithFaction(f.id)
        end

        btn.Think = function(self)
            local newOpen = not (_G.ARK_ClientFactionStatus and _G.ARK_ClientFactionStatus[f.id] == false)
            if newOpen ~= factionOpen then
                factionOpen = newOpen
            end
        end
    end

    local dimBack = SELECT_UI_DIMENSIONS.BTN_BACK
    local posBack = SELECT_UI_POSITIONS.BTN_BACK
    local btnBack = vgui.Create("DButton", menu)
    btnBack:SetSize(math.Round(dimBack.w * scale), math.Round(dimBack.h * scale))
    btnBack:SetPos(math.Round(posBack.x * scale), math.Round(offsetY + (posBack.y * scale)))
    btnBack:SetText("")
    local matBack = Material(SELECT_UI_PATHS.BTN_BACK, "smooth noclamp")
    btnBack.OnCursorEntered = function()
        LocalPlayer():EmitSound("ark_sound/ark_hover.wav", 60, 100)
    end
    btnBack.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(matBack)
        surface.DrawTexturedRect(0, 0, w, h)
    end
    btnBack.DoClick = function()
        LocalPlayer():EmitSound("ark_sound/ark_click.wav", 80, 100)

        if IsValid(menu) then menu:Remove() end
        _G.ARK_FactionMenu = nil

        if ARK_CreatingAnimationChar then
             ARK_CreatingAnimationChar = false
             _G.ARK_REOPEN_ANIMATOR = false
             ARK_OpenAnimatorCharacterSelect()
        else
             net.Start("Ark_RequestCharacters")
             net.SendToServer()
        end
    end
end

-- refresh

-- refresh

-- refresh

-- refresh

