-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ostplayer/client/constants.lua
Aeris.Musique = Aeris.Musique or {}
Aeris.Musique.Constants = Aeris.Musique.Constants or {}

Aeris.Musique.Constants["frame_width"] = 952
Aeris.Musique.Constants["frame_height"] = 675
Aeris.Musique.Constants["header_width"] = 952
Aeris.Musique.Constants["header_height"] = 100
Aeris.Musique.Constants["header_spacing"] = 33
Aeris.Musique.Constants["frame_title"] = "Musique"

Aeris.Musique.PlayModeInt = Aeris.Musique.PlayModeInt or 0
Aeris.Musique.PlayMode = Aeris.Musique.PlayMode or "local"
Aeris.Musique.Volume = Aeris.Musique.Volume or math.Clamp(cookie.GetNumber("aeris_ost_volume", 0.5), 0, 1)
Aeris.Musique.channels = Aeris.Musique.channels or {}
Aeris.Musique.volumes = Aeris.Musique.volumes or {}
Aeris.Musique.ranges = Aeris.Musique.ranges or {}

Aeris.Musique.Constants["colors"] = {
	["topbar_background"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris:Color(0, 178, 255, 255*0.1) or Color(0,178,255,25),
	["topbar_outline"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris:Color(255, 255, 255, 255*0.1) or Color(255,255,255,25),
	["menu_text"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["menu_text"] or Color(255,255,255,153),
	["close_button"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["close_button"] or Color(255,255,255,13),
	["close_icon"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["close_icon"] or Color(255,255,255,128),
	["scoreboard_background"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["scoreboard_background"] or Color(17,17,17,51),
	["player_panel_bg"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["player_panel_bg"] or Color(0,0,0,51),
	["scrollbar_bg"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["scrollbar_bg"] or Color(255,255,255,25),
	["scrollbar_grip"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["colors"]["scrollbar_grip"] or Color(0,187,255),
}

Aeris.Musique.Constants["materials"] = {
	["close_icon"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["materials"]["close_icon"] or Material("kojin_scoreboard/close_icon.png", "noclamp smooth"),
	["left_glow"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["materials"]["left_glow"] or Material("kojin_scoreboard/left_glow.png", "noclamp smooth"),
	["background_draw"] = Aeris.Scoreboard and Aeris.Scoreboard.Constants and Aeris.Scoreboard.Constants["materials"]["background_draw"] or Material("kojin_scoreboard/background_draw.png", "noclamp smooth"),
	["play_icon"] = Material("kojin_music/play.png", "noclamp smooth"),
	["pause_icon"] = Material("kojin_music/pause.png", "noclamp smooth"),
	["disque"] = Material("kojin_music/disque.png", "noclamp smooth"),
	["icon"] = Material("kojin_music/icon.png", "noclamp smooth"),
	["basique"] = Material("kojin_music/basique.png", "noclamp smooth"),
	["basique_selected"] = Material("kojin_music/basique_selected.png", "noclamp smooth"),
	["epique"] = Material("kojin_music/epique.png", "noclamp smooth"),
	["epique_selected"] = Material("kojin_music/epique_selected.png", "noclamp smooth"),
	["combats"] = Material("kojin_music/combats.png", "noclamp smooth"),
	["combats_selected"] = Material("kojin_music/combats_selected.png", "noclamp smooth"),
}




