class_name CampaignState
extends RefCounted

const CampaignDefaults = preload("res://data/campaign_defaults.gd")

var money: int
var supplies: int
var spare_parts: int
var world_day: int
var world_year: int
var world_season: String
var days_per_season: int
var seasons_per_year: int
var mission_advance_percent: int
var inventory: Dictionary = {}
var active_missions: Array[Dictionary] = []
var accepted_missions: Dictionary = {}
var money_ledger: Array[Dictionary] = []


func _init(
	initial_money: int,
	initial_supplies: int,
	initial_spare_parts: int,
	initial_world_day: int,
	initial_world_year: int = 923,
	initial_world_season: String = "spring",
	initial_days_per_season: int = 20,
	initial_seasons_per_year: int = 4,
	initial_mission_advance_percent: int = 50
) -> void:
	money = initial_money
	supplies = initial_supplies
	spare_parts = initial_spare_parts
	world_day = initial_world_day
	world_year = initial_world_year
	world_season = initial_world_season
	days_per_season = initial_days_per_season
	seasons_per_year = initial_seasons_per_year
	mission_advance_percent = initial_mission_advance_percent


static func create_prototype(database: CsvDatabase = null) -> CampaignState:
	var active_database := database
	if active_database == null:
		active_database = CsvDatabase.new()
		if not active_database.load_all():
			return null
	elif not active_database.is_loaded():
		push_error("Die CSV-Datenbank muss vor dem Kampagnenstart geladen sein.")
		return null

	var rules := CampaignDefaults.load_prototype_rules(active_database)
	if rules.is_empty():
		return null

	var state := CampaignState.new(
		int(rules["starting_money"]),
		int(rules["starting_supplies"]),
		int(rules["starting_spare_parts"]),
		int(rules["starting_day"]),
		int(rules["starting_year"]),
		str(rules["starting_season"]),
		int(rules["days_per_season"]),
		int(rules["seasons_per_year"]),
		int(rules["mission_advance_percent"])
	)
	state.money_ledger.append(
		{
			"kind": "campaign_start",
			"description": "Kampagnenstart",
			"delta": state.money,
			"balance": state.money
		}
	)
	return state


func record_money_change(kind: String, description: String, delta: int) -> bool:
	if money + delta < 0:
		return false

	money += delta
	money_ledger.append(
		{
			"kind": kind,
			"description": description,
			"delta": delta,
			"balance": money
		}
	)
	return true


func advance_world_day() -> bool:
	var seasons := ["spring", "summer", "autumn", "winter"]
	var current_season_index: int = seasons.find(world_season)
	if (
		current_season_index < 0
		or days_per_season < 1
		or world_day < 1
		or world_day > days_per_season
	):
		push_error("Der Kampagnenkalender enthält einen ungültigen Tag oder eine ungültige Jahreszeit.")
		return false

	if world_day < days_per_season:
		world_day += 1
		return true

	world_day = 1
	if current_season_index == seasons.size() - 1:
		world_season = seasons[0]
		world_year += 1
	else:
		world_season = seasons[current_season_index + 1]
	return true
