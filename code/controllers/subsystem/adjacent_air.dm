SUBSYSTEM_DEF(adjacent_air)
	name = "Atmos Adjacency"
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	wait = 10
	priority = FIRE_PRIORITY_ATMOS_ADJACENCY
	var/list/queue = list()
	var/list/currentrun = list()
	var/currentrun_index = 1

/// Update a pending goal in place. Already processed turfs rejoin at the tail.
/datum/controller/subsystem/adjacent_air/proc/enqueue_turf(turf/target, goal)
	var/list/pending = currentrun[target] ? currentrun : queue
#ifdef TESTING
	if(pending[target])
		GLOB.atmos_adjacent_savings[1]++
		return
	GLOB.atmos_adjacent_savings[2]++
#endif
	pending[target] = goal

/datum/controller/subsystem/adjacent_air/stat_entry(msg)
#ifdef TESTING
	msg = "P:[length(queue) + length(currentrun) - currentrun_index + 1], S:[GLOB.atmos_adjacent_savings[1]], T:[GLOB.atmos_adjacent_savings[2]]"
#else
	msg = "P:[length(queue) + length(currentrun) - currentrun_index + 1]"
#endif
	return ..()

/datum/controller/subsystem/adjacent_air/Initialize()
	while(length(queue) || length(currentrun))
		fire(mc_check = FALSE)
	return ..()

/datum/controller/subsystem/adjacent_air/fire(resumed = FALSE, mc_check = TRUE)
	while(currentrun_index <= length(currentrun) || length(queue))
		if(currentrun_index > length(currentrun))
			currentrun = queue
			queue = list()
			currentrun_index = 1

		var/turf/currT = currentrun[currentrun_index++]
		var/goal = currentrun[currT]
		currentrun[currT] = null
		if(currentrun_index > length(currentrun))
			currentrun.Cut()
			currentrun_index = 1

		currT.immediate_calculate_adjacent_turfs()
		if(goal == MAKE_ACTIVE)
			SSair.add_to_active(currT)
		else if(goal == KILL_EXCITED)
			SSair.add_to_active(currT, TRUE)

		if(mc_check)
			if(MC_TICK_CHECK)
				break
		else
			CHECK_TICK
