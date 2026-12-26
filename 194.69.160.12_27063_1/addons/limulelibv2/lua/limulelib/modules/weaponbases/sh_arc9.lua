-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/weaponbases/sh_arc9.lua
--[[ Adaptateur ARC9 (arc9_base).

     Reference : lua/weapons/arc9_base/. Points a connaitre :
       - Le nom de la methode est GetFiremodeName, pas GetFireModeName comme TFA j'ai failli me faire avoir.
       - Les modes de tir sont des entiers (shared.lua) : -1 automatique,
         0 surete, 1 semi, n rafale de n coups.
       - Le lance-grenades sous-canon (UBGL) vit sur Clip2 / GetMaxClip2 et
         Secondary.Ammo, exactement comme le HUD natif d'ARC9 le lit même si ça reste chelou, tfa le faisais mieux.
       - L'enrayage est natif (NetworkVar Jammed + sh_jamming.lua), donc
         GetJammed est fiable sans module tiers.
     Inerte tant qu'ARC9 n'est pas installe. ]]

if not LimuleLib or not LimuleLib.Weapons then return end

local Weapons = LimuleLib.Weapons

-- Reutilise : GetHints est appele a chaque frame par le HUD, pas la peine
-- d'allouer une table et ses entrees a chaque passage.
local hintBuffer = {}

-- CanBipod lance une TraceLine puis une TraceHull (arme a bipied, joueur
-- immobile). Le HUD le demande deux fois par image : IsBipodAvailable puis
-- GetHints. Rien ne change entre les deux appels : la reponse est gardee le
-- temps de l'image (cote client seulement).
local function canBipod(wep)
    if CLIENT then
        local frame = FrameNumber()
        if wep.LL_CanBipodFrame == frame then return wep.LL_CanBipodValue end

        local v = wep:CanBipod()
        wep.LL_CanBipodFrame, wep.LL_CanBipodValue = frame, v
        return v
    end

    return wep:CanBipod()
end

Weapons.RegisterBase("arc9", {
    Priority = 10,

    -- .ARC9 est pose sur la table de l'arme par la base. NotAWeapon exclut les
    -- entites ARC9 qui ne sont pas des armes (bancs de customisation, etc.).
    Detect = function(wep)
        return wep.ARC9 == true and wep.NotAWeapon ~= true
    end,

    GetClip = function(_, wep)
        local maxClip = wep:GetMaxClip1()
        if maxClip <= 0 then
            -- Sans chargeur (lance-roquettes, grenades) : on affiche le stock.
            local ammoType = wep:GetPrimaryAmmoType()
            local owner = wep:GetOwner()
            if ammoType ~= -1 and IsValid(owner) then
                return owner:GetAmmoCount(ammoType)
            end
        end

        return wep:Clip1()
    end,

    GetMaxClip = function(_, wep)
        return wep:GetMaxClip1()
    end,

    GetReserve = function(_, wep, ply)
        local ammoType = wep:GetPrimaryAmmoType()
        if ammoType == -1 or not IsValid(ply) then return 0 end
        if wep:GetMaxClip1() <= 0 then return 0 end -- deja affiche comme chargeur

        return ply:GetAmmoCount(ammoType)
    end,

    --[[ ARC9 ecrase le nom du mode par "SAFE" a la toute fin de GetFiremodeName
         (sh_firemodes.lua) quand la surete est mise : il fusionne deux infos
         orthogonales pour son propre HUD. Le descripteur les separe — `safe`
         porte deja la surete — donc on rend ici le mode REEL, sinon un
         consommateur ne peut pas afficher "(AUTO) (SURETE)".
         La logique de nommage reproduit celle d'ARC9 et reutilise leurs phrases,
         donc elle reste traduite. ]]
    GetFireMode = function(_, wep)
        if not wep.GetFiremodeName then return "" end

        if wep.GetSafe and wep:GetSafe() and wep.GetCurrentFiremodeTable then
            local mode = wep:GetCurrentFiremodeTable()

            if istable(mode) then
                if mode.PrintName then
                    return ARC9:GetPhrase(mode.PrintName) or mode.PrintName
                end

                local m = mode.Mode
                if m == 1 then return ARC9:GetPhrase("hud.firemode.single")
                elseif m == 0 then return ARC9:GetPhrase("hud.firemode.safe")
                elseif m and m < 0 then return ARC9:GetPhrase("hud.firemode.auto")
                elseif m and m > 1 then return tostring(m) .. "-" .. ARC9:GetPhrase("hud.firemode.burst") end
            end
        end

        return wep:GetFiremodeName() or ""
    end,

    -- UBGL : seulement si un sous-canon est effectivement monte, auquel cas la
    -- base renseigne un chargeur secondaire et un type de munition secondaire.
    GetSecondary = function(_, wep, ply)
        if not wep.GetMaxClip2 then return nil end

        local maxClip = wep:GetMaxClip2() or -1
        if maxClip <= 0 then return nil end

        local ammoType = wep.Secondary and wep.Secondary.Ammo
        if not ammoType or ammoType == "" or ammoType == "none" then return nil end

        local reserve = IsValid(ply) and ply:GetAmmoCount(ammoType) or 0

        return wep:Clip2() or 0, maxClip, reserve
    end,

    IsSecondaryActive = function(_, wep)
        return wep.GetUBGL ~= nil and wep:GetUBGL() == true
    end,

    IsJammed = function(_, wep)
        return wep.GetJammed ~= nil and wep:GetJammed() == true
    end,

    --[[ "Une action est en cours", au sens ou le HUD doit rester eveille.

         Le TIR en fait partie : c'est l'equivalent du GetStatus() non nul de
         TFA, et sans lui le HUD ne se reveille pas quand on tire. On lit
         GetNextPrimaryFire, qui reste dans le futur pendant toute une rafale,
         plutot que StillWaiting() qui engloberait aussi le rangement d'arme et
         les verrous d'animation. ]]
    IsBusy = function(_, wep)
        if wep:GetNextPrimaryFire() > CurTime() then return true end
        if wep.GetReloading and wep:GetReloading() then return true end
        if wep.GetCustomize and wep:GetCustomize() then return true end
        if wep.GetInspecting and wep:GetInspecting() then return true end

        return false
    end,

    IsBipodDeployed = function(_, wep)
        return wep.GetBipod ~= nil and wep:GetBipod() == true
    end,

    -- CanBipod renvoie nil (pas false) quand c'est non : on normalise.
    IsBipodAvailable = function(_, wep)
        if not wep.CanBipod then return false end
        return canBipod(wep) == true
    end,

    --[[ Aides contextuelles, reprises de GetWeaponCapabilities / GetHintsTable
         d'ARC9 (arc9/client/cl_hud.lua). On ne garde que les trois qui apprennent
         quelque chose d'utile en jeu : inspecter, frapper, changer de mode et
         retenir son souffle sont de la decouverte, du bruit permanent une fois les
         touches connues.

         Chaque bind a un repli, exactement comme ARC9 : si la touche dediee n'est
         pas assignee, la base accepte une combinaison de secours, et afficher la
         mauvaise serait pire que ne rien afficher. ]]
    GetHints = function(_, wep)
        local out = hintBuffer
        table.Empty(out)

        local bound = ARC9.GetKeyIsBound

        --[[ Enrayage : la touche de rechargement DEBLOQUE au lieu de recharger
             (sh_reload.lua intercepte), donc il faut le dire — sinon on martele R
             en croyant remettre un chargeur.

             Silence sur une arme a surchauffe : la chaleur y provoque le meme
             blocage mais ARC9 le degage seul en refroidissant, il n'y a rien a
             faire. La jauge le raconte deja mieux. ]]
        if wep.GetJammed and wep:GetJammed()
            and not (wep.GetProcessedValue and wep:GetProcessedValue("Overheat", true)) then
            out[#out + 1] = { binds = { "+reload" }, action = "Débloquer l'arme", alert = true }
        end

        -- Cycle manuel : l'arme REFUSE de tirer tant qu'on n'a pas recycle.
        -- Marque en alerte, elle doit rester visible meme HUD estompe.
        if wep.GetNeedsCycle and wep:GetNeedsCycle()
            and wep.ShouldManualCycle and wep:ShouldManualCycle() then
            out[#out + 1] = { binds = { "+reload" }, action = "Recharger la chambre", alert = true }
        end

        -- Bipied : la touche depend de l'etat, +back pour replier comme chez ARC9.
        if wep.GetBipod and wep:GetBipod() then
            out[#out + 1] = { binds = { "+back" }, action = "Replier le bipied" }
        elseif wep.CanBipod and canBipod(wep) == true then
            out[#out + 1] = { binds = { "+attack2" }, action = "Déployer le bipied" }
        end

        local inSights = wep.GetInSights and wep:GetInSights()

        -- Sous-canon : hors visee seulement, comme ARC9.
        if not inSights and wep.GetValue and wep:GetValue("UBGL") then
            out[#out + 1] = (bound and bound("+arc9_ubgl"))
                and { binds = { "+arc9_ubgl" }, action = "Lance-grenades" }
                or { binds = { "+use", "+attack2" }, action = "Lance-grenades" }
        end

        -- Changer d'optique : en visee, et seulement s'il y en a plusieurs.
        if inSights and istable(wep.MultiSightTable) and #wep.MultiSightTable > 1 then
            out[#out + 1] = (bound and bound("+arc9_switchsights"))
                and { binds = { "+arc9_switchsights" }, action = "Changer d'optique" }
                or { binds = { "+use", "invnext" }, action = "Changer d'optique" }
        end

        return out
    end,

    -- Fraction 0-1 + verrouillage, ou nil si l'arme n'a pas de surchauffe.
    -- Aucune arme du pack Day of Infamy n'en declare, donc c'est inerte tant
    -- qu'un pack qui l'utilise n'est pas monte.
    GetHeat = function(_, wep)
        if not wep.GetProcessedValue or not wep:GetProcessedValue("Overheat", true) then return nil end

        local capacity = wep:GetProcessedValue("HeatCapacity", true) or 0
        if capacity <= 0 then return nil end

        local amount = wep.GetHeatAmount and wep:GetHeatAmount() or 0
        local locked = wep.GetHeatLockout ~= nil and wep:GetHeatLockout() == true

        return math.Clamp(amount / capacity, 0, 1), locked
    end,

    -- La surete d'ARC9 est une NetworkVar dediee (ToggleSafety / GetSafe), pas
    -- le mode de tir 0 : shared.lua liste bien un mode 0 "Safe" mais precise
    -- juste a cote "Don't use this for safety". On garde quand meme le mode 0
    -- en secours, pour une arme qui en declarerait un dans ses Firemodes.
    IsSafe = function(_, wep)
        if wep.GetSafe and wep:GetSafe() then return true end

        return wep.GetCurrentFiremode ~= nil and wep:GetCurrentFiremode() == 0
    end,
})

