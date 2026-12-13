extends Control

const GameModels = preload("res://scripts/game_models.gd")
const PrototypeRosterData = preload("res://data/prototype_roster.gd")

@onready var content_label: Label = $Content/ContentLabel
@onready var campaign_status_label: Label = $VBoxContainer/CampaignStatusLabel
@onready var trade_panel: VBoxContainer = $Content/TradePanel
@onready var missions_container: VBoxContainer = $Content/TradePanel/MissionsContainer
@onready var market_item_option: OptionButton = $Content/TradePanel/MarketItemOption
@onready var market_quantity: SpinBox = $Content/TradePanel/MarketQuantity
@onready var purchase_button: Button = $Content/TradePanel/PurchaseButton
@onready var trade_message_label: Label = $Content/TradePanel/TradeMessageLabel
@onready var ledger_label: Label = $Content/TradePanel/LedgerLabel

var _campaign_state: CampaignState
var _csv_database: CsvDatabase
var _prototype_roster: PrototypeRosterData
var _mission_system: MissionSystem
var _economy_system: EconomySystem
var _roster_validation_errors: Array[String] = []
var _district_names: Dictionary = {}


func _ready() -> void:
	_csv_database = CsvDatabase.new()
	if not _csv_database.load_all():
		push_error("Die CSV-Datenbank konnte nicht geladen werden.")
		return

	_campaign_state = CampaignState.create_prototype(_csv_database)
	if _campaign_state == null:
		push_error("Der Kampagnenzustand konnte nicht geladen werden.")
		return

	_prototype_roster = PrototypeRosterData.create_prototype(_csv_database)
	if _prototype_roster == null:
		push_error("Die Prototypbesatzung konnte nicht geladen werden.")
		return
	_roster_validation_errors = PrototypeRosterData.validate(_prototype_roster)
	if not _roster_validation_errors.is_empty():
		push_error("Ungültige Prototyp-Besatzung: " + str(_roster_validation_errors))

	_mission_system = MissionSystem.new(_csv_database)
	_economy_system = EconomySystem.new(_csv_database)
	_load_district_names()
	_refresh_campaign_status()
	content_label.text = "Willkommen bei The Trade Guild"


func show_view(view_name: String) -> void:
	trade_panel.visible = false
	content_label.text = view_name


func _refresh_campaign_status() -> void:
	var season_names := {
		"spring": "Frühling",
		"summer": "Sommer",
		"autumn": "Herbst",
		"winter": "Winter"
	}
	var season_name: String = season_names.get(
		_campaign_state.world_season, _campaign_state.world_season
	)
	campaign_status_label.text = (
		"Geld: %d Gold\nVorräte: %d\nErsatzteile: %d\nWeltzeit: %d. Tag des %s, Jahr %d"
		% [
			_campaign_state.money,
			_campaign_state.supplies,
			_campaign_state.spare_parts,
			_campaign_state.world_day,
			season_name,
			_campaign_state.world_year
		]
	)


func _load_district_names() -> void:
	var rows := _csv_database.get_confirmed("districts")
	var buttons: Dictionary = {
		"trade": $VBoxContainer/TradeDistrictButton,
		"mercenary": $VBoxContainer/MercenaryDistrictButton,
		"wagon_builder": $VBoxContainer/WagonBuilderButton
	}
	var seen: Dictionary = {}
	for row in rows:
		var view_key: String = row.get("view_key", "")
		if not buttons.has(view_key) or seen.has(view_key) or row.get("name_de", "").is_empty():
			push_error("Ungültiger Stadtdistrikt im CSV-Katalog: " + str(row.get("id", "")))
			return
		var district_button := buttons[view_key] as Button
		district_button.text = _csv_database.get_display_name(row)
		_district_names[view_key] = district_button.text
		seen[view_key] = true

	if seen.size() != buttons.size():
		push_error("Der Distriktkatalog muss genau die drei Prototypdistrikte enthalten.")


func _on_trade_district_button_pressed() -> void:
	show_view(_district_names.get("trade", ""))
	trade_panel.visible = true
	trade_message_label.text = ""
	_refresh_trade_view()


func _on_mercenary_district_button_pressed() -> void:
	show_view(_district_names.get("mercenary", ""))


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


func _refresh_trade_view() -> void:
	_clear_children(missions_container)
	for offer in _mission_system.get_offers():
		var mission_id: String = offer["id"]
		var reward := int(offer["reward_total"])
		var advance_percent := _campaign_state.mission_advance_percent
		var advance := int(reward * advance_percent / 100.0)
		var cargo_name: String = _economy_system.get_item_name(offer["cargo_item_id"])
		var description := "%s\nFracht: %s\nBelohnung: %d Gold (Anzahlung: %d Gold)" % [
			_csv_database.get_display_name(offer),
			cargo_name,
			reward,
			advance
		]
		if not offer.get("notes", "").is_empty():
			description += "\n" + offer["notes"]

		var mission_label := Label.new()
		mission_label.text = description
		missions_container.add_child(mission_label)

		var accept_button := Button.new()
		accept_button.text = "Mission annehmen"
		accept_button.disabled = _campaign_state.accepted_missions.has(mission_id)
		accept_button.pressed.connect(_on_accept_mission_pressed.bind(mission_id))
		missions_container.add_child(accept_button)

	market_item_option.clear()
	for item in _economy_system.get_purchasable_items():
		var item_index := market_item_option.item_count
		var placeholder_label := (
			" [Platzhalter]" if _csv_database.is_field_placeholder(item, "value") else ""
		)
		market_item_option.add_item(
			"%s — %s Gold%s"
			% [_csv_database.get_display_name(item), item["value"], placeholder_label]
		)
		market_item_option.set_item_metadata(item_index, item["id"])
	purchase_button.disabled = market_item_option.item_count == 0
	if market_item_option.item_count > 0:
		market_item_option.select(0)
	_refresh_money_ledger()


func _on_accept_mission_pressed(mission_id: String) -> void:
	var result: Dictionary = _mission_system.accept_offer(
		mission_id, _campaign_state, _get_mage_abilities()
	)
	if not result["ok"]:
		trade_message_label.text = result["error"]
		return

	trade_message_label.text = "Mission angenommen. Anzahlung: %d Gold." % result["deposit"]
	_refresh_campaign_status()
	_refresh_trade_view()


func _on_purchase_button_pressed() -> void:
	var selected_index := market_item_option.selected
	if selected_index < 0:
		trade_message_label.text = "Bitte einen Gegenstand auswählen."
		return

	var item_id: String = str(market_item_option.get_item_metadata(selected_index))
	var result: Dictionary = _economy_system.purchase(
		item_id, int(market_quantity.value), _campaign_state
	)
	if not result["ok"]:
		trade_message_label.text = result["error"]
		return

	trade_message_label.text = "Kauf abgeschlossen: %d Gold." % result["total_price"]
	_refresh_campaign_status()
	_refresh_trade_view()


func _get_mage_abilities() -> Array[String]:
	for companion_resource in _prototype_roster.crew:
		var companion := companion_resource as GameModels.CompanionDefinition
		if companion.role == GameModels.CompanionRole.MAGE:
			return companion.abilities
	return []


func _refresh_money_ledger() -> void:
	var lines := PackedStringArray()
	for entry in _campaign_state.money_ledger:
		var delta: int = entry["delta"]
		var sign := "+" if delta >= 0 else ""
		lines.append(
			"%s: %s%d Gold (Kontostand: %d)"
			% [entry["description"], sign, delta, entry["balance"]]
		)
	ledger_label.text = "\n".join(lines)


func _clear_children(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
