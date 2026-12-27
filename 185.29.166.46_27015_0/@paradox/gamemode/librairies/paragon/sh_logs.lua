-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/sh_logs.lua
local logs = Paradox.Logs
local CATEGORY = "Modération (Paragon)"

local function registerActorTarget(prefix, moduleName, buildSentence)
local forms = {
{suffix = "pp", actor = "{P}", target = "{P}"},
{suffix = "ps", actor = "{P}", target = "{S}"},
{suffix = "sp", actor = "{S}", target = "{P}"},
{suffix = "ss", actor = "{S}", target = "{S}"},
}

for _, form in ipairs(forms) do
logs.Register(prefix .. "." .. form.suffix, {
category = CATEGORY,
name = moduleName,
sentence = buildSentence(form.actor, form.target),
})
end
end

local function registerActorOnly(prefix, moduleName, buildSentence)
local forms = {
{suffix = "p", actor = "{P}"},
{suffix = "s", actor = "{S}"},
}

for _, form in ipairs(forms) do
logs.Register(prefix .. "." .. form.suffix, {
category = CATEGORY,
name = moduleName,
sentence = buildSentence(form.actor),
})
end
end


registerActorTarget("paragon.ban", "Bans & Débans", function(actor, target)
return actor .. " a banni " .. target .. " ({S})"
end)

registerActorTarget("paragon.unban", "Bans & Débans", function(actor, target)
return actor .. " a débanni " .. target
end)

registerActorTarget("paragon.ban_edit", "Bans & Débans", function(actor, target)
return actor .. " a modifié le ban de " .. target .. " ({S})"
end)


registerActorTarget("paragon.kick", "Kicks & Sanctions", function(actor, target)
return actor .. " a expulsé " .. target .. " ({S})"
end)

registerActorTarget("paragon.sanction", "Kicks & Sanctions", function(actor, target)
return actor .. " a sanctionné " .. target .. " ({S})"
end)


registerActorTarget("paragon.rank_assign", "Rangs & Permissions", function(actor, target)
return actor .. " a attribué le rang {S} à " .. target
end)

registerActorOnly("paragon.rank_create", "Rangs & Permissions", function(actor)
return actor .. " a créé le rang {S} (parent : {S})"
end)

registerActorOnly("paragon.rank_edit", "Rangs & Permissions", function(actor)
return actor .. " a modifié le rang {S} ({S})"
end)

registerActorOnly("paragon.rank_delete", "Rangs & Permissions", function(actor)
return actor .. " a supprimé le rang {S}"
end)

registerActorOnly("paragon.rank_grant", "Rangs & Permissions", function(actor)
return actor .. " a modifié une permission du rang {S} ({S})"
end)

registerActorOnly("paragon.rank_ban_limit", "Rangs & Permissions", function(actor)
return actor .. " a fixé la limite de ban du rang {S} à {S} min"
end)


registerActorTarget("paragon.cmd_target", "Commandes Staff", function(actor, target)
return actor .. " a exécuté {S} sur " .. target .. " ({S})"
end)

registerActorOnly("paragon.cmd_global", "Commandes Staff", function(actor)
return actor .. " a exécuté {S} ({S})"
end)


registerActorOnly("paragon.perma_save", "Persistance Entités", function(actor)
return actor .. " a sauvegardé une entité persistante ({S})"
end)

registerActorOnly("paragon.perma_remove", "Persistance Entités", function(actor)
return actor .. " a supprimé une entité persistante ({S})"
end)


registerActorTarget("paragon.admin_target", "Administration", function(actor, target)
return actor .. " · {S} sur " .. target .. " ({S})"
end)

registerActorOnly("paragon.admin_generic", "Administration", function(actor)
return actor .. " · {S} ({S})"
end)

