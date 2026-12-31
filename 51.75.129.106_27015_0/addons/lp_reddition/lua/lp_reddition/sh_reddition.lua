-- oink.industries
-- lua source: addons/lp_reddition/lua/lp_reddition/sh_reddition.lua
--[[-------------------------------------------------------------------------
    lp_reddition : partie partagée
    États (NW2Int « LP_Reddition ») : 0 libre · 1 à genoux, mains en l'air · 2 attaché au sol
                                      · 3 neutralisé (taser) : au sol quelques secondes, menottable
    NW2Float « LP_RedditionDebut » : dernière mise en joue (ou reddition, ou décharge du taser)
    NW2Float « LP_RedditionFin »   : fin de l'attache (état 2) ou de la neutralisation (état 3)
    Le serveur et le joueur local utilisent NW2 pour les contrôles.
    Les observateurs reçoivent aussi la posture liée à la connexion du joueur.
---------------------------------------------------------------------------]]
local R = LPReddition
local cfg = R.Config

R.LIBRE, R.GENOUX, R.ATTACHE, R.TASE = 0, 1, 2, 3

function R.Etat(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return R.LIBRE end
    if CLIENT and ply ~= LocalPlayer() then
        -- NW classique : la libération est transmise même hors du champ de visibilité.
        -- Les deux bits de poids faible portent l'état, le reste identifie la connexion.
        local pose = ply:GetNWInt("LP_RedditionPose", 0)
        if pose == 0 or math.floor(pose / 4) ~= ply:UserID() then return R.LIBRE end
        if not ply:Alive() or ply:InVehicle() or ply:IsDormant() then return R.LIBRE end
        return pose % 4
    end
    return ply:GetNW2Int("LP_Reddition", R.LIBRE)
end
-- mains en l'air ou attaché : pas d'arme, pas de téléphone, pas d'inventaire, pas de véhicule
function R.Entrave(ply) return R.Etat(ply) > 0 end

---------------------------------------------------------------- armes
local cacheArme = {}
function R.EstClasseArme(classe)
    if not isstring(classe) then return false end
    local v = cacheArme[classe]
    if v ~= nil then return v end
    v = false
    if not cfg.Exclure[classe] then
        if cfg.Armes[classe] then
            v = true
        else
            for _, b in ipairs(cfg.Bases) do
                if weapons.IsBasedOn(classe, b) then v = true break end
            end
        end
    end
    cacheArme[classe] = v
    return v
end

-- tient-il une arme en main ?
function R.ArmeEnMain(ply)
    local w = IsValid(ply) and ply:GetActiveWeapon()
    return IsValid(w) and R.EstClasseArme(w:GetClass())
end

---------------------------------------------------------------- qui peut être mis en joue
local function bloque(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return true end
    if ply:GetMoveType() == MOVETYPE_NOCLIP then return true end
    if LPPolice and LPPolice.EstMenotte and LPPolice.EstMenotte(ply) then return true end
    if LPPolice and LPPolice.EnCellule and LPPolice.EnCellule(ply) then return true end
    if ply.isArrested and ply:isArrested() then return true end
    return false
end

-- att met cible en joue ? → true, ou false + raison (même calcul client / serveur, le serveur ajoute la ligne de vue)
function R.PeutSommer(att, cible)
    if not IsValid(cible) or not cible:IsPlayer() or cible == att then return false end
    if bloque(att) or R.Entrave(att) then return false end
    if not R.ArmeEnMain(att) then return false end
    if bloque(cible) then return false end
    if R.Etat(cible) ~= R.LIBRE then return false end
    if LPMod and LPMod.EnService and LPMod.EnService(cible) then return false end
    if att:EyePos():DistToSqr(cible:WorldSpaceCenter()) > cfg.Distance * cfg.Distance then return false end
    if R.ArmeEnMain(cible) then return false, "Cette personne a une arme en main." end
    if hook.Run("LPReddition_PeutSommer", att, cible) == false then return false end
    return true
end

-- un joueur armé (arme en main) est-il à portée de menace ?
function R.Menace(ply)
    local p = ply:GetPos()
    local r2 = cfg.RayonMenace * cfg.RayonMenace
    for _, o in ipairs(player.GetAll()) do
        if o ~= ply and o:Alive() and not R.Entrave(o) and o:GetPos():DistToSqr(p) < r2 and R.ArmeEnMain(o) then
            return true
        end
    end
    return false
end

-- peut-il se relever ?
function R.PeutRelever(ply)
    if R.Etat(ply) ~= R.GENOUX then return false end
    if CurTime() - ply:GetNW2Float("LP_RedditionDebut", 0) >= cfg.DureeGenouxMax then return true end
    if R.Menace(ply) then return false, "Une arme est encore pointée sur toi." end
    return true
end

---------------------------------------------------------------- contrôles
local BLOQUES = bit.bor(IN_ATTACK, IN_ATTACK2, IN_RELOAD, IN_SPEED, IN_JUMP, IN_USE, IN_WALK, IN_FORWARD, IN_BACK, IN_MOVELEFT, IN_MOVERIGHT)
hook.Add("StartCommand", "LPReddition", function(ply, cmd)
    local e = ply:GetNW2Int("LP_Reddition", 0)
    if e == 0 then return end
    -- la touche saut sert à se relever : le client la retire AVANT d'envoyer la commande, donc
    -- on la recopie dans un bouton inutilisé par le jeu (IN_BULLRUSH), lu par le serveur et par l'écran
    local releve = e == R.GENOUX and cmd:KeyDown(IN_JUMP)
    if releve then cmd:AddKey(IN_BULLRUSH) end
    if SERVER and R.Commande then R.Commande(ply, cmd:KeyDown(IN_BULLRUSH)) end
    if CLIENT and R.CommandeClient then R.CommandeClient(ply, releve) end
    cmd:ClearMovement()
    cmd:RemoveKey(BLOQUES)
    cmd:AddKey(IN_DUCK)                 -- silhouette basse (à genoux / au sol) : boîte de collision accroupie
end)

-- seules les mains vides
hook.Add("PlayerSwitchWeapon", "LPReddition", function(ply, _, nouvelle)
    if R.Entrave(ply) and IsValid(nouvelle) and nouvelle:GetClass() ~= cfg.Mains then return true end
end)

---------------------------------------------------------------- animation du corps
local seqCache = {}
local function sequence(ply, noms)
    local mdl = ply:GetModel() or ""
    local cle = mdl .. "|" .. (istable(noms) and table.concat(noms, ",") or noms)
    local s = seqCache[cle]
    if s == nil then
        s = -1
        for _, n in ipairs(istable(noms) and noms or { noms }) do
            local id = ply:LookupSequence(n)
            if id and id > 0 then s = id break end
        end
        seqCache[cle] = s
    end
    return s
end

-- Client seulement : le serveur garde l'accroupi normal (touche accroupi forcée), dont la silhouette
-- (impacts de balles) est la plus proche du corps à genoux ou couché dessiné chez les joueurs.
hook.Add("CalcMainActivity", "LPReddition", function(ply)
    if SERVER or not ply:Alive() then return end
    local e = R.Etat(ply)
    if e == 0 then return end
    local s = sequence(ply, (e == R.ATTACHE or e == R.TASE) and cfg.Anim.Sol or cfg.Anim.Genoux)
    if s < 0 then return end              -- séquence absente : accroupi normal (touche accroupi forcée)
    return ACT_MP_CROUCH_IDLE, s
end)

---------------------------------------------------------------- autres addons
-- lp_police : un agent à genoux ou attaché n'a plus de radio, de bouton panique, ni de place sur la carte
hook.Add("LPPolice_Entrave", "LPReddition", function(ply) if R.Entrave(ply) then return true end end)

