-- oink.industries
-- lua source: addons/common_computer/lua/common_computer/core/cl_intranet.lua
-- Ouvre la bibliothèque locale ou son onglet de rédaction (reports : booléen).
-- LD_Papers conserve la gestion des droits, des brouillons et des validations.
local function openPapers(frame, reports)
    local papers = rawget(_G, "LD_Papers")
    if not LDNet or not papers or not papers.Open or not LD_Docs
        or not papers.EnsureRegistered or not papers.EnsureRegistered() then
        frame:Notif("Documents", "Le service de documents est indisponible.")
        return
    end

    local tablet = papers._frame
    if IsValid(tablet) then
        tablet:MakePopup()
        tablet:MoveToFront()
        return -- Préserver une éventuelle rédaction en cours.
    end

    tablet = papers.Open()
    if not IsValid(tablet) then
        frame:Notif("Documents", "Impossible d’ouvrir les documents du site.")
    elseif reports and papers._rebuild then
        papers._rebuild("reports")
    end
end

-- Lance A.R.O.S. depuis le bureau (frame : Panel) avec ses règles d'accès.
local function openIntranet(frame)
    if not LDNet or not LD_Intranet or not LD_Intranet.Open or not LD_Intranet.CanOpen then
        frame:Notif("A.R.O.S.", "L’intranet est indisponible.")
    elseif not LD_Intranet.CanOpen() then
        frame:Notif("A.R.O.S.", "Équipez votre tablette avant d’ouvrir l’intranet.")
    elseif not LD_Intranet.IsOpen() then
        LD_Intranet.Open()
    end
end

local reports = Material("common_computer/word.png")
local documents = Material("common_computer/docbrowser.png")
local intranet = Material("ld_content/icons/aros.png", "smooth")

hook.Add("CC:DesktopCreated", "CC:Intranet", function(frame)
    frame:AddDesktopIcon("word", reports, "Rapports", 1, 0, function() openPapers(frame, true) end)
    frame:AddDesktopIcon("docbrowser", documents, "Documents", 1, 3, function() openPapers(frame, false) end)
    frame:AddDesktopIcon("aros", intranet, "A.R.O.S.", 3, 2, function() openIntranet(frame) end)
end)

hook.Add("CC:TaskbarCreated", "CC:Intranet", function(bar)
    local frame = bar:GetParent()
    bar:AddIcon("word", reports, function() openPapers(frame, true) end, 0, true)
    bar:AddIcon("docbrowser", documents, function() openPapers(frame, false) end, 0, true)
end)

