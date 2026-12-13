extends Control

const GameModels = preload("res://scripts/game_models.gd")
const PrototypeRosterData = preload("res://data/prototype_roster.gd")

@onready var content_label: Label = $Content/ContentLabel
@onready var campaign_status_label: Label = $VBoxContainer/CampaignStatusLabel

var _campaign_state: CampaignState
var _prototype_roster: PrototypeRosterData
var _roster_validation_errors: Array[String] = []


func _ready() -> void:
	_campaign_state = CampaignState.create_prototype()
	_prototype_roster = PrototypeRosterData.create_prototype()
	_roster_validation_errors = PrototypeRosterData.validate(_prototype_roster)
	if not _roster_validation_errors.is_empty():
		push_error("Ungültige Prototyp-Besatzung: " + str(_roster_validation_errors))
	_refresh_campaign_status()
	content_label.text = "Willkommen bei The Trade Guild"


func show_view(view_name: String) -> void:
	content_label.text = view_name


func _refresh_campaign_status() -> void:
	campaign_status_label.text = "Startwerte: Prototyp-Platzhalter\nGeld: %d\nVorräte: %d\nErsatzteile: %d\nWeltzeit: Tag %d" % [
		_campaign_state.money,
		_campaign_state.supplies,
		_campaign_state.spare_parts,
		_campaign_state.world_day
	]


func _on_trade_district_button_pressed() -> void:
	show_view("Handelsdistrikt")


func _on_mercenary_district_button_pressed() -> void:
	show_view("Söldnerdistrikt")


func _on_wagon_builder_button_pressed() -> void:
	if not _roster_validation_errors.is_empty():
		var error_text := "Ungültige Wagenkonfiguration:"
		for validation_error in _roster_validation_errors:
			error_text += "\n- " + validation_error
		show_view(error_text)
		return

	var vehicle_definition := _prototype_roster.vehicle as GameModels.VehicleDefinition
	var overview := "Wagen: " + vehicle_definition.display_name + "\nBesatzung:"
	for companion_resource in _prototype_roster.crew:
		var companion := companion_resource as GameModels.CompanionDefinition
		var role_name := "Unbekannte Rolle"
		match companion.role:
			GameModels.CompanionRole.DRIVER:
				role_name = "Wagenlenker"
			GameModels.CompanionRole.MAGE:
				role_name = "Magier"
			GameModels.CompanionRole.GUARD:
				role_name = "Wache"
		overview += "\n- %s: %s" % [role_name, companion.display_name]

	overview += "\nPferde:"
	for horse_resource in _prototype_roster.horses:
		var horse := horse_resource as GameModels.HorseDefinition
		overview += "\n- " + horse.display_name
	show_view(overview)
