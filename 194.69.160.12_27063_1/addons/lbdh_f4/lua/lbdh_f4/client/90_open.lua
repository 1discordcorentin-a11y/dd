-- oink.industries
-- lua source: addons/lbdh_f4/lua/lbdh_f4/client/90_open.lua
--[[ Ouverture du menu : touche F4 (hook ShowSpare2), commande lbdh_f4, Échap pour fermer.
     Le menu F4 de DarkRP n'est neutralisé QUE si le nôtre est prêt : ce fichier est le dernier chargé, et l'addon
     s'arrête au premier fichier qui plante. Si la fenêtre manque, DarkRP garde la main et la console le dit. ]]--

local A = Limule.GetAddon("lbdh_f4")
local F4 = LBDH.F4

local FRAME = "LBDH_F4Frame"
-- La fenêtre et chacun de ses écrans : s'il en manque un, c'est qu'un fichier a planté avant.
local CLASSES = { FRAME, "LBDH_F4Sides", "LBDH_F4Regiments", "LBDH_F4Jobs", "LBDH_F4Entities" }

local function missingClass()
    for _, class in ipairs(CLASSES) do
        if vgui.GetControlTable(class) == nil then return class end
    end
    return nil
end

local function frameReady()
    return missingClass() == nil
end

local function disableDarkRPMenu()
    if not DarkRP or DarkRP.LBDH_F4Disabled or not frameReady() then return end
    DarkRP.openF4Menu = function() end
    DarkRP.LBDH_F4Disabled = true
end

disableDarkRPMenu()
hook.Add("OnGamemodeLoaded", "LBDH.F4.DisableDarkRPMenu", disableDarkRPMenu)
Limule.OnGameReady(disableDarkRPMenu)

function F4.IsOpen()
    return IsValid(F4.Frame)
end

function F4.Close()
    if IsValid(F4.Frame) then
        if F4.Frame.CloseMenu then F4.Frame:CloseMenu() else F4.Frame:Remove() end
    end
    F4.Frame = nil
end

function F4.Open()
    if not F4.Ready or not frameReady() then
        F4.Warn("Le menu n'est pas prêt (%s absent) : le F4 de DarkRP reste en place.", missingClass() or "chargement")
        return false
    end

    if IsValid(F4.Frame) then
        F4.Close()
        return false
    end

    disableDarkRPMenu()

    -- Les listes sont reconstruites à l'ouverture : un job ajouté ou un effectif changé est pris en compte. Le
    -- catalogue est redemandé (au plus une fois toutes les 15 s) pour suivre les emplacements d'événement.
    F4.InvalidateData()
    F4.RequestJobSync()

    if F4.GetData().jobCount == 0 then
        F4.Notify("Les postes ne sont pas encore chargés. Réessaie dans un instant.", true)
        return false
    end

    F4.PlayOpen()
    F4.Frame = vgui.Create(FRAME)
    return true
end

hook.Add("ShowSpare2", "LBDH.F4.Open", function()
    if not frameReady() then return end
    F4.Open()
    return true
end)

-- Échap ferme le menu sans ouvrir celui de GMod.
hook.Add("OnPauseMenuShow", "LBDH.F4.Close", function()
    if not F4.IsOpen() then return end
    F4.Close()
    return false
end)

concommand.Add("lbdh_f4", function() F4.Open() end)

concommand.Add("lbdh_f4_diag", function()
    local function state(value) return value and "OUI" or "NON" end
    local data = F4.GetData()

    print("========== [LBDH F4] Diagnostic ==========")
    print("Version du menu       : " .. tostring(F4.Version) .. " (LimuleLib " .. tostring(Limule.Version) .. ")")
    print("Menu prêt             : " .. state(F4.Ready and frameReady()))
    print("F4 de DarkRP coupé    : " .. state(DarkRP and DarkRP.LBDH_F4Disabled))
    print("Catalogue reçu        : " .. state(F4.CatalogReceived))
    print("Postes connus         : " .. tostring(data.jobCount))
    print("Accès staff           : " .. state(F4.IsStaff()))
    print("lbdh_specialites      : " .. state(LBDH_SPEC ~= nil))
    print("limule_kits           : " .. state(F4.KitConfig() ~= nil))
    print("Whitelist GAS         : " .. state(GAS and GAS.JobWhitelist ~= nil))
    print("lbdh_caisses          : " .. state(LBDH_Caisses ~= nil))
    print("Outil d'emplacement   : " .. state(gred and gred.EmplacementTool ~= nil))

    for _, sideID in ipairs(F4.Config.SideOrder) do
        local side = data.sides[sideID]

        if side then
            print(string.format("  %-4s %d régiment(s), %d poste(s), %d en ligne",
                sideID, #side.regimentOrder, side.jobCount, side.playerCount))

            for _, regiment in ipairs(side.regimentOrder) do
                local count = #regiment.jobs + #regiment.roles + #regiment.squad + #regiment.others
                for _, group in ipairs(regiment.groupOrder) do count = count + #group.jobs end
                print(string.format("      %-46s %2d poste(s)", regiment.display, count))
            end
        end
    end

    local civil = #data.civil
    for _, group in ipairs(data.civilGroupOrder) do civil = civil + #group.jobs end

    print("  Civils : " .. civil .. " (dont " .. #data.civilGroupOrder .. " groupe(s))"
        .. "  ·  Événements actifs : " .. #data.event .. "  ·  Staff : " .. #data.staff)
    print("==========================================")
end)

F4.Ready = true
A.log.debug("client prêt")

