class_name PrototypeRoster
extends RefCounted

const GameModels = preload("res://scripts/game_models.gd")

var vehicle: Resource
var crew: Array[Resource] = []
var horses: Array[Resource] = []


static func create_prototype(database: CsvDatabase = null) -> PrototypeRoster:
	var active_database := database
	if active_database == null:
		active_database = CsvDatabase.new()
		if not active_database.load_all():
			return null
	elif not active_database.is_loaded():
		push_error("Die CSV-Datenbank muss vor dem Roster geladen sein.")
		return null

	var roster := PrototypeRoster.new()
	var vehicle_row := active_database.get_by_id("vehicles", "vehicle_001")
	if vehicle_row.is_empty():
		return null
	var vehicle_definition := GameModels.VehicleDefinition.new()
	vehicle_definition.id = vehicle_row["id"]
	vehicle_definition.display_name = vehicle_row["name_de"]
	vehicle_definition.max_guards = int(vehicle_row["max_guards"])
	vehicle_definition.horse_capacity = int(vehicle_row["horse_capacity"])
	if str(vehicle_row["base_speed"]).is_valid_float():
		vehicle_definition.base_speed = float(vehicle_row["base_speed"])
	if str(vehicle_row["difficult_terrain_speed"]).is_valid_float():
		vehicle_definition.difficult_terrain_speed = float(vehicle_row["difficult_terrain_speed"])
	if str(vehicle_row["max_hit_points"]).is_valid_int():
		vehicle_definition.max_hit_points = int(vehicle_row["max_hit_points"])
	vehicle_definition.trait_ids = active_database.get_ids(vehicle_row, "trait_ids")
	roster.vehicle = vehicle_definition

	for companion_row in active_database.get_confirmed("companions"):
		var companion := _create_companion(companion_row, active_database)
		if companion != null:
			roster.crew.append(companion)
	for horse_row in active_database.get_all("horses"):
		var horse := _create_horse(horse_row, active_database)
		if horse != null:
			roster.horses.append(horse)
	return roster


static func validate(roster: PrototypeRoster) -> Array[String]:
	var errors: Array[String] = []
	if roster.vehicle == null or not (roster.vehicle is GameModels.VehicleDefinition):
		errors.append("Wagendefinition fehlt oder ist ungültig.")
		return errors

	var vehicle_definition := roster.vehicle as GameModels.VehicleDefinition
	if vehicle_definition.id.strip_edges().is_empty():
		errors.append("Die Wagendefinition benötigt eine ID.")
	if vehicle_definition.display_name.strip_edges().is_empty():
		errors.append("Die Wagendefinition benötigt einen Anzeigenamen.")
	if vehicle_definition.max_guards < 0:
		errors.append("Die maximale Wachenanzahl darf nicht negativ sein.")
	if vehicle_definition.horse_capacity < 0:
		errors.append("Die Pferdekapazität darf nicht negativ sein.")

	var companion_ids: Dictionary = {}
	var mage_count: int = 0
	var guard_count: int = 0
	for companion_resource in roster.crew:
		if not (companion_resource is GameModels.CompanionDefinition):
			errors.append("Die Besatzung enthält einen ungültigen Gesellschafter.")
			continue

		var companion := companion_resource as GameModels.CompanionDefinition
		if companion.id.strip_edges().is_empty():
			errors.append("Jeder Gesellschafter benötigt eine ID.")
		elif companion_ids.has(companion.id):
			errors.append("Gesellschafter-IDs müssen eindeutig sein.")
		else:
			companion_ids[companion.id] = true
		if companion.display_name.strip_edges().is_empty():
			errors.append("Jeder Gesellschafter benötigt einen Anzeigenamen.")

		match companion.role:
			GameModels.CompanionRole.DRIVER:
				pass
			GameModels.CompanionRole.MAGE:
				mage_count += 1
			GameModels.CompanionRole.GUARD:
				guard_count += 1
			_:
				errors.append("Gesellschafterrolle ist ungültig.")

	if mage_count == 0:
		errors.append("Der Wagen benötigt mindestens einen Magier.")
	if guard_count > vehicle_definition.max_guards:
		errors.append("Die Besatzung überschreitet die Wachenkapazität des Wagens.")

	var horse_ids: Dictionary = {}
	for horse_resource in roster.horses:
		if not (horse_resource is GameModels.HorseDefinition):
			errors.append("Die Pferdeliste enthält eine ungültige Definition.")
			continue

		var horse := horse_resource as GameModels.HorseDefinition
		if horse.id.strip_edges().is_empty():
			errors.append("Jedes Pferd benötigt eine ID.")
		elif horse_ids.has(horse.id):
			errors.append("Pferde-IDs müssen eindeutig sein.")
		else:
			horse_ids[horse.id] = true
		if horse.display_name.strip_edges().is_empty():
			errors.append("Jedes Pferd benötigt einen Anzeigenamen.")

	if roster.horses.size() > vehicle_definition.horse_capacity:
		errors.append("Die Pferdeliste überschreitet die Pferdekapazität des Wagens.")
	return errors


static func _create_companion(row: Dictionary, database: CsvDatabase) -> Resource:
	var companion := GameModels.CompanionDefinition.new()
	companion.id = row["id"]
	companion.display_name = row["name_de"]
	match row["role"]:
		"driver":
			companion.role = GameModels.CompanionRole.DRIVER
		"mage":
			companion.role = GameModels.CompanionRole.MAGE
		"guard":
			companion.role = GameModels.CompanionRole.GUARD
		_:
			push_error("Unbekannte Gesellschafterrolle: " + str(row["role"]))
			return null
	companion.abilities = database.get_ids(row, "ability_ids")
	companion.trait_ids = database.get_ids(row, "trait_ids")
	return companion


static func _create_horse(row: Dictionary, database: CsvDatabase) -> Resource:
	var horse := GameModels.HorseDefinition.new()
	horse.id = row["id"]
	horse.display_name = row["name_de"]
	horse.trait_ids = database.get_ids(row, "trait_ids")
	return horse
