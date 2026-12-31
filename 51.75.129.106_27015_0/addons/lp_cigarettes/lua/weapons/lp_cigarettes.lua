-- oink.industries
-- lua source: addons/lp_cigarettes/lua/weapons/lp_cigarettes.lua
--[[-------------------------------------------------------------------------
    lp_cigarettes : le paquet de cigarettes (arme, partagé)
    Nombre de cigarettes dans le paquet = Clip1 (gardé quand on range le paquet dans le sac à dos).

    Clic gauche, selon l'état :
      paquet en main     → sortir une cigarette (−1 dans le paquet)
      cigarette éteinte  → l'allumer au briquet
      cigarette allumée  → tirer une bouffée (fumée soufflée visible par les joueurs proches)
    Clic droit : offrir une cigarette du paquet au joueur visé (à moins de ~1,5 m).
    Une cigarette allumée se consume seule (4 min) ou en ~8 bouffées, puis le mégot est jeté.
    Ranger le paquet : cigarette allumée jetée, cigarette éteinte remise dans le paquet.
    Paquet vide (et plus de cigarette en main) : il disparaît.

    Toute la logique d'état est au serveur (NetworkVars) ; le client ne fait que l'image et le son.
    Pas de net message, pas de hook global, pas de timer : seulement le Think de l'arme tenue.
---------------------------------------------------------------------------]]
AddCSLuaFile()

local L = LPCig
local cfg, T = L.Config, L.Temps
local PAQUET, ETEINTE, ALLUMEE = L.PAQUET, L.ETEINTE, L.ALLUMEE
local A_RIEN, A_SORTIR, A_ALLUMER, A_TIRER = L.A_RIEN, L.A_SORTIR, L.A_ALLUMER, L.A_TIRER

SWEP.PrintName = "Paquet de cigarettes"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Instructions = "Clic gauche : sortir une cigarette, l'allumer, fumer. Clic droit : offrir une cigarette."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.ViewModel = "models/customhq/v_cig.mdl"
SWEP.WorldModel = "models/customhq/cig_w.mdl"
SWEP.ViewModelFOV = 70
SWEP.UseHands = true
SWEP.DrawCrosshair = false
SWEP.DrawAmmo = false
SWEP.HoldType = "normal"
SWEP.BobScale = 0.5
SWEP.SwayScale = 0.5

SWEP.Primary.ClipSize = cfg.Max
SWEP.Primary.DefaultClip = cfg.Paquet
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local MODELE_ALLUME = "models/customhq/ciglit_w.mdl"

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "Etat")
    self:NetworkVar("Int", 1, "Action")
    self:NetworkVar("Float", 0, "ActionT0")
    self:NetworkVar("Float", 1, "Reste")      -- % de la cigarette allumée qui reste
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    self:SetEtat(PAQUET)
    self:SetAction(A_RIEN)
    self:SetReste(100)
end

local function demarrer(self, action, anim, duree)
    self:SetAction(action)
    self:SetActionT0(CurTime())
    self:SendWeaponAnim(anim)
    self:SetNextPrimaryFire(CurTime() + duree)
    self:SetNextSecondaryFire(CurTime() + duree)
end

function SWEP:Deploy()
    self:SetEtat(PAQUET)
    self:SetAction(A_RIEN)
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 1)
    return true
end

---------------------------------------------------------------- fin de cigarette / rangement (serveur)
-- cigarette en main perdue (allumée) ou remise dans le paquet (éteinte) ; paquet vide → retiré
function SWEP:LPFinCigarette(remettre)
    if CLIENT then return end
    if remettre and self:GetEtat() == ETEINTE then self:SetClip1(self:Clip1() + 1) end
    self:SetEtat(PAQUET)
    self:SetAction(A_RIEN)
    self:SetReste(100)
    if self:Clip1() <= 0 then
        local ply = self:GetOwner()
        timer.Simple(0, function()
            if IsValid(self) and IsValid(ply) and self:GetOwner() == ply and self:Clip1() <= 0 then
                L.Dire(ply, "Paquet de cigarettes terminé.")
                ply:StripWeapon(L.Classe)
            end
        end)
    end
end

function SWEP:Holster()
    if CLIENT and self:GetEtat() == ALLUMEE and IsFirstTimePredicted() and self:GetOwner() == LocalPlayer() then
        L.Megot(self:GetOwner())
    end
    self:LPFinCigarette(true)
    return true
end

function SWEP:OnDrop()
    self:LPFinCigarette(true)
end

---------------------------------------------------------------- clic gauche
function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    if not IsValid(ply) or self:GetAction() ~= A_RIEN then return end
    local etat = self:GetEtat()
    if etat == PAQUET then
        if self:Clip1() <= 0 then self:LPFinCigarette(false) return end
        demarrer(self, A_SORTIR, ACT_VM_SECONDARYATTACK, T.sortirFin)
    elseif etat == ETEINTE then
        if ply:WaterLevel() >= 2 then return end
        demarrer(self, A_ALLUMER, ACT_VM_RELOAD, T.allumerFin)
    elseif etat == ALLUMEE then
        demarrer(self, A_TIRER, ACT_VM_PRIMARYATTACK, T.tirerFin)
        self.BobScale, self.SwayScale = 0.1, 0.1
    end
end

---------------------------------------------------------------- clic droit : offrir une cigarette
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + cfg.OffrirDelai)
    if CLIENT then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or self:GetAction() ~= A_RIEN then return end
    local cible = ply:GetEyeTrace().Entity
    if not (IsValid(cible) and cible:IsPlayer()) then return end
    if self:Clip1() <= 0 then L.Dire(ply, "Ton paquet est vide.", true) return end
    if L.Offrir(ply, cible) then
        self:SetClip1(self:Clip1() - 1)
        ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_GIVE, true)
        if self:Clip1() <= 0 and self:GetEtat() == PAQUET then self:LPFinCigarette(false) end
    end
end

function SWEP:Reload() end

---------------------------------------------------------------- déroulement des actions (partagé)
-- chaque étape n'a lieu qu'une fois par action (clé = heure de début), même si le client re-prédit le tick
function SWEP:LPEtape(nom, t)
    local t0 = self:GetActionT0()
    if CurTime() - t0 < t then return false end
    self.lpFaits = self.lpFaits or {}
    if self.lpFaits.t0 ~= t0 then self.lpFaits = { t0 = t0 } end
    if self.lpFaits[nom] then return false end
    if CLIENT and not IsFirstTimePredicted() then return false end
    self.lpFaits[nom] = true
    return true
end

local function clientPremier(self)
    return CLIENT and self:GetOwner() == LocalPlayer()
end

function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    local action, etat = self:GetAction(), self:GetEtat()

    -- sous l'eau : la cigarette s'éteint
    if SERVER and etat ~= PAQUET and ply:WaterLevel() >= 3 then
        L.Dire(ply, "Ta cigarette s'est éteinte.")
        self:LPFinCigarette(false)
        return
    end

    if action == A_SORTIR then
        if self:LPEtape("sortie", T.sortir) and SERVER then
            self:SetClip1(math.max(self:Clip1() - 1, 0))
            self:SetEtat(ETEINTE)
            self:SetAction(A_RIEN)
        end
    elseif action == A_ALLUMER then
        if clientPremier(self) then
            if self:LPEtape("ouvre", T.briquetOuvre) then surface.PlaySound("drugsmokeables/zippo_open.wav") end
            if self:LPEtape("flamme", T.briquetFlamme) then
                local vm = ply:GetViewModel()
                if L.Flamme and IsValid(vm) and GetViewEntity() == ply then ParticleEffectAttach("lighter_flame", PATTACH_POINT_FOLLOW, vm, 2) end
                surface.PlaySound("drugsmokeables/flick" .. math.random(1, 4) .. ".wav")
            end
            if self:LPEtape("eteint", T.briquetEteint) then
                local vm = ply:GetViewModel()
                if IsValid(vm) then vm:StopParticleEmission() end
            end
            if self:LPEtape("ferme", T.briquetFerme) then surface.PlaySound("drugsmokeables/zippo_close.wav") end
        end
        if self:LPEtape("allume", T.allume) and SERVER then
            self:SetEtat(ALLUMEE)
            self:SetReste(100)
        end
        if CurTime() - self:GetActionT0() >= T.allumerFin and SERVER then self:SetAction(A_RIEN) end
    elseif action == A_TIRER then
        if self:LPEtape("rabaisse", T.rabaisser) then
            self:SendWeaponAnim(ACT_VM_PRIMARYATTACK_1)
            self.BobScale, self.SwayScale = 0.5, 0.5
        end
        if self:LPEtape("souffle", T.souffle) then
            -- son et fumée : le serveur les envoie aux autres joueurs, le client du fumeur les fait lui-même
            self:EmitSound("player/suit_sprint.wav", 60, 60, 0.6)
            local ed = EffectData()
            ed:SetOrigin(ply:EyePos())
            ed:SetNormal(ply:GetAimVector())
            ed:SetEntity(ply)
            util.Effect("lp_cigarette_fumee", ed)
            if SERVER then self:SetReste(self:GetReste() - cfg.Bouffee) end
        end
        if self:LPEtape("toux", T.toux) and util.SharedRandom("lp_cig" .. self:GetActionT0(), 0, 1) < 1 / cfg.Toux then
            self:EmitSound("ambient/voices/cough" .. math.random(1, 4) .. ".wav", 65, 100, 0.8)
        end
        if CurTime() - self:GetActionT0() >= T.tirerFin and SERVER then self:SetAction(A_RIEN) end
    end

    -- combustion (serveur) : une seconde à la fois ; cigarette finie → mégot jeté, retour au paquet
    if SERVER and self:GetEtat() == ALLUMEE then
        local maintenant = CurTime()
        self.lpBrule = self.lpBrule or maintenant
        if maintenant - self.lpBrule >= 1 then
            self:SetReste(self:GetReste() - (maintenant - self.lpBrule) * 100 / cfg.Duree)
            self.lpBrule = maintenant
        end
        if self:GetReste() <= 0 and self:GetAction() == A_RIEN then self:LPFinCigarette(false) end
    else
        self.lpBrule = nil
    end

    -- client du fumeur : mégot quand la cigarette se termine d'elle-même
    if clientPremier(self) then
        local prec = self.lpEtatPrec
        self.lpEtatPrec = self:GetEtat()
        if prec == ALLUMEE and self.lpEtatPrec == PAQUET and ply:Alive() and ply:WaterLevel() < 3 then L.Megot(ply) end
    end
end

---------------------------------------------------------------- dessin (client)
if CLIENT then
    -- fumée au bout de la cigarette, vue à la première personne (positions reprises de l'addon d'origine)
    function SWEP:ViewModelDrawn(vm)
        if self:GetEtat() ~= ALLUMEE or (self.lpVoluteVM or 0) > CurTime() then return end
        self.lpVoluteVM = CurTime() + 0.12
        local a = vm:GetAttachment(1)
        if not a then return end
        local ang = a.Ang
        local p = a.Pos + ang:Right() * -5.92 + ang:Up() * -2.61
        local t = CurTime() - self:GetActionT0()
        local action = self:GetAction()
        if action == A_ALLUMER and t >= T.allume and t < T.briquetEteint then p = p + ang:Up() * -1.2 + ang:Forward() * -2 end
        if action == A_TIRER and t >= 0.3 and t < 6.13 then p = p + ang:Up() * 2.15 + ang:Right() * 0.9 + ang:Forward() * -0.13 end
        L.Volute(p, 0.3)
    end

    -- cigarette à la bouche (vue par les autres et à la 3e personne)
    function SWEP:LPPositionBouche(ply)
        local att = ply:LookupAttachment("mouth")
        if not att or att <= 0 then return end
        local a = ply:GetAttachment(att)
        local tete = ply:LookupBone("ValveBiped.Bip01_Head1")
        if not a or not tete then return end
        local _, ang = ply:GetBonePosition(tete)
        if not ang then return end
        ang:RotateAroundAxis(self:GetUp(), 90)
        return a.Pos + a.Ang:Forward() * 0.12, ang
    end

    function SWEP:DrawWorldModel()
        local ply = self:GetOwner()
        if not IsValid(ply) then self:DrawModel() return end          -- paquet posé au sol
        local etat = self:GetEtat()
        if etat == PAQUET then return end
        local pos, ang = self:LPPositionBouche(ply)
        if not pos then return end
        local m = self.lpModele
        if not IsValid(m) then
            m = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
            if not IsValid(m) then return end
            m:SetNoDraw(true)
            m:SetModelScale(0.65, 0)
            self.lpModele = m
        end
        local voulu = etat == ALLUMEE and MODELE_ALLUME or self.WorldModel
        if m:GetModel() ~= voulu then m:SetModel(voulu) m:SetModelScale(0.65, 0) end
        m:SetPos(pos)
        m:SetAngles(ang)
        m:SetupBones()
        m:DrawModel()
        -- volute au bout de la cigarette, seulement si elle est dessinée et assez proche
        if etat == ALLUMEE and (self.lpVolute or 0) < CurTime()
            and EyePos():DistToSqr(pos) < cfg.DistanceFumee * cfg.DistanceFumee then
            self.lpVolute = CurTime() + 0.25
            L.Volute(pos + ang:Up() * 3.7, 0.4)
        end
    end

    function SWEP:OnRemove()
        if IsValid(self.lpModele) then self.lpModele:Remove() end
    end

    -- petite étiquette en bas de l'écran : cigarettes restantes et touches
    local fond, texte, doux = Color(11, 20, 40, 200), Color(243, 239, 227), Color(198, 163, 94)
    function SWEP:DrawHUD()
        if GetViewEntity() ~= LocalPlayer() then return end
        local n = self:Clip1()
        local etat = self:GetEtat()
        local ligne = n .. (n > 1 and " cigarettes" or " cigarette") .. " dans le paquet"
        local aide = etat == PAQUET and "Clic gauche : sortir une cigarette"
            or etat == ETEINTE and "Clic gauche : allumer"
            or "Clic gauche : tirer une bouffée"
        aide = aide .. "   ·   Clic droit : offrir"
        surface.SetFont("DermaDefaultBold")
        local w1 = surface.GetTextSize(ligne)
        surface.SetFont("DermaDefault")
        local w2 = surface.GetTextSize(aide)
        local w = math.max(w1, w2) + 28
        local x, y = ScrW() / 2 - w / 2, ScrH() - 118
        draw.RoundedBox(6, x, y, w, 42, fond)
        draw.SimpleText(ligne, "DermaDefaultBold", ScrW() / 2, y + 12, texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(aide, "DermaDefault", ScrW() / 2, y + 29, doux, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

