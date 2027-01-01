-- oink.industries
-- lua source: lua/autorun/c3propsnewmenu.lua
hook.Add( "PopulatePropMenu", "Add Two Of Each", function()

	local contents = {}


	-- Interior Lights
	table.insert( contents, {
		type = "header",
		text = "Interior Lights"
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/lights/visorled.mdl", 
		wide = 128,
		nicename = "Whelen Visor LED",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/fed_sig_fireball/fedsig_fireball.mdl", 
		wide = 128,
		nicename = "Federal Signal Fireball",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/par46/par46light.mdl", 
		wide = 128,
		nicename = "Par 46",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/lights/c3_rearlight.mdl", 
		wide = 128,
		nicename = "C3 CHP Style Rear Light",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/lights/spot_left.mdl", 
		wide = 128,
		nicename = "(OLD) C3 CHP Style Rear Light",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/lights/spot_right.mdl", 
		wide = 128,
		nicename = "(OLD) C3 CHP Style Rear Light",
	} )
	
	--Lightbars
	table.insert( contents, {
		type = "header",
		text = "Exterior Lights"
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/fed_sig_beacon/fedsig_beacon.mdl", 
		wide = 90,
		nicename = "(OLD) Federal Signal Beacon",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/fed_sig_quadflare/fedsig_quadflare.mdl", 
		wide = 90,
		nicename = "Federal Signal Quadraflare",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/mars_skybolt/mars_skybolt.mdl", 
		wide = 90,
		nicename = "Mars Skybolt",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/fed_sig_beacon_new/fedsig_beaconcj.mdl", 
		wide = 90,
		nicename = "Federal Signal Beacon CJ",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/fed_sig_twinsonic/fedsig_twinsonic.mdl", 
		wide = 90,
		nicename = "Federal Signal Twinsonic",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/tincan_setup/tincanlight.mdl", 
		wide = 90,
		nicename = "Adam-12 Style Tin Can Light",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/msp_beacon_rotator/msp_beacon_rotator.mdl", 
		wide = 90,
		nicename = "MSP Beacon Rotator",
	} )
	
	--Interior Props
	table.insert( contents, {
		type = "header",
		text = "Interior Props"
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/codez3sirenbox/codez3sirenbox.mdl", 
		wide = 90,
		nicename = "Code 3 Z3 Sirenbox",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/console/pconsole.mdl", 
		wide = 90,
		nicename = "Basic Police Console",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/clipboard/clipboard.mdl", 
		wide = 128,
		nicename = "Clipboard",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/shotgun/shotgun.mdl", 
		wide = 128,
		nicename = "Shotgun W/ Mount",
	} )
	
	--Exterior Props
	table.insert( contents, {
		type = "header",
		text = "Exterior Props"
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/tires/crownvic98tire.mdl", 
		wide = 90,
		nicename = "98' Crown Victoria Tire",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/plate/licenseplate.mdl", 
		wide = 90,
		nicename = "(OLD) License Plate",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/setinapb200/setina_pb200.mdl", 
		wide = 90,
		nicename = "Setina PB 200",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/antenna/antenna.mdl", 
		wide = 90,
		nicename = "Custom High Antenna",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/lightcover/lightcover.mdl", 
		wide = 90,
		nicename = "Headlight Colored Cover",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/statepolicesigns/statepolice_small.mdl", 
		wide = 90,
		nicename = "Small State Police Sign",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/statepolicesignsLarge/statepolice_large.mdl", 
		wide = 90,
		nicename = "Large State Police Sign",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/msp_stopsign/msp_stopsign.mdl", 
		wide = 90,
		nicename = "Custom MSP Hood Stop Sign",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/spotlights/spotlight_driver.mdl", 
		wide = 90,
		nicename = "Spotlight Driver Side",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/spotlights/spotlight_passenger.mdl", 
		wide = 90,
		nicename = "Spotlight Passenger Side",
	} )
	table.insert( contents, {
		type = "model", 
		model = "models/c3/fedsig_qsiren/fedsig_qsiren.mdl", 
		wide = 90,
		nicename = "Federal Signal Q Siren",
	} )

	spawnmenu.AddPropCategory( "C3 Props", "C3 Props", contents, "icon16/briefcase.png" )
end )
