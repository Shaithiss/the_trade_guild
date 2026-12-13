class_name TravelSystem
extends RefCounted

const CampaignDefaults = preload("res://data/campaign_defaults.gd")
const RouteGraphScript = preload("res://scripts/route_graph.gd")

signal state_changed
signal event_triggered(event: Dictionary)

var _database: CsvDatabase
var _campaign_state: CampaignState
var _route_graph: RouteGraph
var _rng := RandomNumberGenerator.new()
var _events: Array[Dictionary] = []
var _segments: Array[Dictionary] = []
var _route: Array[String] = []
var _rules: Dictionary = {}
var _event_chance_percent: int = 0
var _supplies_per_day: int = 0
var _segment_index: int = 0
var _days_remaining: int = 0
var _current_region_id: String = ""
var _is_traveling: bool = false
var _is_paused: bool = true
var _is_initialized: bool = false
var _pending_event: Dictionary = {}


func _init(
	database: CsvDatabase,
	campaign_state: CampaignState,
	random_seed: int = -1,
	event_chance_override: int = -1
) -> void:
	if database == null or not database.is_loaded():
		push_error("Die CSV-Datenbank muss vor dem Reisesystem geladen sein.")
		return
	if campaign_state == null:
		push_error("Das Reisesystem benötigt einen Kampagnenzustand.")
		return

	_database = database
	_campaign_state = campaign_state
	_route_graph = RouteGraphScript.new(database)
	_rules = CampaignDefaults.load_prototype_rules(database)
	if _rules.is_empty():
		return

	_supplies_per_day = int(_rules["travel_supplies_per_day"])
	_event_chance_percent = int(_rules["travel_event_chance_percent"])
	if event_chance_override >= 0:
		if event_chance_override > 100:
			push_error("Die Ereigniswahrscheinlichkeit muss zwischen 0 und 100 liegen.")
			return
		_event_chance_percent = event_chance_override

	if random_seed < 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	_events = _load_events()
	_is_initialized = not _events.is_empty() or _event_chance_percent == 0


func find_route(start_region_id: String, destination_region_id: String) -> Array[String]:
	if _route_graph == null:
		return []
	return _route_graph.find_route(start_region_id, destination_region_id)


func get_start_region_id() -> String:
	if _route_graph == null:
		return ""
	return _route_graph.get_endpoint_region_id("start")


func get_destination_region_id() -> String:
	if _route_graph == null:
		return ""
	return _route_graph.get_endpoint_region_id("destination")


func start_route(start_region_id: String, destination_region_id: String) -> Dictionary:
	if not _is_initialized or _route_graph == null or _rules.is_empty():
		return _failure("Das Reisesystem ist nicht initialisiert.")
	if _is_traveling:
		return _failure("Der Wagen befindet sich bereits auf einer Reise.")
	if not _pending_event.is_empty():
		return _failure("Das Reiseereignis muss zuerst abgeschlossen werden.")

	var planned_route := find_route(start_region_id, destination_region_id)
	if planned_route.size() < 2:
		return _failure("Zwischen Start und Ziel wurde keine erlaubte Route gefunden.")

	var segment_result := _build_segments(planned_route, true)
	if not segment_result["ok"]:
		return segment_result

	_route = planned_route
	_segments = segment_result["segments"]
	_segment_index = 0
	_days_remaining = int(_segments[0]["days"])
	_current_region_id = _route[0]
	_is_traveling = true
	_is_paused = false
	state_changed.emit()
	return {
		"ok": true,
		"error": "",
		"route": _route.duplicate(),
		"total_days": segment_result["total_days"]
	}


func advance_day() -> Dictionary:
	if not _is_traveling:
		return _failure("Es ist keine Reise aktiv.")
	if _is_paused:
		return _failure("Die Reise ist pausiert. Setze sie zuerst fort.")
	if not _pending_event.is_empty():
		return _failure("Das Reiseereignis muss zuerst abgeschlossen werden.")
	if _campaign_state.supplies < _supplies_per_day:
		_is_paused = true
		state_changed.emit()
		return _failure("Die Vorräte reichen für den nächsten Reisetag nicht aus.")
	if not _campaign_state.advance_world_day():
		_is_paused = true
		state_changed.emit()
		return _failure("Der Weltzeit-Tag konnte nicht fortgeschrieben werden.")

	_campaign_state.supplies -= _supplies_per_day
	_days_remaining -= 1
	if _days_remaining <= 0:
		_current_region_id = str(_segments[_segment_index]["to"])
		_segment_index += 1
		if _segment_index >= _segments.size():
			_is_traveling = false
		else:
			_days_remaining = int(_segments[_segment_index]["days"])

	var triggered_event: Dictionary = {}
	if _is_traveling:
		triggered_event = _roll_for_event()
		if not triggered_event.is_empty():
			_pending_event = triggered_event
			_is_paused = true
			event_triggered.emit(_pending_event.duplicate(true))

	state_changed.emit()
	return {
		"ok": true,
		"error": "",
		"current_region_id": _current_region_id,
		"days_remaining": _days_remaining,
		"event": triggered_event.duplicate(true),
		"completed": not _is_traveling
	}


func set_paused(paused: bool) -> bool:
	if not _is_traveling or not _pending_event.is_empty():
		return false
	_is_paused = paused
	state_changed.emit()
	return true


func acknowledge_event() -> bool:
	if _pending_event.is_empty():
		return false
	_pending_event.clear()
	state_changed.emit()
	return true


func get_status() -> Dictionary:
	return {
		"is_traveling": _is_traveling,
		"is_paused": _is_paused,
		"route": _route.duplicate(),
		"current_region_id": _current_region_id,
		"days_remaining": _days_remaining,
		"pending_event": _pending_event.duplicate(true),
		"supplies_per_day": _supplies_per_day
	}


func get_region_name(region_id: String) -> String:
	var region := _route_graph.get_region(region_id)
	if region.is_empty():
		return region_id
	return _database.get_display_name(region)


func get_planned_total_days(start_region_id: String, destination_region_id: String) -> int:
	var planned_route := find_route(start_region_id, destination_region_id)
	if planned_route.size() < 2:
		return 0
	var result := _build_segments(planned_route)
	if not result["ok"]:
		return 0
	return int(result["total_days"])


func _build_segments(planned_route: Array[String], report_placeholders: bool = false) -> Dictionary:
	var surface_edge_indices: Array[int] = []
	var warren_count := 0
	for region_id in planned_route:
		var region := _route_graph.get_region(region_id)
		if region.get("region_type", "") == "warren":
			warren_count += 1

	for index in range(planned_route.size() - 1):
		var from_region := _route_graph.get_region(planned_route[index])
		var to_region := _route_graph.get_region(planned_route[index + 1])
		if from_region.get("region_type", "") == "surface" or to_region.get("region_type", "") == "surface":
			surface_edge_indices.append(index)

	if warren_count == 0 or surface_edge_indices.is_empty():
		return _failure("Die Prototyproute braucht mindestens ein Gewirr und Oberweltabschnitte.")

	var overworld_total_days := warren_count * int(_rules["overworld_days_per_warren"])
	var base_overworld_days: int = int(overworld_total_days / surface_edge_indices.size())
	var extra_overworld_days: int = overworld_total_days % surface_edge_indices.size()
	var surface_edge_order := 0
	var segments: Array[Dictionary] = []
	var total_days := 0

	for index in range(planned_route.size() - 1):
		var from_region := _route_graph.get_region(planned_route[index])
		var days := 0
		if from_region.get("region_type", "") == "warren":
			var traversal_text: String = from_region.get("traversal_days", "")
			if not traversal_text.is_valid_int() or int(traversal_text) < 1:
				return _failure("Durchquerungsdauer fehlt für " + str(from_region.get("name_de", "")) + ".")
			if report_placeholders and _database.is_field_placeholder(from_region, "traversal_days"):
				push_warning(
					"Vorläufige Durchquerungsdauer wird verwendet: "
					+ str(from_region.get("id", ""))
				)
			days += int(traversal_text)

		if surface_edge_indices.has(index):
			days += base_overworld_days
			if surface_edge_order < extra_overworld_days:
				days += 1
			surface_edge_order += 1
		if days < 1:
			return _failure("Ein Routenabschnitt muss mindestens einen Reisetag dauern.")

		segments.append(
			{
				"to": planned_route[index + 1],
				"days": days
			}
		)
		total_days += days

	return {"ok": true, "segments": segments, "total_days": total_days}


func _load_events() -> Array[Dictionary]:
	var loaded_events: Array[Dictionary] = []
	for event in _database.get_all("events"):
		var weight_text: String = event.get("probability", "")
		if _database.is_field_placeholder(event, "probability") and not weight_text.is_valid_int():
			continue
		if not weight_text.is_valid_int():
			push_error("Ungültiges Reiseereignisgewicht: " + str(event.get("id", "")))
			return []
		if int(weight_text) <= 0:
			continue
		if event.get("name_de", "").is_empty() or event.get("event_type", "").is_empty():
			push_error("Ungültige Reiseereignisvorlage: " + str(event.get("id", "")))
			return []
		if _database.is_field_placeholder(event, "probability"):
			push_warning(
				"Vorläufiges Reiseereignisgewicht wird verwendet: "
				+ str(event.get("id", ""))
			)
		loaded_events.append(event)

	if loaded_events.is_empty() and _event_chance_percent > 0:
		push_error("Es sind keine Reiseereignisse mit gültigem Gewicht konfiguriert.")
	return loaded_events


func _roll_for_event() -> Dictionary:
	if _events.is_empty() or _rng.randi_range(1, 100) > _event_chance_percent:
		return {}

	var total_weight := 0
	for event in _events:
		total_weight += int(event["probability"])
	var selected_weight := _rng.randi_range(1, total_weight)
	for event in _events:
		selected_weight -= int(event["probability"])
		if selected_weight <= 0:
			return event.duplicate(true)
	return {}


func _failure(message: String) -> Dictionary:
	return {"ok": false, "error": message}
