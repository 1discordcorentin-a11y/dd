-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/shared/sh_tags.lua
-- LD Chat · rank tags
LD_Chat = LD_Chat or {}
LD_Chat.Tags = LD_Chat.Tags or {}

function LD_Chat.GetTag(usergroup)
	if not usergroup then return nil end
	local t = LD_Chat.Tags[usergroup]
	if t then return t end
	local def = LD_Chat.Config.DefaultTags[usergroup]
	if def then
		return {
			tag = def.tag,
			r = def.r, g = def.g, b = def.b,
			icon = def.icon or "",
		}
	end
	return nil
end

function LD_Chat.SetTag(usergroup, tag, r, g, b, icon)
	if not usergroup or usergroup == "" then return end
	LD_Chat.Tags[usergroup] = {
		tag = tag or "",
		r = tonumber(r) or 194,
		g = tonumber(g) or 59,
		b = tonumber(b) or 59,
		icon = icon or "",
	}
end

function LD_Chat.RemoveTag(usergroup)
	LD_Chat.Tags[usergroup] = nil
end

function LD_Chat.WriteTags()
	local count = table.Count(LD_Chat.Tags)
	net.WriteUInt(count, 8)
	for ug, data in pairs(LD_Chat.Tags) do
		net.WriteString(ug)
		net.WriteString(data.tag or "")
		net.WriteUInt(data.r or 194, 8)
		net.WriteUInt(data.g or 59, 8)
		net.WriteUInt(data.b or 59, 8)
		net.WriteString(data.icon or "")
	end
end

function LD_Chat.ReadTags()
	local count = net.ReadUInt(8)
	local tags = {}
	for _ = 1, count do
		local ug = net.ReadString()
		tags[ug] = {
			tag = net.ReadString(),
			r = net.ReadUInt(8),
			g = net.ReadUInt(8),
			b = net.ReadUInt(8),
			icon = net.ReadString(),
		}
	end
	LD_Chat.Tags = tags
end

function LD_Chat.TagColor(usergroup)
	local t = LD_Chat.GetTag(usergroup)
	if not t then return Color(172, 168, 162) end
	return Color(t.r or 194, t.g or 59, t.b or 59)
end

