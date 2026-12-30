#define PERFORMANCE_SEED 29051994
#define PERFORMANCE_PULSE_INTERVAL (0.2 SECONDS)
#define PERFORMANCE_PARTICLE_EVENTS 12
#define PERFORMANCE_FLASH_EVENTS 8
#define PERFORMANCE_SPARK_EVENTS 4

/datum/hud/ghost/performance
	uses_film_grain = FALSE

/datum/hud/ghost/performance/apply_parallax_pref(mob/viewmob)
	var/mob/screenmob = viewmob || mymob
	var/client/C = screenmob?.client
	if(!C)
		return FALSE
	C.parallax_throttle = FALSE
	C.parallax_layers_max = 5
	return TRUE

/mob/dead/observer/performance
	hud_type = /datum/hud/ghost/performance

/area/testroom/performance
	name = "Performance Test Room"

SUBSYSTEM_DEF(performance_scene)
	name = "Performance Scene"
	init_order = INIT_ORDER_PROFILER + 1
	flags = SS_NO_FIRE

	var/turf/viewpoint
	var/observe = FALSE
	var/scene
	var/list/render_features = list()
	var/render_client_view
	var/wall_masks = 0
	var/client/camera_client

/datum/controller/subsystem/performance_scene/Initialize()
	var/scene = world.params["scene"]
	if(scene != "particles" && scene != "effects" && scene != "render")
		CRASH("Select a performance scene: particles, effects, or render")
	src.scene = scene
	observe = world.params["observe"] == "1"
	if(scene == "render")
		if(!observe)
			CRASH("Render performance scene requires observe mode")
		render_features = list()
		var/list/allowed_features = list("filters", "idle", "fov", "parallax", "particles", "tgui", "corridor", "minimal", "noshadows", "shortshadows", "camera", "shots")
		var/list/requested_features = list()
		var/raw_features = world.params["features"]
		if(raw_features)
			for(var/raw_feature in splittext(raw_features, ","))
				var/feature = trim(raw_feature)
				if(!length(feature))
					continue
				if(!(feature in allowed_features))
					CRASH("Unknown render feature '[feature]'")
				requested_features[feature] = TRUE
		if(requested_features["idle"] && requested_features["filters"])
			CRASH("Choose either idle or filters")
		if(length(requested_features & list("minimal", "noshadows", "shortshadows")) > 1)
			CRASH("Choose one shadow configuration")
		if(requested_features["minimal"] && (requested_features["filters"] || requested_features["idle"] || requested_features["fov"]))
			CRASH("Minimal mode strips HUD filters")
		for(var/allowed_feature in allowed_features)
			if(requested_features[allowed_feature])
				render_features += allowed_feature
	if(observe)
		RegisterSignal(SSdcs, COMSIG_GLOB_CLIENT_CONNECT, PROC_REF(observe_scene))
	else
		SSearly_assets.flags |= SS_NO_INIT
		SSassets.flags |= SS_NO_INIT
	Master.sleep_offline_after_initializations = FALSE
	SSticker.can_fire = FALSE
	INVOKE_ASYNC(src, PROC_REF(run_scene), scene)
	return ..()

/datum/controller/subsystem/performance_scene/proc/observe_scene(datum/source, client/viewer)
	SIGNAL_HANDLER
	if(viewpoint && !isobserver(viewer.mob))
		INVOKE_ASYNC(src, PROC_REF(move_observer), viewer)

/datum/controller/subsystem/performance_scene/proc/move_observer(client/viewer)
	if(!viewer)
		return
	if(scene == "render")
		viewer.mob = new /mob/dead/observer/performance(viewpoint)
	else
		viewer.mob = new /mob/dead/observer(viewpoint)
	viewer.mob.forceMove(viewpoint)

/datum/controller/subsystem/performance_scene/proc/prepare_render_client(client/viewer)
	if(!viewer)
		CRASH("Render performance scene requires a connected client")
	UNTIL(viewer.mob)
	if(!istype(viewer.mob, /mob/dead/observer/performance))
		move_observer(viewer)
	UNTIL(istype(viewer.mob, /mob/dead/observer/performance))
	var/mob/dead/observer/performance/observer = viewer.mob
	observer.forceMove(viewpoint)
	viewer.view = "15x15"
	render_client_view = viewer.view
	if(!observer.hud_used)
		observer.create_mob_hud()
	if(!observer.hud_used)
		CRASH("Performance observer HUD did not initialize")
	observer.hud_used.show_hud(HUD_STYLE_STANDARD)
	if(!observer.hud_used)
		CRASH("Performance observer HUD was not available after show_hud")

	var/atom/movable/screen/plane_master/game_world/game_world_master = locate(/atom/movable/screen/plane_master/game_world) in viewer.screen
	var/atom/movable/screen/plane_master/game_world_bloom/bloom_master = locate(/atom/movable/screen/plane_master/game_world_bloom) in viewer.screen
	var/atom/movable/screen/plane_master/rendering_plate/game_world_processing/processing_master = locate(/atom/movable/screen/plane_master/rendering_plate/game_world_processing) in viewer.screen
	if(!game_world_master)
		CRASH("Render scene filters require a game_world plane master")
	if(!bloom_master)
		CRASH("Render scene filters require a game_world_bloom plane master")
	if(!processing_master)
		CRASH("Render scene filters require a game_world_processing plane master")
	var/list/render_filter_names = list("AO", "AO2", "AO3", "AO4", "bloom", "black", "red", "green", "blue")
	for(var/filter_name in render_filter_names)
		game_world_master.remove_filter(filter_name)
		bloom_master.remove_filter(filter_name)
		if(!("idle" in render_features))
			processing_master.remove_filter(filter_name)
	if(("filters" in render_features) || ("idle" in render_features))
		game_world_master.add_filter("AO", 1, GENERAL_AMBIENT_OCCLUSION1)
		game_world_master.add_filter("AO2", 2, GENERAL_AMBIENT_OCCLUSION2)
		game_world_master.add_filter("AO3", 3, GENERAL_AMBIENT_OCCLUSION3)
		game_world_master.add_filter("AO4", 4, GENERAL_AMBIENT_OCCLUSION4)
		bloom_master.add_filter("bloom", 1, GENERAL_BLOOM)
	if("filters" in render_features)
		processing_master.add_filter("black", 1, layering_filter(render_source = RENDER_PLANE_GAME_RENDER_TARGET, color = "#000000FF"))
		processing_master.add_filter("red", 2, layering_filter(render_source = RENDER_PLANE_GAME_RENDER_TARGET, color = "#FF000001"))
		processing_master.add_filter("green", 3, layering_filter(render_source = RENDER_PLANE_GAME_RENDER_TARGET, color = "#00FF0001"))
		processing_master.add_filter("blue", 4, layering_filter(render_source = RENDER_PLANE_GAME_RENDER_TARGET, color = "#0000FF01"))

	if(world.params["verify-render"] == "1")
		verify_render(observer, processing_master)
	world.log << "Render processing filters at scene start: [length(processing_master.filters)]"
	var/atom/movable/screen/fov_holder/existing_fov = observer.hud_used.fov_holder
	if(existing_fov)
		viewer.screen -= existing_fov
		observer.hud_used.fov_holder = null
		qdel(existing_fov)
	if("fov" in render_features)
		var/atom/movable/screen/fov_holder/holder = new()
		holder.hud = observer.hud_used
		holder.dir = observer.dir
		holder.screen_loc = ui_fov
		holder.icon_state = "[FOV_90_DEGREES]"
		var/image/shadow_mask = image('modular_septic/icons/hud/fov_15x15.dmi', holder, "[FOV_90_DEGREES]")
		shadow_mask.plane = FIELD_OF_VISION_MASK_PLANE
		shadow_mask.layer = FIELD_OF_VISION_MASK_LAYER
		holder.add_overlay(shadow_mask)
		var/image/visual_shadow = image('modular_septic/icons/hud/fov_15x15.dmi', holder, "[FOV_90_DEGREES]")
		visual_shadow.plane = ABOVE_LIGHTING_PLANE
		visual_shadow.layer = FIELD_OF_VISION_MASK_LAYER
		visual_shadow.alpha = 89
		holder.add_overlay(visual_shadow)
		viewer.screen += holder
		observer.hud_used.fov_holder = holder

	if("parallax" in render_features)
		observer.hud_used.update_parallax_pref(viewer.mob)
		if(!length(viewer.parallax_layers))
			CRASH("Render scene parallax feature did not create any parallax layers")
	else
		observer.hud_used.remove_parallax(viewer.mob)

	if("tgui" in render_features)
		if(!viewer.prefs)
			CRASH("Render scene TGUI feature requires client preferences")
		viewer.prefs.ui_interact(viewer.mob)

	if("corridor" in render_features)
		// Avoid dependence on the local player's saved AO preference.
		var/atom/movable/screen/plane_master/runechat/chat = locate() in viewer.screen
		chat.remove_filter(list("AO", "AO2", "AO3", "AO4"))
	if("camera" in render_features)
		camera_client = viewer
	configure_shadow_test(viewer)
	var/applied_features = length(render_features) ? jointext(render_features, ", ") : "none"
	log_world("Performance render features: [applied_features]")

/// Observer-only experiments. Never change live players' occlusion or sight.
/datum/controller/subsystem/performance_scene/proc/configure_shadow_test(client/viewer)
	var/minimal = ("minimal" in render_features)
	var/short_chain = ("shortshadows" in render_features)
	for(var/atom/movable/screen/plane_master/master in viewer.screen.Copy())
		if(minimal)
			master.clear_filters()
		if(!istype(master, /atom/movable/screen/plane_master/wall_fov))
			continue
		if(minimal || ("noshadows" in render_features) || (short_chain && (master.plane == WALLS_FOV_PLANE_7 || master.plane == WALLS_FOV_PLANE_8)))
			viewer.screen -= master
			if(master.relay)
				viewer.screen -= master.relay
		else if(short_chain && master.plane == WALLS_FOV_PLANE_9)
			master.clear_filters()
			master.filters += filter(type = "layer", render_source = WALLS_FOV_PLANE_6_RENDER_TARGET)
			master.filters += filter(type = "blur", size = 1)

/datum/controller/subsystem/performance_scene/proc/render_counts(client/viewer)
	var/total = 0
	var/shadows = 0
	var/planes = 0
	for(var/atom/movable/screen/plane_master/master in viewer.screen)
		total += length(master.filters)
		if(istype(master, /atom/movable/screen/plane_master/wall_fov))
			planes++
			shadows += length(master.filters)
	return list("filters" = total, "shadow_filters" = shadows, "shadow_planes" = planes)

/// Exercise the production HUD before sampling. Keep the fixture compatible with older baselines.
/datum/controller/subsystem/performance_scene/proc/verify_render(mob/observer, atom/movable/screen/plane_master/plate)
	var/datum/hud/hud = observer.hud_used
	if(length(plate.filters))
		CRASH("Expected an idle processing plate")
	hud.update_chromatic_aberration(intensity = 1, time = 2, red_x = 1, blue_x = -1)
	if(length(plate.filters) != 4 || !plate.get_filter("black") || !plate.get_filter("red") || !plate.get_filter("green") || !plate.get_filter("blue"))
		CRASH("Missing chromatic filters")
	hud.update_chromatic_aberration(intensity = 0, time = 3)
	if(!plate.get_filter("red"))
		CRASH("Filters removed before fade completed")
	hud.update_chromatic_aberration(intensity = 2, time = 2, red_x = 2, blue_x = -2)
	sleep(1 SECONDS)
	if(length(plate.filters) != 4 || plate.filter_data["red"]["x"] != 2)
		CRASH("Interrupted fade cleared the active effect")
	hud.update_chromatic_aberration(intensity = 0, time = 3)
	sleep(1 SECONDS)
	if(length(plate.filters))
		CRASH("Chromatic filters survived fade")
	var/atom/movable/plane_master_controller/controller = hud.plane_master_controllers[PLANE_MASTERS_GAME]
	observer.set_blurriness(1)
	var/list/first_blur = controller.filter_data["eye_blur"]
	observer.set_blurriness(2)
	if(!first_blur || first_blur != controller.filter_data["eye_blur"])
		CRASH("Identical blur radius rebuilt the filter")
	observer.set_blurriness(10)
	for(var/key in controller.controlled_planes)
		var/atom/movable/screen/plane_master/master = controller.controlled_planes[key]
		if(!master.get_filter("eye_blur") || master.filter_data["eye_blur"]["size"] != 1)
			CRASH("Blur radius did not update on [key]")
	observer.set_blurriness(0)
	for(var/key in controller.controlled_planes)
		var/atom/movable/screen/plane_master/master = controller.controlled_planes[key]
		if(master.get_filter("eye_blur"))
			CRASH("Eye blur survived reset on [key]")
	log_world("Render lifecycle checks passed for [length(controller.controlled_planes)] planes")

/datum/controller/subsystem/performance_scene/proc/run_scene(scene)
	sleep(1 SECONDS)
	UNTIL(!Master.current_initializing_subsystem)
	Master.SetRunLevel(RUNLEVEL_GAME)
	var/z = SSmapping.station_start
	viewpoint = locate(17, 17, z)
	var/area/testroom/performance/room = get_area(viewpoint)
	if(!istype(room) || !SSoverlays.initialized)
		CRASH("Performance room or required subsystems did not initialize")

	rand_seed(PERFORMANCE_SEED)
	if("corridor" in render_features)
		for(var/x_coord in 12 to 22)
			for(var/y_coord in list(12, 22))
				var/turf/floor_tile = locate(x_coord, y_coord, z)
				var/turf/wall_tile = floor_tile.ChangeTurf(/turf/closed/wall)
				if(locate(/atom/movable/atom_shadow) in wall_tile)
					wall_masks++
		if(wall_masks != 22)
			CRASH("Expected 22 wall masks, found [wall_masks]")
	var/clustered = world.params["clustered"] == "1"
	var/site_start = clustered ? 16 : 11
	var/site_end = clustered ? 18 : 22
	var/list/sites = list()
	for(var/x in site_start to site_end step 2)
		for(var/y in site_start to site_end step 2)
			sites += locate(x, y, z)
	if(observe)
		for(var/client/viewer in GLOB.clients)
			move_observer(viewer)
		log_world("Performance scene ready for a DreamSeeker client")
		UNTIL(length(GLOB.clients))
		if(scene == "render")
			prepare_render_client(GLOB.clients[1])

	var/list/results
	if(scene == "render" && world.params["sweep"] == "1")
		// Destructive changes to the observer's HUD must come last.
		var/list/phases = list("walls" = list("corridor"), "camera" = list("corridor", "camera"), "fire" = list("corridor", "camera", "shots"), "short" = list("corridor", "shortshadows", "camera"), "unshaded" = list("corridor", "noshadows", "camera"), "minimal" = list("corridor", "minimal", "camera"))
		results = list()
		for(var/phase in phases)
			var/client/viewer = GLOB.clients[1]
			viewer.mob.forceMove(viewpoint)
			render_features = phases[phase]
			camera_client = ("camera" in render_features) ? viewer : null
			configure_shadow_test(viewer)
			rand_seed(PERFORMANCE_SEED)
			results[phase] = measure_workload(scene, sites, z, phase)
	else
		results = measure_workload(scene, sites, z, scene)
	WRITE_FILE(file("[GLOB.log_directory]/scene-metrics.json"), json_encode(results))
	if(scene == "render" && ("tgui" in render_features))
		for(var/client/viewer in GLOB.clients)
			SStgui.close_user_uis(viewer.mob, viewer.prefs)
	del(world)

/datum/controller/subsystem/performance_scene/proc/measure_workload(scene, list/sites, z, phase)
	var/list/obj/machinery/light/broken/fixtures = list()
	var/obj/projectile/impact
	var/run_fixture_callbacks = FALSE
	var/run_particles = scene == "particles"
	if(scene == "render" && ("particles" in render_features))
		run_particles = TRUE
	var/run_effects = scene == "effects" || ("shots" in render_features)
	if(run_particles)
		impact = new
	if(scene == "effects")
		for(var/turf/tile as anything in sites)
			fixtures += new /obj/machinery/light/broken(tile)
		var/obj/machinery/light/broken/first_fixture = fixtures[1]
		if(!first_fixture.has_power())
			CRASH("The effect scene requires powered fixtures")
		run_fixture_callbacks = hascall(first_fixture, "broken_sparks")
	var/warmup = text2num(world.params["warmup"]) SECONDS
	var/duration = text2num(world.params["seconds"]) SECONDS
	var/collect_profile = world.params["profile"] == "1"
	var/next_pulse = world.time
	var/start_tick = world.time + warmup
	var/start_wall
	var/list/start_counts
	var/pulse = 0
	var/first_pulse
	var/peak_visible_holders = 0
	var/peak_impact_smoke = 0
	var/peak_visible_effects = 0
	var/peak_sparks = 0
	var/camera_steps = 0
	while(TRUE)
		if(isnull(start_wall) && world.time >= start_tick)
			start_tick = world.time
			start_counts = subsystem_counts()
			first_pulse = pulse
			log_runtime("Performance scene measurement started: [phase]")
			if(collect_profile)
				world.Profile(PROFILE_RESTART)
			start_wall = REALTIMEOFDAY
		if(world.time >= start_tick + duration)
			break
		if(!isnull(start_wall) && !(pulse % 5) && (run_particles || run_effects))
			var/holders = 0
			var/impact_smoke = 0
			var/effects = 0
			var/sparks = 0
			for(var/turf/tile as anything in sites)
				for(var/obj/effect/abstract/particle_holder/holder in tile)
					if(holder.particles)
						holders++
						if(istype(holder.particles, /particles/impact_smoke))
							impact_smoke++
				for(var/obj/effect/temp_visual/visual in tile)
					effects++
			// Sparks move off the emission tiles during their lifetimes.
			for(var/obj/effect/particle_effect/sparks/spark in range(8, viewpoint))
				sparks++
			peak_visible_holders = max(peak_visible_holders, holders)
			peak_impact_smoke = max(peak_impact_smoke, impact_smoke)
			peak_visible_effects = max(peak_visible_effects, effects)
			peak_sparks = max(peak_sparks, sparks)

		if(camera_client)
			var/offset = abs((pulse % 8) - 4) - 2
			var/turf/destination = locate(17 + offset, 17, z)
			if(!destination || (camera_client.mob.loc == destination))
				CRASH("Invalid camera path")
			camera_client.mob.forceMove(destination)
			if(camera_client.mob.loc != destination)
				CRASH("Observer did not reach camera position")
			if(!isnull(start_wall))
				camera_steps++
		if(run_particles)
			for(var/index in 1 to PERFORMANCE_PARTICLE_EVENTS)
				var/turf/tile = sites[1 + ((pulse * PERFORMANCE_PARTICLE_EVENTS + index - 1) % sites.len)]
				impact.Angle = (pulse + index) * 45 % 360
				tile.visual_effect(impact, index % 2 ? "spark" : "wood")
		if(run_effects)
			for(var/index in 1 to PERFORMANCE_FLASH_EVENTS)
				var/turf/tile = sites[1 + ((pulse * PERFORMANCE_FLASH_EVENTS + index - 1) % sites.len)]
				new /obj/effect/temp_visual/dir_setting/firing_effect(tile, GLOB.cardinals[1 + index % 4])
				new /obj/effect/temp_visual/impact_effect/red_laser(tile, 8, 8)
			if(run_fixture_callbacks)
				for(var/index in 1 to PERFORMANCE_SPARK_EVENTS)
					var/obj/machinery/light/broken/fixture = fixtures[1 + ((pulse * PERFORMANCE_SPARK_EVENTS + index - 1) % fixtures.len)]
					call(fixture, "broken_sparks")()
		pulse++
		next_pulse += PERFORMANCE_PULSE_INTERVAL
		sleep(max(next_pulse - world.time, world.tick_lag))

	var/elapsed_wall = (REALTIMEOFDAY - start_wall) / (1 SECONDS)
	var/elapsed_game = (world.time - start_tick) / (1 SECONDS)
	log_runtime("Performance scene measurement ended: [phase]")
	if(collect_profile)
		var/profile_data = world.Profile(PROFILE_REFRESH, format = "json")
		world.Profile(PROFILE_STOP)
		if(!length(profile_data))
			CRASH("BYOND returned an empty procedure profile")
		WRITE_FILE(file("[GLOB.log_directory]/scene-profile.json"), profile_data)

	var/list/end_counts = subsystem_counts()
	for(var/subsystem in end_counts)
		end_counts[subsystem] -= start_counts[subsystem]
	// An overloaded subsystem may pause through the entire measurement window.
	if((run_particles && !peak_visible_holders) || (run_effects && !peak_visible_effects))
		CRASH("No effects from the workload were visible during measurement")
	if(scene == "render" && !length(GLOB.clients))
		CRASH("Render performance scene requires a connected DreamSeeker client")
	var/measured_pulses = pulse - first_pulse
	var/list/metrics = list(
		"scene" = scene,
		"seed" = PERFORMANCE_SEED,
		"fps" = world.fps,
		"observers" = length(GLOB.clients),
		"wall_seconds" = elapsed_wall,
		"game_seconds" = elapsed_game,
		"pulses" = measured_pulses,
		"sites" = length(sites),
		"pulse_interval_ds" = PERFORMANCE_PULSE_INTERVAL,
		"particle_impacts" = run_particles ? measured_pulses * PERFORMANCE_PARTICLE_EVENTS : 0,
		"muzzle_flashes" = run_effects ? measured_pulses * PERFORMANCE_FLASH_EVENTS : 0,
		"laser_impacts" = run_effects ? measured_pulses * PERFORMANCE_FLASH_EVENTS : 0,
		"fixture_callbacks" = run_fixture_callbacks ? measured_pulses * PERFORMANCE_SPARK_EVENTS : 0,
		"peak_visible_holders" = peak_visible_holders,
		"peak_impact_smoke" = peak_impact_smoke,
		"peak_visible_effects" = peak_visible_effects,
		"peak_sparks" = peak_sparks,
		"subsystem_fires" = end_counts,
	)
	if(scene == "render")
		metrics["features"] = render_features
		metrics["wall_masks"] = wall_masks
		metrics["render_counts"] = render_counts(GLOB.clients[1])
		metrics["camera_steps"] = camera_steps
		metrics["client_view"] = render_client_view
	return metrics

/datum/controller/subsystem/performance_scene/proc/subsystem_counts()
	return list("overlays" = SSoverlays.times_fired, "timer" = SStimer.times_fired, "garbage" = SSgarbage.times_fired)

#undef PERFORMANCE_SEED
#undef PERFORMANCE_PULSE_INTERVAL
#undef PERFORMANCE_PARTICLE_EVENTS
#undef PERFORMANCE_FLASH_EVENTS
#undef PERFORMANCE_SPARK_EVENTS
