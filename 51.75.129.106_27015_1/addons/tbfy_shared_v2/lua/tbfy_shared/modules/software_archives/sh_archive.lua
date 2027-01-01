-- oink.industries
-- lua source: addons/tbfy_shared_v2/lua/tbfy_shared/modules/software_archives/sh_archive.lua
TBFY_SH.GArchiveTypes = TBFY_SH.GArchiveTypes or {}

function TBFY_SH:RegisterGArchive(Table)
	TBFY_SH.GArchiveTypes[Table.ID] = Table
end

