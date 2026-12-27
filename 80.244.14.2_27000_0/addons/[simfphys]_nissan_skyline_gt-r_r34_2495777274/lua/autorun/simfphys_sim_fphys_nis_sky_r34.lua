-- oink.industries
-- lua source: addons/[simfphys]_nissan_skyline_gt-r_r34_2495777274/lua/autorun/simfphys_sim_fphys_nis_sky_r34.lua
AddCSLuaFile()

local model = "models/tdmcars/skyline_r34.mdl"

local light_table = {
	ModernLights = false, -- грубо говоря, ксенон или старые фары. True - ксенон, false - старые
	R_HeadLampPos = Vector(29.15, 94.6, 31.5), -- рассположение обычных фар (правых - R)
	R_HeadLampAng = Angle(180,-90,0), -- угол поворота фар

	L_HeadLampPos = Vector(-29.15, 94.6, 31.5), -- рассположение обычных фар (левых - L)
	L_HeadLampAng = Angle(180,-90,0), -- угол поворота фар

	R_RearLampPos = Vector(31.05, -101.5, 40.85), -- расположение задних фар
	R_RearLampAng = Angle(0,-90,0), -- угол поворота фар

	L_RearLampPos = Vector(-31.05, -101.5, 40.85), -- расположение задних фар
	L_RearLampAng = Angle(0,-90,0), -- угол поворота фар

	Headlight_sprites = { -- Обычные фары
		{pos =  Vector(34.1, 91.6, 31.6),size = 40,material="sprites/light_ignorez_new", color = Color(255, 140, 0)},
		
		{pos =  Vector(29.15-1.5, 94.6+1.5, 31.5),size = 80,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
		{pos =  Vector(29.15+1.5, 94.6+1.5, 31.5),size = 80,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
		--{pos =  Vector(29.15, 94.6+1.5, 31.5),size = 150,material="sprites/light_ignorez_new"},
		
		---
		
		{pos =  Vector(-34.1, 91.6, 31.6),size = 40,material="sprites/light_ignorez_new", color = Color(255, 140, 0)},
		
		{pos =  Vector(-29.15-1.5, 94.6+1.5, 31.5),size = 80,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
		{pos =  Vector(-29.15+1.5, 94.6+1.5, 31.5),size = 80,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
	},
	Headlamp_sprites = { -- дальние
		{pos =  Vector(22.15+1.5, 98.4+1, 30.8),size = 100,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
		{pos =  Vector(22.15-1.5, 98.4+1, 30.8),size = 100,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
		
		{pos =  Vector(-22.15+1.5, 98.4+1, 30.8),size = 100,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
		{pos =  Vector(-22.15-1.5, 98.4+1, 30.8),size = 100,material="sprites/light_ignorez_new", color = Color(255, 240, 220)},
	},
	FogLight_sprites = { -- противотуманки
		{pos = Vector(25.8, 102.35+1.5, 16.55), size = 160,material="sprites/light_ignorez_new", color = Color(255, 240, 220, 150), OnBodyGroups = {[3] = {2}}},
		{pos = Vector(25.8, 102.35+1.5, 16.55), size = 200,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {2}}},
		
		{pos = Vector(-25.8, 102.35+1.5, 16.55), size = 160,material="sprites/light_ignorez_new", color = Color(255, 240, 220, 150), OnBodyGroups = {[3] = {2}}},
		{pos = Vector(-25.8, 102.35+1.5, 16.55), size = 200,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {2}}},
		
		{pos = Vector(31.2, 99.8, 23), size = 50,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {5}}},
		{pos = Vector(31.2+1.75, 99.8-0.9, 23), size = 50,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {5}}},
		{pos = Vector(31.2-1.75, 99.8+0.9, 23), size = 50,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {5}}},
		
		{pos = Vector(-31.2, 99.8, 23), size = 50,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {5}}},
		{pos = Vector(-31.2-1.75, 99.8-0.9, 23), size = 50,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {5}}},
		{pos = Vector(-31.2+1.75, 99.8+0.9, 23), size = 50,material="sprites/light_ignorez_new", OnBodyGroups = {[3] = {5}}},
		
		---
		
		{pos = Vector(13, -107.9, 26.75),size = 20,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 5, 6}}, color = Color(255, 150, 0, 100)},
		{pos = Vector(13, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 5, 6}}, color = Color(255, 30, 0)},
		{pos = Vector(13+2, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 5, 6}}, color = Color(255, 30, 0)},
		{pos = Vector(13-2, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 5, 6}}, color = Color(255, 30, 0)},
	},
	Rearlight_sprites = { -- задние фары
		--{pos = Vector(31.06459236145, -101.5, 40.849998474121),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_ignorez_new'},
		{pos = Vector(0.2+29.543121337891, -101.3586730957, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+28.452249526978, -101.82601165771, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+27.813076019287, -102.23697662354, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+27.73611831665, -102.52051544189, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+28.234683990479, -102.62759399414, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+29.222568511963, -102.53970336914, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+30.528951644897, -102.27203369141, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+31.927955627441, -101.87088012695, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+33.177673339844, -101.40559387207, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+34.062023162842, -100.95663452148, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+34.428089141846, -100.60162353516, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+34.212574005127, -100.40195465088, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+33.452743530273, -100.39214324951, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+32.279983520508, -100.57389068604, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+30.897068023682, -100.91577148438, 0.2+44.296825408936),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		
		{pos = Vector(20.710403442383, -103.71864318848, 42.419067382813),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(19.794166564941, -103.96741485596, 41.745101928711),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(19.242046356201, -104.221824646, 40.752101898193),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(19.14951133728, -104.43788146973, 39.611766815186),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(19.532560348511, -104.57821655273, 38.521270751953),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(20.324962615967, -104.6185760498, 37.669166564941),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(21.389701843262, -104.55197906494, 37.202796936035),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(22.542676925659, -104.38993835449, 37.202796936035),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(23.58452796936, -104.16047668457, 37.669166564941),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(24.335105895996, -103.90326690674, 38.521270751953),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(24.66463470459, -103.66278076172, 39.611770629883),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(24.516132354736, -103.48059844971, 40.752105712891),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(23.91527557373, -103.38822937012, 41.745101928711),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(22.96595954895, -103.4016418457, 42.419067382813),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(21.832330703735, -103.51851654053, 42.65746307373),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		
		---
		
		{pos = Vector(-0.2-29.543121337891, -101.3586730957, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-28.452249526978, -101.82601165771, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-27.813076019287, -102.23697662354, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-27.73611831665, -102.52051544189, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-28.234683990479, -102.62759399414, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-29.222568511963, -102.53970336914, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-30.528951644897, -102.27203369141, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-31.927955627441, -101.87088012695, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-33.177673339844, -101.40559387207, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-34.062023162842, -100.95663452148, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-34.428089141846, -100.60162353516, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-34.212574005127, -100.40195465088, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-33.452743530273, -100.39214324951, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-32.279983520508, -100.57389068604, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-30.897068023682, -100.91577148438, 0.2+44.296825408936),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		
		{pos = Vector(-20.710403442383, -103.71864318848, 42.419067382813),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-19.794166564941, -103.96741485596, 41.745101928711),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-19.242046356201, -104.221824646, 40.752101898193),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-19.14951133728, -104.43788146973, 39.611766815186),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-19.532560348511, -104.57821655273, 38.521270751953),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-20.324962615967, -104.6185760498, 37.669166564941),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-21.389701843262, -104.55197906494, 37.202796936035),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-22.542676925659, -104.38993835449, 37.202796936035),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-23.58452796936, -104.16047668457, 37.669166564941),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-24.335105895996, -103.90326690674, 38.521270751953),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-24.66463470459, -103.66278076172, 39.611770629883),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-24.516132354736, -103.48059844971, 40.752105712891),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-23.91527557373, -103.38822937012, 41.745101928711),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-22.96595954895, -103.4016418457, 42.419067382813),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-21.832330703735, -103.51851654053, 42.65746307373),size = 15,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
	},
	Brakelight_sprites = { -- тормозные огни
		{pos = Vector(0.2+29.543121337891, -101.3586730957, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+28.452249526978, -101.82601165771, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+27.813076019287, -102.23697662354, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+27.73611831665, -102.52051544189, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+28.234683990479, -102.62759399414, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+29.222568511963, -102.53970336914, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+30.528951644897, -102.27203369141, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+31.927955627441, -101.87088012695, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+33.177673339844, -101.40559387207, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+34.062023162842, -100.95663452148, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+34.428089141846, -100.60162353516, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+34.212574005127, -100.40195465088, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+33.452743530273, -100.39214324951, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+32.279983520508, -100.57389068604, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(0.2+30.897068023682, -100.91577148438, 0.2+44.296825408936),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		
		{pos = Vector(-0.2-29.543121337891, -101.3586730957, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-28.452249526978, -101.82601165771, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-27.813076019287, -102.23697662354, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-27.73611831665, -102.52051544189, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-28.234683990479, -102.62759399414, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-29.222568511963, -102.53970336914, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-30.528951644897, -102.27203369141, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-31.927955627441, -101.87088012695, 0.2+37.478492736816),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-33.177673339844, -101.40559387207, 0.2+38.061458587646),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-34.062023162842, -100.95663452148, 0.2+39.126586914063),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-34.428089141846, -100.60162353516, 0.2+40.489707946777),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-34.212574005127, -100.40195465088, 0.2+41.915126800537),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-33.452743530273, -100.39214324951, 0.2+43.15637588501),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-32.279983520508, -100.57389068604, 0.2+43.998832702637),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		{pos = Vector(-0.2-30.897068023682, -100.91577148438, 0.2+44.296825408936),size = 20,color = Color(255, 0, 0, 50), material = 'sprites/light_glow02_add_noz'},
		
		--{pos = Vector(0, -103.7, 46.37),size = 15,color = Color(255, 200, 0, 75), material = 'sprites/light_ignorez_new'},
		
		{pos = Vector(0, -103.7, 46.37),size = 30,color = Color(255, 0, 0, 150), material = 'sprites/light_ignorez_new'},
		{pos = Vector(1.8, -103.7, 46.37),size = 30,color = Color(255, 0, 0, 150), material = 'sprites/light_ignorez_new'},
		{pos = Vector(3.6, -103.7, 46.37),size = 30,color = Color(255, 0, 0, 150), material = 'sprites/light_ignorez_new'},
		{pos = Vector(-1.8, -103.7, 46.37),size = 30,color = Color(255, 0, 0, 150), material = 'sprites/light_ignorez_new'},
		{pos = Vector(-3.6, -103.7, 46.37),size = 30,color = Color(255, 0, 0, 150), material = 'sprites/light_ignorez_new'},
		
	},
	Reverselight_sprites = { -- фары заднего хода
		{pos = Vector(-13, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 3, 4, 5, 6}}, color = Color(220, 205, 160)},
		{pos = Vector(-13+2, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 3, 4, 5, 6}}, color = Color(220, 205, 160)},
		{pos = Vector(-13-2, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {0, 1, 3, 4, 5, 6}}, color = Color(220, 205, 160)},
		
		{pos = Vector(13, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {3, 4}}, color = Color(220, 205, 160)},
		{pos = Vector(13+2, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {3, 4}}, color = Color(220, 205, 160)},
		{pos = Vector(13-2, -107.9, 26.75),size = 60,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {3, 4}}, color = Color(220, 205, 160)},
		
		
		{pos = Vector(-25.5, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(-25.5-1, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(-25.5-2, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(-25.5+1, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(-25.5+2, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		
		{pos = Vector(25.5, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(25.5-1, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(25.5-2, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(25.5+1, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
		{pos = Vector(25.5+2, -105.6, 25.9),size = 35,material="sprites/light_ignorez_new", OnBodyGroups = {[4] = {2}}, color = Color(220, 205, 160)},
	},
	Turnsignal_sprites = { -- поворотники
		Right = { -- правый
			{pos = Vector(21.9, -104, 39.9),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new'},
			{pos = Vector(21.9, -104, 39.9),size = 70,color = Color(255, 120, 0, 255), material = 'sprites/light_ignorez_new'},
			
			{pos = Vector(40, 40.4, 33.9),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new'},
			{pos = Vector(40, 40.4, 33.9),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new'},
			
			{pos = Vector(31.6, 97.9, 16.6),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			{pos = Vector(31.6, 97.9, 16.6),size = 35,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			{pos = Vector(31.6+1, 97.9-0.5, 16.6),size = 35,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			{pos = Vector(31.6-1, 97.9+0.5, 16.6),size = 35,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			
			{pos = Vector(29.85, 100.95, 22.6),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			{pos = Vector(29.85, 100.95, 22.6),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			{pos = Vector(29.85+1.5, 100.95-0.65, 22.6),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			{pos = Vector(29.85-1.5, 100.95+0.65, 22.6),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			
			{pos = Vector(31.91, 102.47, 20.3),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={2}}},
			{pos = Vector(31.91, 102.47, 20.3),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={2}}},
			
			{pos = Vector(33.94, 98.5, 23.5),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			{pos = Vector(33.94, 98.5, 23.5),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			{pos = Vector(33.94-1.5, 98.5+1.3, 23.5),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			{pos = Vector(33.94+1.5, 98.5-1.3, 23.5),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			
			{pos = Vector(31.8, 99.85, 23.26),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			{pos = Vector(31.8, 99.85, 23.26),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			{pos = Vector(31.8-1.5, 99.85+0.65, 23.26),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			{pos = Vector(31.8+1.5, 99.85-0.65, 23.26),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			
			{pos = Vector(25.68, 99.05, 22.8),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={5}}},
			{pos = Vector(25.68+0.75, 99.05-0.3+2, 22.8),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={5}}},
			{pos = Vector(25.68-0.75, 99.05+0.3+2, 22.8),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={5}}},
		},
		Left = { -- левый
			{pos = Vector(-21.9, -104, 39.9),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new'},
			{pos = Vector(-21.9, -104, 39.9),size = 70,color = Color(255, 120, 0, 255), material = 'sprites/light_ignorez_new'},
			
			{pos = Vector(-40, 40.4, 33.9),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new'},
			{pos = Vector(-40, 40.4, 33.9),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new'},
			
			{pos = Vector(-31.6, 97.9, 16.6),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			{pos = Vector(-31.6, 97.9, 16.6),size = 35,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			{pos = Vector(-31.6-1, 97.9-0.5, 16.6),size = 35,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			{pos = Vector(-31.6+1, 97.9+0.5, 16.6),size = 35,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={0}}},
			
			{pos = Vector(-29.85, 100.95, 22.6),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			{pos = Vector(-29.85, 100.95, 22.6),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			{pos = Vector(-29.85-1.5, 100.95-0.65, 22.6),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			{pos = Vector(-29.85+1.5, 100.95+0.65, 22.6),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={1, 6}}},
			
			{pos = Vector(-31.91, 102.47, 20.3),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={2}}},
			{pos = Vector(-31.91, 102.47, 20.3),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={2}}},
			
			{pos = Vector(-33.94, 98.5, 23.5),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			{pos = Vector(-33.94, 98.5, 23.5),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			{pos = Vector(-33.94+1.5, 98.5+1.3, 23.5),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			{pos = Vector(-33.94-1.5, 98.5-1.3, 23.5),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={3}}},
			
			{pos = Vector(-31.8, 99.85, 23.26),size = 20,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			{pos = Vector(-31.8, 99.85, 23.26),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			{pos = Vector(-31.8+1.5, 99.85+0.65, 23.26),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			{pos = Vector(-31.8-1.5, 99.85-0.65, 23.26),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={4}}},
			
			{pos = Vector(-25.68, 99.05, 22.8),size = 15,color = Color(255, 200, 0, 100), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={5}}},
			{pos = Vector(-25.68-0.75, 99.05-0.3+2, 22.8),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={5}}},
			{pos = Vector(-25.68+0.75, 99.05+0.3+2, 22.8),size = 40,color = Color(255, 140, 0, 255), material = 'sprites/light_ignorez_new', OnBodyGroups = {[3]={5}}},
		},
	}
}
list.Set( "simfphys_lights", "nis_sky_r34", light_table) -- здесь тебе нужно изменить "test" на любое другое название, например "myfirstsimfcar"

local V = {
	Name = "Nissan Skyline GT-R R34", -- название машины в меню
	Model = model, -- модель машины (в вкладке дополнения и проп авто)
	Category = "Willi302's Cars", -- категория в которой будет машина

	Members = {
		Mass = 1500, -- масса авто
		
		ModelInfo = {
			Color = Color(35, 75, 190),
			Bodygroups = {0, 0, 1, 0, 0, 2, 1}
		},
		
		SpeedoMax = -1, -- какая максималка на спидометре(может работать криво)

		LightsTable = "nis_sky_r34", -- название light_table

		AirFriction = -300000,

		FrontWheelRadius = 15,--радиус переднего колеса
		RearWheelRadius = 15,--радиус заднего колеса

		CustomMassCenter = Vector(0,0,-1), 

		SeatOffset = Vector(-5,0,-4), -- положение водительского сидения
		SeatPitch = 0,
		FirstPersonViewPos = Vector(0, -13, 6),

		PassengerSeats = { -- пассажирские места
			{
				pos = Vector(-17,0,17),
				ang = Angle(0,0,14) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(17,-37,16),
				ang = Angle(0,0,14) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(-17,-37,16),
				ang = Angle(0,0,14) -- Vector(ширина, длина, высота),
			},
		},

		ExhaustPositions = { -- позиция выхлопа
        	{
                pos = Vector(-17, -105.5, 15.9),
                ang = Angle(90,-90,0),
				OnBodyGroups = {[4] = {0, 1, 2, 4, 5}}
        	},
			{
                pos = Vector(-21.3, -105.5, 15.9),
                ang = Angle(90,-90,0),
				OnBodyGroups = {[4] = {0, 1, 2, 4, 5}}
        	},
			
			{
                pos = Vector(-17, -105.5, 17.75),
                ang = Angle(90,-90,0),
				OnBodyGroups = {[4] = {3}}
        	},
		---
			{
                pos = Vector(-21.3, -105.5, 17.75),
                ang = Angle(90,-90,0),
				OnBodyGroups = {[4] = {3}}
        	},
		---
			{
                pos = Vector(-24.3, -109.6, 25.65),
                ang = Angle(90,-90,0),
				OnBodyGroups = {[4] = {6}}
        	},
        },

		StrengthenSuspension = false, -- жесткая подвеска.

		FrontHeight = 9, -- высота передней подвески
		FrontConstant = 43000,
		FrontDamping = 3000,
		FrontRelativeDamping = 3000,

		RearHeight = 9, -- высота задней подвески
		RearConstant = 43000,
		RearDamping = 3000,
		RearRelativeDamping = 3000,

		FastSteeringAngle = 20,
		SteeringFadeFastSpeed = 1000,

		TurnSpeed = 5,

		MaxGrip = 45,
		Efficiency = 1,
		GripOffset = -3,
		BrakePower = 70, -- сила торможения

		IdleRPM = 900, -- мин. кол-во оборотов
		LimitRPM = 10000, -- макс. кол-во оборотов
		Revlimiter = true, -- Если true - Когда стрелка спидометра доходит до красного обозначения, она не проходит дальше, если false - это игнорируется
		PeakTorque = 180, -- крутящий момент
		PowerbandStart = 900, -- какие обороты на нейтральной передаче
		PowerbandEnd = 8000, -- ограничение по оборотам
		Turbocharged = true, -- турбо false = нет, true = да
		Supercharged = false, -- супер заряд
		Backfire = true, -- стреляющий выхлоп

		FuelFillPos = Vector(40, -74, 39), -- положение заправки
		FuelType = FUELTYPE_PETROL, -- тип топлива
		FuelTankSize = 65, -- размер бака

		PowerBias = 0.4, -- привод. 1 - задний, 0 - полный, -1 - передний

		EngineSoundPreset = -1,
--
		snd_pitch = 1,
		snd_idle = "vehicles/sim_fphys_nis_sky_r34/idle2.wav",

		snd_low = "vehicles/sim_fphys_nis_sky_r34/low.wav",
		snd_low_revdown = "vehicles/sim_fphys_nis_sky_r34/low.wav", -- это всё звук
		snd_low_pitch = 0.5,

		snd_mid = "vehicles/sim_fphys_nis_sky_r34/mid.wav",
		snd_mid_gearup = "vehicles/sim_fphys_nis_sky_r34/second.wav",
		snd_mid_geardown = "vehicles/sim_fphys_nis_sky_r34/second.wav",
		snd_mid_pitch = 0.55,

		--snd_spool = "vehicles/sim_fphys_nis_sky_r34/spin.wav",
		snd_backfire = "vehicles/sim_fphys_nis_sky_r34/backfire.wav",
		snd_blowoff = "vehicles/sim_fphys_nis_sky_r34/blowoff.wav",
		snd_horn = "simulated_vehicles/horn_7.wav",

--
		DifferentialGear = 0.35,
		Gears = {-0.15, 0, 0.15, 0.3, 0.45, 0.575, 0.7, 0.825} -- кол-во передач и "мощность"
	}
}

if (file.Exists( model, "GAME" )) then
	list.Set( "simfphys_vehicles", "sim_fphys_nis_sky_r34", V )
else
	if CLIENT then chat.AddText(Color(255,40,0), "Model ", model, " doesn't exist! Please, check requirements of this addon") end
end

