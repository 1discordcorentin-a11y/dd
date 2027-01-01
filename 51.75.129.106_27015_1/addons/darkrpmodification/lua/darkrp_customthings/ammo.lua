-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/ammo.lua
--[[---------------------------------------------------------------------------
Ammo types
---------------------------------------------------------------------------
Ammo boxes that can be purchased in the F4 menu.

Add your custom ammo types in this file. Here's the syntax:
DarkRP.createAmmoType("ammoType", {
    name = "Ammo name",
    model = "Model",
    price = 1234,
    amountGiven = 5678,
    customCheck = function(ply) return ply:IsAdmin()
})

ammoType: The name of the ammo that Garry's mod recognizes
   If you open your SWEP's shared.lua, you can find the ammo name next to
   SWEP.Primary.Ammo = "AMMO NAME HERE"
   or
   SWEP.Secondary.Ammo = "AMMO NAME HERE"
   You can find the default gmod ammo types here: https://wiki.facepunch.com/gmod/Default_Ammo_Types

name: The name you want to give to the ammo. This can be anything.

model: The model you want the ammo to have in the F4 menu

price: the price of your ammo in dollars

amountGiven: How much bullets of this ammo is given every time the player buys it

customCheck: (Optional! Advanced!) a Lua function that describes who can buy the ammo.
    Similar to the custom check function for jobs and shipments
    Parameters:
        ply: the player who is trying to buy the ammo

Examples are below!

Pistol ammo type. Used by p228, desert eagle and all other pistols.
This ammo addition is different from the following three due to it making use of the "custom check" line.
Example 1:

DarkRP.createAmmoType("pistol", {
    name = "Pistol ammo",
    model = "models/Items/BoxSRounds.mdl",
    price = 30,
    amountGiven = 24,
    customCheck = function(ply) return
        table.HasValue({TEAM_EX_CONNORKENWAY}, ply:Team())
    end,
    CustomCheckFailMsg = "This ammo is for Connor only!",
})

Buckshot ammo, used by the shotguns
Example 2:

DarkRP.createAmmoType("buckshot", {
    name = "Shotgun ammo",
    model = "models/Items/BoxBuckshot.mdl",
    price = 50,
    amountGiven = 8
})

Rifle ammo, usually used by assault rifles
Example 3:

DarkRP.createAmmoType("ar2", {
    name = "Rifle ammo",
    model = "models/Items/BoxMRounds.mdl",
    price = 80,
    amountGiven = 30
})

SMG Ammo, usually used by small lightweight automatic guns.
Example 4:
DarkRP.createAmmoType("smg1", {
    name = "SMG ammo",
    model = "models/Items/BoxMRounds.mdl",
    price = 20,
    amountGiven = 30
})

Add new ammo types under the next line!
---------------------------------------------------------------------------]]

-- Liberty Paris : pièces détachées du dépanneur (lp_depannage) — munitions de la caisse à outils
DarkRP.createAmmoType("lp_pieces_auto", {
    name = "Pièces détachées (x5)",
    model = "models/vehicle/vehicle_engine_block.mdl",
    price = 150,                 -- PROVISOIRE : 30 € la pièce (réparation 0 → 70 % ≈ 7 pièces)
    amountGiven = 5,
    category = "Dépannage",
    customCheck = function(ply)
        return LPDep ~= nil and LPDep.EstDepanneur(ply) and ply:GetAmmoCount("lp_pieces_auto") + 5 <= LPDep.Config.Pieces.Max
    end,
    CustomCheckFailMsg = "Réservé aux dépanneurs (40 pièces au plus sur soi).",
})

-- Liberty Paris : munitions des armes à feu (déplacées du vendeur d'armes vers le F4 le 28/10, lp_armurier 1.0.5)
-- Achetées au F4 : la boîte apparaît devant le joueur (spawned_ammo de DarkRP), E pour la prendre.
-- Types : ceux des armes TFA du serveur, à confirmer avec « lp_armurier_munitions » (console, superadmin).
-- Prix PROVISOIRES (cahier économie : ≈ 3 000 €/h de revenu actif).
local function munition(type, nom, modele, prix, quantite)
    DarkRP.createAmmoType(type, {
        name = nom,
        model = modele,
        price = prix,
        amountGiven = quantite,
        category = "Munitions",
    })
end
munition("pistol",                "Munitions de pistolet (x34)",    "models/Items/BoxSRounds.mdl",      150, 34)
munition("357",                   "Munitions .357 / .50 (x14)",     "models/Items/357ammo.mdl",         220, 14)
munition("smg1",                  "Munitions de PM (x60)",          "models/Items/BoxMRounds.mdl",      180, 60)
munition("ar2",                   "Munitions de fusil (x60)",       "models/Items/BoxMRounds.mdl",      260, 60)
munition("buckshot",              "Cartouches de chasse (x16)",     "models/Items/BoxBuckshot.mdl",     200, 16)
munition("SniperPenetratedRound", "Munitions de précision (x10)",   "models/Items/sniper_round_box.mdl",320, 10)

