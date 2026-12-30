// rust_g.dm - DM API for rust_g extension library
//
// To configure, create a `rust_g.config.dm` and set what you care about from
// the following options:
//
// #define RUST_G "path/to/rust_g"
// Override the .dll/.so detection logic with a fixed path or with detection
// logic of your own.
//
// #define RUSTG_OVERRIDE_BUILTINS
// Enable replacement rust-g functions for certain builtins. Off by default.

#ifndef RUST_G
// Default automatic RUST_G detection.
// On Windows, looks in the standard places for `rust_g.dll`.
// On Linux, looks in `.`, `$LD_LIBRARY_PATH`, and `~/.byond/bin` for either of
// `librust_g.so` (preferred) or `rust_g` (old).

/* This comment bypasses grep checks */ /var/__rust_g

/proc/__detect_rust_g()
	if (world.system_type == UNIX)
		if (fexists("./librust_g.so"))
			// No need for LD_LIBRARY_PATH badness.
			return __rust_g = "./librust_g.so"
		else if (fexists("./rust_g"))
			// Old dumb filename.
			return __rust_g = "./rust_g"
		else if (fexists("[world.GetConfig("env", "HOME")]/.byond/bin/rust_g"))
			// Old dumb filename in `~/.byond/bin`.
			return __rust_g = "rust_g"
		else
			// It's not in the current directory, so try others
			return __rust_g = "librust_g.so"
	else
		return __rust_g = "rust_g"

#define RUST_G (__rust_g || __detect_rust_g())
#endif

/// Gets the version of rust_g
/proc/rustg_get_version() return LIBCALL(RUST_G, "get_version")()

/**
 * This proc generates a cellular automata noise grid which can be used in procedural generation methods.
 *
 * Returns a single string that goes row by row, with values of 1 representing an alive cell, and a value of 0 representing a dead cell.
 *
 * Arguments:
 * * percentage: The chance of a turf starting closed
 * * smoothing_iterations: The amount of iterations the cellular automata simulates before returning the results
 * * birth_limit: If the number of neighboring cells is higher than this amount, a cell is born
 * * death_limit: If the number of neighboring cells is lower than this amount, a cell dies
 * * width: The width of the grid.
 * * height: The height of the grid.
 */
#define rustg_cnoise_generate(percentage, smoothing_iterations, birth_limit, death_limit, width, height) \
	LIBCALL(RUST_G, "cnoise_generate")(percentage, smoothing_iterations, birth_limit, death_limit, width, height)

#define rustg_dmi_strip_metadata(fname) LIBCALL(RUST_G, "dmi_strip_metadata")(fname)
#define rustg_dmi_create_png(path, width, height, data) LIBCALL(RUST_G, "dmi_create_png")(path, width, height, data)
#define rustg_dmi_resize_png(path, width, height, resizetype) LIBCALL(RUST_G, "dmi_resize_png")(path, width, height, resizetype)

#define rustg_file_read(fname) LIBCALL(RUST_G, "file_read")(fname)
#define rustg_file_exists(fname) LIBCALL(RUST_G, "file_exists")(fname)
#define rustg_file_write(text, fname) LIBCALL(RUST_G, "file_write")(text, fname)
#define rustg_file_append(text, fname) LIBCALL(RUST_G, "file_append")(text, fname)

#ifdef RUSTG_OVERRIDE_BUILTINS
	#define file2text(fname) rustg_file_read("[fname]")
	#define text2file(text, fname) rustg_file_append(text, "[fname]")
#endif

/proc/rustg_git_revparse(rev)
	var/result = LIBCALL(RUST_G, "rg_git_revparse")(rev)
	if(findtext(result, "failed to open repository:") != 1)
		return result

/proc/rustg_git_commit_date(rev)
	var/result = LIBCALL(RUST_G, "rg_git_commit_date")(rev, "%F")
	if(findtext(result, "failed to open repository:") != 1)
		return result

#define RUSTG_HTTP_METHOD_GET "get"
#define RUSTG_HTTP_METHOD_PUT "put"
#define RUSTG_HTTP_METHOD_DELETE "delete"
#define RUSTG_HTTP_METHOD_PATCH "patch"
#define RUSTG_HTTP_METHOD_HEAD "head"
#define RUSTG_HTTP_METHOD_POST "post"
#define rustg_http_request_blocking(method, url, body, headers, options) LIBCALL(RUST_G, "http_request_blocking")(method, url, body, headers, options)
#define rustg_http_request_async(method, url, body, headers, options) LIBCALL(RUST_G, "http_request_async")(method, url, body, headers, options)
#define rustg_http_check_request(req_id) LIBCALL(RUST_G, "http_check_request")(req_id)

#define RUSTG_JOB_NO_RESULTS_YET "NO RESULTS YET"
#define RUSTG_JOB_NO_SUCH_JOB "NO SUCH JOB"
#define RUSTG_JOB_ERROR "JOB PANICKED"

#define rustg_json_is_valid(text) (LIBCALL(RUST_G, "json_is_valid")(text) == "true")

#define rustg_log_write(fname, text, format) LIBCALL(RUST_G, "log_write")(fname, text, format, "")
/proc/rustg_log_close_all() return LIBCALL(RUST_G, "log_close_all")()

#define rustg_noise_get_at_coordinates(seed, x, y) LIBCALL(RUST_G, "noise_get_at_coordinates")(seed, x, y)

/// One static graph per DreamDaemon. rust-g appends on registration and compares goals by XY.
/// Node IDs are zero-based. Edges are directed, so include both directions for two-way travel.
/proc/rustg_register_nodes_astar(list/nodes)
	var/static/registered = 0
	if(registered || !islist(nodes) || !length(nodes))
		return 0
	var/list/positions = list()
	for(var/i in 1 to length(nodes))
		var/list/node = nodes[i]
		if(!islist(node) || !isnum(node["unique_id"]) || node["unique_id"] != i - 1)
			return 0
		for(var/axis in list("x", "y", "z"))
			var/value = node[axis]
			if(!isnum(value) || value < 0 || value > 32767 || round(value) != value)
				return 0
		var/position = "[node["x"]],[node["y"]],[node["z"]]"
		if(positions[position])
			return 0
		positions[position] = 1
		var/list/links = node["connected_nodes_id"]
		if(!islist(links))
			return 0
		var/list/seen = list()
		for(var/id in links)
			if(!isnum(id) || id != round(id) || id < 0 || id >= length(nodes) || id == i - 1 || seen["[id]"])
				return 0
			var/list/neighbor = nodes[id + 1]
			if(!islist(neighbor) || neighbor["z"] != node["z"])
				return 0
			seen["[id]"] = 1
	registered = LIBCALL(RUST_G, "register_nodes_astar")(json_encode(nodes)) == "1"
	return registered

/// Return IDs in travel order, including both endpoints. Missing or unreachable nodes return null.
/proc/rustg_generate_path_astar(start_id, goal_id)
	if(!isnum(start_id) || !isnum(goal_id))
		return null
	var/result = LIBCALL(RUST_G, "generate_path_astar")("[start_id]", "[goal_id]")
	if(copytext(result, 1, 2) != "\[")
		return null
	var/list/path = json_decode(result)
	if(!length(path) || path[1] != goal_id || path[length(path)] != start_id)
		return null
	var/list/route = list()
	for(var/i = length(path), i >= 1, i--)
		route += path[i]
	return route

#define rustg_sql_connect_pool(options) LIBCALL(RUST_G, "sql_connect_pool")(options)
#define rustg_sql_query_async(handle, query, params) LIBCALL(RUST_G, "sql_query_async")(handle, query, params)
#define rustg_sql_query_blocking(handle, query, params) LIBCALL(RUST_G, "sql_query_blocking")(handle, query, params)
#define rustg_sql_connected(handle) LIBCALL(RUST_G, "sql_connected")(handle)
#define rustg_sql_disconnect_pool(handle) LIBCALL(RUST_G, "sql_disconnect_pool")(handle)
#define rustg_sql_check_query(job_id) LIBCALL(RUST_G, "sql_check_query")("[job_id]")

/proc/rustg_read_toml_file(path)
	var/list/result = json_decode(LIBCALL(RUST_G, "toml_file_to_json")(path) || "null")
	if(result && result["success"])
		return json_decode(result["content"])

#define rustg_url_encode(text) LIBCALL(RUST_G, "url_encode")("[text]")
#define rustg_url_decode(text) LIBCALL(RUST_G, "url_decode")(text)

#ifdef RUSTG_OVERRIDE_BUILTINS
	#define url_encode(text) rustg_url_encode(text)
	#define url_decode(text) rustg_url_decode(text)
#endif

