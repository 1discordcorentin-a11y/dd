-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/sh_menottes.lua
--[[-------------------------------------------------------------------------
    lp_police : menottes — partie partagée
    - contrôles du menotté (StartCommand) et escorte (SetupMove) : exécutés
      à l'identique sur le client et le serveur, donc sans saccade de prédiction
    - actions de la touche G (système LPHud.Actions) : le client les affiche,
      le serveur revérifie tout (distance, cible, disponible()) avant d'agir
---------------------------------------------------------------------------]]
local cfg = LPPolice.Config
local M = cfg.Menottes
local EstMenotte, EstAgent = LPPolice.EstMenotte, LPPolice.EstAgent

---------------------------------------------------------------- contrôles du menotté
local BLOQUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_SPEED, IN_JUMP, IN_USE, IN_WALK)
hook.Add("StartCommand", "LPPolice.Menottes", function(ply, cmd)
    if not ply:GetNW2Bool("LPPol_Menotte", false) then return end
    -- serflex : la touche saut sert à se débattre. Le client retire la touche saut AVANT d'envoyer la commande
    -- au serveur (ce hook tourne aussi chez lui) : le serveur ne la voyait donc jamais. On la recopie dans un
    -- bouton inutilisé par le jeu (IN_BULLRUSH), que le serveur lit pour la jauge, sans faire sauter le joueur.
    if ply:GetNW2Bool("LP_Serflex", false) then
        if cmd:KeyDown(IN_JUMP) then cmd:AddKey(IN_BULLRUSH) end
        if SERVER and LPPolice.Serflex and LPPolice.Serflex.Commande then LPPolice.Serflex.Commande(ply, cmd) end
    end
    cmd:RemoveKey(BLOQUES)
    if IsValid(ply:GetNW2Entity("LPPol_Escorte")) then
        cmd:ClearMovement()           -- c'est l'agent qui fait avancer le suspect
        cmd:RemoveKey(IN_DUCK)
    end
end)

-- seules les mains vides en main
hook.Add("PlayerSwitchWeapon", "LPPolice.Menottes", function(ply, _, nouvelle)
    if ply:GetNW2Bool("LPPol_Menotte", false) and IsValid(nouvelle) and nouvelle:GetClass() ~= "lp_mains" then
        return true
    end
end)

---------------------------------------------------------------- escorte
local plat = Vector()
hook.Add("SetupMove", "LPPolice.Escorte", function(ply, mv)
    if not ply:GetNW2Bool("LPPol_Menotte", false) then return end
    local agent = ply:GetNW2Entity("LPPol_Escorte")
    if ply:InVehicle() then return end
    if not IsValid(agent) then
        -- seul : marche lente (prédit, identique client / serveur)
        local v = M.VitesseMarche or 90
        mv:SetMaxClientSpeed(math.min(mv:GetMaxClientSpeed(), v))
        mv:SetMaxSpeed(math.min(mv:GetMaxSpeed(), v))
        return
    end

    -- escorte : laisse souple. Le suspect garde la direction où il se trouve par rapport à l'agent ;
    -- trop loin il est tiré, trop près il est poussé, entre les deux il s'arrête (frottement normal).
    -- Les déplacements passent par une « fausse entrée clavier » (vitesse avant + angle) : le moteur gère
    -- l'accélération, les collisions, les marches et l'animation de marche. Identique client / serveur.
    local E = M.Escorte
    local pa, origine = agent:GetPos(), mv:GetOrigin()
    plat:SetUnpacked(origine.x - pa.x, origine.y - pa.y, 0)
    local dist = plat:Length()
    if dist > E.Rupture then
        if SERVER and LPPolice.Menottes and LPPolice.Menottes.ArreterEscorte then
            LPPolice.Menottes.ArreterEscorte(ply, "trop loin")
        end
        return
    end
    local vitesse, yaw = 0, 0
    if dist > E.Max then
        vitesse = math.min(E.Vitesse, (dist - E.Max) * 7 + 40)
        yaw = math.deg(math.atan2(-plat.y, -plat.x))        -- vers l'agent
    elseif dist < E.Min and dist > 0.5 then
        vitesse = math.min(E.Vitesse, (E.Min - dist) * 7 + 30)
        yaw = math.deg(math.atan2(plat.y, plat.x))          -- s'écarte de l'agent
    end
    mv:SetMoveAngles(Angle(0, yaw, 0))
    mv:SetForwardSpeed(vitesse)
    mv:SetSideSpeed(0)
    mv:SetUpSpeed(0)
    mv:SetMaxClientSpeed(math.max(vitesse, 1))
    mv:SetMaxSpeed(math.max(vitesse, 1))
end)

---------------------------------------------------------------- véhicule contenant un menotté
-- serflex : nil = n'importe quel passager attaché ; true = seulement aux serflex ; false = seulement menotté par la police
function LPPolice.PassagerMenotte(veh, serflex)
    if not IsValid(veh) then return end
    if serflex == nil then serflex = false end   -- par défaut (menottes de la police) : menottés par la police
    for _, p in ipairs(player.GetAll()) do
        if p:InVehicle() and EstMenotte(p) and p:GetNW2Bool("LP_Serflex", false) == serflex then
            local siege = p:GetVehicle()
            if siege == veh or (IsValid(siege) and siege:GetParent() == veh) then return p end
        end
    end
end
function LPPolice.EstVehicule(e)
    return IsValid(e) and (e.IsGlideVehicle == true or (e.IsVehicle and e:IsVehicle()))
end
-- personne escortée par cet agent (client et serveur)
function LPPolice.Escorte(agent)
    for _, p in ipairs(player.GetAll()) do
        if p:GetNW2Entity("LPPol_Escorte") == agent and EstMenotte(p) then return p end
    end
end

---------------------------------------------------------------- actions G
local function enregistrer()
    local A = LPHud and LPHud.Actions
    if not A then return end
    local bleu, rouge, vert = { 91, 141, 239 }, { 229, 72, 77 }, { 70, 190, 110 }

    -- agent en service et lui-même libre de ses mouvements
    local function EstAgent(ply) return LPPolice.EstAgent(ply) and not EstMenotte(ply) and not LPPolice.EnCellule(ply) end

    -- menottes (menotter, escorter, fouiller, véhicule, retirer) : directement avec l'objet « menottes »
    -- (weapons/lp_menottes), plus par la touche G. Restent ici : identité, PV, permis.
    A.Ajouter("pol_identite", {
        nom = "Contrôler l'identité", icone = "card", ordre = 34, cible = "joueur",
        disponible = function(ply, ent) return EstAgent(ply) end,
        executer = function(ply, ent) LPPolice.Tablette.FicheDuJoueur(ply, ent) end,
    })
    A.Ajouter("pol_pv", {
        nom = "Dresser un PV", icone = "file", ordre = 35, cible = "joueur",
        disponible = function(ply, ent) return EstAgent(ply) and not LPPolice.EnCellule(ent) end,
        client = function(ent) if LPPolice.OuvrirPV then LPPolice.OuvrirPV(ent) end end,
    })

    -- moniteur d'auto-école
    A.Ajouter("pol_permis_examen", {
        nom = "Délivrer le permis", icone = "card", ordre = 37, couleur = vert, cible = "joueur",
        -- remplacée par l'examen de conduite de lp_autoecole quand cet addon est installé
        disponible = function(ply) return LPPolice.EstMoniteur(ply) and LPAutoEcole == nil end,
        executer = function(ply, ent) LPPolice.Permis.ProposerExamen(ply, ent) end,
    })
end
enregistrer()
hook.Add("Initialize", "LPPolice.Actions", enregistrer)   -- au cas où lp_hud se charge après

