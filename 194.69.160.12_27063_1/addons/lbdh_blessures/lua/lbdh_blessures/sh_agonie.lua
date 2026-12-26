-- oink.industries
-- lua source: addons/lbdh_blessures/lua/lbdh_blessures/sh_agonie.lua
-- ============================================================
-- LBDH Blessures - Effets physiques des blessures
-- (ralentissement sous 30 PV, mise à terre pendant l'agonie)
--
-- Pour la mise à terre on réutilise l'addon prone
-- (military_stuff/lua/prone_lbdh) plutôt que de rejouer les
-- animations nous-mêmes : il gère déjà le hull, le view offset,
-- la vitesse et la prédiction.
-- On ne touche pas à ses fichiers (dupliqués par le GMA workshop,
-- cf. conflit CRC) : on passe uniquement par son API publique.
-- ============================================================

LBDH_BLESSURES = LBDH_BLESSURES or {}

function LBDH_BLESSURES.EnAgonie(ply)
    return IsValid(ply)
        and ply:IsPlayer()
        and ply:Alive()
        and ply:GetNWBool("LBDH_Agonie", false)
end

local EnAgonie = LBDH_BLESSURES.EnAgonie

-- ------------------------------------------------------------
-- Ralentissement progressif dès le seuil d'hémorragie.
--
-- On clampe dans SetupMove (prédit, shared) plutôt que de toucher
-- SetWalkSpeed/SetRunSpeed : ces valeurs appartiennent à DarkRP et
-- aux spécialités, les écraser ferait perdre la vitesse du job au
-- moment de restaurer.
-- ------------------------------------------------------------

hook.Add("SetupMove", "LBDH_Blessures_Ralenti", function(ply, mv)
    if not IsValid(ply) or not ply:Alive() then return end

    local cfg = LBDH_BLESSURES.Config
    local hp = ply:Health()
    if hp > cfg.SeuilSaignement then return end

    -- Le prone impose déjà sa propre vitesse (agonie ou mise à terre
    -- volontaire) : on le laisse décider, sinon le résultat dépendrait
    -- de l'ordre d'exécution des hooks SetupMove.
    if ply.IsProne and ply:IsProne() then return end

    local plage = cfg.SeuilSaignement - cfg.SeuilAgonie
    local frac = plage > 0 and math.Clamp((hp - cfg.SeuilAgonie) / plage, 0, 1) or 0
    local facteur = Lerp(frac, cfg.VitesseMinBlesse, 1)

    mv:SetMaxSpeed(mv:GetMaxSpeed() * facteur)
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * facteur)
end)

-- ------------------------------------------------------------
-- Impossible de se relever tant qu'on agonise.
-- Hook shared : client et serveur doivent voir la même chose,
-- prone.CanExit est consulté depuis SetupMove (prédit).
-- ------------------------------------------------------------

hook.Add("prone.CanExit", "LBDH_Blessures_BloqueRelever", function(ply)
    if EnAgonie(ply) then return false end
end)

-- ------------------------------------------------------------
-- Plus aucune action offensive une fois au sol.
-- (le blocage d'armes par PV couvre déjà principale/secondaire,
--  ici on ferme aussi la mêlée, les poings et le rechargement)
-- ------------------------------------------------------------

hook.Add("StartCommand", "LBDH_Blessures_AgonieInputs", function(ply, cmd)
    if not EnAgonie(ply) then return end

    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    cmd:RemoveKey(IN_RELOAD)
    cmd:RemoveKey(IN_SPEED)
end)

-- ------------------------------------------------------------
-- Mise à terre : on passe par prone.Request(), la voie prédite
-- (identique à la touche du joueur). Appeler prone.Enter côté
-- serveur seul désynchroniserait la prédiction.
-- ------------------------------------------------------------

if CLIENT then
    local prochainEssai = 0

    hook.Add("Think", "LBDH_Blessures_MiseATerre", function()
        local ply = LocalPlayer()
        if not EnAgonie(ply) then return end
        if not LBDH_BLESSURES.Config.MettreATerre then return end

        -- L'addon prone charge après nous (military_stuff > lbdh_blessures)
        if not prone or not isfunction(prone.Request) or not ply.IsProne then return end

        -- IsProne() couvre aussi la transition : pas de spam d'impulse.
        if ply:IsProne() then return end

        if CurTime() < prochainEssai then return end
        prochainEssai = CurTime() + 1

        -- CanEnter refuse en l'air / dans l'eau : on retentera au prochain essai.
        if prone.CanEnter(ply) then
            prone.Request()
        end
    end)
end

