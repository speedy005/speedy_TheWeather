#!/bin/sh

###############################################################################
# speedy_TheWeather installer
# Version: 2.4.2
# Default: fetch master over HTTPS and verify the pinned runtime SHA256.
# Offline: --local ARCHIVE SHA256 also verifies the whole local archive.
# Optional on mixed images: --python-major 2 or --python-major 3.
#
# GitHub:
#   https://github.com/speedy005/speedy_TheWeather
#
# IMPORTANT:
# - This file MUST be saved as UTF-8 without BOM.
# - Multilingual changelog is NOT printed to stdout.
# - The Python updater reads the changelog directly from installer.sh.
# - The installer does NOT automatically restart Enigma2.
###############################################################################

VERSION="2.4.2"
BRANCH="master"

REPO_OWNER="speedy005"
REPO_NAME="speedy_TheWeather"

DOWNLOAD_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}/archive/refs/heads/${BRANCH}.tar.gz"

PLUGIN_NAME="speedy_TheWeather"

###############################################################################
# Console behaviour
###############################################################################

# Number of seconds the Enigma2 Console remains visible after completion.
# Increase this if your receiver is very fast.
FINISH_DELAY=5

###############################################################################
# Multilingual changelog
#
# IMPORTANT:
# Do NOT echo these variables.
# They are read by the Python updater.
###############################################################################


changelog_EN='
2.4.2
• Adapted the installer for DreamOS 2.6 on Dreambox One and Two. It checks the Python version, modules and installation path. Testing on both receivers is pending.
• Aligned Umbra settings fonts and fixed timers. Installation and updates use installer.sh exclusively.
• Safer background loading and complete wind arrows in the seven-day forecast.

2.4.1
• Completed translations for colours, menus, settings and help. Fixed Ukrainian language detection and language switching.

2.4.0
• Added a satellite viewer with animation, zoom, full screen, manual and automatic refresh, and saved region and imagery type.

2.3.2
• Fixed a crash when opening the city-entry keyboard on images with three-field language records. The native keyboard layouts and HD, FHD and WQHD scaling are preserved.

2.3.1
• Fixed clipped rain warning icons in both columns of the Two Locations view. Warning icons now fit in HD, FHD and WQHD.

2.3.0
• Improved the SevenDay Colors and Two Locations layouts with centered windows and scaled text, spacing and controls in HD, FHD and WQHD.

2.2.9
• The current-version notification setting now applies to automatic and manual checks. Available updates and errors are still shown.

2.2.8
• Fixed the manual update check and result delivery during an automatic check. A manual check now also confirms when the installed version is current.

2.2.7
• The city-entry keyboard opens again. HD, FHD and WQHD scaling is retained. The webcam selection callback fix is included.

2.2.6
• Scaled and centered the city-entry keyboard, input field, labels and color buttons in HD, FHD and WQHD.

2.2.5
• Complete support for HD, FHD and WQHD (2560 × 1440) across plugin windows and webcam views, with consistent automatic scaling of layouts, lists, fonts, icons and images.
• Fixed live webcam refresh on openATV 8.1.0. Refresh now restarts the current HLS or MP4 stream.

• The notification can now be enabled or disabled in the Speedy weather settings.
• Added Open-Meteo as an additional worldwide weather provider.
• Automatic fallback to Open-Meteo if the Buienradar weather request fails.
• Adapted weather data to the existing forecasts and weather icons; corrected the misleading download error message.
• Expanded the worldwide webcam database and country translations.
• Native WQHD support (2560 × 1440) with corrected scaling of fonts, icons, positions and weather cards.
• Fixed weather backgrounds, color buttons, temperature readability and hourly forecast layout.
• Improved settings and favorites screens, webcam display, country and webcam selection, and country flags.
• Added worldwide webcams with country flags, favorites and HLS/MP4 video support.
• Added configurable plugin layout resolution: Auto, HD, FHD and WQHD, with automatic scaling to the receiver display resolution.
• Fixed automatic weather background selection so it better matches the current weather description, including changeable conditions with possible fog.
• Fixed language files and PO/MO file names.
• Added update function.
• Fixed Rain Radar, Seven Day Weather, weather icons and detached GUI restart.
• Added customizable colors.
• Added automatic weather images based on the time of day and seasonal backgrounds with automatic download and installation.
• Added selection of the German federal state for statutory holiday backgrounds. Selecting "No federal state" disables statutory holiday images while seasonal backgrounds remain enabled.
• Added sunrise and sunset display as well as moonrise and moonset display.
• Added comparison of weather data for two locations including sunrise, sunset, moonrise and moonset times.
• Added themed colors for weather description, feels like temperature, wind, rain, sun and moon information.
• Added improved city search and city selection with a dedicated selection window for matching locations.
• Improved moonrise and moonset calculations with better local time and UTC offset handling.
• Improved date and time handling throughout the plugin.
• Improved weather data handling and display reliability.
• Added display of the time of the last successful weather update.
• Improved performance on low-end Enigma2 receivers with optimized radar loading, decoding, caching and animation handling.
• Added Ultra Low-End, Low-End, Auto and Normal performance modes.
• Added automatic sunrise and sunset backgrounds with optional activation in the settings.
• Added an adjustable weather refresh interval: 15, 30, 60 or 120 minutes.
• Added configurable rain probability alerts and optional severe weather warnings.
• Existing features remain available.
• Buy me a coffee if you like this plugin.
'

changelog_DE='
2.4.2
• Installer für DreamOS 2.6 auf Dreambox One und Two angepasst. Er prüft Python-Version, Module und Installationspfad. Die Abnahme auf beiden Geräten steht aus.
• Schriftgrößen in den Umbra-Einstellungen angeglichen und Timer korrigiert. Installation und Updates erfolgen ausschließlich über installer.sh.
• Hintergrundbilder in der Sieben-Tage-Ansicht sicherer geladen und fehlende Windpfeile ergänzt.

2.4.1
• Farbnamen, Menüs, Einstellungen und Hilfe in allen 15 Sprachen ergänzt. Ukrainische Spracherkennung und Sprachwechsel korrigiert.

2.4.0
• Neue Satellitenansicht mit Animation, Zoom, Vollbild, manueller und automatischer Aktualisierung sowie gespeicherter Region und Bildart.

2.3.2
• Absturz beim Öffnen der Ortstastatur auf Images mit dreiteiligen Spracheinträgen behoben. Die nativen Tastaturlayouts und die Skalierung für HD, FHD und WQHD bleiben erhalten.

2.3.1
• Abgeschnittene Regenwarnsymbole in beiden Spalten von „2 Orte vergleichen“ korrigiert. Die Warnsymbole passen jetzt in HD, FHD und WQHD.

2.3.0
• SevenDay-Farben und den Vergleich zweier Standorte überarbeitet. Fenster sind zentriert und Texte, Abstände und Bedienelemente für HD, FHD und WQHD skaliert.

2.2.9
• Die Einstellung für die Meldung bei aktueller Version gilt jetzt für automatische und manuelle Prüfungen. Verfügbare Updates und Fehler werden weiterhin angezeigt.

2.2.8
• Manuelle Update-Suche und Ergebnisanzeige bei gleichzeitig laufender automatischer Prüfung korrigiert. Die manuelle Suche meldet auch, wenn die installierte Version bereits aktuell ist.

2.2.7
• Die Tastatur zur Ortseingabe lässt sich wieder öffnen. Die Skalierung für HD, FHD und WQHD bleibt erhalten. Der Absturz bei der Webcam-Auswahl ist behoben.

2.2.6
• Virtuelle Tastatur, Eingabefeld, Beschriftungen und Farbtasten der Ortseingabe für HD, FHD und WQHD skaliert und zentriert.

2.2.5
• Vollständige Unterstützung für HD, FHD und WQHD (2560 × 1440) in den Plugin-Fenstern und Webcam-Ansichten. Layouts, Listen, Schriften, Symbole und Bilder skalieren im Auto-Modus einheitlich.
• Aktualisierung von Live-Webcams unter openATV 8.1.0 korrigiert. Beim Aktualisieren wird der laufende HLS- oder MP4-Stream neu gestartet.

• Die Meldung kann jetzt in den Speedy-Wettereinstellungen ein- und ausgeschaltet werden.
• Open-Meteo als zusätzlichen weltweiten Wetteranbieter hinzugefügt.
• Automatische Umschaltung auf Open-Meteo bei fehlgeschlagenem Buienradar-Wetterabruf.
• Wetterdaten an die bestehenden Vorhersagen und Wetter-Icons angepasst; irreführende Download-Fehlermeldung korrigiert.
• Weltweite Webcam-Datenbank und Länderübersetzungen erweitert.
• Native WQHD-Unterstützung (2560 × 1440) mit korrigierter Skalierung von Schriften, Symbolen, Positionen und Wetterkarten.
• Wetterhintergründe, Farbtasten, Lesbarkeit der Temperaturen und Darstellung der Stundenprognose korrigiert.
• Einstellungs- und Favoritenfenster, Webcam-Anzeige, Länder- und Webcam-Auswahl sowie Länderflaggen verbessert.
• Weltweite Webcams mit Länderflaggen, Favoriten und HLS-/MP4-Videounterstützung hinzugefügt.
• Einstellbare Plugin-Auflösung hinzugefügt: Auto, HD, FHD und WQHD mit automatischer Skalierung auf die Bildschirmauflösung des Receivers.
• Automatische Wetterhintergrund-Auswahl korrigiert, damit sie besser zur aktuellen Wetterbeschreibung passt, insbesondere bei wechselhaftem Wetter mit möglichem Nebel.
• Sprachdateien sowie PO-/MO-Dateinamen korrigiert.
• Update-Funktion hinzugefügt.
• Rain Radar, Sieben-Tage-Wetter, Wetter-Icons und Neustart der getrennten GUI korrigiert.
• Anpassbare Farben hinzugefügt.
• Automatische Wetterbilder passend zur Tageszeit sowie saisonale Hintergründe mit automatischem Download und Installation hinzugefügt.
• Bundeslandauswahl für gesetzliche Feiertagshintergründe hinzugefügt. Bei „Kein Bundesland“ werden gesetzliche Feiertagsbilder deaktiviert, während saisonale Hintergründe weiterhin angezeigt werden.
• Anzeige von Sonnenaufgang und Sonnenuntergang sowie Mondaufgang und Monduntergang hinzugefügt.
• Vergleich der Wetterdaten für zwei Orte mit Anzeige von Sonnenaufgang, Sonnenuntergang, Mondaufgang und Monduntergang hinzugefügt.
• Thematische Farben für Wetterbeschreibung, gefühlte Temperatur, Wind, Regen sowie Sonnen- und Mondinformationen hinzugefügt.
• Verbesserte Stadtsuche und Stadtauswahl mit einem eigenen Auswahlfenster für passende Orte hinzugefügt.
• Mondaufgangs- und Monduntergangsberechnung mit verbesserter Behandlung von Ortszeit und UTC-Zeitverschiebung verbessert.
• Datums- und Zeitverarbeitung im gesamten Plugin verbessert.
• Verarbeitung und Anzeige der Wetterdaten zuverlässiger gemacht.
• Anzeige der Uhrzeit der letzten erfolgreichen Wetteraktualisierung hinzugefügt.
• Performance auf schwachen Enigma2-Receivern durch optimiertes Radar-Laden, Decoding, Caching und Animationen verbessert.
• Ultra Low-End-, Low-End-, Auto- und Normal-Performance-Modi hinzugefügt.
• Automatische Hintergründe für Sonnenaufgang und Sonnenuntergang mit optionaler Aktivierung in den Einstellungen hinzugefügt.
• Einstellbares Wetter-Aktualisierungsintervall hinzugefügt: 15, 30, 60 oder 120 Minuten.
• Einstellbare Regenwahrscheinlichkeitswarnungen und optionale Unwetterwarnungen hinzugefügt.
• Bestehende Funktionen bleiben erhalten.
• Wenn dir dieses Plugin gefällt, kannst du mich gerne auf einen Kaffee einladen.
'

changelog_AR='
2.4.2
• تم تكييف برنامج التثبيت مع DreamOS 2.6 على جهازي Dreambox One وTwo. يتحقق من إصدار Python والوحدات ومسار التثبيت. لا يزال الاختبار على الجهازين مطلوبًا.
• توحيد حجم الخط في إعدادات Umbra وإصلاح المؤقتات. يتم التثبيت والتحديث عبر installer.sh فقط.
• تحسين أمان تحميل الخلفيات وإضافة أسهم اتجاه الرياح المفقودة في توقعات الأيام السبعة.

2.4.1
• استكمال ترجمات الألوان والقوائم والإعدادات والمساعدة، وتصحيح اختيار اللغة الأوكرانية وتبديل اللغة.

2.4.0
• عرض جديد لصور الأقمار الصناعية مع رسوم متحركة وتكبير وملء الشاشة وتحديث يدوي أو تلقائي وحفظ المنطقة ونوع الصورة.

2.3.2
• إصلاح تعطل لوحة مفاتيح إدخال المدينة في الأنظمة التي تستخدم سجلات لغة بثلاثة حقول. تظل تخطيطات لوحة المفاتيح الأصلية والتحجيم في HD وFHD وWQHD متاحة.

2.3.1
• إصلاح اقتطاع رموز التحذير من المطر في كلا عمودي مقارنة الموقعين. تظهر رموز التحذير الآن كاملة في HD وFHD وWQHD.

2.3.0
• تحسين تخطيط ألوان توقعات سبعة أيام ومقارنة الموقعين، مع توسيط النوافذ وضبط النصوص والمسافات والأزرار في HD وFHD وWQHD.

2.2.9
• ينطبق إعداد إشعار الإصدار الحالي على الفحص التلقائي واليدوي. تظل التحديثات المتاحة والأخطاء ظاهرة.

2.2.8
• تم إصلاح البحث اليدوي عن التحديثات وعرض النتيجة أثناء الفحص التلقائي. يعرض البحث اليدوي رسالة أيضًا عندما يكون الإصدار المثبّت محدّثًا.

2.2.7
• تفتح لوحة مفاتيح إدخال المدينة مجددًا، مع الحفاظ على التحجيم في HD وFHD وWQHD. تم إصلاح التعطل عند اختيار كاميرا الويب.

2.2.6
• تحجيم لوحة مفاتيح إدخال المدينة وحقل الإدخال والتسميات والأزرار الملونة وتوسيطها بدقات HD وFHD وWQHD.

2.2.5
• دعم كامل لدقات HD وFHD وWQHD ‏(2560 × 1440) في نوافذ الإضافة وعروض كاميرات الويب، مع تحجيم تلقائي موحّد للتخطيطات والقوائم والخطوط والأيقونات والصور.
• تم إصلاح تحديث البث المباشر لكاميرات الويب في openATV 8.1.0. يعيد التحديث الآن تشغيل بث HLS أو MP4 الحالي.

• يمكن الآن تفعيل الإشعار أو تعطيله في إعدادات الطقس في Speedy.
• تمت إضافة Open-Meteo كمزود إضافي لبيانات الطقس حول العالم.
• التبديل تلقائيًا إلى Open-Meteo عند فشل جلب بيانات الطقس من Buienradar.
• تمت مواءمة بيانات الطقس مع التوقعات والأيقونات الحالية وتصحيح رسالة خطأ التنزيل المضللة.
• تم توسيع قاعدة بيانات كاميرات الويب العالمية وترجمات أسماء الدول.
• دعم أصلي لدقة WQHD ‏(2560 × 1440) مع تصحيح تحجيم الخطوط والأيقونات والمواضع وبطاقات الطقس.
• تم تصحيح خلفيات الطقس والأزرار الملونة ووضوح درجات الحرارة وتنسيق توقعات الطقس بالساعة.
• تم تحسين نوافذ الإعدادات والمفضلة وعرض كاميرات الويب واختيار الدول والكاميرات وأعلام الدول.
• تمت إضافة كاميرات ويب عالمية مع أعلام الدول والمفضلة ودعم فيديو HLS/MP4.
• تمت إضافة إمكانية ضبط دقة عرض الإضافة: Auto وHD وFHD وWQHD، مع تحجيم تلقائي ليتناسب مع دقة شاشة جهاز الاستقبال.
• تم إصلاح اختيار خلفية الطقس التلقائية لتتوافق بشكل أفضل مع وصف الطقس الحالي، بما في ذلك الطقس المتقلب مع احتمال وجود ضباب.
• تم إصلاح ملفات اللغات وأسماء ملفات PO/MO.
• تمت إضافة وظيفة التحديث.
• تم إصلاح رادار المطر والطقس لمدة سبعة أيام وأيقونات الطقس وإعادة تشغيل الواجهة الرسومية المنفصلة.
• تمت إضافة ألوان قابلة للتخصيص.
• تمت إضافة صور طقس تلقائية حسب وقت اليوم وخلفيات موسمية مع التنزيل والتثبيت التلقائي.
• تمت إضافة اختيار الولاية الألمانية لخلفيات العطلات الرسمية. يؤدي اختيار "بدون ولاية" إلى تعطيل صور العطلات الرسمية مع استمرار عرض الخلفيات الموسمية.
• تمت إضافة عرض شروق وغروب الشمس وكذلك شروق وغروب القمر.
• تمت إضافة مقارنة بيانات الطقس لموقعين بما في ذلك أوقات شروق وغروب الشمس والقمر.
• تمت إضافة ألوان مخصصة لوصف الطقس ودرجة الحرارة المحسوسة والرياح والأمطار ومعلومات الشمس والقمر.
• تم تحسين البحث عن المدن واختيار المدينة من خلال نافذة مخصصة لعرض المواقع المطابقة.
• تم تحسين حسابات شروق وغروب القمر مع معالجة أفضل للتوقيت المحلي وفارق التوقيت العالمي UTC.
• تم تحسين التعامل مع التاريخ والوقت في جميع أنحاء الإضافة.
• تم تحسين معالجة بيانات الطقس وعرضها بشكل أكثر موثوقية.
• تمت إضافة عرض وقت آخر تحديث ناجح للطقس.
• تم تحسين الأداء على أجهزة Enigma2 الضعيفة من خلال تحسين تحميل الرادار وفك الترميز والتخزين المؤقت ومعالجة الرسوم المتحركة.
• تمت إضافة أوضاع أداء Ultra Low-End وLow-End وAuto وNormal.
• تمت إضافة خلفيات تلقائية لشروق الشمس وغروبها مع إمكانية تفعيلها من الإعدادات.
• تمت إضافة إمكانية ضبط فترة تحديث الطقس: 15 أو 30 أو 60 أو 120 دقيقة.
• تمت إضافة تنبيهات قابلة للتخصيص لاحتمالية هطول الأمطار وتحذيرات اختيارية من الطقس القاسي.
• تبقى الميزات الحالية متاحة.
• إذا أعجبك هذا البرنامج، يمكنك دعمي بفنجان قهوة.
'

changelog_CS='
2.4.2
• Instalátor je upraven pro DreamOS 2.6 na přijímačích Dreambox One a Two. Kontroluje verzi Pythonu, moduly a cestu instalace. Ověření na obou přijímačích zatím chybí.
• Sjednoceny velikosti písma v nastavení Umbra a opraveny časovače. Instalace a aktualizace probíhají výhradně přes installer.sh.
• Bezpečnější načítání pozadí a doplnění chybějících šipek směru větru v předpovědi na sedm dní.

2.4.1
• Doplněny překlady barev, nabídek, nastavení a nápovědy. Opraven výběr ukrajinštiny a přepínání jazyka.

2.4.0
• Nové satelitní snímky s animací, přiblížením, celou obrazovkou, ručním nebo automatickým obnovením a uložením oblasti a typu snímku.

2.3.2
• Opraven pád klávesnice pro zadávání města na obrazech se třípoložkovými jazykovými záznamy. Nativní rozložení a škálování v HD, FHD a WQHD zůstávají zachována.

2.3.1
• Opraveno oříznutí ikon varování před deštěm v obou sloupcích porovnání dvou míst. Ikony se nyní zobrazují celé v HD, FHD a WQHD.

2.3.0
• Upraveno rozložení barev sedmidenní předpovědi a porovnání dvou míst. Okna jsou vystředěná a texty, mezery i ovládací prvky odpovídají HD, FHD a WQHD.

2.2.9
• Nastavení oznámení o aktuální verzi platí pro automatické i ruční kontroly. Dostupné aktualizace a chyby se nadále zobrazují.

2.2.8
• Opraveno ruční vyhledávání aktualizací a zobrazení výsledku při souběžné automatické kontrole. Ruční kontrola také oznámí, že je nainstalována aktuální verze.

2.2.7
• Klávesnice pro zadání města se opět otevírá. Škálování pro HD, FHD a WQHD zůstává zachováno. Opraven pád při výběru webkamery.

2.2.6
• Virtuální klávesnice pro zadání města, vstupní pole, popisky a barevná tlačítka se přizpůsobují a centrují v HD, FHD a WQHD.

2.2.5
• Plná podpora rozlišení HD, FHD a WQHD (2560 × 1440) v oknech pluginu a náhledech webkamer s jednotným automatickým škálováním rozvržení, seznamů, písem, ikon a obrázků.
• Opraveno obnovení živého obrazu webkamer na openATV 8.1.0. Obnovení nyní znovu spustí aktuální stream HLS nebo MP4.

• Oznámení lze nyní zapnout nebo vypnout v nastavení počasí Speedy.
• Přidán Open-Meteo jako další celosvětový poskytovatel údajů o počasí.
• Automatické přepnutí na Open-Meteo při selhání načítání počasí z Buienradar.
• Údaje o počasí přizpůsobeny stávajícím předpovědím a ikonám; opravena zavádějící chybová zpráva při stahování.
• Rozšířena celosvětová databáze webkamer a překlady názvů zemí.
• Nativní podpora WQHD (2560 × 1440) s opraveným škálováním písem, ikon, pozic a karet počasí.
• Opravena pozadí počasí, barevná tlačítka, čitelnost teplot a rozložení hodinové předpovědi.
• Vylepšena okna nastavení a oblíbených položek, zobrazení webkamer, výběr zemí a webkamer a vlajky zemí.
• Přidány světové webkamery s vlajkami zemí, oblíbenými položkami a podporou videa HLS/MP4.
• Přidána možnost nastavení rozlišení zobrazení pluginu: Auto, HD, FHD a WQHD s automatickým přizpůsobením rozlišení obrazovky přijímače.
• Opravena volba automatického pozadí počasí, aby lépe odpovídalo aktuálnímu popisu počasí, zejména při proměnlivém počasí s možnou mlhou.
• Opraveny jazykové soubory a názvy souborů PO/MO.
• Přidána funkce aktualizace.
• Opraven radar deště, předpověď na sedm dní, ikony počasí a restart odděleného GUI.
• Přidány přizpůsobitelné barvy.
• Přidány automatické obrázky počasí podle denní doby a sezónní pozadí s automatickým stažením a instalací.
• Přidána volba německé spolkové země pro pozadí zákonných svátků. Volba „Žádná spolková země“ vypne obrázky zákonných svátků, zatímco sezónní pozadí zůstanou aktivní.
• Přidáno zobrazení východu a západu slunce a také východu a západu Měsíce.
• Přidáno porovnání údajů o počasí pro dvě lokality včetně časů východu a západu Slunce a Měsíce.
• Přidány tematické barvy pro popis počasí, pocitovou teplotu, vítr, déšť a informace o Slunci a Měsíci.
• Vylepšeno vyhledávání měst a výběr města pomocí samostatného okna s odpovídajícími lokalitami.
• Vylepšeny výpočty východu a západu Měsíce s lepším zpracováním místního času a UTC offsetu.
• Vylepšeno zpracování data a času v celém pluginu.
• Vylepšeno zpracování a zobrazování údajů o počasí.
• Přidáno zobrazení času poslední úspěšné aktualizace počasí.
• Vylepšen výkon na slabších přijímačích Enigma2 optimalizací načítání radaru, dekódování, cache a animací.
• Přidány výkonnostní režimy Ultra Low-End, Low-End, Auto a Normal.
• Přidána automatická pozadí pro východ a západ slunce s možností aktivace v nastavení.
• Přidán nastavitelný interval aktualizace počasí: 15, 30, 60 nebo 120 minut.
• Přidána upozornění na pravděpodobnost deště s nastavitelnou hranicí a volitelná varování před nepříznivým počasím.
• Stávající funkce zůstávají zachovány.
• Pokud se vám plugin líbí, můžete mě pozvat na kávu.
'

changelog_EL='
2.4.2
• Το πρόγραμμα εγκατάστασης προσαρμόστηκε για το DreamOS 2.6 στα Dreambox One και Two. Ελέγχει την έκδοση της Python, τις μονάδες και τη διαδρομή εγκατάστασης. Εκκρεμεί η δοκιμή και στους δύο δέκτες.
• Ενοποίηση μεγεθών γραμματοσειράς στις ρυθμίσεις Umbra και διόρθωση χρονομέτρων. Εγκατάσταση και ενημερώσεις αποκλειστικά μέσω installer.sh.
• Ασφαλέστερη φόρτωση φόντου και προσθήκη των βελών ανέμου που έλειπαν στην πρόγνωση επτά ημερών.

2.4.1
• Συμπληρώθηκαν οι μεταφράσεις χρωμάτων, μενού, ρυθμίσεων και βοήθειας. Διορθώθηκε η επιλογή ουκρανικών και η αλλαγή γλώσσας.

2.4.0
• Νέα προβολή δορυφορικών εικόνων με κίνηση, ζουμ, πλήρη οθόνη, ανανέωση και αποθήκευση περιοχής και τύπου εικόνας.

2.3.2
• Διορθώθηκε η κατάρρευση κατά το άνοιγμα του πληκτρολογίου εισαγωγής πόλης σε συστήματα με γλωσσικές εγγραφές τριών πεδίων. Διατηρούνται οι εγγενείς διατάξεις και η κλιμάκωση HD, FHD και WQHD.

2.3.1
• Διορθώθηκε η περικοπή των εικονιδίων προειδοποίησης βροχής και στις δύο στήλες σύγκρισης τοποθεσιών. Τα εικονίδια εμφανίζονται ολόκληρα σε HD, FHD και WQHD.

2.3.0
• Βελτιώθηκε η διάταξη των χρωμάτων της πρόγνωσης επτά ημερών και της σύγκρισης δύο τοποθεσιών. Τα παράθυρα κεντράρονται και τα κείμενα, τα διαστήματα και τα χειριστήρια προσαρμόζονται σε HD, FHD και WQHD.

2.2.9
• Η ρύθμιση ειδοποίησης για την ενημερωμένη έκδοση ισχύει στον αυτόματο και στον χειροκίνητο έλεγχο. Οι διαθέσιμες ενημερώσεις και τα σφάλματα εξακολουθούν να εμφανίζονται.

2.2.8
• Διορθώθηκαν ο χειροκίνητος έλεγχος ενημερώσεων και η εμφάνιση του αποτελέσματος κατά τον αυτόματο έλεγχο. Ο χειροκίνητος έλεγχος ενημερώνει επίσης όταν η εγκατεστημένη έκδοση είναι ήδη ενημερωμένη.

2.2.7
• Το πληκτρολόγιο εισαγωγής πόλης ανοίγει ξανά. Η κλιμάκωση σε HD, FHD και WQHD διατηρείται. Διορθώθηκε το σφάλμα κατά την επιλογή κάμερας.

2.2.6
• Προσαρμογή κλίμακας και κεντράρισμα του πληκτρολογίου πόλης, του πεδίου εισαγωγής, των ετικετών και των έγχρωμων κουμπιών σε HD, FHD και WQHD.

2.2.5
• Πλήρης υποστήριξη HD, FHD και WQHD (2560 × 1440) στα παράθυρα του πρόσθετου και στις προβολές κάμερας, με ενιαία αυτόματη κλιμάκωση για διατάξεις, λίστες, γραμματοσειρές, εικονίδια και εικόνες.
• Διορθώθηκε η ανανέωση ζωντανής εικόνας κάμερας στο openATV 8.1.0. Η ανανέωση επανεκκινεί πλέον την τρέχουσα ροή HLS ή MP4.

• Η ειδοποίηση μπορεί πλέον να ενεργοποιηθεί ή να απενεργοποιηθεί στις ρυθμίσεις καιρού του Speedy.
• Προστέθηκε το Open-Meteo ως επιπλέον παγκόσμιος πάροχος δεδομένων καιρού.
• Αυτόματη μετάβαση στο Open-Meteo όταν αποτυγχάνει η λήψη δεδομένων καιρού από το Buienradar.
• Προσαρμόστηκαν τα δεδομένα στις υπάρχουσες προγνώσεις και τα εικονίδια καιρού και διορθώθηκε το παραπλανητικό μήνυμα σφάλματος λήψης.
• Επεκτάθηκε η παγκόσμια βάση δεδομένων καμερών και οι μεταφράσεις ονομάτων χωρών.
• Εγγενής υποστήριξη WQHD (2560 × 1440) με διορθωμένη κλιμάκωση γραμματοσειρών, εικονιδίων, θέσεων και καρτών καιρού.
• Διορθώθηκαν τα φόντα καιρού, τα χρωματιστά πλήκτρα, η αναγνωσιμότητα των θερμοκρασιών και η διάταξη της ωριαίας πρόγνωσης.
• Βελτιώθηκαν τα παράθυρα ρυθμίσεων και αγαπημένων, η προβολή καμερών, η επιλογή χωρών και καμερών και οι σημαίες χωρών.
• Προστέθηκαν παγκόσμιες κάμερες με σημαίες χωρών, αγαπημένα και υποστήριξη βίντεο HLS/MP4.
• Προστέθηκε δυνατότητα ρύθμισης της ανάλυσης εμφάνισης του plugin: Auto, HD, FHD και WQHD, με αυτόματη προσαρμογή στην ανάλυση της οθόνης του δέκτη.
• Διορθώθηκε η αυτόματη επιλογή φόντου καιρού ώστε να ταιριάζει καλύτερα με την τρέχουσα περιγραφή του καιρού, ειδικά σε άστατο καιρό με πιθανή ομίχλη.
• Διορθώθηκαν τα αρχεία γλώσσας και τα ονόματα των αρχείων PO/MO.
• Προστέθηκε λειτουργία ενημέρωσης.
• Διορθώθηκαν το Rain Radar, η πρόγνωση επτά ημερών, τα εικονίδια καιρού και η επανεκκίνηση του αποσυνδεδεμένου GUI.
• Προστέθηκαν προσαρμόσιμα χρώματα.
• Προστέθηκαν αυτόματες εικόνες καιρού ανάλογα με την ώρα της ημέρας και εποχιακά φόντα με αυτόματη λήψη και εγκατάσταση.
• Προστέθηκε επιλογή γερμανικού ομόσπονδου κρατιδίου για τα φόντα επίσημων αργιών. Η επιλογή «Χωρίς κρατίδιο» απενεργοποιεί τις εικόνες επίσημων αργιών, ενώ τα εποχιακά φόντα παραμένουν ενεργά.
• Προστέθηκε εμφάνιση ανατολής και δύσης του ήλιου καθώς και ανατολής και δύσης της σελήνης.
• Προστέθηκε σύγκριση δεδομένων καιρού για δύο τοποθεσίες, συμπεριλαμβανομένων των ωρών ανατολής και δύσης ήλιου και σελήνης.
• Προστέθηκαν θεματικά χρώματα για την περιγραφή καιρού, την αισθητή θερμοκρασία, τον άνεμο, τη βροχή και τις πληροφορίες ήλιου και σελήνης.
• Βελτιώθηκε η αναζήτηση πόλεων και η επιλογή πόλης με ειδικό παράθυρο επιλογής για τις αντίστοιχες τοποθεσίες.
• Βελτιώθηκαν οι υπολογισμοί ανατολής και δύσης της σελήνης με καλύτερη διαχείριση της τοπικής ώρας και της διαφοράς UTC.
• Βελτιώθηκε η διαχείριση ημερομηνίας και ώρας σε ολόκληρο το plugin.
• Βελτιώθηκε η επεξεργασία και εμφάνιση των δεδομένων καιρού.
• Προστέθηκε εμφάνιση της ώρας της τελευταίας επιτυχούς ενημέρωσης καιρού.
• Βελτιώθηκε η απόδοση σε αδύναμους δέκτες Enigma2 με βελτιστοποιημένη φόρτωση, αποκωδικοποίηση, cache και animation του radar.
• Προστέθηκαν λειτουργίες απόδοσης Ultra Low-End, Low-End, Auto και Normal.
• Προστέθηκαν αυτόματα φόντα για την ανατολή και τη δύση του ήλιου με δυνατότητα ενεργοποίησης από τις ρυθμίσεις.
• Προστέθηκε ρυθμιζόμενο διάστημα ανανέωσης καιρού: 15, 30, 60 ή 120 λεπτά.
• Προστέθηκαν προσαρμόσιμες ειδοποιήσεις πιθανότητας βροχής και προαιρετικές προειδοποιήσεις για έντονα καιρικά φαινόμενα.
• Οι υπάρχουσες λειτουργίες παραμένουν διαθέσιμες.
• Αν σας αρέσει αυτό το plugin, μπορείτε να με κεράσετε έναν καφέ.
'

changelog_FI='
2.4.2
• Asennusohjelma on mukautettu Dreambox One- ja Two-vastaanottimien DreamOS 2.6 -järjestelmälle. Se tarkistaa Python-version, moduulit ja asennuspolun. Testaus molemmilla vastaanottimilla on vielä tekemättä.
• Umbra-asetusten fonttikoot yhtenäistetty ja ajastimet korjattu. Asennus ja päivitykset tehdään vain installer.sh-komentosarjalla.
• Seitsemän päivän ennusteen taustakuvien latausta parannettu ja puuttuvat tuulinuolet lisätty.

2.4.1
• Täydennetty värien, valikoiden, asetusten ja ohjeiden käännökset. Korjattu ukrainan tunnistus ja kielen vaihto.

2.4.0
• Uusi satelliittinäkymä, jossa on animaatio, zoomaus, koko näyttö, päivitys ja alueen sekä kuvatuotteen tallennus.

2.3.2
• Korjattu kaupungin syöttönäppäimistön kaatuminen järjestelmissä, joissa kielitiedoissa on kolme kenttää. Alkuperäiset näppäimistöasettelut sekä HD-, FHD- ja WQHD-skaalaus säilyvät.

2.3.1
• Korjattu sadevaroituskuvakkeiden leikkautuminen kahden sijainnin vertailun molemmissa sarakkeissa. Varoituskuvakkeet näkyvät nyt kokonaan HD-, FHD- ja WQHD-tarkkuuksilla.

2.3.0
• Parannettu seitsemän päivän ennusteen väriasetuksia ja kahden sijainnin vertailua. Ikkunat keskitetään ja tekstit, välit sekä säätimet skaalataan HD-, FHD- ja WQHD-tarkkuuksille.

2.2.9
• Ajantasaisen version ilmoitusasetus koskee sekä automaattista että manuaalista tarkistusta. Saatavilla olevat päivitykset ja virheet näytetään edelleen.

2.2.8
• Korjattu manuaalinen päivitystarkistus ja tuloksen näyttäminen automaattisen tarkistuksen aikana. Manuaalinen tarkistus ilmoittaa myös, kun asennettu versio on ajan tasalla.

2.2.7
• Paikkakunnan syöttönäppäimistö avautuu jälleen. HD-, FHD- ja WQHD-skaalaus säilyy. Verkkokameran valinnan kaatuminen on korjattu.

2.2.6
• Paikkakunnan näppäimistö, syöttökenttä, tekstit ja väripainikkeet skaalautuvat ja keskitetään HD-, FHD- ja WQHD-tiloissa.

2.2.5
• Täysi HD-, FHD- ja WQHD-tuki (2560 × 1440) laajennuksen ikkunoissa ja webkameranäkymissä. Asettelut, luettelot, fontit, kuvakkeet ja kuvat skaalautuvat automaattisesti yhtenäisellä tavalla.
• Korjattu suoran webkamerakuvan päivitys openATV 8.1.0:ssa. Päivitys käynnistää nykyisen HLS- tai MP4-virran uudelleen.

• Ilmoituksen voi nyt ottaa käyttöön tai poistaa käytöstä Speedyn sääasetuksissa.
• Lisätty Open-Meteo maailmanlaajuiseksi vaihtoehtoiseksi säätietojen tarjoajaksi.
• Automaattinen siirtyminen Open-Meteoon, jos säätietojen haku Buienradarista epäonnistuu.
• Säätiedot sovitettu nykyisiin ennusteisiin ja sääkuvakkeisiin; harhaanjohtava latausvirheilmoitus korjattu.
• Laajennettu maailmanlaajuista webkameratietokantaa ja maiden nimien käännöksiä.
• Natiivi WQHD-tuki (2560 × 1440) sekä korjattu fonttien, kuvakkeiden, sijaintien ja sääkorttien skaalaus.
• Korjattu säätaustat, väripainikkeet, lämpötilojen luettavuus ja tuntiennusteen asettelu.
• Parannettu asetus- ja suosikki-ikkunoita, webkameranäkymää, maiden ja webkameroiden valintaa sekä maiden lippuja.
• Lisätty maailmanlaajuiset webkamerat, maiden liput, suosikit ja HLS/MP4-videotuki.
• Lisätty laajennuksen näytön tarkkuuden asetus: Auto, HD, FHD ja WQHD sekä automaattinen skaalaus vastaanottimen näytön tarkkuuteen.
• Korjattu automaattisen säätaustan valintaa, jotta se vastaa paremmin nykyistä sääkuvausta, erityisesti vaihtelevassa säässä, jossa voi esiintyä sumua.
• Kielitiedostot sekä PO/MO-tiedostojen nimet korjattu.
• Päivitystoiminto lisätty.
• Rain Radar, seitsemän päivän sääennuste, sääkuvakkeet ja erillisen käyttöliittymän uudelleenkäynnistys korjattu.
• Mukautettavat värit lisätty.
• Automaattiset sääkuvat vuorokaudenajan mukaan sekä vuodenaikojen taustakuvat automaattisella latauksella ja asennuksella lisätty.
• Lisätty Saksan osavaltion valinta virallisten pyhäpäivien taustakuville. Valinta ”Ei osavaltiota” poistaa virallisten pyhäpäivien kuvat käytöstä, mutta kausitaustat pysyvät käytössä.
• Auringonnousun ja -laskun sekä kuun nousun ja laskun näyttäminen lisätty.
• Kahden sijainnin säätietojen vertailu, mukaan lukien auringon ja kuun nousu- ja laskuajat, lisätty.
• Teemavärit sääkuvaukselle, tuntulämpötilalle, tuulelle, sateelle sekä aurinko- ja kuutiedoille lisätty.
• Kaupunkihakua ja kaupungin valintaa parannettu erillisellä valintaikkunalla vastaaville sijainneille.
• Kuun nousu- ja laskulaskelmia parannettu paremman paikallisen ajan ja UTC-poikkeaman käsittelyn avulla.
• Päivämäärän ja ajan käsittelyä parannettu koko pluginissa.
• Säätietojen käsittelyä ja näyttöä parannettu luotettavuuden lisäämiseksi.
• Viimeisimmän onnistuneen sääpäivityksen kellonajan näyttö lisätty.
• Suorituskykyä heikoilla Enigma2-vastaanottimilla parannettu optimoimalla tutkan latausta, dekoodausta, välimuistia ja animaatioiden käsittelyä.
• Ultra Low-End-, Low-End-, Auto- ja Normal-suorituskykytilat lisätty.
• Lisätty automaattiset auringonnousun ja -laskun taustakuvat, jotka voidaan ottaa käyttöön asetuksista.
• Lisätty sääpäivityksen säädettävä aikaväli: 15, 30, 60 tai 120 minuuttia.
• Lisätty mukautettavat sateen todennäköisyyshälytykset ja valinnaiset vakavan sään varoitukset.
• Nykyiset ominaisuudet säilyvät.
• Jos pidät tästä pluginista, voit tarjota minulle kahvin.
'

changelog_FR='
2.4.2
• Adaptation du programme d’installation à DreamOS 2.6 sur Dreambox One et Two. Il vérifie la version de Python, les modules et le chemin d’installation. Les essais sur les deux récepteurs restent à effectuer.
• Tailles de police harmonisées dans les réglages Umbra et minuteries corrigées. Installation et mises à jour uniquement via installer.sh.
• Chargement des arrière-plans sécurisé et ajout des flèches de vent manquantes dans les prévisions à sept jours.

2.4.1
• Traductions des couleurs, menus, réglages et de l’aide complétées. Détection de l’ukrainien et changement de langue corrigés.

2.4.0
• Nouvelle vue satellite avec animation, zoom, plein écran, actualisation manuelle ou automatique et mémorisation de la région et du type.

2.3.2
• Correction du plantage à l’ouverture du clavier de saisie de ville sur les images utilisant des entrées de langue à trois champs. Les dispositions natives et la mise à l’échelle HD, FHD et WQHD sont conservées.

2.3.1
• Correction des icônes de vigilance pluie tronquées dans les deux colonnes de comparaison. Les icônes sont désormais entièrement visibles en HD, FHD et WQHD.

2.3.0
• Disposition revue pour les couleurs des prévisions à sept jours et la comparaison de deux lieux. Fenêtres centrées et textes, espacements et commandes adaptés en HD, FHD et WQHD.

2.2.9
• Le réglage de la notification pour une version à jour s’applique aux vérifications automatiques et manuelles. Les mises à jour disponibles et les erreurs restent affichées.

2.2.8
• Correction de la recherche manuelle de mises à jour et de l’affichage du résultat pendant une vérification automatique. La recherche manuelle indique aussi si la version installée est déjà à jour.

2.2.7
• Le clavier de saisie de la ville s’ouvre de nouveau. La mise à l’échelle en HD, FHD et WQHD est conservée. Le plantage lors de la sélection d’une webcam est corrigé.

2.2.6
• Clavier de saisie de la ville, champ de saisie, libellés et touches de couleur redimensionnés et centrés en HD, FHD et WQHD.

2.2.5
• Prise en charge complète des résolutions HD, FHD et WQHD (2560 × 1440) dans les fenêtres du plugin et les vues des webcams, avec mise à l’échelle automatique cohérente des mises en page, listes, polices, icônes et images.
• Correction de l’actualisation des webcams en direct sous openATV 8.1.0. L’actualisation redémarre désormais le flux HLS ou MP4 en cours.

• La notification peut désormais être activée ou désactivée dans les paramètres météo de Speedy.
• Ajout de Open-Meteo comme fournisseur supplémentaire de données météo mondiales.
• Basculement automatique vers Open-Meteo en cas d’échec de la récupération des données météo de Buienradar.
• Adaptation des données aux prévisions et icônes météo existantes et correction du message trompeur de téléchargement.
• Extension de la base mondiale de webcams et des traductions des noms de pays.
• Prise en charge native du WQHD (2560 × 1440) avec correction de la mise à l’échelle des polices, icônes, positions et cartes météo.
• Correction des arrière-plans météo, des touches de couleur, de la lisibilité des températures et de la disposition des prévisions horaires.
• Amélioration des fenêtres de paramètres et de favoris, de l’affichage des webcams, de la sélection des pays et des webcams ainsi que des drapeaux.
• Ajout de webcams du monde entier avec drapeaux, favoris et prise en charge vidéo HLS/MP4.
• Ajout du réglage de la résolution d’affichage du plugin : Auto, HD, FHD et WQHD, avec mise à l’échelle automatique selon la résolution de l’écran du récepteur.
• Correction de la sélection automatique de l’arrière-plan météo afin qu’elle corresponde mieux à la description météo actuelle, notamment par temps variable avec un risque de brouillard.
• Correction des fichiers de langue et des noms de fichiers PO/MO.
• Ajout de la fonction de mise à jour.
• Correction du Rain Radar, de la météo sur sept jours, des icônes météo et du redémarrage du GUI séparé.
• Ajout de couleurs personnalisables.
• Ajout d’images météo automatiques selon l’heure de la journée et de fonds saisonniers avec téléchargement et installation automatiques.
• Ajout du choix du Land allemand pour les arrière-plans des jours fériés légaux. Le choix « Aucun Land » désactive les images des jours fériés légaux, tandis que les arrière-plans saisonniers restent actifs.
• Ajout de l’affichage du lever et du coucher du soleil ainsi que du lever et du coucher de la lune.
• Ajout de la comparaison des données météo pour deux emplacements, y compris les heures de lever et de coucher du soleil et de la lune.
• Ajout de couleurs thématiques pour la description météo, la température ressentie, le vent, la pluie et les informations sur le soleil et la lune.
• Amélioration de la recherche et de la sélection des villes avec une fenêtre dédiée aux emplacements correspondants.
• Amélioration des calculs du lever et du coucher de la lune avec une meilleure gestion de l’heure locale et du décalage UTC.
• Amélioration de la gestion de la date et de l’heure dans tout le plugin.
• Amélioration de la gestion et de l’affichage des données météo.
• Ajout de l’affichage de l’heure de la dernière mise à jour météo réussie.
• Amélioration des performances sur les récepteurs Enigma2 peu puissants grâce à l’optimisation du chargement, du décodage, du cache et des animations du radar.
• Ajout des modes de performance Ultra Low-End, Low-End, Auto et Normal.
• Ajout d’arrière-plans automatiques pour le lever et le coucher du soleil, avec activation facultative dans les paramètres.
• Ajout d’un intervalle de mise à jour météo réglable : 15, 30, 60 ou 120 minutes.
• Ajout d’alertes personnalisables en fonction de la probabilité de pluie et d’avertissements facultatifs en cas de conditions météorologiques extrêmes.
• Les fonctions existantes restent disponibles.
• Si vous aimez ce plugin, vous pouvez m’offrir un café.
'

changelog_HU='
2.4.2
• A telepítőt a Dreambox One és Two készülékeken futó DreamOS 2.6 rendszerhez igazítottuk. Ellenőrzi a Python verzióját, a modulokat és a telepítési útvonalat. A tesztelés mindkét készüléken még hátravan.
• Egységes betűméretek az Umbra beállításaiban és javított időzítők. Telepítés és frissítés kizárólag az installer.sh használatával.
• Biztonságosabb háttérbetöltés és a hiányzó szélirányjelző nyilak pótlása a hétnapos előrejelzésben.

2.4.1
• Kiegészültek a színek, menük, beállítások és súgó fordításai. Javítva az ukrán nyelv felismerése és a nyelvváltás.

2.4.0
• Új műholdnézet animációval, nagyítással, teljes képernyővel, kézi és automatikus frissítéssel, mentett régióval és képtípussal.

2.3.2
• Javítva a városbeviteli billentyűzet összeomlása a hárommezős nyelvi bejegyzéseket használó rendszereken. A natív kiosztások és a HD, FHD, WQHD méretezés megmaradnak.

2.3.1
• Javítva az esőre figyelmeztető ikonok levágása a két helyszín összehasonlításának mindkét oszlopában. Az ikonok teljes egészében láthatók HD, FHD és WQHD felbontásban.

2.3.0
• Javult a hétnapos előrejelzés színbeállításainak és a két helyszín összehasonlításának elrendezése. Az ablakok középre kerülnek, a szöveg, a térközök és a vezérlők igazodnak a HD, FHD és WQHD felbontáshoz.

2.2.9
• A naprakész verzióról szóló értesítés beállítása automatikus és kézi ellenőrzéskor is érvényes. Az elérhető frissítések és a hibák továbbra is megjelennek.

2.2.8
• Javítva a kézi frissítéskeresés és az eredmény megjelenítése folyamatban lévő automatikus ellenőrzés közben. A kézi ellenőrzés akkor is jelez, ha a telepített verzió naprakész.

2.2.7
• A település megadására szolgáló billentyűzet ismét megnyitható. A HD, FHD és WQHD méretezés megmaradt. Javítva a webkamera kiválasztásakor fellépő összeomlás.

2.2.6
• A településbeviteli billentyűzet, a beviteli mező, a feliratok és a színes gombok méretezése és középre igazítása HD, FHD és WQHD módban.

2.2.5
• Teljes HD-, FHD- és WQHD-támogatás (2560 × 1440) a bővítmény ablakaiban és a webkamera-nézetekben, az elrendezések, listák, betűtípusok, ikonok és képek egységes automatikus méretezésével.
• Javítva az élő webkamerák frissítése openATV 8.1.0 alatt. Frissítéskor az aktuális HLS- vagy MP4-adatfolyam újraindul.

• Az értesítés mostantól be- és kikapcsolható a Speedy időjárási beállításaiban.
• Az Open-Meteo hozzáadása további, világszerte elérhető időjárási adatforrásként.
• Automatikus átváltás az Open-Meteóra, ha a Buienradar időjárási adatainak lekérése sikertelen.
• Az időjárási adatok hozzáigazítása a meglévő előrejelzésekhez és ikonokhoz; a félrevezető letöltési hibaüzenet javítása.
• A világméretű webkamera-adatbázis és az országnevek fordításainak bővítése.
• Natív WQHD-támogatás (2560 × 1440), a betűtípusok, ikonok, pozíciók és időjáráskártyák javított méretezésével.
• Javítva az időjárási hátterek, a színes gombok, a hőmérsékletek olvashatósága és az óránkénti előrejelzés elrendezése.
• Továbbfejlesztett beállítási és kedvencek ablakok, webkamera-megjelenítés, ország- és webkamera-választás, valamint országzászlók.
• Világszerte elérhető webkamerák országzászlókkal, kedvencekkel és HLS/MP4 videótámogatással.
• Hozzáadva a plugin megjelenítési felbontásának beállítása: Auto, HD, FHD és WQHD, automatikus méretezéssel a vevő képernyőfelbontásához.
• Javítva az automatikus időjárási háttér kiválasztása, hogy jobban megfeleljen az aktuális időjárás-leírásnak, különösen változékony, esetleg ködös idő esetén.
• Javítva a nyelvi fájlok és a PO/MO fájlnevek kezelése.
• Hozzáadva a frissítési funkció.
• Javítva az esőradar, a hétnapos időjárás, az időjárásikonok és a leválasztott GUI újraindítása.
• Testre szabható színek hozzáadva.
• Automatikus időjárási képek kerültek hozzáadásra a napszak alapján, valamint szezonális hátterek automatikus letöltéssel és telepítéssel.
• Hozzáadva a német szövetségi tartomány kiválasztása a hivatalos ünnepnapok háttereihez. A „Nincs tartomány” választása kikapcsolja a hivatalos ünnepnapok képeit, miközben a szezonális hátterek továbbra is aktívak maradnak.
• Hozzáadva a napkelte és napnyugta, valamint a holdkelte és holdnyugta megjelenítése.
• Két hely időjárási adatainak összehasonlítása került hozzáadásra, beleértve a nap- és holdkelte, illetve nyugta időpontjait.
• Témázott színek kerültek hozzáadásra az időjárás leírásához, a hőérzethez, a szélhez, az esőhöz, valamint a nap- és holdinformációkhoz.
• Javult a városkeresés és a városválasztás külön kiválasztó ablakkal.
• Javultak a holdkelte- és holdnyugta-számítások a helyi idő és az UTC-eltolás jobb kezelésével.
• Javult a dátum- és időkezelés a plugin egészében.
• Megbízhatóbb lett az időjárási adatok feldolgozása és megjelenítése.
• Hozzáadva az utolsó sikeres időjárás-frissítés időpontjának megjelenítése.
• Javult a teljesítmény gyengébb Enigma2 vevőkészülékeken a radar betöltésének, dekódolásának, gyorsítótárazásának és animációinak optimalizálásával.
• Hozzáadva az Ultra Low-End, Low-End, Auto és Normal teljesítménymód.
• Automatikus napfelkelte- és napnyugta-hátterek hozzáadva, amelyek a beállításokban opcionálisan engedélyezhetők.
• Állítható időjárás-frissítési időköz hozzáadva: 15, 30, 60 vagy 120 perc.
• Testre szabható esővalószínűségi riasztások és opcionális szélsőséges időjárási figyelmeztetések hozzáadva.
• A meglévő funkciók továbbra is elérhetők.
• Ha tetszik a plugin, meghívhatsz egy kávéra.
'

changelog_IT='
2.4.2
• Programma di installazione adattato a DreamOS 2.6 su Dreambox One e Two. Verifica la versione di Python, i moduli e il percorso di installazione. Le prove su entrambi i ricevitori sono ancora da effettuare.
• Uniformate le dimensioni dei caratteri nelle impostazioni Umbra e corretti i timer. Installazione e aggiornamenti solo tramite installer.sh.
• Caricamento degli sfondi più sicuro e aggiunta delle frecce del vento mancanti nelle previsioni a sette giorni.

2.4.1
• Completate le traduzioni di colori, menu, impostazioni e guida. Corretti il rilevamento della lingua ucraina e il cambio lingua.

2.4.0
• Nuova vista satellitare con animazione, zoom, schermo intero, aggiornamento manuale o automatico e salvataggio di regione e tipo.

2.3.2
• Corretto un arresto della tastiera per la ricerca della città nelle immagini con record di lingua a tre campi. I layout nativi e la scalatura HD, FHD e WQHD restano disponibili.

2.3.1
• Corretto il ritaglio delle icone di allerta pioggia in entrambe le colonne del confronto tra due località. Le icone sono ora visibili per intero in HD, FHD e WQHD.

2.3.0
• Migliorato il layout dei colori delle previsioni a sette giorni e del confronto tra due località. Finestre centrate e ridimensionamento di testi, spazi e comandi in HD, FHD e WQHD.

2.2.9
• La notifica per la versione già aggiornata rispetta la stessa impostazione nei controlli automatici e manuali. Gli aggiornamenti disponibili e gli errori continuano a essere mostrati.

2.2.8
• Corretto il controllo manuale degli aggiornamenti e la visualizzazione del risultato durante un controllo automatico. Il controllo manuale segnala anche quando la versione installata è già aggiornata.

2.2.7
• La tastiera per inserire la località si apre di nuovo. Il ridimensionamento in HD, FHD e WQHD è confermato. Corretto il blocco durante la selezione della webcam.

2.2.6
• Tastiera per la città, campo di testo, etichette e tasti colorati ridimensionati e centrati in HD, FHD e WQHD.

2.2.5
• Supporto completo per HD, FHD e WQHD (2560 × 1440) nelle finestre del plugin e nelle viste delle webcam, con ridimensionamento automatico uniforme di layout, elenchi, caratteri, icone e immagini.
• Corretto l’aggiornamento delle webcam in diretta su openATV 8.1.0. L’aggiornamento riavvia ora il flusso HLS o MP4 in corso.

• La notifica può ora essere attivata o disattivata nelle impostazioni meteo di Speedy.
• Aggiunto Open-Meteo come ulteriore fornitore di dati meteo a livello mondiale.
• Passaggio automatico a Open-Meteo se il recupero dei dati meteo da Buienradar non riesce.
• Adattati i dati alle previsioni e alle icone meteo esistenti; corretto il messaggio di errore di download fuorviante.
• Ampliato il database mondiale delle webcam e le traduzioni dei nomi dei paesi.
• Supporto nativo WQHD (2560 × 1440) con ridimensionamento corretto di caratteri, icone, posizioni e schede meteo.
• Corretti gli sfondi meteo, i tasti colorati, la leggibilità delle temperature e la disposizione delle previsioni orarie.
• Migliorate le finestre delle impostazioni e dei preferiti, la visualizzazione delle webcam, la selezione di paesi e webcam e le bandiere nazionali.
• Aggiunte webcam da tutto il mondo con bandiere, preferiti e supporto video HLS/MP4.
• Aggiunta la possibilità di configurare la risoluzione di visualizzazione del plugin: Auto, HD, FHD e WQHD, con ridimensionamento automatico in base alla risoluzione dello schermo del ricevitore.
• Corretta la selezione automatica dello sfondo meteo affinché corrisponda meglio alla descrizione meteo attuale, soprattutto in condizioni variabili con possibile nebbia.
• Corretti i file delle lingue e i nomi dei file PO/MO.
• Aggiunta la funzione di aggiornamento.
• Corretti Rain Radar, previsioni a sette giorni, icone meteo e riavvio della GUI separata.
• Aggiunti colori personalizzabili.
• Aggiunte immagini meteo automatiche in base all’ora del giorno e sfondi stagionali con download e installazione automatici.
• Aggiunta la selezione del Land tedesco per gli sfondi delle festività ufficiali. Selezionando «Nessun Land» vengono disattivate le immagini delle festività ufficiali, mentre gli sfondi stagionali restano attivi.
• Aggiunta la visualizzazione di alba e tramonto del sole e di alba e tramonto della luna.
• Aggiunto il confronto dei dati meteo per due località, inclusi gli orari di alba e tramonto del sole e della luna.
• Aggiunti colori tematici per descrizione meteo, temperatura percepita, vento, pioggia e informazioni su sole e luna.
• Migliorata la ricerca delle città e la selezione della città con una finestra dedicata alle località corrispondenti.
• Migliorati i calcoli dell’alba e del tramonto della luna con una migliore gestione dell’ora locale e dell’offset UTC.
• Migliorata la gestione di data e ora in tutto il plugin.
• Migliorata l’affidabilità nella gestione e visualizzazione dei dati meteo.
• Aggiunta la visualizzazione dell’ora dell’ultimo aggiornamento meteo riuscito.
• Migliorate le prestazioni sui ricevitori Enigma2 meno potenti ottimizzando caricamento, decodifica, cache e animazioni del radar.
• Aggiunte le modalità di prestazioni Ultra Low-End, Low-End, Auto e Normal.
• Aggiunti sfondi automatici per alba e tramonto, attivabili facoltativamente dalle impostazioni.
• Aggiunto un intervallo regolabile per l’aggiornamento del meteo: 15, 30, 60 o 120 minuti.
• Aggiunti avvisi personalizzabili sulla probabilità di pioggia e avvisi opzionali per condizioni meteorologiche avverse.
• Le funzioni esistenti rimangono disponibili.
• Se ti piace questo plugin, puoi offrirmi un caffè.
'

changelog_NL='
2.4.2
• Het installatieprogramma is aangepast voor DreamOS 2.6 op Dreambox One en Two. Het controleert de Python-versie, modules en het installatiepad. Tests op beide ontvangers moeten nog plaatsvinden.
• Lettergroottes in de Umbra-instellingen gelijkgetrokken en timers hersteld. Installatie en updates verlopen uitsluitend via installer.sh.
• Veiliger laden van achtergronden en ontbrekende windpijlen toegevoegd aan de zevendaagse verwachting.

2.4.1
• Vertalingen van kleuren, menu’s, instellingen en hulp aangevuld. Oekraïense taaldetectie en taalwisseling gecorrigeerd.

2.4.0
• Nieuwe satellietweergave met animatie, zoom, volledig scherm, handmatig en automatisch vernieuwen en opslag van regio en beeldtype.

2.3.2
• Een crash bij het openen van het toetsenbord voor plaatsinvoer op images met taalrecords van drie velden is verholpen. De oorspronkelijke toetsenbordindelingen en schaling voor HD, FHD en WQHD blijven behouden.

2.3.1
• De afgesneden regenwaarschuwingspictogrammen in beide kolommen van de vergelijking zijn hersteld. De pictogrammen zijn nu volledig zichtbaar in HD, FHD en WQHD.

2.3.0
• De indeling van de kleuren voor de zevendaagse verwachting en de vergelijking van twee locaties is verbeterd. Vensters zijn gecentreerd en tekst, tussenruimte en bediening schalen mee in HD, FHD en WQHD.

2.2.9
• De instelling voor de melding bij een actuele versie geldt voor automatische en handmatige controles. Beschikbare updates en fouten blijven zichtbaar.

2.2.8
• De handmatige updatecontrole en de weergave van het resultaat tijdens een automatische controle zijn hersteld. De handmatige controle meldt ook wanneer de geïnstalleerde versie actueel is.

2.2.7
• Het toetsenbord voor plaatsinvoer opent weer. Schaling voor HD, FHD en WQHD blijft behouden. De crash bij het kiezen van een webcam is opgelost.

2.2.6
• Het toetsenbord voor plaatsinvoer, het invoerveld, de labels en de kleurknoppen worden geschaald en gecentreerd in HD, FHD en WQHD.

2.2.5
• Volledige ondersteuning voor HD, FHD en WQHD (2560 × 1440) in plug-invensters en webcamweergaven, met uniforme automatische schaling van indelingen, lijsten, lettertypen, pictogrammen en afbeeldingen.
• Vernieuwen van livewebcams opgelost op openATV 8.1.0. Vernieuwen start de huidige HLS- of MP4-stream opnieuw.

• De melding kan nu worden in- en uitgeschakeld in de weerinstellingen van Speedy.
• Open-Meteo toegevoegd als aanvullende wereldwijde leverancier van weergegevens.
• Automatische overschakeling naar Open-Meteo als het ophalen van weergegevens bij Buienradar mislukt.
• Weergegevens aangepast aan de bestaande voorspellingen en weericonen; misleidende downloadfoutmelding gecorrigeerd.
• Wereldwijde webcamdatabase en vertalingen van landnamen uitgebreid.
• Native WQHD-ondersteuning (2560 × 1440) met gecorrigeerde schaling van lettertypen, pictogrammen, posities en weerkaarten.
• Weerachtergronden, kleurtoetsen, leesbaarheid van temperaturen en indeling van de uurvoorspelling gecorrigeerd.
• Instellingen- en favorietenvensters, webcamweergave, landen- en webcamselectie en landvlaggen verbeterd.
• Wereldwijde webcams met landvlaggen, favorieten en HLS/MP4-video toegevoegd.
• Instelbare weergaveresolutie voor de plugin toegevoegd: Auto, HD, FHD en WQHD, met automatische schaling naar de schermresolutie van de ontvanger.
• De automatische weerachtergrondselectie is gecorrigeerd zodat deze beter aansluit bij de actuele weersbeschrijving, vooral bij wisselvallig weer met mogelijke mist.
• Taalbestanden en PO/MO-bestandsnamen gecorrigeerd.
• Updatefunctie toegevoegd.
• Rain Radar, zevendaags weer, weericonen en herstart van de losgekoppelde GUI gecorrigeerd.
• Aanpasbare kleuren toegevoegd.
• Automatische weerafbeeldingen op basis van het tijdstip en seizoensachtergronden met automatische download en installatie toegevoegd.
• Keuze van de Duitse deelstaat toegevoegd voor achtergronden van officiële feestdagen. Met „Geen deelstaat” worden afbeeldingen voor officiële feestdagen uitgeschakeld, terwijl seizoensachtergronden actief blijven.
• Weergave van zonsopkomst en zonsondergang en maansopkomst en maanondergang toegevoegd.
• Vergelijking van weergegevens voor twee locaties toegevoegd, inclusief tijden van zonsopkomst, zonsondergang, maansopkomst en maanondergang.
• Thematische kleuren toegevoegd voor weersbeschrijving, gevoelstemperatuur, wind, regen en zon- en maaninformatie.
• Verbeterde stadszoekfunctie en stadsselectie met een speciaal selectievenster voor overeenkomende locaties.
• Berekeningen van maansopkomst en maanondergang verbeterd met betere verwerking van lokale tijd en UTC-offset.
• Datum- en tijdverwerking in de hele plugin verbeterd.
• Verwerking en weergave van weergegevens betrouwbaarder gemaakt.
• Weergave van het tijdstip van de laatste geslaagde weerupdate toegevoegd.
• Prestaties op zwakke Enigma2-ontvangers verbeterd door geoptimaliseerd laden, decoderen, cachen en animeren van radar.
• Ultra Low-End-, Low-End-, Auto- en Normal-prestatiemodi toegevoegd.
• Automatische achtergronden voor zonsopkomst en zonsondergang toegevoegd, optioneel in te schakelen via de instellingen.
• Instelbaar interval voor weersupdates toegevoegd: 15, 30, 60 of 120 minuten.
• Aanpasbare waarschuwingen voor regenkans en optionele waarschuwingen voor extreem weer toegevoegd.
• Bestaande functies blijven beschikbaar.
• Als je deze plugin leuk vindt, kun je me op een koffie trakteren.
'

changelog_PL='
2.4.2
• Dostosowano instalator do DreamOS 2.6 na odbiornikach Dreambox One i Two. Sprawdza wersję Pythona, moduły i ścieżkę instalacji. Testy na obu odbiornikach są jeszcze przed nami.
• Ujednolicono rozmiary czcionek w ustawieniach Umbra i poprawiono timery. Instalacja i aktualizacje wyłącznie przez installer.sh.
• Bezpieczniejsze wczytywanie tła i uzupełnienie brakujących strzałek wiatru w prognozie siedmiodniowej.

2.4.1
• Uzupełniono tłumaczenia kolorów, menu, ustawień i pomocy. Poprawiono rozpoznawanie języka ukraińskiego i zmianę języka.

2.4.0
• Nowy widok satelitarny z animacją, powiększeniem, pełnym ekranem, odświeżaniem oraz zapamiętywaniem regionu i typu obrazu.

2.3.2
• Naprawiono awarię klawiatury wyboru miasta w obrazach z trzypolowymi wpisami językowymi. Zachowano natywne układy i skalowanie w HD, FHD oraz WQHD.

2.3.1
• Poprawiono ucinanie ikon ostrzeżeń przed deszczem w obu kolumnach porównania lokalizacji. Ikony są teraz w całości widoczne w HD, FHD i WQHD.

2.3.0
• Poprawiono układ ustawień kolorów prognozy siedmiodniowej i porównania dwóch lokalizacji. Okna są wyśrodkowane, a teksty, odstępy i elementy sterujące dopasowano do HD, FHD i WQHD.

2.2.9
• Ustawienie powiadomienia o aktualnej wersji działa przy sprawdzaniu automatycznym i ręcznym. Dostępne aktualizacje i błędy są nadal wyświetlane.

2.2.8
• Naprawiono ręczne sprawdzanie aktualizacji i wyświetlanie wyniku w trakcie automatycznego sprawdzania. Ręczne sprawdzanie informuje również, gdy zainstalowana wersja jest aktualna.

2.2.7
• Klawiatura do wpisywania miejscowości ponownie się otwiera. Zachowano skalowanie w HD, FHD i WQHD. Usunięto awarię przy wyborze kamery.

2.2.6
• Dostosowano skalę i wyśrodkowano klawiaturę wyboru miasta, pole tekstowe, etykiety i kolorowe przyciski w trybach HD, FHD i WQHD.

2.2.5
• Pełna obsługa HD, FHD i WQHD (2560 × 1440) w oknach wtyczki oraz widokach kamer internetowych, z jednolitym automatycznym skalowaniem układów, list, czcionek, ikon i obrazów.
• Naprawiono odświeżanie transmisji na żywo z kamer w openATV 8.1.0. Odświeżenie ponownie uruchamia bieżący strumień HLS lub MP4.

• Powiadomienie można teraz włączać i wyłączać w ustawieniach pogody Speedy.
• Dodano Open-Meteo jako dodatkowego dostawcę danych pogodowych z całego świata.
• Automatyczne przełączanie na Open-Meteo w przypadku niepowodzenia pobierania danych pogodowych z Buienradar.
• Dostosowano dane do istniejących prognoz i ikon pogody oraz poprawiono mylący komunikat błędu pobierania.
• Rozszerzono światową bazę kamer internetowych i tłumaczenia nazw krajów.
• Natywna obsługa WQHD (2560 × 1440) z poprawionym skalowaniem czcionek, ikon, pozycji i kart pogodowych.
• Poprawiono tła pogodowe, kolorowe przyciski, czytelność temperatur i układ prognozy godzinowej.
• Ulepszono okna ustawień i ulubionych, wyświetlanie kamer, wybór krajów i kamer oraz flagi krajów.
• Dodano kamery internetowe z całego świata z flagami krajów, ulubionymi i obsługą wideo HLS/MP4.
• Dodano możliwość ustawienia rozdzielczości wyświetlania wtyczki: Auto, HD, FHD i WQHD, z automatycznym skalowaniem do rozdzielczości ekranu odbiornika.
• Poprawiono automatyczny wybór tła pogodowego, aby lepiej odpowiadał aktualnemu opisowi pogody, szczególnie przy zmiennej pogodzie z możliwością wystąpienia mgły.
• Naprawiono pliki językowe oraz nazwy plików PO/MO.
• Dodano funkcję aktualizacji.
• Naprawiono Rain Radar, pogodę na siedem dni, ikony pogody oraz restart odłączonego GUI.
• Dodano konfigurowalne kolory.
• Dodano automatyczne obrazy pogodowe zależne od pory dnia oraz sezonowe tła z automatycznym pobieraniem i instalacją.
• Dodano wybór niemieckiego kraju związkowego dla teł świąt ustawowych. Wybór „Brak kraju związkowego” wyłącza obrazy świąt ustawowych, a tła sezonowe pozostają aktywne.
• Dodano wyświetlanie wschodu i zachodu słońca oraz wschodu i zachodu księżyca.
• Dodano porównanie danych pogodowych dla dwóch lokalizacji, w tym czasów wschodu i zachodu słońca oraz księżyca.
• Dodano kolorystykę tematyczną dla opisu pogody, temperatury odczuwalnej, wiatru, deszczu oraz informacji o słońcu i księżycu.
• Ulepszono wyszukiwanie miast i wybór miasta dzięki osobnemu oknu wyboru pasujących lokalizacji.
• Ulepszono obliczenia wschodu i zachodu księżyca dzięki lepszej obsłudze czasu lokalnego i przesunięcia UTC.
• Ulepszono obsługę daty i czasu w całym pluginie.
• Ulepszono przetwarzanie i wyświetlanie danych pogodowych.
• Dodano wyświetlanie godziny ostatniej udanej aktualizacji pogody.
• Poprawiono wydajność na słabszych odbiornikach Enigma2 poprzez optymalizację ładowania radaru, dekodowania, pamięci podręcznej i animacji.
• Dodano tryby wydajności Ultra Low-End, Low-End, Auto i Normal.
• Dodano automatyczne tła wschodu i zachodu słońca z możliwością włączenia tej funkcji w ustawieniach.
• Dodano regulowany interwał aktualizacji pogody: 15, 30, 60 lub 120 minut.
• Dodano konfigurowalne alerty dotyczące prawdopodobieństwa deszczu oraz opcjonalne ostrzeżenia przed groźnymi zjawiskami pogodowymi.
• Istniejące funkcje pozostają dostępne.
• Jeśli podoba Ci się plugin, możesz postawić mi kawę.
'

changelog_RU='
2.4.2
• Установщик адаптирован для DreamOS 2.6 на Dreambox One и Two. Он проверяет версию Python, модули и путь установки. Испытания на обоих ресиверах ещё предстоят.
• Выровнены размеры шрифта в настройках Umbra и исправлены таймеры. Установка и обновления выполняются только через installer.sh.
• Улучшена загрузка фона и добавлены недостающие стрелки направления ветра в прогнозе на семь дней.

2.4.1
• Дополнены переводы цветов, меню, настроек и справки. Исправлено определение украинского языка и переключение языка.

2.4.0
• Новый просмотр спутниковых снимков с анимацией, масштабированием, полноэкранным режимом, обновлением и сохранением региона и типа.

2.3.2
• Устранён сбой при открытии клавиатуры ввода города в образах с языковыми записями из трёх полей. Сохранены штатные раскладки и масштабирование в HD, FHD и WQHD.

2.3.1
• Исправлено обрезание значков предупреждения о дожде в обеих колонках сравнения мест. Значки теперь полностью видны в HD, FHD и WQHD.

2.3.0
• Улучшено оформление цветов семидневного прогноза и сравнения двух мест. Окна центрируются, а текст, интервалы и элементы управления масштабируются для HD, FHD и WQHD.

2.2.9
• Настройка уведомления об актуальной версии действует при автоматической и ручной проверке. Доступные обновления и ошибки по-прежнему отображаются.

2.2.8
• Исправлены ручная проверка обновлений и показ результата во время автоматической проверки. При ручной проверке также отображается сообщение, если установлена актуальная версия.

2.2.7
• Клавиатура для ввода города снова открывается. Масштабирование в HD, FHD и WQHD сохранено. Исправлен сбой при выборе веб-камеры.

2.2.6
• Клавиатура ввода города, поле ввода, подписи и цветные кнопки масштабируются и центрируются в HD, FHD и WQHD.

2.2.5
• Полная поддержка HD, FHD и WQHD (2560 × 1440) в окнах плагина и на экранах веб-камер с единым автоматическим масштабированием макетов, списков, шрифтов, значков и изображений.
• Исправлено обновление прямых трансляций веб-камер в openATV 8.1.0. При обновлении текущий поток HLS или MP4 запускается заново.

• Уведомление теперь можно включать и отключать в настройках погоды Speedy.
• Добавлен Open-Meteo как дополнительный источник погодных данных по всему миру.
• Автоматическое переключение на Open-Meteo при сбое получения погодных данных от Buienradar.
• Данные адаптированы к существующим прогнозам и погодным значкам; исправлено вводящее в заблуждение сообщение об ошибке загрузки.
• Расширена всемирная база веб-камер и переводы названий стран.
• Нативная поддержка WQHD (2560 × 1440) с исправленным масштабированием шрифтов, значков, позиций и карточек погоды.
• Исправлены погодные фоны, цветные кнопки, читаемость температур и расположение элементов почасового прогноза.
• Улучшены окна настроек и избранного, отображение веб-камер, выбор стран и камер, а также флаги стран.
• Добавлены веб-камеры со всего мира с флагами стран, избранным и поддержкой видео HLS/MP4.
• Добавлена настройка разрешения отображения плагина: Auto, HD, FHD и WQHD с автоматическим масштабированием под разрешение экрана ресивера.
• Исправлен автоматический выбор погодного фона, чтобы он лучше соответствовал текущему описанию погоды, особенно при переменчивой погоде с возможным туманом.
• Исправлены языковые файлы и имена файлов PO/MO.
• Добавлена функция обновления.
• Исправлены Rain Radar, прогноз на семь дней, погодные иконки и перезапуск отдельного GUI.
• Добавлены настраиваемые цвета.
• Добавлены автоматические изображения погоды в зависимости от времени суток и сезонные фоны с автоматической загрузкой и установкой.
• Добавлен выбор федеральной земли Германии для фонов государственных праздников. При выборе «Без федеральной земли» изображения государственных праздников отключаются, а сезонные фоны остаются активными.
• Добавлено отображение восхода и заката солнца, а также восхода и захода луны.
• Добавлено сравнение погодных данных для двух мест, включая время восхода и заката солнца и луны.
• Добавлены тематические цвета для описания погоды, ощущаемой температуры, ветра, дождя и информации о солнце и луне.
• Улучшен поиск городов и выбор города с отдельным окном выбора подходящих мест.
• Улучшены расчёты восхода и захода луны благодаря улучшенной обработке местного времени и смещения UTC.
• Улучшена обработка даты и времени во всём плагине.
• Улучшена обработка и отображение погодных данных.
• Добавлено отображение времени последнего успешного обновления погоды.
• Улучшена производительность на слабых ресиверах Enigma2 благодаря оптимизации загрузки радара, декодирования, кэширования и обработки анимаций.
• Добавлены режимы производительности Ultra Low-End, Low-End, Auto и Normal.
• Добавлены автоматические фоны для восхода и заката солнца с возможностью включения в настройках.
• Добавлен настраиваемый интервал обновления погоды: 15, 30, 60 или 120 минут.
• Добавлены настраиваемые предупреждения о вероятности дождя и дополнительные предупреждения об опасных погодных явлениях.
• Существующие функции остаются доступными.
• Если вам нравится этот плагин, можете угостить меня чашкой кофе.
'

changelog_SK='
2.4.2
• Inštalátor je upravený pre DreamOS 2.6 na prijímačoch Dreambox One a Two. Kontroluje verziu Pythonu, moduly a cestu inštalácie. Testy na oboch prijímačoch ešte neprebehli.
• Zjednotené veľkosti písma v nastaveniach Umbra a opravené časovače. Inštalácia a aktualizácie výhradne cez installer.sh.
• Bezpečnejšie načítanie pozadia a doplnenie chýbajúcich šípok smeru vetra v predpovedi na sedem dní.

2.4.1
• Doplnené preklady farieb, ponúk, nastavení a pomocníka. Opravený výber ukrajinčiny a prepínanie jazyka.

2.4.0
• Nové satelitné snímky s animáciou, priblížením, celou obrazovkou, obnovením a uložením oblasti a typu snímky.

2.3.2
• Opravený pád klávesnice na zadanie mesta v obrazoch s trojpoložkovými jazykovými záznamami. Pôvodné rozloženia aj škálovanie v HD, FHD a WQHD zostali zachované.

2.3.1
• Opravené orezávanie ikon výstrahy pred dažďom v oboch stĺpcoch porovnania dvoch miest. Ikony sa teraz zobrazujú celé v HD, FHD a WQHD.

2.3.0
• Upravené rozloženie farieb sedemdňovej predpovede a porovnania dvoch miest. Okná sú vycentrované a texty, medzery aj ovládacie prvky sa prispôsobujú HD, FHD a WQHD.

2.2.9
• Nastavenie oznámenia o aktuálnej verzii platí pri automatickej aj ručnej kontrole. Dostupné aktualizácie a chyby sa naďalej zobrazujú.

2.2.8
• Opravené ručné vyhľadávanie aktualizácií a zobrazenie výsledku počas automatickej kontroly. Ručná kontrola oznámi aj to, že nainštalovaná verzia je aktuálna.

2.2.7
• Klávesnica na zadanie mesta sa opäť otvára. Škálovanie pre HD, FHD a WQHD je zachované. Opravený pád pri výbere webkamery.

2.2.6
• Virtuálna klávesnica na zadanie mesta, vstupné pole, popisy a farebné tlačidlá sa prispôsobujú a centrujú v HD, FHD a WQHD.

2.2.5
• Plná podpora rozlíšení HD, FHD a WQHD (2560 × 1440) v oknách doplnku a zobrazeniach webkamier s jednotným automatickým prispôsobením rozloženia, zoznamov, písiem, ikon a obrázkov.
• Opravené obnovenie živého obrazu webkamier v openATV 8.1.0. Obnovenie teraz znova spustí aktuálny stream HLS alebo MP4.

• Oznámenie je teraz možné zapnúť alebo vypnúť v nastaveniach počasia Speedy.
• Pridaný Open-Meteo ako ďalší celosvetový poskytovateľ údajov o počasí.
• Automatické prepnutie na Open-Meteo pri neúspešnom načítaní počasia z Buienradar.
• Údaje o počasí prispôsobené existujúcim predpovediam a ikonám; opravené zavádzajúce chybové hlásenie pri sťahovaní.
• Rozšírená celosvetová databáza webkamier a preklady názvov krajín.
• Natívna podpora WQHD (2560 × 1440) s opraveným škálovaním písiem, ikon, pozícií a kariet počasia.
• Opravené pozadia počasia, farebné tlačidlá, čitateľnosť teplôt a rozloženie hodinovej predpovede.
• Vylepšené okná nastavení a obľúbených položiek, zobrazenie webkamier, výber krajín a webkamier a vlajky krajín.
• Pridané svetové webkamery s vlajkami krajín, obľúbenými položkami a podporou videa HLS/MP4.
• Pridaná možnosť nastavenia rozlíšenia zobrazenia pluginu: Auto, HD, FHD a WQHD s automatickým prispôsobením rozlíšeniu obrazovky prijímača.
• Opravený automatický výber pozadia počasia, aby lepšie zodpovedal aktuálnemu opisu počasia, najmä pri premenlivom počasí s možnou hmlou.
• Opravené jazykové súbory a názvy súborov PO/MO.
• Pridaná funkcia aktualizácie.
• Opravený Rain Radar, sedemdňová predpoveď počasia, ikony počasia a reštart oddeleného GUI.
• Pridané nastaviteľné farby.
• Pridané automatické obrázky počasia podľa dennej doby a sezónne pozadia s automatickým stiahnutím a inštaláciou.
• Pridaná voľba nemeckej spolkovej krajiny pre pozadia zákonných sviatkov. Výber „Žiadna spolková krajina“ vypne obrázky zákonných sviatkov, pričom sezónne pozadia zostanú aktívne.
• Pridané zobrazenie východu a západu slnka a tiež východu a západu mesiaca.
• Pridané porovnanie údajov o počasí pre dve lokality vrátane časov východu a západu slnka a mesiaca.
• Pridané tematické farby pre popis počasia, pocitovú teplotu, vietor, dážď a informácie o slnku a mesiaci.
• Vylepšené vyhľadávanie miest a výber mesta pomocou samostatného okna pre zodpovedajúce lokality.
• Vylepšené výpočty východu a západu mesiaca s lepším spracovaním miestneho času a UTC posunu.
• Vylepšené spracovanie dátumu a času v celom plugine.
• Vylepšené spracovanie a zobrazovanie údajov o počasí.
• Pridané zobrazenie času poslednej úspešnej aktualizácie počasia.
• Vylepšený výkon na slabších prijímačoch Enigma2 optimalizáciou načítania radaru, dekódovania, cache a animácií.
• Pridané režimy výkonu Ultra Low-End, Low-End, Auto a Normal.
• Pridané automatické pozadia pre východ a západ slnka s možnosťou aktivácie v nastaveniach.
• Pridaný nastaviteľný interval aktualizácie počasia: 15, 30, 60 alebo 120 minút.
• Pridané nastaviteľné upozornenia na pravdepodobnosť dažďa a voliteľné varovania pred nebezpečným počasím.
• Existujúce funkcie zostávajú dostupné.
• Ak sa vám plugin páči, môžete ma pozvať na kávu.
'

changelog_UA='
2.4.2
• Інсталятор адаптовано до DreamOS 2.6 на Dreambox One і Two. Він перевіряє версію Python, модулі та шлях встановлення. Перевірка на обох приймачах ще попереду.
• Уніфіковано розміри шрифту в налаштуваннях Umbra та виправлено таймери. Встановлення й оновлення лише через installer.sh.
• Поліпшено завантаження тла й додано відсутні стрілки напрямку вітру в прогнозі на сім днів.

2.4.1
• Доповнено переклади кольорів, меню, параметрів і довідки. Виправлено визначення української та перемикання мови.

2.4.0
• Новий перегляд супутникових знімків з анімацією, масштабуванням, повноекранним режимом, оновленням і збереженням регіону та типу.

2.3.2
• Усунено збій під час відкриття клавіатури введення міста в образах із мовними записами з трьох полів. Штатні розкладки та масштабування в HD, FHD і WQHD збережено.

2.3.1
• Виправлено обрізання піктограм попередження про дощ в обох стовпцях порівняння місць. Піктограми тепер повністю видно в HD, FHD і WQHD.

2.3.0
• Удосконалено оформлення кольорів семиденного прогнозу й порівняння двох місць. Вікна центровано, а текст, відступи та елементи керування масштабуються для HD, FHD і WQHD.

2.2.9
• Налаштування сповіщення про актуальну версію діє під час автоматичної та ручної перевірки. Доступні оновлення й помилки надалі відображаються.

2.2.8
• Виправлено ручну перевірку оновлень і показ результату під час автоматичної перевірки. Ручна перевірка також повідомляє, якщо встановлена версія актуальна.

2.2.7
• Клавіатура для введення міста знову відкривається. Масштабування в HD, FHD і WQHD збережено. Виправлено збій під час вибору вебкамери.

2.2.6
• Клавіатура введення міста, поле введення, підписи й кольорові кнопки масштабуються та центруються в HD, FHD і WQHD.

2.2.5
• Повна підтримка HD, FHD та WQHD (2560 × 1440) у вікнах плагіна й режимах перегляду вебкамер, з єдиним автоматичним масштабуванням макетів, списків, шрифтів, піктограм і зображень.
• Виправлено оновлення прямих трансляцій вебкамер в openATV 8.1.0. Оновлення тепер перезапускає поточний потік HLS або MP4.

• Сповіщення тепер можна вмикати та вимикати в налаштуваннях погоди Speedy.
• Додано Open-Meteo як додаткове джерело погодних даних з усього світу.
• Автоматичне перемикання на Open-Meteo в разі невдалого отримання погодних даних від Buienradar.
• Дані адаптовано до наявних прогнозів та іконок погоди; виправлено оманливе повідомлення про помилку завантаження.
• Розширено світову базу вебкамер і переклади назв країн.
• Нативна підтримка WQHD (2560 × 1440) з виправленим масштабуванням шрифтів, піктограм, позицій і карток погоди.
• Виправлено погодні фони, кольорові кнопки, читабельність температур і розташування елементів погодинного прогнозу.
• Покращено вікна налаштувань і обраного, відображення вебкамер, вибір країн і вебкамер, а також прапори країн.
• Додано вебкамери з усього світу з прапорами країн, обраним і підтримкою відео HLS/MP4.
• Додано налаштування роздільної здатності відображення плагіна: Auto, HD, FHD та WQHD з автоматичним масштабуванням відповідно до роздільної здатності екрана приймача.
• Виправлено автоматичний вибір погодного фону, щоб він краще відповідав поточному опису погоди, особливо за мінливої погоди з можливою імлою.
• Виправлено мовні файли та назви файлів PO/MO.
• Додано функцію оновлення.
• Виправлено Rain Radar, прогноз погоди на сім днів, іконки погоди та перезапуск окремого GUI.
• Додано налаштовувані кольори.
• Додано автоматичні зображення погоди відповідно до часу доби та сезонні фони з автоматичним завантаженням і встановленням.
• Додано вибір федеральної землі Німеччини для фонів державних свят. Вибір «Без федеральної землі» вимикає зображення державних свят, тоді як сезонні фони залишаються активними.
• Додано відображення сходу та заходу сонця, а також сходу та заходу місяця.
• Додано порівняння погодних даних для двох місць, включно з часом сходу та заходу сонця і місяця.
• Додано тематичні кольори для опису погоди, відчутної температури, вітру, дощу та інформації про сонце і місяць.
• Покращено пошук міст і вибір міста за допомогою окремого вікна вибору відповідних місць.
• Покращено розрахунки сходу та заходу місяця завдяки кращій обробці місцевого часу та зміщення UTC.
• Покращено обробку дати та часу в усьому плагіні.
• Покращено обробку та відображення погодних даних.
• Додано відображення часу останнього успішного оновлення погоди.
• Покращено продуктивність на слабких приймачах Enigma2 завдяки оптимізації завантаження радара, декодування, кешування та анімації.
• Додано режими продуктивності Ultra Low-End, Low-End, Auto та Normal.
• Додано автоматичні фони для сходу та заходу сонця з можливістю активації в налаштуваннях.
• Додано налаштовуваний інтервал оновлення погоди: 15, 30, 60 або 120 хвилин.
• Додано налаштовувані сповіщення про ймовірність дощу та додаткові попередження про небезпечні погодні явища.
• Існуючі функції залишаються доступними.
• Якщо вам подобається цей плагін, можете пригостити мене кавою.
'

changelog_ZH='
2.4.2
• 安装程序已适配 Dreambox One 和 Two 上的 DreamOS 2.6，可检查 Python 版本、模块和安装路径。两款接收机均待实机验证。
• 统一了 Umbra 设置中的字号并修复了定时器。安装和更新仅通过 installer.sh 进行。
• 改进了七天天气预报中的背景图加载方式，并补齐了缺失的风向箭头。

2.4.1
• 补齐颜色、菜单、设置及帮助翻译，修复乌克兰语识别和语言切换。

2.4.0
• 新增卫星图像界面，支持动画、缩放、全屏、手动或自动刷新，并保存区域和图像类型。

2.3.2
• 修复使用三字段语言记录的系统在打开城市输入键盘时崩溃的问题。保留原生键盘布局以及 HD、FHD 和 WQHD 缩放。

2.3.1
• 修复双地点对比界面两列的降雨预警图标被裁切的问题。预警图标在 HD、FHD 和 WQHD 下均可完整显示。

2.3.0
• 优化七日预报配色设置和双地点对比界面。窗口居中，文字、间距和控件随 HD、FHD 和 WQHD 分辨率缩放。

2.2.9
• “版本已是最新”通知设置同时适用于自动和手动检查。可用更新及错误仍会显示。

2.2.8
• 修复手动检查更新以及自动检查期间的结果显示。手动检查现在也会提示已安装最新版本。

2.2.7
• 修复了输入城市时无法打开键盘的问题，保留 HD、FHD 和 WQHD 缩放。修复了选择网络摄像头时的崩溃。

2.2.6
• 城市输入键盘、输入框、文字和颜色按键在 HD、FHD 和 WQHD 下按比例缩放并居中。

2.2.5
• 插件窗口和网络摄像头界面全面支持 HD、FHD 和 WQHD（2560 × 1440），布局、列表、字体、图标和图片采用统一的自动缩放。
• 修复 openATV 8.1.0 上的网络摄像头直播刷新问题。刷新时会重新启动当前的 HLS 或 MP4 视频流。

• 现在可以在 Speedy 天气设置中开启或关闭该通知。
• 添加 Open-Meteo 作为额外的全球天气数据提供商。
• 当 Buienradar 天气数据获取失败时，自动切换至 Open-Meteo。
• 将天气数据适配现有预报和天气图标，并修正误导性的下载错误提示。
• 扩充全球网络摄像头数据库及国家名称翻译。
• 原生支持 WQHD（2560 × 1440），修正字体、图标、位置和天气卡片的缩放。
• 修正天气背景、彩色按键、温度显示的可读性及逐小时天气预报布局。
• 改进设置和收藏夹窗口、网络摄像头显示、国家和摄像头选择以及国家旗帜。
• 添加全球网络摄像头、国家旗帜、收藏夹及 HLS/MP4 视频支持。
• 添加插件显示分辨率设置：Auto、HD、FHD 和 WQHD，并根据接收机屏幕分辨率自动缩放。
• 修复自动天气背景选择，使其更符合当前天气描述，尤其是天气多变且可能有雾的情况。
• 修复语言文件以及 PO/MO 文件名。
• 添加更新功能。
• 修复 Rain Radar、七天天气、天气图标以及独立 GUI 重启。
• 添加可自定义颜色。
• 添加根据一天时间自动显示天气图片，以及自动下载和安装季节性背景。
• 添加德国联邦州选择，用于设置法定节假日背景。选择“无联邦州”后将禁用法定节假日图片，但季节性背景仍会继续显示。
• 添加日出、日落以及月出、月落显示。
• 添加两个地点之间的天气数据比较，包括日出、日落、月出和月落时间。
• 为天气描述、体感温度、风、雨、太阳和月亮信息添加主题颜色。
• 改进城市搜索和城市选择，并使用独立选择窗口显示匹配地点。
• 改进月出和月落计算，更好地处理本地时间和 UTC 偏移。
• 改进整个插件中的日期和时间处理。
• 改进天气数据处理和显示的可靠性。
• 添加最后一次成功天气更新的时间显示。
• 通过优化雷达加载、解码、缓存和动画处理，提高低端 Enigma2 接收机上的性能。
• 添加 Ultra Low-End、Low-End、Auto 和 Normal 性能模式。
• 添加日出和日落自动背景，可在设置中选择启用或关闭。
• 添加可调节的天气更新间隔：15、30、60 或 120 分钟。
• 添加可自定义的降雨概率提醒以及可选的恶劣天气警报。
• 现有功能继续保留。
• 如果你喜欢这个插件，可以请我喝杯咖啡。
'


###############################################################################
# Generic helpers
###############################################################################

print_line()
{
    echo "---------------------------------------------------------"
}

show_header()
{
    clear 2>/dev/null || true

    echo
    echo "========================================================="
    echo "       speedy_TheWeather installer ${VERSION} (GitHub / Vollauswahl-1)"
    echo "========================================================="
    echo
    echo "Repository:"
    echo "https://github.com/${REPO_OWNER}/${REPO_NAME}"
    echo
}

show_info()
{
    echo
    echo "Plugin:"
    echo "${PLUGIN_NAME}"

    echo
    echo "Version:"
    echo "${VERSION}"

    echo
    echo "Branch:"
    echo "${BRANCH}"

    echo
    echo "Install path:"
    echo "${PLUGINPATH}"

    echo
    echo "Changelog:"
    print_line
    echo "Multilingual changelog stored in installer.sh."
    echo "The changelog is displayed by the plugin updater."
    print_line
    echo
}

command_exists()
{
    command -v "$1" >/dev/null 2>&1
}

###############################################################################
# Console finish handling
###############################################################################

console_pause()
{
    DELAY="${1:-$FINISH_DELAY}"

    case "$DELAY" in
        ''|*[!0-9]*)
            DELAY=20
            ;;
    esac

    echo
    echo "---------------------------------------------------------"
    echo
    echo "This window will close in ${DELAY} seconds."
    echo
    echo "Please wait..."
    echo

    while [ "$DELAY" -gt 0 ]; do
        printf "\rClosing in %2s seconds..." "$DELAY"
        sleep 1
        DELAY=$((DELAY - 1))
    done

    printf "\rClosing installer...                    \n"
}

finish_success()
{
    echo
    echo
    echo "========================================================="
    echo "       INSTALLATION COMPLETED SUCCESSFULLY"
    echo "========================================================="
    echo
    echo "Plugin:"
    echo "  ${PLUGIN_NAME}"
    echo
    echo "Version:"
    echo "  ${VERSION}"
    echo
    echo "Installed to:"
    echo "  ${PLUGINPATH}"
    echo
    echo "Configuration:"
    echo "  ${CONFIG_DIR}"
    echo
    echo "Automatic backgrounds:"
    echo "  Preserved"
    echo
    echo "---------------------------------------------------------"
    echo
    echo "IMPORTANT"
    echo
    echo "Please restart Enigma2 manually."
    echo
    echo "The installer does NOT restart the GUI automatically."
    echo
    echo "---------------------------------------------------------"
    echo
    echo "Installation finished successfully."
    echo

    console_pause "$FINISH_DELAY"
}

download_file()
{
    URL="$1"
    OUTPUT="$2"

    echo
    echo "Downloading:"
    echo "$URL"
    echo

    if [ "$DOWNLOAD_TOOL" = "curl" ]; then
        curl -q --max-filesize 201326592 \
            --proto "=https" --proto-redir "=https" -L \
            --fail \
            --silent \
            --show-error \
            --connect-timeout 20 \
            --max-time 300 \
            -o "$OUTPUT" \
            "$URL"
    elif [ "$DOWNLOAD_TOOL" = "wget" ]; then
        wget \
            --https-only --max-redirect=0 --no-hsts -e check_certificate=on -q \
            --timeout=20 \
            --tries=3 \
            -O "$OUTPUT" \
            "$URL"
    else
        return 1
    fi
}

download_archive()
{
    mkdir -p "$TMP_DIR" || \
        die "Could not create temporary directory."

    rm -f "$ARCHIVE_FILE"

    ATTEMPT=1
    MAX_ATTEMPTS=3

    while [ "$ATTEMPT" -le "$MAX_ATTEMPTS" ]; do
        echo "Download attempt ${ATTEMPT}/${MAX_ATTEMPTS}..."

        if download_file "$DOWNLOAD_URL" "$ARCHIVE_FILE"; then
            if [ -s "$ARCHIVE_FILE" ]; then
                echo "Download successful."
                return 0
            fi
        fi

        echo "Download failed."

        rm -f "$ARCHIVE_FILE"

        ATTEMPT=$((ATTEMPT + 1))

        if [ "$ATTEMPT" -le "$MAX_ATTEMPTS" ]; then sleep 2; fi
    done

    return 1
}


# Both the receiver and the isolated test use the same installation transaction.
die() {
    echo "Installation stopped: $*" >&2
    exit 1
}

# On DreamOS 2.6 (One/Two) and openATV the Python in PATH may differ
# from Enigma2. Check both running and stopped receivers without calling
# a package manager. Trust only explicit Enigma2 dependencies, not the
# model name or unrelated Python packages.
enigma_python()
{
    "$1" -E -s -B -S - "$PY_MAJOR" "$TEST_ROOT" <<'PROBE'
from __future__ import print_function
import glob, os, re, sys
requested, root = sys.argv[1:]
if root:
    if (not root.startswith("/tmp/") or os.path.realpath(root) != root or
            not os.path.isfile(os.path.join(root, ".weather-installer-test"))):
        sys.exit("Unsafe test root")
else:
    root = "/"
hints = []
def add(version, source):
    v = version.decode("ascii")
    if v.split(".")[0] not in ("2", "3") or (v.startswith("2.") and v != "2.7"):
        sys.exit("Unsupported Enigma2 Python %s (%s)" % (v, source))
    hints.append((v, source))
if requested:
    add(requested.encode("ascii"), "--python-major")
for proc in glob.glob(os.path.join(root, "proc/[0-9]*/comm")):
    try:
        with open(proc, "rb") as f:
            if f.read().strip() != b"enigma2":
                continue
    except IOError:
        continue
    with open(os.path.join(os.path.dirname(proc), "maps"), "rb") as f:
        for line in f:
            m = re.search(br"/libpython([0-9]+(?:\.[0-9]+)?)[a-z]*\.so(?:\.|\s|$)", line)
            if m:
                add(m.group(1), "running Enigma2")

def check_package(fields, path):
    if fields.get(b"Package") != b"enigma2":
        return
    status = fields.get(b"Status", b"").split()
    if not status or status[-1] != b"installed":
        return
    for field in (b"Depends", b"Pre-Depends"):
        for dep in fields.get(field, b"").split(b","):
            if b"|" in dep:
                continue
            pkg = re.split(br"[\s:(]", dep.strip(), maxsplit=1)[0]
            if pkg in (b"python-core", b"python2-core"):
                add(b"2", path)
            elif pkg == b"python3-core":
                add(b"3", path)
            else:
                m = re.match(br"^(?:lib)?python([0-9]+\.[0-9]+)(?:-1\.0|-core)?$", pkg)
                if m:
                    add(m.group(1), path)

for db in ("var/lib/dpkg", "var/lib/opkg", "usr/lib/opkg", "usr/lib64/opkg"):
    path = os.path.join(root, db, "status")
    if not os.path.isfile(path):
        continue
    fields, key = {}, None
    with open(path, "rb") as f:
        for line in f:
            if not line.strip():
                check_package(fields, path)
                fields, key = {}, None
            elif line[:1].isspace():
                if key:
                    fields[key] += b" " + line.strip()
            else:
                key, sep, value = line.partition(b":")
                if key not in (b"Package", b"Status", b"Depends", b"Pre-Depends"):
                    key = None
                if key:
                    fields[key] = value.strip()
    check_package(fields, path)
majors = set(v.split(".")[0] for v, src in hints)
versions = set(v for v, src in hints if "." in v)
if len(majors) > 1 or len(versions) > 1:
    sys.exit("Enigma2 Python mismatch: " + ", ".join("%s from %s" % h for h in sorted(set(hints))))
print(next(iter(versions or majors), "auto"))
PROBE
}

PY_MAJOR=
LOCAL_FILE=
LOCAL_SHA=
TEST_ROOT=
while [ "$#" -gt 0 ]; do
    case "$1" in
        --python-major) [ "$#" -ge 2 ] || die "Missing Python major"
            [ -z "$PY_MAJOR" ] || die "Duplicate --python-major"
            case "$2" in 2|3) PY_MAJOR=$2 ;; *) die "Expected Python 2 or 3" ;; esac
            shift 2 ;;
        --local) [ "$#" -ge 3 ] && [ -f "$2" ] && [ -n "$3" ] || die "Expected archive and SHA256"
            [ -z "$LOCAL_FILE" ] || die "Duplicate --local"
            LOCAL_FILE=$2; LOCAL_SHA=$3; shift 3 ;;
        --test-root) [ "$#" -ge 2 ] && [ -n "$2" ] || die "Missing test root"
            [ -z "$TEST_ROOT" ] || die "Duplicate --test-root"
            TEST_ROOT=$2; FINISH_DELAY=0; shift 2 ;;
        *) die "Unknown argument $1" ;;
    esac
done
if [ -n "$TEST_ROOT" ]; then
    [ -n "$LOCAL_FILE" ] && [ -n "$PY_MAJOR" ] || die "Tests require a local archive and explicit Python major"
else
    [ "$(id -u)" = 0 ] || die "Root required on the receiver"
fi
PYTHON_BIN=
required=
for exe in python3 python2.7 python2 python; do
    command_exists "$exe" || continue
    version=$("$exe" -E -s -B -S -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>/dev/null) || continue
    case "$version" in 2.7|3.[0-9]|3.[0-9][0-9]) ;; *) continue ;; esac
    if [ -z "$required" ]; then
        required=$(enigma_python "$exe") || die "Cannot determine Enigma2 Python safely"
    fi
    case "$required" in
        auto|"$version"|"${version%%.*}") ;;
        *) continue ;;
    esac
    if [ -n "$PYTHON_BIN" ] && [ "$version" != "$chosen" ]; then
        die "Ambiguous interpreter. Specify --python-major matching Enigma2."
    fi
    if [ -z "$PYTHON_BIN" ]; then PYTHON_BIN=$exe; chosen=$version; fi
done
[ -n "$PYTHON_BIN" ] || die "Matching Python 2.7 or 3 unavailable (Enigma2 requires ${required:-a supported version})"
# Split Python feeds may omit modules even if the interpreter starts.
# Check before fetching data or creating a receiver-side installation lock.
"$PYTHON_BIN" -E -s -B - "$chosen" <<'MODULES' || die "Python dependency check failed"
from __future__ import print_function
import sys
if "%d.%d" % sys.version_info[:2] != sys.argv[1]:
    sys.exit("Python interpreter changed")
common = ("ast calendar codecs collections contextlib datetime email.utils functools "
          "gettext glob gzip hashlib json math os re shutil signal ssl stat struct "
          "subprocess tarfile tempfile threading time traceback xml.etree.ElementTree "
          "xml.sax.saxutils zipfile zlib")
network = ("Queue cookielib urllib urllib2 urlparse" if sys.version_info[0] == 2 else
           "queue http.cookiejar urllib.error urllib.parse urllib.request")
for module in (common + " " + network).split():
    try:
        __import__(module)
    except ImportError as error:
        sys.exit("Missing Python module %s (%s)" % (module, error))
from hashlib import sha256
sha256(b"").hexdigest()
print("Weather installer: Python %s (%s)" % (sys.version.split()[0], sys.executable))
MODULES
umask 077
TMP_DIR=$(mktemp -d /tmp/speedy_TheWeather.XXXXXXXX) || die "Private workspace unavailable"
trap 'rm -rf "$TMP_DIR"' EXIT
trap 'exit 1' HUP INT TERM
if [ -n "$LOCAL_FILE" ]; then
    case "$LOCAL_FILE" in /*) ARCHIVE_FILE=$LOCAL_FILE ;; *) ARCHIVE_FILE=$PWD/$LOCAL_FILE ;; esac
else
    ARCHIVE_FILE="$TMP_DIR/source.tar.gz"
    if command_exists curl; then DOWNLOAD_TOOL=curl
    elif command_exists wget; then
        DOWNLOAD_TOOL=wget
        # Avoid redirects with wget. Use GitHub's HTTPS archive host directly.
        DOWNLOAD_URL="https://codeload.github.com/${REPO_OWNER}/${REPO_NAME}/tar.gz/refs/heads/${BRANCH}"
    else die "No HTTPS downloader available"
    fi
    download_archive || die "Archive download failed"
fi
cd "$TMP_DIR" || die "Cannot open workspace"
CONFIG_DIR=/etc/enigma2/$PLUGIN_NAME
PLUGINPATH=$("$PYTHON_BIN" -E -s -B - "$ARCHIVE_FILE" "$LOCAL_SHA" "$TEST_ROOT" "$PLUGIN_NAME" "$VERSION" <<'PYTHON'
from __future__ import print_function
import glob, hashlib, json, os, re, shutil, signal, stat, sys, tarfile, tempfile
from os.path import dirname, isdir, isfile, islink, join, lexists, realpath

archive, expected, root, name, version = sys.argv[1:]
# SHA256 of sorted UTF-8 "relative-path sha256" lines for this release.
runtime_sha = "088ed5b66de8b661489f6955b5c20346cd0cddfab379a1996e29a68ffe0ed289"
scripts = ("__init__.py", "plugin.py", "satellite_sources.py", "satellite_view.py", "webcams.py", "source_links.py", "source_cache.py")
assets = ("Images", "Images_extra", "backgrounds", "webcam_flags", "locale")
languages = "ar cs de el en fi fr hu it nl pl ru sk ua zh".split()

def require(ok, message):
    if not ok:
        raise RuntimeError(message)

def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as stream:
        for chunk in iter(lambda: stream.read(262144), b""):
            h.update(chunk)
    return h.hexdigest()

def walk_error(error):
    raise error

def inventory(folder):
    result = {}
    if not lexists(folder):
        return result
    require(not islink(folder) and isdir(folder), "Invalid Weather directory")
    for base, dirs, files in os.walk(folder, onerror=walk_error):
        for item in dirs + files:
            path = join(base, item)
            mode = os.lstat(path).st_mode
            require(stat.S_ISREG(mode) or stat.S_ISDIR(mode), "Link or special file in Weather tree")
            result[os.path.relpath(path, folder)] = sha(path) if stat.S_ISREG(mode) else None
    return result

def personal_data():
    config = join(root, "etc/enigma2", name)
    fav = join(root, "etc/enigma2/speedy_weather_webcams.json")
    settings = join(root, "etc/enigma2/settings")
    for path in (fav, settings):
        require(not lexists(path) or (not islink(path) and isfile(path)), "Unsafe settings path")
    rows = []
    if isfile(settings):
        with open(settings, "rb") as f:
            rows = [r for r in f if r.lower().startswith(b"config.plugins.speedy_theweather.")]
    return inventory(config), sha(fav) if isfile(fav) else None, rows

def guard():
    for path in targets:
        require(not islink(path), "Weather plugin symlink")
        for marker in (".managed-ipk", ".managed-deb"):
            require(not lexists(join(path, marker)), "Package-managed Weather installation")
    for db in ("var/lib/opkg", "usr/lib/opkg", "usr/lib64/opkg", "var/lib/dpkg"):
        folder = join(root, db)
        status = join(folder, "status")
        if isfile(status):
            with open(status, "rb") as f:
                for row in f:
                    if row.startswith(b"Package:"):
                        require(row.split(b":", 1)[1].strip() != b"enigma2-plugin-extensions-speedy-theweather",
                                "Weather package registered")
                    if row.startswith((b"Conflicts:", b"Breaks:", b"Provides:", b"Replaces:")):
                        names = re.findall(br"(?:^|[,|])\s*([a-zA-Z0-9+_.-]+)", row.split(b":", 1)[1])
                        require(b"enigma2-plugin-extensions-speedy-theweather" not in names, "Weather package conflict")
        for listing in glob.glob(join(folder, "info/*.list")):
            require(os.path.basename(listing) != "enigma2-plugin-extensions-speedy-theweather.list",
                    "Unresolved Weather package ownership")
            with open(listing, "rb") as f:
                for line in f:
                    if b"speedy_TheWeather" in line:
                        item = os.path.normpath(b"/" + line.split(b"\t")[0].strip().lstrip(b"/"))
                        require(not any(item == p or item.startswith(p + b"/") for p in owned),
                                "Weather path owned by a package")
    for path in targets:
        parent = dirname(dirname(dirname(dirname(path))))
        require(not glob.glob(join(parent, ".weather-*")), "Unresolved Weather migration directory")

def unpack(folder):
    # Never extract arbitrary tar paths, symlinks, metadata or repository tools.
    with tarfile.open(archive, "r:gz", encoding="utf-8") as tar:
        entries = tar.getmembers()
        folders = set(x.name.split("/")[0] for x in entries)
        require(len(folders) == 1, "Expected a single repository root")
        top = folders.pop()
        if not expected:
            require(top == name + "-master", "Wrong GitHub repository root")
            versions = [m for m in entries if m.name == top + "/version.txt"]
            require(len(versions) == 1 and versions[0].isfile() and 0 < versions[0].size <= 64,
                    "Missing or ambiguous GitHub version")
            stream = tar.extractfile(versions[0])
            try:
                require(stream.read().strip() == version.encode("ascii"), "GitHub version mismatch")
            finally:
                stream.close()
        require(top not in ("", ".", ".."), "Unsafe repository root")
        options = [top] + [join(top, p, name) for p in (
            "Plugins/Extensions", "usr/lib/enigma2/python/Plugins/Extensions",
            "usr/lib64/enigma2/python/Plugins/Extensions")]
        bases = [p + "/" for p in options if any(x.name == p + "/plugin.py" for x in entries)]
        require(len(bases) == 1, "No unique Weather source")
        prefix = bases[0]
        manifest = {}
        total = 0
        for member in entries:
            if not member.name.startswith(prefix):
                continue
            rel = member.name[len(prefix):]
            if not rel:
                continue
            require(not any(p in ("", ".", "..") for p in rel.split("/")), "Unsafe archive path")
            if member.isdir():
                continue
            if rel not in scripts + ("webcams.json", "webcam_status.json") and rel.split("/")[0] not in assets:
                continue
            require(member.isfile() and rel not in manifest, "Nonregular or duplicate runtime file")
            if rel.endswith("backgrounds_auto.zip"):
                continue
            total += member.size
            require(0 <= member.size <= 32*1024**2 and total <= 100*1024**2, "Unexpected archive size")
            path = join(folder, rel)
            if not isdir(dirname(path)):
                os.makedirs(dirname(path))
            stream = tar.extractfile(member)
            try:
                with open(path, "wb") as out:
                    shutil.copyfileobj(stream, out)
            finally:
                stream.close()
            os.chmod(path, 0o644)
            manifest[rel] = sha(path)
    h = hashlib.sha256()
    for rel in sorted(manifest):
        line = "%s %s\n" % (rel, manifest[rel])
        h.update(line if isinstance(line, bytes) else line.encode("utf-8"))
    require(h.hexdigest() == runtime_sha, "Weather runtime SHA256 mismatch")
    for script in scripts:
        with open(join(folder, script), "rb") as f:
            source = f.read()
        compile(source, script, "exec", 0, True)
        if script in ("__init__.py", "plugin.py"):
            require(('__version__ = "' + version + '"').encode("ascii") in source, "Version mismatch")
    for lang in languages:
        for suffix in (".mo", ".po"):
            require(join("locale", lang, "LC_MESSAGES", name + suffix) in manifest, "Incomplete translations")
    with open(join(folder, "webcams.json"), "rb") as f:
        cams = json.load(f)
    require(isinstance(cams, list) and cams and all(isinstance(c, dict) and all(c.get(k) for k in ("country", "name", "url")) for c in cams), "Invalid webcams")
    with open(join(folder, "webcam_status.json"), "rb") as f:
        rules = json.load(f)
    require(manifest["webcams.json"] == rules["catalog_sha256"], "Unexpected camera catalog")
    flags = rules["enabled"]
    keys = set(hashlib.sha256(c["url"].encode("utf-8")).hexdigest() for c in cams)
    require(len(cams) == len(keys) == 6965 and keys == set(flags), "Missing camera decisions")
    require(all(v is True for v in flags.values()),
            "Unexpected camera decisions")
    for base, dirs, files in os.walk(folder):
        os.chmod(base, 0o755)

def merge_backgrounds(old, new):
    if not isdir(old):
        return
    for base, dirs, files in os.walk(old, onerror=walk_error):
        dest = join(new, os.path.relpath(base, old))
        if not isdir(dest):
            os.makedirs(dest, 0o755)
        for filename in files:
            target = join(dest, filename)
            require(not isdir(target), "Background filename conflicts with directory")
            shutil.copy2(join(base, filename), target)
    saved, combined = inventory(old), inventory(new)
    require(all(key in combined and combined[key] == value for key, value in saved.items()), "Background mismatch")

if root:
    require(root.startswith("/tmp/") and realpath(root) == root and
            isfile(join(root, ".weather-installer-test")) and expected, "Unsafe test root")
else:
    root = "/"
if expected:
    require(sha(archive) == expected, "Local archive SHA256 mismatch")
else:
    # GitHub regenerates the branch tarball. Pin the extracted runtime below,
    # independent of compression, commit metadata and repository-only files.
    # Read through the gzip trailer, which tarfile can otherwise leave unread.
    import gzip
    require(0 < os.path.getsize(archive) <= 192*1024**2, "Unexpected GitHub download size")
    total = 0
    with gzip.open(archive, "rb") as stream:
        for chunk in iter(lambda: stream.read(262144), b""):
            total += len(chunk)
            require(total <= 256*1024**2, "Oversized GitHub archive")
owned = [("/usr/" + lib + "/enigma2/python/Plugins/Extensions/" + name).encode("ascii")
         for lib in ("lib", "lib64")]
targets = [join(root, "usr", lib, "enigma2/python/Plugins/Extensions", name) for lib in ("lib", "lib64")]
existing = [p for p in targets if lexists(p)]
require(len(set(realpath(p) for p in existing)) <= 1, "Multiple Weather installations")
# ARM64 does not imply /usr/lib64. Keep existing installations in place.
# For separate trees prefer the one containing the Enigma2 Python modules.
possible = [p for p in targets if isdir(dirname(p))]
require(possible, "Missing Enigma2 Extensions directory")
def enigma_tree(path):
    plugins = dirname(dirname(path))
    return any(isfile(join(plugins, "Plugin" + ext)) for ext in (".py", ".pyc", ".pyo"))
active = [p for p in possible if enigma_tree(p)]
if existing:
    target = existing[0]
    require(not active or realpath(target) in [realpath(p) for p in active],
            "Weather installation outside active Enigma2 tree")
else:
    choices = active or possible
    require(len(set(realpath(p) for p in choices)) == 1, "Ambiguous Enigma2 Extensions directories")
    target = choices[0]
if realpath(target) != realpath(targets[0]):
    print("Warning: some Weather resources use /usr/lib. Check image paths on this lib64 receiver.", file=sys.stderr)
parent = dirname(dirname(dirname(dirname(target))))
if root != "/":
    require(realpath(target).startswith(root + "/") and realpath(parent).startswith(root + "/"), "Test root escape")
require(not existing or isfile(join(target, "plugin.py")), "Unclear Weather installation")
require(os.stat(parent).st_dev == os.stat(dirname(target)).st_dev, "Different filesystems")
guard()
lock = join(parent, ".speedy_TheWeather.installing")
os.mkdir(lock, 0o700)
stage = join(lock, "new")
previous = join(lock, "previous")
try:
    before = inventory(target)
    personal = personal_data()
    fs = os.statvfs(parent)
    old_size = sum(os.stat(join(target, k)).st_size for k in before if k.startswith("backgrounds/") and before[k])
    require(fs.f_bavail * fs.f_frsize >= 96*1024**2 + old_size, "Insufficient free space")
    os.mkdir(stage)
    unpack(stage)
    merge_backgrounds(join(target, "backgrounds"), join(stage, "backgrounds"))
    ready = inventory(stage)
    guard()
    require(before == inventory(target) and personal == personal_data(), "Weather data changed during preparation")
    require(bool(existing) == lexists(target), "Weather path changed")
    # Do not let a terminal hangup interrupt the short rename / rollback window.
    for sig in (signal.SIGHUP, signal.SIGINT, signal.SIGTERM):
        signal.signal(sig, signal.SIG_IGN)
    if existing:
        backup = tempfile.mkdtemp(prefix=".speedy_TheWeather.previous-", dir=parent)
        os.rename(target, previous)
    try:
        os.rename(stage, target)
        require(inventory(target) == ready and personal == personal_data(), "Final data comparison failed")
        if existing:
            os.rename(previous, join(backup, "manual"))
    except BaseException:
        if lexists(target) and not lexists(stage):
            os.rename(target, stage)
        if lexists(previous):
            os.rename(previous, target)
        if existing and isdir(backup) and not os.listdir(backup):
            os.rmdir(backup)
        raise
    if existing:
        print("Previous Weather tree:", backup, file=sys.stderr)
finally:
    if isdir(stage):
        shutil.rmtree(stage)
    if not os.listdir(lock):
        os.rmdir(lock)
    else:
        print("Preserved recovery directory:", lock, file=sys.stderr)
print(target)
PYTHON
) || die "Weather files or installation state could not be verified"
show_header
show_info
finish_success
exit 0
