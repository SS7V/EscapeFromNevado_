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

## Проход Luna по актуальному TSV

Следующий проход ограничен `code/**`, исключая `code/modules/**` и `code/game/machinery/**`. В TSV на момент работы было 286 строк `candidate` для `name`/`desc` в разрешённой зоне; часть записей относится к наследуемым свойствам, поэтому проверялись исходная строка и фактический тип, а TSV оставлен оркестратору.

| Исходник | Контекст | Оригинал → русский текст |
|---|---|---|
| `code/game/objects/structures/false_walls.dm` | Усиленная фальшстена, урановая и золотая облицовка | `reinforced wall` → «усиленная стена»; `uranium wall` → «урановая стена»; `gold wall` → «золотая стена» |
| `code/game/objects/structures/window.dm` | Базовое, пластитаниевое и плазменные окна | `window` → «окно»; `plastitanium window` → «окно из пластитания»; `plasma window` → «плазменное окно»; `reinforced plasma window` → «усиленное плазменное окно». Направленные окна наследуют базовую подпись. |
| `code/game/objects/structures/signs/signs_warning.dm` | Предупреждающие таблички | Охраняемая зона, док, биологическая опасность и запрет курения получили русские подписи; `sign_change_name` сохранён как внутреннее имя. Указатель эвакуации в `signs_departments.dm` уже был локализован в рабочем дереве. |
| `code/game/objects/structures/mirror.dm` | Зеркало | `mirror` → «зеркало»; описание сохранено как сказочная реплика на русском. |
| `code/game/objects/structures/girders.dm` | Каркасы | `girder` → «каркас»; сдвинутый, усиленный и рунный варианты переведены. |
| `code/game/objects/structures/stairs.dm`, `ladders.dm` | Вертикальные переходы | `stairs`, `ladder` → «лестница» |
| `code/game/objects/structures/extinguisher.dm`, `fireplace.dm`, `morgue.dm` | Бытовые и медицинские конструкции | Переведены шкаф огнетушителя, камин и морг; описания камина и шкафа локализованы. |
| `code/game/objects/structures/beds_chairs/chair.dm`, `bedsheet_bin.dm` | Мебель и простыни | `stool` → «табурет»; деревянный стул и простыня культиста получили русские подписи и описания. |
| `code/game/objects/items/religion.dm`, `cigs_lighters.dm`, `devices/radio/radio.dm` | Знамёна, сигара и рация | Переведены базовое, красное и синее знамёна, премиальная сигара, описание сигары и имя рации. Маркировка `Space Cigarettes` сохранена. |
| `code/game/objects/items/storage/fancy.dm`, `boxes.dm`, `toolbox.dm`, `firstaid.dm`, `belt.dm` | Коробки и снаряжение | Переведены коробка донк-покетов, вариант со вкусом пиццы, коробка удостоверений, ящик для инструментов, расширенная аптечка и нагрудная разгрузка. HTML-теги инструкции сохранены. |
| `code/game/objects/items/stacks/tiles/tile_iron.dm`, `sheets/sheet_types.dm`, `sheets/glass.dm`, `rods.dm`, `wrap.dm` | Строительные материалы | Переведены тёмная и шахматная плитка, железо, стекло, железный прут и упаковочная бумага вместе с видимыми единицами `singular_name`. |
| `code/game/objects/items/tanks/tank_types.dm`, `tools/crowbar.dm`, `cards_ids.dm`, `bodybag.dm`, `toys.dm`, `food/pastries.dm`, `trash.dm` | Предметы и инструменты | Переведены кислородный баллон, карманный лом, удостоверение заключённого, мешок для тела, колода карт, блин и пачка фисташек. |
| `code/game/objects/structures/crates_lockers/crates.dm`, `guncase.dm` | Контейнеры | Переведены ящик со снаряжением для дыхания и шкаф для дробовиков. |
| `code/game/objects/effects/contraband.dm` | Плакат | `Smoke` → «Смоук»; описание уже было русским. |

Остались конкретные английские подписи из этой зоны: магическое зеркало (`code/game/objects/structures/mirror.dm`, описание `Turn and face the strange... face.`) оставлено из-за узнаваемой строки песни; отдельные варианты окон (`tinted window`, `frosted window`), знамён и коробок/аптечек ещё требуют прохода. В частности, файл `code/game/objects/items/storage/boxes.dm` содержит другие коробки с английскими именами, а `code/game/objects/structures/signs/signs_departments.dm` — другие знаки отделов. Полный актуальный список остаётся в [TSV-реестре объектов](combat-objects.tsv); TSV не менялся.

Проверены точные сравнения `name == "…"` для новых имён; совпадений, использующих их как логические ключи, не найдено. Результат `git diff --check` приведён в сводке этого прохода; полная сборка остаётся за основным исполнителем.

## Целевая пачка: хранение, мусор и постельные предметы

| Исходник | Контекст | Охват |
|---|---|---|
| `code/game/objects/items/storage/backpack.dm`, `bags.dm`, `belt.dm` | Рюкзаки, сумки, пояса и поднос | Локализованы трофейный рюкзак, сумки, мусорный мешок, поднос, пояс для инструментов и патронташ. Переопределения содержимого сумок и ремней не менялись. |
| `code/game/objects/items/storage/boxes.dm`, `firstaid.dm`, `secure.dm`, `toolbox.dm` | Коробки, аптечки, портфель и ящики для инструментов | Локализованы базовая коробка, коробки шприцев/мензурок/донк-покетов/КПК/удостоверений/наручников, аптечки и нужные пузырьки, защищённый портфель, аварийный/механический/электрический ящики и кейс диверсанта. HTML-разметка инструкции сохранена. |
| `code/game/objects/items/storage/book.dm`, `fancy.dm` | Библия и пачки сигарет | Подписи библии переведены. Торговые марки `Space Cigarettes` и `Robust` оставлены в оригинале; у `C&Ds` и `4no` также сохранено написание марки. |
| `code/game/objects/items/trash.dm`, `shields.dm`, `kitchen.dm` | Мусор, щиты и столовые приборы | Переведены общие подписи мусора, видимые упаковки, щиты и кухонная вилка/ложка. |
| `code/game/objects/structures/beds_chairs/bed.dm`, `bedsheet_bin.dm` | Лежанки, кровати и простыни | Переведены лежанки и динамическое имя владельца, грязный/двуспальный матрас, простыни главы персонала, Синдиката, культиста, космическая и случайная простыня. |

Особый динамический случай: пузырёк с таблетками по-прежнему берёт название содержимого из `P.name`; изменена только внешняя формулировка, теперь это `пузырёк с таблетками «[P.name]»`. Имена брендов и состав содержимого не менялись. В отдельном рецепте из кожи остаётся английская видимая подпись `toolbelt` в `code/game/objects/items/stacks/sheets/leather.dm`; этот рецепт вне целевой пачки. Проверка `stack.dm` показала, что построение действия идёт по `ref`, а `title` используется как отображаемая подпись и ключ списка рецептов, не как тип результата.

После правок `git diff --check` прошёл; остались только предупреждения Git о нормализации LF/CRLF в общих файлах. Полная сборка не запускалась.
