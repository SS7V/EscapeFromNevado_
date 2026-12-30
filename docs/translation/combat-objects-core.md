# Combat: предметы и видимые объекты в `code/`

Партия охватывает определения видимых `/obj` в `code/` вне `code/modules/`. Исходные и итоговые строки по всем партиям собраны в [общем реестре](combat-objects.tsv).

## Переведено

| Исходник | Контекст | Исходная подпись → результат |
|---|---|---|
| `code/game/objects/structures/lattice.dm` | Решётчатый настил и опора над лавой | `lattice` → «решётка»; `catwalk` → «решётчатый настил»; `lava lattice` → «жаростойкая опорная решётка» |
| `code/game/objects/structures/railings.dm` | Ограждения | `railing` → «перила» |
| `code/game/objects/structures/tables_racks.dm` | Столы, операционный стол и стойка | `table` → «стол»; стеклянные, деревянные, усиленные, бронзовые, титановые и плазменные варианты переведены с сохранением материала; `optable` → «операционный стол»; `rack` → «стойка» |
| `code/game/objects/structures/window.dm` | Усиленное окно | `reinforced window` → «усиленное окно» |
| `code/game/objects/structures/window.dm` | Окно шаттла, которое создаёт оконный спавнер | `shuttle window` → «окно шаттла»; описание уточняет герметичное усиленное окно капсулы. Подтипы directional меняют только `dir`; созданный объект наследует это имя. |
| `code/game/objects/structures/beds_chairs/bed.dm` | Кровать | `bed` → «кровать» |
| `code/game/objects/structures/beds_chairs/chair.dm` | Стулья и кресла | `chair` → «стул»; кресла получили русские подписи; тактический вариант выводится как `[name] (тактический вариант)` без согласования рода |
| `code/game/objects/structures/beds_chairs/sofa.dm` | Диваны и скамья | `old ratty sofa` → «старый потрёпанный диван»; `sofa` → «диван»; `bench` → «скамья» |
| `code/game/objects/structures/watercloset.dm` | Санузел и раковины | `toilet` → «унитаз»; `urinal` → «писсуар»; `sink` → «раковина»; подписи ароматизатора и занавеса переведены |
| `code/game/objects/structures/shower.dm` | Душ | `shower` → «душ» |
| `code/game/objects/structures/grille.dm`, `fence.dm` | Решётка и ограждение | `grille` → «решётка»; `fence` → «забор»; `gate` → «калитка» |
| `code/game/objects/structures/false_walls.dm` | Фальшстена | `wall` → «стена»; описание конструкции переведено |
| `code/game/objects/structures/signs/signs_maps.dm` | Настенная карта и табличка эвакуации | `station map` → «карта станции»; `evacuation sign` → «указатель эвакуации» |
| `code/game/objects/structures/crates_lockers/closets.dm`, `crates.dm`, `crates/large.dm`, `closets/secure/personal.dm` | Шкафы, ящики и тележки | `closet` → «шкаф»; `crate` → «ящик»; большой ящик, личный шкаф, прачечная и мусорная тележки получили русские подписи |
| `code/game/objects/structures/safe.dm`, `code/game/objects/items/storage/secure.dm` | Напольный сейф и переносное хранилище | Переведены описание сейфа и имя/описание переносного сейфа |
| `code/game/objects/structures/industrial_lift.dm` | Транспорт | `tram` → «трамвай» |
| `code/game/objects/items/stacks/sheets/glass.dm`, `rods.dm` | Осколок и жаростойкие стержни | `shard` → «осколок стекла»; `lava rods` → «жаростойкие стержни», `singular_name` → «жаростойкий стержень» |
| `code/game/objects/items/tanks/tank_types.dm` | Аварийный баллон | `emergency oxygen tank` → «аварийный кислородный баллон» |
| `code/game/objects/items/cigs_lighters.dm`, `tools/screwdriver.dm` | Зажигалка и инструмент | `Zippo lighter` → «зажигалка „Зиппо“»; `screwdriver` → «отвёртка» |
| `code/game/machinery/doors/door.dm`, `airlock_types.dm` | Двери и шлюзы | Общая подпись `It opens and closes.` → «Открывается и закрывается.»; maintenance access → «дверь технического обслуживания»; внешняя дверь обслуживания переведена |
| `code/game/machinery/doors/shutters.dm`, `windowdoor.dm`, `poddoor.dm`, `firedoor.dm` | Ставни и специализированные двери | Переведены подписи ставней, внутренней/защищённой двери, противовзрывной и противопожарной двери; для радиационных ставней уточнено описание |
| `code/game/machinery/camera/camera.dm` | Камера наблюдения | `security camera` → «камера наблюдения» |
| `code/game/machinery/computer/camera.dm`, `camera_advanced.dm` | Консоли камер и мониторы | Переведены консоль камер, улучшенная консоль, телемонитор и развлекательный монитор |
| `code/game/machinery/computer/communications.dm`, `crew.dm`, `security.dm`, `station_alert.dm` | Игровые консоли | Переведены консоли связи, наблюдения за экипажем, записей службы безопасности и тревог станции |
| `code/game/machinery/status_display.dm`, `buttons.dm`, `firealarm.dm` | Табло, кнопки и пожарная тревога | Переведены названия и видимые описания, включая кнопку двери, кнопку лифта и экран ИИ |
| `code/game/machinery/cell_charger.dm`, `spaceheater.dm`, `medical_kiosk.dm`, `iv_drip.dm`, `slotmachine.dm` | Устройства | Переведены зарядник энергоячеек, обогреватель, медицинский киоск, капельницы и игровой автомат |
| `code/game/machinery/newscaster.dm` | Предмет «газета» | `newspaper` → «газета» |
| `code/game/objects/structures/flora.dm` | Растение в горшке | Переведены имя и описание базового растения и подпись фотосинтезирующего варианта; остальные строки файла переданы другому исполнителю и здесь не меняются |

## Остатки и ограничения

- У камеры движения исходная подпись `motion-sensitive security camera` сохраняется: в `code/game/machinery/camera/presets.dm:145` код сравнивает `name` с этой точной строкой. Перевод без отдельной display-подписи сломал бы проверку. Кроме того, `removeMotion()` восстанавливает английское `security camera`; это требует отдельного безопасного display-механизма.
- В `code/game/objects/structures/watercloset.dm` не переведено описание резиновой уточки: оно содержит текст песни.
- В реестре остались бытовые и медицинские предметы, знаки, варианты мебели и конструкций. Содержимое контейнеров, которое появляется через игровую логику, нужно проверять отдельно.
- Не обрабатывались технические спавнеры, landmarks, служебные эффекты/декали и файлы `code/modules/**`. Четыре переданных файла (`cleanable/misc.dm`, `cleanable/humans.dm`, `crayon.dm`, `structures/flora.dm`) оставлены свободными для назначенного исполнителя, кроме двух ранее согласованных локальных правок в `flora.dm`.

## Проверки

- `git diff --check` завершился с кодом 0. Git сообщил только предупреждение `.gitignore` о будущей нормализации LF/CRLF.
- Полная сборка не запускалась; её выполнит основной исполнитель после объединения партий.
