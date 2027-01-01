-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_stationnement.lua
--[[-------------------------------------------------------------------------
    lp_police : contraventions de stationnement (partagé) — 1.19.0 (19/12)
    Remplace la fourrière pour la police (lp_depannage 2.0.1 : Config.Fourriere.Police = false).
    - Action G sur un véhicule Glide (voiture / moto), agents en service :
        « Verbaliser le véhicule »  → fenêtre du barème de stationnement (cl_stationnement.lua)
        « Annuler la contravention » si le véhicule en porte déjà une
    - Véhicule verbalisé : NW2 « LPStat » (montant) et « LPStatMotif » ; personne d'autre que la police n'y monte
      tant que ce n'est pas payé (sv_stationnement.lua). Tout est revérifié côté serveur.
---------------------------------------------------------------------------]]
local St = {}
LPPolice.Stationnement = St
local cfg = LPPolice.Config

-- Même motif et même tarif que le PV conducteur. Garder les indices réseau existants.
St.Bareme = table.Copy(cfg.Stationnement.Bareme)
local immat = LPPolice.Bareme.ParId.route_immat
St.Bareme[#St.Bareme + 1] = { id = immat.id, nom = immat.nom, montant = immat.amende }

-- véhicule Glide visé (la carrosserie ou une pièce attachée)
function St.Vehicule(ent)
    if not IsValid(ent) then return nil end
    if ent.IsGlideVehicle then return ent end
    local p = ent:GetParent()
    if IsValid(p) and p.IsGlideVehicle then return p end
    return nil
end

-- voiture ou moto (pas d'hélicoptère, avion, bateau, char)
function St.TypeAccepte(v)
    if not (Glide and Glide.VEHICLE_TYPE and v.VehicleType) then return true end
    return v.VehicleType == Glide.VEHICLE_TYPE.CAR or v.VehicleType == Glide.VEHICLE_TYPE.MOTORCYCLE
end

-- motif du barème par index (1..n) ; montant après coefficient et arrondi des amendes
function St.Motif(i)
    return St.Bareme[tonumber(i) or 0]
end
function St.Montant(motif)
    if not motif then return 0 end
    return LPPolice.Bareme.Montant({ amende = motif.montant })
end

function St.Verbalise(v) return IsValid(v) and v:GetNW2Int("LPStat", 0) > 0 end

function St.NomVehicule(v)
    if LPGarage and LPGarage.NomVehicule then return LPGarage.NomVehicule(v:GetClass()) end
    return v.PrintName or v:GetClass()
end

---------------------------------------------------------------- action G (lp_hud)
local function installer()
    local A = LPHud and LPHud.Actions
    if not A or not A.Ajouter then return end
    A.Ajouter("lp_stationnement", {
        nom = function(_, ent)
            return St.Verbalise(St.Vehicule(ent)) and "Annuler la contravention" or "Verbaliser le véhicule"
        end,
        icone = "file", ordre = 60, couleur = { 235, 196, 138 },
        cible = function(ent) return St.Vehicule(ent) ~= nil end,
        disponible = function(ply, ent)
            local v = St.Vehicule(ent)
            return LPPolice.EstAgent(ply) and IsValid(v) and St.TypeAccepte(v) and not IsValid(v:GetParent())
        end,
        executer = function(ply, ent) if St.Action then St.Action(ply, St.Vehicule(ent)) end end,
    })
end
-- lp_hud se charge avant lp_police (ordre alphabétique) ; Initialize en plus pour un rechargement propre
if LPHud and LPHud.Actions then installer() end
hook.Add("Initialize", "LPPolice.Stationnement", function() installer() end)

