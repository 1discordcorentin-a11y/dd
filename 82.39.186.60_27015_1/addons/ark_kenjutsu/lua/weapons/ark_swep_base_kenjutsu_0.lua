-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_base_kenjutsu.lua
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

AddCSLuaFile()

SWEP.Base = "weapon_base"
SWEP.PrintName = "Base Kenjutsu"
SWEP.Author = "Arkaia"
SWEP.Instructions = ""
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.Category = "Arkaia – Kenjutsu"

SWEP.ViewModel = "models/slayn/arkaia/arkaia_cosmetique_sword_10/arkaia_cosmetique_sword_10.mdl"
SWEP.WorldModel = "models/slayn/arkaia/arkaia_cosmetique_sword_10/arkaia_cosmetique_sword_10.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 60

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary = SWEP.Primary
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Damage = 35
SWEP.Range = 80
SWEP.HullSize = 16
SWEP.AttackDelay = 0.45
SWEP.NextAttack = 0
SWEP.IsArkKenjutsu = true
-- LE KENJUTSU CLASSIQUE POUR TOUTES LES LAMES. Clic gauche = enchainement
-- classique (ARK_KEN_CLASSIC.Primary), clic droit = brise-garde de la garde
-- commune d'ark_toshi (22/11/2026 : plus de garde du classique), degainage anime.
-- L'ancien enchainement (HandleAttack) ne sert plus qu'aux armes qui posent
-- `false` ici parce que leurs clics font autre chose (flute, eventail, bulle).
-- Le coup special (R) reste celui de chaque arme.
SWEP.ArkClassicKenjutsu = true
SWEP.ComboStep = 0
SWEP.ComboResetTime = 0
SWEP.ComboDmgMult = 1.0
SWEP.ComboIsFinisher = false

function SWEP:Initialize()
    self:SetHoldType("melee2")

    if ARK_SWORD_CONFIG then
        local swepClass = self:GetClass()
        local cfg = ARK_SWORD_CONFIG:GetConfig(swepClass)

        if cfg then
            self.Damage = cfg.damage or self.Damage
            self.Range = cfg.range or self.Range
            self.AttackDelay = cfg.attackDelay or self.AttackDelay

            -- LA POSTURE DE L'ARME, RESOLUE UNE FOIS POUR TOUTES.
            --
            --  La cascade d'animation les relit a chaque frame : elle ne peut
            --  pas se permettre d'y traverser deux tables. On resout ici les
            --  cles `ARK_ANIM` en noms de sequences, et elle n'aura plus qu'a
            --  lire un champ. Une lame sans bloc `anims` ne pose rien, et la
            --  cascade garde ses valeurs d'origine.
            local a = cfg.anims
            if istable(a) then
                local S = ARK_ANIM and ARK_ANIM.Sequences
                if a.idle then self.ArkStanceIdle = (S and S[a.idle]) or a.idle end
                if a.walk then self.ArkStanceWalk = (S and S[a.walk]) or a.walk end
            end

        else
            if SERVER then
                print(string.format("[ARK] WARN: Pas de config pour %s", swepClass))
            end
        end
    end

    -- Baseline de la config : permet a DoSlash de resynchroniser la portee depuis la
    -- config live (panel d'equilibrage) SANS ecraser un override dynamique pose apres
    -- coup (Enma extendedRange, bonus Voie du Fer...). Si self.Range a bouge depuis,
    -- il ne vaut plus _ArkCfgRange et on n'y touche pas.
    self._ArkCfgRange = self.Range
end

function SWEP:ArkClassic()
    return SERVER and ARK_KEN_CLASSIC ~= nil and ARK_KEN_CLASSIC.ClassicWeapon(self)
end

function SWEP:Deploy()
    local ply = self:GetOwner()
    if not IsValid(ply) then return true end
    if not ply:GetNWBool("InKenjutsu", false) then return false end

    if self:ArkClassic() then
        timer.Simple(0, function()
            if IsValid(self) and IsValid(ply) and ply:GetActiveWeapon() == self then ARK_KEN_CLASSIC.BeginDraw(ply) end
        end)
    end

    self.NextAttack = CurTime() + 0.3
    return true
end

function SWEP:Holster()
    local ply = self:GetOwner()
    if IsValid(ply) and SERVER then

        if ply.Ark_GunbaiActive then
            ply.Ark_GunbaiActive = false
            timer.Remove("Ark_GunbaiEnd_" .. ply:SteamID())
            ply:ChatPrint("🛡️ Mode Gunbai désactivé (Changement d'arme).")

            if IsValid(ply.Ark_GunbaiParticle) then
                ply.Ark_GunbaiParticle:Remove()
                ply.Ark_GunbaiParticle = nil
            end
        end
    end

    return true
end

function SWEP:PrimaryAttack()
    if self:ArkClassic() then ARK_KEN_CLASSIC.Primary(self:GetOwner()) return end
    -- 18/11 : combat a une lame d'ark_toshi : le geste du coup part au clic chez le
    -- joueur local (prediction, cl_ark_toshi_combat.lua) ; le serveur le confirme.
    if CLIENT and Ark_Toshi and Ark_Toshi.PredireCoup and Ark_Toshi.RemplaceClassique and IsFirstTimePredicted()
        and Ark_Toshi.RemplaceClassique(self:GetOwner()) then
        Ark_Toshi.PredireCoup(self:GetOwner())
    end
    -- 21/11 : Kenjutsu Expert a deux lames dans le nouveau combat : son coup part
    -- aussi au clic chez le joueur local (cl_expert_pvp.lua) ; le serveur le confirme.
    if CLIENT and IsFirstTimePredicted() and ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.Expert
        and ARK_KEN_CLASSIC.Expert.PredireM1 then
        ARK_KEN_CLASSIC.Expert.PredireM1(self:GetOwner())
    end
    if CLIENT and ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.ClassicWeapon(self) then return end
    self:HandleAttack("primary")
end

-- LE CLIC DROIT A DEUX ROLES : brise-garde (garde commune d'ark_toshi), ou
-- lancement du slot selectionne en mode jutsu. Tant qu'un slot est
-- selectionne, le clic droit lance. 22/11/2026 : plus de garde du classique.
function SWEP:SecondaryAttack()
    if self:ArkClassic() then
        local ply = self:GetOwner()
        if not IsValid(ply) then return end
        if ply:GetNWInt("Ark_SelectedSlot", 0) == 0 then ARK_KEN_CLASSIC.ClicDroit(ply) end
        return
    end
    if CLIENT and ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.ClassicWeapon(self) then return end
    self:HandleAttack("secondary")
end

-- LE PORTEUR PEUT-IL ATTAQUER ? Etourdi, pris dans une prise kenjutsu, dans les
-- fils de la Nuibari ou sous un controle ARK_CC qui interdit l'attaque : non.
-- Le retrait des boutons pendant un etourdissement n'est fait que cote client ;
-- c'est donc ici, cote serveur, que le refus compte. Les armes qui reecrivent
-- leur propre attaque (Flute, Eventail, Bubulle) passent par la meme question.
function SWEP:ArkPorteurEntrave(ply)
    if ply:GetNWBool("Ark_BlockActions", false) then return true end
    if ply:GetNWBool("Ark_Stunned", false) or ply:GetNWBool("IsStunned", false) then return true end
    if ply:GetNWBool("Nuibari_Stunned", false) then return true end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return true end
    return false
end

function SWEP:HandleAttack(attackType)
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if attackType == "secondary" and ply:GetNWInt("Ark_SelectedSlot", 0) > 0 then return end
    if CurTime() < self.NextAttack then return end
    if ply.Ark_LameChakraSpecialLock and CurTime() < ply.Ark_LameChakraSpecialLock then return end
    if not ply:GetNWBool("InKenjutsu", false) then return end
    if ply:GetNWBool("Ark_BlockActions", false) then return end
    if ply:GetNWBool("Ark_Stunned", false) or ply:GetNWBool("IsStunned", false) then return end
    if ARK_CC and ARK_CC.IsBlocked and ARK_CC.IsBlocked(ply, "attack") then return end
    if SERVER and ply.Ark_TaupeActive then return end   -- sous terre, intouchable : il ne frappe pas

    -- OBJET DE COMBAT DANS LE NOUVEAU SYSTEME (ark_toshi, mode « objet ») : son
    -- coup au corps-a-corps (le clic droit de la bulle) passe par la couche
    -- commune (parade levee : on pare, on ne frappe pas ; etourdi ou sans
    -- endurance : refuse ; prix d'un coup), puis part avec un elan, au clic chez
    -- le joueur local, le corps suivant la camera. Geste, degats et effets :
    -- ceux de l'arme, inchanges. Les pouvoirs de l'objet ne passent pas ici.
    local T = Ark_Toshi
    local pvp = T ~= nil and T.CoupObjet ~= nil and T.CoupObjet(ply, attackType) == true
    if pvp then
        if T.Combat.Garde(ply) then return end
        if SERVER then
            if not (T.PvP and T.PvP.AvantCoup and T.PvP.AvantCoup(ply) == true) then return end
        elseif T.Etourdi(ply) or T.Projete(ply) or T.Endurance(ply) < T.Config.ENDURANCE.cout then
            return
        end
    end

    local baseDelay = self.AttackDelay
    if ply.Ark_Runtime and ply.Ark_Runtime.AttackSpeedBonus then
        baseDelay = baseDelay * (1 - math.min(ply.Ark_Runtime.AttackSpeedBonus, 0.8))
    end

    if self:GetClass() == "ark_swep_lame_chakra" and ply:GetNWBool("Ark_LameChakraSurge", false) then
        local ab = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetAbility("ark_swep_lame_chakra")
        local pct = (ab and ab.attack_speed_bonus_pct) or 0.6
        baseDelay = baseDelay * (1 / (1 + pct))
    end

    local delay = baseDelay
    local anim = "ark_kenjutsu_slash"
    local animSpeed = 1.0
    self.ComboDmgMult = 1.0
    self.ComboIsFinisher = false

    -- CADENCE CALEE SUR L'ANIMATION : UNE EPEE DOIT LA DEMANDER.
    --
    --  Rien ici ne s'applique par defaut. Les vingt-huit lames du jeu gardent
    --  exactement leur comportement, y compris le katana ; seule une epee qui
    --  pose `delayFromAnim` dans sa configuration passe par les deux blocs
    --  marques plus bas.
    local fluide = false

    -- Identifiant de la sequence du coup, resolu une seule fois : le calcul du
    -- delai le pose, la fenetre d'attaque le reprend.
    local seqIdCoup = nil

    -- Ou entrer dans la sequence, et combien de temps elle sera visible. Poses
    -- par le montage quand il y en a un ; sinon le coup part du debut.
    local startCycle = 0
    local lectureClip = nil

    if SERVER and ARK_SWORD_CONFIG then
        local cfg = ARK_SWORD_CONFIG:GetConfig(self:GetClass())

        if cfg and cfg.comboAnims and #cfg.comboAnims > 0 then

            if CurTime() > self.ComboResetTime then
                self.ComboStep = 0
            end

            self.ComboStep = self.ComboStep + 1

            local entry = cfg.comboAnims[self.ComboStep]

            if istable(entry) then
                anim = entry.anim or "ark_kenjutsu_slash"
                local speed = entry.speed or 1.0
                self.ComboDmgMult = entry.dmgMult or 1.0
                self.ComboIsFinisher = entry.isFinisher or false

                delay = baseDelay / speed
                -- L'anim de slash joue a la meme cadence que le combo (au lieu
                -- de rester a rate 1 et de "trainer" sur les combos rapides).
                animSpeed = math.Clamp(speed, 0.5, 2.0)

                -- ── LE MONTAGE, QUAND IL Y EN A UN ──────────────────────────
                --
                --  Une lame peut nommer un montage sorti du banc
                --  (`ARK_COMBOS`). Il porte alors, coup par coup : la sequence,
                --  l'instant de depart, la vitesse de lecture et le point
                --  d'entree dans le cycle.
                --
                --  CE QU'IL APPORTE DE PLUS QU'UNE LISTE : le chevauchement.
                --  Le deuxieme coup part AVANT la fin du premier, et ce
                --  recouvrement EST le fondu. C'est pour ca que le delai se lit
                --  entre deux DEPARTS de clip, jamais sur la duree d'un clip —
                --  prendre la duree remettrait les quatre gestes bout a bout et
                --  supprimerait tout le montage.
                --
                --  Le montage prime sur `delayFromAnim` : les deux calculent la
                --  meme chose, mais celui-la a ete regle a l'oeil.
                local montage = cfg.combo
                local clip = montage and ARK_COMBOS_RT
                             and ARK_COMBOS_RT.Clip(montage, self.ComboStep)

                if clip then
                    fluide = true
                    anim = clip.anim or anim
                    animSpeed = tonumber(clip.rate) or animSpeed
                    if animSpeed <= 0 then animSpeed = 1 end
                    startCycle = math.Clamp(tonumber(clip.cycleIn) or 0, 0, 0.999)
                    lectureClip = ARK_COMBOS_RT.Lecture(clip)

                    local cadence = ARK_COMBOS_RT.Cadence(montage, self.ComboStep)
                    if cadence and cadence > 0 then
                        -- PLANCHER A 0.2 s, comme ailleurs : un montage rate a
                        -- zero ne doit pas rendre la lame automatique.
                        delay = math.max(0.2, cadence)
                    end
                end

                -- ── LE DELAI SUIT L'ANIMATION (sur demande) ─────────────────
                --
                --  Le trou entre deux coups vient de la : `attackDelay` est
                --  une valeur fixe, alors que chaque sequence a sa propre
                --  duree. Plus courte, le porteur finit son coup et attend en
                --  garde ; plus longue, le coup suivant la coupe.
                --
                --  `speed` ne peut RIEN y faire : il divise le delai ET
                --  accelere l'animation dans la meme proportion, donc le
                --  rapport duree/delai ne bouge pas. Seule la duree reelle de
                --  la sequence ferme le trou.
                --
                --  Une sequence absente du modele rend -1 : on garde alors le
                --  delai d'origine, et l'arme reste jouable meme si son jeu
                --  d'animations n'est pas encore charge.
                --
                --  Sans effet quand un montage a deja parle : sa cadence est
                --  reglee a l'oeil, celle-ci est deduite. Deux calculs pour la
                --  meme chose, c'est le second qui ecraserait le premier.
                if cfg.delayFromAnim and not clip then
                    fluide = true
                    local raw = (ARK_ANIM and ARK_ANIM.Sequences[anim]) or anim

                    -- UNE SEULE RECHERCHE DE SEQUENCE PAR COUP.
                    --
                    --  `LookupSequence` est un balayage lineaire du modele. La
                    --  fenetre d'attaque, plus bas, en refaisait un pour la
                    --  MEME sequence : on garde l'identifiant et elle le reprend.
                    seqIdCoup = ply:LookupSequence(raw)
                    if seqIdCoup and seqIdCoup >= 0 then
                        local d = ply:SequenceDuration(seqIdCoup)
                        if d and d > 0 then
                            -- PLANCHER A 0.2 s. Une sequence tres courte, ou
                            -- mal exportee a zero image, transformerait sinon
                            -- la lame en arme automatique.
                            delay = math.max(0.2, d / animSpeed)
                        end
                    end
                end
            elseif isstring(entry) then

                anim = entry
            end

            self.ComboResetTime = CurTime() + delay + 0.8

            if self.ComboStep >= #cfg.comboAnims then
                self.ComboStep = 0
                self.ComboResetTime = 0
            end
        elseif cfg and cfg.animations and cfg.animations[attackType] then
            anim = cfg.animations[attackType]
        end
    end

    self:SetNextPrimaryFire(CurTime() + delay)
    self:SetNextSecondaryFire(CurTime() + delay)
    self.NextAttack = CurTime() + delay

    ply:SetAnimation(PLAYER_ATTACK1)
    self:SendWeaponAnim(ACT_VM_HITCENTER)

    -- objet de combat du nouveau systeme : le geste, son elan et la fenetre du
    -- coup partent au clic chez le joueur local (cl_ark_toshi_poings.lua) ; le
    -- message du serveur les confirme sans les rejouer
    if CLIENT and pvp and IsFirstTimePredicted() and T.PredireCoupObjet then T.PredireCoupObjet(ply) end

    if SERVER then
        self:DoSlash(attackType)

        -- LE POINT D'ENTREE DANS LE CYCLE vient du montage (`cycleIn`). A zero
        -- — le cas de toutes les lames sans montage — c'est le comportement
        -- d'avant, au parametre pres.
        ARK_ANIM:Play(ply, anim, false, animSpeed, startCycle)

        local fenetreCoup
        local rawSeq = ARK_ANIM.Sequences[anim]
        if rawSeq then
            -- Reprise de la recherche faite pour le delai quand elle a eu lieu.
            local seqId = seqIdCoup or ply:LookupSequence(rawSeq)
            if seqId and seqId >= 0 then
                local dur = ply:SequenceDuration(seqId)

                -- ── LA FENETRE D'ATTAQUE DOIT DURER CE QUE DURE L'ANIMATION ─
                --
                --  `dur` est la duree BRUTE de la sequence, mais elle est
                --  jouee a `animSpeed` : elle dure en realite `dur/animSpeed`.
                --  Tant que cette fenetre est ouverte, la cascade force la
                --  sequence d'attaque. Trop longue, le porteur GELE sur sa
                --  derniere image ; trop courte, son coup est COUPE et il
                --  saute a la garde.
                --
                --  Les deux se voient comme un a-coup. Corrige seulement pour
                --  les lames qui le demandent : les autres gardent leur
                --  comportement, faux mais connu.
                if fluide and animSpeed > 0 and dur then
                    dur = dur / animSpeed
                end

                -- LE MONTAGE SAIT MIEUX. Il connait le point d'entree dans le
                -- cycle, donc la part de sequence reellement jouee ; la duree
                -- brute la surestimerait d'autant.
                if lectureClip and lectureClip > 0 then
                    dur = lectureClip
                end

                ply:SetNWString("Ark_AttackAnim", rawSeq)
                ply:SetNWFloat("Ark_AttackEnd", CurTime() + (dur or 0.8))
                fenetreCoup = dur
            end
        end
        -- objet de combat du nouveau systeme : elan du depart et corps qui suit
        -- la camera pendant le geste, au tick de ce clic (Ark_Toshi.PvP)
        if pvp and T.PvP and T.PvP.DebutCoupObjet then T.PvP.DebutCoupObjet(ply, fenetreCoup or 0.8) end
    end
end

function SWEP:DoSlash(attackType)
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    ply:LagCompensation(true)

    local liveCfg = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig(self:GetClass()) or nil

    -- Portee LIVE depuis le panel d'equilibrage. Avant : self.Range etait cache une
    -- seule fois a l'Initialize, donc bouger le slider ne faisait rien sur une arme deja
    -- en inventaire (les degats, eux, etaient deja relus live plus bas). On ne resynchro
    -- QUE si personne n'a override self.Range dynamiquement depuis (Enma, Voie du Fer).
    if liveCfg and liveCfg.range and self.Range == self._ArkCfgRange then
        self.Range        = liveCfg.range
        self._ArkCfgRange = liveCfg.range
    end

    local slashRange = self.Range
    local startPos = ply:GetShootPos()
    -- Kenjutsu Expert du nouveau combat (sv_expert_style.lua) : la frappe part ou
    -- le corps fait face, qui suit la camera a vitesse bornee ; sinon la visee.
    local endPos   = startPos + (self.ArkDirectionCoup or ply:GetAimVector()) * slashRange

    -- LA BOITE DE CONTACT SE REGLE. Seize unites de rayon en dur, c'etait
    -- etroit : un coup qui passait a cote « visuellement dedans ». Pour
    -- l'enchainement classique, la taille vient du site
    -- (`ken_classic_style_hitbox`) ; l'ancien enchainement garde la sienne,
    -- et une arme peut toujours imposer la sienne (`hullSize` dans sa config).
    local hull = self.HullSize
    if liveCfg and tonumber(liveCfg.hullSize) then hull = tonumber(liveCfg.hullSize) end
    if self.ArkClassicStrike and ARK_KEN_CLASSIC and ARK_KEN_CLASSIC.StyleConfig then
        hull = tonumber(ARK_KEN_CLASSIC.StyleConfig.hitbox) or hull
    end
    hull = math.Clamp(hull, 4, 96)

    local tr = util.TraceHull({
        start  = startPos,
        endpos = endPos,
        filter = ply,
        mins   = Vector(-hull, -hull, -hull),
        maxs   = Vector(hull, hull, hull),
        mask   = MASK_SHOT_HULL
    })

    -- Filet : une entite frappable non solide (boss) ne sort pas d'une trace.
    -- On la retrouve geometriquement et on la fait passer pour un contact.
    if SERVER and not (tr.Hit and IsValid(tr.Entity)) and ARK_FindSummonInFront then
        local sum = ARK_FindSummonInFront(ply, (endPos - startPos):Length(), 0.3)
        if IsValid(sum) then
            tr.Hit = true
            tr.Entity = sum
            tr.HitPos = sum:WorldSpaceCenter()
        end
    end

    local baseDamage = (liveCfg and liveCfg.damage) or self.Damage
    local comboMult = self.ComboDmgMult or 1
    local weaponForEffects = self
    local dealt = 0

    -- LE PALIER DE LA LAME S'AJOUTE ICI, PAS AILLEURS.
    --
    -- Les quatre katanas de forge donnent le meme SWEP : sans ce bonus, un T1
    -- et un T4 frappent au meme chiffre. Il entre AVANT le multiplicateur de
    -- combo pour que le porteur sente son palier sur toute la chaine, finisher
    -- compris — c'est le comportement d'une meilleure lame, pas d'un buff.
    --
    -- Et il est pris ici plutot que dans CombatDamage : les degats passent par
    -- une simple DamageInfo des que la cible n'est pas un joueur. Un bonus pose
    -- plus loin n'aurait rien fait sur un mannequin d'entrainement, ce qui rend
    -- le reglage intestable.
    if SERVER and IsValid(ply) then
        baseDamage = baseDamage + (ply.Ark_EquipSwordDamage or 0)
    end

    if SERVER and IsValid(ply) and ply:GetNWBool("HoshigakiMeta_Active", false) and ARK_SWORD_CONFIG then
        local sameCfg = ARK_SWORD_CONFIG:GetConfig("ark_swep_samehada")
        local sd = tonumber(sameCfg and sameCfg.damage)
        if sd then
            baseDamage = sd
            comboMult = 1
            local ca = sameCfg.comboAnims
            if istable(ca) and #ca > 0 then
                local idx = math.max(1, self.ComboStep or 1)
                idx = ((idx - 1) % #ca) + 1
                local entry = ca[idx]
                if istable(entry) and tonumber(entry.dmgMult) then
                    comboMult = tonumber(entry.dmgMult)
                end
            end
            weaponForEffects = { GetClass = function() return "ark_swep_samehada" end }
        end
    end

    local finalDamage = math.floor(baseDamage * comboMult)
    local isFinisher = self.ComboIsFinisher

    if SERVER and IsValid(ply) then
        local critChance = ply.Ark_Runtime and ply.Ark_Runtime.StyleCritChance or 0
        if critChance > 0 and math.random() < critChance then
            finalDamage = math.floor(finalDamage * 1.5)
            ply._lastHitWasCrit = true
        else
            ply._lastHitWasCrit = false
        end
    end

    if tr.Hit and IsValid(tr.Entity) then
        if SERVER and self:GetClass() == "ark_swep_lame_chakra" and ARK_SWORD_ABILITIES and ARK_SWORD_ABILITIES.LameChakra_ModifyDamage then
            finalDamage = ARK_SWORD_ABILITIES:LameChakra_ModifyDamage(ply, tr.Entity, finalDamage)
        end

        -- Joueur ou mannequin d'entrainement : chaque effet d'arme garde lui-meme
        -- ce qui n'a de sens que sur un joueur.
        if SERVER and ARK_WEAPON_EFFECTS and ARK_EstCibleCombat(tr.Entity) then
            local modDmg = ARK_WEAPON_EFFECTS.ProcessPreHit(ply, tr.Entity, finalDamage, weaponForEffects)
            if modDmg == nil then
                ply:LagCompensation(false)
                return
            end
            finalDamage = modDmg
        end

        if tr.Entity:IsPlayer() and CombatDamage then
            dealt = CombatDamage:ApplyKenjutsu(ply, tr.Entity, finalDamage) or 0
        else
            local dmg = DamageInfo()
            dmg:SetDamage(finalDamage)
            dmg:SetAttacker(ply)
            dmg:SetInflictor(self)
            dmg:SetDamageType(DMG_SLASH)
            dmg:SetDamageForce(ply:GetAimVector() * 600)
            tr.Entity:TakeDamageInfo(dmg)
            dealt = finalDamage
        end

        -- SANS DEGATS PASSES, PAS D'IMPACT. Une garde classique qui prend tout
        -- (ARK_PreDamageAbsorb) joue son propre son et son propre contact ; la
        -- gerbe, l'etourdissement, les effets d'arme et le recul du finisseur
        -- n'ont plus lieu d'etre. Une cible hors joueur compte comme touchee.
        if dealt <= 0 then ply:LagCompensation(false) return tr, 0 end

        if SERVER and tr.HitPos.z > -16300 then
            local particleName = "arkaia_swordhit_blood_2"
            if ARK_SWORD_CONFIG then
                local cfg = ARK_SWORD_CONFIG:GetConfig(self:GetClass())
                if cfg and cfg.particles and cfg.particles[attackType or "primary"] then
                    particleName = cfg.particles[attackType or "primary"]
                end
            end

            if isFinisher then
                -- LA GERBE LOURDE N'EST QU'UN DEFAUT, PLUS UNE FATALITE.
                --
                -- Elle etait posee en dur pour toutes les armes : une lame de
                -- neige finissait son combo sur une gerbe de sang. Une epee
                -- peut desormais declarer sa propre marque de finition ; celles
                -- qui n'en declarent pas gardent exactement l'ancienne.
                local cfgF = ARK_SWORD_CONFIG and ARK_SWORD_CONFIG:GetConfig(self:GetClass())
                particleName = (cfgF and cfgF.particles and cfgF.particles.finisher)
                    or "arkaia_slashhit_heavy_2"
            end

            -- L'IMPACT NE CREE PLUS D'ENTITE. Chaque coup d'epee posait une
            -- entite info_particle_system detruite 0,35 s plus tard : un edict,
            -- une entree PVS par client, les hooks de creation/suppression du
            -- projet, un timer — a chaque M1 de chaque epeiste. Les systemes
            -- declares (gerbes, marques de finition, rage) sont des rafales qui
            -- s'eteignent seules ; ParticleEffect les joue au meme point sans
            -- entite. Au passage la marque de finition joue en entier : ses
            -- sous-rafales partaient a 0,375 s, le Remove a 0,35 s les coupait.
            -- Un nom hors du catalogue de precache (ark_particules) ne joue pas.
            -- L'ENCHAINEMENT CLASSIQUE GARDE LA MARQUE DE SA LAME, PAS LE
            -- DEFAUT. La gerbe de sang posee d'office sonnait et saignait faux
            -- sur un coup classique (17 septembre) ; en la coupant, on a aussi
            -- supprime le tranchant d'impact que chaque arme declare, et il n'y
            -- avait plus rien au contact (18 septembre). On rejoue donc la
            -- marque de l'arme quand elle en DECLARE une, et seulement
            -- celle-la : pas de repli sur le sang.
            -- Sur un coup classique, la marque vient du pack Classic
            -- (cl_melee.lua) : celle de l'arme est celle d'avant le rework.
            if not self.ArkClassicStrike then
                ParticleEffect(particleName, tr.HitPos, angle_zero)
            end

            if ply:GetNWBool("Ark_IsBerserker") then
                ParticleEffect("arkaia_glassattack_rage_roll", tr.HitPos, angle_zero)
            end
        end

        if SERVER and ARK_WEAPON_EFFECTS and ARK_EstCibleCombat(tr.Entity) then
            ARK_WEAPON_EFFECTS.ProcessOnHit(ply, tr.Entity, finalDamage, weaponForEffects)
        end

        -- Hook dedie au hit M1 epee : permet aux systemes (ex. marques Jikuton)
        -- de reagir au coup d'epee comme a un M1 poing standard.
        if SERVER and tr.Entity:IsPlayer() then
            hook.Run("ARK_Kenjutsu_AfterLeftHit", ply, tr.Entity, finalDamage, self, isFinisher)
        end

        if isFinisher and IsValid(tr.Entity) then
            local knockDir = (tr.Entity:GetPos() - ply:GetPos()):GetNormalized()
            knockDir.z = 0.3
            tr.Entity:SetVelocity(knockDir * (finalDamage * 2))

            util.ScreenShake(tr.HitPos, 8, 8, 0.4, 250)
        end

        local customSound = nil
        if ARK_SWORD_CONFIG then
            local sndCfg = ARK_SWORD_CONFIG:GetConfig(self:GetClass())
            if sndCfg and sndCfg.sounds and sndCfg.sounds[attackType or "primary"] then
                customSound = sndCfg.sounds[attackType or "primary"]
            end
        end

        if self.ArkClassicStrike then
            -- Le contact classique se joue dans K.ProcessM1.
        elseif customSound then
            sound.Play(customSound, tr.HitPos, isFinisher and 90 or 80, 100)
        else
            local hitSounds = {
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_01_hit.wav",
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_02_hit.wav",
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_03_hit.wav",
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_04_hit.wav"
            }
            sound.Play(table.Random(hitSounds), tr.HitPos, isFinisher and 90 or 80, 100)
        end
    else

        local customSound = nil
        if ARK_SWORD_CONFIG then
            local sndCfg = ARK_SWORD_CONFIG:GetConfig(self:GetClass())
            if sndCfg and sndCfg.sounds and sndCfg.sounds[attackType or "primary"] then
                customSound = sndCfg.sounds[attackType or "primary"]
            end
        end

        if self.ArkClassicStrike then
            -- L'enchainement classique a deja joue son sifflement au depart du geste.
        elseif customSound then
            ply:EmitSound(customSound, 75, 100)
        else
            local missSounds = {
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_01.wav",
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_02.wav",
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_03.wav",
                "slayn/arkaia/arkaia_kenjutsu_autoattacks/sword_autoattack_04.wav"
            }
            ply:EmitSound(table.Random(missSounds), 75, 100)
        end
    end

    ply:LagCompensation(false)

    if self:GetClass() == "ark_swep_jashinblade" and tr.Hit and IsValid(tr.Entity) and tr.Entity:IsPlayer() then
        ply.Jashin_LinkedTarget = tr.Entity
    end

    -- Le contact et les degats passes sont rendus : l'enchainement classique
    -- s'en sert pour la reaction de la cible et l'etourdissement (rien si la
    -- garde a tout pris).
    return tr, dealt
end

if CLIENT then
    local function ApplyWorldScale(ent, value)
        local model = ent:GetModel()
        if ent._arkWorldScale == value and ent._arkWorldScaleModel == model then return end
        if value == 1 then
            if ent._arkWorldScale and ent._arkWorldScale ~= 1 then ent:DisableMatrix("RenderMultiply") end
        else
            local matrix = ent._arkWorldMatrix or Matrix()
            matrix:Identity()
            matrix:Scale(Vector(value, value, value))
            ent:EnableMatrix("RenderMultiply", matrix)
            ent._arkWorldMatrix = matrix
        end
        ent._arkWorldScale, ent._arkWorldScaleModel = value, model
    end

    function SWEP:DrawWorldModel()
        -- Pendant le degainage/rengainage classique, la lame est au dos
        -- (cl_kenjutsu_back) jusqu'a l'instant de bascule : pas en main.
        local owner = self:GetOwner()
        if IsValid(owner) then
            local at = owner:GetNWFloat("ArkClassicSwordSwapAt", 0)
            if at > 0 then
                local drawing = owner:GetNWBool("ArkClassicSwordDrawing", true)
                if (drawing and CurTime() < at) or (not drawing and CurTime() >= at) then return end
            end
        end
        self:ArkMarquerDessin(self)
        -- Scale visuel optionnel du worldmodel (SWEP.WorldModelScale).
        -- N'affecte pas la hitbox/portee (purement rendu).
        local hs = self.WorldModelScale or 1
        ApplyWorldScale(self, hs)

        local ply = self:GetOwner()
        if not IsValid(ply) then
            self:DrawModel()
            return
        end

        local itemID = ply:GetNWString("ArkMainItem", "")

        if not ArkSwordOffsets or itemID == ""
           or (ArkKatanaSkins and ArkKatanaSkins:PorteDesSkins(itemID)) then
            self:DrawModel()
            return
        end

        local editorActive = ArkSwordEditing and ArkSwordEditing.itemID == itemID and ply == LocalPlayer()
        local swepClassHeld = ArkSwordOffsets:GetSwepClass(itemID)
        local staffEditorActive = StaffSwordEditing and ply == LocalPlayer()
            and StaffSwordEditing.swepClass
            and swepClassHeld
            and StaffSwordEditing.swepClass == swepClassHeld
        -- Un seul arbitrage par passage : position, angle et taille sortent du
        -- cache par table source de ArkSwordOffsets (pas de Vector/Angle ni de
        -- SteamID64 reconstruits par frame). handPos nil = aucune source perso
        -- ni globale, ce qui vaut l'ancien HasAnyHandOffsets a faux.
        -- Le repli sur les accesseurs d'origine couvre un helper pas encore
        -- recharge (ordre de rechargement a chaud).
        local handPos, handAng, handScale
        if ArkSwordOffsets.GetEffectiveHand then
            handPos, handAng, handScale = ArkSwordOffsets:GetEffectiveHand(ply, itemID)
        elseif ArkSwordOffsets:HasAnyHandOffsets(ply, itemID) then
            handPos, handAng = ArkSwordOffsets:GetEffectiveHandOffsets(ply, itemID)
            handScale = ArkSwordOffsets.GetEffectiveHandScale
                and ArkSwordOffsets:GetEffectiveHandScale(ply, itemID) or 1
        end
        local hasCustom = handPos ~= nil
        local alwaysCSM = self.AlwaysUseHandOffsetCSM == true

        if not alwaysCSM and not editorActive and not staffEditorActive and not hasCustom then
            self:DrawModel()
            return
        end

        if not IsValid(self._swordCSM) or self._swordCSMPath ~= self.WorldModel then
            if IsValid(self._swordCSM) then self._swordCSM:Remove() end
            self._swordCSM = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if IsValid(self._swordCSM) then
                self._swordCSM:SetNoDraw(true)
            end
            self._swordCSMPath = self.WorldModel
        end

        if not IsValid(self._swordCSM) then
            self:DrawModel()
            return
        end

        local bodyModel = ply:GetModel()
        if self._arkHandOwner ~= ply or self._arkHandModel ~= bodyModel then
            self._arkHandOwner, self._arkHandModel = ply, bodyModel
            self._arkHandBone = nil
        end
        local boneIdx = self._arkHandBone
        if boneIdx == nil then
            boneIdx = ply:LookupBone("ValveBiped.Bip01_R_Hand")
            self._arkHandBone = boneIdx
        end
        if not boneIdx then
            self:DrawModel()
            return
        end

        local matrix = ply:GetBoneMatrix(boneIdx)
        if not matrix or ply == LocalPlayer() then
            -- Le corps a normalement deja prepare sa pose. Repli necessaire
            -- lorsqu'il n'a pas ete dessine (vehicule, premiere personne).
            ply:SetupBones()
            matrix = ply:GetBoneMatrix(boneIdx)
        end
        if not matrix then
            self:DrawModel()
            return
        end

        local bonePos = matrix:GetTranslation()
        local boneAng = matrix:GetAngles()

        if editorActive then
            local h = ArkSwordEditing.hand
            handPos = Vector(h.x or 0, h.y or 0, h.z or 0)
            handAng = Angle(h.p or 0, h.w or 0, h.r or 0)
            handScale = tonumber(h.s) or 1
        elseif staffEditorActive then
            local h = StaffSwordEditing.hand
            handPos = Vector(h.x or 0, h.y or 0, h.z or 0)
            handAng = Angle(h.p or 0, h.w or 0, h.r or 0)
            handScale = tonumber(h.s) or 1
        elseif not hasCustom then
            -- Lame en CSM force (AlwaysUseHandOffsetCSM) sans aucun reglage :
            -- position par defaut, comme le rendaient les anciens accesseurs.
            handPos, handAng, handScale =
                ArkSwordOffsets.DefaultHandPos, ArkSwordOffsets.DefaultHandAng, 1
        end

        local finalPos, finalAng = LocalToWorld(handPos, handAng, bonePos, boneAng)

        self._swordCSM:SetPos(finalPos)
        self._swordCSM:SetAngles(finalAng)
        -- Taille reglee dans l'editeur (cle "s" des offsets). Rappele
        -- uniquement si la valeur change : SetModelScale recompose les bones.
        --
        -- Comparaison contre la derniere valeur POSEE, pas contre celle relue
        -- du moteur : GetModelScale rend un float32 (1.15 revient en
        -- 1.1499999761581421), donc l'egalite avec le double Lua echouait pour
        -- toute taille non dyadique et on recomposait les bones a chaque frame.
        if self._swordCSM._arkScaleApplied ~= handScale then
            self._swordCSM:SetModelScale(handScale, 0)
            self._swordCSM._arkScaleApplied = handScale
        end
        ApplyWorldScale(self._swordCSM, hs)
        self:ArkMarquerDessin(self._swordCSM)
        self._swordCSM:SetupBones()
        self._swordCSM:DrawModel()
    end

    -- ── LAMES QUI SE DESSINENT ELLES-MEMES ──────────────────────────────────
    -- Double lame, eventail, flute, faux, griffes... remplacent DrawWorldModel
    -- pour poser leur modele a la main droite avec des decalages ecrits en dur.
    -- Elles n'ecoutaient NI la position NI la taille reglees dans l'editeur :
    -- sauvegardees, rediffusees, jamais relues. D'ou « certaines armes uniques
    -- se redimensionnent, d'autres non ». Elles passent par ces trois relais.
    --
    -- Leur placement d'origine est decrit par SWEP.ArkPoseMain(pos, ang, t) :
    -- la meme fonction sert au rendu ET aux editeurs, qui l'evaluent sur un os
    -- neutre pour s'ouvrir exactement sur ce qui est affiche.

    -- Reglage de main de CETTE arme en repere de l'os (editeur ouvert, perso
    -- ou global), ou nil : l'arme garde alors son placement d'origine.
    function SWEP:ArkReglageMain(ply)
        if not ArkSwordOffsets or not IsValid(ply) then return nil end
        local itemID = ply:GetNWString("ArkMainItem", "")
        if itemID == "" then return nil end
        -- L'objet equipe doit designer cette arme-ci : une technique qui tend
        -- une lame sans passer par l'inventaire n'herite pas du reglage de
        -- l'arme rangee.
        if ArkSwordOffsets:GetSwepClass(itemID) ~= self:GetClass() then return nil end

        if ArkSwordEditing and ArkSwordEditing.itemID == itemID and ply == LocalPlayer() then
            local h = ArkSwordEditing.hand
            return Vector(tonumber(h.x) or 0, tonumber(h.y) or 0, tonumber(h.z) or 0),
                Angle(tonumber(h.p) or 0, tonumber(h.w) or 0, tonumber(h.r) or 0),
                tonumber(h.s) or 1
        end

        -- Seuls les reglages poses depuis la marque comptent : les anciens ont
        -- ete faits a l'aveugle (cf. MARQUE_MAIN_DESSINEE, sh_sword_offsets).
        if ArkSwordOffsets.GetEffectiveHand then
            local p, a, s = ArkSwordOffsets:GetEffectiveHand(ply, itemID,
                ArkSwordOffsets.MARQUE_MAIN_DESSINEE or 3)
            if p then return p, a, s end
        end
        return nil
    end

    -- Position et angle MONDE du modele de la main droite, et taille reglee
    -- (1 sans reglage). bonePos / boneAng : l'os de la main droite.
    function SWEP:ArkPlacementMain(ply, bonePos, boneAng)
        local lPos, lAng, taille = self:ArkReglageMain(ply)
        if lPos then
            local p, a = LocalToWorld(lPos, lAng, bonePos, boneAng)
            return p, a, taille or 1
        end
        if self.ArkPoseMain then
            local p, a = self.ArkPoseMain(bonePos, boneAng, self)
            return p, a, 1
        end
        return bonePos, boneAng, 1
    end

    -- Pose la taille sur `ent` (l'arme ou l'un de ses modeles clients), et
    -- seulement quand elle change : SetModelScale recompose les bones.
    -- Tolerance et non egalite : GetModelScale rend un float32 (1.15 revient
    -- en 1.1499999...), l'egalite echouerait a chaque frame. Relue du moteur
    -- plutot que memorisee : l'arme elle-meme est une entite reseau, qu'une
    -- mise a jour complete peut remettre a sa taille d'origine.
    -- LE MODELE REELLEMENT DESSINE, pour qui doit s'y accrocher (particule de
    -- la Voie du Fer). La lame en main est tantot l'arme elle-meme, tantot un
    -- modele client ; sans cette marque, un effet ne savait pas lequel suivre
    -- et retombait sur le poignet. Deux champs poses par frame, rien d'autre.
    function SWEP:ArkMarquerDessin(ent)
        self._arkDrawnEnt = ent
        self._arkDrawnFrame = FrameNumber()
    end

    -- LA LAME DE LA MAIN GAUCHE (12/12/2026, report « le catalyseur ne se met
    -- que sur une seule lame » des porteurs de deux lames). Sa propre marque,
    -- lue par les catalyseurs (cl_rendu.lua) : le style a deux lames
    -- (cl_expert_style.lua), Kiba, Kabutowari, griffes, lame de chakra. Avant,
    -- la gauche reprenait la marque de la droite (ArkPoserTaille) : l'effet
    -- sautait sur la gauche, ou n'allait jamais dessus.
    function SWEP:ArkMarquerDessinGauche(ent)
        self._arkDrawnEntL = ent
        self._arkDrawnFrameL = FrameNumber()
    end

    function SWEP:ArkPoserTaille(ent, taille)
        -- Le modele de la main gauche (LeftHandModel, ou marque _arkLameGauche)
        -- prend la marque de la gauche, jamais celle de la droite.
        if ent ~= self and (ent == self.LeftHandModel or ent._arkLameGauche) then
            self:ArkMarquerDessinGauche(ent)
        else
            self:ArkMarquerDessin(ent)
        end
        if math.abs(ent:GetModelScale() - taille) > 0.0001 then
            ent:SetModelScale(taille, 0)
        end
    end

    function SWEP:OnRemove()
        if IsValid(self._swordCSM) then
            self._swordCSM:Remove()
            self._swordCSM = nil
        end
    end
end

function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if not ply:GetNWBool("InKenjutsu", false) then
        if SERVER then

            if ply.Ark_GunbaiActive then
                ply.Ark_GunbaiActive = false
                timer.Remove("Ark_GunbaiEnd_" .. ply:SteamID())
                if IsValid(ply.Ark_GunbaiParticle) then
                    ply.Ark_GunbaiParticle:Remove()
                    ply.Ark_GunbaiParticle = nil
                end
            end

            ply:StripWeapon(self:GetClass())
        end
        return
    end

end

