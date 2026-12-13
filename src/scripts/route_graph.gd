class_name RouteGraph
extends RefCounted

var _regions: Dictionary = {}
var _connections: Dictionary = {}
var _is_valid: bool = true


func _init(database: CsvDatabase) -> void:
	if database == null or not database.is_loaded():
		push_error("Die CSV-Datenbank muss vor dem Routenplaner geladen sein.")
		return

	for region in database.get_all("warrens"):
		if region.get("route_enabled", "").to_lower() != "true":
			continue
		_regions[region["id"]] = region
		_connections[region["id"]] = []

	for connection in database.get_all("warren_connections"):
		var from_id: String = connection.get("from_region_id", "")
		var to_id: String = connection.get("to_region_id", "")
		var connection_type: String = connection.get("connection_type", "")
		if not _regions.has(from_id) or not _regions.has(to_id):
			continue
		if from_id == to_id:
			push_error("Eine Routenverbindung darf keinen Knoten mit sich selbst verbinden.")
			_is_valid = false
			continue
		if not ["overworld", "directed", "bidirectional"].has(connection_type):
			push_error(
				"Unbekannter Verbindungstyp '%s' in %s."
				% [connection_type, connection.get("id", "")]
			)
			_is_valid = false
			continue
		_connections[from_id].append(to_id)
		if connection_type == "bidirectional":
			_connections[to_id].append(from_id)


func find_route(start_region_id: String, destination_region_id: String) -> Array[String]:
	var result: Array[String] = []
	if (
		not _is_valid
		or not _regions.has(start_region_id)
		or not _regions.has(destination_region_id)
	):
		return result

	var queue: Array[String] = [start_region_id]
	var visited: Dictionary = {start_region_id: true}
	var previous: Dictionary = {}
	while not queue.is_empty():
		var current_id: String = queue.pop_front()
		if current_id == destination_region_id:
			var cursor := destination_region_id
			while not cursor.is_empty():
				result.append(cursor)
				if cursor == start_region_id:
					break
				cursor = str(previous.get(cursor, ""))
			if result.back() == start_region_id:
				result.reverse()
				return result
			return []

		for next_id in _connections.get(current_id, []):
			if visited.has(next_id):
				continue
			visited[next_id] = true
			previous[next_id] = current_id
			queue.append(next_id)
	return result


func get_region(region_id: String) -> Dictionary:
	if not _regions.has(region_id):
		return {}
	return _regions[region_id].duplicate(true)


func get_endpoint_region_id(route_role: String) -> String:
	if not _is_valid:
		return ""
	var endpoint_id := ""
	for region_id in _regions:
		if _regions[region_id].get("route_role", "") != route_role:
			continue
		if not endpoint_id.is_empty():
			push_error("Es ist mehr als ein Routenendpunkt für '%s' aktiviert." % route_role)
			return ""
		endpoint_id = region_id
	return endpoint_id
