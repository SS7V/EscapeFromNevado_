#define PERFORMANCE_SEED 29051994
#define PERFORMANCE_PULSE_INTERVAL (0.2 SECONDS)
#define PERFORMANCE_PARTICLE_EVENTS 12
#define PERFORMANCE_FLASH_EVENTS 8
#define PERFORMANCE_SPARK_EVENTS 4

/area/testroom/performance
	name = "Performance Test Room"

SUBSYSTEM_DEF(performance_scene)
	name = "Performance Scene"
	init_order = INIT_ORDER_PROFILER + 1
	flags = SS_NO_FIRE

	var/turf/viewpoint
	var/observe = FALSE

/datum/controller/subsystem/performance_scene/Initialize()
	var/scene = world.params["scene"]
	if(scene != "particles" && scene != "effects")
		CRASH("Select a performance scene: particles or effects")
	observe = world.params["observe"] == "1"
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
	viewer.mob = new /mob/dead/observer(viewpoint)
	viewer.mob.forceMove(viewpoint)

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
	var/clustered = world.params["clustered"] == "1"
	var/site_start = clustered ? 16 : 11
	var/site_end = clustered ? 18 : 22
	var/list/sites = list()
	for(var/x in site_start to site_end step 2)
		for(var/y in site_start to site_end step 2)
			sites += locate(x, y, z)
	var/list/obj/machinery/light/broken/fixtures = list()
	var/obj/projectile/impact
	var/run_fixture_callbacks = FALSE
	if(scene == "particles")
		impact = new
	else
		for(var/turf/tile as anything in sites)
			fixtures += new /obj/machinery/light/broken(tile)
		var/obj/machinery/light/broken/first_fixture = fixtures[1]
		if(!first_fixture.has_power())
			CRASH("The effect scene requires powered fixtures")
		run_fixture_callbacks = hascall(first_fixture, "broken_sparks")
	if(observe)
		for(var/client/viewer in GLOB.clients)
			move_observer(viewer)
		log_world("Performance scene ready for a DreamSeeker client")
		UNTIL(length(GLOB.clients))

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
	while(TRUE)
		if(isnull(start_wall) && world.time >= start_tick)
			start_tick = world.time
			start_counts = subsystem_counts()
			first_pulse = pulse
			log_runtime("Performance scene measurement started: [scene]")
			if(collect_profile)
				world.Profile(PROFILE_RESTART)
			start_wall = REALTIMEOFDAY
		if(world.time >= start_tick + duration)
			break
		if(!isnull(start_wall) && !(pulse % 5))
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

		if(impact)
			for(var/index in 1 to PERFORMANCE_PARTICLE_EVENTS)
				var/turf/tile = sites[1 + ((pulse * PERFORMANCE_PARTICLE_EVENTS + index - 1) % sites.len)]
				impact.Angle = (pulse + index) * 45 % 360
				tile.visual_effect(impact, index % 2 ? "spark" : "wood")
		else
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
	if((impact && !peak_visible_holders) || (!impact && !peak_visible_effects))
		CRASH("No effects from the workload were visible during measurement")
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
		"particle_impacts" = impact ? measured_pulses * PERFORMANCE_PARTICLE_EVENTS : 0,
		"muzzle_flashes" = impact ? 0 : measured_pulses * PERFORMANCE_FLASH_EVENTS,
		"laser_impacts" = impact ? 0 : measured_pulses * PERFORMANCE_FLASH_EVENTS,
		"fixture_callbacks" = run_fixture_callbacks ? measured_pulses * PERFORMANCE_SPARK_EVENTS : 0,
		"peak_visible_holders" = peak_visible_holders,
		"peak_impact_smoke" = peak_impact_smoke,
		"peak_visible_effects" = peak_visible_effects,
		"peak_sparks" = peak_sparks,
		"subsystem_fires" = end_counts,
	)
	WRITE_FILE(file("[GLOB.log_directory]/scene-metrics.json"), json_encode(metrics))
	del(world)

/datum/controller/subsystem/performance_scene/proc/subsystem_counts()
	return list("overlays" = SSoverlays.times_fired, "timer" = SStimer.times_fired, "garbage" = SSgarbage.times_fired)

#undef PERFORMANCE_SEED
#undef PERFORMANCE_PULSE_INTERVAL
#undef PERFORMANCE_PARTICLE_EVENTS
#undef PERFORMANCE_FLASH_EVENTS
#undef PERFORMANCE_SPARK_EVENTS
