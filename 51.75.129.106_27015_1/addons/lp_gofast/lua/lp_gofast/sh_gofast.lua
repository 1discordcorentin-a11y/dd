-- oink.industries
-- lua source: addons/lp_gofast/lua/lp_gofast/sh_gofast.lua
--[[-------------------------------------------------------------------------
    lp_gofast : partagé — v3
    Phases : RECUPERATION (palette de blocs au point, chargement dans un véhicule) → DETENTION (8 min à garder
    le véhicule chargé en mouvement) → fin (réussite / échec).
    Un joueur qui porte un bloc a le NW2Bool « LPGoFast_Bloc » (le bloc est dessiné dans ses mains).
    Au sol, un bloc est l'entité « lp_gofast_bloc ». Dans le véhicule, les blocs ne sont qu'un nombre (serveur).
---------------------------------------------------------------------------]]
local G = LPGoFast
local cfg = G.Config

G.AUCUNE, G.RECUPERATION, G.DETENTION, G.LIVRAISON = 0, 1, 2, 3   -- 3.1.0 : livraison à l'acheteur

-- peut-il lancer un go-fast ou faire partie d'une équipe ? → true, ou false + raison
-- 3.0.3 : gain total de la cargaison complète pour n équipiers (seul 35 000, duo 60 000, puis 30 000 par joueur)
function G.GainPour(n)
    n = math.max(1, math.floor(tonumber(n) or 1))
    local t = cfg.Gains
    if type(t) ~= "table" or #t == 0 then return cfg.Gain or 0 end
    if t[n] then return t[n] end
    local dernier = t[#t]                            -- au-delà de la table : + la part du dernier palier par joueur
    return dernier + (n - #t) * math.floor(dernier / #t)
end

function G.Eligible(ply)
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return false, "Tu dois être en vie." end
    if LPPolice and LPPolice.EstAgent and LPPolice.EstAgent(ply) then return false, "Pas en service de police." end
    if not G.ModeTest and LPMod and LPMod.EnService and LPMod.EnService(ply) then return false, "Pas en service de modération." end
    local job = ply.getJobTable and ply:getJobTable()
    if job and cfg.CategoriesInterdites[job.category or ""] then return false, "Ton métier ne le permet pas." end
    if LPReddition and LPReddition.Entrave and LPReddition.Entrave(ply) then return false, "Tu as les mains en l'air." end
    if LPPolice and LPPolice.EstMenotte and LPPolice.EstMenotte(ply) then return false, "Tu es menotté." end
    if ply.isArrested and ply:isArrested() then return false, "Tu es arrêté." end
    return true
end

function G.PorteBloc(ply) return IsValid(ply) and ply:GetNW2Bool("LPGoFast_Bloc", false) end

-- véhicule Glide d'une entité visée (roue, siège → parent)
function G.VehiculeDe(e)
    if not IsValid(e) then return nil end
    if e.IsGlideVehicle then return e end
    local p = e.GetParent and e:GetParent()
    if IsValid(p) and p.IsGlideVehicle then return p end
    return nil
end

-- peut-on y charger la drogue ? voiture Glide (pas une moto, ni un véhicule de service police / RAID)
function G.VehiculeAccepte(v)
    if not IsValid(v) or not v.IsGlideVehicle then return false, "Ce n'est pas un véhicule." end
    if v.LPService then return false, "Pas dans un véhicule de service." end
    if Glide and Glide.VEHICLE_TYPE and v.VehicleType ~= Glide.VEHICLE_TYPE.CAR then return false, "Il faut une voiture (pas de coffre)." end
    return true
end

-- modèle disponible (contenu zgo2 installé ?) sinon modèle de secours du jeu
local cache = {}
function G.Modele(principal, secours)
    if cache[principal] ~= nil then return cache[principal] and principal or secours end
    local ok = file.Exists(principal, "GAME")
    cache[principal] = ok
    return ok and principal or secours
end

