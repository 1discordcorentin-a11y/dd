-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/shared/sh_net.lua
-- LD Chat · net channel names
LD_Chat = LD_Chat or {}

LD_Chat.NET = {
	SEND = "ld_chat.send",
	MSG = "ld_chat.msg",
	TYPING = "ld_chat.typing",
	CFG_SYNC = "ld_chat.cfg_sync",
	CFG_SET = "ld_chat.cfg_set",
	TAG_SYNC = "ld_chat.tag_sync",
	TAG_SET = "ld_chat.tag_set",
	TITLE_SET = "ld_chat.title_set",
	READY = "ld_chat.ready",
	PM_CREATE = "ld_chat.pm_create",
	PM_INVITE = "ld_chat.pm_invite",
	PM_JOIN = "ld_chat.pm_join",
	PM_LEAVE = "ld_chat.pm_leave",
	PM_KICK = "ld_chat.pm_kick",
	PM_MSG = "ld_chat.pm_msg",
	PM_RENAME = "ld_chat.pm_rename",
	PM_COLOR = "ld_chat.pm_color",
	PM_ROSTER = "ld_chat.pm_roster",
	PM_NOTIFY = "ld_chat.pm_notify",
	SYSTEM = "ld_chat.system",
}

if SERVER then
	for _, name in pairs(LD_Chat.NET) do
		util.AddNetworkString(name)
	end
end

function LD_Chat.WriteMessage(msg)
	net.WriteString(msg.id or "")
	net.WriteString(msg.channel or "general")
	net.WriteEntity(msg.authorEnt)
	net.WriteString(msg.authorName or "")
	net.WriteString(msg.authorSteam or "")
	net.WriteString(msg.usergroup or "")
	net.WriteString(msg.title or "")
	net.WriteString(msg.text or "")
	net.WriteString(msg.replyTo or "")
	net.WriteString(msg.replyPreview or "")
	net.WriteUInt(msg.stamp or os.time(), 32)
	net.WriteString(msg.kind or "chat")
	net.WriteString(msg.mode or "")
	net.WriteString(msg.deptCategory or "")
end

function LD_Chat.ReadMessage()
	return {
		id = net.ReadString(),
		channel = net.ReadString(),
		authorEnt = net.ReadEntity(),
		authorName = net.ReadString(),
		authorSteam = net.ReadString(),
		usergroup = net.ReadString(),
		title = net.ReadString(),
		text = net.ReadString(),
		replyTo = net.ReadString(),
		replyPreview = net.ReadString(),
		stamp = net.ReadUInt(32),
		kind = net.ReadString(),
		mode = net.ReadString(),
		deptCategory = net.ReadString(),
	}
end

function LD_Chat.WriteServerCfg(cfg)
	net.WriteBool(cfg.ShowTimestamps ~= false)
	net.WriteBool(cfg.EnableEmojis ~= false)
	net.WriteBool(cfg.EnableReply ~= false)
	net.WriteBool(cfg.EnablePM ~= false)
	net.WriteUInt(math.Clamp(tonumber(cfg.MaxHistory) or 120, 20, 300), 16)
	net.WriteUInt(math.Clamp(tonumber(cfg.FadeTime) or 12, 2, 120), 8)
	net.WriteUInt(math.Clamp(tonumber(cfg.MaxMessageLength) or 160, 32, 300), 16)
	net.WriteUInt(math.Clamp(tonumber(cfg.MaxMessageLines) or 4, 1, 20), 8)
end

function LD_Chat.ReadServerCfg()
	return {
		ShowTimestamps = net.ReadBool(),
		EnableEmojis = net.ReadBool(),
		EnableReply = net.ReadBool(),
		EnablePM = net.ReadBool(),
		MaxHistory = net.ReadUInt(16),
		FadeTime = net.ReadUInt(8),
		MaxMessageLength = net.ReadUInt(16),
		MaxMessageLines = net.ReadUInt(8),
		EnableGIFs = false,
		TenorEnabled = false,
	}
end

