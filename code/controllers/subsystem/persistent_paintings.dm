SUBSYSTEM_DEF(persistent_paintings)
	name = "Persistent Paintings"
	init_order = INIT_ORDER_PERSISTENT_PAINTINGS
	flags = SS_NO_FIRE

	/// A list of painting frames that this controls
	var/list/obj/structure/sign/painting/painting_frames = list()

	/// A map of identifiers (such as library) to paintings from paintings.json
	var/list/paintings = list()

/datum/controller/subsystem/persistent_paintings/Initialize(start_timeofday)
	var/json_file = file("data/paintings.json")
	if(fexists(json_file))
		paintings = json_decode(file2text(json_file))

	for(var/obj/structure/sign/painting/painting_frame as anything in painting_frames)
		painting_frame.load_persistent()

	return ..()

/// Resolve the one-based TGUI selection against the current gallery.
/datum/controller/subsystem/persistent_paintings/proc/get_portrait(tab, selected)
	var/static/list/folders = list("library", "library_secure", "library_private")
	if(!isnum(tab) || tab != round(tab) || tab < 1 || tab > folders.len)
		return
	var/folder = folders[tab]
	var/list/gallery = paintings[folder]
	if(!islist(gallery) || !isnum(selected) || selected != round(selected) || selected < 1 || selected > gallery.len)
		return
	var/list/portrait = gallery[selected]
	if(!islist(portrait) || !portrait["md5"])
		return
	var/png = "data/paintings/[folder]/[portrait["md5"]].png"
	if(!fexists(png))
		return
	return list("png" = png, "author" = portrait["author"], "title" = portrait["title"])

/// Saves all persistent paintings
/datum/controller/subsystem/persistent_paintings/proc/save_paintings()
	for(var/obj/structure/sign/painting/painting_frame as anything in painting_frames)
		painting_frame.save_persistent()

	var/json_file = file("data/paintings.json")
	fdel(json_file)
	WRITE_FILE(json_file, json_encode(paintings))
