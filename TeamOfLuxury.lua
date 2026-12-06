local VERSION = "0.8.43"
script_name("Team of Luxury")
script_description("Team of Luxury | Meniu clan / Clan menu")
script_version(VERSION)

require "lib.moonloader"
local imgui = require "imgui"
local inicfg = require "inicfg"
local sampfuncs = require "sampfuncs"
local sampev = require "lib.samp.events"
local utf8 = require("encoding").UTF8
local vkeys = require "vkeys"
local winmsg = require "windows.message"

local CONFIG_FILE = "TeamOfLuxury.ini"
local RULES_URL = "https://raw.githubusercontent.com/GeorgeMGG/TeamofLuxury/main/Rules"
local DISCORD_INVITE = "https://discord.gg/cWUHDqNYt4"
local WHATSAPP_INVITE = "https://chat.whatsapp.com/H5Txvba3tNYChaJCeGKfEI"
local BZONE_WEBSITE = "https://www.rpg.b-zone.ro/"
local BZONE_FORUM = "https://forum.b-zone.ro/"
local REMOTE_FILE_MAX_BYTES = 64 * 1024
local REMOTE_FILE_TIMEOUT = 20
local translations = {
    overview = { "Prezentare", "Overview" },
    main = { "Principal", "Main" },
    commands = { "Scurtături", "Shortcuts" },
    rules = { "Regulament clan", "Clan rules" },
    sanctions = { "Sancțiuni", "Sanctions" },
    sanctionMember = { "Membru", "Member" },
    sanctionType = { "Sancțiune", "Sanction" },
    sanctionReason = { "Motiv", "Reason" },
    sanctionVerbal = { "Avertisment verbal", "Verbal warning" },
    sanctionWarn = { "Clan Warn", "Clan Warn" },
    sanctionChoose = { "Alege membrul", "Select a member" },
    sanctionRefresh = { "Reîncarcă", "Refresh" },
    sanctionRosterLoading = { "Se încarcă lista de membri…", "Loading the clan roster…" },
    sanctionRosterMissing = { "Lista de membri nu este disponibilă.", "The clan roster is unavailable." },
    sanctionHistory = { "Istoric", "History" },
    sanctionEmpty = { "Nicio sancțiune înregistrată.", "No sanctions recorded." },
    sanctionNewest = { "Recente", "Latest" },
    sanctionOlder = { "Mai vechi", "Older" },
    sanctionLocal = { "Registru local", "Local records" },
    sanctionShared = { "Registru sincronizat", "Shared records" },
    sanctionGitHub = { "Registru GitHub", "GitHub registry" },
    sanctionWorking = { "Se sincronizează…", "Syncing…" },
    sanctionInvalid = { "Alege un membru și completează motivul.", "Select a member and enter a reason." },
    sanctionSaved = { "Sancțiune înregistrată.", "Sanction recorded." },
    sanctionCreate = { "Creează sancțiunea", "Create sanction" },
    sanctionDelete = { "Șterge sancțiunea", "Delete sanction" },
    sanctionConfirmCreate = { "Confirmi crearea sancțiunii?", "Create this sanction?" },
    sanctionConfirmDelete = { "Confirmi ștergerea sancțiunii?", "Delete this sanction?" },
    sanctionConfirm = { "Confirmă", "Confirm" },
    sanctionDeleted = { "Sancțiune ștearsă.", "Sanction deleted." },
    sanctionAccessError = { "Accesul la registrul comun a fost refuzat.", "Access to the shared records was denied." },
    sanctionGitHubAccess = { "Verifică repository-ul, fișierul și accesul tokenului GitHub.",
        "Check the repository, file, and GitHub token permissions." },
    sanctionGitHubInvalid = { "Fișierul GitHub are un format invalid sau este prea mare.",
        "The GitHub registry file is malformed or too large." },
    sanctionSyncError = { "Sincronizarea a eșuat. Poți încerca din nou.", "Sync failed. You can try again." },
    settings = { "Setări", "Settings" },
    close = { "Închide", "Close" },
    shortcutTitle = { "Comenzi prescurtate", "Command shortcuts" },
    shortcutHelp = { "Tastează scurtătura în chat. Apasă pe stare pentru a o schimba.",
        "Type a shortcut in chat. Click its status to change it." },
    shortcutAliases = { "Aliasuri de comandă", "Command aliases" },
    shortcutAmount = { "<cantitate>", "<amount>" },
    status = { "Stare", "Status" },
    clanCommands = { "Comenzi de clan", "Clan commands" },
    destination = { "Destinație", "Destination" },
    automations = { "Comenzi automate", "Automated commands" },
    vehicleAutomation = { "Vehicul", "Vehicle" },
    chatAutomation = { "Comenzi și clan", "Commands and clan" },
    startStop = { "Start-Stop", "Start-Stop" },
    startStopHelp = { "Oprește motorul după 10 secunde pe loc. W sau S îl repornește.",
        "Stops the engine after 10 seconds at rest. W or S restarts it." },
    autoEngine = { "Auto Engine", "Auto Engine" },
    autoEngineHelp = { "Pornește motorul și luminile la indicația serverului.",
        "Starts the engine and turns on the lights when prompted by the server." },
    autoRepair = { "Auto Repair", "Auto Repair" },
    autoRepairHelp = { "Cere confirmare la 350 HP sau mai puțin.",
        "Asks for confirmation at 350 HP or below." },
    autoRefill = { "Auto Refill", "Auto Refill" },
    autoRefillHelp = { "Cere confirmare când mai sunt cel mult 10% sau 10 L.",
        "Asks for confirmation at 10% or 10 L of fuel remaining." },
    autoStationRefuel = { "Alimentare la benzinărie", "Gas station refueling" },
    autoStationRefuelHelp = { "Alimentează rezervorul și canistra la pompă.", "Fills the tank and gas can at the pump." },
    autoServiceEntry = { "Intrare automată la service", "Automatic service entry" },
    autoServiceEntryHelp = { "Trimite /enter când treci prin fața intrării unui Pay-n-Spray.", "Sends /enter when you drive past a Pay-n-Spray entrance." },
    stationEngineTimeout = { "Timpul de oprire a motorului a expirat.", "Timed out waiting for the engine to stop." },
    cvr = { "CVR", "CVR" },
    cvrHelp = { "/acvr pornește numărătoarea. /scvr o anulează.",
        "/acvr starts the countdown. /scvr cancels it." },
    cvrSettings = { "Setări CVR", "CVR settings" },
    cvrAnnounce = { "Anunț înainte de CVR", "Message before CVR" },
    cvrFinal = { "Mesaj la executare", "Message when run" },
    cvrCancel = { "Mesaj la anulare", "Cancellation message" },
    cvrDelay = { "Întârziere în secunde", "Delay in seconds" },
    cvrToken = { "Folosește {seconds} pentru durata aleasă. Mesajele se trimit pe /c.",
        "Use {seconds} for the selected delay. Messages are sent to /c." },
    cvrRunning = { "CVR în %s s", "CVR in %s s" },
    cvrAlready = { "[Team of Luxury] O numaratoare CVR este deja activa.",
        "[Team of Luxury] A CVR countdown is already running." },
    cvrNotRunning = { "[Team of Luxury] Nu exista un CVR programat.",
        "[Team of Luxury] No CVR is scheduled." },
    customCommands = { "Comenzi personalizate", "Custom commands" },
    customCommandsHelp = { "Până la 10 aliasuri pentru mesaje sau comenzi.",
        "Up to 10 aliases for chat messages or commands." },
    customText = { "Mesaj sau comandă", "Message or command" },
    customAlias = { "Alias", "Alias" },
    customBadRow = { "Rândul %d are nevoie de un alias valid și de un text.",
        "Row %d needs a valid alias and a message." },
    customDuplicate = { "Aliasul /%s este deja folosit.", "The alias /%s is already in use." },
    clanAds = { "Anunțuri Clan", "Clan Announcements" },
    clanAdsHelp = { "/luxad trimite un anunț aleatoriu prin /ad.", "/luxad sends a random announcement using /ad." },
    clanAdPresets = { "Anunțuri prestabilite", "Preset announcements" },
    clanAdPersonal = { "Anunțurile tale", "Your announcements" },
    clanAdAdd = { "Adaugă un anunț", "Add an announcement" },
    clanAdEmpty = { "Apasă + ca să adaugi primul anunț.", "Press + to add your first announcement." },
    clanAdRemove = { "Șterge", "Remove" },
    clanAdSaved = { "Anunțurile au fost salvate.", "Announcements saved." },
    clanAdInvalid = { "Anunțul %d trebuie să aibă text compatibil cu chatul, de cel mult 124 de caractere.",
        "Announcement %d needs chat-compatible text of up to 124 characters." },
    clanAdPreset1 = { "Clanul Team of Luxury [LUX] recruteaza membri activi si seriosi! HQ langa CNN LS, 8/8 vehicule. [/sms LUX] pentru invitatie!",
        "Team of Luxury [LUX] is recruiting active & serious members! HQ near CNN LS and 8/8 vehicles. [/sms LUX] for an invite!" },
    clanAdPreset2 = { "Team of Luxury [LUX] isi mareste echipa! Cautam jucatori activi si de treaba. [/sms LUX] pentru invitatie!",
        "Team of Luxury [LUX] is expanding its team! Looking for active and friendly players. [/sms LUX] for an invite!" },
    clanAdPreset3 = { "Team of Luxury [LUX] recruteaza membri activi si sociabili! Colectiv unit si atmosfera super. [/sms LUX] pentru invitatie!",
        "Team of Luxury [LUX] is recruiting active & sociable members! Great atmosphere and united team. [/sms LUX] for an invite!" },
    save = { "Salvează", "Save" },
    cancel = { "Anulează", "Cancel" },
    repairConfirm = { "Vehiculul are cel mult 350 HP. Vrei să-l repari?",
        "The vehicle has 350 HP or less. Repair it?" },
    refillConfirm = { "Nivelul combustibilului este %s. Vrei să alimentezi?",
        "The fuel level is %s. Refuel?" },
    confirmRepair = { "Repară", "Repair" },
    confirmRefill = { "Alimentează", "Refuel" },
    repairRejected = { "[Team of Luxury] Auto Repair a fost oprit dupa refuzul serverului.",
        "[Team of Luxury] Auto Repair was turned off after the server refused the request." },
    welcomeAction = { "Îi urează bun venit jucătorului ales.", "Welcomes the selected player." },
    inviteAction = { "Invită jucătorul ales în clan.", "Invites the selected player to the clan." },
    greetAction = { "Trimite mesajul „Salut!”.", "Sends the message “Salut!”." },
    goodnightAction = { "Trimite mesajul „Noapte buna!”.", "Sends the message “Noapte buna!”." },
    spawnAllAction = { "Scoate vehiculele din garaj.", "Spawns vehicles from the garage." },
    spawnAllStarted = { "Se deschide garajul clanului.", "Opening the clan garage." },
    spawnAllBusy = { "/cvsall ruleaza deja.", "/cvsall is already running." },
    spawnAllDialogOpen = { "Inchide dialogul SA-MP si incearca din nou.", "Close the SA-MP dialog and try again." },
    spawnAllTimeout = { "Serverul nu a deschis dialogul asteptat.", "The server did not open the expected dialog." },
    spawnAllUnexpected = { "Dialog neasteptat. Verifica meniul /cvs.", "Unexpected dialog. Check the /cvs menu." },
    spawnAllChanged = { "Lista vehiculelor s-a schimbat. Ruleaza din nou /cvsall.",
        "The vehicle list changed. Run /cvsall again." },
    spawnAllInterrupted = { "/cvsall s-a oprit deoarece personajul nu mai este activ in joc.",
        "/cvsall stopped because the character is no longer active in-game." },
    spawnAllSummary = { "Vehicule spawnate: %d. Sarite: %d. Cereri neconfirmate: %d.",
        "Vehicles spawned: %d. Skipped: %d. Unconfirmed requests: %d." },
    clanCommandUsage = { "[Team of Luxury] Foloseste %s.", "[Team of Luxury] Use %s." },
    clanPlayerMissing = { "[Team of Luxury] Jucatorul cu ID %s nu este conectat.",
        "[Team of Luxury] Player ID %s is not connected." },
    clanNameMissing = { "[Team of Luxury] Numele jucatorului nu este disponibil.",
        "[Team of Luxury] The player's name is unavailable." },
    clanCommandOffline = { "[Team of Luxury] Conecteaza-te la server pentru a folosi comanda.",
        "[Team of Luxury] Connect to the server to use this command." },
    cmb = { "Lista membrilor clanului", "Clan member list" },
    st = { "Statisticile tale", "Your player statistics" },
    sp = { "Schimbarea locului de spawn", "Change your spawn location" },
    cxp = { "Experiența clanului", "Clan experience" },
    tc = { "Clasamentul clanurilor", "Clan leaderboard" },
    putd = { "Depune droguri în clan.", "Deposits drugs into the clan bank." },
    putmts = { "Depune materiale în clan.", "Deposits materials into the clan bank." },
    putm = { "Depune bani în clan.", "Deposits money into the clan bank." },
    getd = { "Retrage droguri din clan.", "Withdraws drugs from the clan bank." },
    getmts = { "Retrage materiale din clan.", "Withdraws materials from the clan bank." },
    getm = { "Retrage bani din clan.", "Withdraws money from the clan bank." },
    active = { "Activ", "On" },
    inactive = { "Inactiv", "Off" },
    activeShortcut = { "Activă", "On" },
    inactiveShortcut = { "Inactivă", "Off" },
    disabledShortcut = { "[Team of Luxury] /%s este dezactivata.", "[Team of Luxury] /%s is disabled." },
    saveError = { "Setarea nu a putut fi salvată.", "Could not save the setting." },
    wallpaperMissing = { "Wallpaper indisponibil", "Wallpaper unavailable" },
    clanHud = { "HUD clan", "Clan HUD" },
    clanHudHelp = { "Înlocuiește speedometrul serverului în mașină.", "Replaces the server speedometer in vehicles." },
    fullHud = { "HUD complet", "Full HUD" },
    fullHudHelp = { "Activează HUD-ul de clan, vitezometrul, panoul jucătorului și harta.",
        "Enables the clan HUD, speedometer, player panel and minimap." },
    fullHudUnavailable = { "Disponibil pe GTA San Andreas 1.0 US.", "Available on GTA San Andreas 1.0 US." },
    playerMoney = { "BANI", "CASH" },
    playerBank = { "BANCĂ", "BANK" },
    playerHealth = { "VIAȚĂ", "HEALTH" },
    playerArmour = { "ARMURĂ", "ARMOUR" },
    playerAmmo = { "MUNIȚIE", "AMMO" },
    playerWanted = { "URMĂRIRE", "WANTED" },
    minimap = { "HARTĂ", "MAP" },
    checkpointDistance = { "CP · %s", "CP · %s" },
    quickMap = { "Hartă rapidă", "Quick map" },
    quickMapKey = { "Tastă hartă rapidă", "Quick map key" },
    quickMapCapture = { "Apasă o tastă", "Press a key" },
    quickMapKeyHelp = { "Ține tasta apăsată pentru hartă.", "Hold the key to show the map." },
    quickMapMissing = { "Harta nu a putut fi încărcată.", "The map could not be loaded." },
    clanMotion = { "Animații", "Animations" },
    clanMotionHelp = { "Animează butoanele de link, tranzițiile și cadranul.",
        "Animates link buttons, transitions and speedometer." },
    hudPreview = { "Previzualizare HUD", "HUD preview" },
    settingsGeneral = { "General", "General" },
    updatesPage = { "Actualizări", "Updates" },
    updatesInstalled = { "Versiune instalată", "Installed version" },
    updatesOnline = { "Versiune pe GitHub", "GitHub version" },
    updatesCheck = { "Verifică acum", "Check now" },
    updatesChecking = { "Se verifică pe GitHub…", "Checking GitHub…" },
    updatesAuto = { "Verificare la pornire", "Check on startup" },
    updatesAutoHelp = { "Verifică GitHub după prima conectare.", "Checks GitHub after the first connection." },
    updatesMissingUrl = { "Adresa fișierului de versiune nu este configurată.", "The version file URL is not configured." },
    updatesUnchecked = { "Apasă «Verifică acum» pentru a afla versiunea publicată.", "Select Check now to see the published version." },
    updatesCurrent = { "Versiunea instalată este la zi.", "The installed version is up to date." },
    updatesAvailable = { "Este disponibilă o versiune nouă.", "A new version is available." },
    updatesFailed = { "Verificarea pe GitHub a eșuat.", "Could not check GitHub for updates." },
    updatesInvalid = { "Fișierul de versiune are un format nevalid.", "The version file has an invalid format." },
    updatesAnnouncement = { "{6600FF}Team of Luxury: {FFFFFF}Versiunea %s este disponibila. /lux > Setari > Actualizari.",
        "{6600FF}Team of Luxury: {FFFFFF}Version %s is available. /lux > Settings > Updates." },
    memoryPage = { "Memorie", "Memory" },
    memoryFeature = { "MemoryFor4GB", "MemoryFor4GB" },
    memoryFeatureHelp = { "Setează bugetul de streaming la 1.536 MiB.", "Sets the streaming budget to 1,536 MiB." },
    memoryHud = { "Bară RAM în joc", "In-game RAM display" },
    memoryHudHelp = { "Afișează consumul fizic al procesului GTA.", "Shows the GTA process's physical RAM usage." },
    memoryRam = { "RAM GTA", "GTA RAM" },
    memoryHudReference = { "Reper 4 GB", "4 GB reference" },
    memoryStreaming = { "STREAMING", "STREAMING" },
    memoryAmount = { "%.0f MiB", "%.0f MiB" },
    memoryAmountLimit = { "%.0f / %.0f MiB", "%.0f / %.0f MiB" },
    memoryUnsupported = { "Necesită GTA SA 1.0 US cu Large Address Aware, pe Windows x64.",
        "Requires GTA SA 1.0 US with Large Address Aware on 64-bit Windows." },
    memoryWaiting = { "Așteaptă inițializarea streamingului GTA.", "Waiting for GTA streaming to initialize." },
    memoryStandalone = { "MemoryFor4GB rulează separat în MoonLoader.", "MemoryFor4GB is running separately in MoonLoader." },
    memoryChanged = { "Alt mod controlează bugetul de streaming.", "Another mod controls the streaming budget." },
    memoryApplyFailed = { "Bugetul de streaming nu a putut fi aplicat.", "Could not apply the streaming budget." },
    memoryTrim = { "Eliberează memoria", "Free memory" },
    memoryTrimHelp = { "Cere Windows să elibereze RAM rezident din procesul GTA.",
        "Asks Windows to release resident RAM from the GTA process." },
    memoryTrimRunning = { "Se eliberează memoria…", "Freeing memory…" },
    memoryTrimDone = { "RAM imediat după eliberare · %.0f → %.0f MiB", "RAM immediately after trimming · %.0f → %.0f MiB" },
    memoryTrimComplete = { "Windows a finalizat eliberarea memoriei.", "Windows completed the memory trim." },
    memoryTrimFailed = { "Windows nu a putut elibera memoria.", "Windows could not trim the working set." },
    memoryRamToggle = { "Bara RAM este %s.", "The RAM display is %s." },
    language = { "Limba interfeței", "Interface language" },
    health = { "Integritate", "Condition" },
    clanOnline = { "MEMBRI ONLINE", "MEMBERS ONLINE" },
    weeklyXp = { "XP SĂPTĂMÂNAL", "WEEKLY XP" },
    weeklyXpRead = { "HUD Team of Luxury: XP săptămânal = %d.", "Team of Luxury HUD: weekly XP = %d." },
    fuel = { "Combustibil", "Fuel" },
    mileage = { "Kilometraj", "Odometer" },
    locked = { "Încuiat", "Locked" },
    unlocked = { "Descuiat", "Unlocked" },
    refresh = { "Reîncarcă", "Refresh" },
    rulesLoading = { "Se încarcă regulamentul de pe GitHub…", "Loading the clan rules from GitHub…" },
    rulesError = { "Regulamentul nu a putut fi încărcat. Încearcă din nou.",
        "Could not load the clan rules. Please try again." },
    rulesCached = { "Actualizarea a eșuat. Se afișează ultima versiune încărcată.",
        "Refresh failed. Showing the last loaded version." },
    rulesFallback = { "Se afișează versiunea disponibilă în engleză.",
        "Showing the available Romanian version." },
    rulesEmpty = { "Regulamentul nu are conținut.", "No clan rules have been added." },
    discordOpen = { "Deschide pe Discord", "Open on Discord" },
    discordError = { "Linkul Discord nu a putut fi deschis.", "Could not open the Discord link." },
    overviewLinkError = { "Nu s-a putut deschide %s.", "Could not open %s." },
    welcome = {
        "{6600FF}Mesaje Team of Luxury: {FFFFFF}Respectul ne tine impreuna. SPERANTA ne tine in viata. Foloseste: /lux",
        "{6600FF}Team of Luxury System Messages: {FFFFFF}Respect keeps us together. HOPE keeps us alive. USE: /lux"
    },
    initialized = { "HUD Team of Luxury %s initializat.", "Team of Luxury HUD %s initialized." },
    rankRead = { "HUD Team of Luxury: CRank din %s = %s", "Team of Luxury HUD: CRank from %s = %s" },
    rankServer = { "mesajul serverului", "server message" },
    rankLog = { "jurnalul SA-MP", "SA-MP log" },
    rankChat = { "chatul SA-MP", "SA-MP chat" },
    rankMissing = { "HUD Team of Luxury: CRank nu a fost găsit după /stats.",
        "Team of Luxury HUD: CRank was not found after /stats." }
}
local shortcuts = {
    { alias = "cmb", command = "/clanmembers" },
    { alias = "st", command = "/stats" },
    { alias = "sp", command = "/spawnchange" },
    { alias = "cxp", command = "/clanxp" },
    { alias = "tc", command = "/topclan" },
    { alias = "putd", command = "/clandeposit drugs", amount = true },
    { alias = "putmts", command = "/clandeposit materials", amount = true },
    { alias = "putm", command = "/clandeposit money", amount = true },
    { alias = "getd", command = "/clanwithdraw drugs", amount = true },
    { alias = "getmts", command = "/clanwithdraw materials", amount = true },
    { alias = "getm", command = "/clanwithdraw money", amount = true }
}
local clanCommands = {
    { alias = "welcome", target = "nickname", description = "welcomeAction", channels = { "/c" },
        text = "Bine ai venit %s! Sper sa te simti bine la noi in clan." },
    { alias = "cv", target = "id", description = "inviteAction", channels = { "/claninvite" } },
    { alias = "sal", description = "greetAction", channels = { "/c", "/ac" }, text = "Salut!" },
    { alias = "nb", description = "goodnightAction", channels = { "/c", "/ac" }, text = "Noapte buna!" },
    { alias = "cvsall", description = "spawnAllAction", channels = { "/cvs" }, spawnAll = true }
}
local MENU_WIDTH, MENU_HEIGHT = 1100, 610
local LINK_ANIMATION_DURATION = 53 / 30
local HUD_WIDTH, HUD_HEIGHT = 320, 110
local VEHICLE_HUD_WIDTH, VEHICLE_HUD_HEIGHT = 424, 264
local PLAYER_HUD_WIDTH, PLAYER_HUD_HEIGHT = 374, 165
local DIAL_X, DIAL_Y, DIAL_RADIUS = VEHICLE_HUD_WIDTH / 2, 139, 80
local gauge = { first = math.rad(146), last = math.rad(394), ticks = {} }
local STATS_DELAY_TICKS = 8
local STATS_READ_TICKS = 30
local STATS_LOG_READ_LIMIT = 8192
local CHAT_ENTRY_COUNT = 100
local TEXTDRAW_COUNT = 2048 + 256
local GTA_HUD_FLAG, GTA_SCRIPT_RADAR_FLAG, GTA_RADAR_MODE = 0xA444A0, 0xBAA3FB, 0xBA676C
local GTA_RADAR_TRANSFORM = 0x583480
local GTA_RADAR_DISC_SPRITE = 0xBAB208
local EMBLEM_WIDTH, EMBLEM_HEIGHT = 114, 90
local windowFlags = imgui.WindowFlags
local fixedWindowFlags = windowFlags.NoTitleBar + windowFlags.NoResize + windowFlags.NoMove
    + windowFlags.NoScrollbar + windowFlags.NoScrollWithMouse + windowFlags.NoSavedSettings

local function color(r, g, b, a)
    return imgui.ImVec4(r / 255, g / 255, b / 255, (a or 255) / 255)
end

local palette = {
    shell = color(13, 15, 24),
    rail = color(19, 21, 33),
    cover = color(15, 17, 29),
    tile = color(24, 27, 42),
    veil = color(7, 8, 18, 140),
    clear = color(0, 0, 0, 0),
    border = color(65, 60, 94),
    line = color(45, 47, 68),
    text = color(244, 245, 255),
    white = color(255, 255, 255),
    muted = color(174, 179, 203),
    online = color(112, 224, 156),
    offline = color(244, 115, 129),
    violet = color(0x66, 0x00, 0xFF),
    ice = color(156, 239, 246),
    gold = color(246, 194, 135),
    selected = color(0x66, 0x00, 0xFF),
    hover = color(39, 43, 62),
    pressed = color(49, 54, 75),
    hudSurface = color(14, 16, 27, 244),
    gaugeTrack = color(64, 68, 102),
    gaugeDepth = color(39, 31, 70),
    gaugeTicks = color(189, 192, 230, 162),
    gaugeGlow = color(0x66, 0x00, 0xFF, 60),
    gaugeHigh = color(255, 110, 145)
}

local ink = {}
for name, shade in pairs(palette) do
    ink[name] = imgui.ColorConvertFloat4ToU32(shade)
end

local menuOpen = false
local page, settingsPage = "overview", "general"
local textures = {}
local overviewLinkError
local bodyFont, titleFont, glyphRanges
local emblemRects, emblemPalette
local preferences = {
    shortcuts = {}, hud = { enabled = true, full = false }, display = { motion = true, language = "ro" },
    map = { key = vkeys.VK_M or 0x4D },
    sanctions = { url = "", token = "", github_repo = "", github_file = "Sanctions.txt",
        github_branch = "main", github_token = "" },
    memory = { enabled = false, hud = true }, updates = { auto_check = true },
    automations = { startStop = false, autoRepair = false, autoRefill = false, autoEngine = false, autoStationRefuel = false,
        autoServiceEntry = false,
        cvr = false, customCommands = false, clanAds = false },
    cvr = { delay = 10, announce = "Atentie, CVR in {seconds} secunde.", final = "CVR acum.", cancel = "CVR anulat." },
    custom = {}, clanAds = {}
}
local automation = { customAliases = {}, drive = {}, panel = nil,
    adPresets = { "clanAdPreset1", "clanAdPreset2", "clanAdPreset3" } }
local clanTools = {}
local shortcutStates, shortcutsByAlias = preferences.shortcuts, {}
local clanCommandsByAlias = {}
local hudVisible = false
local clanHud = {}
local gameHud = { banner = {}, radarHeader = 34 }
local quickMap = { checkpoints = {} }
local sanctions = { types = { "sanctionVerbal", "sanctionWarn" } }
local streamingMemory = { mib = 1048576, budgetMiB = 1536, address = 0x8A5A80 }
local clanRank, statsRequested, statsDelay = nil, false, 0
local pendingStats
local hudVehicle, vehicleReadouts, needsVehicleSnapshot = nil, {}, false
local hiddenSpeedometer, speedometerScanTicks = {}, 0
local textdrawIndex = {}
local settingsError = false
local rules = {}
local updates = { versionUrl = "https://raw.githubusercontent.com/GeorgeMGG/TeamofLuxury/main/version" }
local animation = { menu = 0, page = 0, time = 0, hud = 0, speed = 0, vehicle = false }
for _, shortcut in ipairs(shortcuts) do
    shortcutsByAlias[shortcut.alias] = shortcut
    shortcutStates[shortcut.alias] = true
end
for _, command in ipairs(clanCommands) do
    command.usage = "/" .. command.alias .. (command.target and " ID" or "")
    command.destination = table.concat(command.channels, "  ·  ") .. (command.target == "id" and " ID" or "")
    clanCommandsByAlias[command.alias] = command
    shortcutStates[command.alias] = true
end

local function tr(key, ...)
    local text = translations[key][preferences.display.language == "en" and 2 or 1]
    if select("#", ...) > 0 then return text:format(...) end
    return text
end

local function clanHudEnabled()
    return preferences.hud.enabled or (preferences.hud.full and gameHud.memory ~= nil)
end

function quickMap.keyName(key)
    if key and key >= 0x08 and key ~= vkeys.VK_ESCAPE and key ~= vkeys.VK_RETURN
            and key ~= vkeys.VK_SHIFT and key ~= vkeys.VK_CONTROL and key ~= vkeys.VK_MENU
            and key ~= vkeys.VK_LSHIFT and key ~= vkeys.VK_RSHIFT
            and key ~= vkeys.VK_LCONTROL and key ~= vkeys.VK_RCONTROL
            and key ~= vkeys.VK_LMENU and key ~= vkeys.VK_RMENU
            and key ~= vkeys.VK_LWIN and key ~= vkeys.VK_RWIN then
        return vkeys.id_to_name(key)
    end
end

local function loadSettings()
    local defaults = { shortcuts = {}, hud = {}, display = {}, memory = {}, automations = {}, cvr = {},
        custom = {}, clanAds = {}, map = {}, sanctions = {}, updates = {} }
    local ok, config = pcall(inicfg.load, defaults, CONFIG_FILE)
    if not ok or not config then return end

    for alias in pairs(shortcutStates) do
        shortcutStates[alias] = config.shortcuts[alias] ~= false
    end
    preferences.hud.enabled = config.hud.enabled ~= false
    preferences.hud.full = config.hud.full == true
    preferences.display.motion = config.display.motion ~= false
    preferences.display.language = config.display.language == "en" and "en" or "ro"
    local mapKey = tonumber((config.map or defaults.map).key)
    if quickMap.keyName(mapKey) then preferences.map.key = mapKey end
    local registry = config.sanctions or defaults.sanctions
    for key in pairs(preferences.sanctions) do
        if type(registry[key]) == "string" then preferences.sanctions[key] = registry[key] end
    end
    local memorySettings = config.memory or defaults.memory
    preferences.memory.enabled = memorySettings.enabled == true
    preferences.memory.hud = memorySettings.hud ~= false
    preferences.updates.auto_check = (config.updates or defaults.updates).auto_check ~= false
    for key in pairs(preferences.automations) do
        if type(config.automations[key]) == "boolean" then preferences.automations[key] = config.automations[key] end
    end
    for _, key in ipairs{"announce", "final", "cancel"} do
        if config.cvr[key] ~= nil then preferences.cvr[key] = config.cvr[key] end
    end
    preferences.cvr.delay = math.max(0, math.floor(tonumber(config.cvr.delay) or 10))
    preferences.custom = config.custom
    preferences.clanAds = config.clanAds or defaults.clanAds
    automation.reloadCustom()
end

local function changeSetting(section, key, value)
    local previous = section[key]
    if value == previous then return true end
    section[key] = value
    local ok, saved = pcall(inicfg.save, preferences, CONFIG_FILE)
    settingsError = not ok or not saved
    if settingsError then
        section[key] = previous
    end
    return not settingsError
end

local function clearSubmittedChat()
    sampSetChatInputText("")
    sampSetChatInputEnabled(false)
    consumeWindowMessage()
end

local function executeClanCommand(command, arguments)
    if sampGetGamestate() ~= sampfuncs.GAMESTATE_CONNECTED then
        sampAddChatMessage(tr("clanCommandOffline"), 0xFFFFFF)
        return
    end

    local argument = arguments:match("^%s*(.-)%s*$")
    local payload = command.text
    if command.target then
        local id = tonumber(argument:match("^%d+$"))
        if not id then
            sampAddChatMessage(tr("clanCommandUsage", command.usage), 0xFFFFFF)
            return
        end
        if id >= sampfuncs.MAX_PLAYERS or not sampIsPlayerConnected(id) then
            sampAddChatMessage(tr("clanPlayerMissing", argument), 0xFFFFFF)
            return
        end
        if command.target == "nickname" then
            local nickname = sampGetPlayerNickname(id)
            if type(nickname) ~= "string" or nickname == "" then
                sampAddChatMessage(tr("clanNameMissing"), 0xFFFFFF)
                return
            end
            payload = command.text:format(nickname)
        else
            payload = tostring(id)
        end
    elseif argument ~= "" then
        sampAddChatMessage(tr("clanCommandUsage", command.usage), 0xFFFFFF)
        return
    end

    if command.spawnAll then
        clanTools.startSpawnAll()
        return
    end

    for _, channel in ipairs(command.channels) do
        sampSendChat(channel .. " " .. payload)
    end
end

local function handleChatCommand()
    local text = sampGetChatInputText()
    local alias, arguments = text:match("^/([^%s]+)(.*)$")
    if not alias then return end
    alias = alias:lower()
    if alias == "clanmembers" or (alias == "cmb" and shortcutStates.cmb) then
        clanHud.rosterRequested, clanHud.backgroundRosterUntil = true, nil
    end
    local command = clanCommandsByAlias[alias]
    if command then
        -- Handle the shared command names before TowTruckHelper's SA-MP registrations.
        clearSubmittedChat()
        if shortcutStates[alias] then
            executeClanCommand(command, arguments)
        else
            sampAddChatMessage(tr("disabledShortcut", alias), 0xFFFFFF)
        end
        return
    end
    if automation.handleCommand(alias, arguments) then return end
    local shortcut = shortcutsByAlias[alias]
    if not shortcut then return end

    if not shortcutStates[alias] then
        clearSubmittedChat()
        sampAddChatMessage(tr("disabledShortcut", shortcut.alias), 0xFFFFFF)
        return
    end
    if shortcut.amount then
        local amount = arguments:match("^%s*(%d+)%s*$")
        if not amount or not amount:find("[1-9]") then
            clearSubmittedChat()
            sampAddChatMessage(tr("clanCommandUsage", "/" .. alias .. " " .. tr("shortcutAmount")), 0xFFFFFF)
            return
        end
        arguments = " " .. amount
    end

    -- Rewrite the submitted text before SA-MP dispatches any local command.
    sampSetChatInputText(shortcut.command .. arguments)
end

local function updateImguiProcess()
    local interactive = menuOpen or automation.prompt ~= nil
    imgui.ShowCursor = interactive
    imgui.LockPlayer = interactive
    imgui.DisableInput = not interactive
    imgui.Process = interactive or quickMap.open == true or quickMap.preload == true
        or (clanHudEnabled() and hudVisible) or streamingMemory.hudVisible()
end

local function setMenuOpen(open)
    if quickMap.open then quickMap.setOpen(false) end
    menuOpen = open
    quickMap.capture = nil
    animation.time, overviewLinkError = 0, nil
    automation.panel, automation.draft = nil, nil
    if sanctions.confirmation then sanctions.confirmation.cancel = true end
    settingsPage = "general"
    if open then
        page = "overview"
        animation.menu, animation.page = 0, 0
    end
    updateImguiProcess()
end

function quickMap.setOpen(open)
    if open == quickMap.open then return end
    quickMap.open = open
    if open then
        quickMap.x, quickMap.y = getCharCoordinates(PLAYER_PED)
        local memory = gameHud.memory
        if memory then
            if memory.getuint8(GTA_HUD_FLAG) ~= 0 then
                displayHud(false)
                quickMap.hiddenHud = true
            end
            if type(displayRadar) == "function" and memory.getuint8(GTA_SCRIPT_RADAR_FLAG) == 0 then
                displayRadar(false)
                quickMap.hiddenRadar = true
            end
        end
        if type(sampGetChatDisplayMode) == "function" and type(sampSetChatDisplayMode) == "function" then
            local ok, previous = pcall(sampGetChatDisplayMode)
            if ok and type(previous) == "number" and pcall(sampSetChatDisplayMode, 0) then
                quickMap.chatMode = previous
            end
        end
    else
        if quickMap.hiddenHud then displayHud(true) end
        if quickMap.hiddenRadar then displayRadar(true) end
        if quickMap.chatMode ~= nil then pcall(sampSetChatDisplayMode, quickMap.chatMode) end
        quickMap.hiddenHud, quickMap.hiddenRadar, quickMap.chatMode = nil, nil, nil
    end
    updateImguiProcess()
end

function quickMap.canOpen()
    return not menuOpen and not automation.prompt and isSampAvailable()
        and sampGetGamestate() == sampfuncs.GAMESTATE_CONNECTED and sampIsLocalPlayerSpawned()
        and not isPauseMenuActive() and not sampIsChatInputActive() and not sampIsDialogActive()
        and not sampIsScoreboardOpen() and not isSampfuncsConsoleActive()
end

function quickMap.handleKey(message, key)
    if message == winmsg.WM_KILLFOCUS then
        quickMap.heldKey, quickMap.mapKey = nil, nil
        if quickMap.open then quickMap.setOpen(false) end
        return
    end
    if message ~= winmsg.WM_KEYDOWN and message ~= winmsg.WM_KEYUP then return end
    if quickMap.mapKey == key then
        consumeWindowMessage()
        if message == winmsg.WM_KEYUP then
            quickMap.mapKey = nil
            if quickMap.open then quickMap.setOpen(false) end
        end
        return true
    end
    if quickMap.heldKey == key then
        consumeWindowMessage()
        if message == winmsg.WM_KEYUP then
            quickMap.heldKey = nil
        end
        return true
    end
    if message ~= winmsg.WM_KEYDOWN then return end

    if menuOpen and quickMap.capture then
        if key == vkeys.VK_ESCAPE then
            quickMap.capture = nil
        elseif quickMap.keyName(key) then
            changeSetting(preferences.map, "key", key)
            quickMap.capture = nil
        end
    elseif quickMap.open and key == vkeys.VK_ESCAPE then
        quickMap.setOpen(false)
    elseif key == preferences.map.key and quickMap.canOpen() then
        quickMap.mapKey = key
        quickMap.setOpen(true)
        consumeWindowMessage()
        return true
    else
        return
    end
    quickMap.heldKey = key
    consumeWindowMessage()
    return true
end

function quickMap.setCheckpoint(kind, x, y)
    if x == nil or y == nil then return end
    quickMap.checkpoints[kind] = { x = x, y = y }
    quickMap.activeCheckpoint = kind
end

function quickMap.clearCheckpoint(kind)
    quickMap.checkpoints[kind] = nil
    if quickMap.activeCheckpoint == kind then
        quickMap.activeCheckpoint = next(quickMap.checkpoints)
    end
end

function sampev.onSetCheckpoint(position)
    quickMap.setCheckpoint("normal", position.x, position.y)
end

function sampev.onSetRaceCheckpoint(_, position)
    quickMap.setCheckpoint("race", position.x, position.y)
end

function sampev.onDisableCheckpoint()
    quickMap.clearCheckpoint("normal")
end

function sampev.onDisableRaceCheckpoint()
    quickMap.clearCheckpoint("race")
end

function quickMap.readExistingCheckpoints()
    if not gameHud.memory or type(sampGetMiscInfoPtr) ~= "function" then return end
    local memory, base = gameHud.memory, sampGetBase()
    if not base or base == 0 then return end
    local pe = base + memory.getuint32(base + 0x3C)
    -- Check the loaded SA-MP version before using its packed CGame layout.
    if memory.getuint32(pe + 0x28) ~= 0x31DF13 then return end
    local game = sampGetMiscInfoPtr()
    if not game or game == 0 then return end
    local active = quickMap.activeCheckpoint
    if not quickMap.checkpoints.normal and memory.getuint32(game + 0x24) == 1 then
        quickMap.setCheckpoint("normal", memory.getfloat(game + 0x0C), memory.getfloat(game + 0x10))
    end
    if not quickMap.checkpoints.race and memory.getuint32(game + 0x49) == 1 then
        quickMap.setCheckpoint("race", memory.getfloat(game + 0x2C), memory.getfloat(game + 0x30))
    end
    if active then quickMap.activeCheckpoint = active end
end

function quickMap.update(connected, spawned, x, y)
    if not connected then
        quickMap.clearCheckpoint("normal")
        quickMap.clearCheckpoint("race")
        quickMap.initialized, quickMap.heldKey, quickMap.mapKey = nil, nil, nil
    elseif spawned and not quickMap.initialized then
        quickMap.initialized = true
        quickMap.readExistingCheckpoints()
    end
    if spawned and not quickMap.textureChecked then quickMap.preload = true end
    if quickMap.open and (not spawned or automation.prompt or isPauseMenuActive() or sampIsDialogActive()
            or sampIsScoreboardOpen() or isSampfuncsConsoleActive()) then
        quickMap.setOpen(false)
    end
    if quickMap.open and not x then x, y = getCharCoordinates(PLAYER_PED) end
    quickMap.x, quickMap.y = x, y
end

function quickMap.distance()
    local checkpoint = quickMap.checkpoints[quickMap.activeCheckpoint]
    if not checkpoint or not quickMap.x then return end
    local dx, dy = quickMap.x - checkpoint.x, quickMap.y - checkpoint.y
    local metres = math.sqrt(dx * dx + dy * dy)
    if metres < 999.5 then return ("%.0f m"):format(metres) end
    local distance = ("%.2f km"):format(metres / 1000)
    if preferences.display.language == "ro" then distance = distance:gsub("%.", ",", 1) end
    return distance
end

local function syncClanHud(connected)
    if not connected then
        clanHud.online, clanHud.nextCountAt = nil, nil
        return
    end
    if not hudVisible then return end

    local now = getGameTimer()
    if now < (clanHud.nextCountAt or now) then return end
    local found, localId = sampGetPlayerIdByCharHandle(PLAYER_PED)
    if not found then return end
    local count = 0
    for id = 0, sampfuncs.MAX_PLAYERS - 1 do
        if id ~= localId and sampIsPlayerConnected(id) then
            local nickname = sampGetPlayerNickname(id)
            if type(nickname) == "string" then
                local name = nickname:lower()
                if name:match("^%[lux%]") or name:match("%[lux%]$") then count = count + 1 end
            end
        end
    end
    clanHud.online, clanHud.nextCountAt = count, now + 1000
end

local function readClanRank(text, source)
    if type(text) ~= "string" then return end
    local clean = text:gsub("{%x+}", ""):gsub("~%a~", ""):gsub("\194\160", " ")
    local lower = clean:lower()
    if pendingStats then
        local _, bank = lower:match("%f[%a]cash%s*%[([%$%d., %-]+)%]%s*ban[ck]a?%s*%[([%$%d., %-]+)%]")
        local balance = bank and tonumber((bank:gsub("[^%d%-]", "")))
        if balance ~= nil then
            gameHud.bankBalance, pendingStats.bank = balance, true
        end
        if pendingStats.rank and pendingStats.bank then
            pendingStats = nil
            return
        end
    end
    local tag, rankStart = lower:match("%f[%a]clan%s*:%s*clan%s*%[([^%]]*)%]%s*crank%s*:?%s*%[()")
    local rank = rankStart and clean:match("^([^%]]*)%]", rankStart)
    if rank then
        rank = rank:gsub("%s+", " "):match("^%s*(.-)%s*$")
        tag = tag:match("^%s*(.-)%s*$")
    elseif ("\n" .. lower .. "\n"):match("\n[ \t]*clan[ \t]*:[ \t]*none[ \t]*\r?\n")
        or ("\n" .. lower .. "\n"):match("\n[ \t]*clan[ \t]*:[ \t]*%-[ \t]*\r?\n") then
        tag, rank = "", ""
    else
        return
    end

    local previousRank = clanRank
    statsRequested = true
    local fromStats = pendingStats ~= nil
    if fromStats then
        sanctions.clanTag = tag
        pendingStats.rank = true
        if pendingStats.bank then pendingStats = nil end
    end
    if tag == "" or tag == "none" or tag == "-" or rank == "" or rank:lower() == "none" or rank == "-" then
        clanRank = nil
    elseif utf8:encode(rank, "UTF-8") == rank then
        clanRank = rank
    else
        clanRank = utf8:encode(rank, "CP1250")
    end
    if fromStats then sanctions.clanRank = clanRank end
    if clanRank and clanRank ~= previousRank then
        print(tr("rankRead", tr(source), clanRank))
    end
end

function sampev.onServerMessage(_, text)
    readClanRank(text, "rankServer")
    automation.onServerMessage(text)
    if clanTools.spawnAll then clanTools.confirmSpawn(text) end
end

local function cleanRosterText(text)
    return text:gsub("{%x+}", ""):gsub("~%a~", ""):gsub("\194\160", " ")
end

local function isRosterCaption(title)
    if type(title) ~= "string" then return false end
    local caption = cleanRosterText(title):lower()
    return caption:match("^%s*members%s*:%s*%d+%s*/%s*%d+%s+online%s*$") ~= nil
end

local function rosterCells(line)
    if not line:find("\t", 1, true) then line = line:gsub("  +", "\t") end
    local cells = {}
    for cell in (line .. "\t"):gmatch("([^\t]*)\t") do
        cells[#cells + 1] = cell:match("^%s*(.-)%s*$")
    end
    return cells
end

local function clanLoginName(nickname)
    return nickname:gsub("^%[[Ll][Uu][Xx]%]%s*", ""):gsub("%s*%[[Ll][Uu][Xx]%]$", "")
end

function sanctions.role()
    if sanctions.clanTag ~= "lux" or not sanctions.clanRank then return end
    local name = sanctions.clanRank:gsub("%s*%(%d+%)%s*$", ""):lower()
    if name == "master overseer" or name == "superior authority" then return name end
end

do
    local kinds = { "verbal", "clan_warn" }

    local function trimmed(text)
        return (text or ""):match("^%s*(.-)%s*$")
    end

    local function playerName()
        local found, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
        local name = found and sampGetPlayerNickname(id)
        return type(name) == "string" and clanLoginName(name) or nil
    end

    local function localPath()
        return getWorkingDirectory() .. "\\config\\TeamOfLuxurySanctions.jsonl"
    end

    local function codec()
        if not sanctions.json then
            local ok, json = pcall(require, "dkjson")
            sanctions.json = ok and json or {
                encode = encodeJson,
                decode = function(text)
                    local decoded, data = pcall(decodeJson, text)
                    if decoded then return data end
                end
            }
        end
        return sanctions.json
    end

    local function validEntry(entry)
        return type(entry) == "table" and type(entry.member) == "string" and type(entry.author) == "string"
            and type(entry.reason) == "string" and type(entry.createdAt) == "string"
            and (entry.kind == kinds[1] or entry.kind == kinds[2])
    end

    local function readLocal()
        if sanctions.records then return end
        local records, deleted = {}, {}
        local file = io.open(localPath(), "r")
        if file then
            local lineNumber = 0
            for line in file:lines() do
                lineNumber = lineNumber + 1
                local entry = codec().decode(line)
                if validEntry(entry) then
                    entry.id = type(entry.id) == "string" and entry.id or "line-" .. lineNumber
                    records[#records + 1] = entry
                elseif type(entry) == "table" and type(entry.deletedId) == "string" then
                    deleted[entry.deletedId] = true
                end
            end
            file:close()
        end
        sanctions.records = {}
        for i = #records, 1, -1 do
            local entry = records[i]
            if not deleted[entry.id] then sanctions.records[#sanctions.records + 1] = entry end
        end
    end

    local function appendLocal(entry)
        local file = io.open(localPath(), "a")
        if not file then return end
        local written = file:write(codec().encode(entry), "\n")
        local closed = file:close()
        return written and closed
    end

    local function removeFromHistory(id)
        for i, record in ipairs(sanctions.records or {}) do
            if record.id == id then
                table.remove(sanctions.records, i)
                return
            end
        end
    end

    function sanctions.usesGitHub()
        return trimmed(preferences.sanctions.github_repo) ~= ""
    end

    function sanctions.isShared()
        return sanctions.usesGitHub() or trimmed(preferences.sanctions.url) ~= ""
    end

    local function requestService(method, entry, before)
        local url, token = trimmed(preferences.sanctions.url), trimmed(preferences.sanctions.token)
        local protocol, host, port, path = url:match("^(https?)://([%w.%-]+):?(%d*)(/[%w/_.%-]*)$")
        local secure = protocol == "https"
        port = tonumber(port) or (secure and 443 or 80)
        local author = sanctions.author
        if not host or (not secure and host ~= "127.0.0.1") or port < 1 or port > 65535
                or #token ~= 64 or not token:match("^%x+$") or not author or not author:match("^[%w_%.%[%]%(%)%$@=+%-]+$") then
            return nil, "sanctionAccessError"
        end
        local runner = require("effil").thread(function(...)
            return require("TeamOfLuxurySanctionsHttp")(...)
        end)
        if before then path = path .. "?before=" .. before end
        if method == "DELETE" then path = path .. "/" .. entry.id end
        local body = method == "POST" and codec().encode(entry) or ""
        return runner(method, host, port, secure, path, token, author, body)
    end

    local function requestGitHub(method, entry, before)
        local config = preferences.sanctions
        local runner = require("effil").thread(function(...)
            return require("TeamOfLuxurySanctionsGitHub")(...)
        end)
        if method == "DELETE" then
            entry = { id = entry.id, author = sanctions.author, deletedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") }
        end
        return runner(method, trimmed(config.github_repo), trimmed(config.github_file),
            trimmed(config.github_branch), trimmed(config.github_token), entry and codec().encode(entry) or "", before)
    end

    local function startRequest(method, entry, before)
        local execute = sanctions.usesGitHub() and requestGitHub or requestService
        local ok, worker, errorKey = pcall(execute, method, entry, before)
        if not ok or not worker then
            sanctions.error = ok and errorKey or "sanctionSyncError"
            return
        end
        sanctions.job = { worker = worker, method = method, entry = entry, before = before }
        sanctions.error = nil
    end

    local function finishEntry()
        sanctions.selected, sanctions.draft, sanctions.retry = nil, nil, nil
        sanctions.error, sanctions.feedback = nil, "sanctionSaved"
    end

    local function canModerate()
        return sanctions.role() ~= nil and sanctions.author ~= nil and not sanctions.job
            and playerName() == sanctions.author
    end

    function sanctions.requestCreate()
        if not canModerate() or sanctions.confirmation then return end
        sanctions.feedback = nil
        local selected = sanctions.selected and sanctions.memberSet and sanctions.memberSet[sanctions.selected:lower()]
        local reason = trimmed(sanctions.draft.reason.v)
        local kind = kinds[sanctions.draft.kind.v + 1]
        if not selected or reason == "" or #reason > 400 or not kind or reason:find("[%z\1-\31\127]") then
            sanctions.error = "sanctionInvalid"
            return
        end
        local entry = { member = selected.name, kind = kind, reason = reason }
        sanctions.confirmation = { method = "POST", entry = entry, author = sanctions.author, open = true }
    end

    function sanctions.requestDelete(record)
        if not canModerate() or sanctions.confirmation then return end
        if sanctions.isShared() and not sanctions.usesGitHub() then
            if type(record.id) ~= "number" or record.id <= 0 or record.id % 1 ~= 0 then return end
        elseif type(record.id) ~= "string" then
            return
        end
        sanctions.feedback = nil
        sanctions.confirmation = { method = "DELETE", entry = record, author = sanctions.author, open = true }
    end

    local function newId()
        return ("%08x-%08x-%08x"):format(os.time(), getGameTimer(), math.random(0x7FFFFFFF))
    end

    local function createEntry(entry)
        if sanctions.isShared() then
            local last = sanctions.retry
            if last and last.member == entry.member and last.kind == entry.kind and last.reason == entry.reason then
                entry.requestId = last.requestId
            else
                entry.requestId = newId()
            end
            if sanctions.usesGitHub() then
                entry.id, entry.author = entry.requestId, sanctions.author
                entry.createdAt = last and last.requestId == entry.requestId and last.createdAt or os.date("!%Y-%m-%dT%H:%M:%SZ")
            end
            sanctions.retry = entry
            startRequest("POST", entry)
            return
        end
        entry.id, entry.author, entry.createdAt = newId(), sanctions.author, os.date("!%Y-%m-%dT%H:%M:%SZ")
        readLocal()
        if appendLocal(entry) then
            table.insert(sanctions.records, 1, entry)
            finishEntry()
        else
            sanctions.error = "sanctionSyncError"
        end
    end

    local function finishDeletion(id)
        removeFromHistory(id)
        sanctions.error, sanctions.feedback = nil, "sanctionDeleted"
    end

    function sanctions.finishConfirmation(accepted)
        local action = sanctions.confirmation
        sanctions.confirmation = nil
        if not accepted or not action or action.cancel or not canModerate() or action.author ~= sanctions.author then return end
        if action.method == "POST" then
            createEntry(action.entry)
        elseif sanctions.isShared() then
            startRequest("DELETE", action.entry)
        elseif appendLocal({ deletedId = action.entry.id, author = sanctions.author, deletedAt = os.date("!%Y-%m-%dT%H:%M:%SZ") }) then
            finishDeletion(action.entry.id)
        else
            sanctions.error = "sanctionSyncError"
        end
    end

    function sanctions.update(connected)
        local author = connected and sanctions.role() and playerName() or nil
        if sanctions.author ~= author then
            if sanctions.confirmation then sanctions.confirmation.cancel = true end
            sanctions.author, sanctions.records, sanctions.draft, sanctions.job = author, nil, nil, nil
            sanctions.selected, sanctions.more, sanctions.before, sanctions.nextPoll = nil, nil, nil, nil
            sanctions.error, sanctions.feedback, sanctions.retry = nil, nil, nil
        end
        if not author then return end
        local job = sanctions.job
        if job then
            local status = job.worker:status()
            if status == "running" or status == "paused" then return end
            sanctions.job = nil
            local ok, code, body = pcall(function() return job.worker:get(0) end)
            local data = ok and (code == 200 or code == 201) and type(body) == "string" and codec().decode(body)
            if type(data) == "table" and job.method == "POST" and validEntry(data.record) then
                sanctions.before, sanctions.nextPoll = nil, nil
                finishEntry()
            elseif type(data) == "table" and job.method == "DELETE" and data.deleted == true then
                finishDeletion(job.entry.id)
            elseif type(data) == "table" and job.method == "GET" and type(data.records) == "table" then
                local records = {}
                for _, entry in ipairs(data.records) do
                    if validEntry(entry) then records[#records + 1] = entry end
                end
                sanctions.records, sanctions.more, sanctions.before = records, data.more == true, job.before
            else
                if sanctions.usesGitHub() and (code == 401 or code == 403 or code == 404) then
                    sanctions.error = "sanctionGitHubAccess"
                elseif sanctions.usesGitHub() and (code == 422 or code == 413) then
                    sanctions.error = "sanctionGitHubInvalid"
                else
                    sanctions.error = (code == 401 or code == 403) and "sanctionAccessError" or "sanctionSyncError"
                end
            end
        end
        if not menuOpen or page ~= "sanctions" or sanctions.confirmation then return end
        if not sanctions.isShared() then
            readLocal()
        elseif not sanctions.before and (not sanctions.nextPoll or getGameTimer() >= sanctions.nextPoll) then
            sanctions.nextPoll = getGameTimer() + 30000
            startRequest("GET")
        end
    end

    function sanctions.refresh(before)
        if not sanctions.role() or not sanctions.author or sanctions.job then return end
        sanctions.nextPoll = getGameTimer() + 30000
        startRequest("GET", nil, before)
    end

    function sanctions.typeLabel(kind)
        return tr(sanctions.types[kind == kinds[2] and 2 or 1])
    end
end

do
    local reconnect = {}
    local dialogTimeout, garageRetryDelay, confirmationTimeout = 8000, 2000, 1600

    -- Clan Reconnect adapted from SideLo's CLEO script.
    function clanTools.syncNickname(connected, spawned, now)
        if (connected and not spawned) or not isSampAvailable() then return end

        local address, port = sampGetCurrentServerAddress()
        if not address or address == "" or not port then return end
        if address ~= reconnect.address or port ~= reconnect.port then
            reconnect = { address = address, port = port }
        end

        if not spawned and now < (reconnect.retryAt or 0) then return end

        local found, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
        if found then reconnect.id = id end
        if not reconnect.id or (spawned and not found) then return end
        local nickname = sampGetPlayerNickname(reconnect.id)
        if type(nickname) ~= "string" or nickname == "" then return end
        local loginName = clanLoginName(nickname)
        if loginName == "" then return end
        if spawned then
            -- A script reload in-game may see the clan tag before it sees the login name.
            if not reconnect.nickname or loginName:lower() ~= reconnect.nickname:lower() then
                reconnect.nickname = loginName
            end
            reconnect.retryAt = nil
        elseif nickname == loginName then
            reconnect.nickname = reconnect.nickname or loginName
        elseif reconnect.nickname and loginName:lower() == reconnect.nickname:lower() then
            reconnect.retryAt = now + 1000
            sampSetLocalPlayerName(reconnect.nickname)
        end
    end

    local function notify(key, ...)
        sampAddChatMessage("{6600FF}Team of Luxury System Messages: {FFFFFF}" .. tr(key, ...), -1)
    end

    local function finishSpawnAll(reason)
        local job = clanTools.spawnAll
        clanTools.spawnAll = nil
        if reason then notify(reason) end
        notify("spawnAllSummary", job.confirmed, job.skipped, job.submitted - job.confirmed)
    end

    local function dialogLabel(text)
        text = text or ""
        if utf8:encode(text, "UTF-8") ~= text then text = utf8:encode(text, "CP1250") end
        return cleanRosterText(text):gsub("ă", "a"):gsub("Ă", "a"):gsub("â", "a"):gsub("Â", "a")
            :gsub("î", "i"):gsub("Î", "i"):gsub("ș", "s"):gsub("ş", "s"):gsub("Ș", "s"):gsub("Ş", "s")
            :gsub("ț", "t"):gsub("ţ", "t"):gsub("Ț", "t"):gsub("Ţ", "t")
            :lower():match("^%s*(.-)%s*$")
    end

    local function isClanGarage(caption)
        return caption:find("vehiculele clanului", 1, true) or caption:find("vehicule clan", 1, true)
            or caption:find("masinile clanului", 1, true) or caption:find("garajul clanului", 1, true)
            or caption:find("clan vehicles", 1, true) or caption:find("clan cars", 1, true)
            or caption:find("clan garage", 1, true)
            or caption:match("^garajul%s+team of luxury%s*%(%d+%s+locuri%)$")
            or caption:match("^garajul%s+team of luxury%s*%(%d+%s+loc%)$")
    end

    local function isGarageList(caption, style, text)
        if isClanGarage(caption) then return true end
        if style ~= 5 or not caption:match("^garajul%s+.+%s*%(%d+%s+loc%a*%)$") then return false end

        local header = rosterCells(dialogLabel(text:match("[^\r\n]+")))
        return header[1] == "vehicle" and header[2] == "rank" and header[3] == "status"
            and header[4] == "despawn time"
    end

    local function dialogRows(style, text)
        local rows = {}
        for line in text:gmatch("[^\r\n]+") do rows[#rows + 1] = line end
        if style == 5 then table.remove(rows, 1) end
        return rows
    end

    local function garageVehicles(rows)
        local vehicles = {}
        for row, text in ipairs(rows) do
            local cells = rosterCells(dialogLabel(text))
            local name = cells[1] or ""
            if name:match("^#?%d+$") then name = cells[2] or "" end
            name = name:gsub("^#?%d+[%.%):%-]%s*", ""):gsub("%s*%(vip%)$", ""):gsub("%s+[%[(].*$", "")
            if name ~= "" and not name:match("^<.*>$") and not name:match("^%-%-+")
                    and not name:match("^slot%f[%A]") and not name:match("^empty%f[%A]")
                    and not name:match("^next%f[%A]") and not name:match("^previous%f[%A]")
                    and name ~= "inapoi" and name ~= "inainte" and name ~= "back"
                    and name ~= "close" and name ~= "inchide"
                    and not name:match("^nu ai vehicule") and not name:match("^no vehicles") then
                vehicles[#vehicles + 1] = { index = row - 1, name = name }
            end
        end
        return vehicles
    end

    local function getSpawnAction(rows)
        local spawnIndex, hasVehicleAction, hasInformation, hasRankAction
        for row, text in ipairs(rows) do
            local label = dialogLabel(text:match("^[^\t]*"))
            if label:match("^spawneaza%f[%A]") or label == "spawn" or label == "spawn vehicle" then
                spawnIndex = spawnIndex or row - 1
                hasVehicleAction = true
            elseif label:match("^despawneaza%f[%A]") or label:match("^despawn%f[%A]")
                    or label:match("^tracteaza%f[%A]") or label:match("^tow%f[%A]")
                    or label:match("^deblocheaza%f[%A]") or label:match("^unlock%f[%A]")
                    or label:match("^vinde%f[%A]") or label:match("^sell%f[%A]") then
                hasVehicleAction = true
            elseif label == "informatii" or label == "information" or label == "vehicle information" then
                hasInformation = true
            elseif label == "schimba rank" or label == "change rank" or label == "set rank" then
                hasRankAction = true
            end
        end
        return spawnIndex, hasVehicleAction, hasInformation, hasRankAction
    end

    function clanTools.confirmSpawn(text)
        local job = clanTools.spawnAll
        if not job.ownName or job.confirmed == job.submitted then return end

        local actor, model = dialogLabel(text):match("^(%S+) a spawnat (.-)%-ul clanului la locul sau de parcare%.?$")
        local pending = model and job.pendingSpawns[model]
        if pending and pending > 0 and clanLoginName(actor) == job.ownName then
            job.pendingSpawns[model] = pending - 1
            job.confirmed = job.confirmed + 1
        end
    end

    function clanTools.startSpawnAll()
        if clanTools.spawnAll then
            notify("spawnAllBusy")
        elseif not sampIsLocalPlayerSpawned() then
            sampAddChatMessage(tr("clanCommandOffline"), 0xFFFFFF)
        elseif sampIsDialogActive() or clanHud.backgroundRosterUntil then
            notify("spawnAllDialogOpen")
        else
            local found, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
            local nickname = found and sampGetPlayerNickname(id)
            local job = {
                phase = "request", due = getGameTimer(), next = 1, interval = 500,
                submitted = 0, skipped = 0, confirmed = 0, pendingSpawns = {},
                ownName = type(nickname) == "string" and clanLoginName(nickname):lower() or nil
            }
            clanTools.spawnAll = job
            notify("spawnAllStarted")
            lua_thread.create(function()
                wait(0)
                while clanTools.spawnAll == job do
                    local spawned = isSampAvailable() and sampGetGamestate() == sampfuncs.GAMESTATE_CONNECTED
                        and sampIsLocalPlayerSpawned()
                    clanTools.tickSpawnAll(spawned, getGameTimer())
                    if clanTools.spawnAll == job then wait(25) end
                end
            end)
        end
    end

    function clanTools.tickSpawnAll(spawned, now)
        local job = clanTools.spawnAll
        if not job then return end
        if not spawned or not shortcutStates.cvsall then
            finishSpawnAll(not spawned and "spawnAllInterrupted" or nil)
            return
        end
        if job.phase == "confirm" then
            if job.confirmed == job.submitted or now >= job.deadline then finishSpawnAll() end
            return
        end
        if sampIsDialogActive() then
            finishSpawnAll("spawnAllUnexpected")
            return
        end

        local reply = job.reply
        if reply then
            if now < job.due then return end
            job.reply = nil
            if job.phase == "garage" then
                if not reply.index then
                    sampSendDialogResponse(reply.id, 0, -1, "")
                    finishSpawnAll()
                    return
                end
                job.phase, job.deadline = "actions", now + dialogTimeout
            else
                if reply.index then
                    local model = job.vehicles[job.next].name
                    job.pendingSpawns[model] = (job.pendingSpawns[model] or 0) + 1
                    job.submitted = job.submitted + 1
                else
                    job.skipped = job.skipped + 1
                end
                job.next = job.next + 1
                if job.next > #job.vehicles then
                    job.phase, job.deadline = "confirm", now + confirmationTimeout
                else
                    job.phase, job.due = "request", math.max(job.lastRequestAt + job.interval, now + 150)
                end
            end
            -- Send the row from the server's dialog rather than changing the native list selection.
            sampSendDialogResponse(reply.id, reply.index and 1 or 0, reply.index or -1, reply.input)
        elseif job.phase == "request" and now >= job.due then
            job.phase, job.deadline, job.lastRequestAt = "garage", now + dialogTimeout, now
            job.retryAt = now + garageRetryDelay
            sampSendChat("/cvs")
        elseif job.phase ~= "request" and now >= job.deadline then
            finishSpawnAll("spawnAllTimeout")
        elseif job.phase == "garage" and job.retryAt and now >= job.retryAt then
            -- Reopen the read-only garage once if the faster cadence produced no dialog.
            job.lastRequestAt, job.retryAt, job.interval = now, nil, 1000
            sampSendChat("/cvs")
        end
    end

    local function queueDialogResponse(job, id, index, rows)
        local input = index and cleanRosterText(rows[index + 1]):match("^[^\t]*") or ""
        job.reply = { id = id, index = index, input = input }
        return false
    end

    function clanTools.onSpawnDialog(id, style, title, text)
        local job = clanTools.spawnAll
        if not job or id < 0 or job.phase == "confirm" then return end
        if job.reply or (style ~= 2 and style ~= 4 and style ~= 5) then
            finishSpawnAll("spawnAllUnexpected")
            return
        end
        text = text or ""
        local caption, rows = dialogLabel(title), dialogRows(style, text)
        if job.phase ~= "actions" then
            if (job.phase == "request" and job.next == 1) or not isGarageList(caption, style, text) then
                finishSpawnAll("spawnAllUnexpected")
                return
            end
            local vehicles = garageVehicles(rows)
            if not job.vehicles then job.vehicles = vehicles end
            if #job.vehicles ~= #vehicles then
                finishSpawnAll("spawnAllChanged")
                return
            end
            for index, vehicle in ipairs(vehicles) do
                if vehicle.name ~= job.vehicles[index].name then
                    finishSpawnAll("spawnAllChanged")
                    return
                end
            end
            local vehicle = vehicles[job.next]
            job.phase = "garage"
            return queueDialogResponse(job, id, vehicle and vehicle.index, rows)
        end

        local vehicle = job.vehicles[job.next].name
        local spawnIndex, hasVehicleAction, hasInformation, hasRankAction = getSpawnAction(rows)
        local namedVehicle = caption:find(vehicle, 1, true) or
            (hasInformation and caption ~= "" and vehicle:find(caption, 1, true))
        local vehicleMenu = isClanGarage(caption) or caption:find("clan vehicle", 1, true)
            or caption:find("clan car", 1, true) or caption:find("vehicul clan", 1, true)
            or caption:find("vehiculul clanului", 1, true)
        -- The action dialog may use just the model as its title even if the garage row has extra text.
        local knownVehicle = namedVehicle and (hasVehicleAction or hasInformation)
        local clanActions = (vehicleMenu and hasVehicleAction) or (hasInformation and hasRankAction)
        if not knownVehicle and not clanActions then
            finishSpawnAll("spawnAllUnexpected")
            return
        end
        return queueDialogResponse(job, id, spawnIndex, rows)
    end
end

local function collectRoster(text, members)
    if type(text) ~= "string" then return end
    -- Some client builds expose only list items, without the header row.
    local nameColumn, xpColumn = 1, 4
    for line in cleanRosterText(text):gmatch("[^\r\n]+") do
        local cells = rosterCells(line)
        local name, xp = cells[nameColumn], cells[xpColumn]
        if name and xp and xp:match("^%d[%d., ]*$") then
            name = clanLoginName(name)
            if #name <= 24 and name:match("^[%w_%.%[%]%(%)%$@=+%-]+$") then
                members[name:lower()] = { name = name, xp = tonumber((xp:gsub("[., ]", ""))) }
            end
        end
        local headerName, headerXp
        for index, cell in ipairs(cells) do
            local label = cell:lower()
            if label == "name" then headerName = index end
            if label:match("^weekly%s+xp$") then headerXp = index end
        end
        if headerName and headerXp then nameColumn, xpColumn = headerName, headerXp end
    end
end

local function readRoster(text, fromClient)
    local members = {}
    collectRoster(text, members)
    if fromClient and sampGetListboxItemsCount and sampGetListboxItemText then
        for index = 0, sampGetListboxItemsCount() - 1 do
            collectRoster(sampGetListboxItemText(index), members)
        end
    end
    if next(members) == nil then return end
    local found, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
    local nickname = found and sampGetPlayerNickname(id)
    local own = type(nickname) == "string" and members[clanLoginName(nickname):lower()]
    local ordered = {}
    for _, member in pairs(members) do ordered[#ordered + 1] = member.name end
    table.sort(ordered, function(a, b) return a:lower() < b:lower() end)
    sanctions.members, sanctions.memberSet = ordered, members
    if own and own.xp ~= clanHud.weeklyXp then
        clanHud.weeklyXp = own.xp
        print(tr("weeklyXpRead", own.xp))
    end
    return true
end

function sampev.onShowDialog(id, style, title, _, _, text)
    if clanTools.onSpawnDialog(id, style, title, text) == false then return false end
    if isRosterCaption(title) then
        clanHud.rosterOpen = nil
        if readRoster(text) and clanHud.backgroundRosterUntil and getGameTimer() < clanHud.backgroundRosterUntil then
            clanHud.backgroundRosterUntil = nil
            sampSendDialogResponse(id, 0, -1, "")
            return false
        end
    end
end

local function syncClanRoster(connected)
    if not connected then
        clanHud.weeklyXp, clanHud.rosterOpen, clanHud.rosterRequested, clanHud.backgroundRosterUntil =
            nil, nil, nil, nil
        sanctions.members, sanctions.memberSet, sanctions.refreshRoster = nil, nil, nil
        return
    end

    local now = getGameTimer()
    if clanHud.backgroundRosterUntil and now >= clanHud.backgroundRosterUntil then
        clanHud.backgroundRosterUntil = nil
    end
    if sampIsDialogActive() then
        if not isRosterCaption(sampGetDialogCaption()) then
            clanHud.rosterOpen = nil
            return
        end
        if not clanHud.rosterOpen then
            clanHud.rosterOpen, clanHud.rosterRequested = true, true
            readRoster(sampGetDialogText(), true)
        end
        if clanHud.backgroundRosterUntil then
            clanHud.backgroundRosterUntil = nil
            sampCloseCurrentDialogWithButton(0)
        end
        return
    end
    clanHud.rosterOpen = nil
    local refresh = sanctions.refreshRoster and sanctions.role()
    local wantsInitialRoster = not clanHud.rosterRequested and (sanctions.clanTag == "lux" or (hudVisible and clanRank))
    if (refresh or (wantsInitialRoster and sampIsLocalPlayerSpawned()))
            and not clanTools.spawnAll and (not menuOpen or refresh) and not automation.prompt and not quickMap.open
            and not isPauseMenuActive() and not sampIsChatInputActive() and not isSampfuncsConsoleActive() then
        sanctions.refreshRoster = nil
        clanHud.rosterRequested, clanHud.backgroundRosterUntil = true, now + 10000
        sampSendChat("/clanmembers")
    end
end

local function readChatSnapshot()
    local entries = {}
    for index = 0, CHAT_ENTRY_COUNT - 1 do
        local text, prefix = sampGetChatString(index)
        if type(text) == "string" and text ~= "" then
            if type(prefix) == "string" and prefix ~= "" then text = prefix .. " " .. text end
            entries[#entries + 1] = text
        end
    end
    return entries
end

local function markChatLog(path)
    local file = io.open(path, "rb")
    if not file then return end
    local offset = file:seek("end")
    file:close()
    if offset then return { path = path, offset = offset } end
end

local function newestSessionLog(folder)
    local latest
    for filename in require("lfs").dir(folder) do
        if filename:match("^%d%d%d%d%-%d%d%-%d%d %d%d%-%d%d%-%d%d%.txt$")
            and (not latest or filename > latest) then
            latest = filename
        end
    end
    if latest then return markChatLog(folder .. latest) end
end

local function findStatsLogs()
    local documents = getFolderPath(0x05)
    if not documents or documents == "" then return {} end
    local samp = documents .. "\\GTA San Andreas User Files\\SAMP\\"
    local logs = {}
    -- Some SA-MP installations write a new timestamped file per game session.
    local ok, session = pcall(newestSessionLog, samp .. "chatlog\\")
    if ok and session then logs[#logs + 1] = session end
    local standard = markChatLog(samp .. "chatlog.txt")
    if standard then logs[#logs + 1] = standard end
    return logs
end

local function readStatsLog(log)
    local file = io.open(log.path, "rb")
    if not file then return end
    local size = file:seek("end")
    local text
    if size and size > log.offset and file:seek("set", math.max(log.offset, size - STATS_LOG_READ_LIMIT)) then
        text = file:read(STATS_LOG_READ_LIMIT)
    end
    file:close()
    return text
end

local function startStatsRead()
    local chatOk, entries = pcall(readChatSnapshot)
    local logOk, logs = pcall(findStatsLogs)
    pendingStats = {
        ticks = STATS_READ_TICKS,
        chat = chatOk and entries or nil,
        logs = logOk and logs or {}
    }
end

function sampev.onSendCommand(command)
    if type(command) ~= "string" then return end
    local name = command:lower():match("^/(%a+)%s*$")
    if name == "stats" then
        statsRequested = true
        startStatsRead()
    elseif name == "enter" then
        automation.observeServiceCommand()
    end
end

local function firstNewChatEntry(before, after)
    -- The buffer drops its oldest entries as new chat arrives.
    for count = math.min(#before, #after), 1, -1 do
        local same = true
        for index = 1, count do
            if before[#before - count + index] ~= after[index] then
                same = false
                break
            end
        end
        if same then return count + 1 end
    end
    return 1
end

local function pollStatsRead()
    local request = pendingStats
    if not request then return end
    request.ticks = request.ticks - 1
    for _, log in ipairs(request.logs) do
        readClanRank(readStatsLog(log), "rankLog")
        if not pendingStats then return end
    end
    if pendingStats and request.chat then
        local ok, entries = pcall(readChatSnapshot)
        if ok then
            local first = firstNewChatEntry(request.chat, entries)
            readClanRank(table.concat(entries, "\n", first), "rankChat")
        else
            request.chat = nil
        end
    end
    if pendingStats and request.ticks == 0 then
        pendingStats = nil
        if not request.rank then print(tr("rankMissing")) end
    end
end

local function syncClanRank(connected, spawned)
    if not connected then
        clanRank, statsRequested, statsDelay, pendingStats = nil, false, 0, nil
        gameHud.bankBalance, sanctions.clanTag, sanctions.clanRank = nil, nil, nil
        return
    end

    pollStatsRead()
    if not spawned then
        statsDelay = 0
    elseif not statsRequested then
        statsDelay = statsDelay + 1
        if statsDelay >= STATS_DELAY_TICKS then
            statsRequested = true
            startStatsRead()
            sampSendChat("/stats")
        end
    end
end

local function getHudVehicle()
    if not isCharInAnyCar(PLAYER_PED) then return end
    local vehicle = storeCarCharIsInNoSave(PLAYER_PED)
    if vehicle ~= 0 and doesVehicleExist(vehicle) then return vehicle end
end

local function trackHudVehicle(vehicle)
    if vehicle == hudVehicle then return end
    needsVehicleSnapshot = vehicle ~= nil and hudVehicle == nil
    if needsVehicleSnapshot then textdrawIndex.nextScan = nil end
    hudVehicle = vehicle
    vehicleReadouts = {}
    speedometerScanTicks = 0
end

local readoutLabels = {
    combustibil = "fuel", fuel = "fuel",
    kilometraj = "mileage", mileage = "mileage", odometer = "mileage",
    status = "lock"
}

local lockLabels = {
    incuiat = "locked", inchis = "locked", locked = "locked",
    descuiat = "unlocked", deschis = "unlocked", unlocked = "unlocked"
}

local function formatVehicleReadout(field, raw, previous)
    if field == "lock" then return lockLabels[raw] end

    local number, unit = raw:match("^(%d+[.,]?%d*)%s*(%%?%a*)$")
    local value = number and tonumber((number:gsub(",", ".")))
    if not value then return end
    if field == "fuel" then
        if unit == "" and previous then unit = previous:sub(-1):lower() end
        if unit == "%" then return string.format("%.0f%%", value) end
        if unit == "l" then return string.format("%.1f L", value) end
    elseif unit == "km" or unit == "" then
        return string.format("%.1f km", value)
    end
end

local function normalizeVehicleText(text)
    if type(text) ~= "string" then return "" end
    return text:lower():gsub("{%x+}", ""):gsub("~n~", "\n"):gsub("~%a~", "")
        :gsub("_", " "):gsub("î", "i"):gsub("Î", "i"):gsub("[\206\238]", "i")
end

local function parseVehicleReadouts(text, id)
    local values = {}
    local normalized = normalizeVehicleText(text)
    if normalized == "" then return values end
    if not normalized:find(":", 1, true) then
        local trackedField, previous
        for field, readout in pairs(vehicleReadouts) do
            if readout.id == id then
                if trackedField then return values end
                trackedField, previous = field, readout.value
            end
        end
        if trackedField then
            values[trackedField] = formatVehicleReadout(trackedField, normalized:match("^%s*(.-)%s*$"), previous)
        end
        return values
    end

    for line in normalized:gmatch("[^\r\n]+") do
        local label, raw = line:match("^%s*(%a+)%s*:%s*(.-)%s*$")
        local field = readoutLabels[label]
        if field then values[field] = formatVehicleReadout(field, raw) end
    end
    return values
end

local function updateVehicleReadouts(id, values, missingOnly)
    if not missingOnly then
        for field, readout in pairs(vehicleReadouts) do
            if readout.id == id and not values[field] then vehicleReadouts[field] = nil end
        end
    end
    for field, value in pairs(values) do
        if not missingOnly or not vehicleReadouts[field] then
            vehicleReadouts[field] = { id = id, value = value }
        end
    end
end

local function onVehicleTextdraw(id, text)
    if not hudVisible and not (automation.needsFuelReadout() and hudVehicle) then return end
    if type(text) == "string" and not text:find(":", 1, true) and not next(vehicleReadouts) then return end
    local vehicle = getHudVehicle()
    trackHudVehicle(vehicle)
    if vehicle then updateVehicleReadouts(id, parseVehicleReadouts(text, id)) end
end

function textdrawIndex.active()
    local now = getGameTimer()
    if not textdrawIndex.nextScan or now >= textdrawIndex.nextScan then
        local ids = {}
        for id = 0, TEXTDRAW_COUNT - 1 do
            if sampTextdrawIsExists(id) then ids[id] = true end
        end
        textdrawIndex.ids, textdrawIndex.nextScan = ids, now + 5000
    end
    return textdrawIndex.ids
end

function textdrawIndex.position(id)
    if not sampTextdrawIsExists(id) then
        textdrawIndex.ids[id] = nil
        return
    end
    local x, y = sampTextdrawGetPos(id)
    if x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
        return x * 640, y * 448
    end
    return x, y
end

function gameHud.screenScale(width, height)
    return math.max(0.72, math.min(1, width / 1280, height / 720))
end

function gameHud.lowerHudPosition(screenWidth, screenHeight, scale, width, height)
    return math.floor(screenWidth - (width + 24) * scale), math.floor(screenHeight - (height + 42) * scale)
end

do
    local candidates, moved = {}, {}
    local tracking, localName, localId

    local function labelKind(text)
        local label = normalizeVehicleText(text):match("^%s*(.-)%s*$")
        if label:match("^rpg%d*%.b%-zone%.ro$") then return "server" end
        if not localName then return end
        local name, id = label:match("^(.+)%s+%((%d+)%)$")
        if name and tonumber(id) == localId and clanLoginName(name:match("^(.-)%s*$")) == localName then
            return "player"
        end
    end

    function gameHud.observeFooterLabel(id, text, replaced)
        if replaced then moved[id] = nil end
        if tracking then candidates[id] = labelKind(text) end
    end

    local function near(a, b)
        return a and math.abs(a - b) < 0.0001
    end

    local function restoreLabel(id, original)
        if not sampTextdrawIsExists(id) then return end
        local x, y = sampTextdrawGetPos(id)
        if near(x, original.target) and near(y, original.y) and sampTextdrawGetAlign(id) == 2 then
            sampTextdrawSetPos(id, original.x, y)
            sampTextdrawSetAlign(id, original.align)
        end
    end

    function gameHud.restoreFooterLabels(connected)
        if connected then
            for id, original in pairs(moved) do restoreLabel(id, original) end
        end
        candidates, moved = {}, {}
        tracking, localName, localId = nil, nil, nil
    end

    local function centerLabel(id, kind, anchor)
        local x, y = sampTextdrawGetPos(id)
        if not x or not y then return end
        local normalized = x >= 0 and x <= 1 and y >= 0 and y <= 1
        local virtualX, virtualY = normalized and x * 640 or x, normalized and y * 448 or y
        if virtualY < 410 or virtualY > 480 or (kind == "player") ~= (virtualX < 320) then return end
        local align = sampTextdrawGetAlign(id)
        local original = moved[id]
        if not original then
            -- SA-MP can leave all alignment flags clear, which draws this label from the left.
            original = { x = x, y = y, align = align == 2 and 2 or (align == 3 and 3 or 1) }
            moved[id] = original
        end
        original.target = anchor * (normalized and 1 or 640)
        if align ~= 2 then sampTextdrawSetAlign(id, 2) end
        if not near(x, original.target) then sampTextdrawSetPos(id, original.target, y) end
    end

    function gameHud.syncFooterLabels(connected, enabled, vehicle)
        if not enabled or type(sampTextdrawSetAlign) ~= "function" or type(sampTextdrawGetAlign) ~= "function" then
            if tracking then gameHud.restoreFooterLabels(connected) end
            return
        end
        local found, id = sampGetPlayerIdByCharHandle(PLAYER_PED)
        local nickname = found and sampGetPlayerNickname(id)
        local name = type(nickname) == "string" and clanLoginName(normalizeVehicleText(nickname)) or nil
        if not tracking or name ~= localName or id ~= localId then
            tracking, localName, localId = true, name, id
            candidates = {}
            for textdrawId in pairs(textdrawIndex.active()) do
                if sampTextdrawIsExists(textdrawId) then
                    gameHud.observeFooterLabel(textdrawId, sampTextdrawGetString(textdrawId))
                end
            end
        end
        if not next(candidates) and not next(moved) then return end

        local screenWidth, screenHeight = getScreenResolution()
        if screenWidth <= 0 or screenHeight <= 0 then return end
        local scale = gameHud.screenScale(screenWidth, screenHeight)
        local width, height = HUD_WIDTH, HUD_HEIGHT
        if vehicle then width, height = VEHICLE_HUD_WIDTH, VEHICLE_HUD_HEIGHT end
        local left = gameHud.lowerHudPosition(screenWidth, screenHeight, scale, width, height)
        local viewport = gameHud.radarViewport
        local anchors = { server = (left + width * scale / 2) / screenWidth }
        if viewport then anchors.player = (viewport.left + viewport.width / 2) / screenWidth end

        for id, kind in pairs(candidates) do
            if not sampTextdrawIsExists(id) then
                candidates[id], moved[id] = nil, nil
            elseif anchors[kind] then
                centerLabel(id, kind, anchors[kind])
            end
        end
        for id, original in pairs(moved) do
            if not anchors[candidates[id]] then
                restoreLabel(id, original)
                moved[id] = nil
            end
        end
    end
end

do
    local bottomRightGameText = 0xBAAD40
    local centerConstant, bottomConstant = 0x8653F4, 0x858B34 -- 320 on the 640-wide canvas, 60 from the bottom.
    local stockName = { active = false, alignment = 0x58B0AD, x = 0x58B147, y = 0x58B133,
        originalX = 0x85950C, originalY = 0x866B70 }
    local serverName = { active = false, alignment = 0x58D2AE, x = 0x58D461, y = 0x58D44D,
        originalX = 0x858BA4, originalY = 0x863194 }
    local modelFamilies = { [444] = "monster", [556] = "monster", [557] = "monster",
        [494] = "hotring", [502] = "hotring", [503] = "hotring" }
    local model, modelKey, modelTitle

    local function placeName(memory, layout, enabled)
        if enabled == layout.active then return end

        if enabled then
            -- Verify GTA 1.0 US's right-alignment and coordinate operands before changing them.
            if memory.read(layout.alignment, 2) ~= 0x026A
                    or memory.read(layout.x, 2) ~= 0x0DD8 or memory.read(layout.y, 2) ~= 0x0DD8
                    or memory.getuint32(layout.x + 2) ~= layout.originalX
                    or memory.getuint32(layout.y + 2) ~= layout.originalY
                    or memory.getfloat(centerConstant) ~= 320 or memory.getfloat(bottomConstant) ~= 60 then return end

            memory.write(layout.alignment, 0x006A, 2, true)
            memory.setuint32(layout.x + 2, centerConstant, true)
            memory.setuint32(layout.y + 2, bottomConstant, true)
            if memory.read(layout.alignment, 2) == 0x006A and memory.getuint32(layout.x + 2) == centerConstant
                    and memory.getuint32(layout.y + 2) == bottomConstant then
                layout.active = true
                return
            end
        end

        if memory.read(layout.alignment, 2) == 0x006A then memory.write(layout.alignment, 0x026A, 2, true) end
        if memory.getuint32(layout.x + 2) == centerConstant then memory.setuint32(layout.x + 2, layout.originalX, true) end
        if memory.getuint32(layout.y + 2) == bottomConstant then memory.setuint32(layout.y + 2, layout.originalY, true) end
        layout.active = false
    end

    local function vehicleTitleKey(text)
        return (normalizeVehicleText(text):gsub("[%s%-]+", ""))
    end

    function gameHud.syncVehicleName(vehicle, incoming)
        local memory = gameHud.memory
        if not memory then return end

        placeName(memory, stockName, vehicle ~= nil)
        local match = false
        if vehicle then
            local currentModel = getCarModel(vehicle)
            if currentModel ~= model then
                model = currentModel
                local key = getNameOfVehicleModel(model)
                modelKey = vehicleTitleKey(key)
                modelTitle = key and vehicleTitleKey(getGxtText(key)) or ""
            end
            local text = incoming or memory.tostring(bottomRightGameText, 128):match("^[^%z]*")
            local title = vehicleTitleKey(text)
            local family = modelFamilies[model]
            match = title ~= "" and (title == modelKey or title == modelTitle
                or (family ~= nil and title:match("^" .. family .. "[abc]$") ~= nil))
        end
        placeName(memory, serverName, match)
    end
end

function sampev.onDisplayGameText(style, _, text)
    if style == 1 then
        local vehicle = hudVisible and clanHudEnabled() and getHudVehicle() or nil
        gameHud.syncVehicleName(vehicle, text)
    end
end

do
    local candidates, moved, tracking = {}, {}, false

    local function isJobProgress(text)
        if type(text) ~= "string" or not text:lower():find("skill", 1, true) then return false end
        local label = normalizeVehicleText(text)
        return label:match("^%s*[^/\r\n]+[/|]%s*skill%s*:?%s*%d+") ~= nil
            or label:match("^%s*skill%s*:?%s*%d+%s*%(%s*[%d.,]+%s*/%s*[%d.,]+%s*%)%s*$") ~= nil
    end

    function gameHud.observeJobProgress(id, text, replaced)
        if replaced then moved[id] = nil end
        if tracking then candidates[id] = isJobProgress(text) or nil end
    end

    local function isAtPosition(y, target)
        return y and math.abs(y - target) < 0.0001
    end

    local function restoreProgress(id, saved)
        if not sampTextdrawIsExists(id) then return end
        local x, y = sampTextdrawGetPos(id)
        if x and isAtPosition(y, saved.target) then sampTextdrawSetPos(id, x, saved.original) end
    end

    function gameHud.restoreJobProgress()
        if not tracking then return end
        if isSampAvailable() then
            for id, saved in pairs(moved) do restoreProgress(id, saved) end
        end
        candidates, moved, tracking = {}, {}, false
    end

    function gameHud.syncJobProgress(enabled)
        if not enabled then
            gameHud.restoreJobProgress()
            return
        end
        if not tracking then
            tracking = true
            for id in pairs(textdrawIndex.active()) do
                if sampTextdrawIsExists(id) then gameHud.observeJobProgress(id, sampTextdrawGetString(id)) end
            end
        end

        for id, saved in pairs(moved) do
            if not candidates[id] then
                restoreProgress(id, saved)
                moved[id] = nil
            end
        end
        if not next(candidates) then return end

        local screenWidth, screenHeight = getScreenResolution()
        if screenWidth <= 0 or screenHeight <= 0 then return end
        local scale = gameHud.screenScale(screenWidth, screenHeight)
        local _, top = gameHud.lowerHudPosition(screenWidth, screenHeight, scale, VEHICLE_HUD_WIDTH, VEHICLE_HUD_HEIGHT)
        local bottom = (top - 12 * scale) * 448 / screenHeight
        for id in pairs(candidates) do
            if sampTextdrawIsExists(id) then
                local x, y = sampTextdrawGetPos(id)
                if x and y then
                    local saved = moved[id]
                    if not saved or not isAtPosition(y, saved.target) then
                        local _, letterHeight = sampTextdrawGetLetterSizeAndColor(id)
                        local units = x >= 0 and x <= 1 and y >= 0 and y <= 1 and 448 or 1
                        saved = { original = y, units = units, height = math.max(12, (letterHeight or 0) * 12) }
                        moved[id] = saved
                    end
                    saved.target = math.max(0, bottom - saved.height) / saved.units
                    if not isAtPosition(y, saved.target) then sampTextdrawSetPos(id, x, saved.target) end
                end
            else
                candidates[id], moved[id] = nil, nil
            end
        end
    end
end

function sampev.onShowTextDraw(id, data)
    if textdrawIndex.ids then textdrawIndex.ids[id] = true end
    if gameHud.clockBackground and gameHud.clockBackground.id == id then
        gameHud.clockBackground = nil
    end
    hiddenSpeedometer[id] = nil
    speedometerScanTicks = 0
    gameHud.observeJobProgress(id, data and data.text, true)
    gameHud.observeFooterLabel(id, data and data.text, true)
    onVehicleTextdraw(id, data and data.text)
end

function sampev.onTextDrawSetString(id, text)
    gameHud.observeJobProgress(id, text)
    gameHud.observeFooterLabel(id, text)
    onVehicleTextdraw(id, text)
end

function sampev.onTextDrawHide(id)
    if textdrawIndex.ids then textdrawIndex.ids[id] = nil end
    if gameHud.clockBackground and gameHud.clockBackground.id == id then
        gameHud.clockBackground = nil
    end
    local clock = gameHud.clockBounds
    if clock and (clock.dateId == id or clock.timeId == id) then
        gameHud.clockBounds, gameHud.nextClockScan = nil, nil
        gameHud.removeClockBackground()
    end
    hiddenSpeedometer[id] = nil
    speedometerScanTicks = 0
    gameHud.observeJobProgress(id, nil, true)
    gameHud.observeFooterLabel(id, nil, true)
    updateVehicleReadouts(id, {})
end

local function readExistingVehicleTextdraws()
    if not needsVehicleSnapshot then return end
    needsVehicleSnapshot = false
    for id in pairs(textdrawIndex.active()) do
        if sampTextdrawIsExists(id) then
            updateVehicleReadouts(id, parseVehicleReadouts(sampTextdrawGetString(id)), true)
        end
    end
end

local function labeledSpeedometerKind(text)
    local kind
    for line in text:gmatch("[^\r\n]+") do
        if line:find("%S") then
            local label, value = line:match("^%s*(%a+)%s*:%s*(.-)%s*$")
            local field = readoutLabels[label]
            if (label == "viteza" or label == "speed") and value:match("^%d+[.,]?%d*%s*km/?h$") then
                kind = "primary"
            elseif field and formatVehicleReadout(field, value) then
                kind = (field ~= "lock" or kind == "primary") and "primary" or "status"
            else
                return
            end
        end
    end
    return kind
end

local function compactSpeedometerKind(text)
    if text:match("^km%s*/?%s*h$") then return "unit" end
    if text:match("^%d%d?%d?$") then return "speed" end
    if text:match("^%d+[.,]?%d*%s*l$") then return "fuel" end
    if text:match("^%d+[.,]?%d*%s*km$") then return "mileage" end
    if text:match("^%d+[.,]?%d*%s*%%$") then return "health" end
    if text:match("^[dnpr]$") then return "gear" end
end

local function scanSpeedometerTextdraws()
    local candidates = {}
    for id in pairs(textdrawIndex.active()) do
        local x, y = textdrawIndex.position(id)
        if x and y and x >= 240 and x <= 640 and y >= 80 and y <= 448 then
            local text = normalizeVehicleText(sampTextdrawGetString(id)):match("^%s*(.-)%s*$")
            local labeled = labeledSpeedometerKind(text)
            local compact = compactSpeedometerKind(text)
            local graphic = not labeled and not compact and sampTextdrawGetStyle(id) == 4
            if not graphic and text == "" then
                local hidden = hiddenSpeedometer[id]
                local enabled = hidden and hidden.box and hidden.box.enabled
                if enabled == nil then enabled = sampTextdrawGetBoxEnabledColorAndSize(id) end
                graphic = enabled == true or enabled == 1
            end
            if labeled or compact or graphic then
                candidates[#candidates + 1] = {
                    id = id, x = x, y = y,
                    labeled = labeled, compact = compact, graphic = graphic, text = text
                }
            end
        end
    end
    return candidates
end

local function findServerSpeedometer(candidates)
    local selected = {}
    local labeled = {}
    for _, item in ipairs(candidates) do
        if item.labeled == "primary" then
            selected[item.id] = item
            labeled[#labeled + 1] = item
        end
    end
    for _, item in ipairs(candidates) do
        if item.labeled == "status" then
            for _, neighbor in ipairs(labeled) do
                if math.abs(item.x - neighbor.x) <= 110 and math.abs(item.y - neighbor.y) <= 55 then
                    selected[item.id] = item
                    break
                end
            end
        end
    end

    for _, unit in ipairs(candidates) do
        if unit.compact == "unit" and unit.x >= 340 then
            local group, speedDigit, speedDistance, statKinds = { unit }, nil, math.huge, {}
            for _, item in ipairs(candidates) do
                local dx, dy = item.x - unit.x, item.y - unit.y
                if item.compact == "speed" and dx >= -75 and dx <= 12 and math.abs(dy) <= 28 then
                    local distance = (dx + 20) ^ 2 + (dy + 5) ^ 2
                    if distance < speedDistance then speedDigit, speedDistance = item, distance end
                elseif dx >= -112 and dx <= 48 and dy >= -43 and dy <= 67 then
                    if item.graphic or (dy >= 4 and (item.compact == "fuel" or item.compact == "mileage"
                            or item.compact == "health" or item.compact == "gear")) then
                        group[#group + 1] = item
                        if item.compact then statKinds[item.compact] = true end
                    end
                end
            end
            if speedDigit or (statKinds.fuel and statKinds.mileage) then
                if speedDigit then selected[speedDigit.id] = speedDigit end
                for _, item in ipairs(group) do selected[item.id] = item end
            end
        end
    end
    return selected
end

local function boxIsHidden(enabled, color, width, height)
    return (enabled == 0 or enabled == false) and color == 0 and width == 0 and height == 0
end

local function hideTextdraw(id, hidden)
    local saved = hidden[id] or {}
    local x, y, color = sampTextdrawGetLetterSizeAndColor(id)
    if x ~= nil and y ~= nil and color ~= nil and (x ~= 0 or y ~= 0 or color ~= 0) then
        saved.letter = { x = x, y = y, color = color }
        sampTextdrawSetLetterSizeAndColor(id, 0, 0, 0)
    end

    local enabled, boxColor, width, height = sampTextdrawGetBoxEnabledColorAndSize(id)
    if enabled ~= nil and boxColor ~= nil and width ~= nil and height ~= nil
            and not boxIsHidden(enabled, boxColor, width, height) then
        saved.box = { enabled = (enabled == true or enabled == 1) and 1 or 0, color = boxColor,
            width = width, height = height }
        sampTextdrawSetBoxColorAndSize(id, 0, 0, 0, 0)
    end
    if saved.letter or saved.box then hidden[id] = saved end
end

local function restoreTextdraw(id, saved)
    if not sampTextdrawIsExists(id) then return end
    if saved.letter then
        local x, y, color = sampTextdrawGetLetterSizeAndColor(id)
        if x == 0 and y == 0 and color == 0 then
            local original = saved.letter
            sampTextdrawSetLetterSizeAndColor(id, original.x, original.y, original.color)
        end
    end
    if saved.box and boxIsHidden(sampTextdrawGetBoxEnabledColorAndSize(id)) then
        local original = saved.box
        sampTextdrawSetBoxColorAndSize(id, original.enabled, original.color, original.width, original.height)
    end
end

local function restoreServerSpeedometer()
    if not next(hiddenSpeedometer) then return end
    if isSampAvailable() then
        for id, saved in pairs(hiddenSpeedometer) do restoreTextdraw(id, saved) end
    end
    hiddenSpeedometer = {}
end

local function syncServerSpeedometer()
    local hide = clanHudEnabled() and hudVisible and hudVehicle ~= nil
    if not hide then restoreServerSpeedometer() end
    if not hudVehicle or (not hide and not automation.needsFuelReadout()) then return end
    if speedometerScanTicks > 0 then
        speedometerScanTicks = speedometerScanTicks - 1
        return
    end
    speedometerScanTicks = 3

    local selected = findServerSpeedometer(scanSpeedometerTextdraws())
    for id, saved in pairs(hiddenSpeedometer) do
        if not selected[id] then
            restoreTextdraw(id, saved)
            hiddenSpeedometer[id] = nil
        end
    end
    for id, item in pairs(selected) do
        if hide then hideTextdraw(id, hiddenSpeedometer) end
        if item.labeled then
            updateVehicleReadouts(id, parseVehicleReadouts(item.text, id))
        elseif item.compact == "fuel" or item.compact == "mileage" then
            local value = formatVehicleReadout(item.compact, item.text)
            local current = vehicleReadouts[item.compact]
            if value and (not current or current.id == id) then
                vehicleReadouts[item.compact] = { id = id, value = value }
            end
        end
    end
end

function gameHud.initialize()
    local ok, memory = pcall(require, "memory")
    if not ok or type(displayHud) ~= "function" then return end
    if memory.getuint16(0x400000) ~= 0x5A4D then return end
    local signature = memory.getuint32(0x401000)
    if signature ~= 0x53EC8B55 and signature ~= 0x16197BE9 then return end

    local ffi = require "ffi"
    if not ffi.abi("32bit") then return end
    gameHud.memory = memory
    gameHud.radarTransform = ffi.cast("void (__cdecl *)(float*, const float*)", GTA_RADAR_TRANSFORM)
    gameHud.radarOrigin = ffi.new("float[2]")
    gameHud.radarCorner = ffi.new("float[2]")
    gameHud.radarTopLeft = ffi.new("float[2]", {-1, 1})
    gameHud.radarBottomRight = ffi.new("float[2]", {1, -1})
    gameHud.radarDisc = {
        slot = ffi.cast("void**", GTA_RADAR_DISC_SPRITE),
        ffi = ffi,
        createRaster = ffi.cast("void* (__cdecl *)(int, int, int, int)", 0x7FB230),
        destroyRaster = ffi.cast("int (__cdecl *)(void*)", 0x7FB020),
        lockRaster = ffi.cast("uint8_t* (__cdecl *)(void*, uint8_t, int)", 0x7FB2D0),
        unlockRaster = ffi.cast("void* (__cdecl *)(void*)", 0x7FAEC0),
        createTexture = ffi.cast("void* (__cdecl *)(void*)", 0x7F37C0),
        destroyTexture = ffi.cast("int (__cdecl *)(void*)", 0x7F3820)
    }
end

local function isLegacyClanBanner()
    if not isSampAvailable() or not sampTextdrawIsExists(313) then return false end
    local label = normalizeVehicleText(sampTextdrawGetString(313)):gsub("%s+", "")
    return label == "[lux]teamofluxury"
end

function gameHud.hideRadarDisc()
    local disc = gameHud.radarDisc
    local current = disc.slot[0]
    if current == nil or current == disc.transparent then return end
    local name = disc.ffi.string(disc.ffi.cast("char*", current) + 16, 32)
    if not name:lower():match("^radardisc%z") then return end

    if not disc.transparent then
        local raster = disc.createRaster(1, 1, 32, 0x504)
        if raster == nil then return end
        local pixels = disc.lockRaster(raster, 0, 1)
        if pixels ~= nil then
            disc.ffi.fill(pixels, 4, 0)
            disc.unlockRaster(raster)
            disc.transparent = disc.createTexture(raster)
        end
        if disc.transparent == nil then
            disc.destroyRaster(raster)
            return
        end
    end
    disc.original, disc.slot[0] = current, disc.transparent
end

function gameHud.restoreRadarDisc(release)
    local disc = gameHud.radarDisc
    if not disc or not disc.transparent then return end
    if disc.slot[0] == disc.transparent then disc.slot[0] = disc.original end
    disc.original = nil
    if release then
        disc.destroyTexture(disc.transparent)
        disc.transparent = nil
    end
end

function gameHud.restore()
    gameHud.removeClockBackground()
    gameHud.restoreRadarDisc(true)
    if gameHud.originalHud == nil then return end
    if gameHud.memory.getuint8(GTA_HUD_FLAG) == 0 then displayHud(gameHud.originalHud) end
    if gameHud.banner[313] and isLegacyClanBanner() then restoreTextdraw(313, gameHud.banner[313]) end
    gameHud.originalHud, gameHud.banner[313], gameHud.stats = nil, nil, nil
    gameHud.clockBounds, gameHud.nextClockScan, gameHud.radarViewport = nil, nil, nil
end

local function serverClockText(text)
    local special, lines, longest = {}, 0, 0
    for line in normalizeVehicleText(text):gmatch("[^\r\n]+") do
        line = line:match("^%s*(.-)%s*$")
        if line ~= "" then
            if line:match("^%d%d[./%-]%d%d[./%-]%d%d%d%d$") then
                special.date = true
            elseif line:match("^%d%d:%d%d:%d%d$") then
                special.time = true
            else
                return
            end
            lines, longest = lines + 1, math.max(longest, #line)
        end
    end
    if lines == 1 or (lines == 2 and special.date and special.time) then
        return special, lines, longest
    end
end

function gameHud.scanClock()
    local now = getGameTimer()
    if gameHud.nextClockScan and now < gameHud.nextClockScan then return end
    gameHud.nextClockScan, gameHud.clockBounds = now + 1000, nil
    local dates, times = {}, {}
    for id in pairs(textdrawIndex.active()) do
        local x, y = textdrawIndex.position(id)
        if x and y and x >= 430 and x <= 640 and y >= 0 and y <= 60 then
            local special, lines, longest = serverClockText(sampTextdrawGetString(id))
            if special then
                local letterWidth, letterHeight, color = sampTextdrawGetLetterSizeAndColor(id)
                if letterWidth and letterHeight and letterWidth > 0 and letterHeight > 0 and color ~= 0 then
                    local align = sampTextdrawGetAlign(id)
                    local width = math.max(longest * 5.7, longest * letterWidth * 12)
                    local left = x - (align == 3 and width or (align == 2 and width / 2 or 0))
                    local bounds = { id = id, x = x, y = y, left = left, right = left + width,
                        bottom = y + lines * math.max(12, letterHeight * 12) }
                    if special.date then dates[#dates + 1] = bounds end
                    if special.time then times[#times + 1] = bounds end
                end
            end
        end
    end
    local best = math.huge
    for _, date in ipairs(dates) do
        for _, time in ipairs(times) do
            local dx, dy = math.abs(date.x - time.x), time.y - date.y
            if dx <= 42 and dy >= -2 and dy <= 30 then
                local distance = dx + math.abs(dy - 14) + date.y
                if distance < best then
                    best = distance
                    gameHud.clockBounds = {
                        dateId = date.id, timeId = time.id,
                        left = math.min(date.left, time.left), top = math.min(date.y, time.y),
                        right = math.max(date.right, time.right), bottom = math.max(date.bottom, time.bottom)
                    }
                end
            end
        end
    end
end

do
    local sprite = "LD_SPAC:white"

    function gameHud.clockBackgroundInset(scale)
        return math.ceil(7 * scale), math.ceil(14 * scale)
    end

    function gameHud.removeClockBackground()
        local background = gameHud.clockBackground
        gameHud.clockBackground = nil
        if background and isSampAvailable() and sampTextdrawIsExists(background.id)
                and sampTextdrawGetString(background.id) == sprite then
            sampTextdrawDelete(background.id)
        end
    end

    local function createClockBackground(id, x, y, width, height)
        local interface = sampev.INTERFACE
        local event = interface and interface.INCOMING_RPCS and interface.INCOMING_RPCS[RPC_SCRSHOWTEXTDRAW]
        if not event then return end
        local _, fields = next(event[3])
        local values = {
            flags = 0, letterWidth = 0, letterHeight = 0, letterColor = ink.hudSurface,
            lineWidth = width, lineHeight = height, boxColor = 0, shadow = 0, outline = 0,
            backgroundColor = 0, style = 4, selectable = 0, position = { x = x, y = y },
            modelId = 0, rotation = { x = 0, y = 0, z = 0 }, zoom = 0, color = 0, text = sprite
        }
        -- Construct a local sprite with its style set before SA-MP loads the texture.
        local stream = raknetNewBitStream()
        raknetBitStreamWriteInt16(stream, id)
        for _, field in ipairs(fields) do
            local key, fieldType = next(field)
            interface.BitStreamIO[fieldType].write(stream, values[key])
        end
        raknetEmulRpcReceiveBitStream(RPC_SCRSHOWTEXTDRAW, stream)
        raknetDeleteBitStream(stream)
    end

    function gameHud.syncClockBackground(screenWidth, screenHeight)
        local clock = gameHud.clockBounds
        if not clock or menuOpen or automation.prompt or isPauseMenuActive()
                or sampIsScoreboardOpen() or sampIsDialogActive() then
            gameHud.removeClockBackground()
            return
        end
        local scale = math.max(0.72, math.min(1, screenWidth / 1280, screenHeight / 720))
        local x, y, width, height = gameHud.clockRect(screenWidth, screenHeight, scale)
        local insetX, insetY = gameHud.clockBackgroundInset(scale)
        if not x or height <= 2 * insetY then
            gameHud.removeClockBackground()
            return
        end
        x, y = (x + insetX) * 640 / screenWidth, (y + insetY) * 448 / screenHeight
        width, height = (width - 2 * insetX) * 640 / screenWidth, (height - 2 * insetY) * 448 / screenHeight
        local limit = math.min(clock.dateId, clock.timeId, 2048)
        local background = gameHud.clockBackground
        if background and background.id < limit and sampTextdrawIsExists(background.id)
                and sampTextdrawGetString(background.id) == sprite then
            if background.x ~= x or background.y ~= y then
                sampTextdrawSetPos(background.id, x, y)
                background.x, background.y = x, y
            end
            if background.width ~= width or background.height ~= height then
                sampTextdrawSetBoxColorAndSize(background.id, 0, 0, width, height)
                background.width, background.height = width, height
            end
            return
        end
        gameHud.removeClockBackground()

        -- SA-MP draws textdraws in ascending slot order. Use only a vacant slot below both clock lines.
        for id = limit - 1, 0, -1 do
            if not sampTextdrawIsExists(id) then
                createClockBackground(id, x, y, width, height)
                if sampTextdrawIsExists(id) and sampTextdrawGetString(id) == sprite then
                    gameHud.clockBackground = { id = id, x = x, y = y, width = width, height = height }
                end
                return
            end
        end
    end
end

function gameHud.update(spawned)
    if not spawned or not preferences.hud.full or not gameHud.memory then
        gameHud.restore()
        return
    end
    local current = gameHud.memory.getuint8(GTA_HUD_FLAG) ~= 0
    if gameHud.originalHud == nil then gameHud.originalHud = current end
    if current then displayHud(false) end
    if isLegacyClanBanner() then hideTextdraw(313, gameHud.banner) else gameHud.banner[313] = nil end
    gameHud.scanClock()
    local screenWidth, screenHeight = getScreenResolution()
    gameHud.syncClockBackground(screenWidth, screenHeight)
    local left, top, width, height = gameHud.radarBounds(screenWidth, screenHeight)
    if left then
        local viewport = gameHud.radarViewport or {}
        viewport.left, viewport.top, viewport.width, viewport.height = left, top, width, height
        gameHud.radarViewport = viewport
        gameHud.hideRadarDisc()
    else
        gameHud.radarViewport = nil
        gameHud.restoreRadarDisc()
    end

    local wanted, level = storeWantedLevel(PLAYER_HANDLE)
    local weapon = getCurrentCharWeapon(PLAYER_PED)
    local x, y, z = getCharCoordinates(PLAYER_PED)
    local zone = getGxtText(getNameOfZone(x, y, z))
    local stats = gameHud.stats or {}
    stats.money = getPlayerMoney(PLAYER_HANDLE)
    stats.health = math.max(0, math.floor(getCharHealth(PLAYER_PED)))
    stats.armour = math.max(0, math.floor(getCharArmour(PLAYER_PED)))
    stats.wanted = tonumber(level) or tonumber(wanted) or 0
    stats.ammo = weapon > 0 and getAmmoInCharWeapon(PLAYER_PED, weapon) or nil
    stats.zone = zone ~= "" and utf8:encode(zone, "CP1250") or nil
    gameHud.stats = stats
    return x, y
end

function gameHud.radarBounds(screenWidth, screenHeight)
    local memory = gameHud.memory
    if memory.getuint8(GTA_SCRIPT_RADAR_FLAG) ~= 0 or memory.getuint32(GTA_RADAR_MODE) ~= 0 then return end
    local a, b = gameHud.radarOrigin, gameHud.radarCorner
    gameHud.radarTransform(a, gameHud.radarTopLeft)
    gameHud.radarTransform(b, gameHud.radarBottomRight)
    local x, y, width, height = a[0], a[1], b[0] - a[0], b[1] - a[1]
    if x >= 0 and y >= screenHeight * 0.45 and width > 25 and height > 25
            and x + width <= screenWidth * 0.45 and y + height <= screenHeight then
        return x, y, width, height
    end
end

function streamingMemory.initialize()
    local memory = gameHud.memory
    if not memory then return end
    local ffi, bit = require "ffi", require "bit"
    ffi.cdef[[
        void* __stdcall GetModuleHandleA(const char* name);
        void* __stdcall GetCurrentProcess(void);
        int __stdcall IsWow64Process(void* process, int* result);
        typedef struct LuxuryMemoryCounters {
            unsigned long cb, pageFaults;
            size_t peakWorkingSet, workingSet, peakPaged, paged, peakNonPaged, nonPaged, pagefile, peakPagefile;
        } LuxuryMemoryCounters;
        int __stdcall GetProcessMemoryInfo(void* process, LuxuryMemoryCounters* counters, unsigned long size);
        int __stdcall EmptyWorkingSet(void* process);
    ]]
    local kernel32 = ffi.load("kernel32")
    local module = kernel32.GetModuleHandleA(nil)
    if module == nil or tonumber(ffi.cast("uintptr_t", module)) ~= 0x400000 then return end
    local offset = memory.getuint32(0x40003C)
    if offset < 0x40 or offset > 0x1000 then return end
    local pe = 0x400000 + offset
    if memory.getuint32(pe) ~= 0x4550 or memory.getuint16(pe + 4) ~= 0x14C
            or memory.getuint16(pe + 24) ~= 0x10B or memory.getuint32(pe + 80) < 0x5654BC
            or bit.band(memory.getuint16(pe + 22), 0x20) == 0 then return end
    local process = kernel32.GetCurrentProcess()
    local wow64 = ffi.new("int[1]")
    if kernel32.IsWow64Process(process, wow64) == 0 or wow64[0] == 0 then return end

    local counters = ffi.new("LuxuryMemoryCounters[1]")
    counters[0].cb = ffi.sizeof(counters[0])
    streamingMemory.psapi = ffi.load("psapi")
    streamingMemory.process, streamingMemory.counters = process, counters
    streamingMemory.memory = memory
end

function streamingMemory.standaloneLoaded()
    for _, loaded in ipairs(script.list()) do
        if loaded.name == "MemoryFor4GB" or (loaded.filename or ""):lower() == "memoryfor4gb.lua" then
            return true
        end
    end
    return false
end

function streamingMemory.sample()
    local state = streamingMemory
    local counters = state.counters
    if state.psapi.GetProcessMemoryInfo(state.process, counters, counters[0].cb) ~= 0 then
        state.ram = tonumber(counters[0].workingSet) / state.mib
    else
        state.ram = nil
    end
    state.used = state.memory.getuint32(0x8E4CB4) / state.mib
    state.limit = state.memory.getuint32(state.address) / state.mib
end

function streamingMemory.restore()
    local state = streamingMemory
    if state.originalBudget ~= nil and state.memory.getuint32(state.address) == state.budgetMiB * state.mib then
        state.memory.setuint32(state.address, state.originalBudget, false)
    end
    state.originalBudget, state.budgetReady, state.blocked = nil, nil, nil
    state.requested, state.nextSample = nil, nil
    state.ram, state.used, state.limit = nil, nil, nil
    state.trimBefore, state.trimAfter, state.trimStatus = nil, nil, nil
end

function streamingMemory.update(spawned)
    local state, config = streamingMemory, preferences.memory
    state.spawned = spawned
    if not state.memory then return end
    if not config.enabled then
        if state.budgetReady or state.blocked then state.restore() end
        state.status = "inactive"
        return
    end

    local now = getGameTimer()
    if not state.requested and state.nextSample and now < state.nextSample then return end
    state.nextSample = now + 1000
    state.status = "memoryWaiting"
    if state.memory.getuint32(0x9654B8) == 0 then return end

    local budget = state.budgetMiB * state.mib
    local current = state.memory.getuint32(state.address)
    if state.standaloneLoaded() then
        if state.budgetReady then state.restore() end
        state.status = "memoryStandalone"
    else
        if state.budgetReady and current ~= budget then
            state.originalBudget, state.budgetReady, state.blocked = nil, nil, "memoryChanged"
        elseif not state.budgetReady and not state.blocked and current > 0 then
            if current ~= budget then
                state.memory.setuint32(state.address, budget, false)
                if state.memory.getuint32(state.address) == budget then
                    state.originalBudget = current
                else
                    state.blocked = "memoryApplyFailed"
                end
            end
            state.budgetReady = not state.blocked
        end
        state.status = state.blocked or (state.budgetReady and "active" or "memoryWaiting")
    end

    state.sample()
    if state.requested then
        state.requested = nil
        local before = state.ram
        if state.psapi.EmptyWorkingSet(state.process) ~= 0 then
            state.sample()
            state.trimBefore, state.trimAfter, state.trimStatus = before, state.ram, "memoryTrimComplete"
        else
            state.trimBefore, state.trimAfter, state.trimStatus = nil, nil, "memoryTrimFailed"
        end
    end
end

function streamingMemory.hudVisible()
    return preferences.memory.enabled and preferences.memory.hud and streamingMemory.spawned
        and streamingMemory.budgetReady == true
end

function streamingMemory.toggleHud()
    if not preferences.memory.enabled or not streamingMemory.memory then return end
    local enabled = not preferences.memory.hud
    if changeSetting(preferences.memory, "hud", enabled) then
        sampAddChatMessage(tr("memoryRamToggle", tr(enabled and "active" or "inactive")), 0xFFB7D9FF)
        updateImguiProcess()
    end
end

do
    local controls = preferences.automations
    local reserved = { lux = true, luxmenu = true, luxad = true, acvr = true, scvr = true, cvr = true }
    local clanAdPrefix = "/ad "
    for alias in pairs(shortcutsByAlias) do reserved[alias] = true end
    for alias in pairs(clanCommandsByAlias) do reserved[alias] = true end

    function automation.savedText(value)
        return value == nil and "" or (tostring(value):gsub("^text:", "", 1))
    end

    function automation.cleanText(value)
        return value:gsub("[%z\r\n]", ""):match("^%s*(.-)%s*$")
    end

    function automation.alias(value)
        return automation.cleanText(value):lower():match("^/?([%w_%-]+)$")
    end

    function automation.isReserved(alias)
        return reserved[alias]
    end

    function automation.reloadCustom()
        local aliases = {}
        for index = 1, 10 do
            local alias = automation.alias(automation.savedText(preferences.custom["alias" .. index]))
            local text = automation.cleanText(automation.savedText(preferences.custom["text" .. index]))
            if alias and not reserved[alias] and text ~= "" and not aliases[alias] then
                aliases[alias] = { text = text, enabled = preferences.custom["active" .. index] == true }
            end
        end
        automation.customAliases = aliases
    end

    function automation.customClanAds()
        local config, ads = preferences.clanAds, {}
        while config["text" .. (#ads + 1)] ~= nil do
            local index = #ads + 1
            ads[index] = { text = automation.savedText(config["text" .. index]),
                enabled = config["active" .. index] ~= false }
        end
        return ads
    end

    function automation.clanAdText(value)
        local text = automation.cleanText(value):gsub("ș", "ş"):gsub("Ș", "Ş"):gsub("ț", "ţ"):gsub("Ț", "Ţ")
        local encoded = utf8:decode(text, "CP1250")
        if encoded then encoded = automation.cleanText(encoded) end
        if encoded and encoded ~= "" and #encoded + #clanAdPrefix <= 128 then return encoded end
    end

    local adPools, lastAdPool, lastClanAd = {{}, {}}, nil, nil

    local function drawClanAd(pool, choices)
        local signature = table.concat(choices, "\0")
        if pool.signature ~= signature or #pool.remaining == 0 then
            pool.signature = signature
            pool.remaining = choices
        end
        local remaining = pool.remaining
        local count = #remaining
        if count > 1 then
            for index, text in ipairs(remaining) do
                if text == lastClanAd then
                    remaining[index], remaining[count] = remaining[count], remaining[index]
                    count = count - 1
                    break
                end
            end
        end
        return table.remove(remaining, math.random(count))
    end

    local function sendClanAd()
        local presets, personal, seen = {}, {}, {}
        local function add(choices, text)
            local encoded = automation.clanAdText(text)
            if encoded and not seen[encoded] then
                seen[encoded] = true
                choices[#choices + 1] = encoded
            end
        end
        for _, key in ipairs(automation.adPresets) do add(presets, tr(key)) end
        for _, ad in ipairs(automation.customClanAds()) do
            if ad.enabled then add(personal, ad.text) end
        end
        local pool
        if #presets > 0 and #personal > 0 then
            pool = lastAdPool == 1 and 2 or 1
        elseif #presets > 0 then
            pool = 1
        elseif #personal > 0 then
            pool = 2
        else
            return
        end
        lastAdPool = pool
        lastClanAd = drawClanAd(adPools[pool], pool == 1 and presets or personal)
        sampSendChat(clanAdPrefix .. lastClanAd)
    end

    local function sendClanNotice(text, seconds)
        text = automation.cleanText(automation.savedText(text)):gsub("{seconds}", tostring(seconds))
        if text ~= "" then sampSendChat("/c " .. utf8:decode(text, "CP1250")) end
    end

    function automation.runClanAd(arguments)
        if not controls.clanAds then
            sampAddChatMessage(tr("disabledShortcut", "luxad"), 0xFFFFFF)
        elseif sampGetGamestate() ~= sampfuncs.GAMESTATE_CONNECTED then
            sampAddChatMessage(tr("clanCommandOffline"), 0xFFFFFF)
        elseif automation.cleanText(arguments or "") ~= "" then
            sampAddChatMessage(tr("clanCommandUsage", "/luxad"), 0xFFFFFF)
        else
            sendClanAd()
        end
    end

    function automation.handleCommand(alias, arguments)
        local isCvr = alias == "acvr" or alias == "scvr"
        local custom = automation.customAliases[alias]
        if not isCvr and not custom then return false end
        clearSubmittedChat()
        if (isCvr and not controls.cvr)
                or (custom and (not controls.customCommands or not custom.enabled)) then
            sampAddChatMessage(tr("disabledShortcut", alias), 0xFFFFFF)
        elseif sampGetGamestate() ~= sampfuncs.GAMESTATE_CONNECTED then
            sampAddChatMessage(tr("clanCommandOffline"), 0xFFFFFF)
        elseif custom then
            sampSendChat(utf8:decode(custom.text, "CP1250"))
        elseif automation.cleanText(arguments) ~= "" then
            sampAddChatMessage(tr("clanCommandUsage", "/" .. alias), 0xFFFFFF)
        elseif alias == "scvr" then
            local cvr = automation.countdown
            if cvr then
                automation.countdown = nil
                sendClanNotice(cvr.settings.cancel, cvr.settings.delay)
            else
                sampAddChatMessage(tr("cvrNotRunning"), 0xFFFFFF)
            end
        elseif automation.countdown then
            sampAddChatMessage(tr("cvrAlready"), 0xFFFFFF)
        else
            local cvr = preferences.cvr
            automation.countdown = { settings = cvr, deadline = getGameTimer() + cvr.delay * 1000 }
            sendClanNotice(cvr.announce, cvr.delay)
        end
        return true
    end

    function automation.cvrSeconds()
        local scheduled = automation.countdown
        if scheduled then return math.max(0, math.ceil((scheduled.deadline - getGameTimer()) / 1000)) end
    end

    local function pollCvr(connected)
        local scheduled = automation.countdown
        if not scheduled then return end
        if not connected or not controls.cvr then
            automation.countdown = nil
        elseif getGameTimer() >= scheduled.deadline then
            automation.countdown = nil
            sendClanNotice(scheduled.settings.final, scheduled.settings.delay)
            sampSendChat("/cvr")
        end
    end

    local fuelPumps = {
        { 1943.395, -1772.489, 5.0 }, { 1382.714, 460.9126, 5.0 },
        { 655.4982, -565.0677, 5.0 }, { 1003.773, -934.9677, 5.0 },
        { 2202.327, 2475.089, 8.0 }, { 615.7755, 1689.387, 8.5 },
        { 622.2806, 1680.625, 4.3 }, { 606.877, 1702.075, 5.0 },
        { -1329.196, 2677.39, 6.4 }, { 70.5402, 1218.008, 4.4 },
        { 2115.142, 920.0687, 8.0 }, { 2640.355, 1105.966, 7.7 },
        { 1595.723, 2198.998, 7.2 }, { -1471.556, 1864.137, 7.2 },
        { -91.296, -1169.239, 7.2 }, { -1608.151, -2715.983, 5.3 },
        { -2028.213, 156.9904, 3.8 }, { -2410.84, 976.5464, 6.3 },
        { -2244.193, -2560.762, 3.4 }, { -1675.888, 413.1417, 6.2 },
        { 2145.926, 2747.773, 7.5 }
    }
    local pumpMarkers = {}
    local refuelSpeed = 0.5

    function automation.clearFuelPumpMarkers()
        for index, handle in pairs(pumpMarkers) do
            deleteCheckpoint(handle)
            pumpMarkers[index] = nil
        end
    end

    local function inExterior()
        return type(getActiveInterior) ~= "function" or getActiveInterior() == 0
    end

    function automation.updateFuelPumpMarkers(spawned)
        if not spawned or not controls.autoStationRefuel or quickMap.open or not inExterior()
                or type(createCheckpoint) ~= "function" or type(deleteCheckpoint) ~= "function"
                or type(getGroundZFor3dCoord) ~= "function" then
            automation.clearFuelPumpMarkers()
            return
        end
        local x, y, z = getCharCoordinates(PLAYER_PED)
        for index, pump in ipairs(fuelPumps) do
            local sx, sy = pump[1], pump[2]
            local dx, dy = x - sx, y - sy
            local distance = dx * dx + dy * dy
            local handle = pumpMarkers[index]
            if handle then
                if distance > 90 * 90 then
                    deleteCheckpoint(handle)
                    pumpMarkers[index] = nil
                end
            elseif distance <= 75 * 75 then
                local ground = getGroundZFor3dCoord(sx, sy, z + 2.5)
                if ground and math.abs(ground - z) <= 8 then
                    local marker = createCheckpoint(0, sx, sy, ground, sx, sy + 1, ground, 1.15)
                    if marker and marker >= 0 then pumpMarkers[index] = marker end
                end
            end
        end
    end

    function automation.needsFuelReadout()
        return controls.autoRefill or controls.autoStationRefuel
    end

    function automation.wantsVehicle()
        return controls.startStop or controls.autoEngine or controls.autoRepair or automation.needsFuelReadout()
    end

    local function driverVehicle(vehicle)
        if vehicle and getDriverOfCar(vehicle) == PLAYER_PED then return vehicle end
    end

    local function atFuelPump(drive)
        if not controls.autoStationRefuel or not inExterior() then return false end
        local x, y = getCharCoordinates(PLAYER_PED)
        local margin = drive.stationAttempted and 2 or 0
        local nearby = false
        for _, pump in ipairs(fuelPumps) do
            local dx, dy, radius = x - pump[1], y - pump[2], pump[3]
            local distance = dx * dx + dy * dy
            if distance <= radius * radius then return true, true end
            if distance <= (radius + margin) ^ 2 then nearby = true end
        end
        return false, nearby
    end

    local function sendFill(run, now)
        run.fillSent, run.canisterAt, run.deadline = true, now + 1000, now + 20000
        sampSendChat("/fill")
    end

    local function pollStationRefuel(drive, now, atPump, nearPump, canAct, fuel)
        if not atPump then
            drive.stationFill = nil
            if not nearPump then drive.stationAttempted = nil end
            return
        end
        local run = drive.stationFill
        if not run then
            if drive.stationAttempted or not canAct then return end
            local speed = getCarSpeed(drive.vehicle)
            if speed > 1 or (speed > refuelSpeed and (isKeyDown(vkeys.VK_W) or isKeyDown(vkeys.VK_S))) then return end
            run = { deadline = now + 4000 }
            drive.stationFill, drive.stationAttempted = run, true
            if isCarEngineOn(drive.vehicle) then
                sampSendChat("/engine")
            elseif speed <= refuelSpeed then
                sendFill(run, now)
            end
            return
        end
        if now >= run.deadline then
            drive.stationFill = nil
            if not run.fillSent then sampAddChatMessage(tr("stationEngineTimeout"), 0xFFFFFF) end
            return
        end
        if not canAct or getCarSpeed(drive.vehicle) > refuelSpeed then return end
        if not run.fillSent then
            if not isCarEngineOn(drive.vehicle) then sendFill(run, now) end
            return
        end
        if not run.canisterSent then
            if now >= run.canisterAt then
                run.canisterSent = true
                sampSendChat("/fillgascan")
            end
            return
        end
        local percentage = fuel and tonumber(fuel:match("^([%d.]+)%%$"))
        if run.tankFull or (percentage and percentage >= 200) then
            drive.stationFill, drive.nextEngineAt, drive.lastMovement = nil, now + 800, now
            if not isCarEngineOn(drive.vehicle) then sampSendChat("/engine") end
        end
    end

    local function observeStationRefuel(text)
        local drive = automation.drive
        local run = drive.stationFill
        if not controls.autoStationRefuel or not run or not run.fillSent then return end
        local clean = normalizeVehicleText(text):match("^%s*(.-)%s*$"):gsub("ă", "a"):gsub("\227", "a")
        clean = clean:gsub("^%*%s*", ""):gsub("^server:%s*", ""):gsub("^eroare:%s*", ""):gsub("[.!]+$", "")
        if clean:match("^rezervorul a fost umplut pentru %d[%d., ]*%$$")
                or clean == "rezervorul este plin" or clean == "rezervorul este deja plin"
                or clean == "rezervorul vehiculului este deja plin"
                or clean == "your fuel tank is full" or clean == "your fuel tank is already full" then
            run.tankFull = true
        end
    end

    local function requestEngine(drive, now)
        drive.nextEngineAt = now + 800
        sampSendChat("/engine")
        sampSendChat("/lights")
    end

    local function pollRepair(drive, now, canAct)
        local request = drive.repair
        if not request then return false end
        if not controls.autoRepair or now >= request.expires then
            drive.repair = nil
            return false
        end
        if not canAct then return true end
        if request.shutdown then
            request.shutdown = nil
            request.retryAt = now + 700
            if isCarEngineOn(drive.vehicle) then sampSendChat("/engine") end
        elseif request.retryAt and now >= request.retryAt then
            request.retryAt = nil
            request.expires = now + 5000
            sampSendChat("/repair")
        end
        return true
    end

    local serviceApproach, sendingServiceVisit
    local serviceVisits = {}
    local nextServiceVisitSweep = 0

    function automation.observeServiceCommand()
        if sendingServiceVisit then sendingServiceVisit.sent = true end
    end

    function automation.onServerMessage(text)
        if type(text) ~= "string" then return end
        observeStationRefuel(text)
        if not (controls.autoEngine or automation.drive.repair) then return end
        local clean = text:lower():gsub("{%x+}", "")
        if controls.autoEngine and (clean:find("scrie /engine", 1, true) and clean:find("porni motorul", 1, true)
                or clean:find("type /engine", 1, true) and clean:find("start the engine", 1, true)) then
            local vehicle = driverVehicle(getHudVehicle())
            if vehicle then automation.engineHint = { vehicle = vehicle, expires = getGameTimer() + 2500 } end
        end
        local drive = automation.drive
        local request = drive.repair
        if request and drive.vehicle == driverVehicle(getHudVehicle()) then
            if clean:find("nu esti mecanic", 1, true)
                    or clean:find("nu esti intr-o factiune care sa-ti ofere un job secundar", 1, true)
                    or clean:find("nu ai destula durabilitate", 1, true) then
                drive.repair = nil
                if changeSetting(controls, "autoRepair", false) then
                    sampAddChatMessage(tr("repairRejected"), 0xFFFFFF)
                end
            elseif not request.retried and clean:find("opreste motorul", 1, true) then
                request.retried, request.shutdown = true, true
            end
        end
    end

    local function safeToShowPrompt()
        return not menuOpen and not isPauseMenuActive() and not sampIsChatInputActive()
            and not sampIsDialogActive() and not isSampfuncsConsoleActive()
    end

    local serviceLocations = {
        { 488.7430, -1731.6000, 11.2401 }, { 1025.0200, -1031.8700, 31.9503 },
        { 719.9831, -467.6080, 16.0689 }, { 2075.5659, -1831.3063, 13.2787 },
        { 2393.6086, 1480.4811, 10.5474 }, { 1964.2526, 2162.5686, 10.5474 },
        { -99.5712, 1106.7135, 19.4693 }, { -1420.7629, 2595.2263, 55.4496 },
        { -2427.0173, 1031.9664, 50.1177 }, { -1904.0740, 273.2347, 40.7662 }
    }
    local serviceCenterRadius, serviceEntryRadius, serviceTrackRadius = 0.25, 0.75, 12
    local serviceReleaseRadius, servicePendingReleaseRadius = 3, 18
    local serviceRepairExitDelay = 2000
    local serviceSyncWait = 20
    local serviceMarkers = {}

    local function isNearService(location, x, y, z, radius)
        local dx, dy = x - location[1], y - location[2]
        return dx * dx + dy * dy <= radius * radius and math.abs(z - location[3]) <= 3
    end

    local function rememberServiceMarker(text, x, y, z)
        local label = normalizeVehicleText(text)
        local business = label:match("^%s*biz%s+(%d+)")
        if not business or not label:match("[\r\n]%s*pay[%p%s]+n[%p%s]+spray%f[%A]") then return end
        for _, location in ipairs(serviceLocations) do
            if isNearService(location, x, y, z, 8) then
                -- The 3D label shares its horizontal position with the entrance pickup.
                local marker = serviceMarkers[location]
                if not marker or marker[1] ~= x or marker[2] ~= y or marker.business ~= business then
                    serviceMarkers[location] = { x, y, location[3], business = business }
                end
                return
            end
        end
    end

    function sampev.onCreate3DText(_, _, position, _, _, _, _, text)
        if controls.autoServiceEntry then
            rememberServiceMarker(text, position.x, position.y, position.z)
        end
    end

    local function readServiceMarker(location)
        -- Recover markers already streamed when MoonLoader reloaded the script.
        if not serviceMarkers[location] then
            for id = 0, 2047 do
                if sampIs3dTextDefined(id) then
                    local text, _, x, y, z = sampGet3dTextInfoById(id)
                    rememberServiceMarker(text, x, y, z)
                    if serviceMarkers[location] then break end
                end
            end
        end
        return serviceMarkers[location] or location
    end

    local function observeServiceVehicleSync(data)
        local approach = serviceApproach
        if not approach or data.vehicleId ~= approach.vehicleId then return end
        local now = getGameTimer()
        if approach.lastSyncAt and now > approach.lastSyncAt then
            approach.syncInterval = now - approach.lastSyncAt
        end
        approach.lastSyncAt = now
        local position = data.position
        if isNearService(approach.location, position.x, position.y, position.z, serviceEntryRadius) then
            approach.sync = { x = position.x, y = position.y, z = position.z, time = now }
        else
            approach.sync = nil
        end
    end

    local function clearServiceApproach()
        if serviceApproach then
            serviceApproach = nil
            sampev.onSendVehicleSync = nil
        end
    end

    local function watchServiceApproach(site, vehicle)
        if serviceApproach and serviceApproach.site == site and serviceApproach.vehicle == vehicle then
            local location = serviceMarkers[site] or site
            if serviceApproach.location ~= location then
                serviceApproach.location, serviceApproach.sync, serviceApproach.stoppedAt = location, nil, nil
                serviceApproach.crossing = nil
            end
            return
        end
        clearServiceApproach()
        local found, vehicleId = sampGetVehicleIdByCarHandle(vehicle)
        if found then
            serviceApproach = { site = site, location = readServiceMarker(site), vehicle = vehicle, vehicleId = vehicleId }
            sampev.onSendVehicleSync = observeServiceVehicleSync
        end
    end

    local function canEnterService()
        return safeToShowPrompt() and not quickMap.open and not sampIsScoreboardOpen()
    end

    local function driveThroughService(approach, x, y, z)
        local sync, location = approach.sync, approach.location
        if isNearService(location, sync.x, sync.y, sync.z, serviceCenterRadius) then return "center" end

        -- A fast pass can cross the center between samples. Prefer a closer sync while approaching it.
        local dx, dy = x - sync.x, y - sync.y
        local lengthSquared = dx * dx + dy * dy
        if lengthSquared > 0 then
            local fraction = ((location[1] - sync.x) * dx + (location[2] - sync.y) * dy) / lengthSquared
            if fraction > 0 and fraction < 1
                    and isNearService(location, sync.x + dx * fraction, sync.y + dy * fraction, z, serviceCenterRadius) then
                return "crossed"
            end
        end
    end

    local function expectCloserServiceSync(approach, x, y, z, now)
        local sync, location = approach.sync, approach.location
        local age = now - sync.time
        local timeUntilSync = (approach.syncInterval or 0) - age
        if age <= 0 or timeUntilSync <= 0 or timeUntilSync > serviceSyncWait then return false end
        local preferredRadius = serviceEntryRadius / 2
        if isNearService(location, sync.x, sync.y, sync.z, preferredRadius) then return false end

        -- Wait briefly only if the next regular sync is likely to be closer to the entrance.
        local fraction = timeUntilSync / age
        local nextX = x + (x - sync.x) * fraction
        local nextY = y + (y - sync.y) * fraction
        return isNearService(location, nextX, nextY, z, preferredRadius)
    end

    local function serviceEntryTrigger(approach, x, y, z)
        local sync, location = approach.sync, approach.location
        local now = getGameTimer()
        if not sync or now - sync.time > 100 or not isNearService(location, x, y, z, 1.5) then
            approach.stoppedAt = nil
            approach.crossing = nil
            return
        end
        local driveThrough = driveThroughService(approach, x, y, z)
        if driveThrough == "center" then return driveThrough end
        local crossing = approach.crossing
        if crossing then
            if sync ~= crossing.sync or now >= crossing.deadline then return "crossed" end
            return
        end
        if driveThrough == "crossed" then
            if not expectCloserServiceSync(approach, x, y, z, now) then return driveThrough end
            approach.crossing = { sync = sync, deadline = now + serviceSyncWait }
            return
        end
        if getCarSpeed(approach.vehicle) > 0.3 or not isNearService(location, x, y, z, serviceEntryRadius) then
            approach.stoppedAt = nil
            return
        end
        approach.stoppedAt = approach.stoppedAt or now
        if now - approach.stoppedAt >= 300 then return "stopped" end
    end

    local function enterService(approach, trigger, x, y, z)
        local location, vehicle, sync = approach.location, approach.vehicle, approach.sync
        local visit = { location = location, health = getCarHealth(vehicle), sentAt = getGameTimer() }
        serviceVisits[vehicle] = visit
        if automation.prompt and automation.prompt.kind == "repair" then
            automation.prompt = nil
            updateImguiProcess()
        end
        sendingServiceVisit = visit
        if sampProcessChatInput then
            sampProcessChatInput("/enter")
        else
            sampSendChat("/enter")
        end
        sendingServiceVisit = nil
        local dx, dy = x - location[1], y - location[2]
        local syncX, syncY = sync.x - location[1], sync.y - location[2]
        print(("Pay-n-Spray /enter %s | %s | %.2f m local, %.2f m synced (%d ms old) | vehicle (%.3f, %.3f, %.3f), %.1f km/h, health %.0f | %s"):format(
            visit.sent and "sent" or "requested", trigger, math.sqrt(dx * dx + dy * dy),
            math.sqrt(syncX * syncX + syncY * syncY), visit.sentAt - sync.time,
            x, y, z, getCarSpeed(vehicle) * 3.6, visit.health,
            location.business and ("Biz " .. location.business) or "configured entrance"))
    end

    local function observeServiceRepair(visit, vehicle, now)
        if not visit.sent or not visit.health then return end
        if now - visit.sentAt > 8000 then
            if visit.health < 1000 then
                print("Pay-n-Spray repair not observed within 8 seconds of /enter.")
            end
            visit.health = nil
        else
            local health = getCarHealth(vehicle)
            if health > visit.health + 1 or (health >= 1000 and health > visit.health) then
                print(("Pay-n-Spray vehicle health increased: %.0f -> %.0f"):format(visit.health, health))
                visit.health = nil
                visit.rearmAt = now + serviceRepairExitDelay
            end
        end
    end

    local function updateServiceVisit(vehicle, x, y, z)
        local visit = serviceVisits[vehicle]
        if not visit then return end
        local now = getGameTimer()
        observeServiceRepair(visit, vehicle, now)
        if visit.rearmAt and now < visit.rearmAt then return end
        -- Allow for movement caused by the garage while a repair is still in progress.
        local radius = visit.sent and visit.health and servicePendingReleaseRadius or serviceReleaseRadius
        if not isNearService(visit.location, x, y, z, radius) then serviceVisits[vehicle] = nil end
    end

    local function sweepParkedServiceVisits(currentVehicle)
        local now = getGameTimer()
        if now < nextServiceVisitSweep then return end
        nextServiceVisitSweep = now + 1000
        for vehicle in pairs(serviceVisits) do
            if vehicle ~= currentVehicle then
                if doesVehicleExist(vehicle) then
                    local x, y, z = getCarCoordinates(vehicle)
                    updateServiceVisit(vehicle, x, y, z)
                else
                    serviceVisits[vehicle] = nil
                end
            end
        end
    end

    local function updateServiceEntry()
        if not controls.autoServiceEntry or not isSampAvailable()
                or sampGetGamestate() ~= sampfuncs.GAMESTATE_CONNECTED then
            clearServiceApproach()
            if next(serviceVisits) then serviceVisits = {} end
            nextServiceVisitSweep = 0
            if next(serviceMarkers) then serviceMarkers = {} end
            return 250
        end
        if not inExterior() or not sampIsLocalPlayerSpawned() or isPauseMenuActive() then
            clearServiceApproach()
            return 100
        end
        local vehicle = driverVehicle(getHudVehicle())
        if next(serviceVisits) then sweepParkedServiceVisits(vehicle) end
        if not vehicle then
            clearServiceApproach()
            return 100
        end
        local x, y, z = getCarCoordinates(vehicle)
        updateServiceVisit(vehicle, x, y, z)
        if serviceVisits[vehicle] then return 0 end

        for _, site in ipairs(serviceLocations) do
            if isNearService(site, x, y, z, serviceTrackRadius) then
                watchServiceApproach(site, vehicle)
                local approach = serviceApproach
                local trigger = approach and serviceEntryTrigger(approach, x, y, z)
                if trigger and canEnterService() then
                    clearServiceApproach()
                    enterService(approach, trigger, x, y, z)
                end
                return 0
            end
        end
        clearServiceApproach()
        return 0
    end

    function automation.watchServiceEntries()
        while true do wait(updateServiceEntry()) end
    end

    local function pollEngine(drive, now, canAct)
        local hint = automation.engineHint
        if hint and now >= hint.expires then automation.engineHint, hint = nil, nil end
        if not (controls.startStop or controls.autoEngine) then return end
        if not canAct then drive.lastMovement = now; return end
        if controls.startStop then
            local pedals = isKeyDown(vkeys.VK_W) or isKeyDown(vkeys.VK_S)
            local driving = pedals or getCarSpeed(drive.vehicle) > 0.5
            local engineOn = isCarEngineOn(drive.vehicle)
            if driving then
                drive.lastMovement = now
                drive.stopAttempted = false
                if pedals and not engineOn and not drive.startAttempted and now >= drive.nextEngineAt then
                    drive.startAttempted = true
                    requestEngine(drive, now)
                end
            else
                drive.startAttempted = false
                if engineOn and not drive.stopAttempted and now - drive.lastMovement >= 10000
                        and now >= drive.nextEngineAt then
                    drive.stopAttempted = true
                    requestEngine(drive, now)
                end
            end
        elseif controls.autoEngine and hint and hint.vehicle == drive.vehicle and now >= drive.nextEngineAt then
            automation.engineHint = nil
            if not isCarEngineOn(drive.vehicle) then requestEngine(drive, now) end
        end
    end

    function automation.tick(connected, vehicle)
        pollCvr(connected)
        local driver = automation.wantsVehicle() and driverVehicle(vehicle) or nil
        if not driver then
            automation.drive, automation.prompt, automation.engineHint = {}, nil, nil
            return
        end
        local now = getGameTimer()
        if automation.drive.vehicle ~= driver then
            automation.drive = { vehicle = driver, lastMovement = now, nextEngineAt = 0 }
            automation.prompt = nil
        end
        local drive = automation.drive
        local fuel = vehicleReadouts.fuel and vehicleReadouts.fuel.value
        local amount = fuel and tonumber(fuel:match("^([%d.]+)"))
        local lowRepair = controls.autoRepair and not serviceVisits[driver] and getCarHealth(driver) <= 350
        local lowRefill = controls.autoRefill and amount and amount <= 10
        local atPump, nearPump = atFuelPump(drive)
        if not lowRepair then drive.askedRepair = nil end
        if not lowRefill then drive.askedRefill = nil end
        local prompt = automation.prompt
        if prompt and ((prompt.kind == "repair" and not lowRepair)
                or (prompt.kind == "refill" and (atPump or not lowRefill))) then
            automation.prompt = nil
        end
        local canAct = not automation.prompt and safeToShowPrompt()
        local repairing = pollRepair(drive, now, canAct)
        local canRefuel = canAct and not repairing and not quickMap.open and (not atPump or not sampIsScoreboardOpen())
        pollStationRefuel(drive, now, atPump, nearPump, canRefuel, fuel)
        pollEngine(drive, now, canAct and not repairing and not nearPump)
        if not canAct or repairing or drive.stationFill then return end
        if lowRepair and not drive.askedRepair then
            drive.askedRepair = true
            automation.prompt = { kind = "repair", vehicle = driver }
        elseif lowRefill and not atPump and not drive.askedRefill then
            drive.askedRefill = true
            automation.prompt = { kind = "refill", vehicle = driver, fuel = fuel }
        end
    end

    function automation.confirmPrompt()
        local prompt = automation.prompt
        automation.prompt = nil
        if not prompt or not isSampAvailable() or sampGetGamestate() ~= sampfuncs.GAMESTATE_CONNECTED
                or driverVehicle(getHudVehicle()) ~= prompt.vehicle then return end
        if prompt.kind == "repair" and controls.autoRepair then
            automation.drive.repair = { expires = getGameTimer() + 5000 }
            sampSendChat("/repair")
        elseif prompt.kind == "refill" and controls.autoRefill then
            sampSendChat("/refill")
        end
    end
end

local function loadTexture(path)
    if doesFileExist(path) then
        return imgui.CreateTextureFromFile(path)
    end
end

local function loadEmbeddedTexture(data)
    local ffi = require "ffi"
    local png = data:gsub("%s+", ""):gsub("(%x%x)", function(byte)
        return string.char(tonumber(byte, 16))
    end)
    local source = ffi.new("char[?]", #png, png)
    local address = tonumber(ffi.cast("uintptr_t", source))
    return imgui.CreateTextureFromMemory(address, #png)
end

function imgui.BeforeDrawFrame()
    local fonts = imgui.GetIO().Fonts
    if imgui.ImFontAtlasGlyphRangesBuilder then
        local builder = imgui.ImFontAtlasGlyphRangesBuilder()
        builder:AddRanges(fonts:GetGlyphRangesDefault())
        builder:AddText("ĂăÂâÎîȘșȚțŞşŢţ•–—…‘’„“”←↑→↓↔⇒")
        glyphRanges = builder:BuildRanges()
    end
    local folder = getFolderPath(0x14) .. "\\"
    if doesFileExist(folder .. "segoeui.ttf") then
        bodyFont = fonts:AddFontFromFileTTF(folder .. "segoeui.ttf", 17, nil, glyphRanges)
    end
    if doesFileExist(folder .. "segoeuib.ttf") then
        titleFont = fonts:AddFontFromFileTTF(folder .. "segoeuib.ttf", 42, nil, glyphRanges)
    end
    imgui.BeforeDrawFrame = nil
    local ok, texture = pcall(loadEmbeddedTexture, textures.emblemPng)
    if ok then textures.emblem = texture end
end

function textures.loadMenu()
    if textures.menuLoaded then return end
    textures.menuLoaded = true
    local resources = getWorkingDirectory() .. "\\resource\\TeamOfLuxury\\"
    textures.wallpaper = loadTexture(resources .. "Wallpaper.png")
    local ok, texture = pcall(loadEmbeddedTexture, textures.discordLogo)
    if ok then textures.discord = texture end
    ok, texture = pcall(loadEmbeddedTexture, textures.whatsappLogo)
    if ok then textures.whatsapp = texture end
    ok, texture = pcall(loadEmbeddedTexture, textures.bzoneArtwork)
    if ok then textures.bzone = texture end
end

local function rgba(r, g, b, a)
    return math.floor(r) + math.floor(g) * 256 + math.floor(b) * 65536 + math.floor(a) * 16777216
end

local ruleEntities = {
    amp = "&", lt = "<", gt = ">", quot = '"', apos = "'", nbsp = " ",
    ndash = "–", mdash = "—", hellip = "…", bull = "•",
    larr = "←", uarr = "↑", rarr = "→", darr = "↓", harr = "↔"
}

local function decodeRuleEntity(entity)
    if ruleEntities[entity] then return ruleEntities[entity] end
    local hex, decimal = entity:match("^#[xX](%x+)$"), entity:match("^#(%d+)$")
    local code = hex and tonumber(hex, 16) or tonumber(decimal)
    if not code or code < 32 or code > 0x10FFFF or (code >= 0xD800 and code <= 0xDFFF) then
        return "&" .. entity .. ";"
    end
    if code < 0x80 then return string.char(code) end
    if code < 0x800 then return string.char(0xC0 + math.floor(code / 64), 0x80 + code % 64) end
    if code < 0x10000 then
        return string.char(0xE0 + math.floor(code / 4096), 0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
    end
    return string.char(0xF0 + math.floor(code / 262144), 0x80 + math.floor(code / 4096) % 64,
        0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
end

local ruleColorNames = {
    white = "ffffff", red = "ff0000", yellow = "ffff00", lime = "00ff00", green = "008000",
    blue = "0000ff", aqua = "00ffff", cyan = "00ffff", orange = "ffa500", gold = "ffd700",
    violet = "ee82ee", purple = "800080", pink = "ffc0cb", magenta = "ff00ff"
}

local function ruleColor(value)
    if not value then return end
    value = value:lower():match("^%s*(.-)%s*$")
    local hex = value:match("^#(%x%x%x%x%x%x)$") or ruleColorNames[value]
    if not hex then
        local r, g, b = value:match("^#(%x)(%x)(%x)$")
        if r then hex = r .. r .. g .. g .. b .. b end
    end
    if hex then
        return rgba(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16), 255)
    end
    local r, g, b = value:match("^rgb%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)$")
    if r then return rgba(math.min(255, tonumber(r)), math.min(255, tonumber(g)), math.min(255, tonumber(b)), 255) end
end

local function ruleAttributes(source)
    local attributes, cursor = {}, 1
    while cursor <= #source do
        local _, last, key = source:find("^%s*([%w_:%-%.]+)%s*", cursor)
        if not key then break end
        cursor = last + 1
        if source:sub(cursor, cursor) == "=" then
            local valueStart = source:find("%S", cursor + 1)
            if not valueStart then break end
            local quote = source:sub(valueStart, valueStart)
            local valueEnd
            if quote == '"' or quote == "'" then
                valueStart = valueStart + 1
                valueEnd = source:find(quote, valueStart, true)
                if not valueEnd then break end
                cursor = valueEnd + 1
            else
                valueEnd = source:find("%s", valueStart) or #source + 1
                cursor = valueEnd
            end
            attributes[key:lower()] = source:sub(valueStart, valueEnd - 1)
        end
    end
    return attributes
end

local function discordUrl(href)
    if not href then return end
    local url = href:gsub("&([#%w]+);", decodeRuleEntity):match("^%s*(.-)%s*$")
    if #url > 256 then return end
    local scheme, host, path = url:match("^(%a+)://([%w.]+)(/[^%s]+)$")
    if not scheme or scheme:lower() ~= "https" then return end
    host = host:lower()
    if host == "discord.com" then
        if path:match("^/channels/%d+/%d+/?$") or path:match("^/channels/%d+/%d+/%d+/?$")
            or path:match("^/invite/[%w%-_]+/?$") then
            return "https://" .. host .. path
        end
    elseif host == "discord.gg" and path:match("^/[%w%-_]+/?$") then
        return "https://" .. host .. path
    end
end

local webShell
local function openWebLink(url)
    if not webShell then
        local ffi = require "ffi"
        ffi.cdef[[
            intptr_t __stdcall ShellExecuteA(void* window, const char* verb, const char* target,
                const char* parameters, const char* directory, int show);
        ]]
        webShell = ffi.load("shell32")
    end
    return tonumber(webShell.ShellExecuteA(nil, "open", url, nil, nil, 1)) > 32
end

local ruleBlocks = { body = true, section = true, div = true, p = true, ul = true, ol = true, li = true,
    h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true, blockquote = true }
local ruleHidden = { head = true, script = true, style = true, template = true, iframe = true }
local ruleVoid = { area = true, base = true, br = true, col = true, embed = true, hr = true, img = true,
    input = true, link = true, meta = true, param = true, source = true, track = true, wbr = true }

local function parseRules(source)
    local text = source:gsub("^\239\187\191", ""):gsub("\r\n?", "\n"):gsub("[%z\1-\8\11\12\14-\31]", "")
    if utf8:encode(text, "UTF-8") ~= text then text = utf8:encode(text, "CP1250") end
    if not text:find("<[/!]?[A-Za-z]") then
        local blocks = {}
        if text:find("%S") then blocks[1] = { spans = { { text = text:gsub("\t", " ") } } } end
        return { blocks = blocks, languages = {} }
    end

    text = text:gsub("<!%-%-.-%-%->", "")
    local lower = text:lower()
    local document = { blocks = {}, languages = {} }
    local stack, block = { {} }, nil
    local function append(value, lineBreak)
        if not lineBreak then value = value:gsub("&([#%w]+);", decodeRuleEntity):gsub("%s+", " ") end
        local current = stack[#stack]
        if not block then
            if not value:find("%S") then return end
            block = { lang = current.lang, heading = current.heading, prefix = current.prefix, spans = {} }
            document.blocks[#document.blocks + 1] = block
            if current.lang then document.languages[current.lang] = true end
        end
        block.spans[#block.spans + 1] = { text = value, tint = current.tint, bold = current.bold, link = current.link }
    end

    local cursor = 1
    while cursor <= #text do
        local first, last = text:find("<[/!]?[A-Za-z][^>]*>", cursor)
        if not first then append(text:sub(cursor)); break end
        append(text:sub(cursor, first - 1))
        cursor = last + 1
        local slash, tag, attributes = text:sub(first + 1, last - 1):match("^(/?)([%w-]+)(.*)$")
        if tag then tag = tag:lower() end
        if tag and slash == "/" then
            for index = #stack, 2, -1 do
                local node = stack[index]
                if node.tag == tag then
                    if node.separates then block = nil end
                    for depth = #stack, index, -1 do stack[depth] = nil end
                    break
                end
            end
        elseif ruleHidden[tag] then
            local _, stop = lower:find("</" .. tag .. "%s*>", cursor)
            cursor = (stop or #text) + 1
        elseif tag == "br" then
            append("\n", true)
        elseif tag == "hr" then
            block = nil
        elseif tag and #stack < 64 and not ruleVoid[tag] and not attributes:match("/%s*$") then
            local parent = stack[#stack]
            local props = ruleAttributes(attributes)
            local lang = (props.lang or ""):lower():match("^([a-z][a-z])")
            if lang ~= "ro" and lang ~= "en" then lang = nil end
            local style = (props.style or ""):lower()
            local tint = ruleColor((";" .. style):match(";%s*color%s*:%s*([^;!]+)")) or ruleColor(props.color)
            local link = parent.link
            if tag == "a" then
                local url = discordUrl(props.href)
                link = url and { url = url } or nil
                if link and not tint then tint = ink.ice end
            end
            local heading = tonumber(tag:match("^h([1-6])$"))
            local node = {
                tag = tag, lang = lang or parent.lang, tint = tint or parent.tint, link = link,
                heading = heading or parent.heading, bold = parent.bold or tag == "b" or tag == "strong",
                separates = ruleBlocks[tag] or (lang and lang ~= parent.lang)
            }
            if node.separates then block = nil end
            if tag == "li" then
                node.prefix = "• "
                for index = #stack, 2, -1 do
                    local list = stack[index]
                    if list.tag == "ol" then
                        list.count = (list.count or 0) + 1
                        node.prefix = list.count .. ". "
                    end
                    if list.tag == "ul" or list.tag == "ol" then break end
                end
            end
            stack[#stack + 1] = node
        end
    end
    return document
end

local function clearRemoteRequest(state, request, failed)
    state.request, state.error = nil, failed
    os.remove(request.path)
end

local function pollRemoteFile(state)
    local request = state.request
    if not request then return end
    if request.received or request.finished then
        local file = io.open(request.path, "rb")
        if file then
            local source = file:read(REMOTE_FILE_MAX_BYTES + 1) or ""
            file:close()
            local valid = #source <= REMOTE_FILE_MAX_BYTES and not source:match("^%s*404: Not Found%s*$")
            clearRemoteRequest(state, request, not valid)
            if valid then return source end
        elseif request.finished then
            clearRemoteRequest(state, request, true)
        end
    end
    if state.request == request and os.time() >= request.deadline then
        clearRemoteRequest(state, request, true)
    end
end

local function requestRemoteFile(state, url, filename)
    if state.request then return end
    local request = { deadline = os.time() + REMOTE_FILE_TIMEOUT }
    local nonce = tostring(request):match("%x+$")
    request.path = getWorkingDirectory() .. "\\TeamOfLuxury" .. filename .. "-" .. nonce .. ".tmp"
    state.request, state.error = request, false
    local ok, index = pcall(downloadUrlToFile, url .. "?t=" .. os.time(), request.path, function(_, status)
        if status ~= 6 and status ~= 58 then return end
        if state.request ~= request then
            os.remove(request.path)
            return
        end
        if status == 6 then request.received = true end
        if status == 58 then request.finished = true end
    end)
    if not ok or type(index) ~= "number" or index < 0 then clearRemoteRequest(state, request, true) end
end

local function pollRules()
    local source = pollRemoteFile(rules)
    if not source then return end
    local ok, document = pcall(parseRules, source)
    if ok then
        rules.document, rules.layout = document, nil
    else
        rules.error = true
    end
end

local function requestRules()
    if rules.request then return end
    rules.linkError = false
    requestRemoteFile(rules, RULES_URL, "Rules")
end

do
    local function readVersion(value)
        local version = value:match("^%s*[vV]?(%d[%d.]*)%s*$")
        if not version or version:find("..", 1, true) or version:sub(-1) == "." then return end
        local parts = {}
        for part in version:gmatch("%d+") do
            if #part > 9 or #parts == 4 then return end
            parts[#parts + 1] = tonumber(part)
        end
        return version, parts
    end

    local function readPublishedVersion(source)
        source = source:gsub("^\239\187\191", "")
        for line in source:gmatch("[^\r\n]+") do
            local version = line:match("^%s*version%s*[:=]%s*(.-)%s*$")
            if version then return readVersion(version) end
        end
        return readVersion(source)
    end

    local _, installed = readVersion(VERSION)
    local function isNewer(latest)
        for index = 1, math.max(#latest, #installed) do
            local online, localPart = latest[index] or 0, installed[index] or 0
            if online ~= localPart then return online > localPart end
        end
        return false
    end

    function updates.check()
        if updates.versionUrl == "" or updates.request then return end
        updates.latest, updates.available = nil, false
        requestRemoteFile(updates, updates.versionUrl, "Version")
    end

    function updates.poll(spawned)
        if spawned and not updates.startupChecked then
            updates.startupChecked = true
            if preferences.updates.auto_check and not updates.latest and not updates.error then updates.check() end
        end
        local source = pollRemoteFile(updates)
        if source then
            local version, parts = readPublishedVersion(source)
            if version then
                updates.latest, updates.available = version, isNewer(parts)
            else
                updates.error = "invalid"
            end
        end
        if spawned and updates.available and updates.latest ~= updates.announced then
            updates.announced = updates.latest
            sampAddChatMessage(tr("updatesAnnouncement", updates.latest), -1)
        end
    end

    function updates.statusKey()
        if updates.request then return "updatesChecking" end
        if updates.versionUrl == "" then return "updatesMissingUrl" end
        if updates.error == "invalid" then return "updatesInvalid" end
        if updates.error then return "updatesFailed" end
        if updates.available then return "updatesAvailable" end
        if updates.latest then return "updatesCurrent" end
        return "updatesUnchecked"
    end
end

local function deltaTime()
    return math.min(0.05, imgui.GetIO().DeltaTime)
end

local function advance(progress, duration, dt)
    return preferences.display.motion and math.min(1, progress + dt / duration) or 1
end

local function entranceOffset(progress, distance)
    return (1 - progress) ^ 3 * distance
end

local function beginFont(font, size)
    if font then imgui.PushFont(font) end
    local baseSize = imgui.GetFontSize()
    imgui.SetWindowFontScale(size / baseSize)
    return baseSize
end

local function endFont(font)
    imgui.SetWindowFontScale(1)
    if font then imgui.PopFont() end
end

local function drawLabel(position, font, size, shade, label, maxWidth)
    imgui.SetCursorScreenPos(position)
    local baseSize = beginFont(font, size)
    if maxWidth then
        local textWidth = imgui.CalcTextSize(label).x
        if textWidth > maxWidth then
            imgui.SetWindowFontScale(size * maxWidth / (baseSize * textWidth))
        end
    end
    imgui.TextColored(shade, label)
    endFont(font)
end

local function drawCenteredLabel(point, x, y, font, size, shade, label, maxWidth)
    local baseSize = beginFont(font, size)
    local textWidth = imgui.CalcTextSize(label).x
    if maxWidth and textWidth > maxWidth then
        imgui.SetWindowFontScale(size * maxWidth / (baseSize * textWidth))
        textWidth = maxWidth
    end
    local position = point(x, y)
    position.x = position.x - textWidth / 2
    imgui.SetCursorScreenPos(position)
    imgui.TextColored(shade, label)
    endFont(font)
end

local function drawEmblem(draw, point, left, top, scale)
    if textures.emblem then
        draw:AddImage(textures.emblem, point(left, top), point(left + EMBLEM_WIDTH * scale, top + EMBLEM_HEIGHT * scale))
        return
    end
    for offset = 1, #emblemRects, 5 do
        local x, y, width, height, index = emblemRects:byte(offset, offset + 4)
        draw:AddRectFilled(point(left + x * scale, top + y * scale),
            point(left + (x + width) * scale, top + (y + height) * scale), emblemPalette[index])
    end
end

local function buttonAt(point, x, y, width, height, scale, label, active)
    imgui.SetCursorScreenPos(point(x, y))
    imgui.PushStyleColor(imgui.Col.Text, active and palette.text or palette.muted)
    imgui.PushStyleColor(imgui.Col.Button, active and palette.selected or palette.rail)
    imgui.PushStyleColor(imgui.Col.ButtonHovered, palette.hover)
    imgui.PushStyleColor(imgui.Col.ButtonActive, palette.pressed)
    beginFont(bodyFont, math.max(12, 17 * scale))
    local clicked = imgui.Button(label, imgui.ImVec2(width * scale, height * scale))
    endFont(bodyFont)
    imgui.PopStyleColor(4)
    return clicked
end

local navigation = {
    { "overview", 108 },
    { "main", 87 },
    { "commands", 108 },
    { "rules", 142 },
    { "sanctions", 108 },
    { "settings", 88 }
}

local function drawNavigation(draw, point, scale)
    draw:AddRectFilledMultiColor(point(12, 10), point(MENU_WIDTH - 12, 84),
        ink.tile, ink.rail, ink.shell, ink.rail)
    draw:AddLine(point(28, 85), point(MENU_WIDTH - 28, 85), ink.line, scale)
    draw:AddLine(point(27, 85), point(160, 85), ink.violet, 1.5 * scale)
    draw:AddRectFilled(point(30, 20), point(81, 64), ink.cover, 7 * scale)
    drawEmblem(draw, point, 37, 27, 37 / EMBLEM_WIDTH)
    drawLabel(point(95, 29), titleFont, math.max(14, 24 * scale), palette.text, "TEAM OF LUXURY")

    if page == "sanctions" and not sanctions.role() then page = "overview" end
    local x = 299
    for _, item in ipairs(navigation) do
        local key, width = unpack(item)
        if key ~= "sanctions" or sanctions.role() then
            local selected = page == key
            if buttonAt(point, x, 23, width, 42, scale, tr(key), selected) and not selected then
                page = key
                animation.page = 0
                quickMap.capture = nil
            end
            if selected then
                local center = x + width / 2
                draw:AddLine(point(center - 27, 68), point(center + 27, 68), ink.ice, 2 * scale)
            end
            x = x + width + 5
        end
    end
    draw:AddLine(point(972, 24), point(972, 66), ink.line, scale)
    return buttonAt(point, 982, 23, 86, 42, scale, tr("close"), false)
end

local capsuleArc = {}
for step = 0, 24 do
    local angle = (step / 24 - 0.5) * math.pi
    capsuleArc[step + 1] = { math.cos(angle), math.sin(angle) }
end

local function drawCapsule(draw, point, left, right, cy, radius, tint)
    for _, unit in ipairs(capsuleArc) do
        draw:PathLineTo(point(right - radius + unit[1] * radius, cy + unit[2] * radius))
    end
    for _, unit in ipairs(capsuleArc) do
        draw:PathLineTo(point(left + radius - unit[1] * radius, cy - unit[2] * radius))
    end
    draw:PathFillConvex(tint)
end

local function drawBrandBadge(draw, point, scale, x, y, radius, button)
    local texture = textures[button.badgeTexture]
    if texture then
        local halfWidth = radius * 20 / 43
        local halfHeight = halfWidth * button.badgeAspect
        draw:AddImage(texture, point(x - halfWidth, y - halfHeight), point(x + halfWidth, y + halfHeight))
    else
        drawCenteredLabel(point, x, y - radius * 0.5, titleFont, radius * scale, palette.text, button.badgeFallback)
    end
end

-- The silhouette samples the cap, glasses and bandana from the supplied 484 × 206 artwork.
local bzoneOutline = {
    {66, 136, 145}, {68, 127, 152}, {71, 120, 159}, {76, 112, 169}, {81, 105, 175},
    {86, 101, 178}, {92, 99, 180}, {101, 99, 181}, {105, 98, 181}, {109, 89, 181},
    {114, 82, 180}, {118, 78, 181}, {122, 82, 181}, {124, 93, 180}, {127, 98, 180},
    {134, 100, 179}, {140, 105, 175}, {146, 110, 172}, {150, 110, 171}, {155, 109, 175},
    {161, 110, 174}, {167, 113, 171}, {173, 116, 166}, {177, 125, 161}, {182, 140, 156},
    {187, 150, 152}
}
for _, band in ipairs(bzoneOutline) do
    local y, left, right = unpack(band)
    band.uvLeft, band.uvRight = imgui.ImVec2(left / 484, y / 206), imgui.ImVec2(right / 484, y / 206)
end

local function drawBZoneBadge(draw, point, scale, x, y, radius)
    if not textures.bzone then
        drawCenteredLabel(point, x, y - radius * 0.43, titleFont, radius * 0.76 * scale, palette.text, "BZ")
        return
    end
    local ratio = radius / 70
    local function pixel(sourceX, sourceY)
        return point(x + (sourceX - 130) * ratio, y + (sourceY - 126) * ratio)
    end
    for index = 1, #bzoneOutline - 1 do
        local a, b = bzoneOutline[index], bzoneOutline[index + 1]
        draw:AddImageQuad(textures.bzone, pixel(a[2], a[1]), pixel(a[3], a[1]), pixel(b[3], b[1]), pixel(b[2], b[1]),
            a.uvLeft, a.uvRight, b.uvRight, b.uvLeft)
    end
end

local discordButtonColors = {
    rim = rgba(17, 45, 237, 255), surface = rgba(5, 27, 177, 255),
    hoverRim = rgba(43, 70, 255, 255), hoverSurface = rgba(12, 38, 197, 255)
}
local bzoneButtonColors = {
    rim = rgba(174, 108, 66, 255), surface = rgba(49, 34, 37, 255),
    hoverRim = rgba(209, 137, 81, 255), hoverSurface = rgba(65, 43, 44, 255)
}
local overviewButtons = {
    { id = "##DiscordInvite", title = "Discord", url = DISCORD_INVITE,
        icon = drawBrandBadge, badgeTexture = "discord", badgeAspect = 48 / 64, badgeFallback = "D",
        colors = discordButtonColors },
    { id = "##WhatsAppInvite", title = "WhatsApp", url = WHATSAPP_INVITE,
        icon = drawBrandBadge, badgeTexture = "whatsapp", badgeAspect = 1, badgeFallback = "WA",
        colors = { rim = rgba(21, 80, 54, 255), surface = rgba(9, 43, 31, 255),
            hoverRim = rgba(21, 96, 59, 255), hoverSurface = rgba(13, 56, 39, 255) } },
    { id = "##BZoneWebsite", title = "B-Zone Website", subtitle = "Let's play together", url = BZONE_WEBSITE,
        icon = drawBZoneBadge, colors = bzoneButtonColors },
    { id = "##BZoneForum", title = "B-Zone Forum", subtitle = "Let's play together", url = BZONE_FORUM,
        icon = drawBZoneBadge, colors = bzoneButtonColors }
}

local function drawOverviewButton(draw, point, scale, cx, cy, button)
    local elapsed = preferences.display.motion and animation.time or LINK_ANIMATION_DURATION
    local growth = math.min(1, elapsed / (10 / 30))
    local expansion = math.max(0, math.min(1, (elapsed - 19 / 30) / (14 / 30)))
    local radius = 43 * growth
    if radius * scale < 1 then return end

    local center = cx + 31 - 11 * growth
    local left, right = center - radius, center + radius
    left = left + (cx - 144 - left) * expansion
    right = right + (cx + 144 - right) * expansion
    local top, bottom = cy - radius, cy + radius
    local badgeX = left + radius
    imgui.SetCursorScreenPos(point(left, top))
    local clicked = imgui.InvisibleButton(button.id, imgui.ImVec2((right - left) * scale, 2 * radius * scale))
    local hovered = imgui.IsItemHovered()
    if clicked then
        local ok, opened = pcall(openWebLink, button.url)
        overviewLinkError = nil
        if not ok or not opened then overviewLinkError = button.title end
    end

    local rim = hovered and button.colors.hoverRim or button.colors.rim
    local surface = hovered and button.colors.hoverSurface or button.colors.surface
    if expansion > 0 then
        local inset = 7
        drawCapsule(draw, point, left, right, cy, radius, rim)
        drawCapsule(draw, point, left + inset, right - inset, cy, radius - inset, surface)
        draw:AddCircleFilled(point(badgeX, cy), (radius - inset) * scale, rim, 40)
    else
        draw:AddCircleFilled(point(badgeX, cy), radius * scale, rim, 40)
        if radius * scale > 3 then
            draw:AddCircle(point(badgeX, cy), radius * 0.75 * scale, surface, 40, scale)
        end
    end

    button.icon(draw, point, scale, badgeX, cy, radius, button)

    local textLeft, textRight = badgeX + 0.96 * radius, right - 0.40 * radius
    if textRight > textLeft then
        draw:PushClipRect(point(textLeft, top), point(textRight, bottom), true)
        local titleSize = button.subtitle and math.max(14, 31 * scale) or 42 * scale
        drawLabel(point(textLeft, cy - 22), titleFont, titleSize, palette.text, button.title, 178 * scale)
        if button.subtitle then
            drawLabel(point(textLeft, cy + 6), bodyFont, math.max(11, 18 * scale), palette.gold, button.subtitle)
        end
        draw:PopClipRect()
    end
end

local function drawOverview(draw, point, scale)
    local photoX, photoY, photoRight, photoBottom = 28, 111, 708, 564
    draw:AddRectFilled(point(photoX, photoY), point(photoRight, photoBottom), ink.rail)
    if textures.wallpaper then
        draw:AddImage(textures.wallpaper, point(photoX, photoY), point(photoRight, photoBottom))
        draw:AddRectFilledMultiColor(point(photoRight - 140, photoY), point(photoRight, photoBottom),
            ink.clear, ink.veil, ink.veil, ink.clear)
    else
        drawLabel(point(photoX + 25, photoY + 25), bodyFont, math.max(12, 17 * scale),
            palette.muted, tr("wallpaperMissing"))
    end
    draw:AddRect(point(photoX, photoY), point(photoRight, photoBottom), ink.border)
    draw:AddLine(point(photoX, photoBottom + 10), point(photoX + 146, photoBottom + 10), ink.violet, 2 * scale)
    draw:AddLine(point(photoX + 156, photoBottom + 10), point(photoRight, photoBottom + 10), ink.line, scale)

    local left, right, top, bottom = 722, 1072, 111, 564
    draw:AddRectFilledMultiColor(point(left, top), point(right, bottom),
        rgba(26, 24, 53, 255), rgba(16, 18, 36, 255), rgba(11, 12, 23, 255), rgba(18, 16, 34, 255))
    local cx, cy = (left + right) / 2, (top + bottom) / 2
    local middle = (#overviewButtons + 1) / 2
    for index, button in ipairs(overviewButtons) do
        drawOverviewButton(draw, point, scale, cx, cy + (index - middle) * 104, button)
    end
    if overviewLinkError then
        drawCenteredLabel(point, cx, bottom - 21, bodyFont, math.max(11, 15 * scale), palette.gold,
            tr("overviewLinkError", overviewLinkError))
    end

    draw:AddRect(point(left, top), point(right, bottom), ink.border)
    draw:AddLine(point(left, top), point(left + 42, top), ink.ice, 2 * scale)
    draw:AddLine(point(right - 42, bottom), point(right, bottom), ink.violet, 2 * scale)
end

local function drawToggle(draw, point, scale, id, enabled, stateLabel, x, y, width)
    local clicked = buttonAt(point, x, y, width or 124, 44, scale, stateLabel .. "###" .. id, enabled)
    draw:AddLine(point(x + 12, y + 34), point(x + 29, y + 34),
        enabled and ink.ice or ink.line, 1.6 * scale)
    return clicked
end

do
    local controls = preferences.automations
    local cvrFields = { { "announce", "cvrAnnounce" }, { "final", "cvrFinal" }, { "cancel", "cvrCancel" } }

    local function switchAt(draw, point, scale, x, y, id, enabled)
        imgui.SetCursorScreenPos(point(x, y))
        local clicked = imgui.InvisibleButton("##automation:" .. id, imgui.ImVec2(63 * scale, 44 * scale))
        local hovered = imgui.IsItemHovered()
        draw:AddRectFilled(point(x + 3, y + 9), point(x + 60, y + 35),
            enabled and (hovered and ink.pressed or ink.selected) or (hovered and ink.hover or ink.tile), 13 * scale)
        draw:AddRect(point(x + 3, y + 9), point(x + 60, y + 35), enabled and ink.violet or ink.border, 13 * scale)
        draw:AddCircleFilled(point(x + (enabled and 47 or 16), y + 22), 8 * scale,
            enabled and ink.ice or ink.muted, 28)
        if hovered then imgui.SetTooltip(tr(enabled and "active" or "inactive")) end
        return clicked
    end

    local function addClanAd(draft, text, enabled)
        local id = draft.nextId
        draft[#draft + 1] = { id = id, text = imgui.ImBuffer(text, 257), enabled = enabled }
        draft.nextId = id + 1
        return id
    end

    local function openPanel(panel)
        automation.panel, automation.formError, automation.adSavedUntil = panel, nil, nil
        if panel == "cvr" then
            automation.draft = { delay = imgui.ImInt(preferences.cvr.delay) }
            for _, field in ipairs(cvrFields) do
                automation.draft[field[1]] = imgui.ImBuffer(automation.savedText(preferences.cvr[field[1]]), 120)
            end
        elseif panel == "ads" then
            local draft = { nextId = 1 }
            for _, ad in ipairs(automation.customClanAds()) do addClanAd(draft, ad.text, ad.enabled) end
            automation.draft = draft
        else
            automation.draft = {}
            for index = 1, 10 do
                local config = preferences.custom
                automation.draft[index] = {
                    enabled = config["active" .. index] == true,
                    alias = imgui.ImBuffer(automation.savedText(config["alias" .. index]), 32),
                    text = imgui.ImBuffer(automation.savedText(config["text" .. index]), 129)
                }
            end
        end
    end

    local function closePanel()
        automation.panel, automation.draft, automation.formError, automation.adSavedUntil = nil, nil, nil, nil
    end

    local function savePanel()
        local draft = automation.draft
        if automation.panel == "cvr" then
            local cvr = { delay = math.max(0, draft.delay.v) }
            for _, field in ipairs(cvrFields) do
                local key = field[1]
                cvr[key] = "text:" .. automation.cleanText(draft[key].v)
            end
            if changeSetting(preferences, "cvr", cvr) then closePanel() end
            return
        end
        if automation.panel == "ads" then
            automation.adSavedUntil = nil
            local ads, count = {}, 0
            for index, row in ipairs(draft) do
                local text = automation.cleanText(row.text.v)
                if text ~= "" then
                    if not automation.clanAdText(text) then
                        automation.formError = tr("clanAdInvalid", index)
                        return
                    end
                    count = count + 1
                    ads["text" .. count], ads["active" .. count] = "text:" .. text, row.enabled
                end
            end
            automation.formError = nil
            if changeSetting(preferences, "clanAds", ads) then
                automation.adSavedUntil = getGameTimer() + 2800
            end
            return
        end

        local custom, used = {}, {}
        for index, row in ipairs(draft) do
            local raw = automation.cleanText(row.alias.v)
            local alias, message = automation.alias(raw), automation.cleanText(row.text.v)
            if (raw ~= "" and not alias) or (row.enabled and (not alias or message == "")) then
                automation.formError = tr("customBadRow", index)
                return
            end
            if alias and (automation.isReserved(alias) or used[alias]) then
                automation.formError = tr("customDuplicate", alias)
                return
            end
            if alias then used[alias] = true end
            custom["active" .. index] = row.enabled
            custom["alias" .. index] = "text:" .. (alias or "")
            custom["text" .. index] = "text:" .. message
        end
        automation.formError = nil
        if changeSetting(preferences, "custom", custom) then
            automation.reloadCustom()
            closePanel()
        end
    end

    local function inputAt(point, scale, x, y, width, label, buffer, number)
        imgui.SetCursorScreenPos(point(x, y))
        imgui.PushItemWidth(width * scale)
        beginFont(bodyFont, math.max(12, 17 * scale))
        if number then imgui.InputInt(label, buffer) else imgui.InputText(label, buffer) end
        endFont(bodyFont)
        imgui.PopItemWidth()
    end

    local function drawFields(point, scale)
        local draft = automation.draft
        drawLabel(point(37, 123), titleFont, 43 * scale, palette.text, tr("cvrSettings"))
        drawLabel(point(37, 174), bodyFont, math.max(12, 17 * scale), palette.muted, tr("cvrToken"))
        for index, field in ipairs(cvrFields) do
            local y = 216 + (index - 1) * 79
            drawLabel(point(37, y), bodyFont, math.max(12, 16 * scale), palette.text, tr(field[2]))
            inputAt(point, scale, 37, y + 26, 718, "##cvrField" .. field[1], draft[field[1]])
        end
        drawLabel(point(808, 216), bodyFont, math.max(12, 16 * scale), palette.text, tr("cvrDelay"))
        inputAt(point, scale, 808, 242, 170, "##cvrDelay", draft.delay, true)
    end

    local function drawCustomFields(point, scale)
        drawLabel(point(37, 123), titleFont, 43 * scale, palette.text, tr("customCommands"))
        drawLabel(point(37, 174), bodyFont, math.max(12, 17 * scale), palette.muted, tr("customCommandsHelp"))
        drawLabel(point(58, 214), bodyFont, math.max(11, 15 * scale), palette.ice, tr("status"))
        drawLabel(point(132, 214), bodyFont, math.max(11, 15 * scale), palette.ice, tr("customAlias"))
        drawLabel(point(338, 214), bodyFont, math.max(11, 15 * scale), palette.ice, tr("customText"))
        imgui.SetCursorScreenPos(point(37, 240))
        imgui.PushStyleColor(imgui.Col.ChildWindowBg, palette.cover)
        if imgui.BeginChild("##customCommandRows", imgui.ImVec2(1026 * scale, 260 * scale), true) then
            local origin, draw = imgui.GetCursorScreenPos(), imgui.GetWindowDrawList()
            local function rowPoint(x, y)
                return imgui.ImVec2(origin.x + x * scale, origin.y + y * scale)
            end
            for index, row in ipairs(automation.draft) do
                local y = (index - 1) * 43
                if switchAt(draw, rowPoint, scale, 14, y, "customRow" .. index, row.enabled) then
                    row.enabled = not row.enabled
                end
                inputAt(rowPoint, scale, 94, y + 9, 185, "##alias" .. index, row.alias)
                inputAt(rowPoint, scale, 300, y + 9, 674, "##text" .. index, row.text)
                draw:AddLine(rowPoint(15, y + 43), rowPoint(978, y + 43), ink.line, scale)
            end
            imgui.SetCursorScreenPos(rowPoint(1, 432))
            imgui.Dummy(imgui.ImVec2(1, 1))
        end
        imgui.EndChild()
        imgui.PopStyleColor()
    end

    local function drawClanAdFields(draw, point, scale)
        local draft = automation.draft
        drawLabel(point(37, 123), titleFont, 43 * scale, palette.text, tr("clanAds"))
        drawLabel(point(37, 174), bodyFont, math.max(12, 17 * scale), palette.muted, tr("clanAdsHelp"))
        drawLabel(point(37, 213), titleFont, math.max(13, 21 * scale), palette.text, tr("clanAdPresets"))
        drawLabel(point(529, 213), titleFont, math.max(13, 21 * scale), palette.text, tr("clanAdPersonal"))
        if buttonAt(point, 1008, 200, 55, 39, scale, "+###clanAdAdd", true) then
            draft.focusId = addClanAd(draft, "", true)
        end
        if imgui.IsItemHovered() then imgui.SetTooltip(tr("clanAdAdd")) end

        for index, key in ipairs(automation.adPresets) do
            local y = 244 + (index - 1) * 70
            draw:AddRectFilled(point(37, y), point(503, y + 62), ink.rail, 5 * scale)
            local text = point(52, y + 9)
            imgui.SetCursorScreenPos(text)
            imgui.PushTextWrapPos(imgui.GetCursorPosX() + 436 * scale)
            drawLabel(text, bodyFont, math.max(12, 17 * scale), palette.text, tr(key))
            imgui.PopTextWrapPos()
        end

        imgui.SetCursorScreenPos(point(529, 244))
        imgui.PushStyleColor(imgui.Col.ChildWindowBg, palette.cover)
        if imgui.BeginChild("##clanAdRows", imgui.ImVec2(534 * scale, 256 * scale), true) then
            local origin, listDraw = imgui.GetCursorScreenPos(), imgui.GetWindowDrawList()
            local function rowPoint(x, y)
                return imgui.ImVec2(origin.x + x * scale, origin.y + y * scale)
            end
            if #draft == 0 then
                drawLabel(rowPoint(15, 14), bodyFont, math.max(12, 16 * scale), palette.muted, tr("clanAdEmpty"))
            end
            local removeAt
            for index, row in ipairs(draft) do
                local y, id = (index - 1) * 51, row.id
                if switchAt(listDraw, rowPoint, scale, 10, y + 2, "clanAd" .. id, row.enabled) then
                    row.enabled = not row.enabled
                end
                local focused = draft.focusId == id
                if focused then imgui.SetKeyboardFocusHere() end
                inputAt(rowPoint, scale, 84, y + 11, 322, "##clanAdText" .. id, row.text)
                if focused then
                    imgui.SetScrollHere(1)
                    draft.focusId = nil
                end
                if buttonAt(rowPoint, 418, y + 5, 86, 39, scale,
                        tr("clanAdRemove") .. "###clanAdRemove" .. id, false) then
                    removeAt = index
                end
                listDraw:AddLine(rowPoint(10, y + 50), rowPoint(504, y + 50), ink.line, scale)
            end
            if removeAt then table.remove(draft, removeAt) end
        end
        imgui.EndChild()
        imgui.PopStyleColor()
    end

    local controlsByColumn = {
        { "startStop", "autoEngine", "autoRepair", "autoRefill", "autoStationRefuel", "autoServiceEntry" },
        { "cvr", "customCommands", "clanAds" }
    }
    local panelsByControl = { cvr = "cvr", customCommands = "custom", clanAds = "ads" }

    function automation.drawMain(draw, point, scale)
        if automation.panel then
            imgui.PushStyleColor(imgui.Col.FrameBg, palette.tile)
            imgui.PushStyleColor(imgui.Col.FrameBgHovered, palette.hover)
            imgui.PushStyleColor(imgui.Col.FrameBgActive, palette.selected)
            imgui.PushStyleColor(imgui.Col.Button, palette.tile)
            imgui.PushStyleColor(imgui.Col.ButtonHovered, palette.hover)
            imgui.PushStyleColor(imgui.Col.ButtonActive, palette.pressed)
            if automation.panel == "cvr" then
                drawFields(point, scale)
            elseif automation.panel == "ads" then
                drawClanAdFields(draw, point, scale)
            else
                drawCustomFields(point, scale)
            end
            imgui.PopStyleColor(6)
            if buttonAt(point, 769, 523, 140, 42, scale, tr("cancel") .. "###automationCancel", false) then
                closePanel()
            elseif buttonAt(point, 924, 523, 139, 42, scale, tr("save") .. "###automationSave", true) then
                savePanel()
            end
            local errorText = automation.formError or (settingsError and tr("saveError"))
            if errorText then
                drawLabel(point(37, 538), bodyFont, math.max(12, 16 * scale), palette.gold, errorText, 715 * scale)
            end
            if automation.panel == "ads" and automation.adSavedUntil and getGameTimer() < automation.adSavedUntil then
                draw:AddRectFilled(point(775, 123), point(1063, 165), ink.tile, 6 * scale)
                draw:AddRect(point(775, 123), point(1063, 165), ink.border, 6 * scale)
                draw:AddCircleFilled(point(795, 144), 4 * scale, ink.online, 20)
                drawLabel(point(810, 133), bodyFont, math.max(12, 17 * scale), palette.text, tr("clanAdSaved"), 234 * scale)
            end
            return
        end

        drawLabel(point(37, 123), titleFont, 43 * scale, palette.text, tr("automations"))
        drawLabel(point(37, 185), titleFont, math.max(13, 21 * scale), palette.text, tr("vehicleAutomation"))
        drawLabel(point(561, 185), titleFont, math.max(13, 21 * scale), palette.text, tr("chatAutomation"))
        for column, list in ipairs(controlsByColumn) do
            local left = column == 1 and 37 or 561
            local right = left + 502
            local vehicleColumn = column == 1
            local rowHeight = vehicleColumn and 56 or 70
            for index, key in ipairs(list) do
                local y = 217 + (index - 1) * (vehicleColumn and 61 or 83)
                draw:AddRectFilled(point(left, y), point(right, y + rowHeight), ink.rail, 5 * scale)
                draw:AddLine(point(left, y + rowHeight), point(right, y + rowHeight), ink.line, scale)
                drawLabel(point(left + 17, y + (vehicleColumn and 7 or 11)), titleFont,
                    math.max(13, 22 * scale), palette.text, tr(key))
                local panel = panelsByControl[key]
                drawLabel(point(left + 17, y + (vehicleColumn and 33 or 40)), bodyFont, math.max(11, 15 * scale), palette.muted,
                    tr(key .. "Help"), (panel and 292 or 394) * scale)
                if panel then
                    if buttonAt(point, right - 181, y + 15, 99, 40, scale, tr("settings") .. "###" .. panel, false) then
                        openPanel(panel)
                    end
                    draw:AddRect(point(right - 181, y + 15), point(right - 82, y + 55), ink.border, 4 * scale)
                end
                if switchAt(draw, point, scale, right - 70, y + (vehicleColumn and 9 or 13), key, controls[key]) then
                    changeSetting(controls, key, not controls[key])
                    if key == "cvr" and not controls.cvr then automation.countdown = nil end
                end
            end
        end
        local seconds = automation.cvrSeconds()
        if seconds then
            drawLabel(point(561, 483), titleFont, math.max(12, 18 * scale), palette.ice, tr("cvrRunning", seconds))
        end
        if settingsError then
            drawLabel(point(37, 588), bodyFont, math.max(12, 16 * scale), palette.gold, tr("saveError"))
        end
    end

    function automation.drawPrompt(screenWidth, screenHeight)
        local prompt = automation.prompt
        local repair = prompt.kind == "repair"
        local scale = math.min(1, (screenWidth - 24) / 470)
        local width, height = 470, 148
        imgui.SetNextWindowPos(imgui.ImVec2((screenWidth - width * scale) / 2, (screenHeight - height * scale) / 2),
            imgui.Cond.Always)
        imgui.SetNextWindowSize(imgui.ImVec2(width * scale, height * scale), imgui.Cond.Always)
        imgui.PushStyleColor(imgui.Col.WindowBg, palette.shell)
        if imgui.Begin("##LuxuryVehicleConfirmation", nil, fixedWindowFlags) then
            local position, draw = imgui.GetWindowPos(), imgui.GetWindowDrawList()
            local function point(x, y) return imgui.ImVec2(position.x + x * scale, position.y + y * scale) end
            draw:AddLine(point(14, 1), point(112, 1), ink.violet, 2 * scale)
            drawLabel(point(24, 17), titleFont, 27 * scale, palette.text, tr(repair and "autoRepair" or "autoRefill"))
            local message = repair and tr("repairConfirm") or tr("refillConfirm", prompt.fuel)
            drawLabel(point(24, 54), bodyFont, math.max(12, 17 * scale), palette.muted, message, 422 * scale)
            if buttonAt(point, 168, 90, 133, 40, scale, tr("cancel") .. "###vehicleCancel", false) then
                automation.prompt = nil
                updateImguiProcess()
            elseif buttonAt(point, 313, 90, 133, 40, scale, tr(repair and "confirmRepair" or "confirmRefill") ..
                    "###vehicleConfirm", true) then
                automation.confirmPrompt()
                updateImguiProcess()
            end
        end
        imgui.End()
        imgui.PopStyleColor()
    end
end

local function drawShortcutRow(draw, point, scale, left, right, top, index)
    local y = top + (index - 1) * 61
    draw:AddRectFilled(point(left, y), point(right, y + 55), index % 2 == 1 and ink.rail or ink.cover, 4 * scale)
    draw:AddLine(point(left, y + 55), point(right, y + 55), ink.line, scale)
    return y
end

local function drawShortcutState(draw, point, scale, alias, right, y)
    local enabled = shortcutStates[alias]
    if drawToggle(draw, point, scale, alias, enabled, tr(enabled and "activeShortcut" or "inactiveShortcut"),
            right - 110, y + 5, 98) then
        changeSetting(shortcutStates, alias, not enabled)
    end
end

local function drawShortcuts(draw, point, scale)
    local left, aliasRight, actionsLeft, right = 37, 539, 561, 1063
    drawLabel(point(left, 123), titleFont, 43 * scale, palette.text, tr("shortcutTitle"))
    drawLabel(point(left, 173), bodyFont, math.max(12, 17 * scale), palette.muted, tr("shortcutHelp"))
    drawLabel(point(left, 213), titleFont, math.max(13, 21 * scale), palette.text, tr("shortcutAliases"))
    drawLabel(point(actionsLeft, 213), titleFont, math.max(13, 21 * scale), palette.text, tr("clanCommands"))
    drawLabel(point(right - 251, 220), bodyFont, math.max(11, 14 * scale), palette.ice, tr("destination"))
    draw:AddLine(point(550, 213), point(550, 545), ink.line, scale)

    imgui.SetCursorScreenPos(point(left, 246))
    imgui.PushStyleColor(imgui.Col.ChildWindowBg, palette.shell)
    if imgui.BeginChild("##LuxuryShortcutAliases", imgui.ImVec2((aliasRight - left) * scale, 302 * scale), false) then
        local origin, listDraw = imgui.GetCursorScreenPos(), imgui.GetWindowDrawList()
        local rowWidth = aliasRight - left - 24
        local textWidth = (rowWidth - 224) * scale
        local function rowPoint(x, y)
            return imgui.ImVec2(origin.x + x * scale, origin.y + y * scale)
        end
        for index, shortcut in ipairs(shortcuts) do
            local y = drawShortcutRow(listDraw, rowPoint, scale, 0, rowWidth, 0, index)
            local command = shortcut.command .. (shortcut.amount and " " .. tr("shortcutAmount") or "")
            listDraw:AddRectFilled(rowPoint(12, y + 12), rowPoint(87, y + 43), ink.tile, 4 * scale)
            drawLabel(rowPoint(22, y + 15), titleFont, math.max(12, 20 * scale), palette.white,
                "/" .. shortcut.alias, 61 * scale)
            drawLabel(rowPoint(102, y + 7), titleFont, math.max(12, 19 * scale), palette.text, command, textWidth)
            drawLabel(rowPoint(102, y + 30), bodyFont, math.max(11, 15 * scale), palette.muted,
                tr(shortcut.alias), textWidth)
            drawShortcutState(listDraw, rowPoint, scale, shortcut.alias, rowWidth, y)
        end
        imgui.SetCursorScreenPos(rowPoint(0, #shortcuts * 61 - 6))
        imgui.Dummy(imgui.ImVec2(1, 1))
    end
    imgui.EndChild()
    imgui.PopStyleColor()

    for index, command in ipairs(clanCommands) do
        local y = drawShortcutRow(draw, point, scale, actionsLeft, right, 246, index)
        drawLabel(point(actionsLeft + 16, y + 7), titleFont, math.max(12, 20 * scale), palette.white, command.usage)
        drawLabel(point(actionsLeft + 16, y + 30), bodyFont, math.max(11, 15 * scale), palette.muted,
            tr(command.description), 221 * scale)
        drawLabel(point(right - 251, y + 15), titleFont, math.max(12, 18 * scale), palette.ice,
            command.destination, 128 * scale)
        drawShortcutState(draw, point, scale, command.alias, right, y)
    end
    if settingsError then
        drawLabel(point(left, 558), bodyFont, math.max(12, 15 * scale), palette.gold,
            tr("saveError"))
    end
end

local function rulesLanguage(document, preference)
    local other = preference == "en" and "ro" or "en"
    if document.languages[preference] or not document.languages[other] then return preference end
    return other
end

local function layoutRuleBlock(block, layout, scale)
    local font = bodyFont or imgui.GetFont()
    local bold = titleFont or font
    local size = math.max(14, (block.heading and (block.heading == 1 and 32 or 25) or 20) * scale)
    local indent = block.prefix and 12 * scale or 0
    local row, x, word, wordWidth, space = {}, indent, {}, 0, false
    local links, previousLink = {}, nil
    local spaceWidth = font:CalcTextSizeA(size, 1e9, 0, " ").x
    local function nextLine()
        if #row > 0 then
            layout.rows[#layout.rows + 1] = { y = layout.height, size = size, parts = row, links = links }
        end
        layout.height = layout.height + size * 1.33
        row, x = {}, indent
        links, previousLink = {}, nil
    end
    local function addPart(text, typeface, tint, width, link)
        row[#row + 1] = { x = x, text = text, font = typeface, tint = tint }
        if link then
            if link ~= previousLink then links[#links + 1] = { url = link.url, left = x } end
            links[#links].right = x + width
        end
        previousLink = link
        x = x + width
    end
    local function addWord()
        if #word == 0 then return end
        local gap = #row > 0 and space and spaceWidth or 0
        if #row > 0 and x + gap + wordWidth > layout.width then nextLine(); gap = 0 end
        x = x + gap
        for _, part in ipairs(word) do
            if part.width <= layout.width - x then
                addPart(part.text, part.font, part.tint, part.width, part.link)
            else
                local chunk, chunkWidth = {}, 0
                for glyph in part.text:gmatch("[\1-\127\194-\244][\128-\191]*") do
                    local width = part.font:CalcTextSizeA(size, 1e9, 0, glyph).x
                    if x + chunkWidth + width > layout.width and (#row > 0 or #chunk > 0) then
                        if #chunk > 0 then addPart(table.concat(chunk), part.font, part.tint, chunkWidth, part.link) end
                        nextLine()
                        chunk, chunkWidth = {}, 0
                    end
                    chunk[#chunk + 1], chunkWidth = glyph, chunkWidth + width
                end
                if #chunk > 0 then addPart(table.concat(chunk), part.font, part.tint, chunkWidth, part.link) end
            end
        end
        word, wordWidth, space = {}, 0, false
    end
    if block.prefix then
        addPart(block.prefix, font, ink.white, font:CalcTextSizeA(size, 1e9, 0, block.prefix).x)
    end
    for _, span in ipairs(block.spans) do
        local typeface = (span.bold or block.heading) and bold or font
        local tint = span.tint or ink.text
        local cursor = 1
        while cursor <= #span.text do
            local separator = span.text:find("[ \n]", cursor)
            local text = span.text:sub(cursor, separator and separator - 1 or -1)
            if text ~= "" then
                local width = typeface:CalcTextSizeA(size, 1e9, 0, text).x
                word[#word + 1] = { text = text, font = typeface, tint = tint, width = width, link = span.link }
                wordWidth = wordWidth + width
            end
            if not separator then break end
            addWord()
            if span.text:sub(separator, separator) == "\n" then
                nextLine()
                space = false
            else
                space = true
            end
            cursor = separator + 1
        end
    end
    addWord()
    if #row > 0 then nextLine() end
    layout.height = layout.height + (block.prefix and 5 or 12) * scale
end

local function drawRuleLinks(draw, row, origin, index)
    local y = origin.y + row.y
    for part, link in ipairs(row.links) do
        local x = origin.x + link.left
        local width = link.right - link.left
        imgui.SetCursorScreenPos(imgui.ImVec2(x, y))
        local clicked = imgui.InvisibleButton("##RulesLink:" .. index .. ":" .. part .. ":" .. link.url,
            imgui.ImVec2(width, row.size + 2))
        local hovered = imgui.IsItemHovered()
        local underline = y + row.size + 1
        draw:AddLine(imgui.ImVec2(x, underline), imgui.ImVec2(x + width, underline),
            hovered and ink.text or ink.ice)
        if hovered then imgui.SetTooltip(tr("discordOpen")) end
        if clicked then
            local ok, opened = pcall(openWebLink, link.url)
            rules.linkError = not ok or not opened
        end
    end
end

local function drawRulesDocument(document, language, scale)
    local width = imgui.GetWindowContentRegionWidth()
    local layout = rules.layout
    if not layout or layout.language ~= language or layout.width ~= width or layout.scale ~= scale then
        layout = { rows = {}, height = 0, width = math.max(1, width), language = language, scale = scale }
        for _, block in ipairs(document.blocks) do
            if not block.lang or block.lang == language then layoutRuleBlock(block, layout, scale) end
        end
        rules.layout = layout
        imgui.SetScrollY(0)
    end
    local origin, draw = imgui.GetCursorScreenPos(), imgui.GetWindowDrawList()
    local top = imgui.GetWindowPos().y
    local bottom = top + imgui.GetWindowHeight()
    local activeFont, activeSize
    for index, row in ipairs(layout.rows) do
        local y = origin.y + row.y
        if y > bottom then break end
        if y + row.size >= top then
            for _, part in ipairs(row.parts) do
                if part.font ~= activeFont or row.size ~= activeSize then
                    if activeFont then endFont(activeFont) end
                    activeFont, activeSize = part.font, row.size
                    beginFont(activeFont, activeSize)
                end
                draw:AddText(imgui.ImVec2(origin.x + part.x, y), part.tint, part.text)
            end
            drawRuleLinks(draw, row, origin, index)
        end
    end
    if activeFont then endFont(activeFont) end
    imgui.SetCursorScreenPos(origin)
    imgui.Dummy(imgui.ImVec2(1, math.max(1, layout.height)))
end

local function drawRules(draw, point, scale)
    if not rules.document and not rules.request and not rules.error then requestRules() end
    local left, top, right, bottom = 37, 208, 1063, 568
    drawLabel(point(left, 123), titleFont, 43 * scale, palette.text, tr("rules"))
    if not rules.request and buttonAt(point, right - 145, 129, 145, 42, scale, tr("refresh"), false) then
        requestRules()
    end
    local document = rules.document
    local preference = preferences.display.language
    local language = document and rulesLanguage(document, preference)
    local status
    if rules.request then
        status = "rulesLoading"
    elseif rules.linkError then
        status = "discordError"
    elseif rules.error then
        status = document and "rulesCached" or "rulesError"
    elseif language and language ~= preference then
        status = "rulesFallback"
    end
    if status then
        drawLabel(point(left, 174), bodyFont, math.max(12, 17 * scale),
            (rules.error or rules.linkError) and palette.gold or palette.muted, tr(status))
    end

    draw:AddRect(point(left, top), point(right, bottom), ink.border, 4 * scale)
    draw:AddLine(point(left + 1, top), point(left + 74, top), ink.violet, 1.5 * scale)
    imgui.SetCursorScreenPos(point(left + 1, top + 1))
    imgui.PushStyleVar(imgui.StyleVar.WindowPadding, imgui.ImVec2(22 * scale, 19 * scale))
    imgui.PushStyleColor(imgui.Col.ChildWindowBg, palette.rail)
    if imgui.BeginChild("##ClanRulesDocument", imgui.ImVec2((right - left - 2) * scale, (bottom - top - 2) * scale),
            true) then
        if document and #document.blocks > 0 then
            drawRulesDocument(document, language, scale)
        elseif document then
            drawLabel(imgui.GetCursorScreenPos(), bodyFont, math.max(12, 18 * scale), palette.muted, tr("rulesEmpty"))
        end
    end
    imgui.EndChild()
    imgui.PopStyleColor()
    imgui.PopStyleVar()
end

local function cutPath(draw, point, width, height)
    draw:PathLineTo(point(18, 1))
    draw:PathLineTo(point(width - 17, 1))
    draw:PathLineTo(point(width - 1, 17))
    draw:PathLineTo(point(width - 1, height - 20))
    draw:PathLineTo(point(width - 20, height - 1))
    draw:PathLineTo(point(18, height - 1))
    draw:PathLineTo(point(1, height - 17))
    draw:PathLineTo(point(1, 18))
end

local function drawHudShell(draw, point, scale, width, height)
    cutPath(draw, point, width, height)
    draw:PathFillConvex(ink.hudSurface)
    draw:AddRectFilledMultiColor(point(18, 3), point(width - 18, 44),
        ink.gaugeGlow, rgba(66, 81, 119, 39), ink.clear, ink.clear)
    cutPath(draw, point, width, height)
    draw:PathStroke(ink.border, true, 1.3 * scale)
    draw:AddLine(point(2, 18), point(19, 1), ink.violet, 2 * scale)
    draw:AddLine(point(19, 1), point(95, 1), ink.violet, 2 * scale)
    draw:AddLine(point(width - 43, height - 1), point(width - 20, height - 1), ink.ice, 2 * scale)
    draw:AddLine(point(width - 20, height - 1), point(width - 1, height - 20), ink.ice, 2 * scale)
end

function quickMap.loadTexture()
    if quickMap.textureChecked then return end
    quickMap.textureChecked, quickMap.preload = true, nil
    local ok, texture = pcall(loadTexture, getWorkingDirectory() .. "\\resource\\TeamOfLuxury\\QuickMap.png")
    if ok then quickMap.texture = texture end
end

function quickMap.draw(screenWidth, screenHeight)
    local scale = gameHud.screenScale(screenWidth, screenHeight)
    gameHud.drawWindow("##LuxuryQuickMap", 0, 0, screenWidth, screenHeight, 1, function(draw, point)
        if not quickMap.texture then
            drawCenteredLabel(point, screenWidth / 2, screenHeight / 2, bodyFont, 17 * scale,
                palette.white, tr("quickMapMissing"))
            return
        end

        local size = math.min(screenWidth, screenHeight) - 26 * scale
        local left, top = (screenWidth - size) / 2, (screenHeight - size) / 2
        local topLeft, bottomRight = point(left, top), point(left + size, top + size)
        local function mapPoint(x, y)
            return point(left + (x + 3000) / 6000 * size, top + (3000 - y) / 6000 * size)
        end
        draw:AddImage(quickMap.texture, topLeft, bottomRight)
        draw:AddRect(topLeft, bottomRight, ink.border)
        draw:AddLine(topLeft, point(left + 86 * scale, top), ink.violet, 2 * scale)
        draw:AddLine(point(left + size - 86 * scale, top + size), bottomRight, ink.ice, 2 * scale)

        draw:PushClipRect(topLeft, bottomRight, true)
        local checkpoint = quickMap.checkpoints[quickMap.activeCheckpoint]
        if checkpoint then
            local marker = mapPoint(checkpoint.x, checkpoint.y)
            draw:AddCircleFilled(marker, 8 * scale, ink.shell, 16)
            draw:AddCircle(marker, 6 * scale, ink.gold, 16, 2 * scale)
        end
        if quickMap.x then
            local marker = mapPoint(quickMap.x, quickMap.y)
            draw:AddCircleFilled(marker, 7 * scale, ink.shell, 16)
            draw:AddCircleFilled(marker, 4 * scale, ink.ice, 12)
        end
        draw:PopClipRect()
    end)
end

local function gaugePoint(point, angle, radius)
    return point(DIAL_X + math.cos(angle) * radius, DIAL_Y + math.sin(angle) * radius)
end

function gauge.drawArc(draw, center, point, scale, radius, last, thickness, shade)
    if last <= gauge.first then return end
    local steps = math.ceil((last - gauge.first) / 0.085)
    if draw.PathArcTo then
        draw:PathArcTo(center, radius * scale, gauge.first, last, steps)
    else
        for i = 0, steps do
            draw:PathLineTo(gaugePoint(point, gauge.first + (last - gauge.first) * i / steps, radius))
        end
    end
    draw:PathStroke(shade, false, thickness * scale)
end

for i = 0, 16 do
    local angle = gauge.first + (gauge.last - gauge.first) * i / 16
    local inner = DIAL_RADIUS - (i % 4 == 0 and 17 or 12)
    local outer = DIAL_RADIUS - 7
    local x, y = math.cos(angle), math.sin(angle)
    gauge.ticks[i + 1] = { DIAL_X + x * inner, DIAL_Y + y * inner, DIAL_X + x * outer, DIAL_Y + y * outer,
        i % 4 == 0 and 1.6 or 1 }
end

local function drawVehicleGauge(draw, point, scale, speed, preview)
    if not preview then
        if preferences.display.motion then
            animation.speed = animation.speed + (speed - animation.speed) * (1 - math.exp(-deltaTime() * 12))
        else
            animation.speed = speed
        end
    end
    local meter = preview and speed or animation.speed
    local finish = gauge.first + (gauge.last - gauge.first) * math.min(meter / 220, 1)
    local shade = speed >= 150 and ink.gaugeHigh or (speed >= 110 and ink.gold or ink.violet)
    local center = point(DIAL_X, DIAL_Y)
    gauge.drawArc(draw, center, point, scale, DIAL_RADIUS, gauge.last, 16, ink.gaugeDepth)
    gauge.drawArc(draw, center, point, scale, DIAL_RADIUS, gauge.last, 8, ink.gaugeTrack)
    gauge.drawArc(draw, center, point, scale, DIAL_RADIUS, finish, 15, ink.gaugeGlow)
    gauge.drawArc(draw, center, point, scale, DIAL_RADIUS, finish, 8, shade)
    gauge.drawArc(draw, center, point, scale, DIAL_RADIUS + 8, gauge.last, 1, ink.gaugeTicks)
    if finish > gauge.first then
        draw:AddCircleFilled(gaugePoint(point, finish, DIAL_RADIUS), 4.3 * scale, ink.ice, 14)
    end

    for _, tick in ipairs(gauge.ticks) do
        draw:AddLine(point(tick[1], tick[2]), point(tick[3], tick[4]), ink.gaugeTicks, tick[5] * scale)
    end
    drawCenteredLabel(point, DIAL_X, DIAL_Y - 44, titleFont, 68 * scale, palette.text, tostring(speed))
    drawCenteredLabel(point, DIAL_X, DIAL_Y + 22, bodyFont, math.max(11, 15 * scale), palette.ice, "km/h")
end

local function hudNumber(value)
    local separator = preferences.display.language == "en" and "," or "."
    local digits = tostring(math.abs(value)):reverse():gsub("(%d%d%d)", "%1" .. separator):reverse()
    return (value < 0 and "-" or "") .. digits:gsub("^[.,]", "")
end

local function weeklyXpDisplay()
    return clanHud.weeklyXp ~= nil and hudNumber(clanHud.weeklyXp) or "—"
end

local function drawClanGaugeReadouts(draw, point, scale)
    local online = clanHud.online
    local status = online == nil and "muted" or (online > 0 and "online" or "offline")
    local labelSize, valueSize = math.max(12, 16 * scale), math.max(15, 24 * scale)
    local left, right = 70, VEHICLE_HUD_WIDTH - 70
    local dot = point(left - 24, DIAL_Y + 2)
    if online ~= nil and preferences.display.motion then
        local pulse = (1 - math.cos((getGameTimer() % 1900) * (2 * math.pi / 1900))) / 2
        local tint = palette[status]
        local glow = rgba(255 * tint.x, 255 * tint.y, 255 * tint.z, 20 + 15 * pulse)
        draw:AddCircleFilled(dot, (5 + 2.5 * pulse) * scale, glow, 16)
    end
    draw:AddCircleFilled(dot, 3.5 * scale, ink[status], 16)
    drawCenteredLabel(point, left, DIAL_Y - 30, titleFont, labelSize, palette.white, tr("clanOnline"), 122 * scale)
    drawCenteredLabel(point, left + 10, DIAL_Y - 11, titleFont, valueSize, palette.text,
        tostring(online or "—"), 58 * scale)
    drawCenteredLabel(point, right, DIAL_Y - 30, titleFont, labelSize, palette.white, tr("weeklyXp"), 122 * scale)
    drawCenteredLabel(point, right, DIAL_Y - 11, titleFont, valueSize, palette.ice, weeklyXpDisplay(), 101 * scale)
end

local function vehicleReadout(field)
    local value = vehicleReadouts[field] and vehicleReadouts[field].value
    if field == "lock" and value then return tr(value) end
    return value or "-"
end

local function drawVehicleStats(draw, point, scale, vehicle)
    local left, top, right = 17, 201, VEHICLE_HUD_WIDTH - 17
    local cellWidth = (right - left) / 4
    local cells = {
        { "health", vehicle and tostring(math.floor(getCarHealth(vehicle))) or "-" },
        { "fuel", vehicle and vehicleReadout("fuel") or "-" },
        { "mileage", vehicle and vehicleReadout("mileage") or "-" },
        { "status", vehicle and vehicleReadout("lock") or "-" }
    }
    draw:AddRectFilledMultiColor(point(left, top), point(right, top + 44),
        ink.tile, ink.rail, ink.cover, ink.rail)
    draw:AddLine(point(left, top), point(right, top), ink.border, scale)
    for i, cell in ipairs(cells) do
        local x = left + (i - 1) * cellWidth
        if i > 1 then draw:AddLine(point(x, top + 6), point(x, top + 38), ink.border) end
        drawLabel(point(x + 8, top + 4), bodyFont, math.max(10, 13 * scale), palette.muted,
            tr(cell[1]), (cellWidth - 16) * scale)
        drawLabel(point(x + 8, top + 19), titleFont, math.max(11, 19 * scale), palette.text,
            cell[2], (cellWidth - 16) * scale)
    end
end

function gameHud.drawWindow(title, x, y, width, height, scale, content)
    imgui.SetNextWindowPos(imgui.ImVec2(x, y), imgui.Cond.Always)
    imgui.SetNextWindowSize(imgui.ImVec2(width * scale, height * scale), imgui.Cond.Always)
    imgui.PushStyleColor(imgui.Col.WindowBg, palette.clear)
    imgui.PushStyleVar(imgui.StyleVar.WindowPadding, imgui.ImVec2(0, 0))
    local flags = fixedWindowFlags + windowFlags.NoInputs + windowFlags.NoFocusOnAppearing
        + windowFlags.NoBringToFrontOnFocus
    if imgui.Begin(title, nil, flags) then
        local origin, draw = imgui.GetWindowPos(), imgui.GetWindowDrawList()
        local function point(px, py)
            return imgui.ImVec2(origin.x + px * scale, origin.y + py * scale)
        end
        content(draw, point, scale, width, height)
    end
    imgui.End()
    imgui.PopStyleVar()
    imgui.PopStyleColor()
end

function gameHud.drawPlayer(draw, point, scale, width, height)
    local stats = gameHud.stats
    drawHudShell(draw, point, scale, width, height)
    drawEmblem(draw, point, 21, 17, 33 / EMBLEM_WIDTH)
    local small, large = math.max(12, 16 * scale), math.max(16, 24 * scale)
    local function drawBalance(x, label, amount)
        drawLabel(point(x, 12), titleFont, small, palette.white, tr(label), 123 * scale)
        drawLabel(point(x, 30), titleFont, large, palette.ice, amount ~= nil and "$" .. hudNumber(amount) or "—", 135 * scale)
    end
    drawBalance(66, "playerMoney", stats.money)
    draw:AddLine(point(210, 14), point(210, 52), ink.border, scale)
    drawBalance(223, "playerBank", gameHud.bankBalance)
    draw:AddLine(point(20, 63), point(width - 20, 63), ink.border, scale)

    local function drawVital(y, label, value, shade)
        local left, right = 111, width - 63
        drawLabel(point(22, y - 4), titleFont, small, palette.white, tr(label), 81 * scale)
        draw:AddRectFilled(point(left, y + 2), point(right, y + 11), ink.rail, 3 * scale)
        if value > 0 then
            draw:AddRectFilled(point(left, y + 2), point(left + (right - left) * math.min(value / 100, 1), y + 11),
                shade, 3 * scale)
        end
        drawCenteredLabel(point, width - 36, y - 4, titleFont, small, palette.white,
            tostring(value), 36 * scale)
    end
    drawVital(77, "playerHealth", stats.health, ink.violet)
    drawVital(101, "playerArmour", stats.armour, ink.ice)

    draw:AddLine(point(20, 123), point(width - 20, 123), ink.border, scale)
    if stats.ammo ~= nil then
        drawLabel(point(22, 131), titleFont, small, palette.white, tr("playerAmmo"), 75 * scale)
        drawLabel(point(99, 131), titleFont, small, palette.white, hudNumber(stats.ammo), 65 * scale)
    end
    drawLabel(point(169, 131), titleFont, small, palette.white, tr("playerWanted"), 87 * scale)
    for i = 1, 6 do
        local x = width - 106 + i * 13
        draw:AddRectFilled(point(x - 3, 136), point(x + 5, 144), i <= stats.wanted and ink.gold or ink.border, scale)
    end
end

function gameHud.drawRadar(draw, point, scale, width, height)
    local header = gameHud.radarHeader
    draw:PathLineTo(point(1, header))
    draw:PathLineTo(point(1, 9))
    draw:PathLineTo(point(9, 1))
    draw:PathLineTo(point(width - 9, 1))
    draw:PathLineTo(point(width - 1, 9))
    draw:PathLineTo(point(width - 1, header))
    draw:PathFillConvex(ink.hudSurface)
    draw:AddRectFilled(point(1, header), point(6, height - 1), ink.hudSurface)
    draw:AddRectFilled(point(width - 6, header), point(width - 1, height - 1), ink.hudSurface)
    draw:AddRectFilled(point(6, height - 6), point(width - 6, height - 1), ink.hudSurface)
    draw:AddRect(point(1, 9), point(width - 1, height - 1), ink.border, 0, 0, scale)
    draw:AddLine(point(9, 1), point(width - 9, 1), ink.border, scale)
    draw:AddLine(point(9, 1), point(math.min(67, width - 9), 1), ink.violet, 2 * scale)
    draw:AddLine(point(width - 34, height - 1), point(width - 1, height - 1), ink.ice, 2 * scale)
    local distance = quickMap.distance()
    local labelSize = math.max(12, 15 * scale)
    local distanceWidth = math.min(102, width * 0.49)
    drawLabel(point(12, 8), titleFont, labelSize, palette.white,
        gameHud.stats.zone or tr("minimap"), (width - 24 - (distance and distanceWidth or 0)) * scale)
    if distance then
        draw:AddLine(point(width - distanceWidth - 9, 8), point(width - distanceWidth - 9, header - 7), ink.border, scale)
        drawCenteredLabel(point, width - 8 - distanceWidth / 2, 8, titleFont, labelSize, palette.ice,
            tr("checkpointDistance", distance), (distanceWidth - 12) * scale)
    end
end

function gameHud.clockRect(screenWidth, screenHeight, scale)
    local clock = gameHud.clockBounds
    if not clock then return end
    local x = math.max(1, math.floor(clock.left * screenWidth / 640 - 24 * scale))
    local y = math.max(1, math.floor(clock.top * screenHeight / 448 - 10 * scale))
    local right = math.min(screenWidth - 1, math.ceil(clock.right * screenWidth / 640 + 24 * scale))
    local bottom = math.ceil(clock.bottom * screenHeight / 448 + 10 * scale)
    if right - x > 36 * scale then
        local offset = math.min(math.floor(4 * scale + 0.5), screenWidth - 1 - right)
        return x + offset, y, right - x, bottom - y, right
    end
end

function gameHud.playerPlacement(screenWidth, screenHeight, scale)
    local _, y, _, height, anchor = gameHud.clockRect(screenWidth, screenHeight, scale)
    if anchor then return anchor, y + height + 9 * scale end
    return screenWidth - 24 * scale, 12 * scale
end

function gameHud.drawClockFrame(draw, point, scale, width, height)
    if gameHud.clockBackground then
        local insetX, insetY = gameHud.clockBackgroundInset(scale)
        local left, top = insetX / scale, insetY / scale
        local right, bottom = width - left, height - top
        -- Fill only around the native sprite so ImGui never covers the server clock in the middle.
        local function fillEdge(x1, y1, x2, y2)
            draw:PushClipRect(point(x1, y1), point(x2, y2), true)
            cutPath(draw, point, width, height)
            draw:PathFillConvex(ink.hudSurface)
            draw:PopClipRect()
        end
        fillEdge(0, 0, width, top)
        fillEdge(0, bottom, width, height)
        fillEdge(0, top, left, bottom)
        fillEdge(right, top, width, bottom)
    end
    cutPath(draw, point, width, height)
    draw:PathStroke(ink.border, true, 1.3 * scale)
    draw:AddLine(point(19, 1), point(65, 1), ink.violet, 2 * scale)
    draw:AddLine(point(width - 43, height - 1), point(width - 20, height - 1), ink.ice, 2 * scale)
end

function gameHud.draw(screenWidth, screenHeight, scale)
    local clockX, clockY, clockWidth, clockHeight = gameHud.clockRect(screenWidth, screenHeight, scale)
    if clockX then
        gameHud.drawWindow("##LuxuryServerClock", clockX, clockY, clockWidth / scale, clockHeight / scale,
            scale, gameHud.drawClockFrame)
    end
    local playerRight, playerTop = gameHud.playerPlacement(screenWidth, screenHeight, scale)
    gameHud.drawWindow("##LuxuryPlayerHud", playerRight - PLAYER_HUD_WIDTH * scale, playerTop,
        PLAYER_HUD_WIDTH, PLAYER_HUD_HEIGHT, scale, gameHud.drawPlayer)
    local viewport = gameHud.radarViewport
    if viewport then
        local header = gameHud.radarHeader
        gameHud.drawWindow("##LuxuryRadarHud", viewport.left - 6 * scale, viewport.top - header * scale,
            viewport.width / scale + 12, viewport.height / scale + header + 6, scale, gameHud.drawRadar)
    end
end

function streamingMemory.drawHudPanel(draw, point, scale, width, height)
    local amount = streamingMemory.ram
    local gigabytes = amount and amount * streamingMemory.mib / 1000000000
    local value = gigabytes and ("%.2f GB"):format(gigabytes) or "—"
    if preferences.display.language == "ro" then value = value:gsub("%.", ",", 1) end
    local ratio = math.max(0, math.min(1, (gigabytes or 0) / 4))
    local shade = ratio >= 0.85 and ink.offline or (ratio >= 0.65 and ink.gold or ink.online)
    drawHudShell(draw, point, scale, width, height)
    drawLabel(point(19, 12), titleFont, math.max(12, 16 * scale), palette.white, "RAM", 150 * scale)
    drawCenteredLabel(point, width - 63, 8, titleFont, math.max(17, 24 * scale), palette.white, value, 106 * scale)
    local barRight = width - 107
    draw:AddRectFilled(point(19, 41), point(barRight, 48), ink.border, 3 * scale)
    if ratio > 0 then draw:AddRectFilled(point(19, 41), point(19 + (barRight - 19) * ratio, 48), shade, 3 * scale) end
    drawLabel(point(barRight + 10, 37), bodyFont, math.max(10, 12 * scale), palette.muted,
        tr("memoryHudReference"), 86 * scale)
end

function streamingMemory.drawHud(screenWidth, screenHeight, scale)
    local width, height = 310, 62
    gameHud.drawWindow("##LuxuryMemoryHud", (screenWidth - width * scale) / 2, screenHeight - (height + 12) * scale,
        width, height, scale, streamingMemory.drawHudPanel)
end

function streamingMemory.drawSettings(draw, point, scale)
    local state, config = streamingMemory, preferences.memory
    local supported = state.memory ~= nil
    local titleSize, bodySize = math.max(14, 24 * scale), math.max(11, 15 * scale)

    draw:AddRectFilled(point(37, 188), point(565, 274), ink.rail, 5 * scale)
    drawLabel(point(54, 201), titleFont, titleSize, palette.white, tr("memoryFeature"))
    drawLabel(point(54, 236), bodyFont, bodySize, palette.muted, tr("memoryFeatureHelp"), 360 * scale)
    local enabled = supported and config.enabled
    if drawToggle(draw, point, scale, "memoryEnabled", enabled, tr(enabled and "active" or "inactive"), 426, 206)
            and supported then
        if changeSetting(config, "enabled", not enabled) then
            state.nextSample = nil
            if enabled then state.restore() end
        end
    end

    draw:AddRectFilled(point(37, 290), point(565, 376), ink.rail, 5 * scale)
    drawLabel(point(54, 303), titleFont, titleSize, palette.white, tr("memoryHud"))
    drawLabel(point(54, 338), bodyFont, bodySize, palette.muted, tr("memoryHudHelp"), 360 * scale)
    if drawToggle(draw, point, scale, "memoryHud", config.hud, tr(config.hud and "active" or "inactive"), 426, 308) then
        changeSetting(config, "hud", not config.hud)
    end
    if settingsError then
        drawLabel(point(54, 403), bodyFont, bodySize, palette.gold, tr("saveError"), 490 * scale)
    end

    draw:AddRectFilled(point(597, 188), point(1058, 460), ink.rail, 5 * scale)
    drawLabel(point(620, 206), bodyFont, bodySize, palette.muted, tr("memoryRam"))
    drawLabel(point(620, 227), titleFont, titleSize, palette.white,
        enabled and state.ram and tr("memoryAmount", state.ram) or "—", 170 * scale)
    drawLabel(point(839, 206), bodyFont, bodySize, palette.muted, tr("memoryStreaming"))
    drawLabel(point(839, 227), titleFont, titleSize, palette.ice,
        enabled and state.used and tr("memoryAmountLimit", state.used, state.limit) or "—", 195 * scale)
    local status = not supported and "memoryUnsupported" or (enabled and (state.status or "memoryWaiting") or "inactive")
    drawLabel(point(620, 277), bodyFont, bodySize, palette.muted, tr(status), 416 * scale)
    draw:AddLine(point(620, 307), point(1035, 307), ink.line, scale)
    drawLabel(point(620, 325), bodyFont, bodySize, palette.muted, tr("memoryTrimHelp"), 416 * scale)
    local action = tr(state.requested and "memoryTrimRunning" or "memoryTrim")
    if enabled and state.limit and not state.requested then
        if buttonAt(point, 620, 359, 244, 44, scale, action .. "###luxMemoryTrim", false) then state.requested = true end
    else
        draw:AddRectFilled(point(620, 359), point(864, 403), ink.cover, 4 * scale)
        drawCenteredLabel(point, 742, 372, bodyFont, math.max(12, 17 * scale), palette.muted, action, 222 * scale)
    end
    if state.trimStatus and not state.requested then
        local message = state.trimBefore and state.trimAfter
            and tr("memoryTrimDone", state.trimBefore, state.trimAfter) or tr(state.trimStatus)
        drawLabel(point(620, 422), bodyFont, bodySize, state.trimStatus == "memoryTrimFailed" and palette.gold
            or palette.ice, message, 416 * scale)
    end
end

local settingsControls = {
    { "clanHud", preferences.hud, "enabled" },
    { "fullHud", preferences.hud, "full" },
    { "clanMotion", preferences.display, "motion" }
}

function updates.drawSettings(draw, point, scale)
    local titleSize, bodySize = math.max(14, 24 * scale), math.max(11, 15 * scale)
    draw:AddRectFilled(point(37, 188), point(1058, 336), ink.rail, 5 * scale)
    drawLabel(point(54, 203), bodyFont, bodySize, palette.muted, tr("updatesInstalled"), 183 * scale)
    drawLabel(point(54, 226), titleFont, titleSize, palette.white, VERSION, 183 * scale)
    drawLabel(point(268, 203), bodyFont, bodySize, palette.muted, tr("updatesOnline"), 240 * scale)
    drawLabel(point(268, 226), titleFont, titleSize, palette.ice, updates.latest or "—", 240 * scale)
    draw:AddLine(point(54, 266), point(1041, 266), ink.line, scale)

    local statusColor = updates.error and palette.gold or (updates.available and palette.ice or palette.text)
    drawLabel(point(54, 293), bodyFont, bodySize, statusColor, tr(updates.statusKey()), 726 * scale)
    local checkLabel = tr("updatesCheck")
    if updates.versionUrl ~= "" and not updates.request then
        if buttonAt(point, 807, 279, 234, 44, scale, checkLabel .. "###luxCheckUpdate", true) then updates.check() end
    else
        draw:AddRectFilled(point(807, 279), point(1041, 323), ink.cover, 4 * scale)
        drawCenteredLabel(point, 924, 292, bodyFont, math.max(12, 17 * scale), palette.muted, checkLabel, 216 * scale)
    end

    local config = preferences.updates
    draw:AddRectFilled(point(37, 352), point(565, 438), ink.rail, 5 * scale)
    drawLabel(point(54, 366), titleFont, titleSize, palette.white, tr("updatesAuto"), 349 * scale)
    drawLabel(point(54, 399), bodyFont, bodySize, palette.muted, tr("updatesAutoHelp"), 349 * scale)
    if drawToggle(draw, point, scale, "updateAuto", config.auto_check,
            tr(config.auto_check and "active" or "inactive"), 426, 370) then
        changeSetting(config, "auto_check", not config.auto_check)
    end
    if settingsError then drawLabel(point(54, 450), bodyFont, bodySize, palette.gold, tr("saveError")) end
end

local function drawSettings(draw, point, scale)
    local x, right = 37, 565
    drawLabel(point(x, 123), titleFont, 43 * scale, palette.text, tr("settings"))
    if buttonAt(point, 656, 128, 116, 44, scale, tr("settingsGeneral") .. "###luxSettingsGeneral",
            settingsPage == "general") then settingsPage = "general" end
    if buttonAt(point, 780, 128, 122, 44, scale, tr("memoryPage") .. "###luxSettingsMemory",
            settingsPage == "memory") then settingsPage, quickMap.capture = "memory", nil end
    if buttonAt(point, 910, 128, 148, 44, scale, tr("updatesPage") .. "###luxSettingsUpdates",
            settingsPage == "updates") then settingsPage, quickMap.capture = "updates", nil end
    if settingsPage == "updates" then
        updates.drawSettings(draw, point, scale)
        return
    end
    if settingsPage == "memory" then
        streamingMemory.drawSettings(draw, point, scale)
        return
    end
    for i, control in ipairs(settingsControls) do
        local y = 188 + (i - 1) * 91
        local id, section, key = unpack(control)
        draw:AddRectFilled(point(x, y), point(right, y + 83), ink.rail, 5 * scale)
        draw:AddLine(point(x, y + 83), point(right, y + 83), ink.line, scale)
        drawLabel(point(x + 17, y + 14), titleFont, math.max(14, 24 * scale), palette.text, tr(id))
        local supported = id ~= "fullHud" or gameHud.memory ~= nil
        drawLabel(point(x + 17, y + 46), bodyFont, math.max(11, 15 * scale), palette.muted,
            tr(supported and id .. "Help" or "fullHudUnavailable"), (right - x - 160) * scale)
        local locked = id == "clanHud" and preferences.hud.full and gameHud.memory ~= nil
        local enabled = supported and (locked or section[key])
        if drawToggle(draw, point, scale, id, enabled, tr(enabled and "active" or "inactive"),
                right - 139, y + 18) and supported and not locked then
            changeSetting(section, key, not enabled)
            if id == "clanHud" or id == "fullHud" then
                if not preferences.hud.full then gameHud.restore() end
                speedometerScanTicks = 0
                syncServerSpeedometer()
                updateImguiProcess()
            end
        end
    end
    local language = preferences.display.language
    draw:AddRectFilled(point(x, 461), point(right, 544), ink.rail, 5 * scale)
    draw:AddLine(point(x, 544), point(right, 544), ink.line, scale)
    drawLabel(point(x + 17, 490), titleFont, math.max(14, 24 * scale), palette.text, tr("language"), 208 * scale)
    if buttonAt(point, right - 253, 480, 115, 44, scale, "Română###langRo", language == "ro") then
        changeSetting(preferences.display, "language", "ro")
    end
    if buttonAt(point, right - 130, 480, 115, 44, scale, "English###langEn", language == "en") then
        changeSetting(preferences.display, "language", "en")
    end
    if settingsError then
        drawLabel(point(x, 556), bodyFont, math.max(12, 15 * scale), palette.gold, tr("saveError"))
    end

    draw:AddLine(point(597, 172), point(597, 530), ink.line, scale)
    drawLabel(point(631, 180), bodyFont, math.max(12, 17 * scale), palette.ice, tr("hudPreview"))
    local previewRatio = 0.98
    local function previewPoint(px, py)
        return point(632 + px * previewRatio, 224 + py * previewRatio)
    end
    local previewScale = scale * previewRatio
    drawHudShell(draw, previewPoint, previewScale, VEHICLE_HUD_WIDTH, VEHICLE_HUD_HEIGHT)
    drawEmblem(draw, previewPoint, 24, 10, 29 / EMBLEM_WIDTH)
    drawLabel(previewPoint(65, 11), titleFont, math.max(11, 16 * previewScale), palette.white, "TEAM OF LUXURY")
    drawVehicleGauge(draw, previewPoint, previewScale, 124, true)
    drawClanGaugeReadouts(draw, previewPoint, previewScale)
    drawVehicleStats(draw, previewPoint, previewScale)

    draw:AddRectFilled(point(631, 500), point(1058, 565), ink.rail, 5 * scale)
    drawLabel(point(646, 510), titleFont, 18 * scale, palette.white, tr("quickMapKey"), 222 * scale)
    drawLabel(point(646, 536), bodyFont, 14 * scale, palette.muted, tr("quickMapKeyHelp"), 237 * scale)
    local keyLabel = quickMap.capture and tr("quickMapCapture") or quickMap.keyName(preferences.map.key)
    if buttonAt(point, 902, 513, 140, 38, scale, keyLabel .. "###luxMapKey", quickMap.capture == true) then
        quickMap.capture = not quickMap.capture
    end
end

function sanctions.draw(draw, point, scale)
    if not sanctions.role() then return end
    local x, right = 37, 470
    drawLabel(point(x, 123), titleFont, 43 * scale, palette.white, tr("sanctions"))
    local shared = sanctions.isShared()
    local registryLabel = sanctions.usesGitHub() and "sanctionGitHub" or (shared and "sanctionShared" or "sanctionLocal")
    drawLabel(point(x, 179), bodyFont, 17 * scale, palette.muted, tr(registryLabel))
    draw:AddLine(point(445, 178), point(445, 565), ink.line, scale)

    sanctions.draft = sanctions.draft or { member = imgui.ImInt(0), kind = imgui.ImInt(0), reason = imgui.ImBuffer(401) }
    local draft, members = sanctions.draft, sanctions.members
    if draft.members ~= members or draft.language ~= preferences.display.language then
        local names = { tr("sanctionChoose") }
        draft.member.v = 0
        for i, member in ipairs(members or {}) do
            names[#names + 1] = member
            if member == sanctions.selected then draft.member.v = i end
        end
        draft.options = table.concat(names, "\0") .. "\0\0"
        draft.members, draft.language = members, preferences.display.language
    end
    local function field(y, label)
        drawLabel(point(x, y), titleFont, 19 * scale, palette.white, tr(label))
        imgui.SetCursorScreenPos(point(x, y + 26))
    end

    field(228, "sanctionMember")
    imgui.PushItemWidth(245 * scale)
    if imgui.Combo("##luxSanctionMember", draft.member, draft.options) then
        sanctions.selected = members and members[draft.member.v]
    end
    imgui.PopItemWidth()
    if buttonAt(point, x + 256, 251, 129, 35, scale, tr("sanctionRefresh") .. "###luxRefreshRoster", false)
            and not clanHud.backgroundRosterUntil then
        sanctions.refreshRoster = true
    end
    if not members or clanHud.backgroundRosterUntil or sanctions.refreshRoster then
        local loading = clanHud.backgroundRosterUntil or sanctions.refreshRoster or not clanHud.rosterRequested
        drawLabel(point(x, 288), bodyFont, 15 * scale, palette.muted,
            tr(loading and "sanctionRosterLoading" or "sanctionRosterMissing"), 375 * scale)
    end

    field(317, "sanctionType")
    imgui.PushItemWidth(385 * scale)
    imgui.Combo("##luxSanctionKind", draft.kind, tr("sanctionVerbal") .. "\0" .. tr("sanctionWarn") .. "\0\0")
    field(392, "sanctionReason")
    imgui.InputText("##luxSanctionReason", draft.reason)
    imgui.PopItemWidth()
    if buttonAt(point, x, 477, 190, 42, scale, tr("sanctionCreate") .. "###luxSaveSanction", true) then
        sanctions.requestCreate()
    end
    local status = sanctions.error or sanctions.feedback or (sanctions.job and "sanctionWorking")
    if status then
        local shade = sanctions.error and palette.gold or (sanctions.feedback and palette.online or palette.muted)
        drawLabel(point(x, 529), bodyFont, 16 * scale, shade, tr(status), 384 * scale)
    end

    drawLabel(point(right, 188), titleFont, 23 * scale, palette.white, tr("sanctionHistory"))
    local records = sanctions.records
    if shared then
        if buttonAt(point, 826, 181, 111, 34, scale, tr("sanctionNewest") .. "###luxNewestSanction", false) then
            sanctions.refresh()
        end
        if sanctions.more and records and #records > 0
                and buttonAt(point, 945, 181, 117, 34, scale, tr("sanctionOlder") .. "###luxOlderSanctions", false) then
            sanctions.refresh(records[#records].id)
        end
    end
    imgui.SetCursorScreenPos(point(right, 228))
    imgui.PushStyleVar(imgui.StyleVar.WindowPadding, imgui.ImVec2(12 * scale, 9 * scale))
    if imgui.BeginChild("##LuxurySanctionsHistory", imgui.ImVec2(592 * scale, 335 * scale), true,
            windowFlags.AlwaysUseWindowPadding) then
        local listDraw = imgui.GetWindowDrawList()
        beginFont(bodyFont, 16 * scale)
        if not records or #records == 0 then
            local label = not records and shared and (sanctions.error or "sanctionWorking") or "sanctionEmpty"
            imgui.TextUnformatted(tr(label))
        end
        for _, record in ipairs(records or {}) do
            local row = imgui.GetCursorScreenPos()
            local width = imgui.GetContentRegionAvailWidth()
            local buttonX = row.x + width - 36 * scale
            local function icon(px, py)
                return imgui.ImVec2(buttonX + px * scale, row.y + py * scale)
            end
            imgui.SetCursorScreenPos(icon(0, 0))
            if imgui.InvisibleButton("##luxDeleteSanction" .. tostring(record.id), imgui.ImVec2(36 * scale, 32 * scale)) then
                sanctions.requestDelete(record)
            end
            local hovered = imgui.IsItemHovered()
            local shade = hovered and ink.offline or ink.white
            listDraw:AddRectFilled(icon(0, 0), icon(36, 32), hovered and ink.pressed or ink.tile, 4 * scale)
            listDraw:AddRect(icon(12, 12), icon(24, 24), shade, 1.5 * scale, 0, 1.3 * scale)
            listDraw:AddLine(icon(10, 10), icon(26, 10), shade, 1.4 * scale)
            listDraw:AddLine(icon(16, 7), icon(20, 7), shade, 1.4 * scale)
            listDraw:AddLine(icon(18, 15), icon(18, 21), shade, 1.2 * scale)
            if hovered then imgui.SetTooltip(tr("sanctionDelete")) end
            imgui.SetCursorScreenPos(row)
            imgui.PushTextWrapPos(imgui.GetCursorPosX() + width - 48 * scale)
            imgui.TextUnformatted(record.member .. "  ·  " .. sanctions.typeLabel(record.kind))
            imgui.PushStyleColor(imgui.Col.Text, palette.muted)
            imgui.TextUnformatted(record.author .. "  ·  " .. record.createdAt:sub(1, 16):gsub("T", " ") .. " UTC")
            imgui.PopStyleColor()
            imgui.TextUnformatted(record.reason)
            imgui.PopTextWrapPos()
            imgui.Spacing()
            imgui.Separator()
            imgui.Spacing()
        end
        endFont(bodyFont)
    end
    imgui.EndChild()
    imgui.PopStyleVar()
end

function sanctions.drawConfirmation(scale)
    local action = sanctions.confirmation
    if not action then return end
    local popup = "##LuxurySanctionConfirmation"
    if action.open then
        if action.cancel then
            sanctions.finishConfirmation(false)
            return
        end
        imgui.OpenPopup(popup)
        action.open = false
    end
    local screenWidth, screenHeight = getScreenResolution()
    local width, height = 460, 246
    imgui.SetNextWindowPos(imgui.ImVec2((screenWidth - width * scale) / 2,
        (screenHeight - height * scale) / 2), imgui.Cond.Always)
    imgui.SetNextWindowSize(imgui.ImVec2(width * scale, height * scale), imgui.Cond.Always)
    imgui.PushStyleColor(imgui.Col.PopupBg, palette.rail)
    imgui.PushStyleVar(imgui.StyleVar.WindowPadding, imgui.ImVec2(18 * scale, 15 * scale))
    if imgui.BeginPopupModal(popup, nil, fixedWindowFlags) then
        local cancelled = action.cancel or not sanctions.role() or page ~= "sanctions"
        local accepted = false
        if not cancelled then
            local origin = imgui.GetWindowPos()
            local function point(x, y)
                return imgui.ImVec2(origin.x + x * scale, origin.y + y * scale)
            end
            local title = action.method == "DELETE" and "sanctionConfirmDelete" or "sanctionConfirmCreate"
            drawLabel(point(18, 15), titleFont, 22 * scale, palette.white, tr(title), 424 * scale)
            drawLabel(point(18, 49), bodyFont, 17 * scale, palette.muted,
                action.entry.member .. "  ·  " .. sanctions.typeLabel(action.entry.kind), 424 * scale)
            imgui.SetCursorScreenPos(point(18, 76))
            imgui.PushStyleColor(imgui.Col.ChildWindowBg, palette.shell)
            imgui.PushStyleVar(imgui.StyleVar.WindowPadding, imgui.ImVec2(10 * scale, 8 * scale))
            if imgui.BeginChild("##LuxurySanctionReason", imgui.ImVec2(424 * scale, 105 * scale), true,
                    windowFlags.AlwaysUseWindowPadding) then
                beginFont(bodyFont, 17 * scale)
                imgui.PushTextWrapPos(0)
                imgui.TextUnformatted(action.entry.reason)
                imgui.PopTextWrapPos()
                endFont(bodyFont)
            end
            imgui.EndChild()
            imgui.PopStyleVar()
            imgui.PopStyleColor()
            cancelled = buttonAt(point, 18, 194, 139, 38, scale, tr("cancel") .. "###luxCancelSanction", false)
            accepted = buttonAt(point, 291, 194, 151, 38, scale, tr("sanctionConfirm") .. "###luxConfirmSanction", true)
        end
        if accepted or cancelled then
            imgui.CloseCurrentPopup()
            sanctions.finishConfirmation(accepted and not cancelled)
        end
        imgui.EndPopup()
    elseif not imgui.IsPopupOpen(popup) then
        sanctions.finishConfirmation(false)
    end
    imgui.PopStyleVar()
    imgui.PopStyleColor()
end

local function drawContent(draw, point, scale)
    if page == "overview" then
        drawOverview(draw, point, scale)
    elseif page == "main" then
        automation.drawMain(draw, point, scale)
    elseif page == "commands" then
        drawShortcuts(draw, point, scale)
    elseif page == "rules" then
        drawRules(draw, point, scale)
    elseif page == "sanctions" then
        sanctions.draw(draw, point, scale)
    else
        drawSettings(draw, point, scale)
    end
end

local function drawClanHudStats(draw, point, scale)
    local label, value = tr("weeklyXp"), weeklyXpDisplay()
    local seconds = automation.cvrSeconds()
    if seconds then
        label, value = tr("cvr"), ("%d s"):format(seconds)
    end

    draw:AddLine(point(22, 59), point(HUD_WIDTH - 22, 59), ink.border, scale)
    draw:AddLine(point(158, 66), point(158, 99), ink.border, scale)
    local labelSize, valueSize = math.max(13, 17 * scale), math.max(14, 19 * scale)
    drawLabel(point(24, 62), titleFont, labelSize, palette.white, tr("clanOnline"), 124 * scale)
    drawLabel(point(24, 81), titleFont, valueSize, palette.white, tostring(clanHud.online or "—"))
    local rightLabelSize = seconds and math.max(10, 12 * scale) or labelSize
    drawLabel(point(173, 62), titleFont, rightLabelSize, palette.white, label, 123 * scale)
    drawLabel(point(173, 81), titleFont, valueSize, palette.ice, value, 123 * scale)
end

local function drawHud(screenWidth, screenHeight, scale)
    local inVehicle = isCharInAnyCar(PLAYER_PED)
    local vehicle = inVehicle and hudVehicle and doesVehicleExist(hudVehicle) and hudVehicle or nil
    if inVehicle and not vehicle then return end

    local width = vehicle and VEHICLE_HUD_WIDTH or HUD_WIDTH
    local height = vehicle and VEHICLE_HUD_HEIGHT or HUD_HEIGHT
    local speed = vehicle and math.max(0, math.floor(getCarSpeed(vehicle) * 3.6 + 0.5)) or 0
    if animation.vehicle ~= (vehicle or false) then
        animation.vehicle, animation.hud, animation.speed = vehicle or false, 0, speed
    end
    animation.hud = advance(animation.hud, 0.29, deltaTime())
    local x, y = gameHud.lowerHudPosition(screenWidth, screenHeight, scale, width, height)
    y = y + entranceOffset(animation.hud, 18) * scale
    local window = vehicle and "##LuxuryVehicleHud" or "##LuxuryClanHud"
    gameHud.drawWindow(window, x, y, width, height, scale, function(draw, point)
        drawHudShell(draw, point, scale, width, height)
        drawEmblem(draw, point, 23, 13, 34 / EMBLEM_WIDTH)
        drawLabel(point(68, 11), titleFont, math.max(11, 15 * scale), palette.white, "TEAM OF LUXURY")
        if clanRank then
            drawLabel(point(68, 26), titleFont, 22 * scale, palette.text, clanRank, (width - 87) * scale)
        end
        if vehicle then
            drawVehicleGauge(draw, point, scale, speed)
            drawClanGaugeReadouts(draw, point, scale)
            drawVehicleStats(draw, point, scale, vehicle)
        else
            drawClanHudStats(draw, point, scale)
        end
    end)
end

function imgui.OnDrawFrame()
    if quickMap.preload or quickMap.open then quickMap.loadTexture() end
    local clanVisible = clanHudEnabled() and hudVisible
    local ramVisible = streamingMemory.hudVisible()
    if not menuOpen and not automation.prompt and not quickMap.open and not clanVisible and not ramVisible then return end
    local screenWidth, screenHeight = getScreenResolution()
    if quickMap.open then
        quickMap.draw(screenWidth, screenHeight)
        return
    end
    if automation.prompt then
        automation.drawPrompt(screenWidth, screenHeight)
        return
    end
    if not menuOpen then
        local full = gameHud.stats ~= nil
        if full and (isPauseMenuActive() or sampIsScoreboardOpen() or sampIsDialogActive()) then return end
        local scale = gameHud.screenScale(screenWidth, screenHeight)
        if full then gameHud.draw(screenWidth, screenHeight, scale) end
        if clanVisible then drawHud(screenWidth, screenHeight, scale) end
        if ramVisible and not isPauseMenuActive() then streamingMemory.drawHud(screenWidth, screenHeight, scale) end
        return
    end

    textures.loadMenu()
    local dt = deltaTime()
    animation.menu = advance(animation.menu, 0.34, dt)
    animation.page = advance(animation.page, 0.23, dt)
    local scale = math.min(1, (screenWidth - 26) / MENU_WIDTH, (screenHeight - 26) / MENU_HEIGHT)
    local width, height = MENU_WIDTH * scale, MENU_HEIGHT * scale
    imgui.SetNextWindowPos(imgui.ImVec2(math.floor((screenWidth - width) / 2),
        math.floor((screenHeight - height) / 2 + entranceOffset(animation.menu, 24) * scale)), imgui.Cond.Always)
    imgui.SetNextWindowSize(imgui.ImVec2(width, height), imgui.Cond.Always)
    imgui.PushStyleColor(imgui.Col.WindowBg, palette.shell)
    imgui.PushStyleVar(imgui.StyleVar.WindowPadding, imgui.ImVec2(0, 0))
    imgui.PushStyleVar(imgui.StyleVar.WindowRounding, 9 * scale)
    imgui.PushStyleVar(imgui.StyleVar.FrameRounding, 4 * scale)
    imgui.PushStyleVar(imgui.StyleVar.ButtonTextAlign, imgui.ImVec2(0.5, 0.5))

    local closeClicked = false
    if imgui.Begin("Team of Luxury##ClanMenu", nil, fixedWindowFlags) then
        local origin, draw = imgui.GetWindowPos(), imgui.GetWindowDrawList()
        local function point(x, y)
            return imgui.ImVec2(origin.x + x * scale, origin.y + y * scale)
        end
        draw:AddRect(point(1, 1), point(MENU_WIDTH - 1, MENU_HEIGHT - 1), ink.border, 8 * scale)
        closeClicked = drawNavigation(draw, point, scale)
        local offset = entranceOffset(animation.page, 11)
        local function contentPoint(x, y)
            return point(x, y + offset)
        end
        drawContent(draw, contentPoint, scale)
        sanctions.drawConfirmation(scale)
    end
    imgui.End()
    imgui.PopStyleVar(4)
    imgui.PopStyleColor()
    if closeClicked then
        setMenuOpen(false)
    elseif preferences.display.motion then
        animation.time = math.min(LINK_ANIMATION_DURATION, animation.time + dt)
    end
end


function main()
    repeat wait(0) until isSampAvailable()
    math.randomseed(os.time())
    gameHud.initialize()
    loadSettings()
    local memoryOk, memoryError = pcall(streamingMemory.initialize)
    if not memoryOk then print("MemoryFor4GB: " .. tostring(memoryError)) end
    local function toggleMenu()
        setMenuOpen(not menuOpen)
    end
    sampRegisterChatCommand("lux", toggleMenu)
    sampRegisterChatCommand("luxmenu", toggleMenu)
    sampRegisterChatCommand("luxad", automation.runClanAd)
    if not streamingMemory.standaloneLoaded() and not sampIsChatCommandDefined("ram") then
        sampRegisterChatCommand("ram", streamingMemory.toggleHud)
    end
    print(tr("initialized", VERSION))
    lua_thread.create(automation.watchServiceEntries)

    local wasConnected = false
    while true do
        local connected = isSampAvailable() and sampGetGamestate() == sampfuncs.GAMESTATE_CONNECTED
        if connected and not wasConnected then
            sampAddChatMessage(tr("welcome"), -1)
        elseif wasConnected and not connected then
            textdrawIndex.ids, textdrawIndex.nextScan = nil, nil
        end
        pollRules()
        local spawned = connected and sampIsLocalPlayerSpawned()
        updates.poll(spawned)
        local now = getGameTimer()
        clanTools.syncNickname(connected, spawned, now)
        syncClanRank(connected, spawned)
        hudVisible = spawned and clanHudEnabled()
        local x, y
        if not quickMap.open then x, y = gameHud.update(spawned) end
        quickMap.update(connected, spawned, x, y)
        streamingMemory.update(spawned)
        syncClanRoster(connected)
        sanctions.update(connected)
        syncClanHud(connected)
        if not hudVisible then animation.hud, animation.vehicle = 0, false end
        local vehicle = spawned and (hudVisible or automation.wantsVehicle()) and getHudVehicle() or nil
        trackHudVehicle((hudVisible or automation.needsFuelReadout()) and vehicle or nil)
        readExistingVehicleTextdraws()
        syncServerSpeedometer()
        gameHud.syncJobProgress(hudVisible and hudVehicle ~= nil)
        gameHud.syncFooterLabels(connected, hudVisible, hudVisible and hudVehicle or nil)
        gameHud.syncVehicleName(hudVisible and hudVehicle or nil)
        automation.tick(connected, vehicle)
        automation.updateFuelPumpMarkers(spawned)
        updateImguiProcess()
        wasConnected = connected
        wait(200)
    end
end

addEventHandler("onWindowMessage", function(message, key)
    if quickMap.handleKey(message, key) then return end
    if message == winmsg.WM_KEYDOWN and key == vkeys.VK_RETURN and not menuOpen and not automation.prompt
            and isSampAvailable() and sampIsChatInputActive() then
        handleChatCommand()
    elseif (menuOpen or automation.prompt) and key == vkeys.VK_ESCAPE then
        if message == winmsg.WM_KEYDOWN then
            consumeWindowMessage()
        elseif message == winmsg.WM_KEYUP then
            consumeWindowMessage()
            if automation.prompt then
                automation.prompt = nil
                updateImguiProcess()
            elseif sanctions.confirmation then
                sanctions.confirmation.cancel = true
            else
                setMenuOpen(false)
            end
        end
    end
end)

function onScriptTerminate(script, quitGame)
    if script ~= thisScript() then return end
    if rules.request then os.remove(rules.request.path) end
    if updates.request then os.remove(updates.request.path) end
    if quitGame then return end
    automation.clearFuelPumpMarkers()
    if quickMap.texture then imgui.ReleaseTexture(quickMap.texture) end
    streamingMemory.restore()
    gameHud.restore()
    restoreServerSpeedometer()
    gameHud.restoreJobProgress()
    gameHud.restoreFooterLabels(isSampAvailable())
    gameHud.syncVehicleName(nil)
    if menuOpen or automation.prompt or quickMap.open then
        automation.prompt = nil
        setMenuOpen(false)
        showCursor(false, true)
    end
end


-- Official white Discord symbol, rasterized at 64 by 48 for Moon ImGui.
-- https://discord.com/branding
textures.discordLogo = [=[
89504e470d0a1a0a0000000d4948445200000040000000300806000000a14b7c1f000003bc49444154789ced9aeb55db
401085af73f81fa820a2029c0a902b08541051015001a6024c053115c4ae005341a08228152454e0cc9546200badb40f
912099ef9cc13e489edd9d9d7de8ae76d011ebf57a573e0ec562b1b1dafe6834fa8300c4ef77f9a0ef7bb53bf199a223
4608402ac7467ec573a3ab5c4a65a7f044fcc7f2715b7329155b892dc4ff12013807402a15c9c7a9d89158d4723b7bdf
9805e28b19f3d0707d211f5fd05e06efbb113f2b38621d00a90c7b3a41dedb2e306d5949a6f1d8e2fe548dbf39821ba9
d80c7930ac869e5500741cba56e67f928a7db609c287b61b741cf6a9f124129bdadcd898013ab3ff40fb587fab4cdae6
85b60c38437f1b4faeda6e306680cef63fd17f4e240be6a68b4d1930c530b8d0a15c4b6d004a1b9c2110211fcab59832
c0f8839e726aca821701d0b13f94de2f60e393ba0b751930c53039adfbe7c62aa069f21bc3e5c58a50cd8004c3e6c58e
b69a01dcf5d93cb0f499fdb29ef09401baf40dbdf164230bca4320c176b0b1c295037088ed60ac4b7d461600fd4768fa
df891d8bedc918e3dc3211bb4118f479d2b14f12175fb2495002c09d5feb93530346ed4f7c73cccdc53ec20daa3a89c1
273b6be5e1b36029beb3b9a0180231fcb969123ee51af53ad7adf5d2d478f549992d813f4fc3bdc8003ef646f063cf46
7a923256b09f67f66da46f479fb5657cd0f11fc18fa583eebfb0bccf45f79fc39f6ccee31088e0cffd2bdcbb823d29fc
c902b083b0f1df6762fe610022bc2d76f10f091d026da736656ca57597492d863f59390cc027f833d6738346f431db56
64b1f2a9040b37a11940ae9a4447650ab7d46ef529d7790416210006baf564c802cea6b7e5fd75a5906f30a831013e2f
3c7cd63212676b7443714abbd2ef31ec4e906d7da6ea33417713f7a4cb00f491491743a0d7bc07005bce7b00c47e618b
610052f841b96a0fddc954ae659fa84c76094ff8f2040390a843570e906f46ee55bd6130cec5825e5b6be041ec1ab990
11f38447e5369fedf02372fdf2f9604475c129dc75366e56b82dbd2e8b235a39eee862e41b17d7670e764a8a7c13b42a
8b24016fac11765052d4b57a32c40ab331be32d3b9389e992e561e72cadf8b57e9486a5284b47e7c632d823b9cebce54
a37c62d450d139dc7bcd4acb0b41eac6601d38fc84e9ce4e99d5c977b5cb202707b108b9266fbb4a5cbf76e315178599
937344d5daa45ddabe289968c1a6c83f6a41b60269102dafd036f67815ab00940a8e914f3ed599f7b83ab65e13d50a52
6c4ed85c25d8f0854b473805a0528123354e5a2e69d909bacaccf0dce8141efc055a6b5081512161580000000049454e
44ae426082
]=]

-- Official WhatsApp website icon, rasterized at 48 by 48 for Moon ImGui.
-- https://static.whatsapp.net/rsrc.php/y1/r/FJbTMJqMap7.svg
textures.whatsappLogo = [=[
89504e470d0a1a0a0000000d49484452000000300000003008060000005702f987000000097048597300001d8700001d
87018fe5f165000005df494441546881c55a6b6c5455103e40544c4c341a9f541bbb739686181343f487313ed0a83f7c
6b35254a81de335b8a558951c468aa313e4834e84f4d4421fcd0c6f843830683882f2a0ab43b73011585e80f1354d4f2
103048cddcdd62f7dc736ef7eeee5d263949b3f79eb933e7cc7cf39d3955aa01d21af69e03459c0d8caf68c2359a7087
66f30730fe2343fe8e7e235c13bd13163a658e3a9ed2be6de1199af00160f38d661cad6500e1d79ab04f7435cd702806
2d9af065cd78a056c3638e30eed76496e9a1c2b4cc0c9fb9094f00360f02997d8d325cc7c701cde629f8beefa4861a3f
bdd8331dc80c277e9cf0a8260c359be540b85873610e8485bb64e810bb80f031607c237a47de4d0eada1f6e120df10e3
81cd9d49ab0e845f01e382b6e19eb3aad57921759f0d6c7a81ccc604bd7b3505b7d7673c618f663ce28e5bb3361fe215
757d4029a58b78a526f389c791239a10eb31dea1d4ecce517077bd86c71c090b9d9af1574f7862eab0f1acfcfaf66d78
6ea38d1f13412120fcdcb51379c2db5435920bbb4193197140ddbbadbbbaa6aa8c6546d8712290792b9e13665f9eb0bd
9ac931b411856ab47fb26a968cf64fd68c03f150325b04cebdf304ea5c61238e35cdf8b2482df084d323ca1b7f5211ad
84f5c6fca89a942b166ed5842be543028daac1a2870ad3ecc4965072da54a60715defad0a66d139e0a8c1f58cebea032
1028e26c0784bf14276616b7119cf7c627e13a477c8e88635938a119d7dbdca982000aabb40df2152920ecf0d309b324
0b07725cb8da61dfc2ff8db228b1d0039f3220b3c2cf63ccee960d8b4ecec20910ea5d990b1ba307921036b9922a9ca0
6828898855ac4c034593b9dfaace4723e02897f08a0749c44cb038c90171300b07da1d0b9d67bc474547bcca30e02445
c06675420efcab8bc1dc2c1c1001c26dd6f7964902afb11c58ae1244333eed331eb8d0ad3214b0f24fa05c56f4472b04
162729c9b3b9d41d3ae65995b168324bac70df21dbb2a7d298c29c442da36a12306e8f153d0e6ec8dc816230d75aecdf
c481c39631774ca888101d3bf045d6840f4a347f7cd81e12630e56431fe2077cfc2e5ee2f1a1a63b0084bf5814a2b71a
65f9309815ab1fd2c422735d53434893d96afdf864b50a81f04d4742ff99a7ee8b337180f1f158126b361f593fae4cd7
9d333f3b9d088359ae3940384f0e4d52b15b52d20e278c6ac6e7ad1f77a651da36dc739166fccb51910f43d12c1a9fd8
5227a262378e3b69324baa65b131f4934216359eec8f178396344ee48b78ad03cd8ea113707013303e57697c85212372
9e48a230d3b7cf3f2f06dd0238d1035b31615f1a07c69c70ed44aa41f8a54fbfd8e4e56cc0e653eb61a86a90289c087f
aac38901af038c9bac77078f3d94d6a063ebafaac5891961f7e91e749a7000e3cd2e9d39c66b12697be9a3b1fee7603d
951518af7715bb84f0795f688a87ba7c9678a41491247220c93c558748c5ce330676ad89afbc59eb432220bcd7b1532f
c65fdc32efcc585b85709d6a90e428980984fd9acc7b12cfe563eceb5107dab5f251e82c381fc8fc6e2dea5ef7f5d440
c794e82eabd2db27d47192d65d5d5305951ca1f6b073820e0b97c5b66a6bcf25ea78c840c7144df88e23dc367b5b8b36
cf1092e7dbdaac5b8a9af16d072aee939b22ff44c28f2d075e6baae5aa14f39acd06c7ca1fc985e616ef442155f6b9c0
d58f07c65c842a61a1b3a1bb33aa26e5d8dc6727ec58c5d5616026c4ecca49e6d08cb0f794b6102f285dd0991536eb94
4653adc56ebce4c36096a70b1dadfc84c68b68c2a576bc69c21faa2c40a19cc4d2dcdc445de7523b73b35faf19490c9b
0a85498ad251819d9a7195c0afd013618bd24b0532f323909056bca321a01d68233745690e256e9adbfc71402eba535d
a8c82a252b357f0b5b0532cfe442bcb17487864b5df76875ecdc7ee9f9d7f40f20c0e6552b39f748b907368fe6d85cee
5b8dd6a1aed3ca0dd7f5bebbe40972471a0283c22a854ca6367c4cca97ccaba4232d7cbe16788c6ede25d64ba7ae0f85
bc45dd0ec283d1d192700fb0f9b6fc6c993465d3dcec27c97f70b6b88efc17d72d0000000049454e44ae426082
]=]

-- Original B-Zone artwork supplied for the Website and Forum buttons.
textures.bzoneArtwork = [=[
89504e470d0a1a0a0000000d49484452000001e4000000ce0802000000608ce64a00001000494441547801ec9d07801545d2c7bb27bcfc36b1bbb0e41c44c09c
c3993161c69c73c67c66cc62ce39873363c28022a080204624671696cd79f7a57913bedf7ba37b9eac1edcf99d20f3ae686a6aaaabababa7ff5d53a39e92e3fd
bc087811f022e04560bd8f8022bc9f17012f025e04bc08acf711f0c07abd5f22cf412f021b7904bce96723e08175360c5ee345c08b801781f53b021e58afdfeb
e379e745c08b8017816c043cb0ce86c16bbc08ac8f11f07cf222f0cf087860fdcf58789c17012f025e04d6db087860bdde2e8de79817012f025e04fe19010fac
ff190b8f5b7f22e079e245c08bc0af22e081f5af02e25d7a11f022e045607d8c8007d6ebe3aa783e7911f022e045e05711f0c0fa5701f9b32fbdf1bd087811f0
22d05e043cb06e2f2a9ecc8b8017012f02eb59043cb05ecf16c473c78b8017012f02ed4560fd01ebf6bcf3645e04bc087811f022908d8007d6d930788d17012f
025e04d6ef087860bd7eaf8fe79d17012f02eb4f04fe544f3cb0fe53c3ef0dee45c08b801781b58b8007d66b17274fcb8b8017012f027f6a043cb0fe53c3ef0d
ee4560c38880e7e59f1f010facfffc35f03cf022e045c08bc0bf8d8007d6ff36449e8217012f025e04fefc087860fde7af81e7c1fa1c01cf372f02eb49043cb0
5e4f16c273c38b8017012f02bf17010fac7f2f3ade3d2f025e04bc08ac2711f0c07a3d5988f5cf0dcf232f025e04d6a7087860bd3ead86e78b17012f025e047e
23021e58ff46603cb117012f025e04d6a7087860bde66a78122f025e04bc08ac7711f0c07abd5b12cf212f025e04bc08ac19010facd78c8927f122e045c08bc0
7a17817f01ebf5ce3bcf212f025e04bc087811c846c003eb6c18bcc68b8017012f02eb77043cb05ebfd7c7f3ce8b8017817f89c0c67be181f5c6bbf6deccbd08
7811d88022e081f506b4589eab5e04bc086cbc11f0c07ae35d7b6fe61b56043c6f37f2087860bd913f00def4bd087811d83022e081f586b14e9e975e04bc086c
e411f0c07a237f003684e97b3e7a11f022208407d6de53e045c08b8017810d20021e586f008be4b9e845c08b8017010facd7e767c0f3cd8b8017012f023f45c0
03eb9f02e1fde545c08b801781f539021e58afcfabe3f9e645c08b8017819f22b09e82f54fde797f7911f022e045c08b4036021e5867c3e0355e04bc08781158
bf23e081f5fabd3e9e775e04bc08aca711f85fbbe581f5ff3ae2de785e04bc087811f80f22e081f57f1034af8b17012f025e04fed711f0c0fa7f1d716f3c2f02
1b7a043cffff94087860fda784dd1bd48b8017012f02eb16010facd72d5e9eb617012f025e04fe94087860fda784dd1b74c38c80e7b517813f2f027f4db06e5a
2f7f8d4d4dbfa286a6a6fa2cd53535b511c226fe7083166a6c6a6ccc08607f8b1a9bbc9f17818d2b027f1e66fe6923ff35c1fa4f0be77f3ab014a28dc41abfb6
5bbfc3acd1c9137811f022f0978a8007d6ff8be5748480da1d09fcfd953c23e10ff48b1b5cfd4c8e142ed952fc44bf6dfe1726fe2bd6ebec45c08bc09f1c010f
acffe40560f89f51f8a7e41a49167c81f75f90638b9fc811ce1a94ede3355e04bc08fc8523e081f59fb9b8bf82e99f2fb3182d6de192b04586b2c27f816921b2
b29fda3f731eded85e04bc08fcbf47c003eb7f13e23fe7f6cfb09d49b6db3ca0f891b9fec53d2450e6ff9b0d619b9ec77811f022f0178c8007d67fe6a202b16b
9210928cd9ceb48a03104bd6c825745de6e7965b5006c185f7f322e045e0af1d01b6fd5f7b821bceec40689704550f2a208a2568016e29a414428a4c2bfee527
856823e1fdbc087811f82b47e0b7c1faaf3cebffafb95996659a662a95b22ccb1d834b880f82966303c5a9b4114fc4b9e5d836300b93a938db8e9d36d3a91464
a7d3e8db4236b4369bc249db8e61663ac66274b5d16f6d81116074654df36b6f8e9b3d7f7973ccc0725353533a9d360cc3a1ae2d7efab96eb4b4b4646cdad84e
bb37904308d3ee7076c6b27bcb6bbd087811583f23e081f51fb92eaaaa6a9ae6f7fb1545010d31cd2522d3ca8038973edd170c066140491b8804656d3bf32fbd
3436daa6a5fbfc8aa66baad6d4dc180a0555213545eafc11221cf6eb7a66b10201bfee13695304c3e14e5d3a3ffcd8a3679d7bee238f3ca6677f3e9f0f086e6e
6e06bbadec8fb12291086e4829718f4b08064248275abcc5193a72cb232f025e04d6cf0864f6fffae9d906ea556d6d2d580932827d903b0bf057d53590d9b44c
6091e417cafc137882c6f1697a3814f68742ae32b2829c6840515a9aea5b1aeb1532657afe4cd27148ae938994aaca4183063ad2f9e0a30f2e1875e10d37dcb0
74e9d277df7df7e5975faeaeae9e3e7d3a6eb8067106260bdd56665c2148c0b944e89117810d3a021b95f31e58ff91cb5d5656b660c1829a9a1a8cbaf9350c04
d282d13019d45654d033100828aa8a442a6a2014d235cda68261a41dcb06bf1561aac2a82d2f4db534083b6dc75b92f5b576acc5314d455ae1a01e8dfa033ea5
437ee8faebae3ceac8c33555b9e38e3baebcf2ca0913264c9932e5c71f7f5cb16285eb401b289341ab6a66682424e0f08cde46b8447edd76e9315e04bc08ac6f
11f0c0fa8f5c915028545c5cdca143078c26b33f98582c46b2ac2aaa695282a600edb8c00d2e276231c734a5a2484d57745f46b9b1b1be7cf5aa85739fb877cc
5123f61d79e03eb75f79c9c377dc72df6d37dc78d5a5f7df7cdd6dd7fefd8907ef9e3cfe8345f37ea8afad6c6daa696eac3652496a1d1f7df4d1871f7ef8c30f
3fd4d5d5edbefbeec031f84b013d6336e383a0f602ef1229b6699a4868f1c7036b372c5eeb4560bd8d8007d67fe4d2507fc8cbfe304aee0c7683d4a0e7b265cb
f8ae98414fa948c11f89422291a0eedcd8d838fbfbefc78f1bf7f4638f5d77cd35679c76fae1871cbcf7ae3bdd3efac6154bab96fcb8f4f9c71fbef9a631f7dd
fbd0abcf3df9f88377dd75d7ddd75c7ef9fefb1e70de5927df3cfaaafbeeba5595d62683060e1a34281c0ed7d6d67ef7dd77975d76d9b9e79e3b79f264c01a37
180b68a69592220a59be00a0215788dca30d2f029ec71b5f043cb0fe23d7bc77efded168b421fba3da108fc7c78f1f7ffffdf7cf9b37afb5b555ca4cb49b5b9a
172c5c38e58b2f5e7de595abfffe7750f5f8e38f3fe69863465d78e1638f3cfac5175f942e5f5a10f10fe85e70e0df068ed867f33d77daeaa87db73de6809d8e
3be2a0bd76defe82938fb8e68a734f3c72df9ca0fae51713de7afda51fbfffba63712143efb9e79e4ca6a0a060bffdf6ebd5ab1739353599891327befffefb94
b0172e5c083a83e6555555a4d29c1c7c5d84288f80e960376f0274f7c88b801781f5330219f8583f3d5bafbd223d857e7231f305d0118e2d6c4593e33e1c77fe
85e75f7ded35d3be9caeebbe2db7dcfab8638fdd7460dfce85790d35951fbdfffecdd7df70d1b9e75d78f699e79f71fa03778cf9f0add7cb17cecd55d283ba16
ed38acff81bb6f73cc883d8e3a70afc3f7ddfda803f6d967a7ad77d96ac888bd76de73872d371bd0e3b0fd76db65abc1ddf283671c73c845a71e77fd4567df7d
dde5fbedb24d3a565bb97ac977df4c6d6d69de6acb21975e36ea965b6f8cc55bfefef72b380c38096ebffdf6d75e7d75c9a2c5df7df3edf4695f72844c993a75
e1a2450d8d8d36ee0b015e433f4d28f317d3fb256544de1f2f025e04fec4087860bdeec177442a9ecefcf3d1a09910a66d3ac24ed9c9bae6da98117be8f1875e
fec7cb8f3ef6e835d75dd7dc122f2eee7cd08811dd8b22635f7cfcbc934f3cfeb0231ebef79e69133f8b57adea5fec2fd1c41625be03b6ec7bc44ec3f61dd66b
eb6ee1bed144d7406b8188e5da09a366a52fd9181189545d99dd52693595d797cead5f3e3b5db56ce1b44f62cbe6745192fb0f1b70d3a8d327beffe22da32f38
f2f0ddf7dc6df0eab20554419e78f2c1ce5d3bd6d4552f5abc2891484e9a3869c69733aa2baabe9a3afdd4934e79e0c107efc68de95f8622e155abcb6c2152e9
94611a9665525e871cdb1280b8633b66da4c1b48c8bb1dc7314dd3b651174d4d4d6ee0b8b42c0bb991fdb9c25fb624f8d6cfffd4f92fe574c1e02f256bc7af95
16ef34b8e3aac23010e45e7aad17810d34021e58ff270be70fea4b17aff86cc24440415154407bdefc79b366cf5ab06841616107cda78174a5cb970bdb0efad5
4fc6bd77d881c3afbc68d4a48f3ff139222afd7d3a95f4e8d8a14f97a22ef94ac78856a0db512715b4e2fe74b3cf6cd4d28d22d1ec245a21916c15a998622654
2ba1d9a9b0e6443427a8a435a335565db66adeac595327ce1cff5e6b75e9f69b0db8fefa2b5e7dfef131375db3c59001933f1b7fdeb967aaaad07daa5485231c
7fc01f8e86fbf4ebb3fb9ebb9f73ee39471d73748f5e3d354de773686d5dadcfe70b87c28661b8a0c6374fe2924ea5f802894e3c16f3fbfde03242455110520a
772fa9835351d1340d0b10b80c3aa380a64bdc4201fe97422e5d3be883da5cfe21d4dcdcecdae16b01ceb87c1be34ecd157aad17810d2e021e58affb9249a098
84daa0ee61a4d3504d6ded5d77dc73ec51c735d535df7ad3adfbecb977d792ce975f7c51c5aad251e79c77f375d74c993a2f15777a74edd8bd4b49415ece807e
7d7c9a5a55515e5c14c9cbcdf1fbfca029b095268b4d9b86914e24922ea552984f730ba051a4041f01bea01fa80ca8aa924cc46b6baa579796bef2d4d31fbef6
7ae9d7dfe4f803fb1f3462cc0da3efbce9864bce3f27d1dae8d3a5234ca1885973bfff64d227a1fcf00db7deb0df81fb8f3ce2c8fefdfbd735d419864199bbb1
b1a93516236d169247420a21c9aa757fd01708c1575655d7d7d7935c83b042082933ff7ecde4c993f9469a4effe49ef8f9c75d0887b18c4c55d596969669d3a6
5d70c1053367ce441fe2ae6b8abba0396a7f0871a260872831224183a145d2468cdbc67b8c17810d2b02eccc0dcbe1f5c25b72d50183faefb4cb4e39b9b9baee
8f8473b6d86cabfdf63920ec8f0ce833e0e9471f7fe9d9678bf372efbae5c6a71e7ff8c75973ba75909b0fe9d6bf774fbf2af3a26169a76babca9b1a9d9c68c8
efd3007f1300834ccb342d238bd7c0b461a4933f83b5100204b42d1bb8d1342d1408464224ca91703014f1073a45a2cd65655f4d9830e3a38f9a17cc9701df66
5b6f71c291878f7deda531b7ddb0f75ebb04c26245e9cabb1eb8e3b5b75f495a4955514d2b0d5ce6e7e6e5e5e6016defbcf30e5f2323e108e8964ea78590e031
2d6ed4d4d681e68c1e0c06e90240e3c0279f7cf2d4534ff9b23f0097bb74344d13f7d0410189f8f987c1b973e73ef7dc73df7df75d6363236aee5d989f55fe98
bf191d4360342ee106e3ba032187b805b531f01e7911d88022e081f53a2f1625055b989648fbfc543504596828183cf5e4d31fbeef911db7dba1a5a631d9d4ba
6ceebcd17fbffc9db1637b15e7ed38accfa03e5d7383be78639d9d8af7ead6b9b6b2bcb9c1e8df3b4723fc8e659a29f019e402654ccb364d3b6d9a86994ea58d
ecef9fa92b0084bbb66d03432e5996a5d8760ef04dfffafad2d93f7efec17b733e7ccfac2c53025ab71e25a79f74f49d636e1c33e6861d77dbacb9313671ca27
ef8c7bebadb75fafaba929ead0a1a5b9a9babaf2db6fbe2657efd8b123c6972c5d52ba7215851da8b9f14b0f1e0000100049444154359e34cc48249a9797178d
46ddd1354dc301909a2eadadadb801fce127426e8192f0d8814072927118b07efbedb73fe698637af4e841d5051d9491d311620af07f08e112762a2b2b191798
26d1a68dc733ff3116e48c450bb531f01e7911d85022005a6c28aeae3f7e3aa66d240c20c04e9b29dc521c919f13710ca76279f98377df77dc11475e71f1450d
95d5c37a75eedbb563bfee9d0a228168c0efa4530155e44582662a1e0989e2c27c5582f54007f9b20dac08a9903a1b693eea658a21c9642a91cc964312c96432
c5cfb24cdbb22c334debd8b62285aea93e5591a94454911d02bea06dd6ad5c3167e6f439d3a7a4cb96094e94b03e78509f938e3fead9a71fbdef911bfaf4ed76
c75d775e7ed9c5d3a74de1a8a8ada9b2ac747d7dddbefb0eefd6b55b6353a3cfe7cfcf2f00a9d3a6138986a239e140d06f59b6a228a03069b5aeeb5f7ef9e557
5f7d75eaa9a7e6665e2cf4582c5657570770130a292509380c84c3cdcdcd56f6eb625151d188112376dc7147ec30616ea1100e87d187e0ff406288c6c6464a2e
13274e5cbd7a356e3322c4106eeb326d3c971e791158ff23b02180f5fa1745e0c0a7eb9663aa52696e683112b6638b195f7c79ca3127dc7bc798558b970ce9d3
77d76d36db6c60dfeec5f94dd5e52df575e9782c1d6fcd0d87eaab2b93b1e6a282904f5382015fc0a7fb75cdeff7f1531415584ca58c542a9d4c1af178a2b535
deda1a73291e8b03dd6923054cab52fa343e646abaa6eaaa4cb43639e944d8a714e6863af347b5972f98fdc15baf967ff795938a0969e684fd7dbb7639e5f8a3
eeb8f5866bafbc503ae6cd378d7ee0fe7bca5695e6e546a18ad5aba9c6442291fcfcfc9cbc5c429e4aa7816ca8a131665a36356b3cf4673f333efef8e324da83
060d22ad46d3ed45be0c0fb9e0cb2dcbb2e06ddba6efac59b3e802a18026880fe392a2fc610f21c706363b77eecc5bc2a2458b385192c924af050821179ddd96
4b8fbc086c5811f8c3f6c98635edffd2db86c6fa65cb96cc99f5637d6ddd848fc7df7cfd8d979e7de985679f33f3eba943fb0eda6b975dfbf7e8d621124cc79a
8411f34bbbb8202f9d4a5a46ba7f9fde662ad1d86c6a8acc8d4642411f78ed07a975c05f07c56cdb49a73369752a6524932908c88692991c3b61180669b56359
02c036d3a944a2851cb2a13e120961cab68c584ba3116fd19cb4156fae5b5dfae5a44f1a97ccb75b1a9c58436b63a5622677de62ab0bce3e63cc2d37ce9fb3e0
e61bae1f7ddd352fbff07cb72e9de7cd9ddddcdcc490df7efbcdb7df7e6b3b028369930f9f22372f5c5b5b0bda0273006b55551519ebce3bef9c4824eebbef3e
12588249fdc1eff7a75229dbb62ddc1302980e8542143d8410ab56adaaaeae1e3870604343433c1ed7b23fd0bcb5b5952e28fc5144aa8e41ccc20c1f3e7ce4c8
917dfbf625bbff957d26f22b8977e94560fd8fc0c605d64049bbf4cb7562270337a66982268661b8b710ba0cad14221c08bffad2abcf3ff35c616e414134efd9
c79f7cf2e98735dbb9f8f40b76db71c7ce1d0a72c16061eb4eda4ab6aac24c27416a533a4e87fc82742a63b35b97125d53c2a1402814f0f9745591b6699924b3
b623a5e29210d2b61dd3b4806c00a8a5b939d6da5a5fdf505b53d3505f974a263455090503e170d09176d24c1996a16a42d784b00c5db1f2c2fed6daaa19933f
13e984506558933e9b2f87665e28307c8fbfedbeeb3696915a5dbafcfa6baf3af288c3de7ce3b579737f545585530187185408f1e1871f8db9e3deb9f3164d99
32e5b3cf3e2b2b2b23262b56ac203ee79c730ecca38f3e3a7dfa747c0322c9bbe9a2288aaaaa2ee3b664bb8aa2ecbaebae24bc14af433fffc705755d272507e2
5173c9344d2cbffcf2cbb7dc720b67902ba4c5be93fd71974b7c30b33f78a8b6b69616a19dfd07c031c810f84335a64f9f3edcc2315c4261f1e2c5e5e5e53883
906faa1c27301e7911f84322f03f30b27181f55a06946dcc9686d8e76c72c330c8ce92c924dd4109c7768c786ad4b9179e79ca190fdffbc079679cd5d25ab7d3
b06d4f3ae6682799b05371c0519a49691bd24e2bc202baa4908aa205fc415df719a9149240c0af80c9c29622537a16991456a00665c48e74b8ca90701c6e66b1
ca21a5b66c00cd342d97d2692b9d06e24dc73605306f3b5983aab4358e0a61857d6aacbeb66555a9938c0b4d512c531831c748e684fcc33619a049b1d9d04dce
39f3f4aaf2b28fc6bdb76cc922bfae76efdab9a8b0c3ca152bde7863ec830f3e30e1d34f498a070c1870e18517969494b8850512ea7efdfa0d1b36ecc9279f3c
e8a0835ccc955202948408324d93e8c1a498acaaf6eedd9bbecc0149bb043403c458e00078ebadb7eeb9e79ed75e7b0dcd6436e6c89b9a9a6cdb067369972d5b
46891c6ba4f6b4b9b999a20dd0cf8818a1177278926b781c60115db8c787e2e26284dcc555fac27be4456043898007d6999562dfbac405d0c0668680062ed9ff
ec761021100880413ffef8e3fbef8d8b0472ec84fdc4838fdf7cdd8d4ed218b9ef21278c1ca9029cf1262bd962a65aad74c2b10ce15860b19498c1982f148e06
82e178328500285155855b32f3135266886b488a6c03440b0952bb8e39b6edd84e3a954e73744080508a2a492295e497485b96e9d810604d3f450a80d8a7c890
ae35d5d5ac5abac44925a5a609c7b68d245684639614e517e60528a30cead7ebd251e79b8678e3d5573efb747ce98a6593264eb8ecd28bcf3ef3cca95f7c5152
d269c8904d7bf7ee4515d834cd679f7d9668ecbffffe00b4a669db6db75df7eedd85c8fc07b2d369de1f92543cb884a785a494b42023602a6586e7724da2ac6c
db363305d62fbae8a21b6eb861c890211821e6e032dd51e02e1d1545a190428e8cc1603028b33fe410eea9aa0a52135bee122184f4451f3bb8cd22d2228490d3
15c6232f021b4a04362eb0667fb64b9665d976062c5c44685b3cdbb641075a2464671515156cf8de3d7b4ff870c2d1871ef3c64bafe706c2271f77fcc1fb0e2f
2f5dd65c5765a532486d1a31db4cda56dab12d3a3ae0b0a2a91ad58590cf1f4ca60c402b100a6a3ab9ae2225b785ca30b0595e4a2990c9ccd2d017bcb66d5036
93569344036169c38052c9649632c56c339b5e9b8649de8daae238d44254e128c2b1d246536383b0d2420aa928b4a0b9f46b9bf4ef4d7e5d5351f6e51793cf39
ebb4b34e3bfad38f273ef2d0fdcf3ff3d4c4099fd65457b5b63401ee05f979451df2162c580068827454817372728410040ab0062ea98d34353571cb344d30d1
bd8bdcb66d7490c35309a1ec40afdf21e015a89552520d3fefbcf3b6dd765b428205aade0c44472e392ac0712e817223fb436e730065ab55c8b94ca552b42ee1
126ed7d4d4cc993387423c38eecabdf68f8c8067eb7f1501e57f35d0fa3e0eb8d0466dbe021080e3fcf9f3794f0777c00736fcb2c5cbae1875c5dcefe6f4eedc
f3ca8baed876d8e6d3264faaaf5a1d6baa7148a8d371c74ad996e13816c8e8806b424ad5af6801cb51a5e2336da1a8424845d37521c14f859f94429140b654dd
0baea5c2cdac4b023c7209f43133750f1c49a50d7009bc4e1829c348a4d271c34aa56dc312694b5ab6b06c693ba661f8fd3e871a8b22b9c8544228bff8542719
ebdfa747bcb9392f125cb678fe82393fde70ddd5871dbcd7f80f01eaf1a5cb97e6e7e6e8ba66a653ab57adfc7ae6379b0e1e5c585848d6fce1871f9e7cf2c93b
edb4d3bbefbeab699ae33880e0ecd9b32dcb72e198c3ac39fbef7c83e0d5d5d5b88d9adfef472199ccd491447b3fa28a584a499c4984e1e9c8a56118bcca4c9c
38119b048609330a8933a3a8aaca8a6076c28409a5a5a5e87324e00f3938bc699a0c4aa9fdde7bef75dde3bb287d91a7d39c7499cf06283390475e043694086c
5c60cdfe6f970002885b2c1b7bb88dc088afbffefaf6db6f3fedb4d3ce3aeb2c708a12ede1230f5f59be7248bf21a3ce19d5b5b864c1ec397e29cc446b4093aa
34214502d396108eedd8b6236c2155cdafa83e10d5b45d5ea40c53513599fd2952a88a04a63357422a8a22a514991fadb433bf4c5a0d3065ec652e6d9b0bd3a4
729dc16e239d8c25d209033213864d7e6d588e69a1c3440201bf60911549724da62d54dd56a563a515c7ecdc31df48c6a2a1c084f11f450a0b6ebbe5a63d76db
da4e3b4d8df58306f68784703efef8a373ce39bba2a21c772858f345912c9b4475debc79d422b0bff5d65b171515719772309fefb805a482b9e9745a55555a6e
81aad16814f4846f9748c931c5adbcbc3c3e0fc270695916dd3915162d5aa473b00971cc31c7dc74d34d944a405e3e7856565682bfe8d09da01986c1b8f49552
d2d734cd9292122a36fbedb71f5f41710c34e7e4c01484328b8bb2475e04369408b08f371457ff1ffd64abbbc43e7761c2ddedeced6db6d9e6eaabafe6c57cf8
f0e15dba74012074e9ebd3b1ef29279c16f685aa5657ac5abebcb5a9a17b97124db174d5d65490d7511421294608905a584e06a085e26b694d1a695bd3030073
229104cbc89de52f7e4ae65a2852b832264c0d24dbe294034ac367082902ae2d8b065ccec074dcb0126e726dda46dae19665e1bfa3c8989114d2b185634827e9
d809903a1a8e86827d7bf76c6d6e09077c0be6cd9efec9c7f979d1f3ce39bb53c73c4d538f39faa8a79f7ce2e5975e38efdc7322e1d0d8b1632977e0f0d1471f
4d25e4e69b6ffee8a38f2ebffc72b2e0ae5dbb829e64cd80f88d37dec82747126a30144004798169409360d29749659c6fef0fb7ecec8f9bd85cbe7c79434303
53243d3fe08003f6de7b6fe410388e2918d0f991471eb9e0820b128904c767b76edd10321c6e4058a366453e0e760f1d3a1423871c72c83efbecd3ab572fee62
1f098e919ed3ebbf20afab1781ff690494ffe968ebef608ea056c01fc95fd2760458073a2e5fbeacaeaeb66fffbe5b6dbdf5fefbeebfef9ec3234a28227d87ee
7b40b7e2c2958b17ad5cbac8afca48d05f5e569a4e2554552aaa501409612c3b5d2c4ba168426a00b4655a7ecda70acd489a8ad0a550411629d1b185b02528ed
506ad6849042643cc9dcc8e4e6c276f04ada52b185e208d5b615c7518450854d5d5ac966d369d3b4f893362dcb761c8b393801ddef5822164bd8e0bba2203733
d06eda2dcd91dc9cc6ba86824824a8fb962d5858b674e1aaa5f3f73e689f830f3d20116fb9eeba6b9f7be1857d86ef7bfaa9a75657565d71c515cf3efbec6187
1df6d8638f3df3cc33575e7925df1b57af5e0d7a028be032ccf8f1e34170b0bb5fbf7e6ea1196065761c18103c33fa2daaabab03434dd37415e8051c73496adc
bf7f7f0e030adfdcc20e0c000dce0e1830804c79e5ca955c92cb7317230b172ee49c80a7744ebe4f2e0fe11b87cddcb973417f4551b844483e8e9a475e0436a0
08b0e137206fff9f5c75846399a984cd5f422c5cb274cedcf97e9fafb1bee1ad375f8f275a96af5c7ec595571cb0df81179e7ebe1d4b1eb2d3befbecb05dd992
390d952b42aaed93663ad11a8d8484b093c924a063a40dd244e029954c38a619f407c2915c45d5f13e1c0844fd412369c8949a6834145b17d49605d59194234c
074cb57c8ea99b64c698108e04fe35dd51344b2aa650d2b6927694b4ad9ab66a59ba656996a53b96e2939436406c2366a45a8d64cab0b421ba00001000494441
543231eb537ca958d24818c14058622810b6525644f18755bf549544ca086ae1585d6b50fa4af27263952b97cff95aa8f1d3ce3e3e966899fcf994926e3ddf7e
ef838b465db464d1424d5157ad5ab56cd932a60051ee38fbecb35f7ae9258a099148e6bffd346dda3472eadd76dbeda4934ef2f932ff820f800b261204f4e1db
6a0e996909416e8bdc25301414261fa7230651a03e8e5950156c0d87c3a82512095aeeaaaa0a5ec31f7ef8e19b6cb249cf9e3dd1612024441ef84607839c1f7c
84dc74d34db1cc71525b5b0ba023a73b9a085180410231a24b78eb12b7d68930d22eb519e12e43609c13086a93af25c3f4a16432495fec606d2d3bfe4a8deef8
f0abeeee25b7081d6d5b1734dbf8ff278625fbd5a98903ccf4ff69b80dddac07d642388e954c6a2a19ab9d4826fbf4ebd7b77f7fd6b5b863a773cf39c7eff7dd
7defdd8f3cfcf0d4a95354a176d48ab6d9740b2795b4533161251d2b256d532135762cba408e103669ace348211430122c514887452c9952800a55fa7d24d4c2
48a67d7a102df4dca4d916962d1c91cdac25650bc711524088323a426672e58cf14c8a4d720d09c1974a55388a448f69705782d232db53288e8454c1b014c751
435b11968350689aed64b47d8a2e6d214d503fad39467dd992ce5d8b77dd7517c3b0ee7bf0a18b2fbd7cfcf88f85c0b43d6bd6ac5b6fbd15887cf1c517c13eca
4194b0a945904d93cf1e7becb14ceebefbee2b2a2a023199742010a8afaf07a38118e0203f3f1f9459be7c39e566925f52632bfb2f3ad202a32803e87c09a4fa
c117c5f7df7f9f16353a02b5388002adcfe7a3c52649f4dd77dfede6cb2eec22fff4d34f2970330aa6e8eb223258803292efbefb6ed4a85154ba190e8c401f5c
400e430bb5312ecfe5da135dda25fc6f23d79aabe6f26bdf723e41048149115b8cac7ddf5f6ad2176a93fcd2372c134916b1edee2f35db847f2cc379cca0d8c4
13309ab566bd5c09428f7e1501e557d71be7254f3fa801e4f9fd7e351b9254324d283a1415012b3c49f050400ff4ecd1ab478f1e3c586c78339db64c930f79dc
022368d1fc0509059c54554d2735566aea6b03610ce840a6e908d331a5a6d8128cb72d91f9575a2c788914c806edc167005b081b1547668cda52200462219036
03ddb663db02de160221e3ff9ae82715c5e7f70b29b9a728d44c903952d5cceccfa767fe2f0570deca4227881089844b4a3a61b4b2acaca5a19e5e019fcf769c
9933673efdf4d37ceb0307efbdf75e32eb134e38e1da6baf050121b0fbc8238f046d016e7261f63cbb8e6f7a40338102beb103cf40200e5b944b309430e2129b
137dbe4f82c5002e96cf39e79c3befbcf3871f7ea8a8a800f151c66940163bb4943820d09c4b268105bca226b3d34e3b5195e620413f1a8dd2d20be39c1fe79e
7b2e4e76ebd60d1f92c9246bca5d293331913fffb0d346dc5d27625eed120e409862108c334d9790ac2b618721dc5ecc9af0bafc3ab5f8802710bd30d8d6c240
c82118f796cb73f93f20c6ca3e7b115a8e8dffc1881be2105964da101dff437d567c3e17141499094838e4f70732550be138e002e9648f9e3d19b025dd3c64c8
5080009401830038d34cdbb6a528121ec4e42987d8540ee0e98093aaaef97dbe8054d4d595e505451d7c415f4bbc1953a168c814a6256c4b0a7272c8168ecda5
00ac9191ff02d636de40c201a6e9c4dfc026409a21db2d4b3b14a2192c73b7ed8f7b4deb380efb930d20950c4c2baa8a098442550c23c586f7fb7d5ce2307270
44d73521344ea3682490b1462f21928611f0fbb9dc72cb2d49a501d3b2b232a68f04e0a37c01c26ebef9e6f4fac73ffe317ffe7cf0945bb4402d88cce8914804
09d4b97367c6624478886f927c0344a2691a3a94a1e7ce9d0b0a23e46c9831630670cfba60f3934f3ee19040135cc66d5dd7c1651ca6f672db6db7b11c0c87f1
b3ce3aabb4b4f4c30f3fa4ccc28ae01ea390d4b3647dfbf6bde8a28bfef6b7bfd19d5bbcf2d39dbb7f088135ed12c187dc5bffe54000346ebb46600885cbffc7
adeb15ee41bf32d2b640bf92ff0f2e19fabf9fdaffc0cf3f6508e54f19757d1b74c59225a4696d5ed98e4825d396619090aa8abacb2ebb1c7cf0c15228613532
70e040b64a3a9d368c9400e10058e128aab42c93e7cc7178d21c070c26d9158a22754d0fe8be20885edbd052d2b5b3e9a46b1aaafc3e915f98974a272d91e99f
416a47580efd32486d0b3323766c05b8c515c726a77625d916459b811c61db0c276cc7b15c2c475de0137f68c91aa5b06c9bad085c8a2c4cab9a6adb367d8514
c9cc2fa1fb7427fb135282802a6a429059477322826c1d8fb2d692a91478bac5165b50b9a6d6f1e5975fd2c99f45705e5d37db6c332a24871e7ae829a79c425a
fdedb7dfbef5d65b64d924b07c6fcc8c2e045f023b75ea8433e026c08ad5bcbc3c8209926281ea07c50d84a6696201863360debc79757575e4c59f7ffef9f9e7
9f3f61c204fa620d68468193838275f7eedd392ab0801a70cf114209e5d4534fe51328365106eba9bd906eb3be8f3efae8c8912329af63818130c22c5cb27ffe
59d91f77d7895ce05bb3fdd9eaafff5e27e328bbaed2bac43241f0dc5a27a20bc41439ab20fa327d243008f192369d4ebb2dc2ff6fe21964087ca085e7c12086
3c24b8e4d19a11f0c03a1313be6841e33e18f7d0c30f3536b5500366ffabd90a29b755a18e3c72647e5e3eafea20148f1440c693cd86e1d98207952dcbb46d60
9407cfb133780858f2d4699aeaf7e981a6a6164d155dba74aeaaaa688819b979e148346867f53368ec082743f405e301f09f326b70182b120ce636d08996833a
d62d877bc2b6052382ef08331a2203eaf82b5cec86c3224e0402a4f64ad64fc57232de91c1c713b15432c974d0918a642ef0321432ad0418a7eb1afa7a3018f0
67cac439d168494909992f287cfdf5d78389b66db3ab19c2344d0077f0e0c114b5b94bb5e1b0c30e3be2882338e1468f1e4d55041d32e8071f7c900f928c0204
bffcf2cb40333c46a89fd09da10162348f3aeaa8f3ce3b4fd775f268eacb53a74e05e249a2972c59f2fcf3cf4f9e3c99a47efefcf900cdb6db6edbb163473e69
1614145096c13813019a3924b0891a85110c261209f4913cfcf0c3cf3cf30cd9fad1471f7df2c927bb43a0f04bc2827b896feb446eaf355b82ff4bca3e2d19ad
75328e327d7cbecc675b3c24684820cbb268d789b0e3129ee01807300c12185a0c7249645c42b84ec6ff03659e4cdc60528c05cf63801bee7305e3d1af22c01e
fe956463bc8ce4e5353535911e5e76d965ec6742100c0669a1583c964c27fd3e3ff8d2dcd2ccf94fc995e7524aa16a1a8f5a96a4659bec2201c2f1e865080e0c
d735cdafeb819aaada928e251d8b8a972c5e441e5d5498e7d8a64f57815f6153ee5024f8ea38d276a4431e6dd3191b19a4ce723459cbc034e4d8c2b1f91f3d05
7d1c4700e7dcfff9af0cfbd39f8c1145f105fc02771d07579140c232138978cac8e4cb18c75155550241bf30d3524a0a1a1c5dc8d389783265688a686e6921a7
a616f1cd37df00a304072205c620f92cf848951910bce38e3bc0629051d7f56db6d9060950fbe28b2f928c8f1b37eee38f3f26c81879e59557cacbcbc976416d
20989c97ba07e50b4a1c9b6ebae985175e481ecdb9c8881452805a9ca18841f71b6eb80108e6d8401f097bfb965b6e21e3e69080219b7efdf5d7bffefa6b268f
03d3a74f5fb66c198b4579044007bea9b1d0259148bc93fda9aa4af60d01f1b4bf24fc5c2762caed12f0c761964aa538de881b361985e160d689389c98140b47
2fde367814b1c38cb85c27c20742475f5a8c10793cc432f84876829c964b9778d4d7c9f87fa08c03b8c18c7891222c44097f583bd701affd5504d612ac7fd5eb
2f78d9a57b77c0e5b8e38ee3cd1df00b85b3455b9257217cba2f6da6818f803fc0e66793836e809aaa0256fced22a1ed80a292ae20688684508454a5d054a937
d635752a2e8984c2ab57ad5485c88984d3c9845fd715472a8e226d296c18294506ac05400c0283e102f4168e904248272311fc1cfe2013996b476406a545e6a0
05bec2fdcca009494592b6086c676e65ee61cab16df6bf69a6155e2284c34d184d53854e1eed0483016a143ac79514fc4c5bf87dc80538cba6c21a78c7ccd957
1d3a749052020163c78e5db16205c08d3e0a1827ed054d2eb9e492134e38e1bbefbe0b87c3e0f5f1c71f4f311ac0bdf4d24b2fbffcf2a79e7aeab9e79e3bf0c0
03f90008dc5f7cf1c5c0f4134f3cc17625ce00ebdb6fbf7dcd35d7802024e61437ba74e9d2bb776f4a1fdca5c672d2492701e8600483d6d4d49038736c00cd74
c71f8e5e86b8e0820b286ad31727793300377d3e9faaaabc011c7becb1c8a1d34e3b8d166a63cef8837ed4f729a343679e79e6e9a79ffe1fdbe71ce285e6aaab
aea2ec4e88709ef78fffc047e608e1064477bcc237828f351824b41c96ee40c891fcbfd231c71cc3284c8a021a1fa8792a286ab1462ca8476b46405953b4114a
cc64525816780128f4efdf3f8b519930806bc160d0b233ffe10b20834b0e7fd2105a32260774168e69a679bc2ccb042a81b06422414a629a562010cecbedd0b5
4b8feaaafaba9afa3d76dd63c19c79ad8d4d8501d9b96371c7c2c2e6fa063b6d39862d4ca9d840b6501ca14a475584aae94251adcc3f53874a861c2185a2d832
7b1a64b01bb476b23ff01aecb5e0a9503b888510522ad99f695978cb0b267d2dcb2291f10181c1005aa451f1b8d1b16371341ac9cbcb05acf15fa493b6650683
019f4f572467872384d05599320c20f280030ed87df7ddc1568a0f5439b6df7e7bd267983df7dc73ffec0f1e9de1c387efbbefbea66992c9eaba0e4f6acc51b7
e38e3b628dd09114dbb60dbc22a7c4817b04104d3ce4eb22d9f19b6fbe49b4f19c499050bff7de7bc3870fbffdf6dbafbdf65ad079f1e2c580755d5ddd76db6d
873f52ca40200076efbdf7de4b972ee572d75d773de8a0838075c6228564a6d16894cc976398c2fa881123f6da6baf61c386e103e3bac4e9e21283428cbe4ea4
aaaaa66958600a9825c69c7658e07ca2448e57b8c15d0897c825b9b54e44d59e33ec9e7beee15d8145e4a5843c941587270e100c961905e3f8cf65bbc45d3c44
8d130e3fa9e673004f993285121627281d39863959f950cc4bcff8f1e331c2d40811471d23d29141d15927e751a63b734f269318c15b245886e721c1380b8490
15fce8a38f3887881ecf89476b46405953b4114a7822057f14d5ef0fe8baea46c0e203a3cb655b1e53fe765b18a02d83e919f004d120648e65996c5a9fcf2f25
e6f46020a2aafe44dc28c82f0e05a3f158bcb6ba2e65d0d536d3463a6daa5253a5ae081d88ce52061f19c2768429a82f0b4b2ab6908e5432d9af5434dda7e11f
39b0aa4a7e22e302fa4ee66fc1cff5c36532bc14a088aaaa1945803e6b3ea3eb387575b54208609abb20b5a228304820455518c1c91c455cfd447c45042ea960
501d26e17de38d375e7ffd75ea0f6fbcf1c66bafbdf6eaabaf728b167aedb5d780d775228c4098fde0830fe8f8e4934f5e71c515a4e114a6d9cc944a9090b693
1a57555591ddbb5b1d87fbf4e9e3380e28408e4fde0d6a137f123412760c7ef8e18758c31ffc84c13ece938053994188ff08ff10c232b93ccebffbeebbc481d1
21a573a0930000100049444154f0eecd37df444e0bfcbdf0c20b0407049c3469d2ba0e8aab0c81c1bbefbefbf1c71f7ffae9a7e119c89d23d928433310d3642c
46f92dfb74a102c4f9478b05a2411c20f491d0173f9143840887c78c1943098bf81349ca4d8c8271e4e8af13e11843d397cfbf1c0f582350cc8879312877210a
593c6360fa4f0fdc7ff0d75fbd8b07d6991566c367fe12594c133ffd0043e410d76e0b033919147380504097cb4c1fe1b8bc65592088a6e952a842a88ea3b4b6
24cbca2a0b0a8a6d5b565456c72c2712167ebf8e26950121354768b6a3da36242dcb21d7489b66cab2539643ce6dd84eda11e96c6b3a4e3c914c24812fc3304d
db66507c54185164bdc97af2b32b1299e097c12f3df38f214a051129b5839a6da557ac580e5352d289eebaae6bc0b3aa0aec49a1aa0ad98d6d5beea41cc71142
e8bace3b07b0c85667a7010d6cbc37df7c13bc6013ba9b9c169ecdcf565f27a20b104017b08c1478d0a041bc8c83aa18079b4064be25f0be4c3e78f0c107a300
58b3abc925c9cd83c1a0aaaa246b7c841c32640898bed5565b298a02220046f8839f18072c80060642420bc130e21f428f3efa28e8fcecb3cf02a330cc82e497
97896eddbab15adf7efb2d504870188bca0f04b34ec49780a2a2225e17985ac78e1d292531293eb782984c8a7139cc982ca320a7fd2de3dcc53d9ce4cb2dcbca
6b0df92cf5ab49932691d5829828f072c35af3cec45b4bbf7efd780142ce1b270b415f709c48fe96fddf9283f24033ab49cc5d6fb1c38838cf49809c95e52426
62e4e0448ce7cda33523a0ac29da08254ab626eb4edcb20594362c5ef75c098ff5af18f7328b6500d9cf241d239502448454c291687e5e876824d7e70fe9be60
71c7ae86e5d450f71022373f276d5b758d0d9623215ba8b6d02ca19a8e3449a81d075026a1864ca9da4a861c559319d243e1483014f2f329d0e7075ea564f9a4
63ffec4edbdf64d059e7a494c1603040dd835b5c4869db196df603afc08a22d81e8e63fbfd7e5505dfa49082bf40ee5028e86a8aac1d701e64e47595cde61631
296e526a84786f0558290db711971494d689e84bc11a44c61a45558ad13037dd74136fca0c070cf12d0178a506cd8b3c3bffef7fff3bfb1cd4de69a79d806fc7
71a88f2f58b080c20b38ceeb3c3c991a3559ac618adaf1e9a79f8ecfd4d029c8620721c5df7572f27794310531058acbd827b56746106e1f75d451471e79e4c9
279f4cacaebefa6aee32cddf31d5ee2d02427997964facf7df7f3ff56b6674e289273222e35271662c3a52f985983577db25dc408d5e44f5b0c30ec3378ad768
12162cc02339e2882368212e3903789d225c384f2f8286da7fb0be0cc7d0ac05a363019f695d8308f1992566d5485f7814219e3a8fd68c00bb7d4de14627b10d
c3328cc6a6c6d295a59444172e5cc46e5fb468112800110e5ae8970cfccfe464f35a07584387e28670642814f6f902c9643ad61a4f9b8e16081b8ed2144fc41d
610847f83435e857830153514da901ca96a2d9aa6e6bbaa3a9b6aeb51a462c6dc6d2e9b861264d2b65da86e518a6dd9a48c612a9642a6d18a665da58524057a9
c0e04cc603fe92fcf999a40c85c3e4c9520a292552937c59cad6d6d6f2f20a4a306c0f9265f01c1b16657745414bd7b55028e45896c8f42019179aaea9aa9a93
93639a665d5d5d2a95f9c71bc06ea01353e03812361b2d271c979c58eb44202c29155de8cb294266fad8638ff16170e4c891c01315e7871e7a08402141bee38e
3b7859a6fa4c02483998dcf0a8a38eda72cb2d99dafcf9f34939d9eaccc8e7f361106bf883871c6c780eef0a69191162c43f846436a49825260cc714486f1f79
e4912fbef882a70837708fd1091d193795df751d9443ebebafbf26371f3d7a34a1a0accc1cf1bfa2a2829c34954ab13a0ec7bcc9c797a4bb10acc59a64db3ce9
06a1a0236f489c7f5f7ef965696929056b86401f3f69914c9c389168137cd26a6ed111ff9908b3835f57fff1962e96653134b1c2439e1c06256296951122214b
600a4c041f3c6a37021e5867c2a2f87caacf97979bd7a9532780a0478f1ea00094b997c5e05f31ee65b67511d26d8594025c000123e1a84ff73b4e46e00f84c3
b9f9e1bc824841812944533c96b44d5b535b52c9c658bc311e6f4ea45a9206009d30d349db4a514b0904d540500f867ca130ad3f14f68722817044d17455d315
b26c4555a42a1c296c29185cc8ac33ed34c0aef40784fce9c74e43891ddedcd2eaf3696c8fe69626c01a865d2a3023a5aa69c160d071047d5086e16ca0a3a228
cc8e5b002272882e6c33fac243aebe655928af13857ffeaf350140ec6a4cb9dd39324990c9c280e66baeb986ec1288a12040aec7f7c3afbefa0ae0db6fbffda8
c6505d75bd62050114d72b1cc6255ab0db4501e4f178dc75d81de20f69c1207c86dc89c0301c052818c672038244d7755afc59d74131929b9b4b770c7212d0c2
b3b2ee94b94bdcf001cbd8673824ed121db9cbe8304486d5a485c78e6bcded8502d68815470b1274b84b0cd174bba3b0ae84c30c4777e24f5f4c21c1382d6e63
1c61329944815b1eb51b01a55de9c62674d299ff1208b3f6fbfc9170301cf2f374f2182169231e2c785a08264b0e489e65849b5c037379f9f9a0492412d1759f
0f9c8e442989b4249295f5f586434a2dea5aedefe7ccfef29bafa7cd9cb9a4b474c9ca95cbca56af282f5f5559b5aaaaaaacba7a754d756b3209c592a9582a95
fd3f1548270d2365a473f30aa23979914834180c6bba4f515490d4b21de122b6f8f58f6dc63e947aa6662d24482cd812302d2dcdcc985ba44bcdcd2d306c1290
57704f48a1aa4844e6e7d0f0475132356b60940dcc969332630a46647f0004c0044e81e33e9f4fd733908470ed0937b29604dd2197a7651518911239d5031231
12bdbe7dfbc2330b5eabb7df7efbce9d3be3065f17c9feb2fe8b9696162474e43d00af980853e370c299fcfc7c2e312ba5641408e11f420ca7102321180bfb10
9004f4c0b8d4f6cce039b4ae836284638950e03963f1aac1700cc194893684026699117284b4ed1291c1026ac4019740645abad3d21dfbd871090f5d063bdc75
c742e2ca69d7897872880c43bb844d88e1b8a465681c83708c2563148fda8dc0460bd64ee6f51ea88384482653e4a75248298469d90d8dcd4b972f9dbb70bee5
381924cc24b0fc711c69598a692ab48e2d1d4b4a2acb59522deace528be475c82fee1488e6d4b7b62c58bef88779b3667c37e3f36f268cfff0adb75f7f7ed637
5f3aa648259c05f31ae7ce6e58b5d2285d5957baaaa67455e5cab2ea55abebcbca5b575718e595c69419a553be5a3665e6f2295fadf8623aedb22fbe5af2f9cc
c55fccfc6efaac1fbf5db864e1eacad5cdb126a1a482213b9adbaaea71d597547c06247d864b8a9e5674a90784ea736c4a25aa74242484341229d5119aa2a452
f14422a66aa4d8d2483b426842a828e89a22f849a2c25f196223f1175b94bd6d5121111960a2e048159282267558b25d5a8a155c5ebb8e3f3a5e7df5d56031dd
0f38e000de6cdccdcc26670f3b8ec3d7c29b6fbeb96bd7ae24dacdcdcdbca17322eaba0eca53a7a66642668d7b6010a88dab0016e806c4249349b080ca09356b
6a08d75d77dd15575c41cd17869ae93abaf99bea78beefbefb323ac3e106ce7354c0f0a574efbdf7a6a64cfd1de2e500130c4dbb4ec4bbc5ce3bef8c41866052
1c484c908560205e2c6ebdf556aa4394cb09236639cc68db253e78d285a8d29d9395b793dd76db6dc48811c71f7f3c75641cc30825ec830f3e988fc9d867c436
6268bedf7297f254bbc67f4778e38d37f299810783c85373e772afbdf6c20129659b7d969257a2b64b8f593302d93db9a6f82f29018b1c47fc0b51f685443092
2384960132dbf2a94a59f9aa4baebc7cf77df739fe94532aab6ba52d154b04fdbae5a4f45c355814482966b4b0c009f82ddd2783d184ad35249d9535cd337e9c
ffd1e7535f7ef79d773e1b3ff9db2fbf5f32ebfb653f44237a499e956bd70de9d6618b5e45db0de8b4fde0aedb0fedb1f5909e9b0feebff9e0819b6dbac9a683
060d1e3868f3a1c376da6efb3d76dfedf023763fedcc43ff7ef519d78c3ef7ac0b8fde6dbf6dbbf42f5673955965f6cce5d69485b14fe6d4bc39a3f4a52fe6bf
f7e3dcaf2a6b4a6da531946be577328205712d9af4e5c67d39f5969edba54f9fcdb6955ad449d8c25283c1bc802fe0f07db3351d704434e06b69aa6b6aa96f68
6e0a470b84083849275357b1ad1edd3af10838998f9119bc26662e40839bc964926c88bb003760c4dee31b1450cb56672b025b5cb233d789e80e16d3f209ebd1
471fa5607aefbdf76ebbedb6a47e524a8663dcd7b2ff44e0aebbeecaa0cf3cf30ca50fbe2e0028cb962dbbfbeebbf1679b6db6193060006510dbcefcabf09148
0421ddd1e9d7af1f1006e471a200f7f8c925e8b94e4efe8e3227019ff5188b115d2a2e2ec6abe9d3a7bffefaeb4c0d28e45463769c467c7efc1d53eddec2e797
5f7ef9f3cf3f3fe184135cfbb46e70f8ea884dec331d775e0cc734815dd0136bf0c8f92a387cf870609a55ebdebd3b97bcaff0a9f6b9e79ee32be2534f3d8532
1ed2eb81071e40c2f947cd7d934d360143190b02df394431055e63769d88530aaf204639ebacb3e8cb7900fab35258561485878a9cdae7f371e93e69301efd2a
02caafaeff9a971998fee5ccb8e6d26d6100702793554ba12ae49562f2e449e3c6bd176f6d7dfd9557674e9f29d276d817086aba6da5ab6b2baa1aaa4acba95d
ac9cbb6821a58c0f277cf6de279f7efad537d366cdaf6b49c42da18622f925255dfaf6ee31b05faf417d7b0ee8d5b34fd71ebd3a9774e958505c18cac953fc61
5bf5a785de104b3526a064632259174b5637c5cbeb5a57d7342b81a83f929fdfa9ebc0615b1e70d851575c7ff333ff78f38349533f9af4c6b3af3d74d94d17ec
7bd4f0c13b6d12ee96b7a421fdeeb4d2e7df9ff5ea875f7e326de6928a9a941a50a2f9662092d403c376d859edd845485d38aad59a4837b7a452147cd81d7aac
d59152288a30d286ed58f1442a1e4f8acc3f89e208c7d25549245070c4effda4fc293392f25f18751d7fec52c7c90c95979707cc91f19d72ca290f3ffc30799f
ccfe7002a0993d7b366a7dfaf401a64927274c98306fdebc6eddba7160a0bf64c912b24ed4d0a1135d5c7211c1e57f2947b28e6efea63ae7013105ceb009e136
e9276703a5219738397ec9fca6a1dfb84177a6b9cb2ebb8095001f5162148246ebd2afe6c52dde48da8c7137180c92ecf386818537de788396549d486296ea10
46a2d1686e6e2e03d1b1b0b070c71d773ce28823383e1994bb2e31474e0826d266792d19b7bbdbe28ccb78edba4660e300eb9f9084e0b85cb69552b8440c3495
0f75e4914d2dcd8669ecb0fdf6bbeeb48b93b6a42dac7832a0e8b1862623166f6ca97debb5d76f1c3dfab1e71e7dfdc3b7667c37b3a2b6460b047af4eeb3c336
dbecbbcfde9b6db5cda69b6dd167e0261dbb748fe41508cd1f37acfa446a4155f5ec8aea59e595dfad2c9bb96cf98cc58ba72d583465eea269f3567cb960d9f4
054ba72f58366deeb2c9b3167df6dd8f9f7cf5f54b63dfbfffb1672fb9f286634f397be4f1a79d76cec557df38e6cefb1fff66f6a2b40ceeb6cf41378db97fdc
a753befa7efe27933f7fe9d547494a19220000100049444154cf38ebd09e7d4b162e6b7eef93d94fbe38eed1679ffd64ca94eae6167f5e9e304d8e20252f5ff1
070d66a8ea52d585e66b8e710639fe60306d3aadad2d692309d9e9a4639b8e6db1db0301414544aa422a8a2324b15b4b9252aee51e6e5323c9a2976ddb6ecb40
a0c6965b6e79f4d1470322089118863175ea54de94b7da6a2b2003e0686868a024821005d4b8a4369d4c26016bf411d2c25b96050f7109b531f06d0efc970c36
1985b1403a6aca94260e3ffc70f8366ab38fdb50dbe55a32b88a715a6af424d703070e8427208c0bd3d6b6318c8b656ed14230e4ad54f6efb9e71e8a3fbc8200
f7c49c33862ef5f5f5284068f212c391c35ce0c16ebee81e75d45138ecde85c10dd7380a6b4f747789e160dc16c6a3758a0040b54efa1bac3268f31349218590
b28d40a2d2d5658b972f35851d894657ae28ed54587cf7ed775c7cfe851fbdfddea6fd067ef6c1476ffee3d558b24915a2aaa2bca2a6bc4ba71e03fa0ede7ee7
5df6da7fbfbfedb557ff4d375503c19aa6e665abcae62f59fadd8f73bffcfadb2fbe9c3965c68f337e58fcf5ec153f2eaf9a555a3d7b65fd82f29665b5a9954d
76454c54a744832dea0cd1608a464b3439a2d9c95cd6c4456d8b5d0f355b5575a945cb6bbef8f2c7975e19f7d0c3cf8dbae8ead34e3f6be491c71c76f891679d
75ee73cfbfd4dc1c1b3a6c8b1b6ebaf51fafbef1c1f857c7dc75f98ebb6f511f77de9b34ef8e87dfd873c48833ce39e7dd37deac2eaf308512084703c188eda8
8dad8994eda41d59dcb94b28ec67bbaa8ab0cd9465a61c8bd4db0e8732ff3cf74f482dffcd4322a514d99f94ff64e4bafcb2bd05d801298a0264b81252d45ebd
7ab93cedfcf9f32b2a2a36df7c73b26f5063d5aa55afbefa2ac8457e3d78f0606a2080751b84a14097dfa275f1eedfeb92b772d2e03940d6b3674f6a358ccbb9
8210c21308491bfd7b8bffaa414762525b5b6b9a269f58a98f83bc08211469dbe85797c8db86e63ca3120d6a23fca55a410115306402f0e5906609006b06ca88
8420c526018747c85cdc8eb4ff0161a48ddcee6d971eb33611f837fb706d4cac8f3a8ec8965adb712d7b473ae29f640b194f253f9b3ce9e557fed1d2dad2d2d8
f4c5c449853979979c7741c58a55d75d71e5b1478e1cfbf6abf95acee6fd36db61bb1d461e7ad45efbef3b60e8a64ac0bfb2b2e2877973a77dfdf56753a67efa
e58cef162c9abda47449794d4563a23125128ee0c39ef4ab71470081a6224c55585a864c2dc3a7a530a4482bc256059a1658a70b9f5fb02a9a14115de487447e
50e4f8456e8012b3e0fb644b637ad5b2aa6fa6fff0dc93af5e70f6a5878d3860c4fefb1f7ffc892fbff6a629d4fd0e3ef4d1a79f9b38fdf37b1f19bde788ed9a
4deb8d715f9c70e6a5078d3cfad6bbeef9610e9f4c55c517f9f6c7f98c1bccc9efbfc9e04e9d4b5ae3ad9a2a12f11661a715690b6185c2816038c479e6289a95
a9eae39958f3d7b6e560dcbb6d8c7bb9962d40f04b4df0824ba0a1a4a48472330c97502c162b2b2b030d81152ec1e5679f7d96d22a65569091ef7848c0264093
bb30b42edfe6150c84fc0f279cc42bf27a0e92214386603f1c0e236c23e6d8c673779d888ec028f50a9c87860e1d0a98324178d70e8c4bee252d0af44287964b
080bc40737e05d228946019e93a04d8d88a1c9a9833c1e8f93cb532a41c825fabfec8e649d080fd1a785603c5ad70828ebdae1cfd6ffcfc7777e06701800a98d
b8ecd7bb5fb7ae5d572e5f515556dea373d7554b965f70e6d97fdb7ec7ab2fb9ecfb995f0fecddfff0fd8f38e5d4d3f6da679f9ebd7b03a933befbf6d32f268d
1dffd10793267efef5ccc5656509dbf6f9fd29471842984260dc121980a684dd9ab284a33a8e2e20a13b90a3398e22b219ab944255149f4f8f84fd0579e192a2
0edd4a8a371fd069cbfe1d07f7ed34a047a741bd4ab61adc6bd76d87ecbdcb36c3771ebcc7f6fdf7dc61e05e3b0ede65ab9efdbb04fd96dd5253f7f9e4afaebd
f6deddf73a62f7bdf6bbe4ca6b66fe307be73df779f285971f7de6b9cbafbd64d0d0fe33bf5b71c34d8f9f70e269175e70e9334f3dfbc9a429b8daa557dfa22e
dd82d11ca928b663a78da4e493227e49190a0583c19010c2213afcf5bb2465fb50febb9dfee52630e75e0319a00c08022824120998829ff33e2933d51540990c
113447812e747ce79d7748a8c78c1973e79d77220165b80be32ad00b1e6a63e05d5a53e2caff83168c360cc31d97f20260d7d2d2827d9c8170d22520cfa5751d
825e74c120a31013b2637013cbae90764d229268ba1ddd50a0836378826f75757544120bd8e42e2d968166ccd20b4d080ba1508849d1d20b094b03acc3fcf7c4
88d07f6f67a3b2a06c24b37531e7572d971011b04deb80bd861fbaff41efbdf1f6c81187de7af30dd33effbc537ed1cedbef74fed9e79d76eae97dfaf6abaca9
f962fa971f4cf8e499375efc76f6ac95d5d580b2a66b815048f3f90d47b4a40c0b745314a9fb24e9b1eeb7a56a09325515b016b6221d4d236f96bea0e60f6bc1
a816e855d26540b71e037bf419dcbbdfe603066f3f6c8b5db6de6ecfedb7df6ec880bf6dbdc901bb6e7df8f05d8eda7f37da11bb6fb7ff2e5b9d75ec21671f77
e8e9478d38fdc8032f38e9c8eb469d79d3a5a75f75e169c78e3cf8b043f7db77f86e9dbbf4f8f89389238f3977e7ddf63cfce8e316af58b5cd0e3bdf73df432f
3cffe831471db06259d5138fbd71db6d777ff7e3424b15ddfbf4af6f6a2daba8f20732b81ccdc9c1771051a86ad01ff03305726a8b08f190b40fc7ec378800ba
ed2f19f8ff8c3005810e64a6a083f1f37f4ecb711c84e01477810f8c53784d2412e011b002fa949696720bac045fb80b06d1729716392dd4c6c0ff81e43a891b
3e9f0f3f21400d04ff0387c01466198229d072863116429710aec9102ee4b4e87397ee2e1647a351aa28b4dc424e0b6a1358a24ae8e882107219ba2064216809
2646b8f59f916bd06dff330b1b792ff6e1461e014108ac84f1d4438f5f76fe45375c77cd8fdf7db7efcefb5c74d685e79e79cef1c71e5f58543cf5cb2f5f7df3
8db7c6bd37e99b694b2a571942b6182990da1282ca6fdc48c70c834bcd1ff005c342d39326f6cc54dab21ce9085548550ac928e4ad8aede8520d6abe6820100d
84543b93729366fb840ce95a4e30589893539c9f376450ff41fd7af5ebd5ad6f8f2e03faf4d86cf0801db6dafc6f3b6c3bb04f8f6d371bb2f3365b6e3d74f0b0
81fda04dfaf6ecdea9e3e64336df7ebb9db7dd66c76db7dd71c488430f3b74dfdcbcc2cf3e9d7eee19971e7df4f1575d795df9eaea23471e7bdac92717e4f856
2caf8d2585a3297945254b56ac5ab0a492d34568bee28e9d84a20a551342eaba4fd3f4cc3f640e568b75fe810eeb446d10001c007ca47e809d3b2a59338c9492
169b7c78a42d2f2f07941b1b1b69b99452ba68a2657faaca7b8c839c2e18e42e4cbb84ce1f42393939201de8cc44f09c110b0a0a189a03a3cd3eb75cc29336e1
5a32cc945ecc8bf9c2545555d1914418be8d18146abb44d9e509097286a6a5bbdb914beee21ed1a685b884f099d625f4416a4a4ff4429f8e98829826fc3a916b
b0adc5721bffd764fe7f66a5fcff98fdb3ad029219fac90d1e354ad88e239a9b5a332247b0f521cb12f178faddb1e30edbefa01bafb87afad4c93b0ddbeea62b
479f7cdc8903faf66f6c687ce79d77afbdeebad73e7873c9ea958d46c252f484a0d001b805345553554d517545d7fd81a0ee0fda4289259259dc96422a42d3a5
cfaff8033aade4487014e1d88e91325a5b630d0d4d75758db5c9446b22de9a4ac4d246c23492c9784b4d756569e98a458b9794adae68686a696e8d5755d72e5d
b662e1e2254b962d5fb870f1f73ffcf8f537df7df3edf73366cc9cfcf91793267d3e7dfaccf7defb60ec5bef42efbdfbc1b8f73efc7cd294f2b24a7f4063d6f5
952d5326cfb8e6caeb8f1e79cc0bcfbe689b22271a1042b4c4ed6b47df74fe459751d5292ae9ea0b45730a8ad4dc0291b685c0eb906df162a0e981cc7ffc1afd
76c9b22c99fd294ae641e232136a4154e34820b6342de4a6c030a06a9b103e9d4e23c4469b7dea2f247de47148481e2118cc021918013bc00b3a224702c35d0c
bad884354c353434c020470818d197963c1d093c0a60103cc4d0f46d6d6d8571094d97715b749814d65c42485f5a9718dd6550e380a1458d4161203c84771568
19d7256e71096199d161fe2df10e81e70cc7dc61727373e9881d242e83052e5d42c19d453c1e075811d28ba169d1775d6a6e6e765d458804426d4de22e6bc194
5170bd4542d819ee77084dc6a5179ea0c6923116128c3004125a9683bb301ead7d04327b6cedb5371c4d07571d8727394342f0ac0297222f27a2384215c2b184
b4c5ca65abeeb8f58e538e3f79e6b42fb71ab2d92d57dc38eadcf37b74edb668e1c237de78e3defbeffd78c2f846abd5168ae2f3014bc2a785f373730a0ad2b6
130a47f3f33b68ba3f9e48c693a99491d641e500f583a0ee0ba83e5f66480637cd743a951952150e6303d892c2b0b044866a9a9acb6beb9795552c5eb16ceee2
793fcc9bfdedecefbffe71d6d46f674dfaea870f267ef9f6c793df9f30f5a3c933def978f20b6fbcffeabbe3ff31f6c3175e7fef997f8c7dfae50c3dfbca272f
bcfac9e42933a7cd98f1ddacd90b172f2f5b5d535fd79a88a5ac942df839423a42d802984e1bb69134534933100e17752a6a8e27172eaf6b8e3ba5e5358b96ad
d282b94e5a24e8d7d8c2d4faf5edefa4cc7422ae6abc1960025b6b4bbc53a3caecd9db30ec555dd7612076328424994cb26fd9f9087f87dc1d8e029b1f0c8ac5
788d3146647f07ffebefa0830e3ae69863f6d9679f9c9c1c5009aca457661584201fa73b978c488b63b4e8d0e221c7832b89c7e3780e8f7bdc85a13b0a9882dc
2920a717043a2384419916c7308e8419d111499b26fcaf8881980b53c3b87b0b658e2297ffef5bdcc608f62118975c3fe1992370cf7490b8ae22fc03894179cf
20aa309865208841e15d62fa84cbe5bd76ed23f0d704eb2cb464a0dab2cc9f1ec7ac884c33de6ad0023fe49b975d74c96db7dce253b4f3cf3cf794134eda6ce8
b0850b173ef8d08377dd77f784af265627ea9b9d44da71fcc188f4ebb62a6d29349f9eb6acdcdcfc584ba2a6b68e672e128c16e4161476288a44a2015fc0e7f3
fbf8693c9f9aa6ab8aa6485d113ec5094897ec8062fba5ed13504a112929e252d41ba2a2c55c5edbbab8b2715e59e3578beb3f9b55f1d1574bc74d5b387ee6fc
cfbe5bfcd1f4b96f4ffcf6d54f67bdfed9ecb19fcfff68e68aa9f36b67af4e97b6383569117384e1080e0066c98afa3435a80782be40d81f080702215f20e80f
fab3bef9fd01dd1748c6138d4d2d0950db2f92a6f878d282fb1e7ef3c1c79fff78c2145b0dfaf38b43e15cc7918aaefa35cd318d0cdcaffd332584a6514b1160
81dbc9711cd3343ffbecb369d3a67df1c5171515154487ddebaafd0e48b1db5d1dec10d4c2c24232322a0ccf3ffffc4b2fbdf4ca2bafbcfa8b1f9708478f1e5d
5252c2708005988505fa56565632fa975f7e3965ca946fbef9e6ebafbffee4934f904c9c3871f2e4c993264dfaf0c30fa74e9d0a8f87f02c2be06efdfcde801d
48c9be3de0863b2fd732470e6aa0cfecd9b379d298290e03c4de8912950000100049444154e82067e87609dfb083c179f3e6bdf7de7b8cf8d5575f216c57f93f
10e22dbdf08438c3b8442d65ce9c394c99e1962e5d8a90bb3849ace0ff10320c8308302fac9596968e1f3f9ee59e3163066127e0c4994b1ca05dbd7a75515111
6a1ead7d0494b557ddb034ed4ccdc162ff403f79ee2012a190afa521f1ea8b6f5efbf7ab3ffc60dcb08143eebafdce030f38b06cf5eadbefb8e38e7bef9c39ff
db16276108a1c8403098dba1432735e0178a928139dd679b3648575f57673b764e3077937e8337dd6448a7e24e8e653737340a87ecd9510529b812f4e9e1803f
1a0e462321d5a7283e55f12942cf60b7f4a922438a1a143220a45f3860b72e6c55588a30a4b07425a5a8ad8e6c76444d52ac6c489435a56a53222515ea306dc4
65e6df77cfd6ca7dbea0aefb35950dc8489a7414c551a21437c239b939bc4617e477e040e9d8a163a7a24e9dba74ef919b9b57d0a1480f460c5bf88282f93efd
ca84cbaebee9ef57df386df2745f28271c0a5b294b9742252d179c0262ed7fec5894db220f3001678f3efae8f0e199ffc7afdb6ebbada9a90905908236180cd2
fe0eb99b1f040473df7efbed471e79e4c5175f7c21fb039d5fcefe5eccfeb8e5fec37c1f7cf001c50d6cba438014a3468d22f5de75d75d77d9651798430f3d94
347ce4c89164e2471c71c4b1c71e7be081079e71c6193bedb4134f019e3305775c8cb411421267e60294933c22c73ea7ce6bafbdf6e9a79f720946437407ca21
24ed12608a29801e6f8f3ffe78dcb8f2ca2b67ce9cd9aef27f20743dffa5032032607ddc71c7edbbefbe071f7c3081aaaeaec632d3c119983f845868d75a5555
d5638f3d4660f7db6fbf430e398496801f79e49148b8c48dfbeebb6fd1a2457fc8a01b8f91bf265803cb905414a92a3c3d6c8c9f56d412e998f5dc53cf5c78ce
f9df7e33f3d4634ebee1eaeb03baffc1471e7ee2b967a7cc9adee290a1fa755f3418cef7e7e5e891b0a552bc909aa6e784a341d5e724cd1c5f283790b3d5d0ad
f7f8db1e1d8b3a5657545594959bc95440f7f9558d54d4afa93e55d115a1294257a496f122e3067fab19873445c9905474dbce18ff27104ac14f4a91567c69a9
5baadff1856d35604b1f24fd115f345f0be5da6ad0163ec874b4645ab4a6cce654aad5346266da002784a498eec319dd9f1951d17c3e7f20180ae7e4440bf273
8a0af38b0b3b95940c183060afbd871f74c811c3b6d842e80199d1f0c50cf59349d36f1d73cf638f3e595559ad29c2365221eaf2eb08d652666622a56c8b3ca0
3677ee5c300e494b4b8ba228484010e6fb3b042c82d1286bd91f38f8dc73cf816b279c70c289279e78d249279d7cf2c9a7fce277de79e75d70c105175f7cf133
cf3c43ee867d86c33e27587d7d3d27049724f26ee20c56825fd8a7800bc1d385718e3aea28bfdf4f975f821d1d199d2e588b46a3dc85e1924c7fd5aa552fbef8
22ef644820e645477ca6e5f2b788e0f87c3e3c6168da254b96c0fc96f2baca19bdad0b9ebb3ca7174f07316122f8cf4c91e32d8b02f38710436010538488b158
688ce30072e6c8b7849a9a1aa6595757c7254146d3a3b58fc05f15ac85145251545dd3337bc6762c60cc7062cdb15b6fbee5a6d137e44573469d75c17e7b0d2f
5f59f6f0830fbff9d1db4b2a4afdfe6830942b02beb42665c81fc88df2ed2f61a4c2e4c681a02e149bcf87b1d6c248defe7befbbc5d0cd85e5cc9f3bbfac6295
5ff39514778a8287e170948c2be003ac013ac734d2c9b8118fabb6502da9d952cd92b414c556a1cc3f899d96c25484a50a926a5b110ef0ad3a69535056772c2c
08db1219ac746ccb8cc75a8d445c507e964eb614ed6466180c589a626ad2d614077c5599377f147e6c95343fd3341ddb9682bbd2af297e5fbffe7da3919cdada
badcbc0ee75c70f139175cda7bc090ba56235ad069e7bfedd3ad47dfb163dffd62f2179160400a6166fe9dc6b57fa27ed264d38208526240e0023bb373e7ce38
c26d408abba024422e7f87d0e42ebd204dd39811f8c86e4708b1b20ce1123c770381806ddbccba4dc7711ce438c0700c0a4f47840ccd25bd80155788845be79e
7bee09279c00ef0e8dc42594b11c0c0661d09752e209c3719737866fbffd16865edcc226ae72c928b4ed121e32239473b23f74b0cceb0fcc1f4e4c1c9b7805c3
14f09c4b6687b730c8191ae60fa1482482414c619fe03016974036471ac371c962710b86301204343d5afb08fc35c19af93bfcc9821c5b826d933640b9f8f3cf
3df7e8c38f8403a1334e3b63f0a0c11fbeffc17d77ddf3c3dcefcc6ccd37212ccba7e6742cecd4b35b3037da9488297e5dd1d4dc9c5c61d956d20808d52f45cf
8e5d06f61dd858d73867d6ec646bbc47c71efd7af709fa03a9785c9592802a422a122cb5015ce9588a6d696927932aa7a59621454f4b3dada869e957027eea25
32a0cb802683aa08642883a94e38cc83ed08270de5e604f27283c24a067527e0a38262fb140b0ae88e4fa655274df62e54c59102504ea6d3b16432164fc46271
c7c171c7b29db46d674e2bdb4e5a56ca322b2aab3a1414500999376fc1f215abf6dc67ff1b6fb9639f7d0f9ef3ddeca52bcaf6da67ffbdf7de2f272737120caa
5244759fcc06739d1a70818dea765114852560f7d202646dc45d60f477362d3882326a10e02865c611e2c225c4868718881682410783dcf2fbfd6d2d7286e612
0682c1a6cfe74313fc22c57385c8f7dc73cfb3cf3e1bc44141cacc58085d622eeeb8802c12ba6001e6adb7dea294e19e0dcc4efefce31697b4ed12ee3104b788
8c6b104f5cfb08ff28c201fc649a18c42f7824048acb4422c1250cf43bf1e7eeba1243301726450bcf700c449019054f10629060d27ab4ae1150d6b5c306a2ef
2842b2db14d75dc731cdb4914a5e7ffdb5c150e092cb2e89e4841f78e8fe97df7e7175e3aa7090ed99935b58905fd821128df29cf1469c4a2642c140381c5255
29a5dddad264a55385f97925d1c2febd7b15e4e4d4d5d4d4d6d480e3057905cd4d2db19658a74e9d5389949132cc741a80a49fae6a015d27cf0632a5ed08db91
b680a1151946648e02a9a812a0cdc8e9e558966d9bb4a611571c5373448fa2f01edb6f367cd76db6df6c80481a2295b64dcbb66cc126489b168399a98c939a2a
754df5e9be80cfcfd1110a0482019f4fd77d9aaa3144e6fc108eed58a663dad14064e5f2524ea860589f3e63c6d7df7cb7f9565b5f74c9a5253dface9c36b3a1
b6b15f9fde3b6c33f4a251a71f7ae05eb64341db8de3dab6866100436853c7a0555595bdba7af56a4dd34cd3e4a518df5180470e72a1d32e51bbc014ddb9ebf3
f90281004c3a9da685b0804197d09152ba0adc82a7e5162d20c84030a4ae7befbdf7a9a79e7ada69a7edb1c71eae413c8109667f175d74d1800103003227fbe3
16044b5f0c325c9bb70cc7255f4a1f7ae8a1caca4a14180b572dcb42bfad17f276093bc8395a880f96e1f11c82f9030937f007726d3210a160a25ce27f9b1c35
247f081101ac118a36fb6d936274770874dce5c01957e2b56b19819fd06c2db5371435d551a52321e148e1082b9d0e0603d78dbe369e8afd6dcf5d6a9aaa6ebe
f3a645a50b349f6638295f8e4ff5691acf97900145cbd1fdb99a3f40c7542a27e8cfcf8db4b43424522d8190160ca9896453870eb90df5b50be6cd339c6487fc
0e8c0246e6e61658a650549fa2e8017fc8a7fb4dc3b4d3a674443291109a62abc25248b31d53da6961a61dc374d2c974c23093692b65da8625d242b11c6949c5
f10735d314ba2ef2c26268cfe24b4e39f2a131d79c7bf2119b768d06a55005502f5485e184d455a9aab6919286a19a803b5570dbb181f094914eda007306fa4d
69999a6d87a492abfb0bfc61a331d5a5b0932d5a720a645e5e78d9b265cbcb4a83e140ff6edd93758d4b662fac2d2f2b88a677d8b6d71efb6ca70685fb9a22da
fdb52704085455a5a526e4de87571485964bce46ee42ec6a78dbb6119a4c98bf989a6dbb6a8ee3e464ff213c2ec15990f4aebbee021c1f78e0813bb3bf3163c6
dc72cb2d37df7cf32db7dc72fbedb7f361f0861b6ee0ee534f3dc5adfbefbfffa69b6e1a3a74683a9dc638880c5e9038a3f9e0830f6ebae9a6c160905b8c097c
e01b5f20f90ec658c8d184104230e8b8c4b9822974dc4b3e6f4e9e3cd9e591bb0c2df3c279fac2b74b38831cb4622c3a32043e502e40f8471166893043e4e6e6
ba11e69281388a5cc7f00127217cf8a306650808fbbc6aecbaebaeacd7d5575fcd8af049f9eebbefa65e44e4efbdf75e168850bbc1ffa386de18ecfc35c15a00
b58e742c4700338ed07d3e55d7befee6eb3efdfae4e4e78c7d776c43737d4baa396925bb74ebaaf8946038c863ed58763a99b40d4397322718ea909b9788b546
a36100c471ec484eb8a44ba70e1df24b4b97abaaa2eb1acf87aa282172755f4067003258a1664bcd42385202a78aa628aaa2aaf891291973704807bfd6a09f52
6eb2eb0c092799346d476082fa48447772fd22af20d4af67a7be5d3b925b2abc3260ca11e8d84266b0c37614c8c918168ecdf0828184e30827c323716c6967c9
b2a469fba48fecdeb293c9746b2a954c19464bbcb5b1a931d51ad7e895365b1aeb8d44434e54ebd6a3733012741851acc34fe79c11c2cce2af83174274e9d2e5
a4934ee2ebdf99679eb9f3ce3bab6a26d7762d2a4ae62104e0dccb6432e9769152825f050505c04a6161e1b1c71e7bd659679d78e289e79c73cea5bff1c3fef9
e79f4fee0c038d1c3972f0e0c13803818698e26cc0d4975f7ef9d8638ff1bdd13d4b7060a79d76e23b2591c431d78d765b6604c4d836111693264d7af9e597f1
ed575d5ce7dbedfe9717121c77fa1d3a74d877df7df9decb11cb0179c51557c0b07c48203ee16ebbedb61cc07ff980fcb113ccec933fd6e2fa60cdcebe295bd9
d6019e5415e45bb56a159b8daff60b16ce27452a2eea989393130e876b6b6b79c8b8653b64b5e4b37a30186057939244a3d1bcdc3c9fcfcf86a4045c5fdfc0ec
a874388af4054300a1a2a839d1dc68381af0058240b6a2094bd8a62d6cc92d2115a16a8aee73e43aa21da61de1d7a5df2f286580664ad8dfa367d7c1430676c8
93dcc41e88010987e301e3aca3748404be6985c8f242002a485cb26cc7b4ec0cd14dcab44978ac783c994ca54cd36a6e6ea1ae43fd47956a2a955855b6ca7664
6171494187e24090e34aacd34fc916a9dd2e4e16ace18f3efae86bb2bf030e3880b76333fb03f8f89bbb9665d1423e4e56d64b88542aa5aa2a200b2593496e41
ee5d94db255dd7d3d94547136214ec2381fc7e7f4d4d0d2b5e5d5d4d264eed0253c851ebd9b3e7b5d75edbad5b3786e37840f25bc45c82c120e74a5555d57df7
dd376bd62c7c63b2bfd447c7bd94927571d98da525c8ac263161c284854b08863853f0a1454ef4d87408392cb9f468ed23c0265f7be50d46d3dd30ec3dc73441
4dfc762c6bebadb75ebe7cf9d4a953bb74ee0a16b3575b5b5b79623a76ea082ee7e5e5e6e7e773da078301bac713b1fa867ae4cb97af58b66c592a65b0cfbb76
ed1a0a471a9b9af882e70f05ed2c2666cbd6f979919cdc704e40cb66ac697047918ae628aaa32852d570605d48f24047c3fe70281c0a0430104fb438462c12f5
f7ebd7b3a030eaa29f93b52825c655e1285921e89021dbc924dd02f7328c4319d5b46d286ddfe3962c00001000494441545960b44159c0b6920673321349c3b2
2d45957c0202cb1a1a1a744d8f255a972c5d5c54dca94361c715ab562733ffe732629d7e4024c446a597ccfe8313a954aaa8a888ac96189276210f87c34c13c6
25c0b76d33bb12baa303b62a8a4252ecee76568dbbea6fffc06bc082e9a006050201746170233f3f9f4bca231f7ef821365965ce007cb8fcf2cb49f4d0c107ec
0337f0ed125d9063eab9e79e9b3871223c843e46605c7275dcd6956c542df127864c99078078b2a6b448901328786e412cca2f8386c4a37f1b81bf26582b9a2a
a490ba66da9650e04432953ceb9cb3297a248d645d437d6d7d5d2a6d4472a2f164821ddbdcd2cc0fa8aaadadadaea9a9aaaeaaacaaaaaeae9a31e3ab152b56e4
e4e681beab56ad6287b351172c5c58555bab0502526896658782e182dc82a2fca2e2bcc2b02fa809c53129474809580bc50431493385fcb72bf10b05a92a3e5d
0b68aace03ad694a22d1ea249b49d03b772dec5452803127ab2d852232e515d561404121443a3fb7194628962321127dc830ed2c5969cb221af144c248db294a
e5e0bdae716e555656118440d0d7d85c57535f3568f010cb563f9d30a9aea1d91d4eacf50fb7d98da8dbb60d6c1134c09a4bb78541480bb17bb90be3ee6718b6
3412dbb6ebeaea9e7efae9193366c04360371b1e853623f06b12963105ca730bde050b0cb2ca1d3b767cf1c517299ba2c02d14a0e3b3ff4e0a0ea389cf8c824b
c8db25d490e31275586cbafe600a3997dc82709576e3a45f864e5114e2498820a2414b9450607d59419663630e1401f90fe8af09d652f9695e6d5b88d00cdf6f
bf679f7df6fcf32fe07101ad4064b009bea6b6b6aeaeb6b2b2a2bc7275457545656d2572c7b1d9b723468ce0ebd5638f3f76e82107934d2753c6a04d068722d1
65a52ba8484ba1a628706b5a5e6e6ec7c2a2e20e45d160585734cac1422852514cc749db8ee5642ac762ed7f8e4c1ba669f095d006ad43a1805480bc941ad238
107af7eeeef3656c492134a93b1c2342151c091940cd14aa5dde61d09fc9c607f2e76c726d58169975d2e08c8aa70d3b6d5876e66791562f5dba34692402215f
4d6d792812d874e8b0058b967d36696a6b3c635afc473f1010f344322727070330b410725ac3309cec8f4498bf91d0b2a561e6cc9903aaf28510c74887154521
2f460e01b5d86c97c8beb1898e4b80057d798bc22c92254b9650bba0d0811ba0393679d96208d737145ca297cbacd9d285139def661515158944c29d05ddf199
5baebeeb98cb6f6c2d7160ca44806d0501cdf0041f9e7521b0ac1d3a3010f08db2476b1f0165ed55db3437204673814d08362d6e6fb9e596544d79877de2f127
ce3feffcdd77df7df3cd37efd7afdf2ebbeeb2cfbefb8c3c62e4b9679f7bc76d635efec74b1f7ffcf11753a6dc73efbd975d76d9810702da07e546a2a07af7ee
3d42a1d0b2d2e58e221455491a49cc46c391c2fc820e79f9617fc8a7ea527046280e9ffe6c07704c53234622846c23eefd0e097e3203f08ee3f3e99148c8e723
774e4b5d1415e50f1cd4b7b048f2012fc048aa0ed6e208550f8cf369909eec0d5a976ce1b86439369a6c1ed3b24cdb322d2365a44ccb310c2b6da412f1d6b2b2
b2050b1608e104037a754d599f3e3d7af4ec3d79caf4a5a5353652d7dcbab7eccc5f76b22ccb0538c3c8c0345b174207324dd3ce04ea2775144070845c3b0e7e
1ae4fee02cdda5e41c041bdba150280410d30535c6227d4ba552984202d6d7d7d76390520c76805a3e485c78e1857cf904386a6b6bc10e94d1fca51b5cfe9230
fbd65b6f8d1d3b16acc714b7b076cc31c760016fb884f01682d93889b91319820fc34a41c481f5fd658890a0e3461bdea3b58cc05f13ac1d77dbffa295aa5a5b
5d1d8e463b14151dc9a7aea38fbeef81075e7bed35ca9713267cfae65b6fbef2ca3f9e7cea89db6ebff5dcf3cedd7fc488615b6dd5a377ef6e3dbaab3c68babe
e75e7b77ebde63f1e2259168ce90a1c348c66d0a108a34cdb4430eeef3b17bc3c1901f58954a06678590e4c34258b603097e4e16f3dc96cbdf266a19413de0d3
7cbaaaf97dfe60d0afa8027815662a272fd2b56b495e5ed8ef132ecc81d1599299411d91e5ffc5b493fd21e26f0b1cb26d8bffd969cb32098f99b68d2c58d7d6
d494ad5a2584ad69b2b9a5b667afaed19cbc1f66cd35d242d33591312cd6fe178fc7190e5255151473b725d0a9aaaace39230442f36774e62e08cb2decb3b7f1
1166abadb6baeebaeb6ebcf1c6e2e262cbb2982cdd815dbad31185df2294b9c5a2611065acd10b0919312d5930b80c839a5b0001b5b90473390ce8051cd32269
97f87a3166cc18e685323ea3c3c7d273cf3d97e9e03984c425745c66a36a8936f325ec041f1e222610425a628b049e08b35f3859e13d5afb08fc35c11a68ce84
40c9cece6d85282c2ece08b37f4291087f83dd8150a8b85347b2d748341c8e86039190eaf3094d736c2bd6da828e23041baf53e7cedb6dbfa391b6aaaa6aba76
eb9e979f575aba42d3d4d6d6964422969f9f8b72cf9e3df83e8932593ccf221824a5c2274a4d5515389e564cd9b663dbb6654100bd14c2b24c08c6a7ebaaa2f8
743d1a895866ba43411e7a39d108cf7422110fe4e6089fae848239793943860c8e44b460c0174f36fb155d90573be0b0e580beb6a34a2af62af513b64446cc70
b66d59996132ac03549b4d4df5ad2d8d1c3746321d6f6d31d3c985f3e7c75b5b73c3a1f2f2d2a143fb8f3868f8aa5564db558a2ad2e94ca98550ac3de9bace74
21ba284ccae7a3b24458c0592bfb4f7d3029748815488a82abd6c6700945a3d1fdf7df7f975d76a117488da443870eb49979d1b33d4a241218e40e43d38b1155
5575bbd022245b87090683871c72c8e8d1a3f1011e0944b5046524ae1b48204e1d5a08acc7873beeb8835a0a6651667d4b4a4ace3fff7cbac0332fec439c2bd8
81e8b5b11170ec069f35e230231a448620206739b86c8b2dcf431b8fc2ff03fd054d66e1ecaf372fc06fed4990956630b9b5b55938c0681a7c02ee817237303c
64305dbb765355adb9a51510c98d46e3b1169fae996963eedcd97cde1b386840435303997830146c6a6e8ac5629987d5117cb98cc7633c972eb187211ee54cab
02e36ac01fd035aa195632954c9b24bc16a96e241cd454e1f769e9740aa4c5949548a49b9b1d9bc2887fc8902100a8a62a79911c1cf66bba140e98442b1cdb06
96d369d330f00d1d15efb901467302203552692329a5158fb554575627e209e9984d0db5cd0df57e4d53a4edd7459f3e9d3b9514ac5ebd7af1e2e540abe60b38
82688ab5ffb95bd4d54fa7d3b8404acb7665e246f6e7de42e2f3f9749df3c615fcba25d400223a74cc040144c4212130d82e01a3802fb78410b158aca9a909ec
a023032184b76d9bc803fa575e792597a8fd16e136b7b0465f98dcdcdc871e7ae8fdf7df874f269364d6dcbaf6da6b37d964136e2174adb96ddb25cc4645c496
e79c201034420d838408d0ba8b8890031509b75853188fd63e027f51b05efb0064349d4c03ec59a650245899323295e8e54b97ae5cb9b2b1b1d1b2330a43860c
4d24935442489fbb9414a7d331231597d25eb67cc9bc79732c6117752aead3bfcf80c18302a1205f2c5389844fd7c28140a7a2e2742a0351ec7f977894219087
4796e718b45224e9b09613cd21655314999b13128e2985d5d4d8903652d45b155f40d3fd42281d3b95909574ebd6b9a5b9311cf25b4e4211a65f517555f1a90a
70ab4a21c99905751a4b5504a448fcb7859339872cd3c852321a0946c2915020a448bbba727555c56ad3c014e9b928e994ab29e6c2850b6b6b1a39c74c4a21d9
00ad7dc38b459b32fbd39decb871e36ebdf5d69b6fbef9830f3e004999bea2fc9bc70f9c654b1b06df5b4d809858b96631d82e81c80c4754512379a72f5de8ce
2542e0d56d41ea2db6d8c205596eb54bf8e61e396ef7efbffffe89279ea8a9a9c188abbfefbefb9e70c209b8c143825984bf6cb9dc0889a0316b5681c8b31010
0c92b6c8f0fcbb3adce2c0e396476b1f817fb35bd6ded086ab099291885ab6999b9b535d51c1e7c74f3ffd34958885c2997f1904685614998827355df7fb83d5
d5350df5f51df2f3223e7f2cd998b45be34eebcc6fbf9af1cd8c9644ab1ad0b6da76ab6db7db0653a4b8763a9d68698d6532628be715224a3cca108f2c2dcf2e
8906a000a6002e00018c70ecdc9cb0ae39a1a04f2a0ec28e1d3bc90c52ab6a4e7e38149d356b7649a78eddba76c989860074bf4fb16dc3b64cdb4cdb66068b1d
182bed586923993052095a38c8cca4d529339d54151be3a944b2aebaa6b6baa2a1aeca3492e180df4818807c6187482c563f7fdedc544a84c25101f86748acfd
8fa9a16c1806ad9e4d9c81b9279f7cf2eaabaf06af5db0e6d62f7732976b12f1696969415e57573721fbfbe8a38fde79e79dcf7ee3c75d8e0488159c3c79f2d7
5f7fcd594b4e87055c7287a3ca7cce39e7b86691ff16b110ac11270abd18fdbefbee039491b05eacc8d0a143478d1ac59984c49de06fd9f9dfcbffc4118160f7
21374d73f1e2c52c07df843ef9e4135a16e5dd77df453269d2a42953a694979713d83fd1d50d71680fac33aba66b9a23859032bfa0808ce980030fe0bb5ec78e
c545c51d4b57ad021cd9b43beeb863f7eedd011d1eb2b0df1f0d0682520b4a9f10d6a2250b264cfef4c5575ffc76d6b77123d1a3778fcdb7dc6ccb2d36ebd5a3
7b5e2412f4f9a823439aa242baaaf9341df2ebf4e5d9e609272f7792f1447363937444a78ec501bf2a9c34961d3b83f242aa662cd9d418b393566d6d635e5e7e
794505e59344a2b547d792d6788b2a84268422048ce2388ab0a58d4dcbb1d3229ba183e964d08ae2689ac854719db4918c738ad8a669a7532d4d8663db8e69e4
8465877cd9ab672755b1aa2a2a9dec3f08a266fc14ebfa33b2e930bda49444cce7f32d5fbe9c4b080806ef601c878392a84bf876291a8d86c361de3680cb4b2f
bd74f8f0e1871d76d821871c02e0b64b471e79e449d91f6a23468c38f5d453df7bef3dce428c03be00f40e3becc069619a665e5e1e2df2df215de7b9d080e3b7
de7a8b0208cf0073411fff69e7cc994309fb91471e79e9a59798884bc861da5a988d8a58684244a0d8267cbd3ffdf4d30f3ef8e0430f3df4b8e38e3bf6d863f9
a27bd45147211939722441e3d8dba882f3df4f960dfedf1bd9e02d18a6a1ca4c28d8d89d3b97545654fce3a5cc7f4e9e876fca94a963c78e5db67c05996f71c7
8ec04b2414cecf89a69309be01eeb4d30e9d0a3ab558cdb317fd38f1ab894f3efbd4238f3ff2fa5bafcf99f36345f9eaf2b2555555e5f196d664329148524449
62df25b00c02a554a9528be07d9f20325c8f1e3d76dc7187924e4505f9d140400b850240553018d60b8af33a7515b6d263c026575d79f51ebbef5e595911f06b
f9a869c207a9429302f76c479816df2d33944c5ac944861271b3b525d5dcd4da58dfd0d850bf6a55c3f215953575b57c54acae326c53e485035b6db159bf3ebd
7a762fee5010b5cca41019248dc7e338f61f90aeeb448c8eec49f00b9eb235c8cb66e616f30504b9cb2ddadf2262c5cb32404ff7582c060ac063019c6d978063
52e9fafa7a98643209c4bb63b95d882488dfab572f5c6244d701983509afda263e7ffefc471f7d144f18110730083377ee3dfcf5930000100049444154dccb2e
bbec8a2baeb8eebaebeeb9e79e352d6c9c12dbb639c9381729dc1181dada5a2e11b276cdcdcd2c2561842a2b2b591196031d8fd63e0219845a7bedbfaaa6a691
980acb3643e1a02f14d2756ddebc798f3ef6288fd7565b6d3574e8b0d9b367bff2caaba669e5e6e696af2eebdead2b786da68d1e3dba1d7cc8419b6dba456e34
2f1acc318555dd505d5157beaa72e58a15cbeb1b6a88af95ad06103a270b7f3ca6104801f97d01200c028c78760b0a0a6841494571f2f3a23d7b74db6a8bcdf9
8425fc01bba9a5b274d5c21f7e6ca9aeeddbb7ff19679cd1a120bfb8b87087edb73ee9c463b6d87cb36143876c32a87fffdeddbb951416e68523212de8973911
3d12e21ba6d0142181725b98a6481b420aa12b82228b749c68486c3eacf3a80bcf3fe7ac33554574eddc3112f6af2e2b8dc75a430105b72dbe10f2d73a929492
1e6c5497322793946c5a7010ac344d534aa9280a5b171ecd76896d8f9c7d0ef2c240d8c1024c3bf4b308cbb0baae631fb0600898e2e2e273cf3df7c0030fe416
093b688e10be5d6214f7ee92254b2855fff0c30fae2728f3a8040201509bb97089337ebf9f16e2b28db884da2e371286a0117626cb12b0646e04586e82460011
720b8696a782cd05e3d1da4720b31bd75efbafaa69a62d21a4aa683c6de954b2b0a4e4baebafe77d7ac58a15c54545071d3482976eddef2bab58bdaa6e753c9d
ead4a573ff41836a5b1a56ac58b9ff7e078c3aefc21db6debe57e7ee9d3b14f5eddaa34f49b792dcfca85fcd0f063b840305d140614eb028379ca1bc4811949f
5354905358905b9017e5439fae49292d4da704925e51bae4b3899f4c9d3665655999df1feedb7f705e6197250b4b9f7df6b52bae187de1a82b0e3ae8f0cb2eba
b474f192bc6868c98239a0f390013dcf3bf988734f38e4ac63479c3c72f87107ef79d4817f3b7cf84e87ecbdc3fe7fdb6adf5db6d867c7617b6d3770b7ad7aef
bc59f79d8676db6ed34ebb6f5772c291bb9c79ca61e79c71ece8eb2e7ce2f1472ebce8bc4e5d3bce5fbc3c925758d0a1475959e3aa55951c2ed45584c85643c4
3afc804817cb00622a1eec4fe08f5c150668233b66af4258643fb39361da25ba738cb12828132374b0438ba45de216065d4dcbe294493316f6e1b7db6e3b4ad5
f0f88627e17018e5df228c80c8684e9d3af5f9e79fc708d3a1c579a00767e818cd96688024d725242ed11772f98db665e1dcb913705dd7392f597a428a90b5a0
2592c8613c5afb0878602da4907e3d2005b8a40a45d7832121a52f18dc6cf34cc29a88c5aa2a2b72f322871c7ef081871d28756dfc9449a5d5d539851d35115c
be6ce5a2398b8bc285fbecb0fbf69b6cb1db66db6ddb6f932dfbf6df61c8a6bb6ebdd9cedb6cbacde603860deabed39683b61bd27bf301dd07f72e19d0a353af
ce1d8af3c2b924bfba50655a4a43d79d6048915abaa9b5a6bcbaa1aed99e3dbfeafd0f3e7febbd092fbf3de1f6fb9ebd7dccd3ef8d5bb0acb469d5aaa6f75f7f
ef962bafb2e32ddb6f3974d1ac6f9a572fce332bb6e822f6dda2e391bb0d38f3d0edce3b6ad751c7ef79cd59075f77cea1b78c3afaae2b4e7af0dad31fb9eecc
87af3eedbecb4fbcebd2131ebdf982630fdceaf8c3b6197dd5a9279f78d4d0adb608e4fac67ff1697dd209e4759f34a5f4f5b7be5ab22c9648d9015d55844502
2ed6e5c73e040dc1449fcfc72ea52b88d6b16347b62efb1621b7144501e980f2df8136b63428495f5e3878ffc00ec5e833cf3cf3bcf3ce73ff5ba9a79c72ca71
c71d77f6d9679f76da694828521f7ffcf180f2e1871fee9aa505387af7ee7dd1451701af2005beb90700a363b05d726165faf4e92fbffc323938a8cd1b157638
06b885e7b408b1068393c0370c96b1c6259acc14652e7f8b981791a10bca7421f16f6868f82d65e45883da187888cbf58a980bfe10198a513c00041c094b5c54
5444d088098b0843fc79065043d9a3b58f80b2f6aa7f614df01a1242fe2b09d2a86432110c062a2a2a74bf7ecae9a776eed175eee2f9575f7ffde7d3be4c3869
cb12cd8dadcd0dcd1d720a3ae61546545f50aabc15abb6a5093be4537323fec2fc0c2ee78674282fec8772c3fe9cb03f12f4fb3499a4a4ddd2a82a4e6e4ea443
415eb7ee9d070dead2a777c7fefdba74282c9cbf70f9ab6f8dfb62fa778150ce16437beeb5d7ee3becb0e5ae3b6cb7c590a1071f78c0eebbee5c949fb77ac592
d5a5f35b9bca342516f419ba9608f88d8202ad5bf7dc2e9da39d4bc29d3b854a8a839d8bfc2585fece50079f93ac0d2af1bc88a3e7e9e1dcb0994ad6d6d77c39
737ac2144f3fffca95d7de39eec319a4d3425036494b91295ec3af2b814174614fb2633b77ee7cf2c927df7efbed14790f3ae8a0fcfc7c00ce851bb745734de2
966b8457e6a6a62678be533df8e083f7df7fff934f3e09438d02e6a1871e7afcf1c7e19f7aea29eacbc8cf3aebac7efdfa810be02966870e1dca2583aa99afab
0804070094e1dafb038e73b7b8b8f8f0c30fbfeaaaab6ebdf5d69b6eba09e761daa55b6eb9054ddcc31893655c0e0988cb7689798165dcda6fbffd307bf3cd37
534cdf628b2d906cd0e44e9913a8a4a484a9dd78e38d77df7df79d77de490cafb9e61ada6bafbd96afb2cc77c48811a86dd093fddf3baffcef87dc8046e4e103
65d8e420cb279f7c525a5a4addb37bf7ee8695ae6b6800c35657952f2f5d1ec98944f372fb0ee81fcdcd0d47223e7f005060434aa9e89aeef3f9744de38fdfa7
07a852fb7d7edde7d3007f3d114b8483e14ec59df2f3f2a5238da4211d251c8c68aaeef707ba76edd6bb579f9c9c9c7038d2ad6bb7fefd07ac5e5d5e5151d9d0
d0f8fd77dfcf983ee3eb995fa7d3e656db6ddf683b754e865a7c9ad3214f2f29b2f2a34dbab0f2c3e99ca011f1a7427ad2af42299f6aea6a733cdea1b0905457
6aba54354dd7f9163767cedc7058d4d4a65694d6250dc1ec20d371a492fd4765d665d9403ad40902ad4201dec19200a3478d1ac577b97df6d947cffef37c9aa6
a1409069db25301ab4450d23289095d3d2f7b1c71ebbedb6dbd8f640270c70e03240ea73cf3d07d49289d3b26a50301864055d70a4bb4b3e9f2f1a8dbafc9a2d
69320a03070e3ce5945300e2bffffdefe79f7ffec5175f4c7ade2e5d78e185c3870f77ed00d630524a868669975c1d6e6db3cd36ee6bc1c891233b74e8806483
2656caf59ff51a366c18af3bbc031d7ffcf1a3468dbafaeaab092367d225975c420c0f39e410f691abecb56b19010fac7f2f506c5abfdf0ff4b0dbc9b27923de
75d75df7d873cf91238fdc7bf83ea79d7246281c59b87861c248ce5b30af39d6128a46a04030e8f3f91545354d2b114fb436b7a68d54da306cd3746ccbb66dcb
344d12ce549a4c3e128a84026123996e6a688eb72613b164637d536b4b6b4b736ba78e25bbefbec7ce3befdab9a48b6d8ba6a666a9a8393979807849e7aef5f5
8d53a6ce7ceffdf7bffae6db9425528e6a48cdd47d4a28ace7e438c160dcb163b615b3d22da9440b097c221ecb523c990847c29dfaf5d70b0aadc6263b9e10aa
6ff6ecb9757589584cf05314a1e942ca4cadda1652c9402a9e8ab5ff492999a2ab0f6403af5c029a48805124308aa2b8ccef803508cbfe2762105dd087c114d0
7cfdf5d793ac91a78f1e3d9a96940d09cc030f3cc09706948d9fbfeb02f1add91f7de1e9ce5d082769db25168732453c1ec7f336050c7272b44bbe2cf433084f
0bd341875e784bdb2ea1831c4f1445618ea15008675c21f20d979805ce13284e4aa6c65a1319a86d6a4c19050805be1bc378b4f611d8b0c17aede7f99f69f2f0
f178f1a82512895d76d905a466c35324ddef80fd475d72f1f9a32e1cbaf966549897af5c51d758bf62e58aa491344c53aa0ad9aaaa6a8eeda452067b1e2320b4
6d5b8eed08db71b06266fe21a7bc9cbc643c55555ed5d4d0a24a3de00b2a8e6a1a96a6fa1c47c65ae3e5e5952b969796959557555557565423b46c279932066f
3a64efbd871f31f2b00e85c5d3a77f5d53556fa544c817f129012b2d2c53047cc1dc9cccffa98cb41d69598e9196465a314cddb474cb292e2c96bacfa8af6f6d
6e96aa968ac5de7ee75d23fd53366dd919066f48ef85a219dc58c7f081b0d02f3b1140c360c07a5aa0d085331460d8d530ed92949943c2e6a4cade76cf4e2c43
08b143cb9d4c786dc2ea800b1c09a4a8797979e8700bb2b33f18060240a5a4029f5901ba236c97c068301453bfbccb25dddb254c314194b94bcb80b4bf43d8e7
2e1ea2994aa5e0090b8ec16ce8e42e281324daee5c60981a72260b21a445f23b6f36e878b466043cb05e3326ff94f048912b9164c1905c030183070fde79e75d
36df724b60faebefbe5dbc7c6959c5eaa5a5cb3619b209e8d6d4da1c4bc6928601dc01d8baeed774bfaefbe8ce23cbe66c23455155a9dab6032e46a3b95d3b77
2dec50641a56437d6373534b6b6bbca5a5f5bbef7e78fbed77bff9e63b21646e6e3ed019cdc9cdcdcbe77e6d5dbda2fb86efb7ff89279f3268e026213d145403
8aa558295ba46dd5964eda4cb4b45ac9949548d8f18443fa9c48aaa9949e4a6b964df965c58f7366cf99e7084586737efc71ce175f4c1342e4e552c011420a55
d36d47a65269c77184a665aa18621d7eccd7d5ce74cf72245944d2c53b4551da14da98acd6af1bbeb9c5e37174745d5755d54dc7285eb3cf9120279e3090cb03
79adadadf51c42adadd862205a7460685d1e3b28c3db3f9f01f06b129e832f2029944ea75d6584ed120e4018c1018c331c7de191fc1661965b58232cf485b8fc
6b10a126c8ee5c081d01812720f044061e2238eef106efd15a46c003eb7f1f2820c3e7f3f1a85106616bad2a2bebdabd7b7965c5d877df696c6d4a59e92f677e
153392f9c51d84aed88ab01cdb302dd302ee145da34750082ad2422a0a0fb15455a9a81909406dcb2e5dbaf6e9dd37180c35363441cd8dadcdad490a2114a39b
5b5aeb1b635421c291a854140cae2c2b4ba60c0c575657e386a2e9230e3e64ff030e8c06223e47b7e2e9746b4218a60feb86916c6cb4e2b10cc55a9d584cc6e3
6a22e94b1b7adaacadae2b2baf4edb3227af839332de1afb4e754d5c55457373d2b432d58f44329d24e3935248a9ea3af6c4baff4878a594f403e9a4cc302e58
abaaaafc5cc886b1f84a8b527b44ecb44c1146107cd454952a10e7552e069180740c010388bb3c36c88869e90583717874d0a73b7c1b710be36d976b321884c0
5088ee866130104cbb4477293313642c2925a3631fe1ef10c671096bae0ebd5c66436fdb26e2868b39ba3362edd84444864b37386d7347f297a63f6c721e58ff
5e28530096107c09292b2b5bba7429ede79f7f4ec1371209a72d6bcb6db63af39cb3b7d961dbb90be74dfd6a5a5e617e242f27100e0a5da1389d324d20dbcec0
b40a9336edb465a76d07a84d9b964b8585455dba765714958f7b2b56ad344d9b9c118754298a3b76eadbaf7faf5edd83a110183d7beefc95abcbea9b9aa8892c
2b5df1ed0f3f4cfb6ac6071f7f346fe18259b37faca9ad4f2653522a8eed18a9a49936827ebdb8305f531c4ddaba22607caa0ce84a50d7fc3e9fd4f4fca24efd
060c560a8acb5696bff7fe476034c513214406721c412aadf9fcfe48184d2b95ca4ac53afdc888db8a920ee9b91064526d5b17536c665a08396dbb4431b129c6
fa0000100049444154174875bbbb0aac08c4b657949f1e5d1880c0bd0bb082d158c6262dd0e9ca354d430dde30fe89b96d7791af49ee5d7a41f8c0881867a076
099778fde22842d925308b2e6b9a6d9350d2410762205c45fecb6972b981929d7d5f4926934c8a50304d26024fdc982c3cc4634048239108bc476b1f819f9ef8
b5eff097d4340c83070862e7b44d10b8e19122ad66e7c32f5cb870eedcb94b962c8179f7fd712fbcf84287a2c2a1c386edbadb6edbeeb0ed2b635f7deaf9674c
69f9a3215b91a674c2b9b942d5ea9a9a93698bca48dc48c753466b22d11c8b27d3a6d4b46024b2c99021c15078e1e2452d8938f8d89288a99adea5a464d8e69b
75efd5738fbdf73aed8cd3b7d87a2bd3b1e386686a6ded3ba0df6e7bee71d4b1c70cdb728bdac686f11327dc7cfbad133e9f3cfef36f13c2aa6cacad6d695002
7adc883baaa3fa15d52753d9520835122da8a5a595b00dc0db14aa25f50e9dbb3bb1d45df73eb478694d3844fa2c6c4b647155f0330d23158b394038f8ed38e0
1dc456244a6c428858c1bb3b904b8a0fdca5a34be06c414181cbab2a6f12022c731957d886656c5a3a42aefc972d150fce486ad0ee2818ecddbb777979397257
0216d0114fdc4bfca9abab4308f0b16a6da6c00e46e752cffef096bb4c0735fa228790b4f15cf216852e0f06f6b9a40b0c880c0f81ced8847189e7842a1916d0
a15db56a158cab8026a3a0e6b6304868216c4278ce40780e83104293a70e067219eec2b7c9f9820aef1271c66d1c6338d430424b7c981dced30b42484bf0d3e9
3461c73797470e71c95d08069b74a7233691a0c6d410c260901672d510b64b2820a7170187718909e21e3c362174f0a4b1b111dea3b58f8007d69958f104f300
413cbbee23c523cbf3f4cd37dfac5cb99252f5269b6cb2e38e3b1e75d451fbefbf3f58505959999393b3f9e69befb9f79e178cbae0f4b3ce2c2a2a9eb768de67
5f4c5ab86cb12f1ccc2928688ab5d63636da52119a9eb29ca409e0a663a974cab41c45f58742e19c1c5f30b8aa7c355f0f6d91f9d1d637d6b7c4637cab5cb878
e1f84fc7bff4cacb33bffd46d1d5ce5df341eaca9aea45cb97fc387f6e3c9d2ce858545557336de6dcc52b621d3a06a92e73e0f8fc011f35724d675dd389944f
5134296dcb4a2593adb1384745c24c274dbbbca67ed0d02d94fce2f1133e7feb9d71962362b174c683b63f1c1d99f49abf708a166abbf74f8610b55d90d2b227
419f36c9da33f422ec2e46007620546bb6e8bc78f1e2dada5af017a460ff77e9d225140a2104492d2bf37f1fe30ec12dbac38323403f980e5240ac26b7e8929b
9ba99ca0808416984013864ba6904aa5c026f419854be410e04b8b84b1700c1e2799239a5c6296c700a13b2e0c368b8b8b89c0bc79f366cf9e8d0e0abc5ba0c9
2828a0e90e0a0fa1c014209e3a2ec1325a88c9a2cfe8287009432890c0e30c97ab57affeeebbef188e8716216ab884f30ce79a62141e4e6eb591db9da9c1a08c
dc55a62f3cbd5c8609ba9758662c34f1bfaaaa2a168b611357591a087decac0db5e960169b5c1204785a7808dea3b58f009b7aed95fffa9a6d0f104f2ac4465d
b46811d50f3621cf288f2c1b72d34d373de8a0834e3ae9a4adb6d82c87b2454e249a1b0d45c3814878f6fc39d367ce98b768412c9554fd7e2d103485ac69686c
4d1acdf164632cd9144bb4a6d249cbb6554df5073efbfcf32fbefcb225950c8483e1dc48241a1ab8e9265b6fbff5a84b2e3aebdcb377ddfd6f9dbb7519b0c9c0
6db6df96547aab6db7de6ccbcdfb0f1a3068c8e0134e3ef19e07ee1b75e9c50337ede60b89442ab574e98aeaca5acbb092cd89744b4225814e3bc98656913035
4b516d55f0ddd1e21b9ddd1c4b0f1aba952f9c3f63f2b43177df5f5e9df2f93591a97490ff669e073269f1d30fa4b68463890c70ff24fad55fec67f61e42bfdf
4febf26cec75223241c2ebee675a2029128960f9d65b6f059a310b01a99c9703060cf8e0830f6a6b6bd1076292c9a47bab0d9e5a5a5aaaabab5929f271568d5e
bc15b9faae265d387da3d97fc89abbc01c3e834ddca52f6661b08cff30e0170ab804ef4ad0c438beb997ee03833e2704e3a2cf58b7dc724b6565255df00a4d18
08ac646818acd177f9f2e51f7df4119a679d75d6bdf7defbfdf7df57545420c76d74d0c4328e01cacc82d38b5bc8a18f3ffef88b2fbe604408df805d081d6eb9
847dfac23322ad4bf05880701e092d3ab418e1124281071e09c425c44cf13f9cfdc1330a71233e6d0ae8ac3d111994198e4931f47f6c07231b2d6536e7463bf9
7627ce93849c87092295db669b6dd8d8e4325f7df515db895b9aaa752a2eeadcb1181e9469696d5db274494bbcb5a1a93e100935c65abe9f3deb9b593f54d7d7
93c6b6249249d34a9876d21669417984fa830a82a72c3b6999a5e5ab93563a180902d654973b742a2cee5cacf9b5cf264f9c36e3cb6f7ff876c1920515d5e5cb
562e5fb46c51d24c35c69a5755947d3973fae3cf3c79c73d777c326982e2d7c0ebadb6db5128fefa86d696e664326628962a2cdd493a112d12d622ba08180927
91b06de90fe614e614762ee8d4adba213661f2b42fa62f89e4044c079806af7918a4c8a076f68f70219a9c1ae2a21dead6ad1bdbd88d987bdbe509dd3a1199af
db9dcd4c473065ecd8b1c71d77dcf8f1e389b0a22864c70cb4e5965ba246250a904287964b281c0e8389ee69110804d0240104e6b0c65d60144d200c9e96bb64
af60131680d4175e7861dcb87113274ee46078eeb9e78045d40014da050b16bcfdf6db7ca5001ccf3df75c0ee9c30f3f7cdab4690c018ae1273a10636136168b
210134b13f73e6ccf3ce3befe5975faeadad4513054e05dc6316f00c0a40efb6db6e1cf9f7df7f3f0e5c73cd35f09c437becb1c7d9679ffdf8e38f939e53ff39
e79c73060e1c78c619673022c6a9c28d1e3dfaf2cb2fe76d8f1109351304d6f1a18d90e0897b491797a1258604995e08f190becc11b348b84b8be7aed0b67913
e378469c21d4e8c228780e830ea63237d6fd0f87017170fb6104e87779af5dcb08b03fd752f3afacc6be75a7c7a3e9323cd03cc18585853d7af4e029efdcb9f3
b6db6e0b7653309dfde38f53bf98d6d21cb34cbba02037994c4c9b3eadbea12e66a47c41ffc0c1833a742c5eb672d537b3be9fb36041454d8da3e92d29239eb6
53b604af1396d5924cd5353757d4d635c763292ee389aadafafac6969515abbefe7ee6b88fc72f5bb90c8aa5623979d1a24ec591dc48d7ee5d0f3cf8c031778d
b9eea6eb6fbbebf62baef9fb5efbed33648ba1ddfbf4301cfb834fa68cfb78d2ac398bebeb63c984934e4abbd5325aeda6da783a21a513143222d488a3e7585a
342503b317aeb0147f8c9ecc560d58695b6a3e21806c294506a933ad0bd16e2bdaff91e5812c0f3ef8e0430f3df4c0030fc09024de77df7d60d03a11bd1e7df4
d1a79e7aeab1c71e3bfffcf3f7dc73cf0b2eb860c2840940aa9412f800b211eebbefbef3e7cfa7620b1e7182b26ac007c425ad0b040022b77097be086128a6cf
9e3d9b859b3367ce0d37dcb0f3ce3bb394471e79243c68c840a3468d3af0c0036fbcf1464073abadb6023d412eb012dc3ce698634e38e184dd77dffdf5d75fc7
93b7de7aebcd37df04855f7cf1c5fbeebb0fdc043d89003c884f2f7750d33449ff2fbef8e27df6d907d4c63219f46db7ddc68c66cc98b1df7efbfde31fffd87e
fbed1f78e00198f7de7bef91471ee13038f6d8633972b03366cc98030e388093e9f9e79fa7063269d2a4871f7ef8cc33cf04dfb1c374389c4cd3e4592532e813
bd3befbc93e04338f3d24b2f7179d75d77611fc7eeb8e30e0cb21cc839c078aa014a328f279e78027d34b97bcf3df730046edc9dfdb7c35146c2e985117c58b5
6a15db8148fef8e38ff4e2166aeb448ce2eae312dee2d5bbefbecba1854d8fd63e021e586762c543cfa30f652e7efec3562729e38a7dcb2ee2dd1c9ecd034650
17b6d2695d53b2e501271c0e6db7c376c3866d5a5d5b5d5054b8d9965b74efdd3d6ddb4dadadd575750b962cada8a9832a6beba1f2eada551595cb57ad5ab6b2
540bfa8522423981688770243f10c90deb41bd479fce03070fecd4b95351c7a2fcc2027fd0a7ea6a3827dcb36f2f32e086e646a9295b6cbde5b1271c7bf99597
df3ae6b69bc6dc76c9f557f5dd72abef972c7b61ecbbef7e3269f6e2152babea6b9ae24a2047f8a309e1ab6c492eaca89db3aa72d6ca8a1f96ad8a16766a684d
7ef3fd1ca98b96c66621806945505ecf0075e68f143fb5e2777fafbcf20a4804c6015b7ffffbdfafb8e28a2bafbcf2aaabaeba7a1d7f37df7cf325975c72fae9
a70370e0fe9429536a6a6a1819ec7317a567cf9e586609c09765cb9691a57277d0a04164df8069bf7efd581484a48a64cde48054515040088002df40304874c4
11470016603a393255889b6eba8994993727ea2424b0c007d8841170139a3a752a76f89eb9d75e7b1d7ae8a140edc891234993a594202c833265deb7f8da0c7e
5d75d555a033e927180aae711870066cb6d966c01c204889e3db6fbfc520b00bdafef0c30f1c4b18e1a8e0b307870747c265975d064462e4d5575f259e1c4b0c
f1ecb3cf125282402d8ef7099e52ecbbf372c3c223cab14164aebbee3ae2cfa9035d78e185584078fdf5d75f7bedb530ac060a2026f56e9c340ce3d34f3f65fa
0cca2cb88b0e1de1016ec09d4b9683bef4428d17052209cae306508b4bcc779d0853d821864c9fe1b81c3b762c61672e1ead7d0494b557fd0b6bb2a5d9841049
47db34d9183cd9ec8a86860676351546de6a49b4d9c0a14070c9e225f5b599ff4c5ac74e1d2fbdfcd2abaebeeac08346485559b87851c2480d1abc49cf3e7d0a
8a8a22b9b9adb154da760ccb89a7d22df1646b2299308c342f9b52e881404e615e51a78e85c51df20bf3f5800f20eed2ad4b2a9d8a25624923d9ca474123853c
65a697af5cc1dd82c202ddafd736d4ae2c5f555a566a3ae94db6d86cbfe38fbdf0b65baebeffbe6d0ed87f7665c53dcf3f7fdb134fbe3971d2c3afbcfac45b6f
bff8d1f877be9c3e73e5ca3a9f3fd27f409f6db7eb3168f0d4e933277e3e53984c571542711c29555d0829f9f333897ff7235c209a4b8661102ea0904b987522
b2457a81aa1894528298c010926030880b7cdd659fefb2cb2ea48dc01c3a8cb2ebaebb82299c9d0cc4e6e752d33416cb85157ab16ae170189cbdf4d24bb9cbb7
62ec0358a4c614373efae823d019052a0f247a64f45b6eb9e589279e3879f264b25af2681428f20028e029004a8e4cee4fcb1038c0170b7007a047e7b0c30e03
8048d549454f3df5540a1aa86179c89021201a6a6037af687c9d666a64d61c1b5b6fbd3529399a4f3ffd34a51ede15781b60ca252525d4e571833c94e17af5ea
85db9c10544828bf10e1e38f3f9ee9d09d107132f188e221d100c789038e415c720b0977d3691e34589bbe4486b080b9f445ded8d8882612c6e52eca582068c8
9923b1c25bb70b3af028c0b02830e8af1331102bc527018680e031959f9f4febd1da47c003eb7f89150fa57bcd13c9034d42545a5adaa74f1f36b05b03e17d1c
0499fde3acd215cb0b3a649f3629060c1cf8b7ddf738ecf023baf5e8b964f9aab9f3e7fb83217f28e40b067bf4ee3d6093011d4b3a77282aca2d2888e6e5e6e6
e71514159674e9dcbd25382cfc00001000494441547bf7686e349a9323152599327c2069246a597653734b2a655836e5139f2314a1289acf5f5e5935fe930975
f54dfe5044a87a2c91f607c2aa1ea8ae6d2cabacaa6d6952c381815b0c1d79d20957de72f339575cb1e90e3bdad1bc5049d7be5b6ebbe7a1238f3ef3dca34e3f
67cf430e1fb0e536f95d7a9456544d9f3953aa42fa14e9a35a6dc13b668a2a35658f36ca84e25f2e32825ffe9152a6b2ff2805427821f83b436cf275225de79c
10e00eb802dc24b23f0cf97cbee1c3873ff9e493148b0135d231828f1a68859cbcef934f3ef9ecb3cf48cc0f3ef860ca0ba08c8b531cab6001c58da143879218
82981cb7587efffdf71102cd1d3b76a4aa002c8292ac351925392320023252b93ef9e493016bbc00b93045c759b366611006dc1c3c783088830279fafdf7df0f
aa92267ffdf5d71f7ef82118c7d3429d845a0172ca44bc2270c07030704e40f4c57f301d1e4067e2003d90cd647ffcf147e09bbe541ece3bef3c66446164faf4
e964f4e4effbefbf3f2756616121056b3ca72ac21488061d990276983872a09ca49e5920e116015155151e864bfc679958327848d3587a41ccb7db6e3b3a62b3
73e7cebcc4905613520ea19d76da89f41f0f892d4363caed42df75a5b68eae11c3303818d6d5c846aeef8175e601e05186786a5d026878a6d903e0355b9dedc1
d3dfbf7fffbe7dfbf2b8c7e3b1030f3ce090430e76c89753a9b491368cb4695a9f4e9cb470d1d2484e74f98a55ef7df091693945c59d4cdb696e8d19698ad5d2
1ff0477340e74830e85714615ad48c2dc7b68d94211d25113312ad864f0dd5d534a50c4b517d46da0986a242e896ad064339dfff30f7f9175e9936ed5bd3d422
91c244525a76201c295695805fb1a519b3cd84546cc5a777ead973b7fd471c71ca19479e7ece0efb1cd075c0d0eefd8684728ad2e94c41a5a6aafeee7bee7ff1
85f78201397870bf82bc8070529a9a16c210c2029c6d21201827f347085a2142a1107b9ef8000a6eacdc5d079ec2400247751df808677f448ffd49124724891e
72ba133dbaf30d00861253d7ae5d51a02fb7902381c138b8403e0ba28d1d3bf6a38f3e22f2a4c3540f0e39e410b2d7238e38e2f8e38fa7f86059166878fbedb7
9ba6f9ce3bef80e018645cc330b885da165b6c418e4cc58351708f7216204bf19a94bcbaba1a97a883c3501320d77ee69967284700d058a32670e08107529400
ac81360814035c708c2396e3e1f3cf3f6708327a3271ce0c32628c7390e315280c68924153d2a1ee016403fdb84710706cd1a245eec971da69a7018854b1f996
c8eb1a8ef1b06196c23a9e90cb936ef34ac129c289c29103ca73c6504fa79c82cdb2b23246c7cfbffded6f94bf8157ea0c9483b0c6e30abc1e7df4d19d3a75e2
950294a75ec4f211730c82bf1485709880b376c49c9a0f3a94745897f3cf3f9f4b8e137c20685487befcf24bce2122cf41420c21d68b9695cacbcbc3266a2c38
122e596ba2ca126019897b89599e04c285320c426ec14028a389040b041939abcf1708188fd68c80b2a668a395f0d0fc6aee6419d43779d5e5d1e43182d8513c
55790579baaea552492185cee3e6f3cf993beff1c79f0847a3fdfaf51fb2d966c16068c1c2452b4a4b5b6371552333f62b9a6ad956ca48255349236dd88eed3e
bb3cfa8aa24aa93a0e5fd2a46509336dd7d535d4d537363681f389642a8d502abaaaf93ffef8d3871f7e6ccc1df73cffc23fde1afbded3cfbcf0e453cfbdf9c6
d8975e78f1bdb7c7bef2f2cb20c5bdf7dfffe9a4cf575656d7b7c693b6341cb529965ab86485a20522d1fc37de187beeb9e73ff7f4d8cedda2279e74e2bbefbc
b5ed3699ff8c723a9988e484850498f9a338144604cf0645914c48745dd7344d555552b033ce38835a270805e4918e415c52eea405322ebae8226aa6a79c720a
0c9920dfe860b88b841678a2e249b24675183b7cb8031d001d74ce3cf34ce400197928780476905083b62023b7c03820036592599008d4abaeae76510c28240f
9d3e7d3a280ca20146c037950d4551281d2c58b0808203f5df0e1d3a80715490c17416baa2a2821955555591cf3243d610342179bffbeebbc3e130cae0327208
e4a2c59aaaaadca21ac340142b80514e11c08e4c16ccc54feea20c4a321c056b3262b263786a26402a0cb0954aa5007d2a693849b64e2fce3f5dd7814e3eb881
77601f0cfa1c21e4f868e23641a60570090e0700ef191c12c03d35710e060e363ce7e301d69811157ff4f19fd38280ecb0c30e1c42ac0568ce0904b253b1a1a8
cd32417c65650abc071061628b03588321bc4c6aecd8b1482897137966c4e8441b5338cf5af38d81ee2c19e572f779e092d5e449c081abaeba8ac8b3e82c1fc3
b54be8d097d56750224c2858859c9c1c02eed19a116043ae29dc78256c6326efb630646a24233ccd6c27f63604c3be22974e26938160d0e7f73736368e1b378e
b7d7850b169097151515f1498a279bee14e9eaebea20789e45fab215d9d2a41eec5b881d857e717171c78e1d49763a677fd45b148adf1927246009a98aa2ca0c
5af7e9dd475194d93ffef8e1071f7cfac9a7df7ef3cdccafbefaf8a38fc7bdffc1b3cfbef8f6dbef3536b66cbae9b0adb7deb67bf79ee150747559454b4b0ce3
9168f4abaf665e76e9a5175f70ed0f3f2cdc69d761b7df76fb9831b72f5cb81044533411cd8db436b7e067bbc411c5873b8000b006a3d9ae6c4bb6222d100004
4330e0051fb5d8b7602577d9e1d416803fe095cf86ec4cfa8217a00c491f98c5e60416b9647bd3050b001f195c535313484d2f60ee88238e20620c0d1e916002
2264d90490eed41628e952a7025678e901fa0126bea191c6023da8a1c0ce07fa793d2208f3e7cf3feeb8e3befaea2b343986199d3499a981bcc5c5c5914864d8
b06160134732191f4b412888368b28a564e95555c53118f0f1db6fbfc56120e9b0c30e8367dd7103cb74612c8e22be8292cff2f190cb71e3c621278be741e2e1
61cacc97278119e103667192749ebb4c0a34e7e4e018c00746c7b1b7de7a0b2c7be59557f8de8857f849ed05c8062b5f7ae9258246111c6532623097b9b3a087
1c72083aacce1b6fbc011ae200c6c15c109fe38a05cacfcf07708930070fabc6f74cece0c9ecd9b3792019e280030eb8f3ce3b59685c2574e893b580f24c0dc9
59679dc542b3e84030a8cd01cce272d692e983bcac32ab0f7117355e8690b44bf405dc81fbbdf7de9bdd41e4590e4241b83c5a3302ca9aa28d50c26e84dc89bb
0c2dc4ce6c13f230b1c18009361bbb08b9914a81dabc2c93d9dd75e79d64d0b669f2ad0c70010bc0dc9c688e99364903c98048e5c0bb582cc66ee47174892130
c528ec4ff61b1dd9b780388744494967a01c9e7c8aa1d9488aa226932929a4dfe7d7351f7d4943e2f144636373389cb7fd763b5d76e9dfefbde7c1b34fbba06f
9f01b535f573e7ce2f28288c27929f4ef8ecb65b6fbde4e28bdf7cede348aedc638f1dd8b1bcf9befaeaab604d4b4bd236454b532b33fa2dd2340df86357b3f3
d975ec55f624892d0001317d97e0d9b164d324537c4fe3b51d7ca420f0e28b2ff2364d3902f826f1e49b1eb91ef50da0842d0dbe503d40422a4ace0840a34f7a
483d9a800028202cca7cb5a3a6016a80fbe46bcc1d978066b23f8ac54c840380aac87befbd87118009a4669acc119c22bfa63e007881052e2a21c70211061ffb
f5eb075a913203855c52b9260e449e96b0b36430ee1290dd2f5ebc98e41435845409b08cffb6cdca9bac2087340aa4ccbc8da1c02ce0274e9cc8d213438663f5
613890dabae086dfefa745872edce516e80f3a73ce95959511048e220a1ae8902ce3e76bafbd3664c81082cc9b070f126e93f3029d2883d43c3c441e09910470
592c9680b07368018b4492749ba83efdf4d358239854c641791019ff89241d791a397b80662c3cfae8a3bcb5e009e1a56559a94101f74036770159560d4fdc87
81c7001ee249e031200d47ce618cbc5d428d070642132250cc8535220e1ead19010facff1913e0cfbd6863d81e4838f0db246c5a24e07280b4dae7a306c286e1
cd1aa1659ac8d9ab53bf98b27245a9a6a8e150881a75c7e28edce5118cc7e3a4e1ecf3a6a6262020994c922742a48d10680e91e940a801fa3535b5151595ab57
97b309cbca56979595d5d737ac5851ba6ae5cafafa7aee92b597742a39e490c32ebfecca4b2eb972871dfe3677eea2c79f79eacdb7deadaaae2fe850fcd5cc6f
6ebf6dccc9279ff3facb1f5595c54aba466fbdedd657fef10a0eb0974e3f651429dbb0619b1414e614772ac2c9df221061eedcb9647010392ff4f8e38ff33201
c8c2b411974000092050c88c4067aa1fa00cc84ea64681820f7120115125db22abe2631d471aced011e08601e3c01ae092f8802fa8d1174001c848ba4933b1c3
8b0bd88aab2023450c800321a0c02942cd17dc219b9b356b16180782933bf3f6802780efb6db6e8be7d8d9669b6db88b27087186530198e040a55e0cae71b8b2
58002843288a026e327d800c08431f2781331e032abf80352f0aae3516978ee00e388832a6f099896004c4e78067a1318b1abde88e030c8165eee2033cebdedc
dc4c04e01997439a18e2db8a152b88120f21df2a218ae3df7fff3df121ffe559c23e870d5f35512302802981c53821022579132a2d2dc53e30cdc941e8a88f13
045e2048cc093b0721e933484d34e848881e7cf041a6c92a3022ef0a203539350712c8ce49c3a0b49c853cab4c8768e03384846792a30bf738a1a962b134849d
4bbcc54ebb347bf66cee7290a34cc4582c8a454c9f4979b46604fe6bb05ed3e4862c69036518883dc36c783ae161d85a6c4890b474c50adbb68c345fe4046fbb
e42fc71d7f3c1fe2828160534303cf37cf6b2a9914b6e3d3f46020d0bd5b37de2e7905b62c8b6dc61ea64d2412ec1024ae59b09b9d8c9cbbab56ae2acb524579
457555557d5d7d7353536b4b6b5565255f2343a1305b6ecf3df63cebccb3cf3fff82138e3f313fbf68d2a4a9b7dc72c78b2fbe52515e9d881b133e9d74cdd5d7
9f77c6e51fbc33d94a88828e81238f3ff0b9e79f1f3162c4cbff7819041cffc9f8238f3990dd0b8ef00e4b8ac404ff2d812c60166a384fcb25916116107b9b4b
765a2814a25e41ad803898a64966079e322209290c184752068edc7ffffdcc974a02b5828a8a0adedc0141f62a155bb23fbef87106b0816929c5929273aef05a
43afbbeeba0b88045f401fa0999372cc98312e5200d90c47c60d8e6fb9e596e0326fe8e4e3a4b478021c936b937d93d0911ee2334270100222c12f7c23eb0401
718c5900a94cca5d17400ac2011c0355393fc801df7ffffd6fbef90648451f7fc8fa615850b0126bb418214a784e4bb68b6358e03170cd526103d619a557af5e
a0f0175f7c01833522409001595eda983ea1460d09493735194c7168611c6b6025f187e799e4308061461c4ee8809b9c944c87e8914ff0e2c24428dde03fe04e
b59a98b0f4d8e4cd03b320326f247c48c05b3eedf21682632c282902f907151b6ae8002ea1239e9cd364d964d0fbedb71f09385f2367ce9c49be4f7186fc1df0
4599da0bbda8ad332fcec276091de4bc0df0a8f04ac41b150bed6e3aa6e0d1af22e081f5af022278fa7f256a93c0b015491614554d9b26056bb095ad45d1e3a0
112378f449a53b76ec241ca7a9b111b0a64ec2b6a4bfbc26570000100049444154e5a167b3b1e520b607888f424d7535c700e90936b1ec2ab88800b21715650a
d99d3a76ead2b96b8fee3d7af7ead3b74fdfc19b6c7ae00107f2c278d49147edbdd75ebd7af69c3777ee1d77dc79cfddf78ffff8b3badaa664c29c31fd9b871e
7af485a75efd7ada8f7a488473d56d761c3a7af40d378cbe311acdb9e1861b2e38fb2ace839b6ebc69e4c8237ef8e10736db51471dc544fcc1c0af26de7689db
1097b8ca9e87c161400706c8a37509a13b0bf097dc0ad4206b035e49df208ac81440801876381304687897672e03b3ff4635e566f4c9dc414030971c1923a4cc
a02d4313408e015a327700853c110823671f3d7a345fe1403d1007c00559f0845212d08963d4a6b14ffd843562444e0baadb20115d58020c02a9a01b13016729
710046803eebc82cb805b06284f9122ed60509a9225578d2d8430f3d9450904e32222da00cda027908718060926cd272975c95f992993efffcf3c3870fa7e640
b2cc6b0a7321264c90c39ec7805387d711c6e218665ce0efeebbef0694497279844061cc32049a30b847cbc1807bf0388c9c038f11413ace1e26859c4bbaf389
920982bc1807fdc14432099e5874c8fd390e4179fc27e120e094b958202a48e4e90c01e2a349d189ba3cc565201886c30c3978cd1b0cbd386e991ae3b24cd8a9
adadcd6c1045c179248ccb72e061bbc412305982cf04f96683e70cca7c693d5a33021e58af19937fe23548caa30306b94a6c30883d43fa4012c153cb2ddee0f8
9a04c3f60023860e19d2a9b86332916c6c688cc7e2baaae99a6e82ec3e1fb90c2f7a100cf513276dd55554d7acae245f0623d85aa83190aa6ac5c51d8b8b8bc1
6b34b304d4648814a9a0a0435d6dfd8ce9339e79e659724c76f8dc39f3962f2f5db6ac74c68c9963c7bef3f96753ea6a1ba40f4ba2478f9e279f72eae38f3fb1
cf3ec3d981471c7ec4b38fbfbedf885dc961c9b9aebbf63a80f2e4134fc17f8026954866fab4f7076404869823d3a74585b0d0b65dc243ec5882c016e54022d5
a2324b324b160c3e9232b3cf81637240800c83e014804e96cac4787f07796901327c230d2737271505c2c01a3065cc9831280349049f849a2edc226ba3e6403c
199a163c252d85273fa5300dca5378a1c20b3483da7439e9a493e0092ce9210519a60096115e0adf2035aee20c470507185300624010660dace32df3c23eafed
a00f667930b0037c3316288329700a34c4a53973e600a3740422fff6b7bf81d48482920ea92ba51e7c4019ecc60e3805de818f9c407cee43423c7106b0c35bde
3f38b4983b42089bb5b5b54480d83216d3c431c01ac20d8875c14f9680e2120f126b4a5f46c7c382ec8f5e2c0453a64e3562c4087430dbb3674fc66251a856e3
0f93629a4c01b0c64f6e9168f30e81113c278cbc52d09708dc71c71dc8392c890ce57222c3e81c069c460c4a818578f272c0b1e42e0a0eaf498ce80a79f8f11f
9ee7d065e0ff40fa6b98f2c0bafd75e48981781069d91e6c4e1e6e1e5f9ef8e1c387930db113c84100592424356c125efc792ec9f250d863b7dda2e130b58bd5
ab56f111927d4b773633db83ddc2de611b14772951833e2de4274f4fb4b6d69657ad2c2dc51436410dead13cfd8e232ccb6e6969ada8a85cb66cf98c195f7148
7cfae984afbe9ab9b2746573734b4343e3ead5e52b56942e5dbaac6a5585953085239c94c8cbcbdf73dfdd6f187de3e9a79f595b5b77db6db75f71d9e8f28a86
eb6fbee2b1c71e5fb264e931c71ed3a9a484d7e1dafa1a2abc64b20422140e7352c1e027b38681487f68411fb7652ec08acb131f62029f9797478b9c24147d74
c87349c4b0cf8c781367ffb3e1415e26c570a021e5543082576c82867176351b9e240e8807f2a89fb2db416dd4d8d258c682611880389104e078afe79241d9e7
b4384c48d1e183586d6d2d550eaaaee0356fd97c190334972c59d2dcdccca4002346e7b32476700609b84c41f6acb3ce62e1403a8418e424c626b363ad21189c
e7558041711b0b9459708fca09dd7948860d1b864b603db3e6cc264964a129673317d47836a8096099b0f01ec3dbc6638f3d86fdfefdfb739851b401e030c509
cae181276fbdf516ef011c2d74c1145ea5d369c0918301b7e98887b801e3ca5988eaea6a943960107249f4880c67184237803ca2cc82a4984210852f5e62083b
968900caac02270a67186f5acc88b0639982066513aa131c12e4bfac20ebf5dd77dff1bef2c20b2f60c14dab4158020ef11591e566217881e38301e04ee99c22
38de620dcf61385d68f18448e22a3cc4a21043185ca5f5a8dd087860dd6e587e2d749fa436299b9652293b8d9dc01712809bc49007977d3569e2c496a6e64d06
6db2d38e3be5e5e452b35eb962e5c279f3d9393c9ae035cf3ddb1804a125afe1f5107453745d09e8a4dbdcc51aafdbcb972d5fb1bcb474c5caf2f20a24cdcd2d
f178a2b4b4b4bebe3e1e8fb734b7d4f2f97175c5eab2f29ad5b5adf5cd663c9317077323ddfbf4dc7ed71d40c9fbef7f60e0c041e3c67d70d659e73cf7c42b05
1dc2cf3cfdd899679ef5eebbefb157d951a79d762a208b4df2207632b38bc762d4706098afbba9e0d9d260132d1b8c4bf6187761d87eec5270191ee0408863f8
0f4f7a08fa002e944da97e101c74b80bde71b6f12e820eb04b344863890c4841f1177df6332ed5d4d4bcf2ca2b2fbdf4d233cf3c03da02130c5a5656864b9c73
8c8832f0cd5898059eb08cffe47700049ff8282f90ab522a21d1a3eec128601c7d29b6b24694445c35fa322f2685845229280f80527cc0730625c15fb162053a
d867686647c117cbac17b00b81aa23478e64398054fc076e2066474cf6df7f7f0e2d307af4e8d118b9e69a6b2807310b4c91ba523a0022398dc873e7cd9b870f
147f79ef21ef7ef9e597c14a3c613a6e5f86c37f1ce06901d649c09917f50a82066e72a2a0804de243171cc02b4e2622d3dcdcccac0926793a5ef1ec511a766d
921af3a2d3b76f5feee2129164719920470b308d4d1e4b6ec1901910012a3374e72164442ed127e5c7084126627cede02d87d20a67008e1164fc271fe7f4653b
f09c335f4e2c8e0488eef849cba45c06dea3b58c8007d66b15281e65888ded6a930bf7ebdf3f2f3fbfb8634772015ede3f193f9e07f4d24b2e51a4b260fefc64
22d1a573676acaf93cf5b939a4ab3cfa6010cf281b8396a79ffc8bed04f140b3c7d8276c03d0ca4ca4cc582aded8525b555d56b67ae58a52e0be6ce5aaf2b2f2
b2d2b2aacaccf746d2a8ead5758d352d66dcc6253598f9f7868bbb761a366cc8aebbee7cedb5d71c7bec31bcda8f1a350a88e12be571a71cf5feb80f76da6997
679f7dfe9a6bae6b6969dd62f32dc89ee84b12377bd6fc54c2108ae492a99197e124e8c625844be0b2aaaab847cb2da08169718b4b62e26e421860941d084e91
a0f1c9889765d00dc41c376e1c200bae711744000a092610006601d614af490049ebb82492d8e7b327391a2f2e9402a8f93ef0c00328931a639f7a31884f2584
8e441e1f20c0086c420e707089b7541e380251e654a017e803260288a018f8425648219b8198238756797939f920161885e1c88ea993802fd75e7b2d20ce4906
2823044c215072e5ca95e01473e43329b93c33451f18454828c04a8273fae9a71379b0188c662ea4f92c079fe0807278709394934b9271509bf38cd9e12a692f
5303d9413d96985a30112021c0c2c1071f8c3e07c9d9679fcda09c3a1c664c1c0cc555d688323a452162ce4c59419e2860fab9e79e23bc3beeb82331e1d8009a
8906a8ca91c04b0c96993e0bc7e147285814ac51aac202074079396f6c99e30a1e1d664dccd121fdefd7af1f0f3353c6732ce32dd08f65568445e4e592439a4a
149f16f9408a2768b2fa2c0df1a785709858c178b4f611f0c0fadfc78a0714428f47961d0ef16453695eb2740908cbdb1fdfcdbe9ef9f5a9279f32fee3f15595
953cd3b37ef881fc7abb6db62dc82f8846a2bcfc821d6c541e595ed279d0d942d8e191251b220141811489bdc7760ae544a55f17ba2a6cc74ea553b164a23916
6b6c6d6d68918a8c35c61b6b9a8c58e6bfc024a408e5fa8bbb74c8cb8d0ede7c939d77dee1d8638fbef0c20b5455de7df75d77de79c7d4a9d3faf5ed377af40d
975c7c693c9ebcf4d2cbef187367414107762f6fd9e008fbf699679e656a1048aa6a1afb9c694248745d67dfd2728b966d8910e2a59e4d087281b000375d1042
4489c8b0212160b7b4b4141ca1b0eea68420323a600adb9e54149b4cd91d882070d7eff7f34a8111b095338ce209ef2e471c710489399842a6067e1170dcc638
43530cc11431c42c16708f2ee008e554b08cb76f5ee181b6a953a7c2933e53a9b8efbefbc01490948a394ed205600525417084e0260703b9396b04b2838f0cfd
f0c30f03e5e035effe4c16784299cf749c43d8bcf3ce3b499039f0c82e0129d6949386c3809c948851d900229f79e619ea0ca4c6f889ff84889651a8bd84c361
ec93a81e72c821d8e18d8781882db93ff65103f5a82653da064fa99f5038a617cc73cf3dc75387277479f2c9270f3ae820909774011cc737fc04524149909772
0d6f81ac113aee8c38d5c89139300808388bcff4c22be642dace12106d5681e523c3605138f3980b41c02c53e059c51a4732ce106d8e16709f4b9e6d9e7c5ae2
89b7b366cde221c7075ea1389ee94e5fecd0b2645880f1689d22e081f5bf0f170fae4b3cd03cd9ec708086870fec602bb263d969e79c7b0e1bf2c5175fa8aaae
12c2993777defc79f37273727af7eaa5a92a1dd9003cb8bcb0d7545682da2468e5e5e56c06f618f9293b99fc058422cb868984c3608ae2d36526d9a50a2d040b
a509345d772379e14edd3a1614e7f97c7e29e56ebbef7ad0c1079c75f6e9db6dbff5a7133ebee1c6d1efbdff6e6d5dcd49279f4052c61bebf4e933ce3af3ecf7
df1bd7a143517151478cefb0c30e6c3090b4b6ba199b9a2fe3e4ffb17727507e17d59ec0ff5b77ff7b4d2f593a9d7442243b2012131c1691a0011c8801020459
058ef830a31e3c1e180ebe088a0c19146491c31642e439f01c3ce020727cfad84420ca638c9104b2efe9747aeff4f6effeff7b3e9d9ad7274240dee304d3f0eb
73a973abea56d5ad5b55dfba757fdd24dbd7e74d60824a507efec09fdec83aa55e034a4c5f212884294efe4d37dd04324c4a953e03e3409a0868700939bd7019
e2032f3e23cf0b88c872fa740b3220af869a30a9d030b300650001321896f3c55de506021d43d38130e7d765a3abc58b170baa9271f83597159db8e28a2b40bc
fe79ca2c890185409cbc55b8edb6dbe0a01087c8321037900e951bcefb1da62320ce6b7699f116c9f8a82bd2e56eb0ca7c5b582c6af1e4934fde7cf3cd30daeb
04ecea8d2ffff5af7f9dfe308e4d38e94c2412625cb79aaf8b26ae0726a2aaf9c250e111b70e2c86e6ae0ac3814501eb0b2eb8c07e00c4f4646dce32837ba000
4797eb2bafbc0252c12bcb7014202f4bd29f3ec47cc5e571bbc318d312d85d1c7f78faf4d34f4f9932051c333effddc6336b71a7caca4a0674fb8ad70b468b60
30b25b8749a96add094c9d3a15af679adb6c00daaab9e454b18fab853f6e45ec01d0ef0266790b61d6147029328e0781db94801e8c6b29595e36a2ff900560c0
7f48fe232a6c8f9a3937d03eb38ff90e36ab03a9c45b0f1d3a71a28fecb34f9c2db94cb2ea00001000494441540c42b2b3abc39178e9f72f8d1c3e027674edfd
956a8e12f828282ab2f5391d40c1d9b6d139da18a72800ba830aecaaab47cb96569417141726f253b1bd318abe9ebebcc2bc516346396625c52523868f387ad6
d17ccfb3ce9a3777ee7f5db7eecdebaebb76d9b287366dda3061c2f86baeb91a04a452295f173de7d7bfb171ead4e9d5d535be587efaf8131c399fb95efaddff
8d2763e9a2545f261be648794c205a515509325fe82c748378644af45c5b5bcbcb8377bc27c061760e30e521915a4f7b4f7e00c44bf5410f9c81151623437f77
154b3ad8dbb66de3c9422583ca022346d6d010b0d88df8fcf3cf33176b6baed05cc0a21e8c4e2bc2fad4159f17b8b83e0543d8846230481881d9811400756db8
1edc5ecc023b90de38bf80466f50e6da6baf1538322844862900c505008e490a863cfcf0c3604bb95604c440cc9a56d4f8dce73e078b5d2aba2226e2a15b0bea
2ea498ef6c9a2073740399b8f9ea539667ad969e846d12a4ad3bc06d618fe9cd66306bb56c7efdf5d7f39a972d5b26e21c1e222038dc972c0c6df9e65e065656
733725acb458c85dc54f1778716de34d56969538d7ae1346f3dc611fb80fa9c5a998285855555e5e9e3952c077089bc1f45d3c6a5d09de04b22e3f0a7fe31bdf
a02a8398a6ebca6d6182ae5873647c66f45ab24c6a6d7b908de12b48237aef1688c0fadd6c15b6d7a084ac6d8a60078fc9767450b9303ce5557f79dd1ee51c39
4571e18958ac3bd3fd6fafbecae5292b2de58968659bdad0b04cb84316391bb6ac97a3d3cbd921e06ce8764ccdd8da3163c7d68c1d33ba66d4889155159565a5
650ef6c8ea91636ac6940f1b964c248657551d7fdc71e72d5870e185171416163cb8f4813beeb8ed2f2b578881cc9e7de279e72d983c79d2534ffdf2b61fddb6
ec818773d9fe534e3fc529858c959555e79c738e0be6ce3bee36b5e2e23c2889e9cfe562f1785e7ebe93490d935588e8e3749d7df6d96208c0e2861b6ea0b072
e4acc20207122e733f412d539823c6015eb16205fb70e1353ff5d453799a5e063a9f306102247286ebeaeac00ae839e18413201db717c4330e78e28b79ef834e
80e50e0079804998422b3c678d4f4a2548aa4ffd331d5c76bd4110254f3cf10449b00286286c3a84a9044921b2e9b3b63b80b7088f20bee0b26952cce8b0c9d4
30c09ac077bffbdd975f7e9962b4b2ee0ad5a2caca4ae86fee9acb9227c3cde417bbbd78a92b57aea49829185115194437df5765318377a1aea09b5118c7fb83
3135b43dc0ba26364948abab07fe2f7ac0943c23583517a4b13c1d2c96b6e0d8c3823feef2e0f372c07502555d3fae045eb92662478f3efa28198eb942febb5b
cd1751e6b20975c2569e8006a59271ed195bda2ee555c8ba7ac12e537800b94709dbf66e6244075bd4966034a7c373c1d5e86e60014ebdb604a474307d8cb6d2
88debb0522b0de6babf79cd870b6233c1a56362c3f2f9faf81f74d497899abf56fafbd367bf6eca366cc282929ed87d77d3dabde58dddad63672c488caf2f2fe
6cb6a5a929198f8fabadada8286f6a6aece9e9eeebeb456d6dadbb76d5edde5ddfdb9b292e29cecb4f15141694941557545500e8d163468f01deb5b553a74d9b
3479d2e429538e3bfef82f9effc5b9f3bed01f8ff1286f5e7ccb9f57acaca8183e6dfae19ffef409279e38bbbbbbe78e3bee7c70c9832f3fff87c2d20288d9d5
d9b56eedbad1d5a3e77de18cfe6cfce6fff1834ccfc0af7e74ece9edeae84da69203d1965c7f5f5f6f5634a4af57308755785b8eb480acc30cc5b896608e67ca
69520b5338a4c202c71f7f3c14fbc4273ed1dfdf0fd1eaeaea649dd80d1b36f0b24b4a4af883c4b88dab57af76da3507553c382f7478aa8453e9488330500589
b8873ffce10f613df03528771b63689fad0034ac117ca09521a8818a8b8bb97822b990080af313c513e091773d1772f7eedda08ab6621aee098114781442bde2
e977dd7597a02a5f1e647b0f8192eeee815fad11c3713d3cfef8e310195401176b0d6b0c97cd0ed8c845d5d0d030988574fceb458b168906e81305d7d5bd2844
46cccea9a8a86052c6c966b37406f12645318806554d4a2be111d6c65086cb3c38470ae804d1076f22ba6249f25cda79f3e6b180b083f8c3638f3d06c1a1bfc8
091f9f79d901bc0af528e174bba2ccd7883c6b13fced6f7feb32734fb0c9f2e5cbdd94de2ebeafbafc58cf7df0d39ffed4656968e1201d32913b836be2a2dab1
630797df2b4db7471d7594b90858f7f4f4b0305b99a954d6fd6dfa7aa0b9128c2a6944efdd0211580fd8aab7176282883e47c896823803a5b1985d659fc5f6fe
28b4bd1c4847a5309d6e6b6df52d11da0114bb59cb638e3b76de99677c7bd13f7ef92b57e462b14432d51f4fecdc5dff2ffffaaf75753b63fdb98af26185e982
ae4e5f0c3b2b860d9b3e756a61611a2676777765323db95cb6b7afb7a1b161c3c6f5191f16fb33b9442e5990282a2bac1a555933ae66dcc7c61d32f190ff72fc
3173cffcc251b3666cdcbaf9be250fdcffe092177eff5257775f2aaf78e4a8b1e30f99d8d39d7bec7f3f71ef3d4b5efefdf29d9b771714e74f9f7658229658fb
e69afc54de84f187cc9a31ebfbdffd9fcffe667936131b31bcead24b2e3dfdb4d35209a1f5543a5d50525c3476ec18cacc9d7bfafcf967f936b578f16247d7b1
64068e33e0030d1041d45e0901dfb84409808bb029979683ec5bdc82050b92c9e4b265cb409e72b10b6021940962a0f6f9e79fbf74e9d23beeb883a32756c0e1
f59c778cd5de7df7ddd019465c74d145806ffefcf9e2c882001c70923e1e4204387ecd35d718ddc2410103e1ad829bd2b800d11a59c7e2e262a96e4f39e514bd
b945c05f5959594f4f0fa0e77e02381786bbc7a02e0080c5cdd461981af48183f0cbe89c59631925901101161e2449ed0d2025cd66b35555553a9c3e7d3a9025
d6d7d7a7c446721ff034e9262c46bd50453d2578e67529c2410a20d7c969a79d76eeb9e76ac56e3a313b43180bce4a958c1c3992a95d276e4a966125add6ac59
c332bcda193366580bfa6b489e0e5472ddba1e642920a5306170ef1d009a613a03d2042e5b5f486d1d2d9651bc7258438955d68437edcba7c5b5faae312f2dc6
6149bebfbbc7770237b1c008f477640c242d2b2b0b1633592511fd272c1081f580d19c673b09390f76b02367f321c064f3c93a1b88a8ad4666c58a15de7a3fff
f9cf1f79e411dea2cded55ee2470219f79f6d9addbb6d58e1fc7e7cdf6e7d24585e9c2f48eeddb9b1a1abb3bbb74ee7cf674777b5702be5123477a663a754e54
6767676363435b7b5b6f5f66f5ea555bb66c6adfd3164fc40bd2058964a227d3d3dad6bafa8dd52ffefec55ffc9f5f3cf18b5fbcb27c79ddae5da9bcbccaaae1
45452589445e4b73fb9a37d7ffe94f7f7ee38d353b77d4b53777240b92c71ff769d16dda526fda94a9471c76f8dd77ddbdf4c187e3b1f8cc1933cbcb2afff0ca
1f57af7aa337d39b88c779948e1f24a50f1071f81dbcc16025e7570cc7439b2715309165e2f13854e2a61d71c4115043b80302f210c970d01a1b1b79732c5958
58c8387c670d61282c1000812ffc65fe2cfb837b8c8801d70f4033b5869c6eaeb4567a70e075e2bbdf534f3d05440087d119130a10c6230c22ccb67c5e2002da
2c1987573845b0852b6a2c6dcd1140df78e38d6205d007940323623ae4841a5740a3bebe9e836f74d6304d0d75be5f32845d41060307c9c344d324ac43100c01
110ddd134a885132ec37aaca9a9d5ada425523f2d95d0f42ccb052cf84751548166308c226e59273cdb80bb9d218af0a6f080f11b3b0109e028407c9d0469186
1233a22703c271cb6d87dbc6a21f2e63f78ddbd1282cf39def7cc7c5c601b7cf316e4a7bc088de2e6e050ab3aa3e81beb9538f4999d7ebca45e2f60d6345e9fb
b74004d67f6543e74ddeceb3a7ed5d78c131e49141d28d1b37fa04cf39024010cdaeb59b3db76d50fe1a5003bbe049dcd05ed78fe6524711027677f506ece8e9
eab69b91e3c7fbc8f4644024b0b3e31d4eb8ae9526049ceac686869d3b76f0df3b3b3a0af2f3ab2a2b0967fbfa607dacbfbf309d2e2d29e10ff766324e5d6747
27c92d9b37d364f3a64d1dad1d89bc04b4a51e100473c585457af6e0f5a4353b00a190636b6a1c2527964ae60ed6f99274367780eb492bbc030234214f31a066
a6e13da193fd12e8d9b56b17e006be0b172ed43f8fd8472d2ef3d5575fcd35e6a9414370c9f59b3b772e3d9f7bee398e2428f7301713803502d35a0156a8c444
86069d6c4b49c822652b13c704a289123c8630de8c2ca512fa804ea44aa12b13231b660d50dc430ca504505a6eb46def674f6d49ea8495d84476bf64a107cb41
30047433d119ae713f8dc874664d7fb541980ea10940c470e795d0014f20cc5a4330eaa388e69424a0d6b6a109952889a19e5a0dd56ae84a769fb975f440785f
6210ad020d9653d2de636125aaf4a02b51f5709b5a23bbdd228a7270d54d810b6f63f83ee131645c38feab5ffdead9679f05dfc2df360c2f844ac23e40df1b82
e529a9f388debf0522b07eab0ded57471dd973e2adbea8d8700e86072687dade9525633bf29584ed9c8a33cf3c5328803b66a3f33dc399d4af1ef423161c4fc4
44a71b1b9bf593ebcb2acf4b81d9a423dadcd4ec1c3a277ad376e4f011a525650462b1785f5fb6b3b3abadadbda5a5b5b1b109c5e309011b85eded0e8563dbd9
d5d50d681a1b9a64e0695f5f9f8a586facbcaadce39d83f687e5cb094c9f3a8de630f7b9e79e77f8819d23ca8775e5988b56e1b8c662b1010d7339606aee9d9d
9d9ec60e1b4c446ad15edd62210b2002d17f5f5abd7a3594a70f2c16c075430844b0a4388398f2673ef319ceace8e78d37dec8a19e33670ed70c4c9f71c619e0
d253ba76ef0f471894281115e52d42105973a1c3c01c63b18282026a8471835678b56c4ed2ba30290125340984375f93652e33d54a39b1929292969616c0aa07
b70525b98d2e060684bc3a940654d5c3db8911f62dd42d614d7ce1341db52c695ccaa8c218d45681c55a2974b1091f9b20496b41072928a4151741e401202a24
dfdedece59d639954c10a32ba41fdd12d0905958c9049199aa42a1b9d191b64a0689029a684b259f5ee13277dedbc51ee0aa0b9a036b9f5ef5a0a1cb8083c23b
61221f15c5c76c245f20c97807082ef160ac35a4f6bd97dfad674a0e8e1531efc70211580f58cf46448e0ab2e9b93f362ef22d0bc4d8df8e8d1d69a7722ab9c0
22039b366d6a6b6b7336ec72475a95869045b813d45c79e5954af4a96d0a30a75220bb3f1bebdcd303735b9a5a7cc62b2d294da70bfbfb631ded1dcd0338de96
cbf5979696558faa2e2d2973d453a93ce7d039f79c779e0dea0c402e3c0a594eeb96cd5b5b5b5a853574d5dada96cb64cb87571c7ae8c49a9a31ab57ad6e6d69
fbe4519f6c6b6bdfb469732291e4012d5cf8dfe0142ce0cf02028f7d4a1a85f26ca19cfefa07d3b0d5692f2b2b3377550e3f31c2f8909a72a0c45ffff0a05d60
c0ce2c98c8701e25ceb36889f32cf401a0b95db0cc6d01b8bff5ad6fe9d92b9b0e9620954a19570965f4bf72e54ac84e0c54a5d3a2fcffffaaa006226f708612
b0b2644a02c120cda5b274a07020594431a887d1bf14fabb891f7ae8213ac06e219d9a9a1a027ad0d62b07117b7886eaba0000100049444154272243019a0c0a
50c92cc0961b88ce8636a32010d241c97d19caa8d55687ca61eebdf7de2b10643bc13e8f3c9790f2506be36134d1b94264b208436d9644aa82983e1512c62032
6f215d296116686b8d84325c5a3e57dac6ca5dd8bac220fb5fe0ceb3c91b2bcc5a5bbbc5bd0bc71b1a1a44ab85cbbd8aec1cbb4b93f74b51fbbd1688c07ac00c
b95cce21413236b474909c52255c5107d8eb1290d9b50e1e10b76b9d0d2530424949490967c71727e542073ffad18f7c29b2fbfb7afb7a337bffe0706fa799ee
bea68696f6b6f6fe5c2c97cd1514a4cbca8649bbbb0670bca9a91924c18b8af2caf261e5c3caca4b8a4b0bd345f97905a9645e4f574f4f77a637d3a76d32c139
cf4bc493f158ccd0994cefe6cd5b3a9adb8b4a4a8e38e2e3e5e5156fbeb966dbd6ed13274e6a69695dbf7e434b73eb57bef20f575f7d8d33e6fa00c78b172f5e
b76e5d7777b723473558ec78ebaaa5a5e5c5175fe4127ac5738e844dc01601b50e3c6102d04dc9be94cbe5e0424f4f0f8881ce1c2ea650e8bb99d7310fcbc95f
b66c199ba8e2dd0b7ac07406e456cb1e7df4d18ebab7056b6732196319885f492b2f15c159e09e4aa5e082fef516168b02e48d6251349145410dcdf181940c66
c9a3c1e6ba722b98f5b1c71ecbd3f70eb09a5ae913a851cfa02155f84ea437f286401859924631110c0bdb06ba5522ab96b6aa742b4b3797bd1891bb4d56ad34
90d559be7c39bce3010801bb8dac1ae30719296b07c97d5326426a151a114325fc5b48e1a0982a2b2b450c425b552c2fcb384649a7d31496454aa4c84645e662
141377461edffb2354e21a26a0ca2e52858fe8fd5b2002eb011b3a903696c369dbc9dbdf81f036b1ed8b5165cb928144e01846dba90e8f43884273274a57527b
9d4b25a227849d4c0a35c778d6289dce2f2c4ea7f2931067777d7d4b738b28462291703cc4a063b9feb6b6368753f4b963cf9e7441812f90b563c7568f1a5556
5a9a9f9767eb2beceaecdcd3deae5351ec71b5b59c1a7020c69ad9d3952cc89b3871229deb76ee5cf7e69a813efbfbfff4da0a0293274dbafcd2cb7ce4f4dc0e
d351283a0ca464a96d82ce675353139f5dcce4d7bffef533cf3c23643173e64ce392416492c96479793979d97dc92ca00f5b199d005b8121859a30420885c362
4d5499af5a3c949485566232e79c738e12a4897edc074cb164c9122e39a79298ef661b366cd03f994c66e05f7ec03035c2e4e7e763408341113e0ca10a8e531b
833024adaf2508b8a367e53471253026de10c43081f426abe7907d7bca1a04a88dd486146320a9c94a81237d68854783325641b6acac4c891dc586b24131fe81
2b0d88330ebf955b7dc30d37786790d19bcecd8b6ee403e91fb0d2c4ecf4a6502d31f24a34191c5d15528830769daac109e275a57355160261181c614c870061
fa586825c8a0521fe45dbd1806218391862a7c44efd3021158bfd580b66fd8d6f62bbcc03b0084ec7b6758c91ffff847af3cce8e5d88783a8e16c6e10f6d35b1
4735e10c7a08dbd3a52525b2085f3bb61666916c696a25c6c51e40ed9616258e415161515e5e7e5b5bbb7d0f7f4539dc07147072201aa7186e06c63b5d6fe075
f3e62d9bd76eec69efcc2b1cf87dea71e3c641b4b56bd6e61714d064f5aa370a0af39389240fd793166892a709b13befbc539c478052789a261450ee103a93a6
2970f1faebaf2b0904470243928cf32fdbfbef3f0af72555b274661392ec4655079b3eaa34978248231a082f55c89d67d5d044212b99fb4d37ddf4e4934fb286
67b508a91e58434a20101e1ee17542497d5a0b8382188025ab0a23c51396e2c9d08ac1f15636f4a9166ffa0a07c9e286124d060bdfc268850848d160ad0ef14c
a17f3ad0ca349548f1ca09b08c2c01cdf14ac0376f80582c1613b6fae52f7fe9db1d6b0822cd9b37cf2292318a264186c59079e9d3ac758b5185b13e3a373479
a46785aa904284418606af1893d5041f4caa442b9d6be53a31841e1412d30483f8fb9a605cf32e3c0cc50caa130d35b7451546f4fe2d1081f55b6d6807db88b6
bbfd6af3d96d0e806d6abf3ab4b620ff0b295445d8bed4859d0a68a4c49c342810ca2fb8e002d1bdfe5cffa8512388cd9c39ebbe7bef2b2d2e4d17142652099f
07db5bda73d9fee2a2928e8ecef6f63d5035118ba752795555c30b0b8b3299de9696d6356bd6ae58f1e7eddb776cd8b0d107c6d1a36b6a6bc7a5d385cdcd2d5b
b76edbba652b9fbd60e0f7a36b8b8b4bd6ad5dbf79e3e69ece1e3d34d4379a4b4f67a666744d7dfdeebbeefaf119f3ce185b338692e974baa5a505c0f92ec4f3
a59b1949c52e4006f816243df9e4938985a3a8502d4a89bee83499c4b3522085fb922a59294094ea598bc048031facc7c24a74ee39f2e69b6f02e5d0240c2a00
4a49c6ccecf5a357ad5ac5d9f7b2615b7d6a482cf48657e2251ec69545780b8409840f8386ecbea9b6aa9042eb2e1d24a3bfa564b0ea6f32a1436ae8dfe8e431
0a83cecaf10a659563109ecd318164bde18821f7abbb5f8a573bd884c550e85fb9159122fd5bdf471e7964eddab5b24093b515e211797ce8cab5aac458261b9a
e39520623a27893762d00d70cb0662f35068db9354482c3497d57fe85c7944efd30289f7d9fea3d3dcae1d24eeadad6967db970823abd0235a16b24393e083d8
fa679c7166229104c793264f7ae185df7dfbdbff585151396bd6d1b34f3ce998638e1d3e6a645b73ebba37d60849a75279e09b70221687dde2d415e5956565c3
0e193fa1a666cceedd0d5bb66c7dfdf555afbcb2fce5975f59b9f22fdbb66d6f6d6eedefc98e1a5b73d861871f7bcc7182d4dbb66ecb74f5945755eed8ba9dc2
2525a5734e9ef3e31fdf5d5d3dfa965b7ef0ec33cfe5e717407c8185458b1611a0e1f4e9d30543128904e076b584bf77b8eebaebd4befcf2cba6133bc03f2e0f
8f06a3fb2ac02f633a5a09c5f0ee7991fc65e32b913efffcf3be6e055e16031740b9561f809e461c12c41af4e4d86edbb66dfdfaf56e41be70049a6c32a42931
a4b5ff8095075e08a871190c0d629c0a84915518ce03d4001f502694cf9d3bf7b2cb2e4f2492e36bc74f3a74d28bbf7bd107c07f7ef49f9f7aea57cf3ff3fc92
250f8e1d3f5ef3a6c6a6ad1b36d5eddce5cba1ae7a7b32cd4d4d1d7bf6f467738978bcbc6cd894499339c515c3ca737dd9c6bafa86edbbda1b5a52a95469e5b0
dab1e3c68c1eb3ab6e577353737b4babde0452ca8695df7bdffdbff997dfdc77dffda79c7ceab5d75cbb74c9d2b973bfe0aad02a9148886e738bdc2bf3e7cfbf
e8a28ba64c99f2cd6f7ef3f6db6fc7f3e67c543ce69863f8bc5e0c3a3ca0441f163316e485bfe9745a00447cf6aebbee62ccfc7ce1fa3c4e74494989a08d92a0
4c604c849d350f8551ca023c0629bbb9fc2ebdf4d2d34e3b8d3fa124a2216d8108acdfebf28169041a1020867100028330b2187dc1142949808b41cec9adb7de
7ac925974c9830010e56550d6f6c68549bda1b49a81d33f6c8238f3cece31f173e1e336e5cacbf7fe3da757575bb8c028c3c5d5d06c282e203804cb47ad2a449
e4a74c9f56396a785955794d4dcde4c9537c48e487befaeaab7c523114830e2b2d13e1fde279e709688c1f375e3f5cd7b3ce3a4b557d7d3d742b2f2ff7fd8ace
3477aa79d6805b0f10d3106e1de392dcb163074db43aa064a62c165ed386a31593b2e4ac59b3162e5c58c564c387b30f9fda070373a18c262830b01ec46b281b
110bd80652266593b163c762ac26ab2a8c68e85a2002ebf7ba7676bcad1f0834804e282cfa8130b20ac107310c310882c2b1c965b30bce3d17dccc9933e7873f
f8c139679fbda77d8faa782c2604f1dfafbee69f1efea7fbefbf7ff1e2c5175e78e1b0ca8a3d2d6d3bb66ccb6673c2d67d037f44938ac713ebd76fd8bc794b6b
6b9bc0f484091f9b366dfaa44993c5afb9c0a06dfbf6edd4103487bca565c320f535575f5d5c54bc63fb0ea39414173baea6da9bc93435366244331f7df451d1
4ceeaa2a007de8a1878a086fdcb811689a8e7ecc450a22c91f507261b098214c040fa6b9f6575d75d5cf7ef6b3ebafbf9e59bef6b5afb1cff7bffffd175e78e1
e9a79f66ba003d24c95392ceacad878858c0c2498349a54c24450a231aba1688c0faddd60ef806b2fb03d9f1081f9a01351478850864006b4c28f420052b8964
12b0fad8c89905c7e79c730e882c2a2c22939fcae3fc1e71f811878c3b64c1b90b6e1cf8a3befb2fb9ecb2bcc274435dbd50e3c05f9cefdaa55b7dc2321ef496
2d5b44099c40e8cc438fc7129d9de2935d902bd7dbdbd3d179f1c5177ff3aaab20752c16e3509b028626603a2f2fbfb2a292ce84c537a4804f15bcfbd297be44
b7c99327abe5cb1b4b08de05a356f3034a46ecebebf3e5d0a0f830224d280f85172c586046a3478f3eefbcf35c422fbef8223156352f4638a08a0dd1ce6d15cb
dab6f78fb64c81492db42c3ea2a16b8108acdf6dedc0c17eab210b8217a116238b42560a5b435bc7461675757616e41760008d2a31100e6f369755022873b96c
6f6fa6b7b7b7baba5a84f1de7beeb9f22bff505452dc58b7bbbf37d7dddeb975f3966c6f5f71619180754b53f3ae9d750df5bbdb5bdb3af774e8b9a3a343dbfa
9d3bc5a94f3ce9a4af7ef5aba525a5fc654320b54641afffe5f5c68686534e3d05cad361fcf8f1421f9c715580f2b8e38e3b6b6f9c84ce6565037ff2ae216dd5
7e0004a03d11dc61612c5813ec09ac31f454658e9ffffce7cd8ec5e88fd8d9dd199a44e9a005d887ddc222b21eb2e2b283021133142d1081f5df583588f07609
1801d106ab30b20ae12361d82deb84707765b3d96c6f265358cc8fee6f6e6a1af085e371c749553231f00b703ddddd24f3f3f20bf2f221723a3f9d4aa478d947
7efc4832130efdd8b4c3a6f77476373735d7edacebd8d3a155ba201d8fc5f10ae1afaf915d1d9db1fe9800e5f7bef7bd299327bb060a0a06ee06280ce6f4d3b0
7b77f5e8eaaa11c365c1623299e49ebb1b44bde1b51250a809e509ab351d916bc2b2079a98cbb88c6020e6925280e30fb2856b000d0bb398270b311f42219126
0a2909ac698eb48a2858806502c34a4c8464c3e6c44434442d70f080f5c168404080ecf8b72b074d5028c7203cb0936a22852c70393079f9f998583c5e515939
c0fcfb7ff1580c15a50b4b8b4b30085e5b92442c7ee411477ef9b22fcffce4ac1b16ddb074c9d2071e58f2a9599feaedee6d696cee68eb686b69438958229bc9
2a04d6c97802585f78fe05c71d732c3e9518f83374c007855d1bb1586c5879f9848f7d2c168bede9e8e02f3bcf4eef9a356bc09f8f8dc964321e8f2b942a09a4
b912a95607943a3b3b198db9a8441363ad5ebdfaf1c71fa75eb82d5c1baa6842eca5975ebaf2ca2b1f7ae8210177684e554d585bab772288dfdfdf0fd00d8479
27b10f4db9457cfb5cc2e67c7b795432542c90182a8a7eb8f504d3fb124f1c829f316fdee29b6fbee8c20b3f35ebe88b2fbce8919ffeaf3b6ebffdc4cf9cc813
dfbdabbebe6ed79eb6f66c5f5f5e2ad59fcb693e73e6cc534e3e1903bfc031688362ec16c01a9c39c3cab76ddb26be4146ec1b26823f444c951411937e9014f4
34224da88da9aaaa3afcf0c3453f82f24a30c400f4a2458b1e7ef8e1850b17de74d34d0d0d0de4b5a2bc4911db2f417c93d29c938e81fb1f05297fac5b000003
f349444154c8deaf29a2c2a16b8108ac0fc6b5e303025350258e4c3f7804627ceebbe28a2beebffffefbeebbefe4934f8650f5f5f5a21c006bf7eedd04e6cd9b
3763c60c0d55c9c22f6d115e8a30400a608580033773fbf6ed5259c2cac90422890929e6405378a71b059e9a2c1a3972e4ac59b340368ca6b3aae018ba727c28
83cbb2644cfcb1c71e6b6f6f1724e17d137b17629650ab6de83364a334b2c07bb5c0df552e02ebbfabf9df6170b8139005ac402e1006cea0b014649f7df6d90f
3cf0c0bdf7defbd9cf7e16ce026b323e1f9d74d249fa5322056a7a0890a4951232c05787471d75d49c397394007af101182dfe60082504100605468a640f2885
d10d416784a17f696929dd281f140832a67fdd75d7cd9f3fff965b6eb9eaaaabdc34cf3df7dcd6ad5b35f99bc41a6c18c48cc220818fd2c80243c20211581f8c
cb0447c04a00178e24479b96f00510032f9fd7c68c19b360c1827beeb9e7d65b6f15fd80d4e3c68d9b366d1a313ea614c1650d758564815d40bde1c3874f9d3a
55c9c48913b5c2f05ea50692a220b62f83ff00c8948d6282668a09241bf4576bfa0a4f3ffdf4db6fbffdf2cb2fafadad35e58b2fbe78faf4e9caff269957e859
2088308348238a2c30542c1081f5c1b8527004ac0470110ce166062db9c018e0a596f73d62c488f3cf3fffd1471f3df6d863c3efe141e7200cda481203c4421c
9ac8221700871a03e06ebef9e673cf3d17af9511213e3e90a10799413e941ca094864167fd1b91da22cb1493c59b02d4367d2524dd554158498814098c1023bc
5f528b08682bf2f3939ffce4b5d75ec3ef57382adc9f05a2b2bfbf053e9c603dec43fd53595919e6575d5dcdbb14a77ee9a5979e7aea2985bc662902f152315f
815dd036d8a4bcbc9c37bd74e952dee565975d16e4f543f82d447290de527520b234a4ed60cf789a07f530aea550a524f00a950c6a5e5353a38992fd925a44c0
286ea9c58b17cf9e3d1bbf5fe1a8704858e0ef8f9d1fb8061f4eb0fec0cd180d185920b2406481036b8108ac0fac7da3de87ba0522fd230b1c241688c0fa2059
88488dc8029105220bbc9b0522b07e37eb44759105220b441638482c1081f541b210079f1a91469105220b1c4c1688c0fa605a8d4897c8029105220bbc830522
b07e07c344c59105220b441638982c1081f5db57232a892c105920b2c041678108ac0fba2589148a2c105920b2c0db2d1081f5db6d12954416882c1059e0a0b3
c05f81f541a75da4506481c8029105220becb54004d67bcd10259105220b441638b82d1081f5c1bd3e91769105220bfc95053eba9908ac3fba6b1fcd3cb24064
8121648108ac87d06245aa4616882cf0d1b54004d61fddb58f663eb42c1069fb11b74004d61ff10d104d3fb2406481a16181ff070000ffff20cfc5c200000006
494441540300d9111b4821eb56020000000049454e44ae426082
]=]

-- Clan artwork from LogoBig.png, encoded as colored rectangles.
textures.emblemPng = [=[
89504e470d0a1a0a0000000d49484452000000720000005a080600000064220226000007264944415478daeddd4b4c1b
471800e0b10d6e4c09a98d959618d29eda8a2610050c44724f9c9a548ea2282202a942ed85624e113d453df5c82aaa54
a09c722312823cb0541455e2d25a2ac2908731483de1aa4482084c6a619b18d9eda15d75d9aeed99dd99d97fb6fb5f92
88f5ae992fffcceebc16213becb0c30e3becb0432b1cb44f188dceb7968ac50f2a1df34ed319afdef3f7f4f4dc655110
4b4b4b9fb32ce8a36cf6e9c7bdbd4f85808c46e75bd3e9fd84d6cfceb7b595685ca3542cce0683c1019adf39d0dcf28c
47d61c150a43acfe2352837cf4f0c1b5577f6466ab1d47039416264f4439f2b95c30140a3da77d5e27b513b95cbff240
fce75a37e2f1f8b468882cc330e45464e312420885c357377c3e6f1bb72f6e10d30cc48e8b17dd2cb2d130e4775ffcf2
59436dd3cff76eedcd54c3a4958d3430579f3c29988128ff3d168bb5d3beb9721a416c3cf9e1df0d77c9791d07134266
4240f4d4d5c56bddee299a980ec388c74ab574bfff4e639ff20e964526eabd018282c8e24ed6410d112174faec09c7cb
addc9c12b3a9e9cced60303860a43d73ba5c378c629220968ac5593dd7aff45db41069623a68212a310ff347b39fde6e
b849fb81bdd6ed9ed283898b48fb191507911626511bd978eafd2b66dd5ef7f4f4dc3d2a148648db4c11101142c8689b
495cb5debbb537834aceeb3cb3516f66e2568bac10f53cab2adb54a677adfd771afb90b374df0c44d2cc140d11e7f7a2
faf821639e3e7bc2c1139114d32cc4c59f162fe841e4d646aa315f6ee5e6fabff5d6f044a485c93213dfaaf72ef3ee4c
37dc69fec337f9c895af3d1366dd04e1b69990ab53539e23210609a61511a98e7e98192e97ab17f7d862b1b86835444b
64a49e6e379a850801b162468e0c7fd96c45441a0fdfbc11712c342125499aeeecea4e45a3f3ad5643a485c90bf1d1c3
07d73abbba5392244d1355ad92244dfbfdfe3ef9df3e9fb72d1cbeba010590f6c8be9ec2e585a89e03b5bbbb3b333a3a
3a503523d5880821944eef272065266e011e150a4338cf99a499c93313d513d9fc7e7f5fb9cc74fe5b0f47a26a446898
b8d5a95c70b89d06b8983c11cb4d64f3fbfd7d23c391a826e4c87024dad915bcbc9e4cee943bb99998b158ac9d1491b4
07a8d6ed9eaa34660a01112184d693c99dceaee06535a673643812f5d4793a64448898a150e8b97ab097a4e0483adaa1
23ca7f7aea3c1daa8c2c0de773f955dc8b9985190c06072a61562b381c4cad21242888a9cd94e3f8fcd8e3660e651ba9
54fee8dcb9b72b5d98f5dd6c2c166bafa9a9e95017483c1e9f56670e49c195ebce2b370e48fa98c302515d53e673f9d5
f1c989b0e6cdcef8e444185266a6d37b475aed963a33490b4e2b33cb652214447526aa11fff3f8a1c4acd456f2ac66b5
a63bca987abbba9498e532114275aacec6728865fb5a95d56cb52a965535ab9eebc26ad40272758a8b58b68b0e4235fb
baf4da417bbd0724c4facd4fe68c56a7589de632264e158b1042271b4e3da389997d755060b178070262cbbbefcd6cf9
66fec4c9461cc4aae39132e6e0e0604db513fd964a3903cd2dd430bd6fd6bfc16a2596d9886b8984932622f678a4dcf3
8373ecf9b6b6d28baddf2fd068332b152ecd36131a224208ad2cc7177011b167088c4f4e845796e30b38c7ae25125432
b3dae76965a6151089a67a9881c97a8da4551089e7ecf0c4f4f91a6b21ad91848ca86bf2951532d36a88ba67d1f1c0c4
1df120c5b422a2a1e99024987297172966b5110f524cd22a581444c3f35a7131e55fca4c4cad5113ab205299a00c1513
a9fa6d7921663219c41b91da4c738898483524c60351eee1e28d4875c900744c1e8838552a0b44ea6b3f44c6d43bef14
022293453ce39313619c11134898a56271564f26ca83cf6623325b8d35264901d699493348576841ca44e6cbea786426
3261599e72561d1444e6eb23c72429200aa6c8885c16ba5a05133222b715cbd031abb591326226930189c875e9b9a899
a9cc44b31ef6c1ed21201a26f4ead4d4cd2044c11409d1b45d3da0638a8668eaf62c50314544347d9f1d689832e25a22
e1140911c486497a31696f7c44ba0e121222989daf4831d3e9fd44eef0f012a2b760a857de7841b44c441077befa6a74
f405ceea2f84f11a0ae572b94ad9863b2d033222b8bde87033530d418aa1f7735011416e2aa8079324b370bbd9444204
bb3b244b4c9c6e36d110416ff3a917b31ca89e2c140511fc7ead4630ad7c6323e4c6bba4987a334f6444617650a69d99
0863b5b04888426d85cd0b736539be3026490184fe672f02b512a6889928ece6f4ac30d793c91d113351e8b70cc898ea
8df6f4446a33e510b53ab5c4eb22c6242990cd1e6c1bc9cef56472279b3dd816b53ab5cc7b3fe42c22c54c6da61cf267
44cf44cbbcc0259fcb76936266b307dbf95c7ed52a8896801c9ffc7eab1ae68f8f1f67e49fcbc758a13ab5dc2b957030
b5aa641b122866a536d36a6da26521956da6d616a5566b13edb0c30e3becb0c30e3becb0c30e3b4c8abf007fe9ff11f6
51e0dd0000000049454e44ae426082
]=]

-- Each fallback rectangle stores x, y, width, height and a palette index.
emblemPalette = {
    0x1C696A6C, 0xB26B6A6C, 0xE5747475, 0xFD807F80, 0xA58C8C8C, 0x5EC76393,
    0x39D66B98, 0xFCA0A0A0, 0xFCEF70A6, 0xA9ED72A6, 0x51AEAFB0, 0x2AB1B2B2,
    0xA8F285B4, 0x6BF783B5, 0xFDF78EBC, 0x30BDC2BD, 0x9BC0C0BE, 0xFAC0C0BF,
    0x31BDBDC3, 0x2FC4C4C4, 0x62C8C8C8, 0xA5CBCBCB, 0xFACECECD,
}
emblemRects = ([=[
140401010c150408010b1d040f011542041801155a04010113130501010c14050601081a051201172c05010116400501010c
41051a01175b05010115120601010b13060901081c061101172d060101163f0601010c40061c01175c06010214120701010c
13070801081b071301172e070101163e0701010c3f071d01171008010107130801010c14080701081b081401172f08010116
3e081d01170f090101061009010109110901010a140901010c15090501081a0916011730090101163d091d01175d09010114
5e090101150e0a0101060f0a030109120a01010a150a01010c160a0401081a0a170117310a0101163c0a1d01175c0a010114
5d0a0201175f0a0101150d0b0101060e0b050109130b01010a160b01010c170b010108180b1a0117320b0101163b0b1d0117
5b0b0101145c0b040117600b0101150c0c0101060d0c060109130c01010f140c01010a170c01010c180c0101161a0c0f0116
290c0a0117330c0101163a0c0b0117450c040116490c0d0117560c0101165a0c0101145b0c060117610c0101150b0d010106
0c0d080209140d01020f150d01020d2a0d0101152b0d090117340d010116390d0a0117430d010116590d0101145a0d080117
620d0101150b0e01010a2b0e0101152c0e090117350e010116380e0a0117420e010116580e010114590e0a0117630e010115
0c0f01010a0d0f060109130f01010f140f01010d2c0f0101152d0f090117360f020116380f090117410f010116570f01010c
580f0c01170d1001010a0e10040109121001010f131001010d2d100101152e101201174010010116561001010c57100c0117
63100101150e1101010a0f1101010f1011010109111101010f121101010d2e110101152f111001173f110101165511010110
56110c011762110101150f1201010a111201010d2f1201011530120e01173e12010116541201010c55120c01176112010115
101301010e301301011531130c01173d13010116531301010c54130c01176013010115311401011532140a02173c14010116
521401010c53140c01175f1401011531150101163c15010115511501010c52150c01175e1501011530160d01173d16010115
501601010c51160c01175d1601011506170101012f170f01173e170101154f1701010c50170c01175c170101156917010101
05180101050618010108071801010c2e181101173f180101154e1801010c4f180c01175b18010115681801010b6918010108
6a1801010504190101050519030108081901010c2c1901010c2d1913011740190101154d1901010c4e190c01175a19010115
671901010c68190301086b19010105031a010105041a050108091a01010c2c1a0a0117361a020115381a090117411a010115
4c1a01010c4d1a0c0117591a010115661a01010b671a0501086c1a010105021b010102031b0701080a1b01010c2b1b0a0117
351b010115381b010115391b090117421b0101154b1b01010c4c1b0c0117581b010115651b01010b661b0701086d1b010102
011c010102021c010108031c010103041c0701080b1c01010c291c0101142a1c0a0117341c010115391c0101153a1c090117
431c0101164a1c01010c4b1c0c0117571c010115641c01010b651c0701086c1c0101036d1c0101086e1c010102001d010102
011d040103051d0701080c1d01010c2a1d0101162b1d080117331d0101153a1d0101153b1d090117491d01010c4a1d0c0117
561d010115631d01010b641d0701086b1d040103001e010101011e010102021e030103051e0801080d1e01010c2b1e010116
2c1e060117321e0101153b1e0101153c1e070117481e01010c491e0c0117551e010115621e01010b631e0701086a1e010104
6b1e0301036e1e010102021f010102031f030103061f0801080e1f01010c261f010114271f0101152c1f0101162d1f040117
311f0101153c1f0101153d1f050117481f0c0117541f010115611f01010b621f0801086a1f0301036d1f0101020320010102
042002010306200901080f2001010c262001020c272001011728200101162d200101162e2002011730200101153d20010115
3e20030117462001010c47200c01175320010115602001010b61200901086a200201036c2001010204210101020521020103
0721090108102101010c272102011729210101162e210101162f210101153e210101153f2101011746210c01175221010115
5f2101010b602109010869210201036b21010102052201010206220201030822090108112201010c26220101142722030117
2a2201011645220c011751220101155e2201010b5f2209020868220201036a220101020623010102072301010308230a0108
122301010c262301011027230401172b2301011644230c011750230101155d2301010b5e2301010f68230101036923010102
0724010102082401010309240901081224010112132401010c262401010c27240501172c2401011643240c01174f24010115
5c2401010b5d240101175e240901086724010103682401010208250101020a250901081325010117142501010c2625010113
27250601172d2501011642250c01174e250101155b2501010b5c250101175d25090108662501010367250101020926010102
0a260a01081426010117152601010c27260701172e2601011641260c01174d260101155a2601010b5b260101175c260a0108
66260101020a270101020b270a01081527010117162701010c262701020c27270801172f2701011640270c01174c27010115
592701010b5a270101175b270a010865270101020b280101020c280a01081628010117172801010c27280901173028010116
3f280c01174b28010115582801010b59280101175a280a010864280101020c290101020d290a01081729010117182901010c
262901021427290a011731290101163e290c01174a29010115572901010b582901011759290a010863290101020d2a010102
0e2a0a0108182a010117192a01010c272a0b0117322a0101163d2a0c0117492a010115562a01010b572a010117582a0a0108
622a0101020e2b0101020f2b0a0108192b0101171a2b01010c272b010116282b0b0117332b0101163c2b0c0117482b010115
552b01010b562b010117572b0a0108612b0101020f2c010102102c090108192c0201171b2c01010c282c010116292c0b0117
342c0101163b2c0101163c2c0b0117472c010115542c01010b552c010117562c0a0108602c010102102d010102112d090108
1a2d0201171c2d01010c292d0101162a2d0b0117352d0101163a2d0101163b2d0b0117462d010115532d01010b542d010117
552d0a01085f2d010102112e010102122e0901081b2e0201171d2e01010c2a2e0101162b2e0b0117392e0101143a2e0b0117
452e010115522e01010b532e010117542e010112552e0901085e2e010102122f010102132f0901081c2f0201171e2f01010c
2b2f0101162c2f0a0117392f01200c3a2f0a0117442f010115512f01010b522f020117542f0901085d2f0101021330010102
14300901081d300201171f3001010c2c300101162d300901173a300901174330010115503001010b51300201175330090108
5c30010102143101010215310901081e31020117203101010c2d310101162e310801173a3108011742310101154f3101010c
503102011752310901085b31010102153201010316320901081f32020117213201010c2e32010c162f32070e173a32070e17
41320101164e3201010b4f3202011751320901085a32010102163301010217330901082033020117223301010c4133010115
4d3301010c4e3302011750330901085933010102173401010318340901082134020117233401010c41340103164c3401010c
4d340201174f340901085834010102183501010319350901082235020117243501010c4b3501010c4c350201174e35090108
573501010219360101031a360901082336020117253601010c4a3601010c4b360201174d3609010856360101021a37010103
1b370901082437020117263701010c4137010815493701010c4a370101174b370101124c3709010855370101021b38010103
1c380901082538020117273801010c483801010c49380201174b3809010854380101021c390101031d390901082639020117
283901010c473901010c48390201174a3909010853390101021d3a0101031e3a090108273a020117293a01010c463a01010c
473a020117493a090108523a0101021e3b0101031f3b090108283b0201172a3b01010c453b01010c463b020117483b090108
513b0101021f3c010103203c090108293c0201172b3c01010c443c01010c453c020117473c090108503c010102203d010103
213d0901082a3d0201172c3d01010c433d01010c443d010117453d0a01084f3d010102213e010103223e0901082b3e020117
2d3e01010c2e3e010115423e01010c433e020117453e0901084e3e010102223f010103233f0901082c3f0101172d3f010108
2e3f010111413f010105423f010108433f010117443f0901084d3f010102234001010324400c010830400601173a40060117
40400c01084c40010102244101010325410d010832410401173a410401173e410d01084b41010102254201010326420d0108
33420301173a420202173c420101123d420d01084a42010102264301010327430d010834430201173c430d01084943010102
274401010328440c0108344401021735440102083a440101083b440101173c440c01084844010102284501010329450b0108
3a450d0108474501010229460101032a460c01083a460c010846460101022a470101032b470b01083a470b01084547010103
2b480101032c480a01083a480a010844480101022c490101032d490901083a4909010843490101032d4a0101032e4a080108
3a4a080108424a0101032e4b0101032f4b010104304b0601083a4b060108404b010104414b0101022f4c020103314c050108
3a4c0501083f4c020103304d020103324d0401083a4d0302083d4d0101043e4d020103304e010101314e020103334e030108
3d4e0101033e4e010102314f010101324f020103344f020108394f0104013a4f0102083b4f03010332500101013350020103
35500101083b5002010334510201033a51020103345201010135520101023a52010102
]=]):gsub("%s+", ""):gsub("%x%x", function(byte)
    return string.char(tonumber(byte, 16))
end)
