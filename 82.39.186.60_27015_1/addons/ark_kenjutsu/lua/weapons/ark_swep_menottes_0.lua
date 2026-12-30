-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/weapons/ark_swep_menottes.lua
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

-- Menottes Keisatsu.
--   Clic gauche  : menotter la cible visée
--   Clic droit   : démenotter
--   E sur un joueur (menottes en main) : ouvrir le formulaire d'amende
--
-- Un menotté n'est PAS figé : il marche normalement, mais il est tenu en laisse
-- par celui qui l'a menotté, il ne peut plus passer en mode combat (donc plus
-- de jutsu, même porte que les transformations) ni frapper, et les menottes
-- sont visibles à ses poignets pour tout le monde.

AddCSLuaFile()

local MDL = "models/slayn/arkaia/arkaia_men/arkaia_men1.mdl"

SWEP.Base = "weapon_base"
SWEP.PrintName = "Menottes"
SWEP.Author = "Arkaia"
SWEP.Purpose = "Interpeller un suspect."
SWEP.Instructions = "Clic gauche : menotter · Clic droit : démenotter · E sur un joueur : amende"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.Category = "Arkaia – Utilitaire"

SWEP.ViewModel = MDL
SWEP.WorldModel = MDL
SWEP.UseHands = true
SWEP.ViewModelFlip = false
SWEP.ViewModelFOV = 90
SWEP.HoldType = "normal"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary = SWEP.Primary
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Range = 150
SWEP.HullSize = 16
SWEP.AttackDelay = 1.0

if CLIENT then
    -- Modele pas encore distribue (workshop) : mains vides plutot qu'un ERROR
    -- plein ecran. Cote serveur on ne touche a rien.
    if not file.Exists(MDL, "GAME") then
        SWEP.ViewModel = "models/weapons/c_arms.mdl"
        SWEP.WorldModel = ""
    end

    -- Redresse les menottes en main (modèle orienté pour un porte-outil).
    function SWEP:GetViewModelPosition(pos, ang)
        ang:RotateAroundAxis(ang:Forward(), 90)
        pos = pos + ang:Forward() * 6 + ang:Right() * 0.45
        return pos, ang
    end

    -- Le modèle n'est pas une arme riggée : sans repositionnement il se rend à
    -- l'origine du joueur (dans le torse). On l'ancre sur la main droite.
    -- Offsets ajustables : avant / droite / haut relatifs au bone.
    local WM_BONE = "ValveBiped.Bip01_R_Hand"
    local WM_POS  = Vector(3.6, 1.6, 0)
    local WM_ANG  = Angle(0, 0, 90)

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        if not IsValid(ply) or not ply:IsPlayer() then
            self:DrawModel()
            return
        end

        -- Index d'os caché (LookupBone par frame interdit), invalidé si le
        -- modèle du joueur change, sentinelle false pour un os absent.
        if self._wmBoneModel ~= ply:GetModel() then
            self._wmBoneModel = ply:GetModel()
            self._wmBoneIdx = nil
        end
        if self._wmBoneIdx == nil then
            self._wmBoneIdx = ply:LookupBone(WM_BONE) or false
        end
        if self._wmBoneIdx == false then
            self:DrawModel()
            return
        end

        local m = ply:GetBoneMatrix(self._wmBoneIdx)
        if not m then
            self:DrawModel()
            return
        end

        local pos, ang = LocalToWorld(WM_POS, WM_ANG, m:GetTranslation(), m:GetAngles())
        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:DrawModel()
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
    end
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy() return true end
function SWEP:Holster() return true end

-- Cible visée à portée (partagé par les deux clics).
function SWEP:TraceTarget()
    local ply = self:GetOwner()
    if not IsValid(ply) then return nil end

    local tr = util.TraceHull({
        start  = ply:GetShootPos(),
        endpos = ply:GetShootPos() + ply:GetAimVector() * self.Range,
        filter = ply,
        mins   = Vector(-self.HullSize, -self.HullSize, -self.HullSize),
        maxs   = Vector(self.HullSize, self.HullSize, self.HullSize),
        mask   = MASK_SHOT_HULL,
    })
    local ent = tr.Entity
    if not IsValid(ent) or not ent:IsPlayer() or not ent:Alive() then return nil end
    -- Un staff en mode staff ne se menotte pas.
    if ARK_EstModeStaff and ARK_EstModeStaff(ent) then return nil end
    return ent
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    self:SetNextPrimaryFire(CurTime() + self.AttackDelay)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    if not SERVER then return end

    -- Menotter est un pouvoir d'agent Keisatsu, verifie ici et pas seulement a
    -- la remise de l'arme (roue de service) : qui la tiendrait sans etre agent
    -- ne menotte personne. Module police absent = refus.
    if not (ARK_POLICE and ARK_POLICE.IsOfficer and ARK_POLICE.IsOfficer(ply)) then return end

    local target = self:TraceTarget()
    if not target then return end
    if target:GetNWBool("Ark_Cuffed", false) then
        ARK_POLICE_NotifyOrPrint(ply, "Ce ninja est déjà menotté.")
        return
    end
    -- Un systeme peut l'interdire un temps (spectateur fige par un sceau...) : ARK_PeutMenotter(menotteur, cible) rend false.
    if hook.Run("ARK_PeutMenotter", ply, target) == false then
        ARK_POLICE_NotifyOrPrint(ply, "Impossible de le menotter maintenant.")
        return
    end
    ARK_Menottes_Apply(ply, target)
end

function SWEP:SecondaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    self:SetNextSecondaryFire(CurTime() + self.AttackDelay)
    if not SERVER then return end

    local target = self:TraceTarget()
    if not target then return end
    if not target:GetNWBool("Ark_Cuffed", false) then
        ARK_POLICE_NotifyOrPrint(ply, "Ce ninja n'est pas menotté.")
        return
    end
    -- Le menotteur d'origine, un officier Keisatsu, ou n'importe qui si le
    -- menotteur n'est plus là (sinon la victime reste captive à vie).
    if target.Ark_CuffedBy == ply
        or not IsValid(target.Ark_CuffedBy)
        or (ARK_POLICE and ARK_POLICE.IsOfficer and ARK_POLICE.IsOfficer(ply)) then
        ARK_Menottes_Remove(target)
    else
        ARK_POLICE_NotifyOrPrint(ply, "Seul un officier peut le libérer.")
    end
end

if SERVER then

    -- Notification unifiée : passe par le système ARK si présent.
    function ARK_POLICE_NotifyOrPrint(ply, msg)
        if not IsValid(ply) then return end
        if ARK_SendNotification then
            ARK_SendNotification(ply, "Keisatsu", msg, "error")
        end
    end

    -- Laisse : distance de confort, puis rappel, puis repositionnement.
    local LEASH_SLACK = 160     -- en deçà, le menotté est totalement libre
    local LEASH_PULL  = 340     -- au-delà, il est tiré vers le menotteur
    local LEASH_SNAP  = 700     -- au-delà, il est ramené derrière lui
    local PULL_SPEED  = 300

    local UP32, DOWN256, UP8 = Vector(0, 0, 32), Vector(0, 0, 256), Vector(0, 0, 8)

    local function LeashName(target) return "Ark_Menottes_Leash_" .. target:EntIndex() end

    -- Ramène le menotté au sol derrière le menotteur (jamais dans un mur).
    local function SnapBehind(target, cuffer)
        local want = cuffer:GetPos() - cuffer:GetForward() * 60
        local tr = util.TraceLine({
            start = want + UP32, endpos = want - DOWN256,
            mask = MASK_SOLID, filter = { target, cuffer },
        })
        local dest = tr.Hit and (tr.HitPos + UP8) or want
        local hull = util.TraceHull({
            start = dest, endpos = dest,
            mins = target:OBBMins(), maxs = target:OBBMaxs(),
            mask = MASK_PLAYERSOLID, filter = { target, cuffer },
        })
        if hull.StartSolid then return end   -- on préfère ne pas TP que coincer
        target:SetPos(dest)
        target:SetVelocity(-target:GetVelocity())   -- joueurs : SetVelocity ADDITIONNE
    end

    local function StartLeash(target)
        timer.Create(LeashName(target), 0.15, 0, function()
            if not IsValid(target) or not target:GetNWBool("Ark_Cuffed", false) then
                if IsValid(target) then timer.Remove(LeashName(target)) end
                return
            end
            local holder = target.Ark_CuffedBy
            if not IsValid(holder) or not holder:Alive() or not target:Alive() then return end

            local diff = holder:GetPos() - target:GetPos()
            local zdiff = diff.z
            diff.z = 0
            local dist = diff:Length()

            if dist > LEASH_SNAP or math.abs(zdiff) > 250 then
                SnapBehind(target, holder)
            elseif dist > LEASH_SLACK then
                -- Tiré d'autant plus fort qu'il tire sur la laisse.
                local strength = math.Clamp((dist - LEASH_SLACK) / (LEASH_PULL - LEASH_SLACK), 0, 1)
                local want = diff:GetNormalized() * (PULL_SPEED * strength)
                local cur = target:GetVelocity()
                target:SetVelocity(Vector(want.x - cur.x, want.y - cur.y, 0))
            end
        end)
    end

    -- ── Blocage des inputs (hook pose/retire dynamiquement) ────────────────
    -- StartCommand tourne pour CHAQUE joueur a CHAQUE tick : laisse en
    -- permanence, il coute un appel Lua + un GetNWBool par joueur et par tick,
    -- 24h/24, pour un etat actif quelques minutes par jour. Registre des
    -- menottes + hook pose uniquement tant qu'il y a un menotte (meme pattern
    -- que le confinement de garde a vue, sv_police_custody.lua).
    -- Le registre est garde en global pour survivre a un rechargement du
    -- fichier : sinon un menotte resterait bloque par l'ancien hook, que plus
    -- personne ne pourrait retirer.
    ARK_MENOTTES_CUFFED = ARK_MENOTTES_CUFFED or {}
    local _cuffed = ARK_MENOTTES_CUFFED
    local CMD_NAME = "Ark_Menottes_BlockInput"
    local _cmdActive = false

    -- Un menotté garde son déplacement, mais ne frappe pas et ne change pas
    -- d'arme : seuls les boutons d'action sont retirés.
    local function CuffBlockInput(ply, cmd)
        if not _cuffed[ply] then return end
        cmd:RemoveKey(IN_ATTACK)
        cmd:RemoveKey(IN_ATTACK2)
        cmd:RemoveKey(IN_RELOAD)
        cmd:RemoveKey(IN_SPEED)   -- pas de course chakra en étant tenu
    end

    local function UpdateCuffHooks()
        local want = next(_cuffed) ~= nil
        if want and not _cmdActive then
            hook.Add("StartCommand", CMD_NAME, CuffBlockInput)
            _cmdActive = true
        elseif not want and _cmdActive then
            hook.Remove("StartCommand", CMD_NAME)
            _cmdActive = false
        end
    end

    -- Rechargement du fichier : le hook pose par la version precedente pointe
    -- sur son ancienne closure. On repart de zero et on le repose s'il y a
    -- encore quelqu'un de menotte.
    hook.Remove("StartCommand", CMD_NAME)
    UpdateCuffHooks()

    -- Filet de hot-deploy : un joueur menotte par la build precedente n'est pas
    -- force d'etre au registre (global cree a ce chargement-ci si le fichier est
    -- neuf). Sans ce balayage il garde l'etat menotte sans qu'aucun hook ne
    -- bloque ses inputs — menotte de nom seulement, jusqu'a sa liberation.
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:GetNWBool("Ark_Cuffed", false) then _cuffed[ply] = true end
    end
    UpdateCuffHooks()

    function ARK_Menottes_Apply(cuffer, target)
        if not IsValid(cuffer) or not IsValid(target) then return end

        target:SetNWBool("Ark_Cuffed", true)
        target.Ark_CuffedBy = cuffer
        _cuffed[target] = true
        UpdateCuffHooks()

        -- Mode combat coupé et verrouillé (Ark_Cuffed est dans les flags de
        -- transformation) : plus de jutsu tant qu'il est menotté.
        if ARK_TransformLockCombat then ARK_TransformLockCombat(target) end
        if ARK_CheckTransformationCombatExit then ARK_CheckTransformationCombatExit(target) end

        -- Les outils de la roue police lui sont retirés s'il en portait.
        if ARK_POLICE_WHEEL then
            for _, class in ipairs(ARK_POLICE_WHEEL.AllWeapons()) do
                if target:HasWeapon(class) then target:StripWeapon(class) end
            end
        end

        StartLeash(target)
        target:EmitSound("npc/metropolice/gear" .. math.random(1, 6) .. ".wav", 70, 100)
        cuffer:EmitSound("npc/metropolice/vo/holdit.wav", 60, 100)
    end

    function ARK_Menottes_Remove(target)
        if not IsValid(target) then return end

        target:SetNWBool("Ark_Cuffed", false)
        target.Ark_CuffedBy = nil
        _cuffed[target] = nil
        UpdateCuffHooks()
        timer.Remove(LeashName(target))

        target:Freeze(false)   -- filet : d'anciennes menottes pouvaient figer
        if ARK_TransformUnlockCombat then ARK_TransformUnlockCombat(target) end

        target:EmitSound("doors/door_latch3.wav", 75, 100)
    end

    hook.Add("PlayerSwitchWeapon", "Ark_Menottes_BlockSwitch", function(ply)
        if ply:GetNWBool("Ark_Cuffed", false) then return true end
    end)

    hook.Add("ARK_CanEnterCombatMode", "Ark_Menottes_NoCombat", function(ply)
        if ply:GetNWBool("Ark_Cuffed", false) then return false end
    end)

    hook.Add("CanPlayerUseJutsu", "Ark_Menottes_NoJutsu", function(ply)
        if ply:GetNWBool("Ark_Cuffed", false) then return false end
    end)

    -- E sur un joueur, menottes en main : ouvre le formulaire d'amende.
    -- Debounce par officier (E maintenu spamme PlayerUse).
    hook.Add("PlayerUse", "Ark_Menottes_FineOnUse", function(ply, ent)
        if not ARK_MenuPeutMontrer(ent) then return end
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "ark_swep_menottes" then return end
        if not (ARK_POLICE and ARK_POLICE.Can and ARK_POLICE.Can(ply, "fine")) then return end
        if (ply.Ark_MenottesNextUse or 0) > CurTime() then return end
        ply.Ark_MenottesNextUse = CurTime() + 0.6

        net.Start("ArkPolice_OpenFineOn")
            net.WriteEntity(ent)
        net.Send(ply)
        return false   -- pas de +use classique sur le joueur
    end)

    -- Detache la laisse sans liberer : le suspect reste menotte, mais plus
    -- personne ne le tire. N'importe quel officier peut alors le liberer.
    function ARK_Menottes_Detach(target)
        if not IsValid(target) then return end
        target.Ark_CuffedBy = nil
        timer.Remove(LeashName(target))
    end

    -- Purge du registre a la deconnexion : la table est indexee par entite, une
    -- entree laissee derriere garderait le hook StartCommand pose pour rien.
    -- Nom SANS prefixe "Ark_" : le scheduler de deconnexion differe ces hooks
    -- et remplace `ply` par un snapshot, qui ne serait plus la meme cle.
    hook.Add("PlayerDisconnected", "ArkMenottes_CuffSetDC", function(ply)
        if _cuffed[ply] == nil then return end
        _cuffed[ply] = nil
        UpdateCuffHooks()
        if IsValid(ply) then timer.Remove(LeashName(ply)) end
    end)

    hook.Add("PlayerDeath", "Ark_Menottes_DeathCleanup", function(ply)
        -- Le menotte meurt : il est libere.
        if ply:GetNWBool("Ark_Cuffed", false) then
            ARK_Menottes_Remove(ply)
        end

        -- Le MENOTTEUR meurt : on coupe la laisse de ses prisonniers. Sans ca,
        -- le timer reprend a son respawn et teleporte le suspect a travers la
        -- map jusqu'a son point de reapparition.
        for _, p in ipairs(player.GetAll()) do
            if p ~= ply and p.Ark_CuffedBy == ply then
                ARK_Menottes_Detach(p)
                if ARK_SendNotification then
                    ARK_SendNotification(p, "Keisatsu",
                        "L'agent qui vous tenait est hors service — vous restez menotté.", "info")
                end
            end
        end
    end)

end

