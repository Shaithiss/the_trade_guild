extends Control

const GameModels = preload("res://scripts/game_models.gd")
const PrototypeRosterData = preload("res://data/prototype_roster.gd")
const TravelSystemScript = preload("res://scripts/travel_system.gd")

@onready var content_label: Label = $Content/ContentLabel
@onready var campaign_status_label: Label = $VBoxContainer/CampaignStatusLabel
@onready var branch_panel: VBoxContainer = $Content/BranchPanel
@onready var city_hotspots: Control = $CityHotspots
@onready var trade_panel: VBoxContainer = $Content/TradePanel
@onready var missions_container: VBoxContainer = $Content/TradePanel/MissionsContainer
@onready var market_item_option: OptionButton = $Content/TradePanel/MarketItemOption
@onready var market_quantity: SpinBox = $Content/TradePanel/MarketQuantity
@onready var purchase_button: Button = $Content/TradePanel/PurchaseButton
@onready var trade_message_label: Label = $Content/TradePanel/TradeMessageLabel
@onready var ledger_label: Label = $Content/TradePanel/LedgerLabel
@onready var travel_panel: VBoxContainer = $Content/TravelPanel
@onready var route_label: Label = $Content/TravelPanel/RouteLabel
@onready var start_travel_button: Button = $Content/TravelPanel/StartTravelButton
@onready var pause_travel_button: Button = $Content/TravelPanel/PauseTravelButton
@onready var advance_travel_day_button: Button = $Content/TravelPanel/AdvanceTravelDayButton
@onready var travel_status_label: Label = $Content/TravelPanel/TravelStatusLabel
@onready var travel_event_label: Label = $Content/TravelPanel/TravelEventLabel
@onready var resolve_travel_event_button: Button = $Content/TravelPanel/ResolveTravelEventButton

var _campaign_state: CampaignState
var _csv_database: CsvDatabase
var _prototype_roster: PrototypeRosterData
var _mission_system: MissionSystem
var _economy_system: EconomySystem
var _travel_system: TravelSystem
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
	_travel_system = TravelSystemScript.new(_csv_database, _campaign_state)
	_travel_system.state_changed.connect(_refresh_travel_view)
	_travel_system.event_triggered.connect(_on_travel_event_triggered)
	_load_district_names()
	_refresh_campaign_status()
	_refresh_travel_view()
	content_label.text = "Willkommen bei The Trade Guild"


func show_view(view_name: String) -> void:
	branch_panel.visible = false
	trade_panel.visible = false
	travel_panel.visible = false
	city_hotspots.visible = false
	content_label.text = view_name


func _on_city_overview_button_pressed() -> void:
	show_view("Willkommen bei The Trade Guild")
	city_hotspots.visible = true


func _on_branch_office_button_pressed() -> void:
	show_view("Zweigstelle")
	branch_panel.visible = true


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


func _on_route_planning_button_pressed() -> void:
	show_view("")
	travel_panel.visible = true
	_refresh_travel_view()


func _on_plan_route_button_pressed() -> void:
	_refresh_travel_view()


func _on_start_travel_button_pressed() -> void:
	var result: Dictionary = _travel_system.start_route(
		_travel_system.get_start_region_id(),
		_travel_system.get_destination_region_id()
	)
	if not result["ok"]:
		travel_status_label.text = result["error"]
		return
	travel_status_label.text = "Reise gestartet. Die Zeit schreitet tageweise fort."
	_refresh_travel_view()


func _on_pause_travel_button_pressed() -> void:
	var status := _travel_system.get_status()
	if not status["is_traveling"]:
		return
	if not _travel_system.set_paused(not status["is_paused"]):
		return
	_refresh_travel_view()


func _on_advance_travel_day_button_pressed() -> void:
	var result: Dictionary = _travel_system.advance_day()
	if not result["ok"]:
		travel_status_label.text = result["error"]
		return
	_refresh_campaign_status()
	if result["completed"]:
		travel_status_label.text = "Ziel erreicht: " + _travel_system.get_region_name(
			result["current_region_id"]
		)


func _on_travel_event_triggered(event: Dictionary) -> void:
	var detail := str(event.get("name_de", "Reiseereignis"))
	if _csv_database.is_field_placeholder(event, "effect"):
		detail += "\nAuswirkung noch nicht festgelegt."
	travel_event_label.text = detail
	resolve_travel_event_button.visible = true


func _on_resolve_travel_event_button_pressed() -> void:
	if not _travel_system.acknowledge_event():
		return
	resolve_travel_event_button.visible = false
	travel_event_label.text = ""
	travel_status_label.text = "Ereignis bestätigt. Die Reise bleibt pausiert."


func _refresh_travel_view() -> void:
	if _travel_system == null:
		return
	var status := _travel_system.get_status()
	var route: Array[String] = status["route"]
	if route.is_empty():
		route = _travel_system.find_route(
			_travel_system.get_start_region_id(),
			_travel_system.get_destination_region_id()
		)

	if route.is_empty():
		route_label.text = "Keine gültige Route in den CSV-Daten gefunden."
		start_travel_button.disabled = true
	else:
		var route_names := PackedStringArray()
		for region_id in route:
			route_names.append(_travel_system.get_region_name(region_id))
		var route_days := _travel_system.get_planned_total_days(
			_travel_system.get_start_region_id(),
			_travel_system.get_destination_region_id()
		)
		route_label.text = "%s\nGeplante Dauer: %d Tage" % [
			" → ".join(route_names),
			route_days
		]
		start_travel_button.disabled = status["is_traveling"]

	pause_travel_button.disabled = not status["is_traveling"] or not status["pending_event"].is_empty()
	pause_travel_button.text = "Fortsetzen" if status["is_paused"] else "Pause"
	advance_travel_day_button.disabled = (
		not status["is_traveling"]
		or status["is_paused"]
		or not status["pending_event"].is_empty()
	)
	if status["is_traveling"]:
		var current_name: String = _travel_system.get_region_name(status["current_region_id"])
		travel_status_label.text = "%s · Noch %d Tag(e) in diesem Abschnitt · %d Vorrat/Tag" % [
			"Zeit pausiert" if status["is_paused"] else "Reise läuft (Tagesmodus)",
			status["days_remaining"],
			status["supplies_per_day"]
		]
		travel_status_label.text += "\nAktueller Abschnitt: " + current_name
	else:
		travel_status_label.text = "Reise beendet" if not route.is_empty() and not status["route"].is_empty() else "Bereit zur Routenplanung"

	var pending_event: Dictionary = status["pending_event"]
	resolve_travel_event_button.visible = not pending_event.is_empty()
	if not pending_event.is_empty():
		var event_text := str(pending_event.get("name_de", "Reiseereignis"))
		if _csv_database.is_field_placeholder(pending_event, "effect"):
			event_text += "\nAuswirkung noch nicht festgelegt."
		travel_event_label.text = event_text
	elif not resolve_travel_event_button.visible:
		travel_event_label.text = ""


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
