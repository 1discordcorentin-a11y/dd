-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_base.lua
--[[-------------------------------------------------------------------------
    lp_police : fonctions communes (partagé)

    Variables réseau (NW2) posées par le serveur, lues partout :
      sur un agent   : LPPol_Grade (nom), LPPol_Matricule, LPPol_Spes (« bac,pj »), LPPol_Chef (id spé)
                       LPPol_Menottage (fin du menottage en cours, CurTime), LPPol_MenottageCible (entité)
      sur un suspect : LPPol_Menotte (bool), LPPol_Par (agent), LPPol_Escorte (agent qui escorte)
      sur un détenu  : LPPol_FinCellule (CurTime de sortie), LPPol_Motif (texte)
---------------------------------------------------------------------------]]
local cfg = LPPolice.Config

-- entrée de configuration du métier actuel (ou nil)
function LPPolice.InfoMetier(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return nil end
    return cfg.Metiers[team.GetName(ply:Team())]
end

-- agent des forces de l'ordre EN SERVICE (métier police / commissaire / RAID)
function LPPolice.EstAgent(ply)
    return LPPolice.InfoMetier(ply) ~= nil and ply:Alive()
end

function LPPolice.Corps(ply)
    local i = LPPolice.InfoMetier(ply)
    return i and i.corps or nil
end

-- commissaires et Chef du RAID : droits de direction sur la tablette
function LPPolice.EstDirection(ply)
    local i = LPPolice.InfoMetier(ply)
    return i ~= nil and i.direction == true
end

function LPPolice.EstMoniteur(ply)
    return IsValid(ply) and ply:IsPlayer() and team.GetName(ply:Team()) == cfg.MetierMoniteur
end

function LPPolice.EstMenotte(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("LPPol_Menotte", false)
end

-- Attaché aux serflex (menottes des illégaux, addon à venir : il posera le NW2Bool « LP_Serflex »).
-- Un agent sous serflex disparaît de la carte Situation, n'a plus la radio (ni parler ni entendre)
-- et ne peut plus déclencher le bouton panique. Un autre addon peut aussi répondre via le hook
-- « LPPolice_Entrave » (retourner true).
function LPPolice.SousSerflex(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if ply:GetNW2Bool("LP_Serflex", false) then return true end
    return hook.Run("LPPolice_Entrave", ply) == true
end

-- menotté PAR LA POLICE (et non attaché avec des serflex) : fouille, écrou, menottes de l'agent
function LPPolice.EstMenottePolice(ply)
    return LPPolice.EstMenotte(ply) and not ply:GetNW2Bool("LP_Serflex", false)
end
-- attaché avec des serflex (personne retenue par n'importe qui)
function LPPolice.EstSerflex(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool("LP_Serflex", false)
end

function LPPolice.EnCellule(ply)
    return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Float("LPPol_FinCellule", 0) > 0
end

function LPPolice.Escorteur(ply)
    local e = ply:GetNW2Entity("LPPol_Escorte")
    if IsValid(e) then return e end
end

function LPPolice.Specialites(ply)
    local t = {}
    for id in string.gmatch(ply:GetNW2String("LPPol_Spes", ""), "[^,]+") do t[id] = true end
    return t
end

function LPPolice.GradeDef(corps, index)
    local l = cfg.Grades[corps]
    return l and l[index] or nil
end

-- 1.14.21 : nom affiché d'un grade, distinct pour le RAID (« Lieutenant · RAID », « Chef du RAID »)
function LPPolice.NomGrade(corps, index, chefRaid)
    if chefRaid then return "Chef du RAID" end
    local d = LPPolice.GradeDef(corps, index)
    if not d then return "?" end
    if corps == "raid" then return d.nom .. (cfg.SuffixeRaid or " · RAID") end
    return d.nom
end

-- « bac,pj » ↔ { bac = true, pj = true }
function LPPolice.LireSpes(s)
    local t = {}
    for id in string.gmatch(tostring(s or ""), "[^,]+") do
        if cfg.Specialites[id] then t[id] = true end
    end
    return t
end
function LPPolice.EcrireSpes(t)
    local l = {}
    for _, id in ipairs(cfg.OrdreSpecialites) do if t[id] then l[#l + 1] = id end end
    return table.concat(l, ",")
end

-- durée lisible « 4 min 05 s »
function LPPolice.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))
    local m = math.floor(s / 60)
    if m >= 60 then return math.floor(m / 60) .. " h " .. string.format("%02d", m % 60) end
    if m > 0 then return m .. " min " .. string.format("%02d", s % 60) .. " s" end
    return s .. " s"
end

--[[ Rang hiérarchique commun (1.22.1, 29/12) :
       police       1 (Policier adjoint) → 12 (Commandant divisionnaire) ;
       commissaires 13 → 15 (à la suite du dernier grade de police) ;
       RAID         le rang du grade PN de même niveau (Config.RangRaid : Élève lieutenant RAID = 8, Commandant RAID = 11) ;
       Chef du RAID 13 (rang du premier grade de commissaire).
     Sert aux droits de l'écran Effectifs (client et serveur) et au statut d'officier (radio, affectations, appels 17). ]]
function LPPolice.Rang(corps, grade, chefRaid)
    grade = grade or 0
    if corps == "police" then return grade end
    local nPolice = #(cfg.Grades.police or {})
    if corps == "commissaire" then return nPolice + grade end
    if corps == "raid" then
        if chefRaid then return nPolice + 1 end
        local t = cfg.RangRaid
        return t and t[grade] or grade
    end
    return 0
end

-- 1.22.0 : grade de police le plus haut que cet agent peut DONNER (nil = aucun droit sur les grades).
-- Officiers seulement (Lieutenant stagiaire et plus) : un grade sous le sien, sauf exception de Config.PromotionMax
-- (Lieutenant stagiaire : jusqu'à Brigadier-chef).
function LPPolice.PromotionMax(corps, grade)
    if corps ~= "police" then return nil end
    grade = grade or 0
    if grade < (cfg.RangOfficier or 8) then return nil end
    return (cfg.PromotionMax or {})[grade] or (grade - 1)
end

-- 1.22.0 : durée maximale (heures) d'une mise à pied donnée par cet agent ; nil = toutes les durées proposées
function LPPolice.MiseAPiedMax(corps, grade)
    if corps ~= "police" then return nil end
    return (cfg.MiseAPiedMax or {})[grade or 0]
end

--[[ Droits d'un agent sur un autre (1.22.0).
     acteur = { corps, grade, chefRaid }, cible = { corps, grade }
     - promouvoir : un officier de police donne les grades jusqu'à un grade sous le sien (Lieutenant stagiaire : jusqu'à
       Brigadier-chef) ; commissaires : jusqu'au rang juste en dessous du leur ; Chef du RAID : grades du RAID.
     - rétrograder / mettre à pied : les agents dont le grade est de ceux que l'acteur peut donner (et inférieur au sien) ;
       commissaires : tout rang inférieur au leur. Durée de la mise à pied : LPPolice.MiseAPiedMax. ]]
function LPPolice.Droits(acteur, cible)
    local d = { promouvoir = false, retrograder = false, sanctionner = false }
    if not acteur or not cible or not acteur.corps or not cible.corps then return d end
    local ra = LPPolice.Rang(acteur.corps, acteur.grade, acteur.chefRaid)
    local rc = LPPolice.Rang(cible.corps, cible.grade)
    local gc = cible.grade or 0
    local haut = acteur.corps == "commissaire" or acteur.chefRaid == true
    local promoMax = LPPolice.PromotionMax(acteur.corps, acteur.grade)

    if acteur.chefRaid == true then
        -- 1.14.18 (16/11) : le Chef du RAID ne gère que les effectifs du RAID (plus la police ni les commissaires)
        d.sanctionner = cible.corps == "raid" and not cible.chefRaid and rc < ra
    elseif haut then
        d.sanctionner = rc < ra
    elseif promoMax then
        -- celui qui peut promouvoir jusqu'à un grade peut aussi rétrograder et sanctionner jusqu'à ce grade
        d.sanctionner = cible.corps == "police" and gc <= promoMax and gc < (acteur.grade or 0)
    end
    d.retrograder = d.sanctionner and cible.corps ~= "raid" and gc > 1

    local maxi = LPPolice.Config.Grades[cible.corps] and #LPPolice.Config.Grades[cible.corps] or 0
    if cible.corps == "police" and gc < maxi then
        local nouveau = gc + 1
        d.promouvoir = (haut and acteur.chefRaid ~= true and nouveau < ra) or (promoMax ~= nil and nouveau <= promoMax)
    elseif cible.corps == "commissaire" and gc < maxi then
        -- le dernier grade (Commissaire divisionnaire) n'a personne au-dessus : il est donné par le staff
        d.promouvoir = acteur.corps == "commissaire" and LPPolice.Rang("commissaire", gc + 1) < ra
    end
    -- 1.14.21 : grades du RAID gérés par le Chef du RAID seul (jusqu'à Commandant). Les commissaires gardent la mise à pied.
    if cible.corps == "raid" then
        local gere = acteur.chefRaid == true and not cible.chefRaid
        d.promouvoir = gere and gc < maxi and LPPolice.Rang("raid", gc + 1) < ra
        d.retrograder = gere and gc > 1
    end
    return d
end

-- 1.22.0 : blacklist du métier de policier (Config.Blacklist). acteur = { corps, grade, chefRaid } ;
-- cible (facultative) = { corps, grade } de la fiche ouverte. Le staff et le Préfet passent outre (serveur).
function LPPolice.PeutBlacklister(acteur, cible)
    local B = cfg.Blacklist
    if not B or not acteur or not acteur.corps or acteur.chefRaid == true then return false end
    if not (acteur.corps == "commissaire" or (acteur.corps == "police" and (acteur.grade or 0) >= (B.GradeMin or 11))) then return false end
    if cible and cible.corps then
        if not (B.Corps or {})[cible.corps] then return false end
        if LPPolice.Rang(cible.corps, cible.grade) >= LPPolice.Rang(acteur.corps, acteur.grade) then return false end
    end
    return true
end

-- 1.14.10 : ce grade gère-t-il les spécialités de la police (affectation et chefs) ? (Capitaine et plus)
function LPPolice.GereSpecialites(corps, grade)
    local g = LPPolice.Config.GestionSpecialitesGrade
    return g ~= nil and corps == "police" and (grade or 0) >= g
end

---------------------------------------------------------------- affectations (patrouilles)
function LPPolice.Patrouille(id)
    for i, p in ipairs(cfg.Patrouilles) do if p.id == id then return p, i end end
end

-- officier : rang ≥ Lieutenant stagiaire (commissaires et Chef du RAID compris). agent = { corps, grade }, chefRaid
function LPPolice.EstOfficierRang(corps, grade, chefRaid)
    return LPPolice.Rang(corps, grade, chefRaid) >= (cfg.RangOfficier or 8)
end

-- ce profil d'agent peut-il entrer dans cette patrouille ? → bool, raison
-- profil = { corps = "police", spes = { bac = true } }
function LPPolice.PeutEntrer(def, profil)
    if not def or not profil or not profil.corps then return false, "Patrouille inconnue." end
    if def.corps and not def.corps[profil.corps] then
        return false, def.nom .. " : réservée " .. (def.corps.raid and "au RAID" or "à la police") .. "."
    end
    if def.spe and not (profil.spes and profil.spes[def.spe]) then
        local s = cfg.Specialites[def.spe]
        return false, def.nom .. " : réservée à la spécialité " .. (s and s.nom or def.spe) .. "."
    end
    return true
end

---------------------------------------------------------------- radio
LPPolice.RADIO = { REGLER = 1, PARLER = 2, ARRET = 3, MUET = 4, COMPTES = 5 }   -- client → serveur (UInt3)
LPPolice.RADIO_EVT = { ETAT = 1, DEBUT = 2, FIN = 3, COMPTES = 4 }              -- serveur → client (UInt3)

function LPPolice.CanalRadio(f)
    for _, c in ipairs(cfg.Radio.Canaux) do if c.f == f then return c end end
end
-- 1105 → « 110.5 »
function LPPolice.FormatFreq(f)
    f = tonumber(f) or 0
    return string.format("%d.%d", math.floor(f / 10), f % 10)
end
-- « 110.5 » / « 110,5 » / « 1105 » → 1105 (nil si illisible)
function LPPolice.LireFreq(s)
    s = string.Trim(tostring(s or "")):gsub(",", ".")
    local n = tonumber(s)
    if not n then return nil end
    if string.find(s, ".", 1, true) or n < 1000 then n = n * 10 end
    return math.floor(n + 0.5)
end

-- durées de mise à pied proposées (heures réelles)
LPPolice.DureesMiseAPied = { 1, 6, 24, 72 }

---------------------------------------------------------------- menottes : réglage courant (modèle visible + bras dans le dos)
-- Rempli depuis la config, puis remplacé par le réglage enregistré sur le serveur (sv_menottes / cl_menottes).
do
    local MC = LPPolice.Config.Menottes
    local R, IK = MC.Modele, MC.IK
    LPPolice.ReglageMenottes = {
        ancre = R.Ancre or 1,
        pos = { R.Pos.x, R.Pos.y, R.Pos.z },
        ang = { R.Ang.p, R.Ang.y, R.Ang.r },
        echelle = R.Echelle or 1,
        ik = { hauteur = IK.Hauteur, recul = IK.Recul, ecart = IK.Ecart, coude = IK.Coude },
    }
    LPPolice.LimitesIK = { hauteur = { -15, 30 }, recul = { -5, 25 }, ecart = { 0, 14 }, coude = { 0, 1.5 } }

    -- validation (serveur : données reçues du staff ; client : données reçues du serveur)
    local function nombre(v, mini, maxi, defaut)
        v = tonumber(v)
        if not v or v ~= v then return defaut end
        return math.Clamp(v, mini, maxi)
    end
    function LPPolice.ValiderReglageMenottes(t)
        if type(t) ~= "table" then return nil end
        local d = LPPolice.ReglageMenottes
        local r = { ancre = math.floor(nombre(t.ancre, 1, 3, d.ancre)), pos = {}, ang = {}, echelle = nombre(t.echelle, 0.2, 3, d.echelle), ik = {} }
        for i = 1, 3 do
            r.pos[i] = nombre(type(t.pos) == "table" and t.pos[i], -30, 30, d.pos[i])
            r.ang[i] = nombre(type(t.ang) == "table" and t.ang[i], -180, 180, d.ang[i])
        end
        for k, lim in pairs(LPPolice.LimitesIK) do
            r.ik[k] = nombre(type(t.ik) == "table" and t.ik[k], lim[1], lim[2], d.ik[k])
        end
        return r
    end
end

-- plan Vigipirate (1.13.0) : corps autorisés (commissaires, RAID), en service
function LPPolice.PeutVigipirate(ply)
    local c = LPPolice.Corps(ply)
    return c ~= nil and LPPolice.EstAgent(ply) and (cfg.Vigipirate and cfg.Vigipirate.Corps[c]) == true
end
function LPPolice.VigipirateRestant()
    local f = GetGlobal2Float("LPVigi_Fin", 0)
    return f > 0 and math.max(0, f - CurTime()) or nil
end

-- 1.20.2 : page « Heures de service » : direction (commissaires, Chef du RAID) + agents en service à partir de
-- Config.HeuresService.RangMin (Capitaine, rang 10). Même règle côté client (menu) et serveur (données).
function LPPolice.VoitHeures(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if LPPolice.EstDirection(ply) then return true end
    if not LPPolice.EstAgent(ply) then return false end
    local min = (cfg.HeuresService and cfg.HeuresService.RangMin) or 10
    return LPPolice.Rang(LPPolice.Corps(ply), ply:GetNW2Int("LPPol_GradeNum", 0), false) >= min   -- RAID : rang du grade PN de même niveau (Config.RangRaid)
end

