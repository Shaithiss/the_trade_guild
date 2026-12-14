extends SceneTree

const CampaignStateScript = preload("res://scripts/campaign_state.gd")
const CsvDatabaseScript = preload("res://scripts/csv_database.gd")
const GameModels = preload("res://scripts/game_models.gd")
const MissionSystemScript = preload("res://scripts/mission_system.gd")
const EconomySystemScript = preload("res://scripts/economy_system.gd")
const RouteGraphScript = preload("res://scripts/route_graph.gd")
const TravelSystemScript = preload("res://scripts/travel_system.gd")
const PrototypeRosterScript = preload("res://data/prototype_roster.gd")
const MainScene = preload("res://scenes/main.tscn")

var _assertions: int = 0
var _failures: int = 0
var _csv_database: CsvDatabase


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_csv_database = CsvDatabaseScript.new()
	if not _csv_database.load_all():
		push_error("CSV-Datenbanktests konnten nicht gestartet werden.")
		quit(1)
		return

	_test_csv_database()
	_test_campaign_state_constructor()
	_test_prototype_defaults()
	_test_model_contracts()
	_test_prototype_roster_validation()
	_test_phase_three_systems()
	_test_phase_four_systems()
	await _test_main_scene()

	if _failures == 0:
		print("PASS: %d assertions" % _assertions)
		quit(0)
	else:
		push_error("FAIL: %d of %d assertions failed" % [_failures, _assertions])
		quit(1)


func _test_campaign_state_constructor() -> void:
	var state = CampaignStateScript.new(120, 8, 3, 5)
	_expect(state.money == 120, "constructor stores money")
	_expect(state.supplies == 8, "constructor stores supplies")
	_expect(state.spare_parts == 3, "constructor stores spare parts")
	_expect(state.world_day == 5, "constructor stores world day")


func _test_csv_database() -> void:
	_expect(_csv_database.is_loaded(), "all CSV tables load and validate")
	_expect(_csv_database.get_all("abilities").size() == 7, "ability definitions load")
	_expect(_csv_database.get_all("companions").size() == 5, "companion definitions load")
	_expect(_csv_database.get_all("districts").size() == 3, "district definitions load")
	_expect(_csv_database.get_all("economy_rules").size() == 12, "economy rules load")
	_expect(_csv_database.get_all("enemies").size() == 3, "GDD enemy examples load")
	_expect(_csv_database.get_all("events").size() == 4, "GDD event examples load")
	_expect(_csv_database.get_all("horses").size() == 2, "horse definitions load")
	_expect(_csv_database.get_all("items").size() == 12, "item definitions load")
	_expect(_csv_database.get_all("missions").size() == 6, "mission definitions load")
	_expect(_csv_database.get_all("traits").size() == 9, "trait definitions load")
	_expect(_csv_database.get_all("vehicles").size() == 1, "vehicle definition loads")
	_expect(_csv_database.get_all("warrens").size() == 8, "prototype and inactive region definitions load")
	_expect(
		_csv_database.get_all("warren_connections").size() == 3,
		"prototype route connections load"
	)

	var mage := _csv_database.get_by_id("companions", "prototype_mage")
	_expect(mage["ability_ids"] == "demon_bending", "companions reference abilities by stable ID")
	_expect(
		_csv_database.resolve_ids("abilities", mage["ability_ids"]).size() == 1,
		"ability references resolve to their definitions"
	)
	mage["name_de"] = "Geänderter Anzeigename"
	var unchanged_mage := _csv_database.get_by_id("companions", "prototype_mage")
	_expect(
		unchanged_mage["ability_ids"] == "demon_bending",
		"localized names do not affect ability references"
	)
	_expect(
		_csv_database.get_display_name(unchanged_mage, "en") == "Magier Heribert",
		"missing translations fall back to German"
	)
	var sword := _csv_database.get_by_id("items", "item_sword")
	_expect(
		_csv_database.is_field_placeholder(sword, "value"),
		"unconfirmed item prices are marked as open placeholders"
	)
	var vehicle := _csv_database.get_by_id("vehicles", "vehicle_001")
	_expect(
		_csv_database.is_field_placeholder(vehicle, "max_guards")
			and _csv_database.is_field_placeholder(vehicle, "horse_capacity"),
		"provisional vehicle capacities are marked as open placeholders"
	)
	var mission := _csv_database.get_by_id("missions", "mission_001")
	_expect(
		mission["data_status"] == "prototype_placeholder"
			and _csv_database.is_field_placeholder(mission, "deadline_day"),
		"provisional mission data is explicitly marked"
	)


func _test_prototype_defaults() -> void:
	var state = CampaignStateScript.create_prototype(_csv_database)
	_expect(state.money == 100, "prototype starts with 100 Gold")
	_expect(state.supplies == 20, "prototype starts with 20 supplies")
	_expect(state.spare_parts == 5, "prototype starts with 5 spare parts")
	_expect(state.world_day == 12, "prototype starts on day 12 of spring")
	_expect(state.world_year == 923, "prototype starts in year 923")
	_expect(state.world_season == "spring", "prototype starts in spring")
	_expect(state.days_per_season == 20, "calendar seasons have 20 days")
	_expect(state.seasons_per_year == 4, "calendar has four seasons per year")
	_expect(
		state.money_ledger.size() == 1 and state.money_ledger[0]["delta"] == 100,
		"campaign start is recorded in the money ledger"
	)


func _test_model_contracts() -> void:
	var vehicle := GameModels.VehicleDefinition.new()
	vehicle.max_guards = 3
	vehicle.horse_capacity = 2
	_expect(vehicle.max_guards == 3, "vehicle model stores guard capacity")
	_expect(vehicle.horse_capacity == 2, "vehicle model stores horse capacity")

	var vehicle_state := GameModels.VehicleState.new()
	vehicle_state.definition_id = "prototype_wagon"
	vehicle_state.companion_ids = ["prototype_mage"]
	_expect(vehicle_state.definition_id == "prototype_wagon", "vehicle state stores its definition ID")
	_expect(vehicle_state.companion_ids.size() == 1, "vehicle state stores assigned companions")

	var horse := GameModels.HorseDefinition.new()
	horse.traits = ["prototype_trait"]
	var horse_state := GameModels.HorseState.new()
	horse_state.definition_id = "prototype_horse"
	horse_state.is_injured = true
	_expect(horse.traits.size() == 1, "horse model stores traits")
	_expect(horse_state.is_injured, "horse state stores injury status")

	var companion := GameModels.CompanionDefinition.new()
	companion.role = GameModels.CompanionRole.MAGE
	companion.abilities = ["prototype_ability"]
	var companion_state := GameModels.CompanionState.new()
	companion_state.panic = 40
	companion_state.inventory = {"provisions": 1}
	_expect(companion.role == GameModels.CompanionRole.MAGE, "companion model stores its role")
	_expect(companion.abilities.size() == 1, "companion model stores abilities")
	_expect(companion_state.panic == 40, "companion state stores panic")
	_expect(companion_state.inventory.has("provisions"), "companion state stores inventory")

	var mission := GameModels.MissionDefinition.new()
	mission.deposit_rate = 0.5
	mission.deadline_type = GameModels.MissionDeadlineType.LATEST_DAY
	var mission_state := GameModels.MissionState.new()
	mission_state.status = GameModels.MissionStatus.ACCEPTED
	_expect(is_equal_approx(mission.deposit_rate, 0.5), "mission model stores deposit rate")
	_expect(
		mission.deadline_type == GameModels.MissionDeadlineType.LATEST_DAY,
		"mission model stores deadline type"
	)
	_expect(
		mission_state.status == GameModels.MissionStatus.ACCEPTED,
		"mission state stores its status"
	)

	var region := GameModels.RegionDefinition.new()
	region.region_type = GameModels.RegionType.GEWIRR
	region.allowed_connections = ["surface"]
	_expect(region.region_type == GameModels.RegionType.GEWIRR, "region model stores region type")
	_expect(region.allowed_connections == ["surface"], "region model stores allowed connections")

	var enemy := GameModels.EnemyDefinition.new()
	enemy.max_hit_points = 10
	enemy.abilities = ["attack"]
	var enemy_state := GameModels.EnemyState.new()
	enemy_state.position = GameModels.EnemyPosition.FRONT
	_expect(enemy.max_hit_points == 10, "enemy model stores hit points")
	_expect(enemy.abilities == ["attack"], "enemy model stores abilities")
	_expect(enemy_state.position == GameModels.EnemyPosition.FRONT, "enemy state stores position")


func _test_prototype_roster_validation() -> void:
	var roster = PrototypeRosterScript.create_prototype(_csv_database)
	_expect(PrototypeRosterScript.validate(roster).is_empty(), "prototype roster is valid")
	_expect(roster.crew.size() == 5, "prototype roster has five companions")
	_expect(roster.horses.size() == 2, "prototype roster has two horses")
	var prototype_mage := roster.crew[1] as GameModels.CompanionDefinition
	_expect(
		prototype_mage.abilities.has("demon_bending"),
		"prototype mage loads the demon-bending ability from CSV"
	)

	var missing_mage = PrototypeRosterScript.create_prototype(_csv_database)
	for companion_resource in missing_mage.crew:
		var companion := companion_resource as GameModels.CompanionDefinition
		if companion.role == GameModels.CompanionRole.MAGE:
			missing_mage.crew.erase(companion)
			break
	_expect(
		not PrototypeRosterScript.validate(missing_mage).is_empty(),
		"roster without a mage is rejected"
	)

	var too_many_guards = PrototypeRosterScript.create_prototype(_csv_database)
	var extra_guard := GameModels.CompanionDefinition.new()
	extra_guard.id = "extra_guard"
	extra_guard.display_name = "Zusätzliche Wache"
	extra_guard.role = GameModels.CompanionRole.GUARD
	too_many_guards.crew.append(extra_guard)
	_expect(
		not PrototypeRosterScript.validate(too_many_guards).is_empty(),
		"roster exceeding guard capacity is rejected"
	)

	var too_many_horses = PrototypeRosterScript.create_prototype(_csv_database)
	var extra_horse := GameModels.HorseDefinition.new()
	extra_horse.id = "extra_horse"
	extra_horse.display_name = "Zusätzliches Pferd"
	too_many_horses.horses.append(extra_horse)
	_expect(
		not PrototypeRosterScript.validate(too_many_horses).is_empty(),
		"roster exceeding horse capacity is rejected"
	)

	var duplicate_companions = PrototypeRosterScript.create_prototype(_csv_database)
	var first_guard := duplicate_companions.crew[2] as GameModels.CompanionDefinition
	var second_guard := duplicate_companions.crew[3] as GameModels.CompanionDefinition
	second_guard.id = first_guard.id
	_expect(
		not PrototypeRosterScript.validate(duplicate_companions).is_empty(),
		"roster with duplicate companion IDs is rejected"
	)

	var invalid_role = PrototypeRosterScript.create_prototype(_csv_database)
	var guard := invalid_role.crew[2] as GameModels.CompanionDefinition
	guard.role = 99
	_expect(
		not PrototypeRosterScript.validate(invalid_role).is_empty(),
		"roster with an invalid companion role is rejected"
	)

	var missing_vehicle := PrototypeRosterScript.new()
	_expect(
		not PrototypeRosterScript.validate(missing_vehicle).is_empty(),
		"roster without a vehicle definition is rejected"
	)


func _test_phase_three_systems() -> void:
	var state = CampaignStateScript.create_prototype(_csv_database)
	var mission_system = MissionSystemScript.new(_csv_database)
	var offers: Array[Dictionary] = mission_system.get_offers()
	_expect(offers.size() == 3, "three phase-three mission offers load from CSV")

	var blocked = mission_system.accept_offer("mission_005", state, [])
	_expect(not blocked["ok"], "demon mission requires the mage ability")
	_expect(state.money == 100, "blocked mission acceptance changes no money")

	var first_result = mission_system.accept_offer("mission_001", state, ["demon_bending"])
	_expect(first_result["ok"], "wheat mission is accepted")
	_expect(first_result["deposit"] == 25, "wheat mission pays a 50-percent advance")
	_expect(state.money == 125, "mission advance is credited to campaign money")
	_expect(state.active_missions.size() == 1, "accepted mission is stored in campaign state")

	var demon_result = mission_system.accept_offer("mission_005", state, ["demon_bending"])
	_expect(demon_result["ok"], "demon mission is accepted when the mage has the talent")
	_expect(demon_result["deposit"] == 100, "demon mission pays a 50-percent advance")
	_expect(state.money == 225, "demon advance is credited to campaign money")

	var duplicate = mission_system.accept_offer("mission_001", state, ["demon_bending"])
	_expect(not duplicate["ok"], "accepted mission cannot be accepted twice")
	_expect(state.money == 225, "duplicate acceptance does not change money")

	var economy_system = EconomySystemScript.new(_csv_database)
	var purchase_result = economy_system.purchase("item_sword", 2, state)
	_expect(purchase_result["ok"], "catalog item can be purchased")
	_expect(purchase_result["total_price"] == 20, "purchase uses item CSV value")
	_expect(state.money == 205, "purchase cost is deducted from campaign money")
	_expect(state.inventory.get("item_sword", 0) == 2, "purchased item is added to inventory")

	var supplies_result = economy_system.purchase("item_food", 3, state)
	_expect(supplies_result["ok"], "provisions can be purchased")
	_expect(state.supplies == 23, "purchased provisions increase campaign supplies")

	var parts_result = economy_system.purchase("item_spare_parts", 2, state)
	_expect(parts_result["ok"], "spare parts can be purchased")
	_expect(state.spare_parts == 7, "purchased spare parts increase campaign stock")

	var balance_before_rejected_purchase := state.money
	var rejected_purchase = economy_system.purchase("item_guild_member_human", 1, state)
	_expect(not rejected_purchase["ok"], "passenger without a purchase price cannot be purchased")
	_expect(state.money == balance_before_rejected_purchase, "rejected purchase changes no money")

	var invalid_quantity = economy_system.purchase("item_sword", 0, state)
	_expect(not invalid_quantity["ok"], "zero-quantity purchase is rejected")

	var poor_state = CampaignStateScript.new(1, 0, 0, 1)
	var unaffordable = economy_system.purchase("item_sword", 1, poor_state)
	_expect(not unaffordable["ok"], "purchase exceeding available money is rejected")
	_expect(poor_state.money == 1, "unaffordable purchase does not change money")


func _test_phase_four_systems() -> void:
	var route_graph := RouteGraphScript.new(_csv_database)
	var route: Array[String] = route_graph.find_route("surface_start", "surface_goal")
	_expect(
		route == ["surface_start", "warren_telas", "warren_imperial", "surface_goal"],
		"route planner follows only the configured prototype path"
	)
	_expect(
		route_graph.find_route("surface_start", "warren_denum").is_empty(),
		"disabled regions cannot be reached through the route graph"
	)

	var campaign = CampaignStateScript.create_prototype(_csv_database)
	var travel = TravelSystemScript.new(_csv_database, campaign, 2468, 100)
	var unavailable_route: Dictionary = travel.start_route("surface_start", "warren_denum")
	_expect(not unavailable_route["ok"], "travel rejects routes without explicit active connections")
	_expect(not travel.get_status()["is_traveling"], "rejected routes do not start travel")
	_expect(
		travel.get_planned_total_days("surface_start", "surface_goal") == 10,
		"route duration combines configured overworld and provisional warren days"
	)
	var start_result: Dictionary = travel.start_route("surface_start", "surface_goal")
	_expect(start_result["ok"], "valid prototype route can be started")
	_expect(start_result["total_days"] == 10, "started route reports total travel time")
	_expect(travel.get_status()["is_traveling"], "travel system tracks active travel")
	_expect(travel.set_paused(true), "player can pause the shared travel clock")
	var manually_paused: Dictionary = travel.advance_day()
	_expect(not manually_paused["ok"], "manual pause prevents day advancement")
	_expect(campaign.world_day == 12, "manual pause leaves the shared calendar unchanged")
	_expect(travel.set_paused(false), "player can resume a manually paused journey")

	var first_day: Dictionary = travel.advance_day()
	_expect(first_day["ok"], "one travel-day step advances successfully")
	_expect(campaign.world_day == 13, "travel advances the shared campaign calendar")
	_expect(campaign.supplies == 19, "travel consumes the provisional daily supply amount")
	_expect(not first_day["event"].is_empty(), "configured random travel event is generated")
	_expect(travel.get_status()["is_paused"], "important travel event pauses travel")

	var blocked_by_event: Dictionary = travel.advance_day()
	_expect(not blocked_by_event["ok"], "travel cannot progress while an event is unresolved")
	_expect(campaign.world_day == 13, "blocked travel does not advance world time")
	_expect(campaign.supplies == 19, "blocked travel consumes no additional supplies")
	_expect(travel.acknowledge_event(), "placeholder event can be acknowledged")
	_expect(travel.set_paused(false), "travel can resume after event acknowledgement")

	var advanced_days := 1
	var encountered_events := 1
	while travel.get_status()["is_traveling"]:
		var day_result: Dictionary = travel.advance_day()
		_expect(day_result["ok"], "travel progresses one day at a time")
		advanced_days += 1
		if not day_result["event"].is_empty():
			encountered_events += 1
			_expect(travel.get_status()["is_paused"], "each generated event pauses travel")
			_expect(travel.acknowledge_event(), "generated event can be acknowledged")
			if travel.get_status()["is_traveling"]:
				_expect(travel.set_paused(false), "travel resumes after each acknowledged event")

	_expect(advanced_days == 10, "route completes after its configured travel days")
	_expect(encountered_events > 0, "travel events occur during the journey")
	_expect(not travel.get_status()["is_traveling"], "travel stops upon reaching the destination")
	_expect(campaign.world_day == 2, "calendar rolls from spring into the next season")
	_expect(campaign.world_season == "summer", "season advances at its configured boundary")
	_expect(campaign.supplies == 10, "daily travel consumption is applied exactly once per day")

	var exhausted_campaign := CampaignStateScript.new(0, 0, 0, 12)
	var exhausted_travel := TravelSystemScript.new(_csv_database, exhausted_campaign, 1, 0)
	_expect(
		exhausted_travel.start_route("surface_start", "surface_goal")["ok"],
		"route can be planned before checking the daily supply balance"
	)
	var exhausted_result: Dictionary = exhausted_travel.advance_day()
	_expect(not exhausted_result["ok"], "travel stops when the configured daily supplies are unavailable")
	_expect(exhausted_campaign.world_day == 12, "supply shortage leaves shared time unchanged")
	_expect(exhausted_campaign.supplies == 0, "supply shortage never makes resources negative")

	var year_boundary = CampaignStateScript.new(0, 0, 0, 20, 923, "winter")
	_expect(year_boundary.advance_world_day(), "valid world day can advance")
	_expect(year_boundary.world_day == 1, "new season starts on day one")
	_expect(year_boundary.world_season == "spring", "winter rolls over to spring")
	_expect(year_boundary.world_year == 924, "year increments after winter")


func _test_main_scene() -> void:
	var main = MainScene.instantiate() as Control
	root.add_child(main)
	await process_frame

	var city_background := main.get_node("CityBackground") as TextureRect
	var city_hotspots := main.get_node("CityHotspots") as Control
	_expect(city_background.texture != null, "main menu loads the city background")
	_expect(city_hotspots.visible, "city hotspots are visible on the overview")

	var status_label := main.get_node("VBoxContainer/CampaignStatusLabel") as Label
	var content_label := main.get_node("Content/ContentLabel") as Label
	var branch_hotspot := main.get_node(
		"CityHotspots/BranchOfficeHotspotButton"
	) as Button
	branch_hotspot.emit_signal("pressed")
	_expect(content_label.text == "Zweigstelle", "branch hotspot opens the branch office")
	_expect(
		(main.get_node("Content/BranchPanel") as VBoxContainer).visible,
		"branch office displays its management actions"
	)
	_expect(not city_hotspots.visible, "opening a location hides city hotspots")

	var branch_route_button := main.get_node(
		"Content/BranchPanel/BranchRouteButton"
	) as Button
	branch_route_button.emit_signal("pressed")
	_expect(
		(main.get_node("Content/TravelPanel") as VBoxContainer).visible,
		"branch office links to route planning"
	)
	var city_overview_button := main.get_node(
		"VBoxContainer/CityOverviewButton"
	) as Button
	city_overview_button.emit_signal("pressed")
	_expect(city_hotspots.visible, "city overview restores the hotspots")

	var trade_hotspot := main.get_node(
		"CityHotspots/TradeDistrictHotspotButton"
	) as Button
	trade_hotspot.emit_signal("pressed")
	_expect(
		content_label.text == "Handelsdistrikt",
		"trade hotspot opens the CSV-defined district"
	)

	_expect(
		(main.get_node("VBoxContainer/TradeDistrictButton") as Button).text == "Handelsdistrikt",
		"district name is loaded from CSV"
	)
	_expect(
		status_label.text
			== "Geld: 100 Gold\nVorräte: 20\nErsatzteile: 5\nWeltzeit: 12. Tag des Frühlings, Jahr 923",
		"ready initializes and displays campaign status"
	)
	_expect(
		main.get("_roster_validation_errors").is_empty(),
		"ready initializes a valid prototype roster"
	)
	_expect(
		content_label.text == "Willkommen bei The Trade Guild",
		"_ready displays welcome view"
	)

	main.call("show_view", "Testansicht")
	_expect(content_label.text == "Testansicht", "show_view updates the content label")

	var state: Object = main.get("_campaign_state")
	state.set("money", 120)
	state.set("supplies", 8)
	state.set("spare_parts", 3)
	state.set("world_day", 5)
	main.call("_refresh_campaign_status")
	_expect(
		status_label.text
			== "Geld: 120 Gold\nVorräte: 8\nErsatzteile: 3\nWeltzeit: 5. Tag des Frühlings, Jahr 923",
		"refresh displays current campaign state"
	)

	var trade_button := main.get_node("VBoxContainer/TradeDistrictButton") as Button
	trade_button.emit_signal("pressed")
	_expect(
		content_label.text == "Handelsdistrikt",
		"_on_trade_district_button_pressed opens its view"
	)
	var trade_panel := main.get_node("Content/TradePanel") as VBoxContainer
	_expect(trade_panel.visible, "trade district shows missions and market")
	var missions_container := main.get_node("Content/TradePanel/MissionsContainer") as VBoxContainer
	_expect(missions_container.get_child_count() == 6, "trade district displays three mission offers")
	_expect(
		(missions_container.get_child(0) as Label).text.contains("Weizen"),
		"trade district shows readable cargo names"
	)

	var first_mission_button := missions_container.get_child(1) as Button
	first_mission_button.emit_signal("pressed")
	_expect(state.get("money") == 145, "trade district acceptance credits the mission advance")
	_expect(
		(missions_container.get_child(1) as Button).disabled,
		"accepted mission is disabled in the offers list"
	)

	var purchase_button := main.get_node("Content/TradePanel/PurchaseButton") as Button
	purchase_button.emit_signal("pressed")
	_expect(state.get("money") == 135, "trade district purchase spends money")
	_expect(
		state.get("inventory").get("item_sword", 0) == 1,
		"trade district purchase adds the item to inventory"
	)

	var mercenary_button := main.get_node("VBoxContainer/MercenaryDistrictButton") as Button
	mercenary_button.emit_signal("pressed")
	_expect(
		content_label.text == "Söldnerdistrikt",
		"_on_mercenary_district_button_pressed opens its view"
	)

	var wagon_builder_button := main.get_node("VBoxContainer/WagonBuilderButton") as Button
	wagon_builder_button.emit_signal("pressed")
	_expect(
		content_label.text.contains("Wagen: Prototyp-Wagen"),
		"_on_wagon_builder_button_pressed shows the prototype"
	)
	_expect(
		content_label.text.contains("Wagenlenker: Wagen Lenker Harald"),
		"wagon view shows its CSV-defined driver"
	)
	_expect(
		content_label.text.contains("Magier: Magier Heribert"),
		"wagon view shows its CSV-defined mage"
	)
	_expect(
		content_label.text.contains("Wache: Wache Fritz"),
		"wagon view shows CSV-defined prototype guards"
	)
	_expect(content_label.text.contains("Pferd 2"), "wagon view shows both horses")

	var errors: Array[String] = ["Testfehler"]
	main.set("_roster_validation_errors", errors)
	wagon_builder_button.emit_signal("pressed")
	_expect(
		content_label.text.contains("Ungültige Wagenkonfiguration"),
		"wagon view reports invalid roster errors"
	)

	var route_button := main.get_node("VBoxContainer/RoutePlanningButton") as Button
	route_button.emit_signal("pressed")
	var travel_panel := main.get_node("Content/TravelPanel") as VBoxContainer
	_expect(travel_panel.visible, "route planning opens the travel panel")
	var route_label := main.get_node("Content/TravelPanel/RouteLabel") as Label
	_expect(route_label.text.contains("Telas"), "travel panel shows the CSV-defined route")
	var start_travel_button := main.get_node("Content/TravelPanel/StartTravelButton") as Button
	start_travel_button.emit_signal("pressed")
	_expect(
		main.get("_travel_system").get_status()["is_traveling"],
		"route-planning UI starts the configured trip"
	)
	var advance_day_button := main.get_node("Content/TravelPanel/AdvanceTravelDayButton") as Button
	advance_day_button.emit_signal("pressed")
	_expect(state.get("world_day") == 6, "travel UI advances the shared campaign by one day")

	main.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if condition:
		return

	_failures += 1
	push_error("FAIL: " + message)
