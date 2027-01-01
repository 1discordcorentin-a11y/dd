-- oink.industries
-- lua source: addons/lp_accessoires/lua/autorun/lp_accessoires_init.lua
--[[-------------------------------------------------------------------------
    lp_accessoires 1.0.0 (03/11/2026) : intégration de « SH Accessories (DarkRP) » (GModStore, payant) à Liberty Paris.
    Les fichiers de l'addon SH ne sont PAS modifiés : tout se fait ici, au chargement.

    - Le « Changeur d'accessoire » (arme sh_accessory_changer) est donné à tout le monde à chaque apparition,
      comme le sac à dos : on le sort avec le sélecteur d'armes, clic → fenêtre des accessoires possédés
      (mettre / retirer ; 6 s pour mettre, 1 s pour retirer, réglages de SH). L'achat se fait au vendeur (PNJ SH).
    - Il fait partie de l'équipement : jamais rangé dans le sac, jamais lâché à la mort (lp_inventaire).
    - Textes de l'addon SH en français.
    - Refusé si le joueur est menotté / entravé (lp_police, lp_reddition) ou mort.
    Retour arrière : supprimer ce dossier (SH Accessories continue de fonctionner seul, en anglais).
    1.1.0 (05/11) : vendeurs d'accessoires (PNJ SH « npc_accessory_vendor ») posés en jeu par le staff et gardés par carte
      (data/lp_accessoires/vendeurs_<carte>.json) : lp_accessoires_vendeur_poser / _retirer / lp_accessoires_vendeurs.
      SH n'autorise l'ACHAT qu'à moins de 256 u d'un vendeur ; le changeur sert seulement à porter / retirer.
    1.2.0 (05/11, demande) : ACHAT et VENTE directement depuis le changeur (en main), partout, sans vendeur.
      SH n'est pas modifié : « près d'un vendeur » (SH_NearAccessoryVendor) répond oui
        - côté client quand le changeur est en main (la fenêtre affiche Acheter / Vendre) ;
        - côté serveur seulement PENDANT un achat ou une vente faits changeur en main (le reste ne change pas :
          porter un accessoire depuis le changeur garde son délai de 6 s, retirer 1 s).
      Le serveur revérifie tout (prix, argent, grade, limite) comme pour un achat au vendeur.
---------------------------------------------------------------------------]]
LPAccessoires = LPAccessoires or {}
local A = LPAccessoires
A.Version = "1.2.1"
A.Arme = "sh_accessory_changer"
A.Nom = "Changeur d'accessoire"

---------------------------------------------------------------- textes (partagé : le serveur envoie aussi des notifications)
local FR = {
    accessory_vendor = "Vendeur d'accessoires",
    accessory_changer = A.Nom,

    toggle = "Afficher / masquer",
    purchase = "Acheter",
    sell = "Vendre",
    equip = "Porter",
    unequip = "Retirer",
    adjust = "Ajuster",
    adjust_desc = "Ajuster ton accessoire permet de le déplacer, le tourner ou le redimensionner un peu s'il ne tombe pas parfaitement. Les réglages s'appliquent à tous tes modèles de personnage.",
    quick_switch = "Changement rapide…",
    accessory_limit = "Limite d'accessoires",
    search = "Rechercher",

    none = "Aucun",
    free = "Gratuit",
    equipped = "Porté",
    possessed = "Possédé",
    restricted = "Réservé",
    job_specific = "Réservé à un métier",
    yes = "Oui",
    no = "Non",
    info = "Infos",

    translate = "Déplacer",
    rotate = "Tourner",
    scale = "Taille",
    reset_adjustments = "Réinitialiser les réglages",

    confirm_action = "Confirmer",
    buy_confirm = "Acheter l'accessoire %s pour %s ?",
    sell_confirm = "Vendre l'accessoire %s pour %s ? Il sera retiré automatiquement.",
    this_accessory_covers_x = "Occupe plusieurs emplacements : %s",
    failed_to_perform_action = "Action impossible.",
    cant_afford_x = "Tu n'as pas assez d'argent pour acheter %s !",
    reached_acc_limit = "Tu portes déjà le maximum d'accessoires.",
    cannot_purchase_accessory = "Achat impossible",
    cannot_sell_accessory = "Vente impossible",
    bad_usergroup = "Ton grade ne permet pas de porter des accessoires.",

    you_equipped_x = "Tu portes maintenant : %s.",
    you_equipped_x_swapped_with_y = "Tu portes maintenant : %s (à la place de %s).",
    you_unequipped_x = "Tu as retiré : %s.",
    you_purchased_x = "Tu as acheté %s !",
    you_sold_x_for_y = "Tu as vendu %s pour %s !",
    equipping_to_acc = "Tu mets %s…",
    unequipping_acc = "Tu retires %s…",

    left_click_help = "CLIC GAUCHE : tourner",
    right_click_help = "CLIC DROIT : zoomer",
    middle_click_help = "CLIC MOLETTE : déplacer la vue",

    overview = "Aperçu",
    head = "Tête",
    eyes = "Yeux",
    mouth = "Visage",
    back = "Dos",
    neck = "Cou",
}

-- 1.2.0 : acheter / vendre depuis le changeur (voir l'en-tête)
function A.BoutiqueDansLeChangeur()
    local meta = FindMetaTable("Player")
    if not meta.SH_NearAccessoryVendor or meta.LPAccOrigVendeur then return end
    local orig = meta.SH_NearAccessoryVendor
    meta.LPAccOrigVendeur = orig
    meta.SH_NearAccessoryVendor = function(self, ...)
        if orig(self, ...) then return true end
        if CLIENT then return self.SH_HasAccessoryChanger and self:SH_HasAccessoryChanger() and true or false end
        return self.LPAccBoutique == true and self.SH_HasAccessoryChanger and self:SH_HasAccessoryChanger() and true or false
    end
    if SERVER then
        for _, nom in ipairs({ "Purchase", "Sell" }) do
            local f = SH_ACC[nom]
            if isfunction(f) and not SH_ACC["LPAcc" .. nom] then
                SH_ACC["LPAcc" .. nom] = f
                SH_ACC[nom] = function(self, ply, ...)
                    if not IsValid(ply) or not ply:Alive() or (LPInv and LPInv.Entrave and LPInv.Entrave(ply)) then return end
                    ply.LPAccBoutique = true
                    local ok, err = pcall(f, self, ply, ...)
                    ply.LPAccBoutique = nil
                    if not ok then ErrorNoHalt("[LP Accessoires] " .. nom .. " : " .. tostring(err) .. "\n") end
                end
            end
        end
    end
end

-- Sur Head1, X suit la hauteur de la tête. Les modèles féminins Group01
-- de SH utilisent entre -0,8 et -1,1. Conserver les réglages spécifiques.
local function alignerAccessoiresFemme()
    local modeles = LPPerso and LPPerso.Config and LPPerso.Config.Modeles
    local offsets = SH_ACC.ModelOffsets
    if not offsets or not modeles or not modeles.F then return end

    local tete = "ValveBiped.Bip01_Head1"
    for _, chemin in ipairs(modeles.F) do
        local cle = chemin:lower()
        offsets[cle] = offsets[cle] or {}
        if not offsets[cle][tete] then
            offsets[cle][tete] = { pos = Vector(-1, 0, 0) }
        end
    end
end

local function installer()
    if not SH_ACC then
        if SERVER then print("[LP Accessoires] SH Accessories absent : rien à faire") end
        return
    end
    if CLIENT then alignerAccessoiresFemme() end
    SH_ACC.Language = SH_ACC.Language or {}
    for k, v in pairs(FR) do SH_ACC.Language[k] = v end
    local w = weapons.GetStored(A.Arme)
    if w then w.PrintName = A.Nom w.Category = "Liberty Paris" end
    -- équipement : jamais dans le sac, jamais lâché à la mort
    if LPInv and LPInv.Config and LPInv.Config.Equipement then LPInv.Config.Equipement[A.Arme] = true end
    A.BoutiqueDansLeChangeur()
end
installer()
hook.Add("Initialize", "LPAccessoires.Installer", installer)

if CLIENT then return end

---------------------------------------------------------------- serveur
-- donné à chaque apparition (après l'équipement du métier), sauf en cellule
hook.Add("PlayerLoadout", "LPAccessoires.Donner", function(ply)
    timer.Simple(0, function()
        if not IsValid(ply) or not ply:Alive() or ply.LPPolDetention or not SH_ACC then return end
        if not ply:HasWeapon(A.Arme) then ply:Give(A.Arme) end
    end)
end)

-- pas de changement d'accessoire menotté / entravé ou mort
hook.Add("SH_ACC.CanChangeEquipment", "LPAccessoires.Entrave", function(ply)
    if not IsValid(ply) or not ply:Alive() then return false end
    if LPInv and LPInv.Entrave and LPInv.Entrave(ply) then return false end
end)

-- le changeur ne se lâche pas (touche « lâcher l'arme » de DarkRP)
hook.Add("canDropWeapon", "LPAccessoires.PasLacher", function(ply, w)
    if IsValid(w) and w:GetClass() == A.Arme then return false end
end)

---------------------------------------------------------------- vendeurs d'accessoires (1.1.0)
A.ModeleVendeur = nil     -- ex. "models/humans/group01/female_02.mdl" ; nil = modèle de SH
local function fichier() return "lp_accessoires/vendeurs_" .. string.lower(game.GetMap()) .. ".json" end
local function lire() return util.JSONToTable(file.Read(fichier(), "DATA") or "") or {} end
local function ecrire(l) file.CreateDir("lp_accessoires") file.Write(fichier(), util.TableToJSON(l, true)) end
A.Vendeurs = A.Vendeurs or {}

function A.PlacerVendeurs()
    for _, e in ipairs(A.Vendeurs) do if IsValid(e) then e:Remove() end end
    A.Vendeurs = {}
    if not scripted_ents.GetStored("npc_accessory_vendor") then return end
    for _, v in ipairs(lire()) do
        local e = ents.Create("npc_accessory_vendor")
        if IsValid(e) then
            e:SetPos(Vector(v.x, v.y, v.z))
            e:SetAngles(Angle(0, v.lacet or 0, 0))
            e:Spawn()
            if A.ModeleVendeur and util.IsValidModel(A.ModeleVendeur) then e:SetModel(A.ModeleVendeur) end
            e.LPAccessoires = true
            A.Vendeurs[#A.Vendeurs + 1] = e
        end
    end
    if #A.Vendeurs > 0 then print("[LP Accessoires] " .. #A.Vendeurs .. " vendeur(s) d'accessoires placé(s)") end
end
-- (pas InitPostEntity : un addon du serveur bloque ce hook, voir état d'avancement du 23/10)
hook.Add("Initialize", "LPAccessoires.Vendeurs", function() timer.Simple(5, A.PlacerVendeurs) end)
hook.Add("PostCleanupMap", "LPAccessoires.Vendeurs", function() timer.Simple(0, A.PlacerVendeurs) end)

local function admin(ply) return not IsValid(ply) or ply:IsSuperAdmin() end
local function dire(ply, t) if IsValid(ply) then ply:ChatPrint("[Accessoires] " .. t) else print("[Accessoires] " .. t) end end

concommand.Add("lp_accessoires_vendeur_poser", function(ply)
    if not admin(ply) or not IsValid(ply) then return end
    local l = lire()
    local pos = ply:GetPos()
    l[#l + 1] = { x = math.Round(pos.x, 1), y = math.Round(pos.y, 1), z = math.Round(pos.z, 1),
                  lacet = math.Round(ply:EyeAngles().y, 1) }   -- il regarde dans ta direction (tu es déplacé devant lui)
    ecrire(l)
    -- le staff s'écarte : le vendeur apparaît à sa place, tourné vers lui
    local avant = ply:EyeAngles():Forward()
    avant.z = 0
    avant:Normalize()
    ply:SetPos(pos + avant * 70)
    A.PlacerVendeurs()
    dire(ply, "Vendeur d'accessoires posé (" .. #l .. " sur cette carte).")
end)

concommand.Add("lp_accessoires_vendeur_retirer", function(ply)
    if not admin(ply) or not IsValid(ply) then return end
    local l, meilleur, md = lire(), nil, 200 ^ 2
    for i, v in ipairs(l) do
        local d = Vector(v.x, v.y, v.z):DistToSqr(ply:GetPos())
        if d < md then meilleur, md = i, d end
    end
    if not meilleur then return dire(ply, "Aucun vendeur à moins de 200 u.") end
    table.remove(l, meilleur)
    ecrire(l)
    A.PlacerVendeurs()
    dire(ply, "Vendeur retiré.")
end)

concommand.Add("lp_accessoires_vendeurs", function(ply)
    if not admin(ply) then return end
    local l = lire()
    dire(ply, #l .. " vendeur(s) sur " .. game.GetMap() .. " :")
    for i, v in ipairs(l) do dire(ply, string.format("  #%d (%d, %d, %d)", i, v.x, v.y, v.z)) end
end)

print("[LP Accessoires] " .. A.Version .. " chargé")

