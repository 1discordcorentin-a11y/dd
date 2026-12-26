-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/tool_rank_restrictions/sh_init.lua
--[[---------------------------------------------------------------------------
LBDH — Dérogations d'accès aux outils (médecins, Animateurs)

Donne l'Advanced Duplicator aux médecins des deux camps quel que soit leur
grade SAM, et l'Advanced Duplicator + le Textscreen au grade Animateur quel
que soit son job.

CE FICHIER EST PARTAGÉ (sh_), ET C'EST ESSENTIEL.

  Le toolgun teste CanTool des DEUX côtés : gmod_tool/shared.lua appelle
  gamemode.Call("CanTool", ...) dans PrimaryAttack/SecondaryAttack/Reload, et
  le menu Outils appelle hook.Run("CanTool", ..., 4) pour griser l'entrée.
  Le hook de restriction de SAM (sam/sh_restrictions.lua) est lui aussi posé
  sur les deux réalms — il gère explicitement le cas CLIENT pour afficher son
  message « You don't have permission to use this tool. »

  Donc un refus côté CLIENT court-circuite tout : le clic n'atteint jamais le
  serveur. Une dérogation posée uniquement dans sv_init.lua est invisible pour
  le client et ne débloque rien. C'est le bug qu'avait la première version.

Pourquoi ce n'est pas un simple hook CanTool qui renvoie true :

  Le hook de SAM ("SAM.Module.Restrictions") renvoie false quand le grade n'a
  pas la permission de l'outil. Or GMod (hook.Call) s'arrête au PREMIER hook
  qui renvoie une valeur non-nil, et l'ordre d'itération n'est PAS garanti. Un
  second hook renvoyant true serait donc en course avec le false de SAM : il
  gagnerait ou perdrait selon l'ordre, de façon imprévisible.

  La seule voie déterministe est d'ENVELOPPER le hook de SAM : nos dérogations
  sont testées d'abord, sinon on rend la main à la logique SAM d'origine.
  Comme SAM ré-enregistre son hook quand un admin change les réglages de
  restriction, on ré-enveloppe périodiquement (coût négligeable : une
  comparaison toutes les 15 s). Si SAM n'a aucun hook (restrictions
  désactivées), il n'y a rien à contourner et rien à faire.
---------------------------------------------------------------------------]]

-- Outils que les Animateurs gardent quel que soit leur job et leur grade SAM
-- (ils construisent les evenements).
local animateurAllowedTools = {
    ["advdupe2"]   = true,
    ["textscreen"] = true,
}

-- Jobs médecin (champ 'command'), US et Allemagne, tous paliers.
-- Les specialites d'escouade Combat Medic / Sanitater ont ete remplacees par
-- Grenadier / Sturmtruppe : il ne reste que les jobs du Service de Sante.
local medicCommands = {
    -- US
    ["bra"] = true,                 -- Brancardier
    ["inf"] = true,                 -- Infirmiers
    ["doc"] = true,                 -- Docteur
    -- Allemagne
    ["krknt"] = true,                -- Krankenträger
    -- "krkns" ne correspondait à aucun job : la command du Krankenpfleger est
    -- "krknpf" (jobs.lua, TEAM_KRKNS). L'infirmier allemand n'avait donc jamais
    -- sa dérogation Advanced Duplicator.
    ["krknpf"] = true,               -- Krankenpfleger
    ["dkt"] = true,                  -- Doktor
}

-- Outils débloqués pour les médecins malgré une éventuelle restriction SAM.
local medicAllowedTools = {
    ["advdupe2"] = true,
}

-- Toute la branche animation (animateur_junior, animateur, animateur_senior,
-- responsable_animation) : reconnaissance par le groupe brut.
local function IsAnimateurAllowed(ply, tool)
    if not IsValid(ply) or not animateurAllowedTools[tool] then return false end
    return string.find(string.lower(ply:GetUserGroup() or ""), "anim", 1, true) ~= nil
end

-- Vrai si le joueur bénéficie d'une des dérogations (médecin ou Animateur).
-- Global : sv_init.lua s'en sert pour ne pas re-bloquer un outil dérogé au
-- titre de la restriction par job.
function LBDH_IsToolOverridden(ply, tool)
    if not IsValid(ply) then return false end

    if IsAnimateurAllowed(ply, tool) then return true end
    if not medicAllowedTools[tool] then return false end

    local job = RPExtraTeams and RPExtraTeams[ply:Team()]
    return job ~= nil and medicCommands[job.command] == true
end

-- Notre wrapper courant, pour reconnaître si le hook en place est déjà le nôtre.
local samWrapper

local function WrapSAMRestrictions()
    local current = (hook.GetTable().CanTool or {})["SAM.Module.Restrictions"]

    -- Pas de hook SAM (restrictions désactivées) ou déjà enveloppé par nous.
    if not current or current == samWrapper then return end

    local samOriginal = current

    samWrapper = function(ply, tr, tool, ...)
        if LBDH_IsToolOverridden(ply, tool) then return true end
        return samOriginal(ply, tr, tool, ...)
    end

    hook.Add("CanTool", "SAM.Module.Restrictions", samWrapper)
end

-- SAM pose son hook via un timer.Simple(5) au chargement, puis à chaque
-- changement de réglage. Un tick régulier garde notre enveloppe en place sans
-- se coupler à l'interne de SAM.
timer.Create("LBDH_ToolOverride_KeepWrapped", 15, 0, WrapSAMRestrictions)
timer.Simple(10, WrapSAMRestrictions)

