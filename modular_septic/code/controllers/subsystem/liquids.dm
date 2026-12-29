SUBSYSTEM_DEF(liquids)
	name = "Liquids"
	wait = 1 SECONDS
	flags = SS_KEEP_TIMING
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME

	var/list/active_turfs = list()
	var/list/currentrun_active_turfs = list()

	var/list/active_groups = list()

	var/list/active_immutables = list()

	var/list/evaporation_queue = list()
	var/evaporation_counter = 0 //Only process evaporation on intervals

	var/list/processing_fire = list()
	var/fire_counter = 0 //Only process fires on intervals

	var/list/singleton_immutables = list()

	var/run_type = SSLIQUIDS_RUN_TYPE_TURFS
	/// Snapshot for the current phase; callbacks may change the live lists.
	var/list/phase_queue
	/// Next snapshot entry, including when a pause follows the last entry.
	var/phase_index = 1

/datum/controller/subsystem/liquids/proc/get_immutable(type)
	if(!singleton_immutables[type])
		var/atom/movable/liquid/immutable/new_one = new type()
		singleton_immutables[type] = new_one
	return singleton_immutables[type]

/datum/controller/subsystem/liquids/stat_entry(msg)
	msg += "AT:[active_turfs.len]|AG:[active_groups.len]|AIM:[active_immutables.len]|EQ:[evaporation_queue.len]|PF:[processing_fire.len]"
	return ..()

/datum/controller/subsystem/liquids/fire(resumed = FALSE)
	if(run_type == SSLIQUIDS_RUN_TYPE_TURFS)
		if(isnull(phase_queue))
			currentrun_active_turfs = active_turfs.Copy()
			phase_queue = currentrun_active_turfs
		while(phase_index <= phase_queue.len)
			var/turf/processing = phase_queue[phase_index++]
			if(processing && active_turfs[processing])
				processing.process_liquid_cell()
			if(MC_TICK_CHECK)
				return
		currentrun_active_turfs.Cut()
		finish_phase(SSLIQUIDS_RUN_TYPE_GROUPS)

	if(run_type == SSLIQUIDS_RUN_TYPE_GROUPS)
		if(isnull(phase_queue))
			phase_queue = active_groups.Copy()
		while(phase_index <= phase_queue.len)
			var/datum/liquids_group/liquids_group = phase_queue[phase_index++]
			if(!QDELETED(liquids_group))
				if(liquids_group.dirty)
					liquids_group.share()
					liquids_group.dirty = FALSE
				else if(!liquids_group.amount_of_active_turfs)
					liquids_group.decay_counter++
					if(liquids_group.decay_counter >= LIQUIDS_GROUP_DECAY_TIME)
						//Perhaps check if any turfs in here can spread before removing it? It's not unlikely they would
						liquids_group.break_group()
			if(MC_TICK_CHECK)
				return
		finish_phase(SSLIQUIDS_RUN_TYPE_IMMUTABLES)

	if(run_type == SSLIQUIDS_RUN_TYPE_IMMUTABLES)
		if(isnull(phase_queue))
			phase_queue = active_immutables.Copy()
		while(phase_index <= phase_queue.len)
			var/turf/processing = phase_queue[phase_index++]
			if(processing?.liquids?.immutable && active_immutables[processing])
				processing.process_immutable_liquid()
			if(MC_TICK_CHECK)
				return
		finish_phase(SSLIQUIDS_RUN_TYPE_EVAPORATION)

	if(run_type == SSLIQUIDS_RUN_TYPE_EVAPORATION)
		if(isnull(phase_queue))
			evaporation_counter++
			if(evaporation_counter >= REQUIRED_EVAPORATION_PROCESSES)
				phase_queue = evaporation_queue.Copy()
				evaporation_counter = 0
		while(phase_index <= length(phase_queue))
			var/turf/evaporating = phase_queue[phase_index++]
			if(evaporating?.liquids && evaporation_queue[evaporating] && prob(EVAPORATION_CHANCE))
				evaporating.liquids.process_evaporation()
			if(MC_TICK_CHECK)
				return
		finish_phase(SSLIQUIDS_RUN_TYPE_FIRE)

	if(run_type == SSLIQUIDS_RUN_TYPE_FIRE)
		if(isnull(phase_queue))
			fire_counter++
			if(fire_counter >= REQUIRED_FIRE_PROCESSES)
				phase_queue = processing_fire.Copy()
				fire_counter = 0
		while(phase_index <= length(phase_queue))
			var/turf/processing = phase_queue[phase_index++]
			if(processing?.liquids && processing_fire[processing])
				processing.liquids.process_fire()
			if(MC_TICK_CHECK)
				return
		finish_phase(SSLIQUIDS_RUN_TYPE_TURFS)

/datum/controller/subsystem/liquids/proc/finish_phase(next_phase)
	phase_queue = null
	phase_index = 1
	run_type = next_phase

/datum/controller/subsystem/liquids/proc/add_active_turf(turf/added_turf)
	if(!active_turfs[added_turf])
		active_turfs[added_turf] = TRUE
		if(added_turf.liquids_group)
			added_turf.liquids_group.amount_of_active_turfs++

/datum/controller/subsystem/liquids/proc/remove_active_turf(turf/remove_turf)
	if(active_turfs[remove_turf])
		active_turfs -= remove_turf
		if(remove_turf.liquids_group)
			remove_turf.liquids_group.amount_of_active_turfs--
