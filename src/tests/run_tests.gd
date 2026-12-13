extends SceneTree

const CampaignStateScript = preload("res://scripts/campaign_state.gd")
const GameModels = preload("res://scripts/game_models.gd")
const PrototypeRosterScript = preload("res://data/prototype_roster.gd")
const MainScene = preload("res://scenes/main.tscn")

var _assertions: int = 0
var _failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_campaign_state_constructor()
	_test_prototype_defaults()
	_test_model_contracts()
	_test_prototype_roster_validation()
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


func _test_prototype_defaults() -> void:
	var state = CampaignStateScript.create_prototype()
	_expect(state.money == 0, "prototype starts with placeholder money")
	_expect(state.supplies == 0, "prototype starts with placeholder supplies")
	_expect(state.spare_parts == 0, "prototype starts with placeholder spare parts")
	_expect(state.world_day == 1, "prototype starts on placeholder day one")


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
	var roster = PrototypeRosterScript.create_prototype()
	_expect(PrototypeRosterScript.validate(roster).is_empty(), "prototype roster is valid")
	_expect(roster.crew.size() == 5, "prototype roster has five companions")
	_expect(roster.horses.size() == 2, "prototype roster has two horses")

	var missing_mage = PrototypeRosterScript.create_prototype()
	for companion_resource in missing_mage.crew:
		var companion := companion_resource as GameModels.CompanionDefinition
		if companion.role == GameModels.CompanionRole.MAGE:
			missing_mage.crew.erase(companion)
			break
	_expect(
		not PrototypeRosterScript.validate(missing_mage).is_empty(),
		"roster without a mage is rejected"
	)

	var too_many_guards = PrototypeRosterScript.create_prototype()
	var extra_guard := GameModels.CompanionDefinition.new()
	extra_guard.id = "extra_guard"
	extra_guard.display_name = "Zusätzliche Wache"
	extra_guard.role = GameModels.CompanionRole.GUARD
	too_many_guards.crew.append(extra_guard)
	_expect(
		not PrototypeRosterScript.validate(too_many_guards).is_empty(),
		"roster exceeding guard capacity is rejected"
	)

	var too_many_horses = PrototypeRosterScript.create_prototype()
	var extra_horse := GameModels.HorseDefinition.new()
	extra_horse.id = "extra_horse"
	extra_horse.display_name = "Zusätzliches Pferd"
	too_many_horses.horses.append(extra_horse)
	_expect(
		not PrototypeRosterScript.validate(too_many_horses).is_empty(),
		"roster exceeding horse capacity is rejected"
	)

	var duplicate_companions = PrototypeRosterScript.create_prototype()
	var first_guard := duplicate_companions.crew[2] as GameModels.CompanionDefinition
	var second_guard := duplicate_companions.crew[3] as GameModels.CompanionDefinition
	second_guard.id = first_guard.id
	_expect(
		not PrototypeRosterScript.validate(duplicate_companions).is_empty(),
		"roster with duplicate companion IDs is rejected"
	)

	var invalid_role = PrototypeRosterScript.create_prototype()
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


func _test_main_scene() -> void:
	var main = MainScene.instantiate() as Control
	root.add_child(main)
	await process_frame

	var status_label := main.get_node("VBoxContainer/CampaignStatusLabel") as Label
	var content_label := main.get_node("Content/ContentLabel") as Label
	_expect(
		status_label.text
			== "Startwerte: Prototyp-Platzhalter\nGeld: 0\nVorräte: 0\nErsatzteile: 0\nWeltzeit: Tag 1",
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
			== "Startwerte: Prototyp-Platzhalter\nGeld: 120\nVorräte: 8\nErsatzteile: 3\nWeltzeit: Tag 5",
		"refresh displays current campaign state"
	)

	var trade_button := main.get_node("VBoxContainer/TradeDistrictButton") as Button
	trade_button.emit_signal("pressed")
	_expect(
		content_label.text == "Handelsdistrikt",
		"_on_trade_district_button_pressed opens its view"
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
	_expect(content_label.text.contains("Wagenlenker: Lenker 1"), "wagon view shows its driver")
	_expect(content_label.text.contains("Magier: Magier 1"), "wagon view shows its mage")
	_expect(content_label.text.contains("Wache: Wache 3"), "wagon view shows all prototype guards")
	_expect(content_label.text.contains("Pferd 2"), "wagon view shows both horses")

	var errors: Array[String] = ["Testfehler"]
	main.set("_roster_validation_errors", errors)
	wagon_builder_button.emit_signal("pressed")
	_expect(
		content_label.text.contains("Ungültige Wagenkonfiguration"),
		"wagon view reports invalid roster errors"
	)

	main.queue_free()
	await process_frame


func _expect(condition: bool, message: String) -> void:
	_assertions += 1
	if condition:
		return

	_failures += 1
	push_error("FAIL: " + message)
