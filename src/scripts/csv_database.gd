class_name CsvDatabase
extends RefCounted

const PLACEHOLDER := "PROTOTYPE_PLACEHOLDER"
const NONE := "NONE"

const TABLE_FILES: Dictionary = {
	"abilities": "res://data/csv/abilities.csv",
	"companions": "res://data/csv/companions.csv",
	"districts": "res://data/csv/districts.csv",
	"economy_rules": "res://data/csv/economy_rules.csv",
	"enemies": "res://data/csv/enemies.csv",
	"events": "res://data/csv/events.csv",
	"horses": "res://data/csv/horses.csv",
	"items": "res://data/csv/items.csv",
	"missions": "res://data/csv/missions.csv",
	"traits": "res://data/csv/traits.csv",
	"vehicles": "res://data/csv/vehicles.csv",
	"warrens": "res://data/csv/warrens.csv",
	"warren_connections": "res://data/csv/warren_connections.csv"
}

const PRIMARY_KEYS: Dictionary = {
	"abilities": "id",
	"companions": "id",
	"districts": "id",
	"economy_rules": "key",
	"enemies": "id",
	"events": "id",
	"horses": "id",
	"items": "id",
	"missions": "id",
	"traits": "id",
	"vehicles": "id",
	"warrens": "id",
	"warren_connections": "id"
}

const REQUIRED_COLUMNS: Dictionary = {
	"abilities": ["id", "name_de", "description", "data_status", "placeholder_fields"],
	"companions": [
		"id", "name_de", "role", "ability_ids", "trait_ids", "data_status", "placeholder_fields"
	],
	"districts": ["id", "name_de", "view_key", "data_status", "placeholder_fields"],
	"economy_rules": ["key", "value", "data_status", "placeholder_fields"],
	"enemies": [
		"id",
		"name_de",
		"max_hit_points",
		"ability_ids",
		"trait_ids",
		"data_status",
		"placeholder_fields"
	],
	"events": [
		"id",
		"name_de",
		"event_type",
		"enemy_id",
		"probability",
		"effect",
		"data_status",
		"placeholder_fields"
	],
	"horses": [
		"id", "name_de", "trait_ids", "speed_modifier", "data_status", "placeholder_fields"
	],
	"items": [
		"id", "name_de", "category", "value", "trait_ids", "data_status", "placeholder_fields"
	],
	"missions": [
		"id",
		"name_de",
		"mission_type",
		"issuer_name_de",
		"cargo_item_id",
		"cargo_amount",
		"origin_region_id",
		"destination_region_id",
		"deadline_type",
		"deadline_day",
		"reward_total",
		"required_ability_id",
		"failure_effect",
		"failure_effect_value",
		"offer_state",
		"data_status",
		"placeholder_fields",
		"notes"
	],
	"traits": [
		"id",
		"name_de",
		"category",
		"effect_type",
		"effect_value",
		"data_status",
		"placeholder_fields"
	],
	"vehicles": [
		"id",
		"name_de",
		"max_guards",
		"horse_capacity",
		"base_speed",
		"difficult_terrain_speed",
		"max_hit_points",
		"trait_ids",
		"data_status",
		"placeholder_fields"
	],
	"warrens": [
		"id",
		"name_de",
		"region_type",
		"route_role",
		"route_enabled",
		"traversal_days",
		"danger_level",
		"enemy_ids",
		"ability_ids",
		"special_properties",
		"advantages",
		"resources",
		"data_status",
		"placeholder_fields"
	],
	"warren_connections": [
		"id",
		"from_region_id",
		"to_region_id",
		"connection_type",
		"data_status",
		"placeholder_fields"
	]
}

const INTEGER_FIELDS: Dictionary = {
	"enemies": ["max_hit_points"],
	"events": ["probability"],
	"horses": ["speed_modifier"],
	"items": ["value"],
	"missions": ["cargo_amount", "deadline_day", "reward_total", "failure_effect_value"],
	"vehicles": ["max_guards", "horse_capacity", "max_hit_points"],
	"warrens": ["traversal_days", "danger_level"]
}

const FLOAT_FIELDS: Dictionary = {
	"vehicles": ["base_speed", "difficult_terrain_speed"]
}

const REFERENCES: Array[Dictionary] = [
	{"table": "companions", "field": "ability_ids", "target": "abilities", "multiple": true},
	{"table": "companions", "field": "trait_ids", "target": "traits", "multiple": true},
	{"table": "enemies", "field": "ability_ids", "target": "abilities", "multiple": true},
	{"table": "enemies", "field": "trait_ids", "target": "traits", "multiple": true},
	{"table": "events", "field": "enemy_id", "target": "enemies", "multiple": false},
	{"table": "horses", "field": "trait_ids", "target": "traits", "multiple": true},
	{"table": "items", "field": "trait_ids", "target": "traits", "multiple": true},
	{"table": "missions", "field": "cargo_item_id", "target": "items", "multiple": false},
	{"table": "missions", "field": "required_ability_id", "target": "abilities", "multiple": false},
	{"table": "vehicles", "field": "trait_ids", "target": "traits", "multiple": true},
	{"table": "warrens", "field": "enemy_ids", "target": "enemies", "multiple": true},
	{"table": "warrens", "field": "ability_ids", "target": "abilities", "multiple": true},
	{"table": "warren_connections", "field": "from_region_id", "target": "warrens", "multiple": false},
	{"table": "warren_connections", "field": "to_region_id", "target": "warrens", "multiple": false}
]

var _tables: Dictionary = {}
var _loaded: bool = false


func load_all() -> bool:
	_loaded = false
	_tables.clear()

	for table_name in TABLE_FILES:
		var result: Dictionary = _read_table(table_name)
		if not result["ok"]:
			return false
		_tables[table_name] = result["rows"]

	if not _validate_keys_and_values():
		_tables.clear()
		return false
	if not _validate_references():
		_tables.clear()
		return false

	_loaded = true
	return true


func is_loaded() -> bool:
	return _loaded


func get_all(table_name: String) -> Array[Dictionary]:
	if not _require_loaded(table_name):
		return []
	return _tables[table_name].duplicate(true)


func get_confirmed(table_name: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for row in get_all(table_name):
		if row.get("data_status", "") == "confirmed":
			rows.append(row)
	return rows


func get_by_id(table_name: String, record_id: String) -> Dictionary:
	if not _require_loaded(table_name):
		return {}
	var key_field: String = PRIMARY_KEYS[table_name]
	for row in _tables[table_name]:
		if row[key_field] == record_id:
			return row.duplicate(true)
	_report_error("Datensatz '%s' fehlt in der CSV-Tabelle '%s'." % [record_id, table_name])
	return {}


func resolve_ids(table_name: String, ids: String) -> Array[Dictionary]:
	var resolved: Array[Dictionary] = []
	if is_placeholder(ids) or ids == NONE:
		return resolved
	for record_id in ids.split("|", false):
		var row := get_by_id(table_name, record_id)
		if row.is_empty():
			return []
		resolved.append(row)
	return resolved


func get_ids(row: Dictionary, field: String) -> Array[String]:
	var ids: Array[String] = []
	if is_field_placeholder(row, field) or row.get(field, NONE) == NONE:
		return ids
	for record_id in str(row[field]).split("|", false):
		ids.append(record_id)
	return ids


func get_display_name(row: Dictionary, language: String = "de") -> String:
	var localized_field := "name_" + language
	if row.has(localized_field) and not is_field_placeholder(row, localized_field):
		return str(row[localized_field])
	if row.has("name_de") and not is_field_placeholder(row, "name_de"):
		return str(row["name_de"])
	return str(row.get("id", row.get("key", "")))


func is_placeholder(value: String) -> bool:
	return value == PLACEHOLDER


func is_field_placeholder(row: Dictionary, field: String) -> bool:
	if str(row.get(field, "")) == PLACEHOLDER:
		return true
	var fields: String = str(row.get("placeholder_fields", NONE))
	if fields == NONE:
		return false
	return fields.split("|", false).has(field)


func _read_table(table_name: String) -> Dictionary:
	var path: String = TABLE_FILES[table_name]
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_report_error("CSV konnte nicht geöffnet werden: %s (Fehler %s)" % [path, FileAccess.get_open_error()])
		return {"ok": false, "rows": []}

	var raw_headers: PackedStringArray = file.get_csv_line(";")
	if raw_headers.is_empty():
		file.close()
		_report_error("CSV enthält keine Kopfzeile: " + path)
		return {"ok": false, "rows": []}

	var headers: Array[String] = []
	for raw_header in raw_headers:
		var header := raw_header.strip_edges()
		if headers.is_empty():
			header = header.trim_prefix("\ufeff")
		if header.is_empty() or headers.has(header):
			file.close()
			_report_error("CSV enthält einen leeren oder doppelten Spaltennamen: " + path)
			return {"ok": false, "rows": []}
		headers.append(header)

	for required_column in REQUIRED_COLUMNS[table_name]:
		if not headers.has(required_column):
			file.close()
			_report_error("CSV-Spalte '%s' fehlt in %s." % [required_column, path])
			return {"ok": false, "rows": []}

	var rows: Array[Dictionary] = []
	var line_number := 1
	while not file.eof_reached():
		var values: PackedStringArray = file.get_csv_line(";")
		line_number += 1
		if values.size() == 1 and values[0].strip_edges().is_empty():
			continue
		if values.size() != headers.size():
			file.close()
			_report_error(
				"CSV-Zeile %d hat %d statt %d Spalten: %s"
				% [line_number, values.size(), headers.size(), path]
			)
			return {"ok": false, "rows": []}

		var row: Dictionary = {}
		for index in range(headers.size()):
			row[headers[index]] = values[index].strip_edges()
		for required_column in REQUIRED_COLUMNS[table_name]:
			if row[required_column].is_empty():
				file.close()
				_report_error(
					"Leeres Pflichtfeld '%s' in CSV-Zeile %d: %s."
					% [required_column, line_number, path]
				)
				return {"ok": false, "rows": []}
		rows.append(row)

	file.close()
	return {"ok": true, "rows": rows, "headers": headers}


func _validate_keys_and_values() -> bool:
	for table_name in TABLE_FILES:
		var key_field: String = PRIMARY_KEYS[table_name]
		var seen_keys: Dictionary = {}
		var placeholder_count := 0
		for row in _tables[table_name]:
			var record_key: String = str(row.get(key_field, ""))
			if record_key.is_empty() or record_key == NONE or is_placeholder(record_key):
				return _report_error_bool("Ungültiger Schlüssel '%s' in %s." % [record_key, table_name])
			if seen_keys.has(record_key):
				return _report_error_bool("Doppelter Schlüssel '%s' in %s." % [record_key, table_name])
			seen_keys[record_key] = true

			var data_status: String = row["data_status"]
			if data_status != "confirmed" and data_status != "prototype_placeholder":
				return _report_error_bool("Ungültiger data_status in %s: %s." % [table_name, record_key])
			if table_name == "warrens":
				if not ["surface", "warren"].has(row["region_type"]):
					return _report_error_bool("Ungültiger region_type in warrens/%s." % record_key)
				if not ["start", "destination", "NONE"].has(row["route_role"]):
					return _report_error_bool("Ungültiger route_role in warrens/%s." % record_key)
				if not ["true", "false"].has(row["route_enabled"].to_lower()):
					return _report_error_bool("Ungültiger route_enabled-Wert in warrens/%s." % record_key)
			if table_name == "warren_connections":
				if not ["overworld", "directed", "bidirectional"].has(row["connection_type"]):
					return _report_error_bool(
						"Ungültiger Verbindungstyp in warren_connections/%s." % record_key
					)
			var placeholder_fields := _placeholder_field_list(row)
			if data_status == "prototype_placeholder":
				placeholder_count += 1
				if placeholder_fields.is_empty():
					return _report_error_bool(
						"Platzhalterdatensatz ohne placeholder_fields: %s/%s."
						% [table_name, record_key]
					)

			for field in placeholder_fields:
				if not row.has(field):
					return _report_error_bool(
						"Unbekanntes placeholder_field '%s' in %s/%s."
						% [field, table_name, record_key]
					)
			for field in row:
				var field_name: String = str(field)
				if is_placeholder(str(row[field_name])) and not placeholder_fields.has(field_name):
					return _report_error_bool(
						"Nicht markierter PROTOTYPE_PLACEHOLDER in %s/%s.%s."
						% [table_name, record_key, field_name]
					)

			for field in INTEGER_FIELDS.get(table_name, []):
				if not row.has(field):
					continue
				if is_field_placeholder(row, field) or row[field] == NONE:
					continue
				if not str(row[field]).is_valid_int():
					return _report_error_bool(
						"Ungültige Ganzzahl in %s/%s.%s."
						% [table_name, record_key, field]
					)
			for field in FLOAT_FIELDS.get(table_name, []):
				if not row.has(field):
					continue
				if is_field_placeholder(row, field) or row[field] == NONE:
					continue
				if not str(row[field]).is_valid_float():
					return _report_error_bool(
						"Ungültige Zahl in %s/%s.%s."
						% [table_name, record_key, field]
					)

		if placeholder_count > 0:
			push_warning(
				"CSV-Tabelle '%s' enthält %d ausdrücklich markierte Platzhalterdatensätze."
				% [table_name, placeholder_count]
			)
	return true


func _validate_references() -> bool:
	for reference in REFERENCES:
		var table_name: String = reference["table"]
		var field: String = reference["field"]
		var target_table: String = reference["target"]
		var multiple: bool = reference["multiple"]
		for row in _tables[table_name]:
			if is_field_placeholder(row, field) or row[field] == NONE:
				continue
			var ids: Array[String] = []
			if multiple:
				for record_id in str(row[field]).split("|", false):
					ids.append(record_id)
			else:
				ids.append(str(row[field]))
			for record_id in ids:
				if _find_row(target_table, record_id).is_empty():
					return _report_error_bool(
						"Referenz '%s' in %s/%s zeigt auf keinen Datensatz in %s."
						% [record_id, table_name, row[PRIMARY_KEYS[table_name]], target_table]
					)
	return true


func _find_row(table_name: String, record_id: String) -> Dictionary:
	var key_field: String = PRIMARY_KEYS[table_name]
	for row in _tables[table_name]:
		if row[key_field] == record_id:
			return row
	return {}


func _placeholder_field_list(row: Dictionary) -> Array[String]:
	var fields: Array[String] = []
	var value: String = str(row.get("placeholder_fields", NONE))
	if value == NONE or value.is_empty():
		return fields
	for field in value.split("|", false):
		fields.append(field)
	return fields


func _require_loaded(table_name: String) -> bool:
	if not _loaded:
		return _report_error_bool("CSV-Datenbank wurde noch nicht erfolgreich geladen.")
	if not TABLE_FILES.has(table_name):
		return _report_error_bool("Unbekannte CSV-Tabelle: " + table_name)
	return true


func _report_error(message: String) -> void:
	push_error(message)


func _report_error_bool(message: String) -> bool:
	_report_error(message)
	return false
