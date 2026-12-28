/* This is an attempt to make some easily reusable "particle" type effect, to stop the code
constantly having to be rewritten. An item like the jetpack that uses the ion_trail_follow system, just has one
defined, then set up when it is created with New(). Then this same system can just be reused each time
it needs to create more trails.A beaker could have a steam_trail_follow system set up, then the steam
would spawn and follow the beaker, even if it is carried or thrown.
*/


/obj/effect/particle_effect
	name = "particle effect"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	pass_flags = PASSTABLE | PASSGRILLE
	anchored = TRUE

/obj/effect/particle_effect/Initialize(mapload)
	. = ..()
	GLOB.cameranet.updateVisibility(src)

/obj/effect/particle_effect/Destroy()
	GLOB.cameranet.updateVisibility(src)
	return ..()

/obj/effect/particle_effect/newtonian_move() // Prevents effects from getting registered for SSspacedrift
	return TRUE

/datum/effect_system
	var/number = 3
	var/cardinals = FALSE
	var/turf/location
	var/atom/holder
	var/effect_type
	var/total_effects = 0
	var/autocleanup = FALSE //will delete itself after use

/datum/effect_system/Destroy()
	holder = null
	location = null
	return ..()

/datum/effect_system/proc/set_up(n = 3, c = FALSE, loca)
	if(n > 10)
		n = 10
	number = n
	cardinals = c
	if(isturf(loca))
		location = loca
	else
		location = get_turf(loca)

/datum/effect_system/proc/attach(atom/atom)
	holder = atom

/datum/effect_system/proc/start()
	if(QDELETED(src))
		return
	for(var/i in 1 to number)
		if(total_effects > 20)
			return
		INVOKE_ASYNC(src, PROC_REF(generate_effect))

/datum/effect_system/proc/generate_effect()
	if(holder)
		location = get_turf(holder)
	var/obj/effect/E = new effect_type(location)
	total_effects++
	var/direction
	if(cardinals)
		direction = pick(GLOB.cardinals)
	else
		direction = pick(GLOB.alldirs)
	var/steps_amt = pick(1,2,3)
	for(var/j in 1 to steps_amt)
		sleep(5)
		step(E,direction)
	if(!QDELETED(src))
		addtimer(CALLBACK(src, PROC_REF(decrement_total_effect)), 20)

/datum/effect_system/proc/decrement_total_effect()
	total_effects--
	if(autocleanup && total_effects <= 0)
		qdel(src)

// Bound visual allocations when the master controller cannot keep up with cleanup.
#define MAX_PENDING_PARTICLE_GROUPS 512

SUBSYSTEM_DEF(particle_cleanup)
	name = "Particle Cleanup"
	flags = SS_TICKER | SS_NO_INIT
	wait = 1
	priority = FIRE_PRIORITY_OVERLAYS

	/// Holder groups ordered by their visual expiry time.
	var/list/obj/effect/abstract/particle_holder/pending = list()

/datum/controller/subsystem/particle_cleanup/Recover()
	pending = SSparticle_cleanup.pending

/datum/controller/subsystem/particle_cleanup/proc/track(obj/effect/abstract/particle_holder/holder, duration)
	var/pending_count = length(pending)
	if(pending_count && (pending_count >= MAX_PENDING_PARTICLE_GROUPS || !pending[pending_count]))
		pending.Remove(null)
		pending_count = length(pending)
	if(pending_count >= MAX_PENDING_PARTICLE_GROUPS)
		return FALSE
	holder.cleanup_at = world.time + duration
	var/obj/effect/abstract/particle_holder/last = pending_count ? pending[pending_count] : null
	if(!last || last.cleanup_at <= holder.cleanup_at)
		pending += holder
	else
		pending.Remove(null)
		BINARY_INSERT(holder, pending, /obj/effect/abstract/particle_holder, holder, cleanup_at, COMPARE_KEY)
	return TRUE

/datum/controller/subsystem/particle_cleanup/fire(resumed)
	var/now = world.time
	var/processed = 0
	for(var/index in 1 to length(pending))
		var/obj/effect/abstract/particle_holder/holder = pending[index]
		if(holder && holder.cleanup_at > now)
			break
		processed = index
		if(!QDELETED(holder))
			qdel(holder)
		if(MC_TICK_CHECK)
			break
	if(processed)
		pending.Cut(1, processed + 1)

#undef MAX_PENDING_PARTICLE_GROUPS


///objects can only have one particle on them at a time, so we use these abstract effects to hold and display the effects. You know, so multiple particle effects can exist at once.
///also because some objects do not display particles due to how their visuals are built
/obj/effect/abstract/particle_holder
	anchored = TRUE
	mouse_opacity = 0
	appearance_flags = KEEP_APART|TILE_BOUND
	/// Earliest time the particle cleanup subsystem may delete this holder.
	var/cleanup_at
	/// A second emitter with the same lifetime, deleted with this holder.
	var/obj/effect/abstract/particle_holder/paired_emitter

/// A zero duration lets a paired holder own this emitter's cleanup.
/obj/effect/abstract/particle_holder/Initialize(mapload, particle_path = null, duration = 0.5 SECONDS)
	. = ..()
	if(!loc)
		return INITIALIZE_HINT_QDEL
	if(duration && !SSparticle_cleanup.track(src, duration))
		return INITIALIZE_HINT_QDEL
	particles = new particle_path

/obj/effect/abstract/particle_holder/Destroy(force)
	if(paired_emitter)
		QDEL_NULL(paired_emitter)
	QDEL_NULL(particles)
	return ..()
