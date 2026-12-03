// Where each perk sits on the follower screen's perk tree, and its icon (gfx/ui/icons/<Icon>.png).
// Positions are the centre of the perk circle in a 700 x 600 field (the perk area of the screen).
// The follower's portrait fills the right of that field; its face sits around x 430-620, y 40-200, so no perk,
// line or label goes there. The perk points box sits bottom left (below x 170, y 480). The base ability always
// sits at the same spot (260, 230).
::RR.Layouts <- {
	["follower.rr_pathfinder"] = {
		trailblazer = { X = 260, Y = 230, Icon = "initiative" },
		forced_march = { X = 380, Y = 150, Icon = "action_points" },
		old_roads = { X = 330, Y = 360, Icon = "papers" },
		sure_footed = { X = 180, Y = 420, Icon = "sturdiness" },
		keen_eyes = { X = 90, Y = 140, Icon = "vision" },
		owl_watch = { X = 240, Y = 60, Icon = "camp" },
		tracker = { X = 90, Y = 300, Icon = "tracking" },
		surveyor = { X = 470, Y = 420, Icon = "money" },
		treasure_hunter = { X = 620, Y = 520, Icon = "bag" },
		cartographer = { X = 620, Y = 330, Icon = "scroll_02" }
	},
	["follower.rr_steward"] = {
		word_of_mouth = { X = 260, Y = 230, Icon = "asset_brothers" },
		recruiting_drive = { X = 380, Y = 150, Icon = "plus" },
		signing_bonus = { X = 330, Y = 360, Icon = "mood_07" },
		good_eye = { X = 90, Y = 140, Icon = "hitchance" },
		eye_for_talent = { X = 240, Y = 60, Icon = "talent_3" },
		tight_purse = { X = 90, Y = 300, Icon = "asset_daily_money" },
		loyal_coin = { X = 180, Y = 420, Icon = "money2" },
		bounty_board = { X = 470, Y = 420, Icon = "miniboss" },
		big_game = { X = 620, Y = 520, Icon = "kills" },
		freed_captives = { X = 620, Y = 330, Icon = "mood_02" }
	},
	["follower.rr_armorer"] = {
		hammer_and_anvil = { X = 260, Y = 230, Icon = "repair_item" },
		mending_the_fallen = { X = 380, Y = 150, Icon = "armor_body" },
		spare_parts = { X = 330, Y = 360, Icon = "asset_supplies" },
		field_salvage = { X = 90, Y = 140, Icon = "armor_damage" },
		salvagers_eye = { X = 240, Y = 60, Icon = "armor_head" },
		packed_stores = { X = 90, Y = 300, Icon = "asset_medicine" },
		ammo_wagon = { X = 180, Y = 420, Icon = "asset_ammo" },
		arrow_gathering = { X = 470, Y = 420, Icon = "ammo" },
		fair_appraisal = { X = 620, Y = 520, Icon = "money" },
		net_mender = { X = 620, Y = 330, Icon = "ui/items/tools/throwing_net_02_70x70.png" }
	},
	["follower.rr_herald"] = {
		songs_of_valor = { X = 260, Y = 230, Icon = "asset_business_reputation" },
		famed_company = { X = 380, Y = 150, Icon = "ambition" },
		battle_songs = { X = 240, Y = 60, Icon = "bravery" },
		town_crier = { X = 330, Y = 360, Icon = "contract_scroll" },
		diplomat = { X = 90, Y = 140, Icon = "asset_moral_reputation" },
		courier = { X = 90, Y = 300, Icon = "scroll_02" },
		dangerous_work = { X = 180, Y = 420, Icon = "difficulty_hard" },
		right_of_way = { X = 330, Y = 520, Icon = "action_points" },
		loose_tongues = { X = 470, Y = 420, Icon = "papers" },
		informants = { X = 620, Y = 520, Icon = "icon_contract_swords" }
	},
	["follower.rr_fence"] = {
		market_contacts = { X = 260, Y = 230, Icon = "bag" },
		bulk_deals = { X = 380, Y = 150, Icon = "plus" },
		smugglers_routes = { X = 330, Y = 360, Icon = "asset_daily_money" },
		thrifty_hands = { X = 90, Y = 300, Icon = "skills" },
		snake_oil = { X = 90, Y = 140, Icon = "special" },
		strong_stomachs = { X = 240, Y = 60, Icon = "sturdiness" },
		haggler = { X = 180, Y = 420, Icon = "money2" },
		efficient_harvesting = { X = 470, Y = 420, Icon = "kills" },
		mobile_shop = { X = 620, Y = 330, Icon = "campfire" },
		caravan_watch = { X = 620, Y = 520, Icon = "vision" }
	},
	["follower.rr_warden"] = {
		hearty_meals = { X = 260, Y = 230, Icon = "asset_food" },
		field_rations = { X = 380, Y = 150, Icon = "asset_daily_food" },
		camp_kitchen = { X = 330, Y = 360, Icon = "campfire" },
		field_dressing = { X = 90, Y = 300, Icon = "health" },
		bandage_kits = { X = 180, Y = 420, Icon = "asset_medicine" },
		chirurgeon = { X = 90, Y = 140, Icon = "days_wounded" },
		not_today = { X = 240, Y = 60, Icon = "obituary" },
		drillmaster = { X = 620, Y = 330, Icon = "xp_received" },
		idle_hands = { X = 470, Y = 420, Icon = "morale" },
		grief_counsel = { X = 620, Y = 520, Icon = "mood_04" }
	}
};
