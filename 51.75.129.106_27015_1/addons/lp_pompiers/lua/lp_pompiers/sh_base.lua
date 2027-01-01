-- oink.industries
-- lua source: addons/lp_pompiers/lua/lp_pompiers/sh_base.lua
--[[-------------------------------------------------------------------------
    lp_pompiers : fonctions communes (partagé)
    NW2 posés par le serveur sur un pompier en service :
      LPPom_Grade (nom, « · Médecin » ajouté pour un médecin), LPPom_Court, LPPom_GradeNum, LPPom_Branche (toujours « sp »),
      LPPom_Medecin (spécialité médecin, 1.2.0),
      LPPom_Matricule, LPPom_Temps (secondes de service)
---------------------------------------------------------------------------]]
local cfg = LPPompiers.Config

-- 1.1.0 : les volontaires comptent comme pompiers (service), sans fiche ni grade
function LPPompiers.EstVolontaire(ply)
    return IsValid(ply) and ply:IsPlayer() and (cfg.Volontaires or {})[team.GetName(ply:Team())] == true
end
function LPPompiers.EstPompier(ply)
    if not (IsValid(ply) and ply:IsPlayer()) then return false end
    local n = team.GetName(ply:Team())
    return cfg.Metiers[n] == true or (cfg.Volontaires or {})[n] == true
end
-- en service et vivant
function LPPompiers.EnService(ply)
    return LPPompiers.EstPompier(ply) and ply:Alive()
end

function LPPompiers.GradeDef(branche, n)
    local l = cfg.Grades[branche]
    return l and l[n] or nil
end

-- grade d'une fiche { grade, med }.
-- 1.2.0 (06/12, demande du chef pompier) : médecin = SPÉCIALITÉ, plus une branche de grades à part.
-- Un médecin garde son grade de sapeur-pompier (promotions, droits, insigne) ; « med » n'est plus qu'un drapeau (> 0).
function LPPompiers.Actif(f)
    return "sp", f.grade or 1
end
function LPPompiers.EstMedecin(f) return (f and f.med or 0) > 0 end

function LPPompiers.Rang(f)
    local b, n = LPPompiers.Actif(f)
    local d = LPPompiers.GradeDef(b, n)
    return d and d.rang or 0
end

--[[ Droits d'un pompier (acteur) sur un autre (cible) ; fiches { grade, med }.
     - officier (rang ≥ RangOfficier) : rétrograder et mettre à pied les rangs inférieurs au sien ;
       promouvoir jusqu'au rang juste en dessous du sien (dans la branche de la cible) ;
     - spécialité médecin : à partir de RangBrancheMedecin, sur les rangs inférieurs. ]]
function LPPompiers.Droits(acteur, cible)
    local d = { promouvoir = false, retrograder = false, sanctionner = false, branche = false }
    if not acteur or not cible then return d end
    local ra, rc = LPPompiers.Rang(acteur), LPPompiers.Rang(cible)
    if ra < cfg.RangOfficier or rc >= ra then return d end
    d.sanctionner = true
    local b, n = LPPompiers.Actif(cible)
    d.retrograder = n > 1
    local suivant = LPPompiers.GradeDef(b, n + 1)
    d.promouvoir = suivant ~= nil and suivant.rang < ra
    d.branche = ra >= cfg.RangBrancheMedecin
    return d
end

function LPPompiers.EstOfficier(f) return LPPompiers.Rang(f) >= cfg.RangOfficier end

---------------------------------------------------------------- radio
LPPompiers.RADIO = { REGLER = 1, PARLER = 2, ARRET = 3, MUET = 4, COMPTES = 5 }
LPPompiers.RADIO_EVT = { ETAT = 1, DEBUT = 2, FIN = 3, COMPTES = 4 }

function LPPompiers.CanalRadio(f)
    for _, c in ipairs(cfg.Radio.Canaux) do if c.f == f then return c end end
end
function LPPompiers.FormatFreq(f)
    f = tonumber(f) or 0
    return string.format("%d.%d", math.floor(f / 10), f % 10)
end
function LPPompiers.LireFreq(s)
    s = string.Trim(tostring(s or "")):gsub(",", ".")
    local n = tonumber(s)
    if not n then return nil end
    if string.find(s, ".", 1, true) or n < 1000 then n = n * 10 end
    return math.floor(n + 0.5)
end

-- fiche publiée d'un joueur (lue sur les NW2) : { grade, med }
function LPPompiers.FicheNW(ply)
    return { grade = ply:GetNW2Int("LPPom_GradeNum", 0), med = ply:GetNW2Bool("LPPom_Medecin", false) and 1 or 0 }
end

LPPompiers.CARRIERE = { PROMOTION = 1, RETROGRADATION = 2, MISEAPIED = 3, REINTEGRATION = 4, BRANCHE = 5 }

