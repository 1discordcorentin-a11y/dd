-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/mugen_reclusion.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

local JUTSU_ID = "mugen_reclusion"

if SERVER then

    -- LE DUEL, UNE SEULE FICHE POUR LES DEUX. Tout ce qu'il pose est note dedans et defait par une seule fonction, quelle
    -- que soit la sortie : duree, mort de l'un ou de l'autre, deconnexion, changement de personnage, nettoyage de la carte.
    -- L'ancienne fin reposait sur des minuteries au nom du lanceur : a SA mort, ses 1000 PV max en plus, sa minuterie de
    -- fin et la pression restaient en place jusqu'au bout des vingt secondes.
    --
    -- L'isolement (rien du dehors ne les atteint ni ne les trahit, et inversement) : ark_core/mondes.
    local DUELS = {}             -- [joueur] = fiche { a = lanceur, v = adversaire, jeton, idx, ancienMax, nouveauMax }
    local SON_VIDE = "ambient/atmosphere/underground_hall_loop1.wav"
    local PoserVitesses, RetirerVitesses     -- poussees directes, duel non isole (plus bas, apres HorsDuelRefuse)

    local function Isole()
        return ARK_MONDES ~= nil and (tonumber(ARK_E and ARK_E("monde_mugen_isole")) or 0) ~= 0
    end

    local function PersoDe(p) return p.Ark_CharacterData and p.Ark_CharacterData.ark_char_id end

    --- Rend le maximum d'avant le duel. Vrai si le bonus etait encore affiche.
    local function RendreMax(d)
        local a = d.a
        if a:GetNWInt("Ark_MaxHP", 0) ~= d.nouveauMax or a.Ark_EquipAppliedMaxHP == d.nouveauMax then return false end
        a.Ark_MaxHP = d.ancienMax
        a:SetNWInt("Ark_MaxHP", d.ancienMax)
        if ARK_GetHP(a) > d.ancienMax then ARK_SetHP(a, d.ancienMax) end
        return true
    end

    -- 29/12/2026 : une forme ou un clone lance dans le duel retient le maximum augmente et le repose a sa propre fin,
    -- apres celle du duel. Le bonus est alors rendu a ce moment-la (un quart d'heure au plus, meme personnage).
    local function RendreMaxPlusTard(d)
        local nom, fin, perso = "ArkMugenRealm_Max_" .. d.idx, CurTime() + 900, PersoDe(d.a)
        timer.Create(nom, 0.5, 0, function()
            if not IsValid(d.a) or CurTime() > fin or PersoDe(d.a) ~= perso or d.perso ~= perso or RendreMax(d) then
                timer.Remove(nom)
            end
        end)
    end

    local function Fin(d)
        if not d or d.fini then return end
        d.fini = true
        timer.Remove("ArkMugenRealm_" .. d.idx)
        timer.Remove("ArkMugenRealm_DoT_" .. d.idx)
        for p, f in pairs(DUELS) do if f == d then DUELS[p] = nil end end
        if not d.jeton then RetirerVitesses() end

        local a, v = d.a, d.v
        -- les boucles d'abord, le monde ensuite : le dehors les revoit et les reentend a partir d'ici
        for _, p in ipairs({ a, v }) do
            if IsValid(p) then p:StopSound(SON_VIDE) end
        end
        if d.jeton then ARK_MONDES.Fermer(d.jeton) end

        for _, p in ipairs({ a, v }) do
            if IsValid(p) then
                p:SetCollisionGroup(COLLISION_GROUP_PLAYER)
                p:SetNWBool("InMugenRealm", false)
                p.ArkMugenRealmTarget = nil
                p.ArkMugenRealmEnd = nil
                p:EmitSound("ambient/energy/zap9.wav")
            end
        end

        if not IsValid(a) then return end
        ARK_StopDuration(a, JUTSU_ID)
        if d.ancienMax then
            a.ArkMugenOldMaxHP = nil
            -- seulement si c'est encore le bonus du vide : un personnage charge entre-temps a pose ses propres PV
            if not RendreMax(d) then RendreMaxPlusTard(d) end
        end
    end

    local function EnterDeathRealm(ply, target, duration)
        -- deja dans le vide (l'un des deux) : l'ancien duel finit d'abord
        Fin(DUELS[ply])
        Fin(DUELS[target])

        local d = { a = ply, v = target, idx = ply:EntIndex() }
        DUELS[ply], DUELS[target] = d, d

        ply.ArkMugenRealmTarget = target
        target.ArkMugenRealmTarget = ply

        ply.ArkMugenRealmEnd = CurTime() + duration
        target.ArkMugenRealmEnd = CurTime() + duration

        ply:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        target:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

        ply:SetNWBool("InMugenRealm", true)
        target:SetNWBool("InMugenRealm", true)

        -- AVANT le son du vide : il ne s'entend que dedans
        if Isole() then
            d.jeton = ARK_MONDES.Ouvrir(ply, target, duration, function() Fin(d) end)
        end
        if not d.jeton then PoserVitesses() end

        if d.jeton then
            ply:EmitSound(SON_VIDE, 100, 40)
            target:EmitSound(SON_VIDE, 100, 40)
        else
            -- report staff 22/12 (Kanban absent) : duel non isole, la boucle du vide (niveau 100) s'entendait de tout le
            -- quartier et trahissait les deux duellistes. Elle ne s'entend plus que dedans, comme dans le monde isole.
            local f = RecipientFilter()
            f:AddPlayer(ply)
            f:AddPlayer(target)
            ply:EmitSound(SON_VIDE, 100, 40, 1, CHAN_AUTO, 0, 0, f)
            target:EmitSound(SON_VIDE, 100, 40, 1, CHAN_AUTO, 0, 0, f)
        end

        ARK_StartDuration(ply, JUTSU_ID, "Réclusion du Vide", duration, {150, 80, 200})

        timer.Create("ArkMugenRealm_" .. d.idx, duration, 1, function() Fin(d) end)

        local dotDamage = 50

        local tree = ARK_CLANS_SV.GetJutsu("Mugen", JUTSU_ID)
        local lvl  = ARK_GetJutsuLevel(ply, JUTSU_ID) or 1
        local cfg  = tree.levels[lvl]
        if cfg and cfg.dot_damage then dotDamage = cfg.dot_damage end

        timer.Create("ArkMugenRealm_DoT_" .. d.idx, 1, duration, function()
            if not d.fini and IsValid(ply) and IsValid(target) and target:GetNWBool("InMugenRealm", false) then

                if CombatDamage then
                    -- la pression du vide n'est pas un coup de l'adversaire (ark_core/mondes : controles sans auteur)
                    if ARK_MONDES then ARK_MONDES.Pression = true end
                    local ok, err = pcall(CombatDamage.ApplyJutsu, CombatDamage, ply, target, dotDamage)
                    if ARK_MONDES then ARK_MONDES.Pression = nil end
                    if not ok then ErrorNoHalt("[MUGEN] pression du vide : " .. tostring(err) .. "\n") end
                else
                    local dmg = DamageInfo()
                    dmg:SetDamage(dotDamage)
                    dmg:SetAttacker(ply)
                    dmg:SetInflictor(ply)
                    dmg:SetDamageType(DMG_DISSOLVE)
                    target:TakeDamageInfo(dmg)
                end
            else
                timer.Remove("ArkMugenRealm_DoT_" .. d.idx)
            end
        end)

        if ply.Ark_MaxHP then
            -- Snapshot sur la NWVar : c'est ELLE qui porte le max reel, couche
            -- equipement (vitalite) comprise. Le champ Lua ne contenait que la
            -- base de grade : l'aller-retour dans le domaine effacait donc la
            -- vitalite des objets equipes, definitivement.
            local curMax = ply:GetNWInt("Ark_MaxHP", ply.Ark_MaxHP)
            ply.ArkMugenOldMaxHP = curMax
            d.ancienMax = curMax
            d.perso = PersoDe(ply)

            local newMax = curMax + 1000
            d.nouveauMax = newMax
            ply.Ark_MaxHP = newMax
            ply:SetNWInt("Ark_MaxHP", newMax)

            ARK_AddHP(ply, 1000)
        end
    end

    --- Ferme le duel de ce joueur (lanceur ou adversaire), pour les deux. Appelee aussi par sv_effect_cleanup.
    function ExitDeathRealm(ply, autre)
        Fin(ply ~= nil and DUELS[ply] or nil)
        Fin(autre ~= nil and DUELS[autre] or nil)
    end

    local function Sortie(p) Fin(DUELS[p]) end
    hook.Add("PlayerDeath",             "ArkMugenRealm_Death", Sortie)
    hook.Add("PlayerSilentDeath",       "ArkMugenRealm_Death", Sortie)
    hook.Add("PlayerSpawn",             "ArkMugenRealm_Spawn", Sortie)
    hook.Add("ARK_OnCharacterSelected", "ArkMugenRealm_Perso", Sortie)
    -- sans prefixe Ark_ : le planificateur de deconnexion differe les hooks ainsi prefixes, il faut agir tout de suite
    hook.Add("PlayerDisconnected",      "MugenReclusion_Deco", Sortie)
    hook.Add("PostCleanupMap",          "ArkMugenRealm_Carte", function()
        local liste = {}
        for _, d in pairs(DUELS) do liste[#liste + 1] = d end
        for _, d in ipairs(liste) do Fin(d) end
    end)

    hook.Add("OnEntityCreated", "ArkMugenRealm_IsolateJutsus", function(ent)

        timer.Simple(0, function()
            if not IsValid(ent) then return end

            local owner = ent:GetOwner()
            if not IsValid(owner) or not owner:IsPlayer() then return end

            if owner:GetNWBool("InMugenRealm", false) then
                ent:SetNWBool("InMugenRealm", true)
                ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
            end
        end)
    end)

    hook.Add("SetupPlayerVisibility", "ArkMugenRealm_PVS", function(ply, viewEntity)
        if ply:GetNWBool("InMugenRealm", false) then
            local target = ply.ArkMugenRealmTarget
            if IsValid(target) then AddOriginToPVS(target:GetPos()) end
        end
    end)

    local function IsSameSquad(a, b)
        local find = _G.ARK_FindPlayerSquad
        if not find then return false end
        local sa = find(a)
        return sa ~= nil and sa == find(b)
    end

    -- Acquisition assistée : gros hull le long de la visée + fallback cône (avec LOS).
    -- Rend le ciblage facile (plus besoin de viser pile le hitbox) et ignore TOUJOURS
    -- les coéquipiers d'escouade, soi-même, et les joueurs déjà dans le vide.
    local function FindRealmTarget(ply, range)
        local eye = ply:EyePos()
        local aim = ply:GetAimVector()

        local hull = util.TraceHull({
            start  = eye,
            endpos = eye + aim * range,
            mins   = Vector(-24, -24, -24),
            maxs   = Vector(24, 24, 24),
            filter = ply,
            mask   = MASK_SHOT,
        })
        local hit = hull.Entity
        -- Le domaine coupe la victime du combat : plus de collisions, plus de
        -- degats echanges avec l'exterieur, monde remplace. Une perception
        -- assez forte ne s'y laisse pas enfermer.
        if IsValid(hit) and hit:IsPlayer() and hit:Alive()
           and hit ~= ply and not IsSameSquad(ply, hit) and not (ARK_AlliesProteges and ARK_AlliesProteges(ply, hit))
           and not hit:GetNWBool("InMugenRealm", false)
           and not (ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(hit)) then
            return hit
        end

        -- Ennemi le plus proche de la LIGNE de visée (distance perpendiculaire), pas du
        -- bout de la trace. On projette chaque candidat sur le rayon (along) puis on mesure
        -- son écart latéral ; on garde le mieux aligné dans la tolérance.
        local best, bestLateral = nil, math.huge
        local TOL = 150   -- tolérance latérale autour de la visée (u)

        for _, t in ipairs(player.GetAll()) do
            local eligible = t ~= ply and t:Alive()
                and not IsSameSquad(ply, t) and not (ARK_AlliesProteges and ARK_AlliesProteges(ply, t))
                and not t:GetNWBool("InMugenRealm", false)
                and not (ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(t))

            if eligible then
                local center = t:WorldSpaceCenter()
                local along  = (center - eye):Dot(aim)     -- distance le long de la visée
                if along > 0 and along <= range then
                    local lateral = center:Distance(eye + aim * along)  -- écart perpendiculaire
                    if lateral < TOL and lateral < bestLateral then
                        local los = util.TraceLine({
                            start  = eye,
                            endpos = center,
                            filter = { ply, t },
                            mask   = MASK_SOLID,
                        })
                        if not los.Hit then
                            bestLateral = lateral
                            best = t
                        end
                    end
                end
            end
        end

        return best
    end

    ARK_JUTSU_HANDLER[JUTSU_ID] = function(ply)
        if not IsValid(ply) then return end

        local tree = ARK_CLANS_SV.GetJutsu("Mugen", JUTSU_ID)
        local lvl  = ARK_GetJutsuLevel(ply, JUTSU_ID) or 1
        local cfg  = tree.levels[lvl]

        -- Ciblage assisté : escouade ignorée, hitbox facile à viser.
        local target = FindRealmTarget(ply, cfg.range)
        if not IsValid(target) then
            return
        end

        if ARK_IsOnCooldown(ply, JUTSU_ID) then
            return
        end

        if ARK_GetChakra(ply) < cfg.chakra_cost then
            return
        end

        if not ARK_TryConsumeChakra(ply, cfg.chakra_cost) then return end
        ARK_SetJutsuCooldown(ply, JUTSU_ID, cfg.cooldown)

        if ARK_ANIM then ARK_ANIM:Play(ply, "attack_magic") end

        EnterDeathRealm(ply, target, cfg.duration)
    end

    local function GetRealAttacker(ent)
        if not IsValid(ent) then return nil end
        if ent:IsPlayer() then return ent end

        local owner = ent:GetOwner()
        if IsValid(owner) and owner:IsPlayer() then return owner end

        return ent
    end

    hook.Add("EntityTakeDamage", "ArkMugenRealm_DamageLogic", function(target, dmginfo)
        if not target:IsPlayer() then return end
        -- duel isole : ark_core/mondes tranche (deux duels en meme temps compris)
        if DUELS[target] and DUELS[target].jeton then return end

        local attackerEnt = dmginfo:GetAttacker()
        local realAttacker = GetRealAttacker(attackerEnt)

        if not IsValid(realAttacker) or not realAttacker:IsPlayer() then

            if target:GetNWBool("InMugenRealm", false) then

                 if dmginfo:IsFallDamage() then return end
                 dmginfo:SetDamage(0)
                 return true
            end
            return
        end

        local targetIn = target:GetNWBool("InMugenRealm", false)
        local attackerIn = realAttacker:GetNWBool("InMugenRealm", false)

        if targetIn then
            -- l'adversaire du duel, et lui seul (deux duels en meme temps se touchaient par ici)
            if realAttacker ~= target and target.ArkMugenRealmTarget ~= realAttacker then

                dmginfo:SetDamage(0)
                return true
            end
        end

        if not targetIn then
            if attackerIn then

                dmginfo:SetDamage(0)
                return true
            end
        end
    end)

    -- POUSSEES, CONTROLES ET RALENTISSEMENTS : LA REGLE DES DEGATS (04/12/2026, « on peut me bump dans mon monde, me
    -- slow »). Duel non isole (monde_mugen_isole a 0, le reglage livre) : seuls les degats etaient refuses entre le vide
    -- et le dehors. Un joueur du dehors poussait, etourdissait, ralentissait un duelliste, et un duelliste ceux du dehors.
    -- Meme regle qu'au-dessus : dans le vide on n'est atteint que par son adversaire (et soi-meme), et on n'atteint que
    -- lui. Duel isole : ark_core/mondes tranche deja. Auteur absent de l'appel (ARK_ApplySlow n'en a jamais) : lu dans la
    -- pile comme le font les mondes ; introuvable, admis comme avant.
    local function JoueurDe(e)
        if not IsValid(e) then return nil end
        if ARK_MONDES and ARK_MONDES.Proprietaire then return ARK_MONDES.Proprietaire(e) end
        local p = GetRealAttacker(e)
        if IsValid(p) and p:IsPlayer() then return p end
        return nil
    end

    -- report staff 22/12 (Kanban absent) : « L'utilisateur du monde Mugen peut toujours subir des stuns et des
    -- ralentissements. » Un controle dont l'auteur n'etait ni annonce ni lisible dans la pile (minuterie, Think d'une
    -- entite, piege qui se declenche plus tard) etait ADMIS sur un duelliste : c'est par la que passaient les
    -- etourdissements et ralentissements du dehors. Meme regle que le monde isole (ARK_MONDES.ControleRefuse) : sur un
    -- duelliste, un controle sans auteur connu n'est admis que si le duel vient d'agir (l'adversaire vient de le toucher,
    -- ou l'un des deux vient de lancer une technique) ; sinon refuse.
    local FENETRE_CONTROLE = 1.5

    local function DuelVientDAgir(cible, dc)
        local depuis = CurTime() - FENETRE_CONTROLE
        if (cible.Ark_LastCastTime or 0) > depuis then return true end
        if dc.coup and (dc.coup[cible] or 0) > depuis then return true end
        local adv = (dc.a == cible) and dc.v or dc.a
        return IsValid(adv) and (adv.Ark_LastCastTime or 0) > depuis
    end

    -- `inconnuRefuse` : controle (etourdissement, poussee, ralentissement) ; sans lui (enveloppes), seule une pile qui
    -- prouve le dehors refuse, comme avant.
    local function HorsDuelRefuse(cible, auteur, inconnuRefuse)
        if next(DUELS) == nil or not IsValid(cible) then return false end
        local dc = DUELS[cible]
        local p = JoueurDe(auteur)
        if p == nil then
            -- (pendant un duel seulement : un duelliste peut aussi ralentir quelqu'un du dehors)
            p = ARK_MONDES and ARK_MONDES.AuteurPile and ARK_MONDES.AuteurPile(cible) or nil
            if p == nil or not p:IsPlayer() then
                if inconnuRefuse and dc and not dc.jeton and not dc.fini then return not DuelVientDAgir(cible, dc) end
                return false
            end
        end
        local da = DUELS[p]
        if (dc and dc.jeton) or (da and da.jeton) then return false end
        return da ~= dc
    end

    -- Le coup de l'adversaire (pas la pression du vide, pas un tick de brulure : ce hook ne voit pas les ticks).
    hook.Add("ARK_OnPlayerDamaged", "ArkMugenRealm_CoupDuel", function(cible, _, attaquant)
        local dc = DUELS[cible]
        if not dc or dc.jeton or (ARK_MONDES and ARK_MONDES.Pression) then return end
        local p = JoueurDe(attaquant)
        if p == nil or p == cible or DUELS[p] ~= dc then return end
        dc.coup = dc.coup or {}
        dc.coup[cible] = CurTime()
    end)

    hook.Add("ARK_CC_Refuser", "ArkMugenRealm_HorsDuel", function(cible, _, _, _, auteur)
        if HorsDuelRefuse(cible, auteur, true) then return true end
    end)
    hook.Add("ARK_Knockback_Refuser", "ArkMugenRealm_HorsDuel", function(cible, _, auteur)
        if HorsDuelRefuse(cible, auteur, true) then return true end
    end)
    -- (report staff 22/12) l'auteur annonce par ARK_ApplySlow est enfin lu : avant, seule la pile comptait
    hook.Add("ARK_Slow_Refuser", "ArkMugenRealm_HorsDuel", function(cible, _, _, _, auteur)
        if HorsDuelRefuse(cible, auteur, true) then return true end
    end)

    -- POUSSEES DIRECTES (04/12/2026, decision Toshi). Beaucoup de techniques poussent par SetVelocity, SetLocalVelocity
    -- ou SetAbsVelocity sur la victime, sans passer par ARK_ApplyKnockback : le crochet du dessus ne les voit pas. Meme
    -- mecanisme que les enveloppes du monde isole (ark_core/mondes/sv_mondes.lua) : le temps d'un duel NON isole
    -- seulement, ces trois methodes du joueur sont enveloppees ; l'auteur est lu dans la pile (HorsDuelRefuse). Admis :
    -- le joueur lui-meme (dash, saut, ses propres techniques), son adversaire, un auteur introuvable. Refuses : du dehors
    -- vers un duelliste, d'un duelliste vers le dehors, d'un duel a l'autre.
    -- AUCUN COUT HORS DUEL : posees a l'ouverture du premier duel non isole, rendues a la fin du dernier.
    local PLAYER_META, ENTITY_META = FindMetaTable("Player"), FindMetaTable("Entity")
    local VITESSES = { "SetVelocity", "SetLocalVelocity", "SetAbsVelocity" }
    local enveloppes = {}
    local vitessesActives = false    -- une enveloppe restee dans la chaine (re-enveloppee par les mondes) ne fait rien

    local function GardeVitesse(base)
        return function(self, ...)
            if vitessesActives and next(DUELS) ~= nil and HorsDuelRefuse(self, nil) then return end
            return base(self, ...)
        end
    end

    -- report staff 22/12 (Kanban absent) : des techniques etourdissent sans ARK_CC ni Ark_Stun, en posant elles-memes un
    -- drapeau de contrainte ou Freeze(true). Memes enveloppes que le monde isole (GardePose, GardeDrapeau de
    -- ark_core/mondes/sv_mondes.lua), memes drapeaux que sa liste CONTRAINTES (garder les deux listes ensemble) : seule
    -- la POSE est refusee, et seulement quand la pile prouve qu'elle vient du dehors ; le retrait passe toujours.
    local CONTRAINTES = { IsStunned = true, Ark_Stunned = true, Ark_TaijutsuLocked = true, Ark_ChakraBlock = true,
        Ark_Carried = true, Nuibari_Stunned = true, Ark_FutonBarriereVent = true, Ark_HozukiPuddleBlocked = true,
        Ark_Jutsu_Silenced = true, ARK_Silenced = true, ArkEA_Frozen = true, Ark_Komyoton2_ActionLock = true,
        Ark_MugenResonance = true }

    local function GardePose(base)          -- Freeze(true) seulement
        return function(self, oui, ...)
            if oui and vitessesActives and next(DUELS) ~= nil and HorsDuelRefuse(self, nil) then return end
            return base(self, oui, ...)
        end
    end

    local function GardeDrapeau(base)
        return function(self, cle, v, ...)
            if v == true and vitessesActives and CONTRAINTES[cle] and next(DUELS) ~= nil and HorsDuelRefuse(self, nil) then
                return
            end
            return base(self, cle, v, ...)
        end
    end

    local GARDES = { SetVelocity = GardeVitesse, SetLocalVelocity = GardeVitesse, SetAbsVelocity = GardeVitesse,
        Freeze = GardePose, SetNWBool = GardeDrapeau }
    VITESSES[#VITESSES + 1] = "Freeze"
    VITESSES[#VITESSES + 1] = "SetNWBool"

    PoserVitesses = function()
        vitessesActives = true
        if #enveloppes > 0 then return end
        for _, cle in ipairs(VITESSES) do
            local avant = rawget(PLAYER_META, cle)
            local base = avant
            if base == nil then base = ENTITY_META[cle] end
            if isfunction(base) then
                local f = GARDES[cle](base)
                PLAYER_META[cle] = f
                enveloppes[#enveloppes + 1] = { cle = cle, avant = avant, f = f }
            end
        end
    end

    RetirerVitesses = function()
        for _, d in pairs(DUELS) do if not d.jeton then return end end   -- un autre duel non isole court encore
        vitessesActives = false
        for i = #enveloppes, 1, -1 do
            local e = enveloppes[i]
            -- enveloppee par quelqu'un d'autre entre-temps : on laisse (elle ne fait plus rien)
            if rawget(PLAYER_META, e.cle) == e.f then PLAYER_META[e.cle] = e.avant end
            enveloppes[i] = nil
        end
    end

else

    hook.Add("SetupWorldFog", "ArkMugenRealm_Fog", function()
        if not LocalPlayer():GetNWBool("InMugenRealm", false) then return end

        render.FogMode(MATERIAL_FOG_LINEAR)
        render.FogStart(200)
        render.FogEnd(1500)
        render.FogMaxDensity(1)

        render.FogColor(10, 0, 20)

        return true
    end)

    hook.Add("PostDraw2DSkyBox", "ArkMugenRealm_Sky", function()
        if not LocalPlayer():GetNWBool("InMugenRealm", false) then return end

        render.Clear(10, 0, 20, 255)
        return true
    end)

    local colMugenGrid = Color(100, 20, 200, 255)

    hook.Add("PostDrawOpaqueRenderables", "ArkMugenRealm_Grid", function()
        if not LocalPlayer():GetNWBool("InMugenRealm", false) then return end

        local ply = LocalPlayer()
        local center = ply:GetPos()
        local height = center.z

        render.SetColorMaterial()

        local gridSize = 150
        local range = 1200

        cam.Start3D()
            for x = -range, range, gridSize do
                local startPos = Vector(center.x + x - (center.x%gridSize), center.y - range, height + 2)
                local endPos   = Vector(center.x + x - (center.x%gridSize), center.y + range, height + 2)
                render.DrawLine(startPos, endPos, colMugenGrid, true)
            end
            for y = -range, range, gridSize do
                local startPos = Vector(center.x - range, center.y + y - (center.y%gridSize), height + 2)
                local endPos   = Vector(center.x + range, center.y + y - (center.y%gridSize), height + 2)
                render.DrawLine(startPos, endPos, colMugenGrid, true)
            end
        cam.End3D()
    end)

    local MUGEN_DLIGHT_OFFSET = Vector(0, 0, 50)
    local mugenNextLight = 0

    hook.Add("Think", "ArkMugenRealm_DLight", function()
        -- Throttle 10Hz : DieTime a +1s, aucun besoin de rafraichir par frame
        if CurTime() < mugenNextLight then return end

        local ply = LocalPlayer()
        if not ply:GetNWBool("InMugenRealm", false) then return end

        mugenNextLight = CurTime() + 0.1

        local dlight = DynamicLight(ply:EntIndex())
        if (dlight) then
            dlight.pos = ply:GetPos() + MUGEN_DLIGHT_OFFSET
            dlight.r = 100
            dlight.g = 20
            dlight.b = 200
            dlight.brightness = 2
            dlight.Decay = 1000
            dlight.Size = 800
            dlight.DieTime = CurTime() + 1
        end
    end)

    hook.Add("PreDrawHalos", "ArkMugenRealm_Halo", function()
        if not LocalPlayer():GetNWBool("InMugenRealm", false) then return end

        local targets = {}
        for _, v in ipairs(player.GetAll()) do
            if v ~= LocalPlayer() and v:GetNWBool("InMugenRealm", false) and v:Alive()
                and not (ARK_MondeCache and ARK_MondeCache(v)) then
                table.insert(targets, v)
            end
        end

        if #targets > 0 then

            ARK.HaloAdd(targets, Color(200, 50, 255), 2, 2, 2, true, true, 0)
        end
    end)

    -- report staff 22/12 (Kanban absent) : « les adversaires qui sont a l'exterieur du monde Mugen peuvent encore voir et
    -- distinguer le joueur qui se trouve a l'interieur ». Duel non isole (monde_mugen_isole a 0, le reglage en ligne) :
    --   * le corps etait cache, mais pas la tete ni la chevelure (modeles a part, ARKHead / ArkCheveux) ni l'arme en main :
    --     une tete et une arme flottaient a la place du duelliste. Elles s'eteignent ici, comme dans le monde isole
    --     (Masquer / Rendre de ark_core/mondes/cl_mondes.lua) ;
    --   * des qu'un monde isole etait ouvert ailleurs (ARK_MONDES.N > 0), ce crochet s'en remettait aux mondes SEULS et
    --     les duellistes non isoles redevenaient visibles de tous.
    -- L'ombre suit le corps (les passes d'ombre passent par PrePlayerDraw) ; le nom au-dessus de la tete l'excluait deja
    -- (ark_knowlist).
    local function DansMondeIsole(p)
        local e = ARK_MONDES and ARK_MONDES.Client and ARK_MONDES.Client[p:EntIndex()]
        return e ~= nil and CurTime() <= e.fin
    end

    --- `ply` est-il dans un autre monde Mugen que `lp` (ce client) ?
    local function CacheMugen(ply, lp)
        if ply == lp or not IsValid(ply) or not IsValid(lp) then return false end
        if ARK_MONDES and ARK_MONDES.N ~= 0 then
            -- duels isoles : deux duels ne se voient pas non plus, et le staff en mode staff voit tout
            if ARK_MondeCache and ARK_MondeCache(ply, lp) then return true end
            if DansMondeIsole(ply) or DansMondeIsole(lp) then return false end
        end
        return lp:GetNWBool("InMugenRealm", false) ~= ply:GetNWBool("InMugenRealm", false)
    end
    -- report staff 22/12 : la meme reponse pour ARK_IsPlayerInvisible (sh_ark_core.lua), que lisent auras, halos, lumieres
    -- et menus ; sans elle, en duel non isole, ce qui est accroche au duelliste le montrait encore au dehors.
    ARK_MugenCache = CacheMugen

    hook.Add("PrePlayerDraw", "ArkMugenRealm_HideFromOutsiders", function(ply)
        if CacheMugen(ply, LocalPlayer()) then return true end
    end)

    -- Tete, chevelure, arme : eteintes tant que leur joueur est dans un autre monde, rendues ensuite. Seul ce que CE
    -- fichier a eteint est rendu. 10 fois par seconde, et rien a faire tant que personne n'est dans le vide.
    local eteints = {}           -- [joueur] = { tete, poil, armes = { [arme] = true } }
    local prochainMasque = 0

    local function Masquer(p)
        local c = eteints[p]
        if not c then c = { armes = {} } eteints[p] = c end
        local tete = p.ARKHead
        if IsValid(tete) then
            if not tete:GetNoDraw() then tete:SetNoDraw(true) c.tete = tete end
            local poil = tete.ArkCheveux
            if IsValid(poil) and not poil:GetNoDraw() then poil:SetNoDraw(true) c.poil = poil end
        end
        local w = p:GetActiveWeapon()
        if IsValid(w) and not w:GetNoDraw() then w:SetNoDraw(true) c.armes[w] = true end
    end

    local function Rendre(p)
        local c = eteints[p]
        eteints[p] = nil
        if not c or not IsValid(p) then return end
        -- l'arme en main seulement (une arme rangee entre-temps reprend son etat au prochain envoi du serveur)
        local w = p:GetActiveWeapon()
        if IsValid(w) and c.armes[w] then w:SetNoDraw(false) end
        if p:GetNoDraw() or not p:Alive() or p:GetNWBool("Ark_HideHead", false) then return end
        if IsValid(c.tete) and c.tete == p.ARKHead then c.tete:SetNoDraw(false) end
        if IsValid(c.poil) then c.poil:SetNoDraw(false) end
    end

    hook.Add("Think", "ArkMugenRealm_Masque", function()
        local now = CurTime()
        if now < prochainMasque then return end
        prochainMasque = now + 0.1
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local vide = lp:GetNWBool("InMugenRealm", false)
        if not vide then
            for _, p in player.Iterator() do
                if p:GetNWBool("InMugenRealm", false) then vide = true break end
            end
        end
        if vide then
            for _, p in player.Iterator() do
                if p ~= lp then
                    if CacheMugen(p, lp) then Masquer(p) elseif eteints[p] then Rendre(p) end
                end
            end
        end
        for p in pairs(eteints) do
            if not IsValid(p) then eteints[p] = nil
            elseif not vide then Rendre(p) end
        end
    end)

    -- table reutilisee (zero alloc par frame)
    local mugenRealmColorTab = {
        ["$pp_colour_addr"] = 0.02,
        ["$pp_colour_addg"] = 0,
        ["$pp_colour_addb"] = 0.05,
        ["$pp_colour_brightness"] = -0.05,
        ["$pp_colour_contrast"] = 1.1,
        ["$pp_colour_colour"] = 1,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0
    }

    hook.Add("RenderScreenspaceEffects", "ArkMugenRealm_FX", function()
        if not LocalPlayer():GetNWBool("InMugenRealm", false) then return end

        DrawColorModify(mugenRealmColorTab)
    end)

end

