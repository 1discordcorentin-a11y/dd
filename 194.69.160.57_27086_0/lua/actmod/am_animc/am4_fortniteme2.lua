-- oink.industries
-- lua source: lua/actmod/am_animc/am4_fortniteme2.lua
// Emotes Fortnite
// 2026-AM4|4977|10101|Il|AM4|2
return{
// v13
	["fortnite_stumble"] = {
		Config = { Anim = "amod_fortnite_stumble",Name = "Smooth Slide",class = 1,isNew = true,CList = {Title = "More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "1.1" } ,Camera = { Transition = 1.2 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time2 = 5.43333,Cycle = 0 } ,Sound = { Time1 = 10.86666 } }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Stumble01.ogg" } }
	}
	
// v14
	,["fortnite_koreaneagle"] = {
		Config = { Anim = "amod_fortnite_koreaneagle",Name = "Eagle",class = 1,isNew = true,CList = {Title="More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "1.1" } ,Camera = { Transition = 2.1 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time1 = 4.1,Cycle = 0 } ,Sound = { Time1 = 18.64 } }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emotes_KoreanEagle.ogg" } }
	}
	
	,["fortnite_bhangra"] = {
		Config = { Anim = "amod_fortnite_bhangra",Name = "Bhangra Boogie",class = 1,Rate = 0.99718,isNew = true,CList = {Title="More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "2.4" } ,Camera = { Transition = 1.6 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time1 = 10.864,Cycle = 0 },Sound = { Time1 = 54.32 } }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Bhangra01.ogg" } }
	}
	
	,["fortnite_dreamfeet"] = {
		Config = { Anim = "amod_fortnite_dreamfeet",Name = "Dream Feet",class = 1,Rate = 1.00285,isNew = true,CList = {Title="More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "1.9" } ,Camera = { Transition = 1.6 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time1 = 12.265,Cycle = 0 },Sound = { Time1 = 24.53 } }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_DoubleDreamFeet01.ogg" } }
	}
	
	,["fortnite_lazerdance"] = {
		Config = { Anim = "amod_fortnite_lazerdance",Name = "Lazer Blast",class = 1,isNew = true,CList = {Title="More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "1.5" } ,Camera = { Transition = 2.3 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time1 = 6.2,Cycle = 0 },Sound = { Time1 = 16.55 } }
		,Sounds = { Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Lasagna.ogg" } }
	}
	
	,["fortnite_soar"] = {
		Config = { Anim = "amod_fortnite_soar",Name = "Soar Above",class = 1,isNew = true,CList = {Title = "More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "2.5" } ,Camera = { Transition = 1.7 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time2 = 12,Cycle = 0.0476190476190476 } ,Sound = { Time1 = 24.58 ,Time2 = 24 } }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_Soar_1.ogg" }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_Soar_2.ogg" ,Delay = 0.58 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_Soar_2.ogg" }
		}
	}
	
	,["fortnite_armybunny"] = {
		Config = { Anim = "amod_fortnite_armybunny",Name = "Outlaw",class = 1,isNew = true,CList = {Title = "More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "1.7" } ,Camera = { Transition = 2.1 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time2 = 8.96667,Cycle = 0.0427046263345196 } ,Sound = { Time1 = 18.33334 ,Time2 = 17.93334} }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_ArmyBunny_1.ogg" ,Delay = 0.16 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_ArmyBunny_2.ogg" ,Delay = 0.4 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_ArmyBunny_2.ogg" }
		}
	}
	
	,["fortnite_fatcats"] = {
		Config = { Anim = "amod_fortnite_fatcats",Name = "Roar",class = 1,isNew = true,CList = {Title = "More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "3.1" } ,Camera = { Transition = 2.1 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time2 = 10.63333,Cycle = 0.0617647058823529 } ,Sound = { Time1 = 21.96666 ,Time2 = 21.26666} }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/Emote_FatCats_1.ogg" ,Delay = 0.06 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_FatCats_2.ogg" ,Delay = 0.7 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_FatCats_2.ogg" }
		}
	}
	
	,["fortnite_barrelroll"] = {
		Config = { Anim = "amod_fortnite_barrelroll",Name = "Swag Surfin'",class = 1,isNew = true,CList = {Title = "More Emotes Fortnite"} }
		,About = { Author = "AhmedMake400",Version = "1.1" } ,Camera = { Transition = 1.8 } ,Coop = { Sync = true }
		,Custom = { Anim = { Time2 = 3.33333,Cycle = 0.1150442477876106 } ,Sound = { Time1 = 13.76 ,Time2 = 13.33} }
		,Sounds = {
			Start = { Sound = "actmod/i_act/am4/fortnite/amod_fortnite_epicsaxguyi.mp3" ,Delay = 0.05 }
			,StartExtra = { Sound = "actmod/i_act/am4/fortnite/Emote_BarrelRoll01.ogg" ,Delay = 0.43 }
			,Repeat = { Sound = "actmod/i_act/am4/fortnite/Emote_BarrelRoll01.ogg" }
		}
	}
	
}
