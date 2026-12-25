-- oink.industries
-- lua source: lua/xdefishmod/items_5.lua
if CLIENT then local langs = {}
	langs[ "zh-cn" ] = {
		[ "it_wood3" ] = "精木板", [ "dit_wood3" ] = "",
		[ "it_metal3" ] = "合金板", [ "dit_metal3" ] = "",
		[ "it_plastic2" ] = "高级塑料板", [ "dit_plastic2" ] = "",
        [ "it_part" ] = "金属部件", [ "dit_part" ] = "",
        [ "it_part2" ] = "高级金属部件", [ "dit_part2" ] = "",
        [ "it_coffee" ] = "咖啡机", [ "dit_coffee" ] = "放入一瓶水,一包种子和一节电池制作一杯咖啡(图纸)",
        [ "it_meat" ] = "肉", [ "dit_meat" ] = "吃吃吃吃",
        [ "it_bone" ] = "骨头", [ "dit_bone" ] = "哈人",
		[ "it_rainbow" ] = "彩虹石", [ "dit_rainbow" ] = "<color=0,0,255>★</color><color=255,0,255>★</color><color=0,255,0>★</color><color=255,255,0>★</color><color=255,0,0>★</color><color=255,255,255>★</color>",
		[ "it_crafting1" ] = "工作台", [ "dit_crafting1" ] = "用于制作基础物品",
		[ "it_crafting2" ] = "机械台", [ "dit_crafting2" ] = "用于制作高级物品",
		[ "it_storage1" ] = "小木储藏箱", [ "dit_storage1" ] = "可以存放6个物品",
		[ "it_storage2" ] = "大木储藏箱", [ "dit_storage2" ] = "可以存放30个物品",
		[ "it_error" ] = "被删除物品", [ "dit_error" ] = "拿点鱼币做补偿吧",
		[ "it_furnace2" ] = "金属熔炉", [ "dit_furnace2" ] = "高级矿石冶炼",
		[ "it_cquest" ] = "联合军终端", [ "dit_cquest" ] = "上交珍贵物品以获得奖励",
		[ "it_pshop" ] = "未知传送门", [ "dit_pshop" ] = "可以购买一些稀有物品",
		[ "it_bouncy" ] = "弹力球", [ "dit_bouncy" ] = "弹性超好的球",
		[ "it_nukewaste" ] = "核废料桶", [ "dit_nukewaste" ] = "我超, 核",
		[ "it_fishfeed" ] = "鱼饵团", [ "dit_fishfeed" ] = "丢在水中之后, 鱼钩在周围可以提高 10 钓鱼效率, 并降低50%鱼饵消耗概率, 持续 20~60 秒",
		[ "it_storage3" ] = "小铁储藏箱", [ "dit_storage3" ] = "可以存放18个物品",
		[ "it_storage4" ] = "大铁储藏箱", [ "dit_storage4" ] = "可以存放60个物品",
		[ "it_storage5" ] = "口袋空间", [ "dit_storage5" ] = "可以存放120个物品, 可以清空之后放入你的背包",
		[ "it_nobird" ] = "海鸥驱逐器™", [ "dit_nobird" ] = "启动后, 在范围内你将不会再受到海鸥的袭击, 但是同样不会获得击败海鸥的奖励",
		[ "it_runefire" ] = "火焰符文", [ "dit_runefire" ] = "散发着魔力的符石, 可以将触碰到的东西烤熟, 不要与冰符文放在一起",
		[ "it_runeice" ] = "寒冰符文", [ "dit_runeice" ] = "散发着魔力的符石, 可以将触碰到的东西烹饪度还原, 不要与火符文放在一起",
		[ "it_rainstone" ] = "雨石", [ "dit_rainstone" ] = "召唤一片雨云, 鱼钩在雨云下可以提高 20 钓鱼效率",
		[ "it_wish" ] = "许愿水晶球", [ "dit_wish" ] = "给你想要的东西, 只需要对着它打出物品名即可, 只能使用一次",
		[ "it_drift" ] = "漂流瓶", [ "dit_drift" ] = "空的漂流瓶, 你可以给其它钓鱼佬写点消息, 然后丢回水里",
		[ "it_chair1" ] = "钓鱼椅", [ "dit_chair1" ] = "站在上面能提高你的钓鱼能力, 提升 5 钓鱼效率",
		[ "it_chair2" ] = "废纸板", [ "dit_chair2" ] = "站在肮脏的纸板上会让你很不适, 提高 20 钓鱼效率, 但是只能钓到白色和绿色的道具",
		[ "it_chair3" ] = "老板椅", [ "dit_chair3" ] = "站在上面能让你更加精打细算, 降低50%鱼饵消耗概率",
		[ "it_chair4" ] = "豪华座椅", [ "dit_chair4" ] = "站在上面能让你更加专注, 只会上钩紫色及以上的道具, 但是会很慢",
		[ "it_chair5" ] = "马桶", [ "dit_chair5" ] = "你觉得你可以在这里坐一辈子, 鱼饵不再消耗, 但是钓鱼效率会锁定到 0",
		[ "it_chair6" ] = "友谊板凳", [ "dit_chair6" ] = "能让你想起朋友的珍贵, 从第二人开始, 每站有一名手持钓鱼竿的玩家, 提升 5 钓鱼效率, 上不封顶",
		[ "it_chair7" ] = "孤狼板凳", [ "dit_chair7" ] = "真正的高手总是孤独的, 站在上面时如果半径50米内没有其他玩家, 提升 12 钓鱼效率",
		[ "it_packager" ] = "压缩机™", [ "dit_packager" ] = "放入一个高级塑料板, 可以压缩一个本不能放入背包的道具",
	}
	langs[ "en" ] = {
		[ "it_wood3" ] = "Wooden Plate", [ "dit_wood3" ] = "",
		[ "it_metal3" ] = "Metal Plate", [ "dit_metal3" ] = "",
		[ "it_plastic2" ] = "Advanced Plastic Plate", [ "dit_plastic2" ] = "",
        [ "it_part" ] = "Metal Part", [ "dit_part" ] = "",
        [ "it_part2" ] = "Advanced Metal Part", [ "dit_part2" ] = "",
		[ "it_coffee" ] = "Coffee Machine", [ "dit_coffee" ] = "Insert water, a seed bag and 1 battery to make coffee(recipe)",
        [ "it_meat" ] = "Meat", [ "dit_meat" ] = "Meaty meat",
        [ "it_bone" ] = "Bone", [ "dit_bone" ] = "Creepy",
		[ "it_rainbow" ] = "Rainbow Gem", [ "dit_rainbow" ] = "<color=0,0,255>★</color><color=255,0,255>★</color><color=0,255,0>★</color><color=255,255,0>★</color><color=255,0,0>★</color><color=255,255,255>★</color>",
		[ "it_crafting1" ] = "Inventor's Table", [ "dit_crafting1" ] = "Craft basic items",
		[ "it_crafting2" ] = "Machining's Table", [ "dit_crafting2" ] = "Craft advanced items",
		[ "it_storage1" ] = "Small Wooden Storage", [ "dit_storage1" ] = "Can store 6 items",
		[ "it_storage2" ] = "Big Wooden Storage", [ "dit_storage2" ] = "Can store 30 items",
		[ "it_error" ] = "Deleted Item", [ "dit_error" ] = "Take some money as compensation",
		[ "it_furnace2" ] = "Metal Furnace", [ "dit_furnace2" ] = "Advanced ore smelting",
		[ "it_cquest" ] = "Combine Terminal", [ "dit_cquest" ] = "Turn in valuable items for rewards",
		[ "it_pshop" ] = "Mysterious Portal", [ "dit_pshop" ] = "Buy some rare stuffs",
		[ "it_bouncy" ] = "Bouncy Ball", [ "dit_bouncy" ] = "It's super bouncy",
		[ "it_nukewaste" ] = "Nuclear Waste Barrel", [ "dit_nukewaste" ] = "Refreshing!",
		[ "it_fishfeed" ] = "Bait Ball", [ "dit_fishfeed" ] = "Once cast into the water, increases fishing efficiency by 10 and reduces bait consuming by 50% in the surrounding area for 20–60 seconds",
		[ "it_storage3" ] = "Small Metal Storage", [ "dit_storage3" ] = "Can store 18 items",
		[ "it_storage4" ] = "Large Metal Storage", [ "dit_storage4" ] = "Can store 60 items",
		[ "it_storage5" ] = "Pocket Dimension", [ "dit_storage5" ] = "Can store 120 items, fits in your pocket when empty",
		[ "it_nobird" ] = "Anti Bird™", [ "dit_nobird" ] = "Once activated, you will no longer be attacked by seagulls within the area, but you will also not receive the reward for defeating them",
		[ "it_runefire" ] = "Fire Rune", [ "dit_runefire" ] = "This magical rune has the power to cook anything it touches, do not place it near ice runes",
		[ "it_runeice" ] = "Ice Rune", [ "dit_runeice" ] = "This magical rune restores the cooking level of anything it touches. Do not place it near fire runes",
		[ "it_rainstone" ] = "Rain Stone", [ "dit_rainstone" ] = "Summon a rain cloud, fishing efficiency increases by 20 when the hook is under the rain cloud",
		[ "it_wish" ] = "Wishing Crystal Ball", [ "dit_wish" ] = "Give you anything you want, just type the item's name in chat box, can only be used once",
		[ "it_drift" ] = "Drift Bottle", [ "dit_drift" ] = "An empty bottle, you can write a note to other fishermen and then toss it back into the water",
		[ "it_chair1" ] = "Fishing Chair", [ "dit_chair1" ] = "Standing on it will improve your fishing skills and increase your fishing efficiency by 5",
		[ "it_chair2" ] = "Cardboard Piece", [ "dit_chair2" ] = "Standing on the dirty cardboard will make you feel quite uncomfortable, but it increases your fishing efficiency by 20. However, you can only catch white and green items",
		[ "it_chair3" ] = "Boss Chair", [ "dit_chair3" ] = "Standing on it helps you manage your resources more efficiently, reduces the chance of losing bait by 50%",
		[ "it_chair4" ] = "Fancy Chair", [ "dit_chair4" ] = "Standing on it helps you focus, you'll only catch purple items or higher, but it's very slow",
		[ "it_chair5" ] = "Toilet", [ "dit_chair5" ] = "You feel like you can sit here forever, baits will no longer be consumed, but your fishing efficiency will be locked at 0",
		[ "it_chair6" ] = "Bench of Friendship", [ "dit_chair6" ] = "Reminds you of the value of friendship. Starting with the second player, one player holding a fishing rod at each stop increases fishing efficiency by 5, with no upper limit",
		[ "it_chair7" ] = "Bench of Lone Wolf", [ "dit_chair7" ] = "True masters are always solitary. If there are no other players within a 50-meter radius while standing on it, fishing efficiency increases by 12",
		[ "it_packager" ] = "Packager™", [ "dit_packager" ] = "Insert an advanced plastic plate to compress a furniture that wouldn't otherwise fit in your inventory.",
	}
	local ln, lg = string.lower( GetConVar( "gmod_language" ):GetString() ), "en"
	if ln != nil and istable( langs[ ln ] ) then lg = ln end
	for holder, text in pairs( langs[ lg ] ) do
		language.Add( "xdefm."..holder, text )
	end
end

if true then local it = "it_wood3"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_phx/construct/wood/wood_panel1x1.mdl", Helper = "#xdefm.d"..it,
	Rarity = 3, Price = 750, PhysSound = "Wood.ImpactHard" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_metal3"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_phx/construct/metal_plate1.mdl", Helper = "#xdefm.d"..it,
	Rarity = 3, Price = 820, PhysSound = "EpicMetal.ImpactHard" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_plastic2"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/hunter/plates/plate1x1.mdl", Helper = "#xdefm.d"..it,
	Rarity = 3, Price = 500, PhysSound = "Plastic_Barrel.ImpactHard" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_part"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_c17/utilityconnecter006.mdl", Helper = "#xdefm.d"..it,
	Rarity = 2, Price = 500, PhysSound = "SolidMetal.ImpactSoft" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_part2"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_c17/utilityconducter001.mdl", Helper = "#xdefm.d"..it,
	Rarity = 3, Price = 3000, PhysSound = "SolidMetal.ImpactHard" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_coffee"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_unique/coffeemachine01.mdl", Helper = "#xdefm.d"..it,
	Rarity = 4, Price = 2650, Carryable = false, TickRate = 1, PhysSound = "Computer.ImpactHard", HelperUse = "xdefm.U3", SType = 2, StartSound = "Buttons.snd4", ExitSound = "NPC.ButtonLatchUnlocked2" }
    ITEM.Crafts = {
		"it_water&ba_seed&it_armor&re_exp",
 		"it_water&ba_seed&it_refill&re_exp",
   }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_meat"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/tysn/tysn_birdmeat_1.mdl", Helper = "#xdefm.d"..it,
	Rarity = 2, Price = 500, PhysSound = "Watermelon.Impact", HelperUse = "xdefm.U2" }
	function ITEM:OnInit( self ) self.xdefm_Killed = false end
	function ITEM:OnUse( self, ent ) if self.xdefm_Used then return end if ent:Health() >= ent:GetMaxHealth() then return true end
		if ent:KeyDown( IN_SPEED ) then return true end local met = xdefm_CookMeter( self:GetFMod_DT() )
		if met >= 0 then ent:SetHealth( math.min( ent:GetMaxHealth(), ent:Health() +math.ceil( 20*( 1 +met*9 ) ) ) ) end
		ent:EmitSound( "NPC_Barnacle.FinalBite" ) self:Remove() self.xdefm_Used = true return false
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_bone"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = { "models/gibs/hgibs_spine.mdl", "models/gibs/hgibs_rib.mdl", "models/gibs/hgibs_scapula.mdl" }, Helper = "#xdefm.d"..it,
	Rarity = 1, Price = 10, PhysSound = "Body.ImpactSoft" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_rainbow"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/oc_diving/diamond.mdl",
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 100000, PhysSound = "Weapon_StunStick.Melee_HitWorld", TickRate = 0.01 }
	function ITEM:OnThink( self ) self:SetColor( HSVToColor( ( CurTime()*100 ), 1, 1 ) ) end
	local Mat = xdefm_Material( "effects/blueflare1" )
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		render.SetMaterial( Mat ) local siz, col = 36 +math.sin( CurTime()*2 )*8, self:GetColor()
		render.DrawSprite( self:WorldSpaceCenter(), siz, siz, col )
        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +0.05
			if !self.Emit or !IsValid( self.Emit ) then self.Emit = ParticleEmitter( self:WorldSpaceCenter() )
				self:CallOnRemove( "XDEEmitter", function( self ) if self.Emit then self.Emit:Finish() end end )
			else
				local particle = self.Emit:Add( "particle/particle_glow_03_additive", self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( 0, 4 ) )
				particle:SetVelocity( VectorRand():GetNormalized()*32 +Vector( 0, 0, 48 ) )
				particle:SetColor( col.r, col.g, col.b )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 2 )
				particle:SetStartLength( 4 )
				particle:SetEndLength( 4 )
				particle:SetEndSize( 0 )
				particle:SetGravity( Vector( 0, 0, -128 ) )
				particle:SetCollide( true )
				particle:SetBounce( 1 )
			end
			if !isnumber( self.xdefm_Pa2 ) or self.xdefm_Pa2 <= CurTime() then self.xdefm_Pa2 = CurTime() +1
				if !self.xdefm_Emi2 or !IsValid( self.xdefm_Emi2 ) then
					self.xdefm_Emi2 = ParticleEmitter( self:WorldSpaceCenter(), true )
					self:CallOnRemove( "XDEEmitter2", function( self ) if self.Emi2 then self.Emi2:Finish() end end )
				else
					local particle = self.xdefm_Emi2:Add( "particle/particle_ring_wave_addnofog", self:WorldSpaceCenter() )
					particle:SetAngles( Angle( 90, 0, 0 ) )
					particle:SetColor( col.r, col.g, col.b )
					particle:SetDieTime( 2 )
					particle:SetStartAlpha( 192 )
					particle:SetEndAlpha( 0 )
					particle:SetStartSize( 0 )
					particle:SetEndSize( 16 )
					particle:SetPos( self:WorldSpaceCenter() -self:GetUp()*12 )
					particle:SetThinkFunction( function( particle )
						if IsValid( self ) then particle:SetPos( self:WorldSpaceCenter() ) end
						particle:SetNextThink( CurTime() )
					end ) particle:SetNextThink( CurTime() )
				end
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_error"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/hunter/blocks/cube025x025x025.mdl",
	Helper = "#xdefm.d"..it, Rarity = 1, Price = 20000, PhysSound = "citadel.br_no", Carryable = true, CantCook = true }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_crafting1"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_forest/table_shed.mdl", StartSound = "DoorHandles.Locked2", ExitSound = "DoorSound.DefaultLocked",
	Helper = "#xdefm.d"..it, Rarity = 3, Price = 1000, PhysSound = "Wood.ImpactHard", Carryable = false, SType = 2, HelperUse = "xdefm.U3" }
    ITEM.Crafts = {
		"it_wood&it_wood&it_wood&it_wood2",
		"it_metal&it_metal&it_metal&it_metal2",
		"it_glass&it_glass&it_glass&it_glass2",
        "it_stone&it_stone&it_stone&it_brick",
		"it_junk&it_junk&it_junk&it_plastic",
		"it_metal&it_copperbar&it_steelbar&it_part",
		"it_wood&it_stone&it_ore&it_chemical",
		"it_wood2&it_furniture1",
		"it_plastic2&it_plastic2&it_chair2",
		"it_metal2&it_coal&it_propane",
		"it_wood&it_stone&it_stone&it_campfire",
		"it_metal2&it_armor&it_stove1",
		"it_metal2&it_furniture2",
		"it_coal&it_metal&it_pipebomb",
		"it_copperbar&it_glass2&it_armor",
		"it_melon&it_plastic&it_health",
		"it_metal2&it_metal2&it_cage",
		"it_copperbar&it_brick&it_brick&it_furnace",
		"it_meat&it_fishfeed",
		"it_rottenmeat&it_rottenmeat&it_fishfeed",
		"it_glass2&it_paper&it_drift",
		"it_paper&it_coal&ba_money",
		"it_stone&it_wood&it_melon&ba_seed",
		"it_metal&it_metal&it_metal&ba_wrench",
		"it_metal2&ba_hook",
		"it_metal2&ba_pan",
		"it_wood2&it_plastic&ba_bread",
		"it_brick&it_brick&ba_skull",
		"it_plastic&it_plastic&ba_box",
		"it_rottenmeat&it_rottenmeat&it_rottenmeat&ba_fish",
		"it_glass2&it_glass2&it_copperbar&ba_lamp",
		"it_metal2&it_steelbar&ba_pickaxe",
    }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_crafting2"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_waterfront/tattoo_table.mdl", StartSound = "DoorHandles.Unlocked2", ExitSound = "Doors.FullClose1",
	Helper = "#xdefm.d"..it, Rarity = 4, Price = 2500, PhysSound = "Metal_Box.ImpactHard", Carryable = false, SType = 2, HelperUse = "xdefm.U3" }
    ITEM.Crafts = {
		"it_wood2&it_wood2&it_wood2&it_wood3",
		"it_brick&it_brick&it_brick&it_brick&it_stone2",
		"it_metal2&it_metal2&it_copperbar&it_metal3",
		"it_plastic&it_glass2&it_plastic&it_barre1&it_plastic2",
		"it_metal2&it_metal2&it_glass2&it_glass3",
		"it_metal2&it_silverbar&it_tungstenbar&it_part2",
		"it_tungstenbar&it_metal2&it_plastic&it_pmetal",
		"it_steelbar&it_metal2&it_glass3&it_cmetal",
		"it_part&it_propane&it_copperbar&re_furn1|20",
		"it_part&it_part&it_steelbar&re_toolbox|10",
		"it_health&it_metal2&it_chealth",
		"it_armor&it_metal2&it_carmor",
		"it_coal&it_leadbar&it_grenade",
		"it_health&it_armor&it_refill",
		"it_chealth&it_carmor&it_csuper",
		"it_glass3&it_copperbar&it_antibird",
		"it_mine1&it_metal2&it_coal&it_mine2",
		"it_leadbar&it_firearm1&it_metal2&it_firearm2",
		"it_leadbar&it_steelbar&it_metal2&it_grinder",
		"it_part&it_metal3&it_printer",
		"it_part&it_propane&it_steelbar&it_stove3",
		"it_plastic2&it_plastic2&it_part&it_chair1",
		"it_rottenmeat&it_rottenmeat&it_hula&it_bugs&ba_teddy",
		"it_leadbar&it_metal2&ba_bomb",
		"ba_fish&ba_fish&ba_fish&ba_fish&ba_meat",
		"it_steelbar&it_glass3&ba_c4",
		"it_armor&it_steelbar&it_metal3&ba_drill",
		"it_propane&it_part2&it_metal3&it_stove4",
		"it_metal3&it_part2&it_refill&it_coffee",
		"it_metal3&it_ammocan1&it_ammocan1&it_ammocan1&it_supply",
		"it_metal3&it_water&it_tungstenbar&it_refill&it_vending",
		"it_metal3&it_carmor&it_tungstenbar&it_server",
		"it_metal3&it_chealth&it_tungstenbar&it_miner",
		"it_copperbar&it_metal3&it_part2&it_tesla",
		"it_metal3&it_potter3&it_gemwhite&it_pot",
		"it_propane&it_plastic2&it_part2&it_stove5",
		"it_rainbow&it_part&it_part&it_part2&it_part2&it_packager",
		"it_rainbowbar&it_gemwhite&it_part2&it_metal3&it_auto",
		"it_rainbowbar&it_tesla&it_part2&it_metal3&it_nobird",
    }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_storage1"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_junk/wood_crate001a.mdl", Amount = 6, StartSound = "AmmoCrate.Open", ExitSound = "AmmoCrate.Close",
	Helper = "#xdefm.d"..it, Rarity = 3, Price = 1000, PhysSound = "Wood.ImpactHard", Carryable = false, SType = 1, HelperUse = "xdefm.U3" }
	function ITEM:OnInit( self ) self:SetSkin( 1 ) end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_storage2"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_junk/wood_crate002a.mdl", Amount = 30, StartSound = "AmmoCrate.Open", ExitSound = "AmmoCrate.Close",
	Helper = "#xdefm.d"..it, Rarity = 3, Price = 4500, PhysSound = "Wood.ImpactHard", Carryable = false, SType = 1, HelperUse = "xdefm.U3" }
	function ITEM:OnInit( self ) self:SetSkin( 1 ) end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_furnace2"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props/cs_militia/furnace01.mdl", Helper = "#xdefm.d"..it, StartSound = "Metal_Barrel.ImpactSoft", ExitSound = "Metal_Barrel.ImpactHard",
	Rarity = 4, Price = 3000, Carryable = false, PhysSound = "EpicMetal.ImpactSoft", HelperUse = "xdefm.U3", SType = 2 }
	ITEM.Crafts = {
		"it_wood&it_wood&it_wood&it_coal",
		"it_ore&it_ore&it_coal&it_copperbar",
		"it_metal&it_metal&it_coal&it_metal2",
		"it_scrap&it_scrap&it_coal&it_steelbar",
		"it_ejunk&it_ejunk&it_coal&it_tungstenbar",
		"it_coin&it_coin&it_coal&it_silverbar",
		"it_pottery&it_pottery&it_coal&it_potter1",
		"it_potter1&it_potter1&it_coal&it_potter2",
		"it_potter2&it_potter2&it_coal&it_potter3",
		"it_oreblue&it_oreblue&it_coal&it_gemblue",
		"it_orepurple&it_orepurple&it_coal&it_gempurple",
 		"it_oregreen&it_oregreen&it_coal&it_gemgreen",
		"it_orered&it_orered&it_coal&it_gemred",
		"it_orewhite&it_orewhite&it_coal&it_gemwhite",
		"it_copperbar&it_steelbar&it_tungstenbar&it_silverbar&it_goldbar&it_platinumbar&it_rainbowbar",
		"it_gemblue&it_gempurple&it_gemgreen&it_gemred&it_gemwhite&it_rainbow",
	}
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_cquest"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_combine/breenconsole.mdl", Helper = "#xdefm.d"..it,
	Rarity = 5, Price = 5000, Carryable = false, PhysSound = "Computer.ImpactHard", HelperUse = "xdefm.U3", SType = 2, StartSound = "Weapon_AR2.Reload_Rotate", ExitSound = "Weapon_AR2.Reload_Push" }
	ITEM.Crafts = {
		"it_bait3&it_bait3&it_exp3&it_bag4",
		"it_coin2&it_coin2&it_coin2&it_coin2&it_bag4",
		"it_goldbar&it_orewhite&it_goldbar&it_bag4",
		"it_pturre2&it_cturret&it_pturre1&it_bag4",
		"it_gemblue&it_gempurple&it_gemgreen&it_gemred&it_bag4",
		"it_gballoom&it_defib&it_bag4",
		"it_torch&it_figurine&it_cosmogram&it_bag4",
		"cr_pigeon&cr_pigeon&cr_pigeon&cr_pigeon&it_bag4",
		"it_treasure&it_treasure&it_coin2&it_bag4",
		"it_ammocan1&it_ammocan1&it_ammocan1&it_crate3&it_bag4",
		"re_luck&re_luck&it_bag4&it_bag4&it_wish",
		"re_luck&it_bag4&it_storage5",
	}
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_plate"
	local ITEM = { Name = "#xdefm.Plate", Type = "Struct", Model = "models/props_collectables/piepan.mdl", Amount = 1, StartSound = "GlassBottle.ImpactSoft", ExitSound = "GlassBottle.ImpactHard",
	Helper = "#xdefm.Plate2", Rarity = 2, Price = 100, PhysSound = "GlassBottle.ImpactHard", SType = 1, HelperUse = "xdefm.U3", TickRate = 0.1 }
	function ITEM:OnInit( self ) self.xdefm_Dummy = nil end
	function ITEM:OnInteract( self, ent, typ )
		if typ == -1 then local cls = self.xdefm_T3[ 1 ]
			if IsValid( self.xdefm_Dummy ) then self.xdefm_Dummy:Remove() end
			if isstring( cls ) and cls != "_" then
			local ite = xdefm_DummySpawn( cls, self:WorldSpaceCenter(), self:GetAngles(), self:GetFMod_OW() )
			if IsValid( ite ) then ite:SetParent( self ) self.xdefm_Dummy = ite end end
		end
	end
	function ITEM:OnThink( self ) if IsValid( self.xdefm_Dummy ) then self.xdefm_Dummy:SetAngles( self:LocalToWorldAngles( Angle( 0, CurTime()*10, 0 ) ) ) end end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_pshop"
	local Ma2 = xdefm_Material( "effects/exit1" )
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_lab/teleplatform.mdl", Helper = "#xdefm.d"..it,
	Rarity = 5, Price = 7500, Carryable = false, PhysSound = "EpicMetal_Heavy.ImpactHard", HelperUse = "xdefm.U3", SType = 3, StartSound = "Weapon_PhysCannon.Charge", ExitSound = "Weapon_PhysCannon.Drop" }
	ITEM.Shop = { [ "it_recipe1" ] = { 1500, 25 }, [ "it_recipe2" ] = { 3750, 25 }, [ "it_stove3" ] = { 3750, 25 },
	[ "re_toolbox|10" ] = { 1000, 25 }, [ "it_antibird" ] = { 2500, 25 }, [ "it_part2" ] = { 15000, 25 }, [ "it_flower" ] = { 2000, 25 },
	[ "it_recipe3" ] = { 6000, 25 }, [ "it_pturre1" ] = { 11250, 25 }, [ "it_cturret" ] = { 9000, 25 }, [ "it_bust" ] = { 18000, 25 },
	[ "it_tesla" ] = { 20000, 25 }, [ "it_runefire" ] = { 500000, 100 }, [ "it_runeice" ] = { 500000, 100 } }
	if CLIENT then -- xdefm_beam
		local EFFECT = {}
		function EFFECT:Init( data )
			self.StartPos = data:GetStart()
			self.EndPos = data:GetOrigin()
			self.Parts = {}  self.Part2 = {}
			self.Size = math.Rand( 8, 16 )
			local par = math.random( 8, 12 )
			for i=0, par-1 do
				table.insert( self.Parts, self.StartPos +( self.EndPos -self.StartPos )*( i/par ) +VectorRand():GetNormalized() )
			end
			self:SetRenderBoundsWS( self.StartPos, self.EndPos )
			self.MaxLife = math.Rand( 0.5, 1 )
			self.Life = SysTime() +self.MaxLife
		end
		function EFFECT:Think() return self.Life > SysTime() end
		local Mat = xdefm_Material( "sprites/rollermine_shock" )
		function EFFECT:Render()
			local per = math.Clamp( ( self.Life -SysTime() )/self.MaxLife, 0, 1 )
			render.SetMaterial( Mat )
			render.StartBeam( #self.Parts )
				for i=1, #self.Parts do
					self.Parts[ i ] = self.Parts[ i ] +( i == 1 and Vector( 0, 0, 0 ) or ( Vector( 0, 0, 0.1 ) +VectorRand():GetNormalized() ) )
					render.AddBeam( self.Parts[ i ], self.Size*per*( 1 -i/#self.Parts )*per, 2, Color( 255*per, 255*per, 0*per ) )
				end
			render.EndBeam()
		end
		effects.Register( EFFECT, "xdefm_beam" )
	end
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		render.SetMaterial( Ma2 ) local siz, col = 72 +math.sin( CurTime()*2 )*8, self:GetColor()
		render.DrawSprite( self:WorldSpaceCenter(), siz, siz, col )
        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +math.Rand( 0.1, 0.3 )
			local ef = EffectData()  ef:SetStart( self:WorldSpaceCenter() )
			ef:SetOrigin( util.QuickTrace( self:WorldSpaceCenter(), VectorRand():GetNormalized()*128, self ).HitPos )
			util.Effect( "xdefm_beam", ef )
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_bouncy"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/maxofs2d/hover_classic.mdl",
	Helper = "#xdefm.d"..it, Rarity = 2, Price = 180, PhysSound = "Rubber_Tire.ImpactHard" }
	function ITEM:OnInit( self ) end function ITEM:OnReady( self ) self:GetPhysicsObject():SetMaterial( "metal_bouncy" ) end
	function ITEM:OnCollide( self, dat ) local phy = self:GetPhysicsObject()
		local LastSpeed = math.max( dat.OurOldVelocity:Length(), dat.Speed )
		local NewVelocity = phy:GetVelocity():GetNormalized()
		LastSpeed = math.max( NewVelocity:Length(), LastSpeed ) phy:SetVelocity( NewVelocity*LastSpeed )
		local ent = dat.HitEntity  if IsValid( ent ) and dat.Speed >= 120 and dat.DeltaTime > 0.2 and ( ent:IsPlayer() or ent:IsNPC() ) then
			local dmg = DamageInfo()  local vel = ( ent:GetPos() -self:GetPos() ):GetNormalized()*100
			dmg:SetDamagePosition( self:WorldSpaceCenter() ) dmg:SetDamageForce( vel*100 ) dmg:SetAttacker( self:GetFMod_OW() )
			dmg:SetInflictor( self ) dmg:SetDamage( 2 ) ent:TakeDamageInfo( dmg ) ent:EmitSound( "glass.ImpactHard" ) ent:SetVelocity( vel*10 )
			local ef = EffectData() ef:SetOrigin( self:WorldSpaceCenter() ) ef:SetEntity( self ) ef:SetRadius( 1 )
			ef:SetScale( 1 ) ef:SetMagnitude( 1 ) util.Effect( "GlassImpact", ef )
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_storage3"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props/cs_office/file_cabinet1.mdl", Amount = 18, StartSound = "Doors.FullOpen2", ExitSound = "Doors.FullClose2",
	Helper = "#xdefm.d"..it, Rarity = 4, Price = 3000, PhysSound = "SolidMetal.ImpactHard", Carryable = false, SType = 1, HelperUse = "xdefm.U3" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_storage4"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props/cs_office/file_cabinet1_group.mdl", Amount = 60, StartSound = "Doors.FullOpen2", ExitSound = "Doors.FullClose2",
	Helper = "#xdefm.d"..it, Rarity = 4, Price = 6000, PhysSound = "SolidMetal.ImpactHard", Carryable = false, SType = 1, HelperUse = "xdefm.U3" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_storage5"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/xqm/hydcontrolbox.mdl", Amount = 120, StartSound = "Weapon_AR2.Reload_Rotate", ExitSound = "Weapon_AR2.Reload_Push",
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 10000, PhysSound = "PhxMetal.ImpactSoft", Carryable = true, SType = 1, HelperUse = "xdefm.U3" }
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_nobird"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_canal/winch02.mdl", CantCook = true, TickRate = 0.01,
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 10000, PhysSound = "EpicMetal.ImpactSoft", Carryable = false, HelperUse = "xdefm.U2" }
	function ITEM:OnInit( self ) self:SetNWBool( "FMod_On", false ) self:SetNWBool( "FMod_Anim", 0 )
	end
	function ITEM:OnUse( self, ent )
		if ent:KeyDown( IN_SPEED ) then return true end
		self:SetNWBool( "FMod_On", !self:GetNWBool( "FMod_On" ) ) local bb = self:GetNWBool( "FMod_On" )
		self:SetNWBool( "FMod_Anim", CurTime() +0.5 )
		self:EmitSound( bb and "buttons/button1.wav" or "buttons/button10.wav", 75, 110 )
		if bb then
			if !self.xdefm_Snd or !self.xdefm_Snd:IsPlaying() then
				self.xdefm_Snd = CreateSound( self, "d3_citadel.shield_loop" )
				self.xdefm_Snd:Play()
			end
		elseif self.xdefm_Snd then
			self.xdefm_Snd:Stop() self.xdefm_Snd = nil
		end
		return false
	end
	function ITEM:OnThink( self ) if !self:GetNWBool( "FMod_On" ) then return end local ent = nil
		for k, v in pairs( ents.FindInSphere( self:GetPos(), 512 ) ) do if v:GetClass() == "xdefm_base" and !v.xdefm_Killed and
			v:Health() > 0 and ( xdefm_GetClass( v ) == "cr_seagull" or xdefm_GetClass( v ) == "cr_crow" or xdefm_GetClass( v ) == "cr_seagull2" ) then ent = v break end end
		if !IsValid( ent ) then return end self:EmitSound( "d1_canals.Floodgate_Klaxon" )
		local ef = EffectData() ef:SetOrigin( ent:WorldSpaceCenter() ) ef:SetEntity( ent ) ef:SetRadius( 5 )
		ef:SetScale( 5 ) ef:SetMagnitude( 5 ) ef:SetNormal( Vector( 0, 0, 1 ) ) util.Effect( "ElectricSpark", ef )
		ent:Remove()
	end
	function ITEM:OnRemove( self ) if self.xdefm_Snd then self.xdefm_Snd:Stop() self.xdefm_Snd = nil end end
	local Mat = xdefm_Material( "effects/combineshield/comshieldwall" )
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end

		local bb = self:GetNWBool( "FMod_On" )
		local an = self:GetNWFloat( "FMod_Anim" )
		if bb or an > CurTime() then
			local ler = math.max( 0, ( an -CurTime() )/0.5 )
			if bb then ler = 1-ler end

			if !self.xdefm_render then self.xdefm_render = true
				self:SetRenderBounds( Vector( -256, -256, -256 ), Vector( 256, 256, 256 ) )
			end
			render.SetColorMaterial()
			render.DrawSphere( self:WorldSpaceCenter(), 512*ler, 16, 16, Color( 32, 32, 32, 64*ler ) )
			render.DrawSphere( self:WorldSpaceCenter(), -512*ler, 16, 16, Color( 32, 32, 32, 64*ler ) )
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_runefire"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_debris/concrete_chunk09a.mdl",
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 5000, PhysSound = "Weapon_StunStick.Melee_HitWorld", Carryable = true }
	function ITEM:OnInit( self )
		self:SetMaterial( "models/XQM//LightLinesGB" )
		self:SetColor( Color( 255, 64, 64 ) )
		self.xdefm_Cool = 0
		self.xdefm_Boom = false
	end
	function ITEM:OnTouch( self, ent, typ )
		if typ != 1 or self.xdefm_Cool > CurTime() or self.xdefm_Boom then return end self.xdefm_Cool = CurTime() +0.25
		if ent:GetClass() == "xdefm_base" and ent:IsPlayerHolding() then
			local cl = xdefm_GetClass( ent )
			local aa, bb = xdefm_ItemGet( ent )
			if cl == "it_runeice" then
				for k, v in ipairs( { self, ent } ) do
					for i=1, 2 do
						local smo = ents.Create( "env_ar2explosion" ) smo:SetPos( v:WorldSpaceCenter() ) smo:Spawn()
						smo:Activate() smo:Fire( "Explode" ) SafeRemoveEntityDelayed( smo, 0.1 )
					end
					util.ScreenShake( v:WorldSpaceCenter(), 10, 10, 2, 1556 )
					for i=1, 5 do
						local dmg = DamageInfo() dmg:SetDamage( 100 ) dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_BLAST ) )
						dmg:SetDamagePosition( v:WorldSpaceCenter() ) dmg:SetDamageForce( Vector( 0, 0, 1 ) ) dmg:SetAttacker( v:GetFMod_OW() )
						dmg:SetInflictor( v ) util.BlastDamageInfo( dmg, v:WorldSpaceCenter(), 1024 )
					end
					v:EmitSound( "explode_6" )
					v:Remove()
					v.xdefm_Boom = true
				end
				return
			end
			if !istable( bb ) or bb.Type == "Bait" or bb.CantCook then return end
			self:EmitSound( "ambient/fire/mtov_flame2.wav", 70, math.random( 105, 110 ), 0.6, CHAN_ITEM )
			xdefm_CookAdd( ent, 1000, true )
			ent:Ignite( 1 )
			local ef = EffectData() ef:SetOrigin( self:WorldSpaceCenter() ) ef:SetEntity( self ) ef:SetRadius( 1 )
			ef:SetScale( 1 ) ef:SetMagnitude( 1 ) util.Effect( "cball_bounce", ef )
		end
	end
	function ITEM:OnReady( self ) self:GetPhysicsObject():SetMaterial( "glass" ) end
	local Mat = xdefm_Material( "particle/fire" )
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		render.SetMaterial( Mat )
		local siz, col = 48 +math.sin( CurTime()*4 )*4, Color( 255, 64, 64, 128 )
		render.DrawSprite( self:WorldSpaceCenter(), siz, siz, col )

        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +0.1
			if !self.Emit or !IsValid( self.Emit ) then self.Emit = ParticleEmitter( self:WorldSpaceCenter() )
				self:CallOnRemove( "XDEEmitter", function( self ) if self.Emit then self.Emit:Finish() end end )
			else
				local particle = self.Emit:Add( "particles/flamelet"..math.random( 1, 5 ), self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( 2, 8 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( math.Rand( 2, 4 ) )
				particle:SetEndSize( math.Rand( 4, 8 ) )
				particle:SetAirResistance( 128 )
				particle:SetCollide( true )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetBounce( 1 )
				particle:SetGravity( VectorRand():GetNormalized()*4 +Vector( 0, 0, 16 ) )
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_runeice"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_debris/concrete_chunk09a.mdl",
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 5000, PhysSound = "Weapon_StunStick.Melee_HitWorld", Carryable = true }
	function ITEM:OnInit( self )
		self:SetMaterial( "models/XQM//LightLinesGB" )
		self:SetColor( Color( 64, 192, 255 ) )
		self.xdefm_Cool = 0
		self.xdefm_Boom = false
	end
	function ITEM:OnTouch( self, ent, typ )
		if typ != 1 or self.xdefm_Cool > CurTime() or self.xdefm_Boom then return end self.xdefm_Cool = CurTime() +0.25
		if ent:GetClass() == "xdefm_base" and ent:IsPlayerHolding() then
			local cl = xdefm_GetClass( ent )
			local aa, bb = xdefm_ItemGet( ent )
			if cl == "it_runefire" then
				for k, v in ipairs( { self, ent } ) do
					for i=1, 2 do
						local smo = ents.Create( "env_ar2explosion" ) smo:SetPos( v:WorldSpaceCenter() ) smo:Spawn()
						smo:Activate() smo:Fire( "Explode" ) SafeRemoveEntityDelayed( smo, 0.1 )
					end
					util.ScreenShake( v:WorldSpaceCenter(), 10, 10, 2, 1556 )
					for i=1, 5 do
						local dmg = DamageInfo() dmg:SetDamage( 100 ) dmg:SetDamageType( bit.bor( DMG_AIRBOAT, DMG_BLAST ) )
						dmg:SetDamagePosition( v:WorldSpaceCenter() ) dmg:SetDamageForce( Vector( 0, 0, 1 ) ) dmg:SetAttacker( v:GetFMod_OW() )
						dmg:SetInflictor( v ) util.BlastDamageInfo( dmg, v:WorldSpaceCenter(), 1024 )
					end
					v:EmitSound( "explode_6" )
					v:Remove()
					v.xdefm_Boom = true
				end
				return
			end
			if !istable( bb ) or bb.Type == "Bait" or bb.CantCook then return end
			self:EmitSound( "Glass.Strain" )
			xdefm_CookAdd( ent, -1000, true )
			ent:Extinguish()
			ent:RemoveAllDecals()
			local ef = EffectData() ef:SetOrigin( self:WorldSpaceCenter() ) ef:SetEntity( self ) ef:SetRadius( 1 )
			ef:SetScale( 1 ) ef:SetMagnitude( 1 ) util.Effect( "GlassImpact", ef )
		end
	end
	function ITEM:OnReady( self ) self:GetPhysicsObject():SetMaterial( "glass" ) end
	local Mat = xdefm_Material( "particle/fire" )
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		render.SetMaterial( Mat )
		local siz, col = 48 +math.sin( CurTime()*4 )*4, Color( 64, 192, 255, 128 )
		render.DrawSprite( self:WorldSpaceCenter(), siz, siz, col )

        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +0.1
			if !self.Emit or !IsValid( self.Emit ) then self.Emit = ParticleEmitter( self:WorldSpaceCenter() )
				self:CallOnRemove( "XDEEmitter", function( self ) if self.Emit then self.Emit:Finish() end end )
			else
				local particle = self.Emit:Add( "particle/particle_smokegrenade1", self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( 4, 12 ) )
				particle:SetColor( 128, 255, 255 )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( math.Rand( 2, 4 ) )
				particle:SetEndSize( math.Rand( 8, 12 ) )
				particle:SetAirResistance( 128 )
				particle:SetCollide( true )
				particle:SetRoll( math.random( 0, 360 ) )
				particle:SetBounce( 1 )
				particle:SetGravity( VectorRand():GetNormalized()*4 )
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_rainstone"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_foliage/rock_forest01d.mdl",
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 10000, PhysSound = "GlassBottle.ImpactSoft", Carryable = true, TickRate = 0.05 }
	function ITEM:OnInit( self )
		self:SetMaterial( "models/XQM//WoodTexture_1" )
		self:SetColor( Color( 192, 192, 192 ) )
	end
	function ITEM:OnReady( self ) self:GetPhysicsObject():SetMaterial( "wood" ) end
	function ITEM:OnRemove( self ) if self.xdefm_Snd then self.xdefm_Snd:Stop() self.xdefm_Snd = nil end end
	function ITEM:OnThink( self )
		local tr = util.TraceLine( {
			start = self:WorldSpaceCenter(),
			endpos = self:WorldSpaceCenter() +Vector( 0, 0, 128 ),
			filter = self,
			mask = MASK_SOLID_BRUSHONLY,
		} )
		local pos = tr.HitPos +tr.HitNormal*8
		self:SetNWVector( "XDEFM_Rain", pos )
		if !self.xdefm_Snd then
			self.xdefm_Snd = CreateSound( self, "pipe_water_drip" )
			self.xdefm_Snd:Play()
		end
		
		local b1, b2 = pos +Vector( -96, -96, 0 ), pos +Vector( 96, 96, -768 )
		for k, v in ipairs( ents.FindInBox( b1, b2 ) ) do
			if IsValid( v ) and v:GetClass() == "xdefm_hook" and IsValid( v:GetFMod_OW() ) then
				local own = v:GetFMod_OW()
				local wep = own:GetActiveWeapon()
				if IsValid( wep ) and wep:GetClass() == "weapon_xdefm_rod" then
					wep.FMod_Modifies[ "Rain" ] = { Effi = 0.2, Waste = 1, Catch = { true, true, true, true, true } }
				end
			end
		end
	end
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		local tar = self:GetNWVector( "XDEFM_Rain" )
		if !self.xdefm_Go then self.xdefm_Go = tar
		else self.xdefm_Go = LerpVector( 0.1, self.xdefm_Go, tar ) end

        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +0.1
			if !self.Emit or !IsValid( self.Emit ) then self.Emit = ParticleEmitter( self:WorldSpaceCenter() )
				self:CallOnRemove( "XDEEmitter", function( self ) if self.Emit then self.Emit:Finish() end end )
				self:SetRenderBounds( Vector( -128, -128, -128 ), Vector( 128, 128, 128 ) )
			else
				local vel = VectorRand():GetNormalized()*128
				vel = Vector( math.Rand( -vel.x, vel.x ), math.Rand( -vel.y, vel.y ), vel.z/6 )
				local particle = self.Emit:Add( "particle/smokesprites_0008", self.xdefm_Go +vel )
				particle:SetVelocity( VectorRand():GetNormalized()*32 )
				particle:SetColor( 64, 64, 64 )
				particle:SetDieTime( math.Rand( 4, 6 ) )
				particle:SetStartAlpha( 128 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( math.Rand( 32, 64 ) )
				particle:SetEndSize( math.Rand( 32, 64 ) )
				particle:SetAirResistance( 128 )
				particle:SetCollide( true )
				particle:SetRoll( 0 )
				particle:SetBounce( 1 )
				particle:SetAirResistance( 256 )
				particle:SetGravity( -vel/4 )

				for i=1, 4 do
					local vel = VectorRand():GetNormalized()*96
					vel = Vector( math.Rand( -vel.x, vel.x ), math.Rand( -vel.y, vel.y ), vel.z/6 )
					local particle = self.Emit:Add( "effects/bubble", self.xdefm_Go +vel )
					particle:SetColor( 192, 192, 192 )
					particle:SetDieTime( math.Rand( 0.5, 2 ) )
					particle:SetStartAlpha( 0 )
					particle:SetEndAlpha( 255 )
					particle:SetStartSize( 4 )
					particle:SetEndSize( 0 )
					particle:SetStartLength( 8 )
					particle:SetEndLength( 8 )
					particle:SetAirResistance( 128 )
					particle:SetCollide( true )
					particle:SetRoll( math.random( 0, 360 ) )
					particle:SetBounce( 2 )
					particle:SetAirResistance( 256 )
					particle:SetGravity( Vector( 0, 0, -512 ) )
				end
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_wish"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props_phx/misc/smallcannonball.mdl",
	Helper = "#xdefm.d"..it, Rarity = 5, Price = 500000, PhysSound = "Glass.ImpactSoft", Carryable = true }
	function ITEM:OnReady( self )
		self:GetPhysicsObject():SetMaterial( "glass" )
	end
	function ITEM:OnInit( self )
		self:SetMaterial( "models/shiny" )
		self:SetColor( Color( 0, 162, 255, 128 ) )
	end
	local Mat = xdefm_Material( "effects/blueflare1" )
	local Ma2 = xdefm_Material( "particle/particle_ring_wave_addnofog" )
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		local siz, col = 32 +math.sin( CurTime()*2 )*8, Color( 0, 255, 255 )
		render.SetMaterial( Mat ) render.DrawSprite( self:WorldSpaceCenter(), siz, siz, col )
		render.SetMaterial( Ma2 ) render.DrawSprite( self:WorldSpaceCenter(), 16, 16, col )
        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +0.05
			if !self.Emit or !IsValid( self.Emit ) then self.Emit = ParticleEmitter( self:WorldSpaceCenter() )
				self:CallOnRemove( "XDEEmitter", function( self ) if self.Emit then self.Emit:Finish() end end )
			else
				local particle = self.Emit:Add( "particle/particle_glow_03_additive", self:WorldSpaceCenter() +VectorRand():GetNormalized()*math.random( 4, 16 ) )
				particle:SetColor( col.r, col.g, col.b )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 2 )
				particle:SetStartLength( 4 )
				particle:SetEndLength( 4 )
				particle:SetEndSize( 0 )
				particle:SetAirResistance( 128 )
				particle:SetGravity( Vector( 0, 0, 32 ) )
				particle:SetCollide( true )
				particle:SetBounce( 1 )
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )

	if SERVER then
		util.AddNetworkString( "NET_xdefm_Wish" )
		net.Receive( "NET_xdefm_Wish", function( len, ply )
			if !IsValid( ply ) or !ply:Alive() or !ply.xdefm_Profile then return end
			local ent = Entity( math.Round( net.ReadFloat() ) )
			local wish = net.ReadString()
			if !IsValid( ent ) or ent:GetClass() != "xdefm_base" or ent.xdefm_Killed then return end
			local cls = xdefm_GetClass( ent )
			if cls != it then return end
			if !xdefm_FriendAllow( ply, ent:GetFMod_OI() ) and !xdefm_NadAllow( ply, ent ) then
				self:EmitSound( "vo/citadel/br_no.wav", 70, math.random( 150, 160 ), 0.5, CHAN_VOICE )
				return
			end
			if !xdefm.items[ wish ] then
				self:EmitSound( "vo/citadel/br_no.wav", 70, math.random( 150, 160 ), 0.5, CHAN_VOICE )
				return
			end

			if xdefm_ItemGive( ply, wish ) then
				xdefm_BroadEffect( "xdefm_present", { Origin = ent:WorldSpaceCenter() } )
				ent:EmitSound( "vo/citadel/br_laugh01.wav", 70, math.random( 150, 160 ), 0.5, CHAN_VOICE )
				xdefm_BreakEffect( ent, 2 )
				ent.xdefm_Killed = true
				ent:SetMoveType( MOVETYPE_NONE )
				ent:SetNotSolid( true )
				SafeRemoveEntityDelayed( ent, 0.1 )
			end
		end )
	else
		hook.Add( "OnPlayerChat", "xdefm_wish", function( ply, txt )
			if !IsValid( ply ) or !ply:Alive() or ply != LocalPlayer() then return end
			local use = ply:GetUseEntity()
			if IsValid( use ) and use:GetClass() == "xdefm_base" and string.len( txt ) < 64 then
				local cls = xdefm_GetClass( use )
				if cls == it then
					local tx2 = string.lower( string.Replace( txt, " ", "" ) )
					if xdefm.miscs.Names[ tx2 ] then
						net.Start( "NET_xdefm_Wish" )
						net.WriteFloat( use:EntIndex() )
						net.WriteString( xdefm.miscs.Names[ tx2 ] )
						net.SendToServer()
					else
						use:EmitSound( "vo/citadel/br_no.wav", 70, math.random( 150, 160 ), 0.5, CHAN_VOICE )
					end
				end
			end
		end )
	end
end
if true then local it = "it_drift"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props/CS_militia/bottle01.mdl", TickRate = 0.25,
	Helper = "#xdefm.d"..it, Rarity = 2, Price = 200, PhysSound = "GlassBottle.ImpactSoft", Carryable = true, HelperUse = "xdefm.U2" }
	function ITEM:OnInit( self )
		self:SetNWString( "FMod_BWho", "" )
		self:SetNWString( "FMod_BTxt", "" )
		self.xdefm_Avail = true
	end
	function ITEM:OnPlayerDrop( self, own )
		self.xdefm_Avail = true
	end
	function ITEM:OnCaught( self, own )
		local mes, who = xdefm_TakeBottle()
		self.xdefm_Avail = true
		self:SetNWString( "FMod_BWho", mes )
		self:SetNWString( "FMod_BTxt", who )
	end
	function ITEM:OnUse( self, ent )
		if constraint.FindConstraint( self, "Weld" ) or self:IsPlayerHolding() then return true end
		if ent:KeyDown( IN_SPEED ) or ent:GetUseEntity() != self or !self.xdefm_Avail then return true end
		net.Start( "NET_xdefm_Drift" )
		net.WriteFloat( self:EntIndex() )
		net.WriteString( self:GetNWString( "FMod_BTxt" ) )
		net.Send( ent )
		return false
	end
	function ITEM:OnThink( self )
		if !self.xdefm_Avail then return end
		if constraint.FindConstraint( self, "Weld" ) or self:IsPlayerHolding() then return end
		if self:WaterLevel() > 2 and !self.xdefm_Killed then
			self.xdefm_Killed = true
			self:Remove()
			self:EmitSound( "ambient/water/drip"..math.random( 1, 4 )..".wav", 70, math.random( 95, 105 ), 0.6, CHAN_ITEM )
			if self:GetNWString( "FMod_BTxt" ) != "" then
				xdefm_SaveBottle( self:GetNWString( "FMod_BWho" ), self:GetNWString( "FMod_BTxt" ) )
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )

	if SERVER then
		xdefm.miscs.bottles = nil
		util.AddNetworkString( "NET_xdefm_Drift" )

		function xdefm_LoadBottle()
			xdefm.miscs.bottles = {}
			local path = "xdefishmod/bottles.txt"
			if file.Exists( path, "DATA" ) then
				local tbl = file.Read( path, "DATA" )
				if tbl then tbl = util.JSONToTable( tbl )
					if istable( tbl ) then xdefm.miscs.bottles = tbl end
				end
			end
		end

		function xdefm_SaveBottle( mes, who )
			if !xdefm.miscs.bottles then xdefm_LoadBottle() end
			if !isstring( mes ) then mes = "" end
			if !isstring( who ) then who = "" end
			table.insert( xdefm.miscs.bottles, { mes, who } )
			if !file.IsDir( "xdefishmod", "DATA" ) then
				file.CreateDir( "xdefishmod" )
			end
			file.Write( "xdefishmod/bottles.txt", util.TableToJSON( xdefm.miscs.bottles, true ) )
		end
		
		function xdefm_TakeBottle()
			if !xdefm.miscs.bottles then xdefm_LoadBottle() end
			if #xdefm.miscs.bottles <= 0 then return "", "" end
			local id = math.random( #xdefm.miscs.bottles )
			local bot = xdefm.miscs.bottles[ id ]
			if bot then
				local mes = isstring( bot[ 1 ] ) and bot[ 1 ] or ""
				local who = isstring( bot[ 2 ] ) and bot[ 2 ] or ""
				
				table.remove( xdefm.miscs.bottles, id )
				if !file.IsDir( "xdefishmod", "DATA" ) then
					file.CreateDir( "xdefishmod" )
				end
				file.Write( "xdefishmod/bottles.txt", util.TableToJSON( xdefm.miscs.bottles, true ) )
				return mes, who
			end
		end

		net.Receive( "NET_xdefm_Drift", function( len, ply )
			if !IsValid( ply ) or !ply:Alive() or !ply.xdefm_Profile then return end
			local ent = Entity( math.Round( net.ReadFloat() ) )
			local txt = net.ReadString()
			if !IsValid( ent ) or ent:GetClass() != "xdefm_base" or ent.xdefm_Killed then return end
			local cls = xdefm_GetClass( ent )
			if cls != it then return end
			if !xdefm_FriendAllow( ply, ent:GetFMod_OI() ) and !xdefm_NadAllow( ply, ent ) then return end
			ent:SetNWString( "FMod_BWho", ply:Nick() )
			ent:SetNWString( "FMod_BTxt", txt )
			ent:EmitSound( "Weapon_AR2.Empty" )
		end )
	else
		net.Receive( "NET_xdefm_Drift", function()
			if IsValid( xdefm.miscs.Menus[ "Drift" ] ) then return end
			local ent = Entity( math.Round( net.ReadFloat() ) )
			local txt = net.ReadString()
			if !IsValid( ent ) or ent:GetClass() != "xdefm_base" then return end
			local cls = xdefm_GetClass( ent )
			if cls != it then return end
			surface.PlaySound( "physics/glass/glass_impact_soft3.wav" )

			local pan = vgui.Create( "DFrame" )
			xdefm.miscs.Menus.Drift = pan
			pan:SetPos( ScrW()/2 -450/2, ScrH()/2 -100/2 ) pan:SetSize( 450, 150 ) pan:ShowCloseButton( false ) pan:SetAnimationEnabled( false )
			pan:SetVisible( true ) pan:SetScreenLock( true ) pan:SetDraggable( true ) pan:SetTitle( "" ) pan:ParentToHUD() pan:SetAlpha( 255 ) pan:MakePopup()
			pan:MoveTo( ScrW()/2 -450/2, ScrH()/2 -150/2, GetConVar( "xdefmod_animui" ):GetInt() > 0 and 0.2 or 0 )
			pan.S_Value = txt
			pan.E_Entity = ent

			local Zom = xdefm_Material( "vgui/zoom" )
			function pan:Paint( w, h )
				surface.SetDrawColor( xdefm.bck_col ) surface.DrawRect( 0, 0, w, h )
				surface.SetMaterial( Zom ) surface.SetDrawColor( 0, 0, 0, 96 )
				surface.DrawTexturedRectRotated( w/2, h/2, w, h, 0 )
				surface.DrawTexturedRectRotated( w/2, h/2, w, h, 180 )
				surface.SetDrawColor( xdefm.ext_col ) surface.DrawOutlinedRect( 0, 0, w, h, 2 )
				surface.SetDrawColor( xdefm.lin_col ) surface.DrawOutlinedRect( 0, 0, w, h, 1 )
				draw.SimpleTextOutlined( language.GetPhrase( "xdefm.DriftBottle" ), "xdefm_Font1", w/2, 32, Color( 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, xdefm.lin_col )
			end
			if true then -- 关闭按钮
				pan.P_Close = pan:Add( "DButton" )  local pax = pan.P_Close
				pax:SetText( "" ) pax:SetPos( 400, 8 ) pax:SetSize( 32, 32 )
				pax.B_Hover = false  pax:SetTooltip( "#xdefm.Close" )
				function pax:Paint( w, h )
					draw.SimpleTextOutlined( "×", "xdefm_Font4", w/2, h/2, ( pax.B_Hover and Color( 255, 0, 0 ) or Color( 255, 255, 255 ) ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, xdefm.lin_col )
				end function pax:DoClick() pan:Close() end
				function pax:OnCursorEntered() pax.B_Hover = true end
				function pax:OnCursorExited() pax.B_Hover = false end
			end
			if true then -- 文本框
				pan.P_Entry = vgui.Create( "DTextEntry", pan )
				pan.P_Entry:SetSize( 434, 32 ) pan.P_Entry:SetPos( 8, 56 ) pan.P_Entry:SetFont( "xdefm_Font4" )
				pan.P_Entry:SetUpdateOnType( true ) pan.P_Entry:SetMultiline( false )
				pan.P_Entry:SetTextColor( Color( 0, 0, 0 ) )
				pan.P_Entry:SetValue( pan.S_Value )
				function pan.P_Entry:OnValueChange( val )
					local leg = string.len( val )
					if leg < 0 or leg > 100 then
						pan.P_Entry:SetText( string.Left( pan.S_Value, math.min( 100, string.len( pan.S_Value ) ) ) )
						surface.PlaySound( "resource/warning.wav" )
					end
					pan.S_Value = val
				end
			end
			for i=1, 2 do -- 确认按钮
				local but = vgui.Create( "DButton", pan )  but:SetText( "" )
				but:SetSize( 128, 36 ) but:SetPos( 450/2 -128/2 +96*( i == 1 and -1 or 1 ), 100 )
				but:SetIcon( "icon16/"..( i == 1 and "cross" or "tick" )..".png" )
				but.N_Clicked = 0  but.B_Hover = false  but.N_Lerp = 0
				function but:Paint( w, h )
					local col = Color( 100, 100, 100 )
					but.N_Lerp = Lerp( 0.2, but.N_Lerp, but.N_Clicked > SysTime() and -1 or ( but.B_Hover and 1 or 0 ) )
					col = Color( col.r +col.r*0.5*but.N_Lerp, col.g +col.g*0.5*but.N_Lerp, col.b +col.b*0.5*but.N_Lerp )
					surface.SetDrawColor( col ) surface.DrawRect( 0, 0, w, h )
					draw.SimpleTextOutlined( language.GetPhrase( "xdefm."..( i == 2 and "Apply" or "Cancel" ) ), "xdefm_Font5", 36, h/2, Color( 255, 255, 255 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, xdefm.lin_col )
					surface.SetDrawColor( xdefm.lin_col ) surface.DrawOutlinedRect( 0, 0, w, h, 2 )
					surface.SetDrawColor( xdefm.ext_col ) surface.DrawOutlinedRect( 0, 0, w, h, 1 )
				end
				function but:OnCursorEntered() but.B_Hover = true end
				function but:OnCursorExited() but.B_Hover = false end
				function but:DoClick()
					if but.N_Clicked > SysTime() then return end
					but.N_Clicked = SysTime() +0.3
					if i == 2 and IsValid( pan.E_Entity ) then
						net.Start( "NET_xdefm_Drift" )
						net.WriteFloat( pan.E_Entity:EntIndex() )
						net.WriteString( pan.S_Value )
						net.SendToServer()
					end
					pan.P_Close:DoClick()
				end
			end
		end )
	end
end
if true then local it = "it_nukewaste"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props/de_train/barrel.mdl", TickRate = 0.1,
	Helper = "#xdefm.d"..it, Rarity = 1, Price = 200, PhysSound = "Metal_Barrel.ImpactSoft", Carryable = false }
	function ITEM:OnInit( self ) self:NextThink( CurTime() +1 ) end
	function ITEM:OnThink( self )
		if math.random( 1, 2 ) == 1 then
			self:EmitSound( "player/geiger"..math.random( 1, 3 )..".wav", 70, math.random( 115, 120 ), 0.6, CHAN_ITEM )
		end
		for k, v in pairs( ents.FindInSphere( self:WorldSpaceCenter(), 128 ) ) do
			if ( !v:IsPlayer() and !v:IsNPC() ) or v == self or math.random( 1, 8 ) != 1 then continue end
			if ( v:IsPlayer() and !v:Alive() ) or ( v:IsNPC() and v:GetNPCState() == NPC_STATE_DEAD ) then continue end
			local dmg = DamageInfo()
			dmg:SetDamage( 1 )
			dmg:SetAttacker( self:GetFMod_OW() )
			dmg:SetInflictor( self )
			dmg:SetDamageType( DMG_RADIATION )
			dmg:SetDamageForce( ( v:WorldSpaceCenter() -self:WorldSpaceCenter() ):GetNormalized()*128 )
			dmg:SetDamagePosition( v:WorldSpaceCenter() )
			v:TakeDamageInfo( dmg )
		end
	end local Mat = xdefm_Material( "effects/blueflare1" )
	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self then return end
		render.SetMaterial( Mat ) local siz, col = 64 +math.sin( CurTime()*2 )*8, Color( 0, 255, 0, 192 )
		render.DrawSprite( self:WorldSpaceCenter(), siz, siz, col )
		if !self.Emitter then self.Emitter = ParticleEmitter( self:WorldSpaceCenter() )
			self:CallOnRemove( "XDEEmitter", function( self ) if self.Emitter then self.Emitter:Finish() end end )
		end
		if !isnumber( self.xdefm_Ptc ) or self.xdefm_Ptc <= CurTime() then self.xdefm_Ptc = CurTime() +0.01
			local particle = self.Emitter:Add( "sprites/light_glow02_add", self:WorldSpaceCenter() +VectorRand():GetNormalized()*16 )
			particle:SetVelocity( VectorRand():GetNormalized()*128 )
			particle:SetLifeTime( 0 )
			particle:SetDieTime( math.Rand( 1, 2 ) )
			particle:SetStartAlpha( 192 )
			particle:SetEndAlpha( 0 )
			local Size = math.Rand( 4, 6 )
			particle:SetStartSize( Size )
			particle:SetEndSize( 0 )		
			particle:SetRoll( math.random( 0, 360 ) )
			particle:SetRollDelta( math.Rand( -3, 3 ) )
			particle:SetAirResistance( 512 )
			particle:SetGravity( VectorRand():GetNormalized()*128 )
			particle:SetColor( 64, 255, 64 )
			particle:SetCollide( false )
			particle:SetBounce( 0 )
			particle:SetLighting( false )
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_fishfeed"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/grub_nugget_large.mdl", TickRate = 0.05,
	Helper = "#xdefm.d"..it, Rarity = 2, Price = 500, PhysSound = "Flesh.ImpactSoft", Carryable = true }
	function ITEM:OnInit( self )
		self:SetColor( Color( 255, 64, 64 ) )
		self.xdefm_Using = 0
		self:SetNWBool( "FMod_Used", false )
	end
	function ITEM:OnReady( self ) self:GetPhysicsObject():SetMaterial( "flesh" ) end
	function ITEM:OnThink( self )
		local bol = self:GetNWBool( "FMod_Used" )
		if !bol then
			if self:WaterLevel() > 0 then
				self:SetNWBool( "FMod_Used", true )
				local data = EffectData()
				data:SetOrigin( self:WorldSpaceCenter() )
				data:SetScale( 8 ) data:SetFlags( 0 )
				util.Effect( "watersplash", data )
				local tim = math.Rand( 20, 60 )
				for k, v in ipairs( ents.FindInSphere( self:WorldSpaceCenter(), 96 ) ) do
					if IsValid( v ) and v:GetClass() == "xdefm_base" and xdefm_GetClass( v ) == it
					and v:GetNWBool( "FMod_Used" ) and v.xdefm_Using > CurTime() then
						v.xdefm_Using = math.Clamp( v.xdefm_Using +tim, CurTime(), CurTime() +60 )
						return
					end
				end
				self.xdefm_Using = CurTime() +tim
				self:PhysicsDestroy()
				self:SetNotSolid( true )
				self:SetColor( Color( 0, 0, 0, 1 ) )
			end
		else
			if self.xdefm_Using <= CurTime() then
				self:Remove()
			else
				for k, v in ipairs( ents.FindInSphere( self:GetPos() -Vector( 0, 0, 32 ), 96 ) ) do
					if IsValid( v ) and v:GetClass() == "xdefm_hook" and IsValid( v:GetFMod_OW() ) then
						local own = v:GetFMod_OW()
						local wep = own:GetActiveWeapon()
						if IsValid( wep ) and wep:GetClass() == "weapon_xdefm_rod" then
							wep.FMod_Modifies[ "Feed" ] = { Effi = 0.1, Waste = 1.5, Catch = { true, true, true, true, true } }
						end
					end
				end
			end
		end
	end

	function ITEM:OnDraw( self )
		if halo.RenderedEntity() == self or !self:GetNWBool( "FMod_Used" ) then return end
        if ( !isnumber( self.xdefm_Pa1 ) or self.xdefm_Pa1 <= CurTime() ) then self.xdefm_Pa1 = CurTime() +0.01
			if !self.Emit or !IsValid( self.Emit ) then self.Emit = ParticleEmitter( self:WorldSpaceCenter() )
				self:CallOnRemove( "XDEEmitter", function( self ) if self.Emit then self.Emit:Finish() end end )
			else
				local vel = VectorRand():GetNormalized()*math.Rand( 8, 64 )
				vel.z = 0
				local particle = self.Emit:Add( "effects/splash2", self:WorldSpaceCenter() +vel )
				particle:SetVelocity( VectorRand():GetNormalized()*32 +Vector( 0, 0, 48 ) )
				particle:SetColor( 255, 255, 255 )
				particle:SetDieTime( math.Rand( 1, 2 ) )
				particle:SetStartAlpha( 255 )
				particle:SetEndAlpha( 0 )
				particle:SetStartSize( 2 )
				particle:SetStartLength( 4 )
				particle:SetEndLength( 2 )
				particle:SetEndSize( 0 )
				particle:SetGravity( Vector( 0, 0, -128 ) )
				particle:SetCollide( true )
				particle:SetBounce( 1 )
			end
			if !isnumber( self.xdefm_Pa2 ) or self.xdefm_Pa2 <= CurTime() then self.xdefm_Pa2 = CurTime() +math.Rand( 0.75, 1.5 )
				if !self.xdefm_Emi2 or !IsValid( self.xdefm_Emi2 ) then
					self.xdefm_Emi2 = ParticleEmitter( self:WorldSpaceCenter(), true )
					self:CallOnRemove( "XDEEmitter2", function( self ) if self.Emi2 then self.Emi2:Finish() end end )
				end
				if IsValid( self.xdefm_Emi2 ) then
					local particle = self.xdefm_Emi2:Add( "particle/warp_ripple", self:WorldSpaceCenter() )
					particle:SetAngles( Angle( 90, math.random( 0, 360 ), 0 ) )
					particle:SetColor( 255, 255, 255 )
					particle:SetDieTime( 2 )
					particle:SetStartAlpha( 255 )
					particle:SetEndAlpha( 0 )
					particle:SetStartSize( 0 )
					particle:SetEndSize( 72 )
					particle:SetPos( self:WorldSpaceCenter() -self:GetUp()*12 )
					particle:SetThinkFunction( function( particle )
						if IsValid( self ) then particle:SetPos( self:WorldSpaceCenter() ) end
						particle:SetNextThink( CurTime() )
					end ) particle:SetNextThink( CurTime() )
					
					local particle = self.xdefm_Emi2:Add( "effects/splashwake3", self:WorldSpaceCenter() )
					particle:SetAngles( Angle( -90, math.random( 0, 360 ), 0 ) )
					particle:SetColor( 255, 255, 255 )
					particle:SetDieTime( 2 )
					particle:SetStartAlpha( 255 )
					particle:SetEndAlpha( 0 )
					particle:SetStartSize( 0 )
					particle:SetEndSize( 72 )
					particle:SetPos( self:WorldSpaceCenter() -self:GetUp()*12 )
					particle:SetThinkFunction( function( particle )
						if IsValid( self ) then particle:SetPos( self:WorldSpaceCenter() ) end
						particle:SetNextThink( CurTime() )
					end ) particle:SetNextThink( CurTime() )
				end
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_chair1"
	local ITEM = { Name = "#xdefm."..it, Type = "Useless", Model = "models/props/cs_office/sofa_chair.mdl",
	Helper = "#xdefm.d"..it, Rarity = 3, Price = 500, PhysSound = "Wood.ImpactHard", Carryable = false, TickRate = 0.05 }
	ITEM.Constants = { Effi = 0.05, Waste = 1, Catch = { true, true, true, true, true } }

	function xdefm_GetSits( ent )
		if ent.xdefm_Killed then return {} end
		local lis = {}
		local bdx = math.max( math.abs( ent:OBBMins().x ), math.abs( ent:OBBMaxs().x ) )
		local bdy = math.max( math.abs( ent:OBBMins().y ), math.abs( ent:OBBMaxs().y ) )
		for k, v in ipairs( ents.FindInBox( ent:GetPos() +Vector( -bdx, -bdy, ent:OBBMins().z ), ent:GetPos() +Vector( bdx, bdy, ent:OBBMaxs().z ) ) ) do
			if !IsValid( v ) or !v:IsPlayer() or !v:Alive() or v:InVehicle() or v:GetMoveType() == MOVETYPE_NOCLIP then continue end
			local wep = v:GetActiveWeapon()
			if !IsValid( wep ) or wep:GetClass() != "weapon_xdefm_rod" then continue end
			table.insert( lis, v )
		end
		return lis
	end

	function ITEM:OnInit( self )
		self:SetNWBool( "FMod_Effective", false )
		self.xdefm_Modify = self.xdefm_T2.Constants
	end
	function ITEM:OnThink( self )
		local sits = xdefm_GetSits( self )
		local effi = self:GetNWBool( "FMod_Effective" )
		if #sits == 1 then
			if !effi then
				self:SetNWBool( "FMod_Effective", true )
				self:EmitSound( "Snow.StepRight" )
				self:SetColor( Color( 128, 255, 128 ) )
			end
			local ply = sits[ 1 ]
			local wep = ply:GetActiveWeapon()
			wep.FMod_Modifies[ "Chair" ] = self.xdefm_Modify
		else
			if effi then
				self:SetNWBool( "FMod_Effective", false )
				self:EmitSound( "Flesh.Strain" )
				self:SetColor( Color( 255, 255, 255 ) )
			end
		end
	end
	function ITEM:OnReady( self )
		timer.Simple( 0, function()
			if !IsValid( self ) then return end
			local phys = self:GetPhysicsObject()
			if !IsValid( phys ) then return end
			phys:SetMass( 150 )
			phys:Wake()
		end )
	end
	xdefm_ItemRegister( it, ITEM )
end
if true then local it = "it_chair2"
	local ITEM = { Name = "#xdefm."..it, Model = "models/props_junk/garbage_carboard001a.mdl",
	Price = 100, Rarity = 1, PhysSound = "Cardboard.ImpactSoft", Helper = "#xdefm.d"..it }
	ITEM.Constants = { Effi = 0.2, Waste = 1, Catch = { true, true, false, false, false } }
	
	xdefm_ItemBased( "it_chair1", it, ITEM )
end
if true then local it = "it_chair3"
	local ITEM = { Name = "#xdefm."..it, Model = "models/nova/chair_office02.mdl",
	Price = 800, Rarity = 4, PhysSound = "Default.ImpactSoft", Helper = "#xdefm.d"..it }
	ITEM.Constants = { Effi = 0, Waste = 2, Catch = { true, true, true, true, true } }
	
	xdefm_ItemBased( "it_chair1", it, ITEM )
end
if true then local it = "it_chair4"
	local ITEM = { Name = "#xdefm."..it, Model = "models/chairs/armchair.mdl",
	Price = 2000, Rarity = 4, PhysSound = "Flesh.ImpactSoft", Helper = "#xdefm.d"..it }
	ITEM.Constants = { Effi = 0, Waste = 1, Catch = { false, false, false, true, true } }
	
	xdefm_ItemBased( "it_chair1", it, ITEM )
end
if true then local it = "it_chair5"
	local ITEM = { Name = "#xdefm."..it, Model = "models/props_interiors/toilet.mdl",
	Price = 1500, Rarity = 4, PhysSound = "Default.ImpactSoft", Helper = "#xdefm.d"..it }
	ITEM.Constants = { Effi = -99999, Waste = 0, Catch = { true, true, true, true, true } }
	
	xdefm_ItemBased( "it_chair1", it, ITEM )
end
if true then local it = "it_chair6"
	local ITEM = { Name = "#xdefm."..it, Model = "models/props/de_inferno/bench_concrete.mdl",
	Price = 2000, Rarity = 4, PhysSound = "Concrete.ImpactHard", Helper = "#xdefm.d"..it }
	function ITEM:OnThink( self )
		local sits = xdefm_GetSits( self )
		local effi = self:GetNWBool( "FMod_Effective" )
		if #sits > 1 then
			if !effi then
				self:SetNWBool( "FMod_Effective", true )
				self:EmitSound( "Snow.StepRight" )
				self:SetColor( Color( 128, 255, 128 ) )
			end
			for k, ply in ipairs( sits ) do
				local wep = ply:GetActiveWeapon()
				wep.FMod_Modifies[ "Chair" ] = { Effi = 0.05*( #sits-1 ), Waste = 1, Catch = { true, true, true, true, true } }
			end
		else
			if effi then
				self:SetNWBool( "FMod_Effective", false )
				self:EmitSound( "Flesh.Strain" )
				self:SetColor( Color( 255, 255, 255 ) )
			end
		end
	end
	xdefm_ItemBased( "it_chair1", it, ITEM )
end
if true then local it = "it_chair7"
	local ITEM = { Name = "#xdefm."..it, Model = "models/props/de_inferno/bench_wood.mdl",
	Price = 1500, Rarity = 4, PhysSound = "Wood.ImpactHard", Helper = "#xdefm.d"..it }
	function ITEM:OnThink( self )
		local sits = xdefm_GetSits( self )
		local effi = self:GetNWBool( "FMod_Effective" )
		local alone = 0
		for k, v in ipairs( ents.FindInSphere( self:GetPos(), 50/0.01905 ) ) do
			if IsValid( v ) and v:IsPlayer() then
				alone = alone +1
			end
		end
		if #sits == 1 and alone <= 1 then
			if !effi then
				self:SetNWBool( "FMod_Effective", true )
				self:EmitSound( "Snow.StepRight" )
				self:SetColor( Color( 128, 255, 128 ) )
			end
			local ply = sits[ 1 ]
			local wep = ply:GetActiveWeapon()
			wep.FMod_Modifies[ "Chair" ] = { Effi = 0.12, Waste = 1, Catch = { true, true, true, true, true } }
		else
			if effi then
				self:SetNWBool( "FMod_Effective", false )
				self:EmitSound( "Flesh.Strain" )
				self:SetColor( Color( 255, 255, 255 ) )
			end
		end
	end
	xdefm_ItemBased( "it_chair1", it, ITEM )
end
if true then local it = "it_packager"
	local ITEM = { Name = "#xdefm."..it, Type = "Struct", Model = "models/props_lab/miniteleport.mdl", HelperUse = "xdefm.U2", StartSound = "Weapon_PhysCannon.Charge", ExitSound = "Weapon_PhysCannon.Drop"
	, Helper = "#xdefm.d"..it, Rarity = 5, Price = 20000, PhysSound = "EpicMetal.ImpactSoft", SType = 1, Carryable = false, Amount = 1 }
	function ITEM:OnInit( self )
		self.xdefm_NextT = CurTime() +1
		self.xdefm_Charged = false
		self.xdefm_Locked = false
	end
	function ITEM:OnReady( self )
		self:SetTrigger( true ) self:UseTriggerBounds( true, 0 )
		self:SetColor( !self.xdefm_Charged and Color( 255, 155, 155 ) or Color( 155, 255, 255 ) )
	end
	function ITEM:OnInteract( self, ent, typ )
		if typ == 1 then self.xdefm_Locked = true end
		if typ == -1 then self.xdefm_Locked = false
			local cls = xdefm_GetClass( self.xdefm_T3[ 1 ] )
			if !self.xdefm_Charged then
				if cls == "it_plastic2" or cls == "it_pcube" then
					self.xdefm_T3[ 1 ] = "_"
					self:EmitSound( "Weapon_AR2.Reload_Rotate" )
					self.xdefm_Charged = true
					self:SetColor( Color( 155, 255, 255 ) )
					local ef = EffectData() ef:SetOrigin( self:GetPos() ) ef:SetNormal( Vector( 0, 0, 1 ) ) ef:SetRadius( 30 )
					ef:SetScale( 5 ) ef:SetMagnitude( 2 ) util.Effect( "CBall_Bounce", ef )
				elseif cls == "_" then
					self:SetColor( Color( 255, 155, 155 ) )
				end
			end
		end
	end
	function ITEM:OnTouch( self, ent, typ )
		if typ == -1 or self.xdefm_NextT > CurTime() or self.xdefm_Locked then return end
		self.xdefm_NextT = CurTime() +0.25
		if ent:GetClass() == "xdefm_base" and isstring( ent:GetFMod_DT() ) and !ent.xdefm_Killed then
			local cls = xdefm_GetClass( ent )
			local aa, bb = xdefm_ItemGet( ent:GetFMod_DT() )
			if !self.xdefm_Charged then
				if cls == "it_plastic2" or cls == "it_pcube" then
					ent.xdefm_Killed = true  ent:Remove()
					self:EmitSound( "Weapon_AR2.Reload_Rotate" )
					self.xdefm_Charged = true
					self:SetColor( Color( 155, 255, 255 ) )
					local ef = EffectData() ef:SetOrigin( self:GetPos() ) ef:SetNormal( Vector( 0, 0, 1 ) ) ef:SetRadius( 30 )
					ef:SetScale( 5 ) ef:SetMagnitude( 2 ) util.Effect( "CBall_Bounce", ef )
				else self:EmitSound( "Weapon_AR2.Empty" ) end
			else
				if self.xdefm_T3[ 1 ] == "_" then
					ent.xdefm_Killed = true  ent:Remove()
					self:EmitSound( "Weapon_AR2.Reload_Push" )
					self.xdefm_T3[ 1 ] = ent:GetFMod_DT()
					self.xdefm_Charged = false
					self:SetColor( Color( 255, 255, 255 ) )
					local ef = EffectData() ef:SetOrigin( self:GetPos() ) ef:SetNormal( Vector( 0, 0, 1 ) ) ef:SetRadius( 30 )
					ef:SetScale( 5 ) ef:SetMagnitude( 2 ) util.Effect( "CBall_Bounce", ef )
				else self:EmitSound( "Weapon_AR2.Empty" ) end
			end
		end
	end
	xdefm_ItemRegister( it, ITEM )
end
