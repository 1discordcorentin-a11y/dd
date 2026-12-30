-- oink.industries
-- lua source: addons/ark_toshi/lua/weapons/weapon_ark_toshi.lua
-- Arme du taijutsu expert : donnée à la place des poings du serveur en mode combat (B), aux seuls personnages
-- d'art Taijutsu qui ont la voie de l'expert (sv_ark_toshi_combat.lua, « Modes »), retirée à la sortie.
-- Clic gauche = coup suivant du combo (M1), ou parade quand la garde (F) est tenue. Clic droit : brise-garde.

SWEP.PrintName = "Combat"
SWEP.Category = "Ark_Toshi"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 0
-- un clic = un coup (l'attaque part à l'appui, pas en maintien)
SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

function SWEP:Initialize()
    self:SetHoldType("fist")
end

-- Tenue : poings, ou sabre pour les styles kenjutsu (lame en main seulement).
-- 21/11 (Toshi : « marcher comme avec le système de combat de base, la garde en main, sur les côtés ») : mains nues, la
-- posture de combat du serveur (ARK_PostureDe, celle que portent les poings, ark_swep_poings) au lieu de « fist » : le
-- vrai modèle y prend la marche en garde, les pas de côté et la course en garde (Shift) du combat de base, quand notre
-- proxy le laisse marcher (K.MarcheDeBase). Relue deux fois par seconde, comme les poings.
function SWEP:Think()
    local ply = self:GetOwner()
    if not IsValid(ply) then return end
    local armes = Ark_Toshi.Config.ARMES[ply:GetNWString("Ark_Toshi_Style", Ark_Toshi.Config.STYLE_DEFAUT)]
    local mainsNues = "fist"
    if ARK_PostureDe then
        local t = CurTime()
        if not self.Ark_PostureT or t >= self.Ark_PostureT then
            self.Ark_PostureT = t + 0.5
            self.Ark_Posture = ARK_PostureDe(ply)
        end
        mainsNues = self.Ark_Posture or mainsNues
    end
    local tenue = (armes and Ark_Toshi.Combat.LameEnMain(ply)) and armes.prise or mainsNues
    if self:GetHoldType() ~= tenue then self:SetHoldType(tenue) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.05)
    if CLIENT then
        -- 18/11 : le geste du coup part au clic chez le joueur local (prédiction, cl_ark_toshi_combat.lua) ; le serveur
        -- le confirme par son message d'anims, ou le coupe s'il refuse le coup
        if IsFirstTimePredicted() and Ark_Toshi.PredireCoup then Ark_Toshi.PredireCoup(self:GetOwner()) end
        return
    end
    local ply = self:GetOwner()
    local K = Ark_Toshi.Combat
    if K and K.EnCombat(ply) then K.ClicGauche(ply) end
end

-- Clic droit en mode combat : brise-garde ; hors mode combat : rien
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.2)
    if CLIENT then return end
    local K = Ark_Toshi.Combat
    local ply = self:GetOwner()
    if K and K.BriseGarde and K.EnCombat(ply) then K.BriseGarde(ply) end
end
function SWEP:Reload() end

