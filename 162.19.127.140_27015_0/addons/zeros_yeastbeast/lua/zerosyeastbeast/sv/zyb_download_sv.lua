-- oink.industries
-- lua source: addons/zeros_yeastbeast/lua/zerosyeastbeast/sv/zyb_download_sv.lua
if CLIENT then return end

if zyb.config.EnableResourceAddfile then
	zyb = zyb or {}
	zyb.force = zyb.force or {}

	function zyb.force.AddDir(path)
		local files, folders = file.Find(path .. "/*", "GAME")

		for k, v in pairs(files) do
			resource.AddFile(path .. "/" .. v)
		end

		for k, v in pairs(folders) do
			zyb.force.AddDir(path .. "/" .. v)
		end
	end

	zyb.force.AddDir("particles")
	zyb.force.AddDir("resource/fonts")
	zyb.force.AddDir("sound/zyb")
	zyb.force.AddDir("models/zerochain/props_yeastbeast")
	zyb.force.AddDir("materials/entities")
	zyb.force.AddDir("materials/zerochain/particles_yeastbeast")
	zyb.force.AddDir("materials/zerochain/props_yeastbeast")
	zyb.force.AddDir("materials/zerochain/zyb")


else
	resource.AddWorkshop("1626509911") -- Zeros Yeastbeast Contentpack
end

