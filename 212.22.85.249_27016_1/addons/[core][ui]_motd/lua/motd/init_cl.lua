-- oink.industries
-- lua source: addons/[core][ui]_motd/lua/motd/init_cl.lua
---@type string?
Motd.contents = Motd.contents or nil

---@type RuMotd?
Motd.panel = Motd.panel or nil

Motd.motd_sound_volume = CreateClientConVar("motd_sound_volume", "0.5", true, false, "", 0, 2)

---@param callback fun(html: string)
function Motd:fetch(callback)
	if self.contents then
		return callback(self.contents)
	end

	express.Send("motd_fetch_html", {
		0, -- HACK: we can't send empty table (wtf)
	})

	---@param data { [1]: string }
	express.Receive("motd_fetch_html", function(data)
		self.contents = data[1]

		callback(self.contents)
	end)
end

---@param silent? boolean
function Motd:open(silent)
	if IsValid(self.panel) then
		---@cast self.panel -?

		self.panel:Remove()
	end

	self.panel = vgui.Create("RuMotd")

	if not silent then
		self.panel:PlaySound()
	end
end

hook.Add("InitPostEntity", "Motd_Open", function()
	Motd:open()
end)

concommand.Add("motd", function()
	Motd:open(true)
end)

