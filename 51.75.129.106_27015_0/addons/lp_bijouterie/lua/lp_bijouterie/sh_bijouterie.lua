-- oink.industries
-- lua source: addons/lp_bijouterie/lua/lp_bijouterie/sh_bijouterie.lua
--[[-------------------------------------------------------------------------
    lp_bijouterie : partagé — qui est policier / braqueur, réglages imposés aux addons (après chaque chargement de
    leur configuration, y compris celle envoyée par le serveur au client), contact du receleur.
---------------------------------------------------------------------------]]
local B = LPBij
local cfg = B.Config

function B.EstPolice(ply)
    return IsValid(ply) and ply:IsPlayer() and LPPolice ~= nil and LPPolice.EstAgent ~= nil and LPPolice.EstAgent(ply) == true
end
function B.EstBraqueur(ply)
    if not IsValid(ply) or not ply:IsPlayer() or B.EstPolice(ply) then return false end
    local n = team.GetName(ply:Team())
    for _, m in ipairs(cfg.Metiers) do if m == n then return true end end
    return false
end

-- valeur et poids d'une liste de bijoux de l'addon ({ jewelry = { [modèle] = { number } }, showcase = … })
function B.Valeur(liste)
    local v, kg = 0, 0
    for modele, l in pairs(istable(liste) and istable(liste.jewelry) and liste.jewelry or {}) do
        local b = cfg.Bijoux[modele]
        local n = tonumber(istable(l) and l.number) or 0
        if b then v, kg = v + b.prix * n, kg + b.poids * n end
    end
    return v, kg
end

-- Le marteau d'origine tire une balle, même sur le cadre. Conserver
-- l'animation prédite, puis laisser la vitrine traiter le coup côté serveur.
local function frapper(self)
    local joueur = self:GetOwner()
    if not IsValid(joueur) then return end
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    joueur:SetAnimation(PLAYER_ATTACK1)
    if CLIENT then return end
    joueur:ViewPunch(Angle(5, 5, 0))

    local origine = joueur:GetShootPos()
    local tr = util.TraceLine({
        start = origine, endpos = origine + joueur:GetAimVector() * 100,
        filter = joueur, mask = MASK_SHOT,
    })
    local vitre = tr.Entity
    if not tr.Hit or tr.MatType ~= MAT_GLASS or not IsValid(vitre)
        or vitre.Base ~= "jewelryrobbery_glass_base" or vitre:Health() <= 0 then return end

    local avant, cassee = vitre:Health(), vitre:GetIsBroken()
    local coup = DamageInfo()
    coup:SetAttacker(joueur)
    coup:SetInflictor(self)
    coup:SetDamageType(DMG_CLUB)
    coup:SetDamagePosition(tr.HitPos)
    coup:SetDamage(10)
    vitre:TakeDamageInfo(coup)
    if not IsValid(vitre) or vitre:Health() >= avant then return end

    local bris = not cassee and vitre:GetIsBroken()
    local son = bris and "glass_largesheet_break" or "glass_sheet_impact_soft"
    sound.Play("physics/glass/" .. son .. math.random(1, 3) .. ".wav", tr.HitPos, bris and 80 or 72, 100, 1)
end

local function installerMarteau()
    local marteau = weapons.GetStored("jewelry_robbery_hammer")
    if marteau then marteau.PrimaryAttack = frapper end
end
hook.Add("OnReloaded", "LPBij.Marteau", installerMarteau)

local function appliquer()
    if not AdvancedRobbery or not AdvancedRobbery.Config or not Jewelry_Robbery or not Jewelry_Robbery.Config then return false end
    -- qui est qui (fonctions globales de l'addon, appelées par nom partout dans son code)
    AdvancedRobbery_IsPolice = B.EstPolice
    AdvancedRobbery_IsRobber = B.EstBraqueur
    local A = AdvancedRobbery.Config
    A.IsRobberyLimitedToRobbers = true
    A.RobberTeams = table.Copy(cfg.Metiers)
    A.isCPPolice, A.OtherPoliceTeams = false, {}
    A.NumberPoliceMin = cfg.PoliceMin
    A.TimeBetween2Robbery = cfg.DelaiBraquages
    A.TimeToResetEverything = cfg.DureeMax
    A.TimeBrokenAlarmAdvert = cfg.AlarmeCassee
    A.TimeNPCWait = cfg.Attente
    A.TimeBetween2CallNPC = cfg.DelaiAppel
    A.PercentageEarnedByPolice = 0
    -- français
    AdvancedRobbery.Lang = "fr"
    local fr = AdvancedRobbery.Language and AdvancedRobbery.Language.fr
    if fr then
        fr[2] = "Receleur : « OK, je t'envoie l'adresse. Sois là dans 2 minutes. »"
        fr[3] = "Receleur : « Je ne peux pas maintenant. Rappelle plus tard. »"
        fr[4] = "Receleur : « Non. Fais-moi une meilleure offre. »"
        fr[5] = "Receleur : « Tu te fous de moi ? Dégage. »"
        fr[6] = "Receleur : « Marché conclu. »"
        fr[13] = "Receleur"
        fr[18] = "Maintiens E pour voler le bijou"
        fr[14] = "Maintiens E pour prendre le sac"
        fr[15] = "Maintiens E pour saisir le sac"
        -- 1.0.1 : certains fichiers de l'addon gardent la langue lue au chargement (« en ») dans une variable locale
        -- → on recopie le français dans la table anglaise, sur place (même table référencée par ces fichiers)
        local en = AdvancedRobbery.Language.en
        if istable(en) and en ~= fr then for k, v in pairs(fr) do en[k] = v end end
    end
    local J = Jewelry_Robbery.Config
    J.Language = "fr"
    for _, phrase in pairs(istable(J.Lang) and J.Lang or {}) do         -- 1.0.1 : même problème (« Jewelery braking »)
        if istable(phrase) and isstring(phrase.fr) then phrase.en = phrase.fr end
    end
    J.ListJewelry = J.ListJewelry or {}
    for modele, b in pairs(cfg.Bijoux) do
        local e = J.ListJewelry[modele] or { model = modele, scale = 1 }
        e.name, e.price_blackmarket, e.weight, e.model = b.nom, b.prix, b.poids, modele
        J.ListJewelry[modele] = e
    end
    Jewelry_Robbery.AvailableWeapons = table.Copy(cfg.Armes)
    -- contact du receleur dans tous les téléphones
    if LPTel and LPTel.AjouterContactSysteme then LPTel.AjouterContactSysteme(cfg.Numero, cfg.NomContact) end
    -- la configuration de l'addon peut être rechargée (fichier, outil, envoi au client) : on réapplique à chaque fois
    local SF = AdvancedRobbery.ScriptFunc or {}
    for _, cle in ipairs({ 0, "config" }) do
        local f = SF[cle]
        if f and f.SetConfig and not f.LPBijEnveloppe then
            local orig = f.SetConfig
            f.SetConfig = function(...) orig(...) appliquer() end
            f.LPBijEnveloppe = true
        end
    end
    B.Applique = true
    return true
end
B.Appliquer = appliquer

appliquer()
hook.Add("Initialize", "LPBij.Reglages", function()
    timer.Simple(0, function()
        installerMarteau()
        if not appliquer() then MsgC(Color(230, 80, 80), "[lp_bijouterie] Advanced Jewelry Robbery introuvable : rien n'est modifié.\n") end
    end)
end)

