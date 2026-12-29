/**
 * This element allows for items to interact with liquids on turfs.
 */
/datum/element/liquids_interaction
	element_flags = ELEMENT_BESPOKE | ELEMENT_DETACH
	id_arg_index = 2
	/// Proc called on the item that interacts with the liquids.
	var/interaction_proc

/datum/element/liquids_interaction/Attach(datum/target, on_interaction_callback)
	if(!isitem(target))
		return ELEMENT_INCOMPATIBLE
	. = ..()
	interaction_proc = on_interaction_callback
	RegisterSignal(target, COMSIG_ITEM_AFTERATTACK, PROC_REF(on_afterattack)) //The only signal allowing item -> turf interaction

/datum/element/liquids_interaction/Detach(datum/target)
	UnregisterSignal(target, COMSIG_ITEM_AFTERATTACK)
	return ..()

/datum/element/liquids_interaction/proc/on_afterattack(obj/item/source, atom/target, mob/user)
	SIGNAL_HANDLER

	if(!isturf(target))
		return
	var/turf/turf_target = target
	if(!turf_target.liquids)
		return
	if(call(source, interaction_proc)(source, target, user, turf_target.liquids))
		return COMPONENT_CANCEL_ATTACK_CHAIN
