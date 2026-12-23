-- oink.industries
-- lua source: addons/oneprint/lua/darkrp_modules/oneprint/sh_entities.lua
-- KAVEN (23/09/2026) : nom en portugais et categorie « Printers » inexistante
-- (une des deux erreurs Lua du serveur). Categorie creee dans categories.lua.
DarkRP.createEntity( "Imprimante à billets", {
    ent = "oneprint",
    model = "models/ogl/ogl_oneprint.mdl",
    price = 10000,
    max = 1,
    cmd = "oneprint",
	category = "Imprimantes",
})


