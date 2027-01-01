-- oink.industries
-- lua source: addons/lp_gprotect/lua/lp_gprotect/sh_construction.lua
-- Les props posés gardent leurs collisions normales, y compris avec les véhicules.
-- Ne pas sélectionner tout prop_physics de la carte (décor, objets de mission).
local classes = { prop_physics = true, prop_physics_multiplayer = true, prop_physics_override = true }
LPGProtect.ClassesConstruction = classes
local cle = "LP_GP_Tenu"
local OUTILS = { weapon_physgun = true, gmod_tool = true, weapon_physcannon = true }
function LPGProtect.OutilConstruction(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return false end
    local arme = ply:GetActiveWeapon()
    return IsValid(arme) and OUTILS[arme:GetClass()] == true
end

local function vehicule(e)
    return e.IsGlideVehicle or e:IsVehicle() or e:GetClass() == "glide_wheel"
end

-- Glide ne passe pas toujours IsVehicle(). Même décision côté prédiction et serveur.
local function staff(ply)
    return IsValid(ply) and (ply:GetUserGroup() == "superadmin" or LPMod and LPMod.EstStaff and LPMod.EstStaff(ply))
end

hook.Add("PhysgunPickup", "LPGProtect.Vehicules", function(ply, e)
    if IsValid(e) and vehicule(e) and not staff(ply) then return false end
end)

-- La permission générique de propriété de gProtect inclut toute la carte.
-- Pour une voiture, conserver ses contrôles Physgun (prise multiple, classes bloquées)
-- puis laisser les autres hooks décider, sans accorder targetWorld au staff.
local function installerPhysgun()
    local hooks = hook.GetTable().PhysgunPickup
    local id = "gP:PhysgunPickupLogic"
    local origine = hooks and hooks[id]
    if not isfunction(origine) or origine == LPGProtect.PhysgunVehicules then return end
    LPGProtect.PhysgunVehicules = function(ply, e)
        if not IsValid(e) or not vehicule(e) or not staff(ply) then return origine(ply, e) end
        if SERVER and gProtect.HandlePhysgunPermission(ply, e) == false then return false end
    end
    hook.Add("PhysgunPickup", id, LPGProtect.PhysgunVehicules)
end
hook.Add("Initialize", "LPGProtect.PhysgunVehicules", installerPhysgun)
timer.Simple(0, installerPhysgun)
timer.Create("LPGProtect.PhysgunVehicules", 30, 0, installerPhysgun)

local function tenue(e, valeur)
    if (e.LPGPTenu == true) == valeur then return end
    e.LPGPTenu = valeur
    if valeur then e:SetCustomCollisionCheck(true) end
    if SERVER then e:SetNWBool(cle, valeur) end
    e:CollisionRulesChanged()
end

hook.Add("ShouldCollide", "LPGProtect.Vehicules", function(a, b)
    if (a.LPGPTenu and vehicule(b)) or (b.LPGPTenu and vehicule(a)) then
        return false
    end
end)

if CLIENT then
    hook.Add("EntityNetworkedVarChanged", "LPGProtect.Construction", function(e, nom, _, valeur)
        if nom == cle and IsValid(e) then tenue(e, valeur == true) end
    end)
    hook.Add("NetworkEntityCreated", "LPGProtect.Construction", function(e)
        if classes[e:GetClass()] then tenue(e, e:GetNWBool(cle, false)) end
    end)
    return
end

-- Même mesure que gProtect (diagonale), sans exemption de grade.
local limite = CreateConVar("lp_prop_taille_max", "512", FCVAR_ARCHIVE,
    "Diagonale maximale des props et effets du menu Q en unités Source", 1, 100000)
local limitePlaques = CreateConVar("lp_prop_plaque_taille_max", "2200", FCVAR_ARCHIVE,
    "Diagonale maximale étendue des plaques et triangles Hunter en unités Source", 1, 100000)
local tailles = {}
local averti = setmetatable({}, { __mode = "k" })

local function maximumPour(modele)
    local maximum = limite:GetFloat()
    local chemin = string.lower(modele or ""):gsub("\\", "/")
    local famille = chemin:match("^models/hunter/(%w+)/[%w_.%-]+%.mdl$")
    if famille == "plates" or famille == "triangles" then
        return math.max(maximum, limitePlaques:GetFloat())
    end
    return maximum
end

local function tropGrand(ply, taille, modele)
    if not taille then return false end
    local maximum = maximumPour(modele)
    if taille <= maximum then return false end
    if IsValid(ply) and (averti[ply] or 0) <= CurTime() then
        averti[ply] = CurTime() + 1
        ply:ChatPrint(("[Liberty Paris] Objet trop grand (%d unités, maximum %d).")
            :format(math.ceil(taille), maximum))
    end
    return true
end

local function mesurer(e)
    local a, b = e:GetModelBounds()
    if a and b then return a:Distance(b) end
end

local function verifierModele(ply, modele)
    if not isstring(modele) then return end
    local cle = string.lower(modele)
    if not tailles[cle] and util.IsValidModel(modele) then
        -- Lire les dimensions une seule fois sans Spawn ni simulation physique.
        local sonde = ents.Create("prop_dynamic")
        if IsValid(sonde) then
            sonde:SetModel(modele)
            local taille = mesurer(sonde)
            sonde:Remove()
            if taille and taille > 0 then tailles[cle] = taille end
        end
    end
    if tropGrand(ply, tailles[cle], cle) then return false end
end
hook.Add("PlayerSpawnProp", "LPGProtect.Taille", verifierModele)
hook.Add("PlayerSpawnEffect", "LPGProtect.Taille", verifierModele)

-- Contrôler aussi les copies et leur échelle réelle, sans modifier le cache.
local function supprimerSiGrand(e, ply)
    -- prop_effect remplace son propre modèle par une pastèque invisible.
    local objet = e:GetClass() == "prop_effect" and IsValid(e.AttachedEntity) and e.AttachedEntity or e
    local taille = mesurer(objet)
    if taille and tropGrand(ply, taille * math.abs(objet:GetModelScale()), objet:GetModel()) then
        e:Remove()
        return true
    end
end

hook.Add("PlayerSpawnedEffect", "LPGProtect.Taille", function(ply, _, e)
    if IsValid(e) and not e:CreatedByMap() then supprimerSiGrand(e, ply) end
end)

local function proteger(e, ply)
    if not IsValid(e) or e:IsMarkedForDeletion() or e:CreatedByMap() then return end
    if e:GetClass() == "prop_effect" then supprimerSiGrand(e, ply) return end
    if not classes[e:GetClass()] then return end
    if supprimerSiGrand(e, ply) then return end
    e.LPGPConstruction = true
end

hook.Add("PlayerSpawnedProp", "LPGProtect.Construction", function(ply, _, e) proteger(e, ply) end)
hook.Add("LPStacker_Copie", "LPGProtect.Construction", proteger)

local function compterPropsColles(ply, crees)
    -- Les props passés par PlayerSpawnedProp sont normalement déjà comptés par Sandbox.
    local objets = g_SBoxObjects and g_SBoxObjects[ply:UniqueID()]
    local comptes = {}
    for _, e in pairs(objets and objets.props or {}) do comptes[e] = true end

    for _, e in pairs(crees) do
        if IsValid(e) and not e:IsMarkedForDeletion() and not e:CreatedByMap()
            and classes[e:GetClass()] and not comptes[e] then
            if ply:CheckLimit("props") then
                ply:AddCount("props", e)
                comptes[e] = true
            else
                e:Remove()
            end
        end
    end
end

hook.Add("AdvDupe_FinishPasting", "LPGProtect.Construction", function(data)
    local copie = data and data[1]
    if not copie then return end
    local crees = copie.CreatedEntities or {}
    for _, e in pairs(crees) do proteger(e, copie.Player) end
    if not IsValid(copie.Player) then return end
    compterPropsColles(copie.Player, crees)

    local manquants, exemple = 0, nil
    for id, info in pairs(copie.EntityList or {}) do
        local e = crees[id]
        if classes[info.Class] and (not IsValid(e) or e:IsMarkedForDeletion()) then
            manquants = manquants + 1
            exemple = exemple or info.Model
        end
    end
    if manquants > 0 then
        copie.Player:ChatPrint(("[Liberty Paris] Collage incomplet. Props manquants : %d. Exemple : %s. Vérifie le quota et le modèle.")
            :format(manquants, tostring(exemple or "inconnu"):sub(1, 120)))
    end
end)

-- OnPhysgunPickup ne se déclenche qu'après une prise autorisée.
hook.Add("OnPhysgunPickup", "LPGProtect.Construction", function(_, e)
    if IsValid(e) and e.LPGPConstruction then tenue(e, true) end
end)

hook.Add("PhysgunDrop", "LPGProtect.Secours", function(_, e)
    if not IsValid(e) or not e.LPGPConstruction then return end
    timer.Simple(0, function()
        if IsValid(e) and not e:IsPlayerHolding() then
            tenue(e, false)
        end
    end)
end)
local function refuser(_, e)
    if IsValid(e) and (e.LPGPConstruction or vehicule(e)) then return false end
end
hook.Add("GravGunPickupAllowed", "LPGProtect.Construction", refuser)
hook.Add("GravGunPunt", "LPGProtect.Construction", refuser)
hook.Add("AllowPlayerPickup", "LPGProtect.Construction", refuser)

-- Les dégâts de gProtect ciblent les joueurs. Couvrir aussi la carrosserie.
hook.Add("EntityTakeDamage", "LPGProtect.Construction", function(cible, degats)
    if not (cible:IsPlayer() or vehicule(cible)) then return end
    local source, auteur = degats:GetInflictor(), degats:GetAttacker()
    if (IsValid(source) and source.LPGPConstruction) or (IsValid(auteur) and auteur.LPGPConstruction) then
        hook.Run("LPGProtect_ImpactBloque", cible, degats)
        return true
    end
end)

