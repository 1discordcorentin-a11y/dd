-- oink.industries
-- lua source: lua/autorun/gacomish_asclepius.lua
AddCSLuaFile()

local light_table = {
	ModernLights = false, -- грубо говоря, ксенон или старые фары. True - ксенон, false - старые
	L_HeadLampPos = Vector(-31.9,85.05,25.5+9), -- рассположение обычных фар (левых - L)
	L_HeadLampAng = Angle(180,-90,0), -- угол поворота фар

	R_HeadLampPos = Vector(31.9,85.05,25.5+9), -- рассположение обычных фар (правых - R)
	R_HeadLampAng = Angle(180,-90,0), -- угол поворота фар

	L_RearLampPos = Vector(36.33,-134.54,29.9+9), -- расположение задних фар
	L_RearLampAng = Angle(0,-90,0), -- угол поворота фар

	R_RearLampPos = Vector(-36.33,-134.54,29.9+9), -- расположение задних фар
	R_RearLampAng = Angle(0,-90,0), -- угол поворота фар

	Headlight_sprites = { -- Обычные фары
		{pos =  Vector(31.9,85.05,25.5+9),size = 50}, -- pos = позиция. Vector(ширина, длина, высота), size = размер, color = Color(255,255,255,255) - цвет.Color(R,G,B, Alpha) 
		{pos =  Vector(-31.9,85.05,25.5+9),size = 50},
		{pos =  Vector(35.21,83.5,28.3+9),size = 17,material="sprites/light_ignorez"},
		{pos =  Vector(-35.21,83.5,28.3+9),size = 17,material="sprites/light_ignorez"},
	},
	Headlamp_sprites = { -- дальние
		{pos =  Vector(26.75,87.5,23+9),size = 20,material="sprites/light_ignorez"},
		{pos =  Vector(-26.75,87.5,23+9),size = 20,material="sprites/light_ignorez"},
	},
	Rearlight_sprites = { -- задние фары
		{pos = Vector(36.33,-134.54,29.9+9),size = 27,color=Color(255,50,0,205),material="sprites/light_ignorez"},
		{pos = Vector(-36.33,-134.54,29.9+9),size = 27,color=Color(255,50,0,205),material="sprites/light_ignorez"},
		
		{pos = Vector(36.33,-134.5,40+9),size = 30,color=Color(255,50,0,225),material="sprites/light_ignorez"},
		{pos = Vector(-36.33,-134.5,40+9),size = 30,color=Color(255,50,0,225),material="sprites/light_ignorez"},
	},
	Brakelight_sprites = { -- тормозные огни
		{pos = Vector(36.33,-134.54,29.9+9),size = 27,color=Color(255,70,0,155),material="sprites/light_ignorez"},
		{pos = Vector(-36.33,-134.54,29.9+9),size = 27,color=Color(255,70,0,155),material="sprites/light_ignorez"},
		
		{pos = Vector(36.33,-134.5,40+9),size = 30,color=Color(255,70,0,155),material="sprites/light_ignorez"},
		{pos = Vector(-36.33,-134.5,40+9),size = 30,color=Color(255,70,0,155),material="sprites/light_ignorez"},
	},
	Reverselight_sprites = { -- фары заднего хода
		{pos = Vector(-36.3,-134.6,25.55+9),size = 27,color=Color(255,255,245,180),material="sprites/light_ignorez"},
		{pos = Vector(36.3,-134.6,25.55+9),size = 27,color=Color(255,255,245,180),material="sprites/light_ignorez"},
	},
	ems_sounds = {"vehicles/asclepius/siren1.wav","vehicles/asclepius/siren2.wav","vehicles/asclepius/siren3.wav","common/null.wav"},
	ems_sprites = {
		{pos = Vector(22,24,97),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},    Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(22,24,97),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-22,24,97),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-22,24,97),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255)},Speed = 0.045,},
		-- Ряд, но выше
		{pos = Vector(22,15,103),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},     Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(22,15,103),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-22,15,103),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-22,15,103),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255)},Speed = 0.045,},
		-- Зад
		{pos = Vector(22.5,-125,106),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},     Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(22.5,-125,106),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-22.5,-125,106),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-22.5,-125,106),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255)},Speed = 0.045,},
		--синие (нет блин красные)
		{pos = Vector(22,24,97),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},    Colors = {Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(22,24,97),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-22,24,97),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255)},Speed = 0.045,},
		{pos = Vector(-22,24,97),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255)},Speed = 0.045,},
		-- Ряд, но выше
		{pos = Vector(22,15,103),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},     Colors = {Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(22,15,103),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-22,15,103),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255)},Speed = 0.045,},
		{pos = Vector(-22,15,103),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255)},Speed = 0.045,},
		-- Зад
		{pos = Vector(22.5,-125,106),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},     Colors = {Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(22.5,-125,106),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-22.5,-125,106),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255),Color(0,0,0,0),Color(150,150,255,255)},Speed = 0.045,},
		{pos = Vector(-22.5,-125,106),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255)},Speed = 0.045,},
		
		-- Фары		
		{
			pos = Vector(32,85.05,25.5+9),
			material = "sprites/light_ignorez",
			size = 52,
            Colors = {Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		{
			pos = Vector(-32,85.05,25.5+9),
			material = "sprites/light_ignorez",
			size = 52,
			Colors = {Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		-- Зад Фары
		{
			pos = Vector(36.3,-134.6,25.55+9),
			material = "sprites/light_ignorez",
			size = 40,
            Colors = {Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		{
			pos = Vector(-36.3,-134.6,25.55+9),
			material = "sprites/light_ignorez",
			size = 40,
			Colors = {Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		
 
	},
 
	FogLight_sprites = { -- противотуманки
			{pos =  Vector(36.33,-134.6,21.8+9),size = 15,color=Color(255,50,0),material="sprites/light_ignorez"},
			{pos =  Vector(-36.33,-134.6,21.8+9),size = 15,color=Color(255,50,0),material="sprites/light_ignorez"},
			
			{pos =  Vector(-32.2,-139.4,7.45+9),size = 15,color=Color(255,50,0,200)},
			{pos =  Vector(32.2,-139.4,7.45+9),size = 15,color=Color(255,50,0,200)},
			{pos =  Vector(-32.2-2,-139,7.45+9),size = 15,color=Color(255,50,0,200)},
			{pos =  Vector(32.2-2,-140,7.45+9),size = 15,color=Color(255,50,0,200)},
			{pos =  Vector(-32.2+2,-140,7.45+9),size = 15,color=Color(255,50,0,200)},
			{pos =  Vector(32.2+2,-139,7.45+9),size = 15,color=Color(255,50,0,200)},

			{pos =  Vector(3.7-1.2,-136.2,98.82+9),size = 7,color=Color(255,50,0),OnBodyGroups={[6]={0}}},
			{pos =  Vector(3.7,-136.2,98.82+9),size = 7,color=Color(255,50,0),OnBodyGroups={[6]={0}}},
			{pos =  Vector(3.7+1.2,-136.2,98.82+9),size = 7,color=Color(255,50,0),OnBodyGroups={[6]={0}}},
			{pos =  Vector(-3.7-1.2,-136.2,98.82+9),size = 7,color=Color(255,50,0),OnBodyGroups={[6]={0}}},
			{pos =  Vector(-3.7,-136.2,98.82+9),size = 7,color=Color(255,50,0),OnBodyGroups={[6]={0}}},
			{pos =  Vector(-3.7+1.2,-136.2,98.82+9),size = 7,color=Color(255,50,0),OnBodyGroups={[6]={0}}},
			
			{pos =  Vector(3.5-1.2,-136,95.8+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(3.5,-136,95.8+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(3.5+1.2,-136,95.8+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(30.69,-88+1.2,96.7+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(30.69,-88,96.7+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(30.69,-88-1.2,96.7+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(31,-30.9+1.2,95.6+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(31,-30.9,95.6+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(31,-30.9-1.2,95.6+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-3.5-1.2,-136,95.8+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-3.5,-136,95.8+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-3.5+1.2,-136,95.8+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-30.69,-88+1.2,96.7+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-30.69,-88,96.7+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-30.69,-88-1.2,96.7+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-31,-30.9+1.2,95.6+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-31,-30.9,95.6+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-31,-30.9-1.2,95.6+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			
	},
		Turnsignal_sprites = { -- поворотники
			Left = { -- левый
			{pos =  Vector(-33.8,82.5,31+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(-36.33,-134.5,34.6+9),size = 27,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(-36.33,-134.5,34.6+9),size = 20,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(-48.75,42.5,45.55+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(-48.75,42.5,45.55+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			},
			Right = { -- правый
			{pos =  Vector(33.8,82.5,31+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(36.33,-134.5,34.6+9),size = 27,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(36.33,-134.5,34.6+9),size = 20,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(48.75,42.5,45.55+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(48.75,42.5,45.55+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			},
		}
}

list.Set( "simfphys_lights", "simfphys_gacommish_mercsprinter", light_table) 

local V = {
	Name = "Mercedes-Benz Sprinter 315 CDI Ambulance", -- название машины в меню
	Model = "models/vehicles/gacomissions/mercedes_sprinter_emergency.mdl", -- модель машины (в вкладке дополнения и проп авто)
	Category = "Asclepius Memorial Hospital", -- категория в которой будет машина
 
	Members = {
		Mass = 3500, -- масса авто
		
		LightsTable = "simfphys_gacommish_mercsprinter", -- название light_table
   
		AirFriction = -50000,

		FrontWheelRadius = 14,
		RearWheelRadius = 14,

		CustomMassCenter = Vector(0,7,-2), 

		SeatOffset = Vector(-6,0,-6), -- положение водительского сидения
		SeatPitch = 5,

		PassengerSeats = { -- пассажирские места
			{
				pos = Vector(20,15,35),
				ang = Angle(0,0,5) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(26,-71,30),
				ang = Angle(0,90,5) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(26,-95,30),
				ang = Angle(0,90,5) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(26,-119,30),
				ang = Angle(0,90,5) -- Vector(ширина, длина, высота),
			},
		},

		StrengthenSuspension = true, -- жесткая подвеска.

		FrontHeight = 18, -- высота передней подвески
		FrontConstant = 14000,
		FrontDamping = 3000,
		FrontRelativeDamping = 3500,

		RearHeight = 18, -- высота задней подвески
		RearConstant = 14000,
		RearDamping = 3000,
		RearRelativeDamping = 3500,

		FastSteeringAngle = 40,
		SteeringFadeFastSpeed = 800,

		TurnSpeed = 8,

		MaxGrip = 55,
		Efficiency = 1,
		GripOffset = -3,
		BrakePower = 20, -- сила торможения

		IdleRPM = 500, -- мин. кол-во оборотов
		LimitRPM = 5000, -- макс. кол-во оборотов
		Revlimiter = true, -- Если true - Когда стрелка спидометра доходит до красного обозначения, она не проходит дальше, если false - это игнорируется
		PeakTorque = 200, -- крутящий момент
		PowerbandStart = 500, -- какие обороты на нейтральной передаче
		PowerbandEnd = 4000, -- ограничение по оборотам
		Turbocharged = false, -- турбо false = нет, true = да
		Supercharged = false, -- супер заряд
		Backfire = false, -- стреляющий выхлоп

		FuelFillPos = Vector(38.9,-100.2,29.2+9), -- положение заправки
		FuelType = FUELTYPE_DIESEL, -- тип топлива
		FuelTankSize = 75, -- размер бака

		PowerBias = 1, -- привод. 1 - задний, 0 - полный, -1 - передний

		EngineSoundPreset = 11,
		snd_horn = "simulated_vehicles/horn_7.wav",

		DifferentialGear = 0.3,
		Gears = {-0.1,0,0.165,0.25,0.39,0.52,0.65,0.8} -- кол-во передач и "мощность"
	}
}
list.Set( "simfphys_vehicles", "gamerc_sprinter_emergency", V )

local V = {
			Name = "Mercedes-Benz Sprinter 315 CDI Ambulance", 
			Class = "prop_vehicle_jeep",
			Category = "Asclepius Memorial Hospital",
			Author = "GAnimator",
			Information = "Driveable Mercedes-Benz Sprinter by GAnimator",
			Model = "models/vehicles/gacomissions/mercedes_sprinter_emergency.mdl",
							
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/GAcomissions/merc_sprinter.txt"
							}
			}
list.Set("Vehicles", "gamerc_sprinter_emergency", V)

local light_table = {
	ModernLights = false, -- грубо говоря, ксенон или старые фары. True - ксенон, false - старые
	L_HeadLampPos = Vector(-33,71.2,36.6+9), -- рассположение обычных фар (левых - L)
	L_HeadLampAng = Angle(180,-90,0), -- угол поворота фар

	R_HeadLampPos = Vector(33,71.2,36.6+9), -- рассположение обычных фар (правых - R)
	R_HeadLampAng = Angle(180,-90,0), -- угол поворота фар

	L_RearLampPos = Vector(36.64,-133.4,44.5+9), -- расположение задних фар
	L_RearLampAng = Angle(0,-90,0), -- угол поворота фар

	R_RearLampPos = Vector(-36.64,-133.4,44.5+9), -- расположение задних фар
	R_RearLampAng = Angle(0,-90,0), -- угол поворота фар

	Headlight_sprites = { -- Обычные фары
		{pos =  Vector(33,71.2,36.6+9),size = 42}, -- pos = позиция. Vector(ширина, длина, высота), size = размер, color = Color(255,255,255,255) - цвет.Color(R,G,B, Alpha) 
		{pos =  Vector(-33,71.2,36.6+9),size = 42},
	},
	Headlamp_sprites = { -- дальние
		{pos =  Vector(28.5,75,34.5+9),size = 20,material="sprites/light_ignorez"},
		{pos =  Vector(-28.5,75,34.5+9),size = 20,material="sprites/light_ignorez"},
	},
	Rearlight_sprites = { -- задние фары
		{pos = Vector(36.64,-133.4,44.5+9),size = 35,color=Color(255,50,0,225),material="sprites/light_ignorez"},
		{pos = Vector(-36.64,-133.4,44.5+9),size = 35,color=Color(255,50,0,225),material="sprites/light_ignorez"},
		{pos = Vector(36.64,-133.4,44.5+9),size = 35,color=Color(255,110,0,225),material="sprites/light_ignorez"},
		{pos = Vector(-36.64,-133.4,44.5+9),size = 35,color=Color(255,110,0,225),material="sprites/light_ignorez"},
	},
	Brakelight_sprites = { -- тормозные огни
		{pos = Vector(36.64,-133.4,44.5+9),size = 35,color=Color(255,70,0,155),material="sprites/light_ignorez"},
		{pos = Vector(-36.64,-133.4,44.5+9),size = 35,color=Color(255,70,0,155),material="sprites/light_ignorez"},
		{pos = Vector(36.64,-133.4,44.5+9),size = 35,color=Color(255,110,0,155),material="sprites/light_ignorez"},
		{pos = Vector(-36.64,-133.4,44.5+9),size = 35,color=Color(255,110,0,155),material="sprites/light_ignorez"},
	},
	Reverselight_sprites = { -- фары заднего хода
		{pos = Vector(-37,-133.3,30.76+9),size = 27,color=Color(255,255,245,180),material="sprites/light_ignorez"},
		{pos = Vector(37,-133.3,30.76+9),size = 27,color=Color(255,255,245,180),material="sprites/light_ignorez"},
	},
	ems_sounds = {"vehicles/asclepius/siren1.wav","vehicles/asclepius/siren2.wav","vehicles/asclepius/siren3.wav","common/null.wav"},
	ems_sprites = {
		{pos = Vector(24.57,26,95),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},    Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(24.57,26,95),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-24.57,26,95),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-24.57,26,95),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255)},Speed = 0.045,},
		-- Ряд, но выше
		{pos = Vector(24.57,18,101),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},     Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(24.57,18,101),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-24.57,18,102),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-24.57,18,102),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255)},Speed = 0.045,},
		-- Зад
		{pos = Vector(26.8,-121.8,102.5),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},     Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(26.8,-121.8,102.5),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-26.8,-121.8,102.5),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={1}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-26.8,-121.8,102.5),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={1}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,0,0,255),Color(0,0,0,0),Color(255,30,0,255),Color(0,0,0,0),Color(255,30,0,255)},Speed = 0.045,},
			
			--синие--
			
		{pos = Vector(24.57,26,95),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},    Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(24.57,26,95),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-24.57,26,95),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-24.57,26,95),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255)},Speed = 0.045,},
		-- Ряд, но выше
		{pos = Vector(24.57,18,101),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},     Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(24.57,18,101),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-24.57,18,102),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-24.57,18,102),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255)},Speed = 0.045,},
		-- Зад
		{pos = Vector(26.8,-121.8,102.5),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},     Colors = {Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		{pos = Vector(26.8,-121.8,102.5),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),},Speed = 0.045,},
		
		{pos = Vector(-26.8,-121.8,102.5),size = 35, material = "sprites/light_ignorez",OnBodyGroups={[7]={2}},      Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255),Color(0,0,0,0),Color(255,150,150,255)},Speed = 0.045,},
		{pos = Vector(-26.8,-121.8,102.5),size = 100,material = "sprites/light_ignorez_new5",OnBodyGroups={[7]={2}},Colors = {Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255),Color(0,0,0,0),Color(0,0,255,255)},Speed = 0.045,},
			
		-- Фары		
		{
			pos = Vector(33,71.2,36.6+9),
			material = "sprites/light_ignorez",
			size = 42,
            Colors = {Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		{
			pos = Vector(-33,71.2,36.6+9),
			material = "sprites/light_ignorez",
			size = 42,
			Colors = {Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		-- Зад Фары
		{
			pos = Vector(37,-133.3,30.76+9),
			material = "sprites/light_ignorez",
			size = 40,
            Colors = {Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		{
			pos = Vector(-37,-133.3,30.76+9),
			material = "sprites/light_ignorez",
			size = 40,
			Colors = {Color(220,205,160),Color(0,0,0,0),Color(220,205,160),Color(0,0,0,0),Color(0,0,0,0),Color(0,0,0,0),}, -- the script will go from color to color
			Speed = 0.07, -- for how long each color will be drawn   --зад фары
		},
		
 
	},
 
	FogLight_sprites = { -- противотуманки
			{pos =  Vector(36.62,-133.8,25.45+9),size = 20,color=Color(255,150,0),material="sprites/light_ignorez"},
			{pos =  Vector(-36.62,-133.8,25.45+9),size = 20,color=Color(255,150,0),material="sprites/light_ignorez"},
			{pos =  Vector(36.62,-133.8,25.45+9),size = 40,color=Color(255,50,0,200)},
			{pos =  Vector(-36.62,-133.8,25.45+9),size = 40,color=Color(255,50,0,200)},
			
			{pos =  Vector(32.5,83,6.15+9),size = 10,color=Color(255,255,180,255),material="sprites/light_ignorez"},
			{pos =  Vector(-32.5,83,6.15+9),size = 10,color=Color(255,255,180,255),material="sprites/light_ignorez"},
			{pos =  Vector(32.5,83,6.15+9),size = 15,color=Color(255,255,180,255)},
			{pos =  Vector(-32.5,83,6.15+9),size = 15,color=Color(255,255,180,255)},
			
			{pos =  Vector(7.7-1.2,-132.6,92.65+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(7.7,-132.6,92.65+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(7.7+1.2,-132.6,92.65+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(34.9,-84.45+1.2,93.5+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(34.9,-84.45,93.5+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(34.9,-84.45-1.2,93.5+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(35.25,-27.44+1.2,92.4+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(35.25,-27.44,92.4+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(35.25,-27.44-1.2,92.4+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-7.7-1.2,-132.6,92.65+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-7.7,-132.6,92.65+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-7.7+1.2,-132.6,92.65+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-34.9,-84.45+1.2,93.5+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-34.9,-84.45,93.5+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-34.9,-84.45-1.2,93.5+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-35.25,-27.44+1.2,92.4+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-35.25,-27.44,92.4+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			{pos =  Vector(-35.25,-27.44-1.2,92.4+9),size = 7,color=Color(255,255,180,255),OnBodyGroups={[8]={1}}},
			
	},
		Turnsignal_sprites = { -- поворотники
			Left = { -- левый
			{pos =  Vector(-35.3,68.6,40.35+9),size = 15,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(-36.74,-134,36.67+9),size = 37,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(-36.74,-134,36.67+9),size = 30,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(-52.84,46.65,47.2+9),size = 25,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(-52.84,46.65,47.2+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			},
			Right = { -- правый
			{pos =  Vector(35.3,68.6,40.35+9),size = 15,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(36.74,-134,36.67+9),size = 37,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(36.74,-134,36.67+9),size = 30,color=Color(255,130,0,200),material="sprites/light_ignorez"},
			{pos =  Vector(52.84,46.65,47.2+9),size = 25,color=Color(255,130,0),material="sprites/light_ignorez"},
			{pos =  Vector(52.84,46.65,47.2+9),size = 20,color=Color(255,130,0),material="sprites/light_ignorez"},
			},
		}
}

list.Set( "simfphys_lights", "simfphys_gacommish_fiatducato", light_table) 

local V = {
	Name = "Fiat Ducato Ambulance", -- название машины в меню
	Model = "models/vehicles/gacomissions/fiat_ducato_emergency.mdl", -- модель машины (в вкладке дополнения и проп авто)
	Category = "Asclepius Memorial Hospital", -- категория в которой будет машина
 
	Members = {
		Mass = 3500, -- масса авто
		
		LightsTable = "simfphys_gacommish_fiatducato", -- название light_table
   
		AirFriction = -75000,

		FrontWheelRadius = 14,
		RearWheelRadius = 14,

		CustomMassCenter = Vector(0,3,-3), 

		SeatOffset = Vector(-6,0,-6), -- положение водительского сидения
		SeatPitch = 5,

		PassengerSeats = { -- пассажирские места
			{
				pos = Vector(21,17,37),
				ang = Angle(0,0,7) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(2,17,37),
				ang = Angle(0,0,7) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(26,-71,30),
				ang = Angle(0,90,5) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(26,-95,30),
				ang = Angle(0,90,5) -- Vector(ширина, длина, высота),
			},
			{
				pos = Vector(26,-119,30),
				ang = Angle(0,90,5) -- Vector(ширина, длина, высота),
			},
		},
		
		ExhaustPositions = { -- позиция выхлопа
        	{
                pos = Vector(-38.51,7.1,-1.7+9),
                ang = Angle(160,-90,0),
        	},
        },

		StrengthenSuspension = true, -- жесткая подвеска.

		FrontHeight = 13, -- высота передней подвески
		FrontConstant = 70000,
		FrontDamping = 10000,
		FrontRelativeDamping = 45000,

		RearHeight = 13, -- высота задней подвески
		RearConstant = 70000,
		RearDamping = 10000,
		RearRelativeDamping = 45000,

		FastSteeringAngle = 20,
		SteeringFadeFastSpeed = 400,

		TurnSpeed = 3,

		MaxGrip = 55,
		Efficiency = 1,
		GripOffset = -2,
		BrakePower = 20, -- сила торможения

		IdleRPM = 500, -- мин. кол-во оборотов
		LimitRPM = 6000, -- макс. кол-во оборотов
		Revlimiter = true, -- Если true - Когда стрелка спидометра доходит до красного обозначения, она не проходит дальше, если false - это игнорируется
		PeakTorque = 180, -- крутящий момент
		PowerbandStart = 600, -- какие обороты на нейтральной передаче
		PowerbandEnd = 4000, -- ограничение по оборотам
		Turbocharged = false, -- турбо false = нет, true = да
		Supercharged = false, -- супер заряд
		Backfire = false, -- стреляющий выхлоп

		FuelFillPos = Vector(38.9,-100.2,32+9), -- положение заправки
		FuelType = FUELTYPE_DIESEL, -- тип топлива
		FuelTankSize = 80, -- размер бака

		PowerBias = -1, -- привод. 1 - задний, 0 - полный, -1 - передний

		EngineSoundPreset = 11,
		snd_horn = "simulated_vehicles/horn_7.wav",

		DifferentialGear = 0.4,
		Gears = {-0.1,0,0.165,0.25,0.39,0.52,0.65,0.8} -- кол-во передач и "мощность"
	}
}
list.Set( "simfphys_vehicles", "gafiat_ducato_emergency", V )

local V = {
			Name = "Fiat Ducato Ambulance", 
			Class = "prop_vehicle_jeep",
			Category = "Asclepius Memorial Hospital",
			Author = "GAnimator",
			Information = "Driveable Fiat Ducato by GAnimator",
			Model = "models/vehicles/gacomissions/fiat_ducato_emergency.mdl",
							
			KeyValues = {
							vehiclescript	=	"scripts/vehicles/GAcomissions/fiat_ducato.txt"
							}
			}
list.Set("Vehicles", "gafiat_ducato_emergency", V)

