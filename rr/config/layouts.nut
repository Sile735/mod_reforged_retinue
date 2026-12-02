// Where each perk sits on the follower screen's perk tree, and its icon (gfx/ui/icons/<Icon>.png).
// Positions are the centre of the perk circle in a 700 x 600 field (the perk area of the screen).
// The follower's portrait fills the right of that field; its face sits around x 430-620, y 40-200, so no perk,
// line or label goes there. The base ability always sits at the same spot (260, 230).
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
		treasure_hunter = { X = 620, Y = 520, Icon = "bag" }
	},
	["follower.rr_steward"] = {
		word_of_mouth = { X = 260, Y = 230, Icon = "asset_brothers" },
		recruiting_drive = { X = 380, Y = 150, Icon = "plus" },
		signing_bonus = { X = 330, Y = 360, Icon = "mood_01" },
		good_eye = { X = 90, Y = 140, Icon = "hitchance" },
		eye_for_talent = { X = 240, Y = 60, Icon = "talent_3" },
		tight_purse = { X = 90, Y = 300, Icon = "asset_daily_money" },
		loyal_coin = { X = 180, Y = 420, Icon = "money2" },
		bounty_board = { X = 470, Y = 420, Icon = "miniboss" },
		big_game = { X = 620, Y = 520, Icon = "kills" }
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
		fair_appraisal = { X = 620, Y = 520, Icon = "money" }
	},
	["follower.rr_herald"] = {
		songs_of_valor = { X = 260, Y = 230, Icon = "asset_business_reputation" },
		famed_company = { X = 380, Y = 150, Icon = "ambition" },
		sung_deeds = { X = 240, Y = 60, Icon = "scroll_01" },
		town_crier = { X = 330, Y = 360, Icon = "contract_scroll" },
		silver_tongue = { X = 90, Y = 300, Icon = "relations" },
		diplomat = { X = 90, Y = 140, Icon = "asset_moral_reputation" },
		letters_of_introduction = { X = 180, Y = 420, Icon = "scroll_02" },
		loose_tongues = { X = 470, Y = 420, Icon = "papers" },
		informants = { X = 620, Y = 520, Icon = "icon_contract_swords" }
	},
	["follower.rr_fence"] = {
		market_contacts = { X = 260, Y = 230, Icon = "bag" },
		bulk_deals = { X = 380, Y = 150, Icon = "plus" },
		smugglers_routes = { X = 330, Y = 360, Icon = "asset_daily_money" },
		thrifty_hands = { X = 90, Y = 140, Icon = "skills" },
		snake_oil = { X = 240, Y = 60, Icon = "special" },
		haggler = { X = 90, Y = 300, Icon = "money2" },
		caravan_watch = { X = 470, Y = 420, Icon = "vision" },
		no_questions_asked = { X = 620, Y = 360, Icon = "money" },
		quiet_word = { X = 620, Y = 520, Icon = "relations" }
	},
	["follower.rr_warden"] = {
		hearty_meals = { X = 260, Y = 230, Icon = "asset_food" },
		field_rations = { X = 380, Y = 150, Icon = "asset_daily_food" },
		field_dressing = { X = 90, Y = 300, Icon = "health" },
		bandage_kits = { X = 180, Y = 420, Icon = "asset_medicine" },
		chirurgeon = { X = 90, Y = 140, Icon = "days_wounded" },
		not_today = { X = 240, Y = 60, Icon = "obituary" },
		drillmaster = { X = 330, Y = 360, Icon = "xp_received" },
		idle_hands = { X = 470, Y = 420, Icon = "morale" },
		grief_counsel = { X = 620, Y = 520, Icon = "mood_04" }
	}
};
