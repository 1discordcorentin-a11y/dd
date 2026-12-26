-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/modules/arc9tweaks/sh_malfunction.lua
--[[ Applicateur : enrayage des armes ARC9.

     Meme principe que sh_overheat.lua — pilote par sh_config.lua, ce fichier ne
     contient que la mecanique. `Malfunction` est une stat lue par
     GetProcessedValue, donc l'ecrire sur la table stockee suffit.

     Comment ARC9 s'en sert (sh_jamming.lua) : apres chaque tir, RollJam tire au
     sort avec une chance de 1 / MalfunctionMeanShotsToFail. Si ca tombe, l'arme
     passe Jammed, tire a vide, et la touche de rechargement appelle UnJam au lieu
     de recharger. C'est natif, on ne fait que l'activer.

     LE PIEGE : arc9_mod_malfunction ne multiplie pas la chance, il DIVISE le
     nombre moyen de coups (sh_0_stats.lua). A 0 il devient une division par
     1e-8, donc un intervalle astronomique et zero enrayage — c'est ce qui rendait
     le systeme muet. On le remet a 1 des qu'une arme est listee. ]]

if not LimuleLib then return end

LimuleLib.ARC9Tweaks = LimuleLib.ARC9Tweaks or {}
local M = LimuleLib.ARC9Tweaks

M.Touched = M.Touched or {}

--[[ Repli d'animation.

     Aucune arme du pack n'a de "jam" ni de "fix" — elles n'ont jamais ete prevues
     pour s'enrayer. Sans repli, l'arme se bloque en silence et se debloque
     instantanement : PlayAnimation rend 0 quand l'animation manque, donc le timer
     d'UnJam se declenche dans la foulee.

     On tape dans "dryfire", que tout le monde possede : un claquement a vide,
     exactement le geste qu'on veut voir au moment ou ca coince et quand on
     manoeuvre pour degager. Le rechargement complet serait faux ici — c'est le
     repli de la surchauffe, ou il figure un changement de canon.

     Les variantes sont mappees aussi parce que TranslateAnimation ajoute ses
     propres suffixes : sans elles, un enrayage en visee jouerait l'animation
     hanche. ]]
local ANIM_FALLBACK = {
    ["jam"]         = "dryfire",
    ["jam_iron"]    = "dryfire_iron",
    ["jam_empty"]   = "dryfire_empty",
    ["fix"]         = "dryfire",
    ["fix_iron"]    = "dryfire_iron",
    ["fix_empty"]   = "dryfire_empty",
}

-- Classes enrayables au dernier passage, pour pouvoir retirer proprement.
local applied = {}

--[[ Applique la liste d'entrees { class, shots, wait } aux tables d'armes.
     Tourne sur les DEUX realms : le tirage est predit cote client (util.SharedRandom)
     et confirme cote serveur, il faut donc les memes stats des deux cotes. ]]
function M.ApplyMalfunction(entries)
    if not _G.ARC9 then return 0 end

    local wanted = {}

    for _, e in ipairs(entries or {}) do
        local class = e.class
        local swep = class and class ~= "" and weapons.GetStored(class)

        if swep then
            wanted[class] = true
            M.MarkTouched(class)

            swep.Malfunction = true
            swep.MalfunctionMeanShotsToFail = math.max(1, e.shots or 300)
            swep.MalfunctionWait = math.max(0, e.wait or 0)

            swep.MalfunctionJam = true          -- reste bloquee jusqu'au deblocage
            swep.MalfunctionNeverLastShoot = true -- jamais sur la derniere balle
            swep.MalfunctionExitSights = true   -- sort de visee, on voit que ca coince

            -- Le claquement a vide de l'arme fait un tres bon bruit d'enrayage,
            -- et il est deja monte pour chaque modele.
            if (swep.MalfunctionSound or "") == "" and (swep.DryFireSound or "") ~= "" then
                swep.MalfunctionSound = swep.DryFireSound
            end

            local anims = swep.Animations
            if anims then
                for name, srcName in pairs(ANIM_FALLBACK) do
                    if not anims[name] and anims[srcName] then
                        anims[name] = anims[srcName]
                    end
                end
            end
        end
    end

    -- Retrait des classes qu'on avait touchees et qui ne sont plus listees.
    for class in pairs(applied) do
        if not wanted[class] then
            local swep = weapons.GetStored(class)
            if swep then swep.Malfunction = false end
        end
    end

    applied = wanted
    local count = table.Count(wanted)

    --[[ L'interrupteur general d'ARC9. Repliqué, donc le serveur decide pour tout
         le monde. On ne l'ecrit que s'il a besoin de changer : c'est un reglage
         visible par l'admin dans le menu d'ARC9, autant ne pas le pietiner a
         chaque sauvegarde. Les armes non listees gardent Malfunction = false,
         le remettre a 1 ne les rend donc pas enrayables. ]]
    if SERVER then
        local cv = GetConVar("arc9_mod_malfunction")
        local target = count > 0 and 1 or 0

        if cv and cv:GetFloat() ~= target then
            cv:SetFloat(target)

            -- On relit : un echec ici ne se voit nulle part en jeu, l'arme se
            -- contente de ne jamais s'enrayer. Autant le dire tout de suite.
            if cv:GetFloat() ~= target then
                MsgC(Color(230, 90, 90), "[LimuleLib] arc9_mod_malfunction refuse la valeur "
                    .. target .. " (reste a " .. cv:GetString() .. ") : l'enrayage restera inactif.\n")
            end
        end
    end

    return count
end

