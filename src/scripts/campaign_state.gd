class_name CampaignState
extends RefCounted

const CampaignDefaults = preload("res://data/campaign_defaults.gd")

var money: int
var supplies: int
var spare_parts: int
var world_day: int


func _init(
	initial_money: int,
	initial_supplies: int,
	initial_spare_parts: int,
	initial_world_day: int
) -> void:
	money = initial_money
	supplies = initial_supplies
	spare_parts = initial_spare_parts
	world_day = initial_world_day


static func create_prototype() -> CampaignState:
	return CampaignState.new(
		CampaignDefaults.PROTOTYPE_PLACEHOLDER_STARTING_MONEY,
		CampaignDefaults.PROTOTYPE_PLACEHOLDER_STARTING_SUPPLIES,
		CampaignDefaults.PROTOTYPE_PLACEHOLDER_STARTING_SPARE_PARTS,
		CampaignDefaults.PROTOTYPE_PLACEHOLDER_STARTING_WORLD_DAY
	)
