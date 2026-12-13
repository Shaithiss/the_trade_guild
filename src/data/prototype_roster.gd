class_name PrototypeRoster
extends RefCounted

const GameModels = preload("res://scripts/game_models.gd")

const PROTOTYPE_PLACEHOLDER_MAX_GUARDS: int = 3
const PROTOTYPE_PLACEHOLDER_HORSE_CAPACITY: int = 2

var vehicle: Resource
var crew: Array[Resource] = []
var horses: Array[Resource] = []


static func create_prototype() -> PrototypeRoster:
	var roster := PrototypeRoster.new()

	var vehicle_definition := GameModels.VehicleDefinition.new()
	vehicle_definition.id = "prototype_wagon"
	vehicle_definition.display_name = "Prototyp-Wagen"
	vehicle_definition.max_guards = PROTOTYPE_PLACEHOLDER_MAX_GUARDS
	vehicle_definition.horse_capacity = PROTOTYPE_PLACEHOLDER_HORSE_CAPACITY
	roster.vehicle = vehicle_definition

	roster.crew = [
		_create_companion("prototype_driver", "Lenker 1", GameModels.CompanionRole.DRIVER),
		_create_companion("prototype_mage", "Magier 1", GameModels.CompanionRole.MAGE),
		_create_companion("prototype_guard_1", "Wache 1", GameModels.CompanionRole.GUARD),
		_create_companion("prototype_guard_2", "Wache 2", GameModels.CompanionRole.GUARD),
		_create_companion("prototype_guard_3", "Wache 3", GameModels.CompanionRole.GUARD)
	]
	roster.horses = [
		_create_horse("prototype_horse_1", "Pferd 1"),
		_create_horse("prototype_horse_2", "Pferd 2")
	]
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


static func _create_companion(id: String, display_name: String, role: int) -> Resource:
	var companion := GameModels.CompanionDefinition.new()
	companion.id = id
	companion.display_name = display_name
	companion.role = role
	return companion


static func _create_horse(id: String, display_name: String) -> Resource:
	var horse := GameModels.HorseDefinition.new()
	horse.id = id
	horse.display_name = display_name
	return horse
