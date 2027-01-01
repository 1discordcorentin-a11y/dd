-- oink.industries
-- lua source: addons/lp_depannage/lua/weapons/lp_depannage_outils.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : caisse à outils du dépanneur (lp_depannage, lot 1)
    - Viser un véhicule Glide : diagnostic à l'écran (carrosserie, moteur, feu, pneus, carburant).
    - Clic gauche maintenu : réparation sur place (pièces détachées = munitions « lp_pieces_auto ») — serveur :
      lp_depannage/sv_reparation.lua (D.Outils). Roue crevée visée : pneu remonté.
    - Clic droit : facture à un client proche (lp_depannage/cl_factures.lua).
    Arme du métier (DarkRP : weapons = { "lp_depannage_outils" }) ; vue : pied-de-biche du jeu (mains c_crowbar).
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Caisse à outils"
SWEP.Author = "Liberty Paris"
SWEP.Category = "Liberty Paris"
SWEP.Purpose = "Diagnostiquer et réparer les véhicules, facturer."
SWEP.Instructions = "Clic gauche maintenu : réparer · Clic droit : facture · R : charger / décharger (dépanneuse)"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 58
SWEP.Weight = 1
SWEP.Primary = { ClipSize = -1, DefaultClip = 0, Automatic = true, Ammo = "lp_pieces_auto" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
    self:NetworkVar("Float", 0, "Debut")       -- pneu en cours : début (0 = rien)
    self:NetworkVar("Entity", 0, "Roue")
end
function SWEP:Initialize() self:SetHoldType("melee") end
function SWEP:PrimaryAttack() end          -- tout se passe dans Think (clic maintenu, lu côté serveur)
-- R : charger le véhicule visé sur la dépanneuse proche / décharger (lot 3, sv_plateau.lua)
function SWEP:Reload()
    if SERVER and LPDep and LPDep.Plateau and IsValid(self:GetOwner()) then LPDep.Plateau(self:GetOwner()) end
end
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if CLIENT and IsFirstTimePredicted() and LPDep and LPDep.OuvrirFacture then LPDep.OuvrirFacture() end
end

function SWEP:Think()
    if CLIENT then return end
    local own = self:GetOwner()
    if IsValid(own) and LPDep and LPDep.Outils then LPDep.Outils(own, self) end
end

if SERVER then
    function SWEP:Holster()
        if self.LPSeance and LPDep.FinSeance then LPDep.FinSeance(self:GetOwner(), self) end
        return true
    end
    function SWEP:OnRemove()
        if self.LPSeance and LPDep.FinSeance and IsValid(self:GetOwner()) then LPDep.FinSeance(self:GetOwner(), self) end
    end
    return
end

---------------------------------------------------------------- client : diagnostic
local polices
hook.Add("LPHud_Echelle", "LPDep.Outils", function() polices = nil end)
local function P()
    local H = LPHud
    if not polices then
        polices = { Titre = H.Police("DepTitre", 800, 15), Texte = H.Police("DepTexte", 600, 13), Petit = H.Police("DepPetit", 700, 11) }
        polices.h = {} for k, v in pairs(polices) do if k ~= "h" then polices.h[k] = H.Hauteur(v) end end
    end
    return polices
end

local ROUGE, ORANGE, VERT, GRIS, IVOIRE = { 217, 71, 77 }, { 235, 160, 60 }, { 92, 184, 120 }, { 155, 164, 185 }, { 243, 239, 227 }
local function couleur(k) return k < 0.3 and ROUGE or (k < 0.7 and ORANGE or VERT) end

local function barre(H, S, x, y, w, k, plafond)
    H.Boite(x, y, w, S(6), S(3), { 29, 38, 56 }, 255)
    H.Boite(x, y, math.max(S(6), w * k), S(6), S(3), couleur(k), 255)
    if plafond then H.Rect(x + w * plafond - 1, y - S(2), 2, S(10), IVOIRE, 160) end
end

function SWEP:DrawHUD()
    local H, D = LPHud, LPDep
    if not H or not D then return end
    local S = H.S
    local f = P()
    local ply = LocalPlayer()
    local cfg = D.Config
    local R = cfg.Reparation
    local tr = ply:GetEyeTrace()
    local v = D.VehiculeDe(tr.Entity)
    local pieces = ply:GetAmmoCount(cfg.Pieces.Munition)
    local w = S(300)
    local x, y = ScrW() - w - S(28), ScrH() / 2 - S(110)
    if not v or tr.HitPos:DistToSqr(ply:EyePos()) > 300 ^ 2 then
        -- rien visé : rappel discret des pièces
        H.Boite(x, y, w, S(40), S(10), { 11, 20, 40 }, 200)
        H.Texte(string.format("%s : %d", cfg.Pieces.Nom, pieces), f.Texte, x + S(14), y + (S(40) - f.h.Texte) / 2, pieces > 0 and IVOIRE or ROUGE)
        return
    end
    local d = D.Diagnostic(v)
    local plafond, _, atelier = D.Plafond(v)
    local lh = S(22)
    local h = S(46) + lh * 2 + S(26) * 2 + lh * 3
    H.Boite(x, y, w, h, S(12), { 11, 20, 40 }, 225)
    H.Boite(x + S(4), y + S(12), S(4), h - 2 * S(12), S(2), ORANGE, 255)
    local nom = language.GetPhrase(v.PrintName or v:GetClass())
    if v:GetNW2Bool("LPFourriere", false) then nom = "FOURRIÈRE · " .. nom end
    H.Texte(H.Couper and H.Couper(nom, f.Titre, w - S(28)) or nom, f.Titre, x + S(16), y + S(12), IVOIRE)
    local yy = y + S(12) + f.h.Titre + S(10)
    if d.detruit then
        H.Texte("Détruit : irréparable", f.Texte, x + S(16), yy, ROUGE)
        return
    end
    for _, l in ipairs({ { "Carrosserie", d.carrosserie }, { "Moteur", d.moteur } }) do
        H.Texte(l[1], f.Texte, x + S(16), yy, GRIS)
        H.Texte(math.floor(l[2] * 100 + 0.5) .. " %", f.Texte, x + w - S(16), yy, couleur(l[2]), 255, 2)
        barre(H, S, x + S(16), yy + f.h.Texte + S(4), w - S(32), l[2], plafond < 1 and plafond or nil)
        yy = yy + f.h.Texte + S(16)
    end
    yy = yy + S(4)
    H.Texte(d.feu and "Moteur en feu !" or "Pas de feu", f.Texte, x + S(16), yy, d.feu and ROUGE or GRIS)
    yy = yy + lh
    H.Texte(string.format("Pneus : %d / %d crevé(s)", d.creves, d.pneus), f.Texte, x + S(16), yy, d.creves > 0 and ORANGE or GRIS)
    yy = yy + lh
    local C = LPCarburant
    if C and C.Litres and C.Litres(v) >= 0 then
        local carb = C.Config and C.Config.Carburants[C.Type(v)]
        H.Texte(string.format("Carburant : %s / %d L%s", C.L(C.Litres(v)), C.Reservoir(v), carb and (" · " .. carb.court) or ""), f.Texte, x + S(16), yy, C.Litres(v) < 1 and ROUGE or GRIS)
    else
        H.Texte("Carburant : —", f.Texte, x + S(16), yy, GRIS)
    end
    -- aide sous le panneau
    local yb = y + h + S(8)
    local aide
    local roue = self:GetRoue()
    if IsValid(roue) and self:GetDebut() > 0 then
        local k = math.Clamp((CurTime() - self:GetDebut()) / R.PneuDuree, 0, 1)
        H.Boite(x, yb, w, S(30), S(10), { 11, 20, 40 }, 225)
        H.Boite(x + S(6), yb + S(6), (w - S(12)) * k, S(18), S(6), ORANGE, 200)
        H.Texte("Pneu en cours…", f.Petit, x + w / 2, yb + (S(30) - f.h.Petit) / 2, IVOIRE, 255, 1)
        return
    end
    if D.RoueVisee(v, tr.HitPos) then
        aide = string.format("Clic gauche maintenu : remonter le pneu (%d pièces)", R.PneuPieces)
    elseif d.carrosserie >= plafond - 0.001 and d.moteur >= plafond - 0.001 and not d.feu then
        aide = atelier and "Véhicule entièrement réparé" or "Réparé au maximum sur place : la suite à l'atelier"
    elseif atelier then
        aide = "Atelier : clic gauche maintenu pour lever et réparer (100 %)"
    else
        aide = string.format("Clic gauche maintenu : réparer (jusqu'à %d %%)", math.floor(plafond * 100 + 0.5))
    end
    -- lot 3 : plateau (indication seulement, le serveur revérifie tout)
    local plateau
    local P = cfg.Plateau
    if P.Depanneuses[v:GetClass()] then
        local ch = v:GetNW2Entity("LPCharge")
        plateau = IsValid(ch) and "R : décharger le véhicule derrière le plateau" or "Dépanneuse vide : vise le véhicule à charger (derrière elle)"
        if IsValid(ch) and ch:GetNW2Bool("LPFourriere", false) then
            plateau = D.FourriereDe(v:LocalToWorld(Vector(cfg.Plateau.Depanneuses[v:GetClass()].arriere - 150, 0, 0)))
                and "R : décharger dans la fourrière" or "Véhicule pour la fourrière : recule dans la zone rouge et blanche"
        end
        aide = IsValid(ch) and aide or "Clic gauche : réparer la dépanneuse"
        if v:GetNW2Int("LPBasc", 0) ~= 0 then plateau = v:GetNW2Bool("LPTreuil") and "Treuil en marche…" or "Plateau en manœuvre…" end
    elseif IsValid(v:GetParent()) and P.Depanneuses[v:GetParent():GetClass()] then
        plateau = v:GetParent():GetNW2Int("LPBasc", 0) ~= 0 and "Plateau en manœuvre…" or "R : décharger ce véhicule"
    else
        for classe in pairs(P.Depanneuses) do
            for _, c in ipairs(ents.FindByClass(classe)) do
                if not IsValid(c:GetNW2Entity("LPCharge")) and c:GetPos():DistToSqr(v:GetPos()) < (P.Distance + 250) ^ 2 then
                    plateau = "R : charger sur la dépanneuse (treuil)"
                end
            end
        end
    end
    local hb = plateau and S(64) or S(46)
    H.Boite(x, yb, w, hb, S(10), { 11, 20, 40 }, 200)
    H.Texte(aide, f.Petit, x + S(14), yb + S(7), IVOIRE)
    H.Texte(string.format("%s : %d · clic droit : facture", cfg.Pieces.Nom, pieces), f.Petit, x + S(14), yb + S(7) + f.h.Petit + S(4), pieces > 0 and GRIS or ROUGE)
    if plateau then H.Texte(plateau, f.Petit, x + S(14), yb + S(7) + (f.h.Petit + S(4)) * 2, ORANGE) end
end

