-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/autorun/syringe_snd.lua
game.AddAmmoType({name = "Seringues", dmgtype = DMG_DIRECT})

if CLIENT then
    language.Add("Seringues_ammo", "Seringue")
end

if not istable(DARKY_RUST) then
	local mp3s = file.Find("sound/weapons/rust_mp3/*.mp3", "GAME")

	for i=1, #mp3s do
		local snd = string.sub(mp3s[i], 1, -5)
	    sound.Add({
            name = "darky_rust." .. snd,
            channel = CHAN_STATIC,
            volume = 1.0,
            soundlevel = 180,
            sound = "weapons/rust_mp3/" .. snd .. ".mp3"
        })
	end
end
