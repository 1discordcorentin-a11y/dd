-- oink.industries
-- lua source: addons/lp_incendies/lua/lp_incendies/sh_traduction.lua
--[[-------------------------------------------------------------------------
    lp_incendies : noms en français des armes et entités de DarkRP Fire System + Weapons DLC (partagé)
    Les fichiers de l'addon ne sont pas modifiés : les noms sont remplacés au chargement dans les
    tables enregistrées (sélecteur d'armes, inventaire, F4, menu de spawn du staff).
    Appliqué au démarrage du mode de jeu (les armes sont enregistrées après lua/autorun) ; les objets
    déjà en jeu à ce moment-là gardent l'ancien nom jusqu'à leur réapparition.
---------------------------------------------------------------------------]]
local ARMES = {
    fire_axe                = { "Hache de pompier",      "Clic gauche : frapper. Sert à forcer les portes lors d'un incendie." },
    fire_extinguisher       = { "Extincteur",            "Vise la base du feu. Clic gauche : éteindre." },
    fire_hose               = { "Lance à incendie",      "Clic gauche : éteindre. Uniquement près d'un engin-pompe (FPTL, CCF, FA, EPAN, VSR) ou d'une borne." },
    fire_molotov            = { "Cocktail Molotov",      "Clic gauche : lancer le cocktail." },
    fire_incendiary_grenade = { "Grenade incendiaire",   "Clic gauche : lancer la grenade." },
    fire_stopper_grenade    = { "Grenade extinctrice",   "Clic gauche : lancer la grenade (éteint les feux autour)." },
}
local ENTITES = {
    fire                         = "Feu",
    fire_molotov_object          = "Cocktail Molotov",
    ent_gas_tank                 = "Bidon d'essence (explosif)",
    ent_incendiary_grenade       = "Grenade incendiaire",
    ent_stopper_grenade          = "Grenade extinctrice",
    ch_fire_extinguisher_cabinet = "Armoire à extincteur",
}
local CATEGORIE = "Pompiers et incendies"

function LPInc.Traduire()
    local listeArmes = list.GetForEdit("Weapon")
    for classe, t in pairs(ARMES) do
        local w = weapons.GetStored(classe)
        if w then
            w.PrintName, w.Instructions, w.Purpose, w.Category = t[1], t[2], "", CATEGORIE
        end
        local l = listeArmes[classe]
        if l then l.PrintName, l.Category = t[1], CATEGORIE end
    end
    local listeEnt = list.GetForEdit("SpawnableEntities")
    for classe, nom in pairs(ENTITES) do
        local e = scripted_ents.GetStored(classe)
        if e and e.t then e.t.PrintName = nom e.t.Category = CATEGORIE end
        local l = listeEnt[classe]
        if l then l.PrintName, l.Category = nom, CATEGORIE end
    end
end

LPInc.Traduire()
hook.Add("Initialize", "LPInc.Traduction", function() timer.Simple(0, LPInc.Traduire) end)
hook.Add("InitPostEntity", "LPInc.Traduction", function() LPInc.Traduire() end)

