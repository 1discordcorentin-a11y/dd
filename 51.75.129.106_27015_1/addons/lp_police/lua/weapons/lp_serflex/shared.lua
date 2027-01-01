-- oink.industries
-- lua source: addons/lp_police/lua/weapons/lp_serflex/shared.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : serflex (attaches en plastique, objet illégal vendu par le PNJ)
    Actions selon ce qui est visé (aides à côté du viseur) :
      personne libre (de dos ou mains vides) : clic gauche = attacher (2 s, consomme 1 serflex)
      personne attachée aux serflex          : clic gauche = couper (5 s)
      personne attachée aux serflex          : E = traîner / lâcher ; R = bâillonner / retirer le bâillon
                                               (seulement celui qui l'a attachée : il choisit de la bâillonner ou non)
      en la traînant                         : clic droit sur un véhicule = l'y mettre
      véhicule avec une personne attachée    : clic droit = la sortir
    Couper des serflex : clic gauche sur la personne attachée (5 s) ; sans cet objet, touche E (tout joueur libre).
    Le nombre de serflex portés est la munition de l'objet. Tout est revérifié côté serveur
    (lp_police/sv_serflex.lua).
    Modèle maison « lp_serflex.mdl » (pack Workshop) : dans la main en vue 1re et 3e personne.
    Vue 1re personne : mains du modèle « c_grenade » (la grenade est cachée) + serflex dans la main droite.
    Sans le pack (modèle absent) : rien n'est affiché, l'objet fonctionne quand même.
---------------------------------------------------------------------------]]
AddCSLuaFile()

local function cfg() return LPPolice and LPPolice.Config and LPPolice.Config.Serflex end

SWEP.PrintName = "Serflex"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Vise une personne : les actions possibles s'affichent à côté du viseur"
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = true      -- menu Q (Armes → Liberty Paris), réservé aux admins (AdminOnly) : pour tester
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
local MODELE = "models/libertyparis/police/lp_serflex.mdl"
local present = util.IsValidModel(MODELE)
SWEP.ViewModel = present and "models/weapons/c_grenade.mdl" or ""
SWEP.WorldModel = present and MODELE or ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.AutoSwitchTo = false
SWEP.Weight = 0

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 3          -- remplacé par Config.Serflex.ParObjet à l'initialisation
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "lp_serflex"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
    self:SetHoldType("slam")
    local c = cfg()
    if c then self.Primary.DefaultClip = c.ParObjet end
end
function SWEP:Deploy()
    local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
    if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_DRAW) >= 0 then
        self:SendWeaponAnim(ACT_VM_DRAW)
        self.RetourRepos = CurTime() + vm:SequenceDuration()
    end
    self.LPDeploye = CurTime()
    return true
end
-- après l'animation de sortie : animation d'attente (sinon la main reste figée sur la dernière image)
function SWEP:Think()
    if self.RetourRepos and CurTime() >= self.RetourRepos then
        self.RetourRepos = nil
        local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
        if IsValid(vm) and vm:SelectWeightedSequence(ACT_VM_IDLE) >= 0 then self:SendWeaponAnim(ACT_VM_IDLE) end
    end
end

if CLIENT then
    -- modèle client réutilisé (main 3e personne, vue 1re personne)
    local function modele(self, cle)
        local c = cfg()
        local chemin = c and c.Modele or MODELE
        if IsValid(self[cle]) then return self[cle] end
        if not util.IsValidModel(chemin) then return end
        local e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(e) then return end
        e:SetNoDraw(true)
        self[cle] = e
        return e
    end
    local function placer(e, r, pos, ang, flags)
        local p, a = LocalToWorld(r.Pos, r.Ang, pos, ang)
        e:SetModelScale(r.Echelle or 1, 0)
        e:SetPos(p)
        e:SetAngles(a)
        e:SetupBones()
        e:DrawModel(flags)
    end

    -- 3e personne : accrochés à la main droite. Position = os de la main (suit les animations) ;
    -- orientation = direction du joueur (prévisible, quel que soit le modèle de personnage).
    -- EnMain.Pos : (avant, gauche, haut) dans le repère du joueur.
    function SWEP:DrawWorldModel(flags)
        local ply = self:GetOwner()
        if not IsValid(ply) then if self.WorldModel ~= "" then self:DrawModel(flags) end return end
        local c = cfg()
        local e = modele(self, "LPModeleMain")
        if not c or not e then return end
        -- attache de la main droite utilisée par toutes les armes (orientation standard) ; sinon l'os de la main
        local id = ply:LookupAttachment("anim_attachment_RH")
        local att = id and id > 0 and ply:GetAttachment(id)
        if att then return placer(e, c.EnMain, att.Pos, att.Ang, flags) end
        local idOs = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        local m = idOs and ply:GetBoneMatrix(idOs)
        if m then placer(e, c.EnMain, m:GetTranslation(), Angle(0, ply:EyeAngles().y, 0), flags) end
    end

    -- 1re personne : on cache la grenade du modèle de vue et on met le serflex dans la main droite
    local function cacherGrenade(vm, cache)
        if not IsValid(vm) then return end
        for i = 0, vm:GetBoneCount() - 1 do
            local n = string.lower(vm:GetBoneName(i) or "")
            -- « grenade » ou goupille (« .pin », « _pin ») ; attention : « spine » contient « pin »
            if string.find(n, "grenade", 1, true) or n:match("[%._]pin$") or n:match("[%._]pin[%._]") then
                vm:ManipulateBoneScale(i, cache and Vector(0.001, 0.001, 0.001) or Vector(1, 1, 1))
            end
        end
    end
    function SWEP:PreDrawViewModel(vm)
        if self.ViewModel == "" then return true end
        cacherGrenade(vm, true)
    end
    -- Le réglage « Vue » est donné dans le repère de la caméra (prévisible), mais le serflex doit suivre la main
    -- (balancement en marchant, animations). À chaque sortie de l'objet, une fois la main AU REPOS (séquence
    -- d'attente affichée depuis 0,2 s), on mémorise la relation main ↔ caméra (ref = main⁻¹ × caméra) ;
    -- ensuite, à chaque image : objet = main × ref × réglage. Avant la mesure (animation de sortie) : rien n'est dessiné.
    -- (v précédente : la mesure pouvait être prise pendant l'animation de sortie, main encore en bas → serflex en l'air)
    local MAIN = "ValveBiped.Bip01_R_Hand"
    local function matrice(pos, ang) local m = Matrix() m:SetTranslation(pos) m:SetAngles(ang) return m end
    function SWEP:ViewModelDrawn(vm)
        local c = cfg()
        local e = modele(self, "LPModeleVue")
        if not c or not e or not IsValid(vm) then return end
        local id = vm:LookupBone(MAIN)
        local mh = id and vm:GetBoneMatrix(id)
        if not mh then return placer(e, c.Vue, EyePos(), EyeAngles()) end   -- modèle de vue sans main : repère caméra
        if not self.LPRef then
            local repos = vm:GetSequence() == vm:SelectWeightedSequence(ACT_VM_IDLE)
            if not repos then self.LPReposVu = nil return end
            self.LPReposVu = self.LPReposVu or RealTime()
            local depuis = RealTime() - self.LPReposVu
            local ply = self:GetOwner()
            local immobile = not IsValid(ply) or ply:GetVelocity():Length2D() < 5
            if depuis < 0.2 or (not immobile and depuis < 1.5) then return end
            self.LPRef = mh:GetInverseTR() * matrice(EyePos(), EyeAngles())
        end
        local m = mh * self.LPRef * matrice(c.Vue.Pos, c.Vue.Ang)
        e:SetModelScale(c.Vue.Echelle or 1, 0)
        e:SetPos(m:GetTranslation())
        e:SetAngles(m:GetAngles())
        e:SetupBones()
        e:DrawModel()
    end
    local function nettoyer(self)
        self.LPRef, self.LPReposVu = nil, nil   -- nouvelle mesure à la prochaine sortie
        local ply = self:GetOwner()
        if IsValid(ply) and ply == LocalPlayer() then cacherGrenade(ply:GetViewModel(), false) end
        if IsValid(self.LPModeleMain) then self.LPModeleMain:Remove() end
        if IsValid(self.LPModeleVue) then self.LPModeleVue:Remove() end
    end
    function SWEP:Holster() nettoyer(self) return true end
    function SWEP:OnRemove() nettoyer(self) end
end

---------------------------------------------------------------- contexte (client et serveur, même calcul)
local PORTEE_JOUEUR, PORTEE_VEHICULE = 110, 230
function SWEP:Contexte()
    local ply = self:GetOwner()
    if not IsValid(ply) then return {} end
    local c = cfg()
    local ctx = { escorte = LPPolice.Escorte and LPPolice.Escorte(ply) or nil }
    if IsValid(ctx.escorte) and not LPPolice.EstSerflex(ctx.escorte) then ctx.escorte = nil end
    local depart, dir = ply:GetShootPos(), ply:GetAimVector()
    local tr = util.TraceHull({ start = depart, endpos = depart + dir * PORTEE_JOUEUR, filter = ply,
        mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), mask = MASK_SHOT_HULL })
    local e = tr.Entity
    if IsValid(e) and e:IsPlayer() and e:Alive() then
        ctx.joueur = e
        ctx.attache = LPPolice.EstSerflex(e)
        ctx.menotte = LPPolice.EstMenottePolice(e)
        ctx.baillon = e:GetNW2Bool("LP_Baillon", false)
        ctx.monOtage = ctx.attache and e:GetNW2Entity("LPPol_Par") == ply
        ctx.aPortee = depart:Distance(tr.HitPos) <= ((c and c.Distance) or 90)
    end
    local trV = util.TraceLine({ start = depart, endpos = depart + dir * PORTEE_VEHICULE, filter = { ply, ctx.escorte }, mask = MASK_SHOT })
    local v = trV.Entity
    if IsValid(v) and not v:IsPlayer() then
        if not LPPolice.EstVehicule(v) and IsValid(v:GetParent()) and LPPolice.EstVehicule(v:GetParent()) then v = v:GetParent() end
        if LPPolice.EstVehicule(v) then
            ctx.vehicule = v
            ctx.passager = LPPolice.PassagerMenotte(v, true)
        end
    end
    return ctx
end

function SWEP:Actions(ctx)
    local a = {}
    local j = ctx.joueur
    local ply = self:GetOwner()
    if ctx.escorte then
        if ctx.vehicule then a.droite = { "vehicule", "Mettre dans le véhicule" } end
        if j == ctx.escorte then
            a.utiliser = { "lacher", "Lâcher" }
            if ctx.monOtage then a.recharger = { "baillon", ctx.baillon and "Retirer le bâillon" or "Bâillonner" } end
        end
        return a
    end
    if j and ctx.attache then
        a.gauche = { "couper", "Couper les serflex" }   -- clic gauche, comme pour les mettre (5 s)
        if not j:InVehicle() then a.utiliser = { "trainer", "Traîner" } end
        -- bâillonner : seulement celui qui a attaché la personne (il choisit de le faire ou non)
        if ctx.monOtage then a.recharger = { "baillon", ctx.baillon and "Retirer le bâillon" or "Bâillonner" } end
    elseif j and not ctx.menotte and ctx.aPortee and not j:InVehicle() then
        if IsValid(ply) and ply:GetAmmoCount(self.Primary.Ammo) > 0 then a.gauche = { "attacher", "Attacher (serflex)" } end
    elseif ctx.vehicule and ctx.passager then
        a.droite = { "sortir", "Sortir la personne" }
    end
    return a
end

function SWEP:Executer(id, ctx)
    local ply = self:GetOwner()
    local S = LPPolice.Serflex
    if not S or not LPPolice.MainsLibres(ply) then return end
    if id == "attacher" then
        if ply:GetNW2Float("LP_SerflexPose", 0) > 0 then return end
        S.Commencer(ply, ctx.joueur, self)
    elseif id == "couper" then
        if IsValid(ctx.joueur) then S.CommencerCoupe(ply, ctx.joueur) end
    elseif id == "baillon" then
        local cible = ctx.joueur
        if IsValid(cible) then S.Baillon(ply, cible, not cible:GetNW2Bool("LP_Baillon", false)) end
    elseif id == "vehicule" then
        S.MettreEnVehicule(ply, ctx.escorte, ctx.vehicule)
    elseif id == "sortir" then
        S.SortirDuVehicule(ply, ctx.passager)
    end
    -- « traîner » / « lâcher » : touche E (sv_serflex.lua, KeyPress)
end

function SWEP:Bouton(cle)
    local ctx = self:Contexte()
    local act = self:Actions(ctx)[cle]
    if not act then return false end
    if act[1] == "attacher" then self:GetOwner():SetAnimation(PLAYER_ATTACK1) end
    if SERVER then self:Executer(act[1], ctx) end
    return true
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    self:SetNextSecondaryFire(CurTime() + 0.6)
    self:Bouton("gauche")
end
function SWEP:SecondaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.6)
    self:SetNextSecondaryFire(CurTime() + 0.6)
    self:Bouton("droite")
end
function SWEP:Reload()
    if (self.ProchainR or 0) > CurTime() then return end
    self.ProchainR = CurTime() + 0.8
    self:Bouton("recharger")
end

---------------------------------------------------------------- aides à l'écran
if CLIENT then
    local TOUCHES = { gauche = "Clic gauche", utiliser = "E", droite = "Clic droit", recharger = "R" }
    local ORDRE = { "gauche", "utiliser", "droite", "recharger" }
    local fondu = 0
    function SWEP:DrawHUD()
        local H, U = LPHud, LPPolice.UI
        if not H or not U then return end
        local ctx = self:Contexte()
        local a = self:Actions(ctx)
        local lignes = {}
        for _, k in ipairs(ORDRE) do if a[k] then lignes[#lignes + 1] = { TOUCHES[k], a[k][2] } end end
        fondu = U.Approche(fondu, #lignes > 0 and 1 or 0, 12)
        local S, P, LH, C = U.S, U.P, U.LH, U.C
        local x, y = ScrW() / 2 + S(34), ScrH() / 2 + S(14)
        -- serflex restants
        local n = IsValid(self:GetOwner()) and self:GetOwner():GetAmmoCount(self.Primary.Ammo) or 0
        H.Texte("Serflex : " .. n, P.Petit, ScrW() / 2, ScrH() / 2 + S(110), n > 0 and C.Gris or C.RougeC, 200, 1)
        if fondu < 0.02 or #lignes == 0 then return end
        local al = 255 * fondu
        local titre
        if ctx.joueur then
            titre = H.NomVisible(ctx.joueur) .. (ctx.attache and (ctx.escorte == ctx.joueur and " · traîné" or " · attaché") or "")
                .. (ctx.baillon and " · bâillonné" or "")
        elseif ctx.vehicule then
            titre = ctx.passager and ("Véhicule · " .. H.NomVisible(ctx.passager)) or "Véhicule"
        elseif ctx.escorte then
            titre = "Tu traînes " .. H.NomVisible(ctx.escorte)
        end
        if titre then
            H.Texte(titre, P.Gras, x, y, C.Texte, al)
            y = y + LH.Gras + S(6)
        end
        for _, l in ipairs(lignes) do
            local kw = H.Largeur(l[1], P.Label) + S(14)
            local h = S(22)
            H.Boite(x, y, kw, h, S(6), C.Blanc, 235 * fondu)
            H.Texte(l[1], P.Label, x + kw / 2, y + (h - LH.Label) / 2, { 17, 17, 17 }, al, 1)
            H.Texte(l[2], P.Texte, x + kw + S(8), y + (h - LH.Texte) / 2, C.Texte, al)
            y = y + h + S(5)
        end
    end
end

