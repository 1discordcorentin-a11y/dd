-- oink.industries
-- lua source: addons/lbdh_menu_c/lua/lbdh_menu_c/cl_actions.lua
--[[ Menu C : ce que contiennent les tuiles, les liens et les actions, et ce qu'elles appellent.
     Tout est relu à l'ouverture : un addon absent = entrée cachée, sans erreur. ]]

local M = LBDH_MenuC

local function Grade()
    local p = LocalPlayer()
    return IsValid(p) and p:GetUserGroup() or "user"
end
M.Grade = Grade

-- Commande console déclarée en Lua côté client ?
local function CommandeClient(nom)
    local t = concommand.GetTable()
    return istable(t) and t[nom] ~= nil
end
M.CommandeClient = CommandeClient

-- Appel protégé : une erreur d'un autre addon ne casse pas le menu.
function M.Appeler(fn, ...)
    if not isfunction(fn) then return end
    local ok, err = pcall(fn, ...)
    if not ok then ErrorNoHalt("[Menu C] " .. tostring(err) .. "\n") end
end
local Appeler = M.Appeler

--[[ improved_admin_system : on reprend ses entrées (ContextMenu_TblFunc), repérées par leur icône. ]]

local function CategorieIPR(cat)
    local I = Improved_Admin_System
    local T = I and I.ContextMenu_TblFunc
    local c = istable(T) and T[cat]
    if not istable(c) then return nil end
    -- même test que context.lua : tbl.Group[GetUserGroup()]
    if istable(c.Group) and not c.Group[Grade()] then return nil end
    return c
end

function M.EntreeIPR(cat, ico)
    local c = CategorieIPR(cat)
    if not c then return nil end
    local cible = "icon16/" .. ico .. ".png"
    for _, e in ipairs(c) do
        if istable(e) and e.Icon == cible then return e end
    end
end

local function EntreeVisible(e)
    if not istable(e) then return false end
    if isfunction(e.CallbackFunc) then
        local ok, r = pcall(e.CallbackFunc, LocalPlayer())
        if not ok or not r then return false end
    end
    return true
end

-- Même ordre que context.lua:174-182 : Func, sinon montant (Complement), sinon commande.
local function Executer(e)
    if isfunction(e.Func) then
        Appeler(e.Func)
    elseif e.Complement ~= nil then
        if M.DemanderMontant then M.DemanderMontant(e.Complement and true or false) end
    elseif isstring(e.cmd) then
        LocalPlayer():ConCommand(e.cmd)
    end
end
M.ExecuterIPR = Executer

function M.EstStaffGrade()
    local I = Improved_Admin_System
    local gp = I and I.GeneralPermission
    return istable(gp) and gp[Grade()] ~= nil
end

function M.EnModeAdmin()
    local p = LocalPlayer()
    if not IsValid(p) or not p.AdminStatus then return false end
    local ok, r = pcall(p.AdminStatus, p)
    return ok and r and true or false
end

--[[ Actions rapides (grille 2 x 2 sous la carte du joueur) ]]

function M.Actions()
    local L = {}
    local function Ajout(ico, def)
        local e = M.EntreeIPR(1, ico)
        if not EntreeVisible(e) then return end
        def.Func = function() Executer(e) end
        L[#L + 1] = def
    end
    Ajout("monitor", { id = "drop", ico = "hand-arrow-down", label = "Jeter l'arme", aide = "Jeter l'arme en main (/drop)" })
    Ajout("money_add", { id = "give", ico = "hand-coins", label = "Donner argent", aide = "Au joueur visé" })
    Ajout("money_delete", { id = "dropmoney", ico = "money-wavy", label = "Jeter argent" })
    Ajout("shield", { id = "ticket", ico = "lifebuoy", label = "Ticket staff", aide = "Ouvrir un ticket au staff" })
    return L
end

--[[ Section Staff : nil pour un joueur normal. ]]

function M.Staff()
    if not M.EstStaffGrade() then return nil end
    if not CategorieIPR(2) then return nil end
    local s = { admin = M.EntreeIPR(2, "eye"), rp = M.EntreeIPR(2, "house"), lignes = {} }
    local function Ajout(ico, def)
        local e = M.EntreeIPR(2, ico)
        if not EntreeVisible(e) then return end
        def.Func = function() Executer(e) end
        s.lignes[#s.lignes + 1] = def
    end
    Ajout("page_white_code", { id = "logs", ico = "scroll", label = "Logs" })
    Ajout("bell", { id = "warns", ico = "warning", label = "Warns" })
    Ajout("money", { id = "remb", ico = "arrow-counter-clockwise", label = "Remboursement" })
    Ajout("chart_organisation", { id = "cmd", ico = "terminal", label = "Commandes générales" })
    Ajout("cut_red", { id = "demenotter", ico = "lock-open", label = "Me démenotter" })
    if not (s.admin or s.rp) and #s.lignes == 0 then return nil end
    return s
end

-- Bascule Mode RP / Mode admin (mêmes Func que l'addon : elles vérifient l'état elles-mêmes).
function M.Basculer(staff, versAdmin)
    if not staff then return end
    if versAdmin == M.EnModeAdmin() then return end
    local e = versAdmin and staff.admin or staff.rp
    if e then Executer(e) end
end

--[[ Tuiles ]]

function M.Tuiles()
    local serveur, reglages = {}, {}
    local function Ajout(t, def) t[#t + 1] = def end

    if WW2Squads then
        Ajout(serveur, { id = "escouade", label = "Escouade", ico = "users-three", action = function()
            if CommandeClient("ww2_escouade_menu") then RunConsoleCommand("ww2_escouade_menu")
            elseif isfunction(WW2Squads.OpenMenu) then WW2Squads.OpenMenu() end
        end })
    end
    if CommandeClient("lbdh_specialites") then
        Ajout(serveur, { id = "spec", label = "Spécialités", ico = "trophy", action = function() RunConsoleCommand("lbdh_specialites") end })
    end
    if LBDH_Accueil and isfunction(LBDH_Accueil.OuvrirGuide) then
        Ajout(serveur, { id = "guide", label = "Guide", ico = "compass", action = function() LBDH_Accueil.OuvrirGuide() end })
    end
    if LBDH_Caisses then
        -- le serveur renvoie le solde puis ouvre le menu des caisses (points boutique)
        Ajout(serveur, { id = "points", label = "Points", ico = "coins", action = function() RunConsoleCommand("lbdh_caisses") end })
    end
    if LDT_Closetter and util.NetworkStringToID("LDT_Closetter.CanOpenClosetFromAnwhere") ~= 0 then
        Ajout(serveur, { id = "tenue", label = "Tenue", ico = "coat-hanger", action = function()
            net.Start("LDT_Closetter.CanOpenClosetFromAnwhere")
            net.SendToServer()
        end })
    end

    if Grade() == "superadmin" and Limule and Limule.UI and isfunction(Limule.UI.OpenMenu) then
        Ajout(reglages, { id = "limule", label = "LimuleLib", ico = "cube", action = function() Limule.UI.OpenMenu() end })
    end
    -- Perma Props : le serveur vérifie le droit « Menu » (admin et superadmin par défaut).
    if util.NetworkStringToID("pp_info_send") ~= 0 and LocalPlayer():IsAdmin() then
        Ajout(reglages, { id = "permaprops", label = "Perma Props", ico = "push-pin", action = function()
            RunConsoleCommand("-menu_context")
            RunConsoleCommand("pp_cfg_open")
        end })
    end
    -- 12/11 : les sons des points de capture quittent la carte M (sa place va aux escouades du camp).
    if GetConVar("lbdh_capture_sons") and Limule and Limule.UI then
        Ajout(reglages, { id = "sons_capture", label = "Sons de la capture", ico = "speaker-high", action = function()
            RunConsoleCommand("-menu_context")
            M.SonsCapture()
        end })
    end
    -- 18/12 : un seul curseur pour le son des véhicules et des chars (lbdh_gred_patch/lua/autorun/lbdh_volume_vehicules.lua)
    if GetConVar("lbdh_vehicules_volume") and Limule and Limule.UI then
        Ajout(reglages, { id = "son_vehicules", label = "Son des véhicules", ico = "jeep", action = function()
            RunConsoleCommand("-menu_context")
            M.SonVehicules()
        end })
    end
    if gred and isfunction(gred.OpenOptions) then
        Ajout(reglages, { id = "gred", label = "Gredwitch", ico = "crosshair", action = function() gred.OpenOptions() end })
    end
    if THIRDPERSON and CommandeClient("thirdperson_menu") then
        Ajout(reglages, { id = "3p", label = "3e personne", ico = "video-camera", action = function()
            RunConsoleCommand("-menu_context")
            RunConsoleCommand("thirdperson_menu")
        end })
    end
    if esclib and CommandeClient("esettings") then
        Ajout(reglages, { id = "esettings", label = "ESettings", ico = "sliders-horizontal", action = function() RunConsoleCommand("esettings") end })
    end
    if RCD and istable(RCD.AdminRank) and RCD.AdminRank[Grade()] and (isfunction(RCD.ParcGestionDemander) or isfunction(RCD.Settings)) then
        Ajout(reglages, { id = "rcd", label = "Concessionnaire", ico = "garage", action = function()
            if isfunction(RCD.ParcGestionDemander) then RCD.ParcGestionDemander() else RCD.Settings() end
        end })
    end

    -- Réglages : une seule tuile qui ouvre le volet
    if #reglages > 0 then
        Ajout(serveur, { id = "reglages", label = "Réglages", ico = "gear-six", volet = true,
            action = function() M.BasculerVolet() end })
    end
    return serveur, reglages
end

--[[ Liens ]]

function M.Liens()
    local ply = LocalPlayer()
    local A = LBDH_Accueil
    local camp, enService = nil, false
    if A and isfunction(A.Camp) then
        local ok, r = pcall(A.Camp, ply)
        if ok then camp = r end
    end
    if A and isfunction(A.EstStaffEnService) then
        local ok, r = pcall(A.EstStaffEnService, ply)
        enService = ok and r == true
    end
    local staff = M.EstStaffGrade() or enService
    local L = {}
    for _, l in ipairs(M.Config.Liens) do
        if not l.camp or staff or camp == nil or camp == l.camp then L[#L + 1] = l end
    end
    return L
end

--[[ Carte du joueur ]]

function M.DonneesJoueur()
    local ply = LocalPlayer()
    local job = RPExtraTeams and RPExtraTeams[ply:Team()] or nil

    local poste = ply.getDarkRPVar and ply:getDarkRPVar("job") or nil
    if not isstring(poste) or poste == "" then poste = team.GetName(ply:Team()) or "" end

    local reg = job and job.regiment
    local F4 = LBDH and LBDH.F4
    if reg and F4 and isfunction(F4.RegimentDisplayName) then
        local ok, r = pcall(F4.RegimentDisplayName, reg)
        if ok then reg = r end
    end
    if not isstring(reg) or reg == "" then reg = job and job.category end
    local role = poste
    if isstring(reg) and reg ~= "" and reg ~= poste then role = poste ~= "" and (poste .. " · " .. reg) or reg end

    local solde, unite
    local moi = LBDH_Caisses and LBDH_Caisses.Moi
    if istable(moi) and moi.recu and tonumber(moi.points) then
        solde, unite = M.Milliers(moi.points), "pts"
    else
        local argent = ply.getDarkRPVar and tonumber(ply:getDarkRPVar("money")) or nil
        if argent then
            solde = M.Milliers(argent)
            local cfg = GAMEMODE and GAMEMODE.Config
            unite = cfg and isstring(cfg.currency) and cfg.currency or "$"
        end
    end

    return { nom = ply:Nick(), role = role, poste = poste, regiment = (isstring(reg) and reg ~= poste) and reg or nil,
        solde = solde, unite = unite }
end

--[[ Sons des points de capture (12/11, venus de la carte M) : interrupteur et volume, convars de lbdh_capture. ]]
function M.SonsCapture()
    local UI = Limule.UI
    local cvSons, cvVolume = GetConVar("lbdh_capture_sons"), GetConVar("lbdh_capture_volume")
    if not (cvSons and cvVolume) then return end
    UI.OpenDialog({ title = "Sons de la capture", desc = "Captures, pertes et secteurs de votre camp.", width = 460, build = function(body)
        local surf = vgui.Create("LimuleUISurface", body)
        surf:Dock(TOP)
        local tg = vgui.Create("LimuleUIToggle")
        tg:SetValue(cvSons:GetBool(), true)
        local sl = vgui.Create("LimuleUISlider")
        sl:SetSize(UI.S(200), UI.S(34))
        sl:SetMinMax(0, 1)
        sl:SetDecimals(2)
        sl:SetFormat(function(v) return math.Round(v * 100) .. " %" end)
        sl:SetValue(cvVolume:GetFloat())
        local function Etat(on) sl:SetAlpha(on and 255 or 110) sl:SetMouseInputEnabled(on) end
        Etat(cvSons:GetBool())
        tg.OnChange = function(_, v) RunConsoleCommand("lbdh_capture_sons", v and "1" or "0") Etat(v) end
        sl.OnChange = function(_, v) RunConsoleCommand("lbdh_capture_volume", tostring(v)) end
        UI.Row(surf, "Sons des points de capture", nil, tg)
        UI.Row(surf, "Volume", nil, sl)
    end })
end

--[[ Son des véhicules et des chars (18/12) : un seul curseur, convar lbdh_vehicules_volume de lbdh_gred_patch.
     Moteurs, chenilles, cabine, démarrage et voix d'équipage ; pas les tirs ni les explosions. ]]
function M.SonVehicules()
    local UI = Limule.UI
    local cv = GetConVar("lbdh_vehicules_volume")
    if not cv then return end
    UI.OpenDialog({ title = "Son des véhicules", desc = "Moteurs, chenilles, cabine et voix d'équipage des véhicules et des chars.", width = 460, build = function(body)
        local surf = vgui.Create("LimuleUISurface", body)
        surf:Dock(TOP)
        local sl = vgui.Create("LimuleUISlider")
        sl:SetSize(UI.S(200), UI.S(34))
        sl:SetMinMax(0, 1)
        sl:SetDecimals(2)
        sl:SetFormat(function(v) return math.Round(v * 100) .. " %" end)
        sl:SetValue(cv:GetFloat())
        sl.OnChange = function(_, v) RunConsoleCommand("lbdh_vehicules_volume", tostring(v)) end
        UI.Row(surf, "Volume", nil, sl)
    end })
end

