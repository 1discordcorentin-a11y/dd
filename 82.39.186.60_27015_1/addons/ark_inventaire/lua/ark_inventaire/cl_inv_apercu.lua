-- oink.industries
-- lua source: addons/ark_inventaire/lua/ark_inventaire/cl_inv_apercu.lua
-- Apercu visuel solo : meme ecran que le serveur, sans inventaire fictif
-- injecte dans ArkInventory.ClientData et sans aucun message de gameplay.
if not CLIENT then return end

concommand.Add("ark_inventaire_apercu", function()
    if not game.SinglePlayer() then
        print("[ARK Inventaire] L'apercu se lance dans une partie solo.")
        return
    end
    ARK_INV.Fermer()
    local catalogue, bag = {}, {}
    local raretes = { "commun", "rare", "epique", "legendaire", "unique", "rouge" }
    local exemples = {
        { "Ravitaillement", "models/props_junk/garbage_metalcan001a.mdl", nil, true },
        { "Équipement de terrain", "models/props_junk/cardboard_box004a.mdl", "haut" },
        { "Matériau de forge", "models/props_junk/rock001a.mdl" },
        { "Accessoire", "models/props_junk/garbage_glassbottle003a.mdl", "accessoire" },
    }
    for i = 1, 48 do
        local ex = exemples[math.floor((i - 1) / 6) % #exemples + 1]
        local id = "ark_apercu_" .. i
        catalogue[id] = {
            name = ex[1], model = ex[2], equipable = ex[3], consommable = ex[4],
            rarity = raretes[(i - 1) % #raretes + 1],
            description = "Objet de démonstration pour vérifier la netteté, le cadrage et la couleur de rareté. Les actions sont désactivées dans cet aperçu.",
        }
        bag[i] = { item = id, qty = i % 3 == 0 and 12 or 1 }
    end
    ARK_INV.Apercu = { catalogue = catalogue, vue = { bag = bag, equipment = {
        haut = "ark_apercu_10", bas = "ark_apercu_11", bottes = "ark_apercu_12",
        bague = "ark_apercu_5", collier = "ark_apercu_3",
        accessoire = "ark_apercu_19", accessoire2 = "ark_apercu_23",
    } } }
    ARK_INV.Ouvrir()
end)

