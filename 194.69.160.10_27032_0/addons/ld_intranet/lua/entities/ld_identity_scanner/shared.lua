-- oink.industries
-- lua source: addons/ld_intranet/lua/entities/ld_identity_scanner/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Scanner biométrique"
ENT.Author = "Raven / LockDown"
ENT.Category = "LockDown - A.R.O.S."
ENT.Spawnable = true
ENT.AdminOnly = true

ENT.ScanDuration = 60

-- Réplique uniquement l'échéance de l'analyse pour l'affichage du scanner.
function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "ScanEnd")
end

-- Indique si le budget Recherche permet d'utiliser le scanner.
function ENT:HasResearchBudget()
    return LD_Intranet.GetBudgetPct("rech") >= LD_Intranet.ScannerBudgetThreshold
end

