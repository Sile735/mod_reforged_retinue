// Perk effects that work through the asset manager, applied whenever the assets are recalculated
// (asset_manager.resetToDefaults -> Retinue.update -> follower.onUpdate). Only followers in a slot are updated.
// Values match the base-game followers these perks come from. Perks with their own hooks live in rr/perks/hooks/.
::RR.PerkEffects <- {};

::RR.PerkEffects["follower.rr_pathfinder"] <- function( _f, _assets )
{
	// Travel speed adds up: 5% + 15% + 5%
	local speed = 0.0;
	if (_f.hasPerk("trailblazer")) speed += 0.05;
	if (_f.hasPerk("forced_march")) speed += 0.15;
	if (_f.hasPerk("old_roads")) speed += 0.05;
	if (speed > 0)
	{
		for (local i = 0; i < _assets.m.TerrainTypeSpeedMult.len(); i++)
			_assets.m.TerrainTypeSpeedMult[i] *= 1.0 + speed;
	}

	if (_f.hasPerk("keen_eyes")) _assets.m.VisionRadiusMult = 1.25;
	if (_f.hasPerk("tracker")) _assets.m.IsShowingExtendedFootprints = true;
	// sure_footed and surveyor: rr/compat.nut (follower.scout, follower.cartographer)
	// owl_watch, treasure_hunter, cartographer: rr/hooks/perks_pathfinder.nut
}

// The Marshal (internal ID follower.rr_steward)
::RR.PerkEffects["follower.rr_steward"] <- function( _f, _assets )
{
	// Extra recruits: 1, then 2-4 with Recruiting Drive (the old Recruiter gave 2-4)
	if (_f.hasPerk("word_of_mouth"))
	{
		_assets.m.RosterSizeAdditionalMin += 1;
		_assets.m.RosterSizeAdditionalMax += 1;
	}
	if (_f.hasPerk("recruiting_drive"))
	{
		_assets.m.RosterSizeAdditionalMin += 1;
		_assets.m.RosterSizeAdditionalMax += 3;
	}
	if (_f.hasPerk("good_eye"))
	{
		_assets.m.HiringCostMult *= 0.9;
		_assets.m.TryoutPriceMult *= 0.5;
	}
	if (_f.hasPerk("tight_purse")) _assets.m.DailyWageMult *= 0.85;
	if (_f.hasPerk("big_game")) _assets.m.ChampionChanceAdditional = 3;
	// loyal_coin and bounty_board: rr/compat.nut (follower.paymaster, follower.bounty_hunter)
	// word_gets_around, eye_for_talent, freed_captives: rr/hooks/perks_marshal.nut
}

::RR.PerkEffects["follower.rr_armorer"] <- function( _f, _assets )
{
	if (_f.hasPerk("hammer_and_anvil")) _assets.m.RepairSpeedMult *= 1.33;
	if (_f.hasPerk("mending_the_fallen")) _assets.m.IsBlacksmithed = true;
	if (_f.hasPerk("field_salvage")) _assets.m.IsRecoveringArmor = true;
	if (_f.hasPerk("arrow_gathering")) _assets.m.IsRecoveringAmmo = true;
	if (_f.hasPerk("spare_parts")) _assets.m.ArmorPartsPerArmor *= 0.8;
	// hardened_steel, fair_appraisal, net_mender: rr/hooks/perks_armorer.nut
	// Twice the base game's Quartermaster, as in Better Cart and Quartermaster (integrated into this mod)
	if (_f.hasPerk("packed_stores"))
	{
		_assets.m.MedicineMaxAdditional += 100;
		_assets.m.ArmorPartsMaxAdditional += 100;
	}
	if (_f.hasPerk("ammo_wagon")) _assets.m.AmmoMaxAdditional += 200;
}

::RR.PerkEffects["follower.rr_herald"] <- function( _f, _assets )
{
	// Renown adds up: 5% + 10%
	local renown = 0.0;
	if (_f.hasPerk("songs_of_valor")) renown += 0.05;
	if (_f.hasPerk("famed_company")) renown += 0.10;
	if (renown > 0) _assets.m.BusinessReputationRate *= 1.0 + renown;

	if (_f.hasPerk("loose_tongues")) _assets.m.IsNonFlavorRumorsOnly = true;
	if (_f.hasPerk("town_crier")) _assets.m.ContractPaymentMult *= 1.10;
	if (_f.hasPerk("diplomat"))
	{
		_assets.m.RelationDecayGoodMult = 0.85;
		_assets.m.RelationDecayBadMult = 1.15;
	}
	// informants: rr/compat.nut (follower.agent)
	// town_crier (daily crowns), battle_songs, loose_tongues (map marks), dangerous_work, right_of_way, courier:
	// rr/hooks/perks_herald.nut
}

::RR.PerkEffects["follower.rr_fence"] <- function( _f, _assets )
{
	if (_f.hasPerk("caravan_watch")) _assets.m.IsBrigand = true;
	if (_f.hasPerk("smugglers_routes")) _assets.m.BuyPriceTradeMult *= 0.9;
	if (_f.hasPerk("haggler")) _assets.m.SellPriceMult *= 1.1;
	// Beasts roll their trophies a second time (the base game's Beast Hunters origin has 50)
	if (_f.hasPerk("efficient_harvesting")) _assets.m.ExtraLootChance += 33;
	// market_contacts, thrifty_hands, snake_oil: rr/compat.nut (follower.trader, follower.alchemist)
	// bulk_deals, strong_stomachs, mobile_shop: rr/hooks/perks_fence.nut
}

::RR.PerkEffects["follower.rr_warden"] <- function( _f, _assets )
{
	if (_f.hasPerk("hearty_meals")) _assets.m.FoodAdditionalDays = 2;
	if (_f.hasPerk("field_dressing")) _assets.m.HitpointsPerHourMult = 1.33;
	if (_f.hasPerk("not_today")) _assets.m.IsSurvivalGuaranteed = true;
	if (_f.hasPerk("idle_hands")) _assets.m.IsDisciplined = true;
	// field_rations, chirurgeon and drillmaster: rr/compat.nut (follower.cook, follower.surgeon, follower.drill_sergeant)
	// field_rations (sickness), bandage_kits, grief_counsel, camp_kitchen: rr/hooks/perks_warden.nut
}
