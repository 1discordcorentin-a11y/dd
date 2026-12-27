-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/shop/sh_shop.lua
-- Vending machine catalogue (validated mockup). Shared: the server sells from it, the client shows it.
-- price in $ (0 = shown as free), effect = text on the card, effectType = its color (hp, armor, melee).
-- side = "guard" or "prisoner" (escaped too): only they see it and can buy it. nil = everybody.
-- weapon = class given to the buyer. A new product with a weapon is ONE LINE here, nothing else to write.
-- Products without a weapon need their effect in ACTIONS (sv_shop.lua). icon = a drawing of JB_SQUARE (!lib/cl_ui_icons.lua).
-- What each machine sells, to whom and at what price: !jbedit in game, type "Distributeur". The prices here are the defaults.
JailBreak.Shop = JailBreak.Shop or {}

JailBreak.Shop.Products = {
    { id = "cigarettes",  name = "Cigarettes",      kind = "Soin léger",           icon = "cigarettes",  effect = "+10 PV",           effectType = "hp",    price = 50 },
    { id = "painkillers", name = "Antidouleurs ×5",  kind = "Soin progressif",      icon = "painkillers", effect = "+50 PV chacun",    effectType = "hp",    price = 250 },
    { id = "kevlar",      name = "Kevlar",          kind = "Protection",           icon = "kevlar",      effect = "+50 Kevlar",       effectType = "armor", price = 400 },
    { id = "helmet",      name = "Casque",          kind = "Protection",           icon = "helmet",      effect = "Bloque 1 balle tête", effectType = "armor", price = 300 },
    { id = "pickaxe",     name = "Pioche",          kind = "Gardien · minage",     icon = "pickaxe",     effect = "Casse les roches, gagne de l'argent", price = 0, side = "guard", weapon = "weapon_jb_pickaxe" },
    { id = "wrench",      name = "Clé de réparation", kind = "Gardien · réparation", icon = "wrench",   effect = "Répare 1 obstacle", effectType = "armor", price = 300, side = "guard", weapon = "weapon_jb_repair" },
    { id = "repairkit",   name = "Kit de réparation", kind = "Gardien · réparation", side = "guard", icon = "repairkit", effect = "Répare sans attendre", effectType = "armor", price = 150 },
    { id = "knuckles",    name = "Poing américain", kind = "Arme · corps à corps", icon = "knuckles",    effect = "Coups plus forts", effectType = "melee", price = 600 },
}

JailBreak.Shop.ById = {}
for _, p in ipairs(JailBreak.Shop.Products) do JailBreak.Shop.ById[p.id] = p end

JailBreak.Shop.USE_DISTANCE = 120

-- Repair kit (user choice 2026-12-16): repairing with the repair tool (weapon_jb_repair) costs nothing, a kit lets a guard repair an obstacle
-- right away instead of waiting repairDelay after it broke. One kit used per such repair. Lost at round start.
JailBreak.Shop.REPAIRKIT_MAX = 3

