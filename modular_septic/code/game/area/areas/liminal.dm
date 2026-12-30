/area/maintenance/liminal
	name = "Пограничная зона"
	icon_state = "liminal"
	icon = 'modular_septic/icons/turf/areas.dmi'
	droning_sound = DRONING_LIMINAL
	requires_power = FALSE


/obj/structure/ms_trash
	name = "garbage"
	icon = 'modular_septic/icons/obj/structures/ms_trash2.dmi'
	anchored = TRUE
	density = FALSE
	mouse_opacity = 0

/obj/structure/ms_trash/Initialize(mapload)
	. = ..()
	var/base_icon_pick = pick("trashbags", "foodstuff", "glass")
	icon_state = "[base_icon_pick]_[rand(1,6)]"
	pixel_x = rand(-16, 16)
	pixel_y = rand(-16, 16)


/area/maintenance/liminal/red
	name = "Пограничная зона: красная"
	icon_state = "red"
	droning_sound = DRONING_LIMINAL

/area/maintenance/liminal/purple
	name = "Пограничная зона: фиолетовая"
	icon_state = "purple"
	droning_sound = DRONING_LIMINAL
	ambience_index = AMBIENCE_ZEETHREE

/area/maintenance/liminal/green
	name = "Пограничная зона: зелёная"
	icon_state = "green"
	droning_sound = DRONING_LIMINAL
	ambience_index = AMBIENCE_ZEETHREE

/area/maintenance/liminal/darkgreen
	name = "Пограничная зона: тёмно-зелёная"
	icon_state = "darkgreen"
	droning_sound = DRONING_DARKLIMINAL

/area/maintenance/liminal/hallways
	name = "Пограничная зона: коридоры"
	icon_state = "engine"
	droning_sound = DRONING_LIMINALHALL
	mood_message = "<span class='bloody'>Мне здесь не по себе.</span>\n"
	mood_bonus = -1

/area/maintenance/liminal/labs
	name = "Пограничная зона: лаборатории"
	icon_state = "engine"
	droning_sound = DRONING_COMPLEX
	ambience_index = AMBIENCE_LAB
	mood_message = "<span class='bloody'>Здесь чувствуешь себя в безопасности.</span>\n"
	mood_bonus = 1

/area/maintenance/liminal/termination_centre
	name = "Пограничная зона: центр ликвидации"
	icon_state = "engine"
	droning_sound = DRONING_COMPLEX
	ambience_index = AMBIENCE_ESCAPE
	mood_message = "<span class='bloody'>Мне здесь не по себе.</span>\n"
	mood_bonus = -1


/area/maintenance/liminal/deep
	name = "Пограничная зона: глубины"
	icon_state = "engine_sm"
	droning_sound = DRONING_LIMINALDEEP
	mood_message = "<span class='bloody'>А здесь довольно приятно!</span>\n"
	mood_bonus = -1

/area/maintenance/liminal/bunker
	name = "Пограничная зона: бункер"
	icon_state = "engine_sm"
	droning_sound = DRONING_LIMINALBUNKER
	mood_message = "<span class='swarmer'>ВОТ ЭТО МЕСТО!</span>\n"
	mood_bonus = 3

/area/maintenance/liminal/derelict
	name = "Пограничная зона: заброшенный сектор"
	icon_state = "engine_sm"
	droning_sound = DRONING_LIMINALDERELICT
	mood_message = "<span class='swarmer'>Здесь творится жуть.</span>\n"
	mood_bonus = 1

/area/maintenance/liminal/darkclub
	name = "Пограничная зона: клуб"
	icon_state = "darkgreen"
	droning_sound = DRONING_LIMINALCLUB

/area/maintenance/liminal/observitory
	name = "Пограничная зона: обсерватория"
	icon_state = "engine_sm"
	droning_sound = DRONING_LIMINALOB

/area/maintenance/liminal/solar
	name = "Пограничная зона: солнечные панели"
	icon_state = "engine_sm"
	droning_sound = DRONING_LIMINALSOLAR

/area/maintenance/liminal/chromosome
	name = "Пограничная зона: хромосома"
	icon_state = "engine_sm"
	droning_sound = DRONING_LIMINALSOLAR

/area/maintenance/liminal/train
	name = "Пограничная зона: поезд"
	icon_state = "engine_sm"

/area/maintenance/liminal/intro
	name = "Пограничная зона: начало"
	droning_sound = DRONING_LIMINALINTRO
	droning_volume = 60

/area/maintenance/liminal/intro/barracks
	name = "Пограничная зона: начальные казармы"

/area/maintenance/liminal/intro/elevators
	name = "Пограничная зона: начальные лифты"
	droning_sound = null
	ambience_index = AMBIENCE_ELEVATOR
	sound_environment = SOUND_ENVIRONMENT_SEWER_PIPE

/area/maintenance/liminal/elevators
	name = "Пограничная зона: лифты"
	droning_sound = null
	ambience_index = AMBIENCE_ELEVATOR
	sound_environment = SOUND_ENVIRONMENT_SEWER_PIPE

/area/maintenance/liminal/waitroom
	name = "Пограничная зона: зал ожидания"
	droning_sound = DRONING_WAITROOM
	droning_volume = 45

/area/maintenance/liminal/windowclub
	name = "Пограничная зона: клуб у окна"
	droning_sound = DRONING_LIMINALTUNE

/area/maintenance/liminal/boltduel
	name = "Пограничная зона: туннели дуэлей на болтовых винтовках"
	ambience_index = AMBIENCE_ZEETHREE

/area/maintenance/liminal/boltduel/mechanism
	name = "Пограничная зона: механики"
	droning_sound = DRONING_LIMINALBIGROOM
	ambience_index = AMBIENCE_ZEETHREE

/area/maintenance/liminal/tensity
	name = "Пограничная зона: комнаты напряжения"
	droning_sound = DRONING_LIMINALTENSE

/area/maintenance/liminal/divine
	name = "Пограничная зона: божественное"

/area/maintenance/liminal/beattheboss
	name = "Пограничная зона: бой с боссом"

/area/maintenance/liminal/denominator
	name = "Убежище деноминатора"
	droning_sound = DRONING_BARRACKS

/area/maintenance/liminal/denominator/barracks
	name = "Казармы деноминатора"
	droning_sound = DRONING_BARRACKS

/area/maintenance/liminal/outdoor
	name = "Пограничная зона: бутафорский двор"
	droning_sound = DRONING_LIMINAL_OUTDOOR
	droning_volume = 88
	area_flags = VALID_TERRITORY | CAVES_ALLOWED | FLORA_ALLOWED | MOB_SPAWN_ALLOWED | MEGAFAUNA_SPAWN_ALLOWED | NO_ALERTS
	map_generator = /datum/map_generator/efn_surface_generator

/area/maintenance/liminal/outdoor/explored
	name = "Пограничная зона: бутафорский двор без генератора"
	droning_sound = DRONING_LIMINAL_OUTDOOR
	droning_volume = 88
	area_flags = VALID_TERRITORY | CAVES_ALLOWED | FLORA_ALLOWED | MOB_SPAWN_ALLOWED | MEGAFAUNA_SPAWN_ALLOWED | NO_ALERTS
	map_generator = null
	ambience_index = AMBIENCE_OUTDOOR

/area/maintenance/liminal/outdoor/interior
	name = "Пограничная зона: комната бутафорского двора"
	droning_sound = DRONING_LIMINAL_INDOOR
	droning_volume = 85
	map_generator = null
	ambience_index = null

/area/maintenance/liminal/intro/Entered(atom/movable/arrived, area/old_area, volume = 70)
	. = ..()
	var/mob/living/living_arrived = arrived
	if(istype(living_arrived))
		//When a human enters the hallway, what happens?
		ADD_TRAIT(living_arrived, TRAIT_PACIFISM, AREA_TRAIT)
		ADD_TRAIT(living_arrived, TRAIT_HEROIN_JUNKIE, AREA_TRAIT)

/area/maintenance/liminal/intro/Exited(atom/movable/gone, direction, volume = 70)
	. = ..()
	var/mob/living/living_gone = gone
	if(istype(living_gone))
		//When a human exits the hallway, what happens?
		REMOVE_TRAIT(living_gone, TRAIT_PACIFISM, AREA_TRAIT)
		REMOVE_TRAIT(living_gone, TRAIT_HEROIN_JUNKIE, AREA_TRAIT)
