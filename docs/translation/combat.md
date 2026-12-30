# Combat: извлечённые строки карты

Исходники: `_maps/combat_map.json`, `_maps/_septic/map_files/Combat/CombatZ1.dmm`–`CombatZ7.dmm`; имена зон в `modular_septic/code/game/area/areas/liminal.dm`, `modular_septic/code/game/area/areas/mining_areas.dm` и `modular_septic/code/game/area/areas/baluarte_areas.dm`.

Этот реестр описывает подписи и тексты, заданные в файлах карты. Имена и описания, которые размещённые предметы и объекты получают из DM, собраны в [реестре объектов Combat](combat-objects.md).

## Переведено

| Исходная строка / группа | Контекст | Где | Статус |
|---|---|---|---|
| `The Abandoned Warehouse` | Имя станции в раунде и итогах | `_maps/combat_map.json` | «Заброшенный склад» |
| `Liminal Space`, `Liminal Red`, `Liminal Purple`, `Liminal Green`, `Liminal Dark Green`, `Liminal Hallways`, `Liminal Labs`, `Liminal Termination Centre`, `Liminal Deep`, `Liminal Bunker`, `Liminal Derelict`, `Liminal Club`, `Liminal Observitory`, `Liminal Solars`, `Liminal Chromosome`, `Liminal Train`, `Liminal Introduction`, `Liminal Introduction Barracks`, `Liminal Intro Elevators`, `Liminal Elevators`, `Liminal Waitroom`, `Liminal Window Club`, `Liminal Boltie Tunnels`, `Liminal Mechanists Room`, `Liminal Tense Rooms`, `Liminal Divine`, `Liminal Beat The Boss`, `Denominator's Hideout`, `Denominator's Barracks`, названия зон бутафорского двора | Имя зоны | определения зон из исходников выше | Переведены используемые на карте имена; контрактные пути area сохранены |
| `Nevado Surface Outdoors`, `Nevado Surface Wastes`, `\proper PIT OF DESPAIR` | Имя зоны поверхности и ямы | `mining_areas.dm`, `baluarte_areas.dm` | Переведено |
| `I feel unnerved being here.`, `It feels safer here.`, `This area is pretty nice!`, `THIS AREA FUCKS!`, `It's fucked up here.` | Настроение при входе в зону | `liminal.dm` | Переведено; HTML-обёртки и классы сохранены |
| `Interview Room Intercom`, `Conferance Room Infocom`, `Security Room Infocom`, `Mess Hall Infocom`, `Escape Shuttle Infocom`, `Escape Area Infocom`, `Cache Infocom`, `Termination Centre Intercom`, `Escape from Nevado Infocom`, `Godforsaken Machine Infocom` | Названия интеркомов/инфокомов | CombatZ1–Z2 | Переведены; `voice_lines` тоже переведены, так как их выводят вызовом `say(line)` |
| `You can leave whenever you want, and you can come back anytime you want`; `The only penalty is that It'll take some time`; `Stand on the purple squares below to proceed into the warehouse`; `Oh and be safe`; `I love you.` | Реплики инфокома Невадо | CombatZ1 | Переведены |
| `This is the Godforsaken Machine`; `It's your line to getting gear and weapons`; `Simply examine the board on the screen to see what exactly you need to do`; `Go south through the doors to see the other infocom, It tells you how to get out.` | Реплики инфокома автомата | CombatZ1 | Переведены |
| Голосовые подсказки комнаты собеседований, конференц-зала, охраны лабораторий, столовой, эвакуационного шаттла, зоны эвакуации, тайника и центра ликвидации | Реплики размещённых инфокомов, включая инструкции, казни и эвакуацию | CombatZ2 | Переведены; исходные списки и порядок сохранены |
| `treesposal unit`, `emergency shower`, `Port Quarter Solar Control`, `Lockdown Blast Doors`, `Gatekeeper's blast door`, `Lockdown`, `disposal conveyor`, `nevado emergency shuttle`, `Test Site Materials Crate`, `research monitor`, `Say Goodbye to your loot, Vector-Chad!`, `CORPSED`, `Unknown`, `friendly cockroach`, `Chipraps`, `Prison Key`, `gut buster`, `crack pipe`, `estus flask`, `protective hat`, `emergency lifejacket`, `gatekeeper's bedsheet`, `treason`, `Train Station Rules Sign`, `gatekeeper's locker` | Имена размещённых объектов, существ, предметов и вывесок | CombatZ1–Z4 | Переведены display overrides; `\proper`/`\improper` сохранены |
| `A secure crate containing various materials for building a customised test-site`; `Used for monitoring the research division and the labs within`; `Cooks and boils stuff, somehow`; `A high-visibility lifejacket complete with whistle and slot for oxygen tanks`; `It just wants to be your friend`; `Salt. From space oceans, presumably. A staple of modern medicine`; `Often used to flavor food or make people sneeze. Fashionably moved to the left side of the table`; `An emerald flask, from the Keeper's soul. High in vitamins!` | Осмотр предметов и объектов | CombatZ2, CombatZ4 | Переведены описания |
| Записка о вентиляции; плакат с рассказом о принудительной работе и мести; `PuppyDogEyes`; `destroy their balls`; `blow up this damned place. The code is 5595`; `kill yourselves`; `THIS PLACE MUST BE DESTROED. I'M U./AB-obaja./-`; `do you like the stand up desk? lol fuck you retard`; длинная записка о стремлении стать звездой и ненависти к охотникам | Текст записок и надписей в мире | CombatZ2–Z4 | Переведено; коды `5595`, имя `AB-obaja` и маркер `U.` оставлены |
| `Remis the map literally failed to compile because of this fucking bin, i swear to fucking god i will actually fucking pull out your gonads and feed them to you, you fucking absolute mongol retard motherfucker.` | Шутливое описание ведра | CombatZ2 | Переведено с сохранением грубой интонации |

## Кандидаты, оставленные следующей партии

| Исходная строка | Контекст | Где | Почему оставлена |
|---|---|---|---|
| `Infocom`; `An information communication machine, a very creative name! It's a device used to dispense information when used, how do you know that? I don't fucking know, click on it to learn how.`; `This place is damp and dirty, many of the rooms don't make sense but I can help you.`; `Find more Infocoms next to things you're curious about, they say different things.`; `It'll tell you the location name and what you can find there.`; `Avoid everyone! Or kill them, they're out to get your loot and your life.` | Четыре дефолтные реплики `/obj/machinery/infocom` | CombatZ1, ячейка `WN`, обычный `/obj/machinery/infocom/north` без `voice_lines` override, рядом со стартовым landmark в `/area/maintenance/liminal/intro/barracks` | Обычный инфоком берёт список из `radio/infocom.dm` и выводит его через `say(line)`. Общий модуль не менялся; нужен отдельный перевод дефолтного набора/override для этого экземпляра. |

## Остаток map config

| Исходная строка | Контекст | Где | Почему оставлена |
|---|---|---|---|
| `Gakster Scavenger` | `overflow_role` в map config | `_maps/combat_map.json` | Значение читается `map_config.dm` и передаётся в `GetJob()` как имя роли. Для перевода нужна отдельная локализованная подпись; менять ключ в рамках карты рискованно. |

Идентификаторы `id`, `id_tag`, `req_access_txt`, `r_code`, пути, значения выбора, параметры DMM, координаты и расположение тайлов не переводились и не менялись. Подписи DMM являются обычными override-полями `name`, `desc`, `info` и `voice_lines`; отдельный рефакторинг потребителей не потребовался. Для `info` сохранены исходные кавычки/структура текста, для инфокомов — порядок реплик.

Точный подсчёт DMM: изменены 98 текстовых field assignments в CombatZ1–CombatZ4 (`name`, `desc`, `info`, `voice_lines`); CombatZ5–Z7 не содержали подходящих текстовых overrides.
