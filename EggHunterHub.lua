-- EGG HUNTER HUB v7.64 · lógica (el diseño va en EggHunterHub_UI.lua)
-- Instalar: este archivo en autoexec y workspace, y el diseño en workspace. Para actualizar a todos: subir este archivo y version.txt a GitHub.
-- El número de versión va en DOS lugares y tiene que ser el mismo: SELF_VERSION (aquí) y C.VERSION (en CONFIG).
local SELF_VERSION = "7.64"

-- Partido en dos a propósito: entero, el buscador de versiones lo encontraría antes que el de CONFIG
local VNEEDLE = "C.VERSION" .. ' = "'
local function __verOfText(v)
	local dot = string.find(v, ".", 1, true)
	local maj = tonumber(dot and string.sub(v, 1, dot - 1) or v) or 0
	local min = tonumber(dot and string.sub(v, dot + 1) or "0") or 0
	return maj * 1000 + min
end
local function __verNum(src)
	if type(src) ~= "string" then return 0 end
	local _, b = string.find(src, VNEEDLE, 1, true)
	if not b then return 0 end
	local e = string.find(src, '"', b + 1, true)
	if not e then return 0 end
	return __verOfText(string.sub(src, b + 1, e - 1))
end
local SELF_VERNUM = __verOfText(SELF_VERSION)

if not _G.EggHunterLocalRun
	and type(isfile) == "function" and type(readfile) == "function" and type(loadstring) == "function" then
	local okL, fnL = pcall(function()
		if not isfile("EggHunterHub.lua") then return nil end
		local srcL = readfile("EggHunterHub.lua")
		if type(srcL) ~= "string" or #srcL < 5000 then return nil end

		if __verNum(srcL) == SELF_VERNUM then return nil end
		if __verNum(srcL) < SELF_VERNUM then
			print(string.format("[EggHunter] la copia de workspace es vieja (%d < %d): arranco con esta",
				__verNum(srcL), SELF_VERNUM))
			return nil
		end
		return loadstring(srcL)
	end)
	if okL and type(fnL) == "function" then
		_G.EggHunterLocalRun = true
		local okR, errR = pcall(fnL)
		if okR then return end
		warn("[EggHunter] la copia local falló al arrancar, sigo con este archivo: " .. tostring(errR))
	end
end

local __logTrimmed = false
local function __appendLog(file, line, maxLen, keep)
	if type(writefile) ~= "function" or type(readfile) ~= "function" or type(isfile) ~= "function" then return end
	if __logTrimmed and type(appendfile) == "function" and pcall(appendfile, file, line .. "\n") then return end
	__logTrimmed = true
	pcall(function()
		local old = isfile(file) and readfile(file) or ""
		if #old > 0 and #old <= maxLen and type(appendfile) == "function" then
			appendfile(file, line .. "\n")
			return
		end
		if #old > maxLen then old = old:sub(-keep) end
		writefile(file, old .. line .. "\n")
	end)
end

local __logBuf, __logPending = {}, false
local function __flushLog()
	__logPending = false
	if #__logBuf == 0 then return end
	local text = table.concat(__logBuf, "\n")
	table.clear(__logBuf)
	__appendLog("EggHunterHub_boot.log", text, 12000, 6000)
end

local function __log(msg)
	print("[EggHunter] " .. tostring(msg))
	__logBuf[#__logBuf + 1] = os.date("%Y-%m-%d %H:%M:%S") .. " | " .. tostring(msg)
	if __logPending then return end
	__logPending = true
	task.delay(1, __flushLog)
end

do
	local okE, exName, exVer = pcall(function() return identifyexecutor() end)
	__log(string.format("v" .. SELF_VERSION .. " iniciando • ejecutor=%s • cargado=%s • placeId=%s • queue_on_teleport=%s • archivos=%s • http=%s",
		okE and (tostring(exName) .. " " .. tostring(exVer or "")) or "desconocido",
		tostring(game:IsLoaded()), tostring(game.PlaceId),
		tostring(type(queue_on_teleport) == "function" or type(queueonteleport) == "function"
			or (type(syn) == "table" and type(syn.queue_on_teleport) == "function")),
		tostring(type(writefile) == "function"),
		tostring(type(request) == "function" or type(http_request) == "function"
			or (type(syn) == "table" and type(syn.request) == "function")
			or (type(http) == "table" and type(http.request) == "function"))))
end

local bootCleanup

local function __main()

-- H guarda ayudas en una tabla porque Luau no deja más de 200 variables locales por bloque
local H = {}

local bootWait = os.clock()
if not game:IsLoaded() then game.Loaded:Wait() end
bootWait = os.clock() - bootWait

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.2)
	LocalPlayer = Players.LocalPlayer
end

do
	local prev = _G.EggHunterBootAt
	if type(prev) == "number" and os.clock() - prev >= 0 and os.clock() - prev < 8 then

		__log("Hay otra copia arrancando, espero a ver si le sale bien...")
		task.wait(15)
		if _G.EggHunterInstance ~= nil then
			__log("La otra copia ya está corriendo, esta se cancela.")
			return
		end
		__log("La otra copia no llegó a arrancar, sigo yo.")
	end
	_G.EggHunterBootAt = os.clock()
end

local function abortBoot(reason)
	_G.EggHunterBootAt = nil
	__log("No arranca: " .. tostring(reason))
end

pcall(function() LocalPlayer:WaitForChild("PlayerGui", 30) end)

local BOT_ID = tostring(LocalPlayer.UserId)
local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local ARRIVED_AT = os.clock()

local httpRequest = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local queueOnTeleport = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)

pcall(function()
	local seed = math.floor(tick() * 100000) % 2147483647
	if game.JobId and #game.JobId >= 1 then
		seed = seed + game.JobId:byte(1) * 7919
	end
	seed = seed + (LocalPlayer.UserId % 100003)
	math.randomseed(seed)
end)

-- ===== CONFIG =====
local C = {}
C.VERSION = "7.64"             -- igual que SELF_VERSION, arriba del todo

-- Archivos y actualización (GitHub)
C.BASE_URL = "https://raw.githubusercontent.com/X-Force-Egg/EggScaner/main/"
C.SCRIPT_URL = "https://raw.githubusercontent.com/X-Force-Egg/EggScaner/main/EggHunterHub.lua"
C.UI_FILE = "EggHunterHub_UI.lua"
C.VERSION_FILE = "version.txt" -- solo el número (7.60). Se mira primero: el script entero se baja únicamente si hay algo nuevo
C.UPDATE_CHECK_SECONDS = 600   -- cada cuánto pregunta a GitHub. Más seguido no sirve: él guarda sus archivos unos 5 min
C.UPDATE_LOOP_SECONDS = 600    -- lo mismo para el que no salta
C.UPDATE_FROM, C.UPDATE_TO = 30, 200   -- entre qué segundos del ciclo se puede arrancar una versión nueva
C.UI_CHECK_SECONDS = 900
C.PRICE_CHECK_SECONDS = 900    -- precios.lua nuevo: se aplica al instante, sin saltar

-- Arranque y red
C.PLACE_ID = 0                 -- 0 = aprende solo el PlaceId del juego de huevos
C.QUEUE_ON_BOOT = true         -- se encola para el siguiente servidor apenas arranca
C.HTTP_TIMEOUT = 12
C.NOTIFY_TIMEOUT = 6           -- el de los avisos: si el Worker no contesta se reintenta (él ignora los repetidos)
C.SAVE_FILE = "EggHunterHub_state_" .. BOT_ID .. ".json"   -- un archivo por cuenta
C.SAVE_DEBOUNCE = 0.7          -- junta las escrituras del archivo de estado

-- Bajo consumo. Los gráficos y el sonido de Roblox los pone la app Auto Reconectar (5.10 o más)
C.LOW_POWER_MODE = true        -- apaga el render 3D (el juego en negro); false si quieres verlo
C.FPS_CAP = 20                 -- límite de FPS (si el ejecutor tiene setfpscap)
C.FPS_REST = 10                -- mientras descansa: le deja procesador a los otros Roblox del aparato

-- Ciclo: el juego renueva los huevos cada 5 minutos EN PUNTO (:00, :05, :10…)
C.CYCLE_SECONDS = 300
C.CYCLE_OFFSET = 0             -- DEBE quedarse en 0. Si algo no cuadra, el corrido es el contador de la página, no el juego

-- Escaneo
C.AUTO_REFRESH_SECONDS = 4
C.ARRIVAL_FAST_SCANS = 4       -- los primeros escaneos en un servidor van más seguidos…
C.ARRIVAL_SCAN_DELAY = 1       -- …a este ritmo
C.FAST_RETRY_SECONDS = 0.6     -- el juego recién cargado aún no contesta: se insiste
C.SCAN_TIMEOUT = 25
C.STALE_CLEAR_SECONDS = 12
C.STUCK_HOP_SECONDS = 75       -- sin ningún escaneo bueno en este tiempo = otro servidor

-- Al reiniciar: verificar que ya salieron los huevos nuevos (unos 8 s de noche y 5 s en salir)
C.FULL_EGGS = 10               -- con estos huevos nuevos a la vista avisa y salta
C.VERIFY_SCAN_SECONDS = 0.4    -- ritmo de escaneo mientras verifica
C.VERIFY_MAX = 18              -- tope absoluto de la verificación
C.HATCH_SECONDS = 5            -- lo que tardan en terminar de salir desde los primeros
C.ARRIVED_NEW_AFTER = 5        -- el que llega con el ciclo empezado toma como nuevos los que ve desde este segundo
C.EXPECTED_EGGS = 70
C.FILL_RATIO = 0.85
C.FILL_WAIT_MAX = 13           -- bastante menor que SEARCH_WINDOW
C.FILL_STABLE_SECONDS = 4

-- Avisos
C.NOTIFY_RENEW_SETTLE = 5      -- no bajarlo de 5: el Worker toma como repetido lo que llegue antes del segundo 4
C.NOTIFY_MIN_REMAINING = 50    -- con menos que esto para el reinicio NO se avisa: ya no da tiempo de llegar
C.CLOSE_REMAINING = 38         -- igual que CIERRE_MS del Worker: desde aquí ya no cuenta servidores
C.REVALIDATE_UNTIL = 8         -- hasta este segundo se vuelve a comprobar el huevo antes de avisar
C.REVALIDATE_SETTLE = 1.2
C.REVALIDATE_TIMEOUT = 6
C.SEND_TRIES = 3               -- intentos por aviso si el Worker está saturado
C.SEND_RETRY_BLOCK = 3         -- si aun así falla, espera esto (tiene que caber en NOTIFY_HOP_GRACE)
C.NOTIFY_HOP_GRACE = 10        -- lo máximo que un salto espera a que salga el aviso
C.DROPPED_PRIORITY_BOOST = 2

-- Disponibilidad del huevo
C.AVAILABLE_STATES = { Slot = true, Dropped = true }
C.UNAVAILABLE_STATES = { Claimed = true }   -- ya está en la base de alguien: nunca se avisa
C.NOTIFY_CARRIED = true        -- el que lo llevan cargando SÍ se avisa
C.NOTIFY_UNKNOWN_STATE = true

-- Qué se avisa
C.NOTIFY_RARITIES = { Secret = true, Eternal = true, Divine = true, Admin = true }
C.MIN_NOTIFY_VALUE = 500e6
C.ANY_AREA_RARITIES = { Admin = true }      -- estas avisan en cualquier zona
C.ALWAYS_NOTIFY_PETS = { ["General Nutcracker"] = true, ["Frosthorn Beast"] = true }   -- avisan siempre, sin mínimo ni zona

-- Zonas. BLOCK gana sobre todo lo demás; luego FORCE. Los nombres van en minúsculas y SIN espacios ("northpole"),
-- y valen por trozo de texto. La única que compara palabra completa es NO_NOTIFY_AREAS ("snow" no calla a "Snowy Village").
C.BLOCK_AREAS = { "torment", "stormlands" }   -- nunca avisan nada
C.FORCE_NOTIFY_AREAS = { "krampuscastle" }    -- avisan todo lo que cumpla rareza y valor
C.NO_NOTIFY_AREAS = { "forest", "lake", "desert", "jungle", "snow", "volcano", "abyss", "prehistoric", "storm" }
C.ALWAYS_NOTIFY_AREAS = {                     -- excepciones a la lista de arriba (ej. "Enchanted Forest" lleva "forest")
	"enchanted", "christmas", "xmas", "navidad", "santa", "holiday", "winterfest",
	"gingerbread", "candy", "candycane", "nutcracker", "krampus", "elf", "northpole", "reindeer",
}
C.SECRET_AREAS = { "enchanted", "alien", "tundra", "crystalcavern", "christmas", "xmas", "navidad" }   -- los Secret solo avisan en estas
C.NO_ETERNAL_AREAS = { "cosmic", "blossom" }  -- aquí los Eternal no avisan
-- Navidad: en Nutcracker Kingdom y Candycane Forest no avisan ni Secret ni Eternal (por zona o por nombre)
C.IGNORE_XMAS_AREAS = { "nutcrackerkingdom", "candycaneforest" }
C.IGNORE_XMAS_RARITIES = { Secret = true, Eternal = true }
C.IGNORE_XMAS_PETS = {
	["Nutcracker Conductor"] = true,   -- Nutcracker Kingdom (General Nutcracker sí avisa: C.ALWAYS_NOTIFY_PETS)
	["Canefang"] = true,               -- Candycane Forest (Frosthorn Beast sí avisa: C.ALWAYS_NOTIFY_PETS)
}
C.FORCE_NOTIFY_PETS = {
	["Borealis Jellyfish"] = true, ["Pinecrest Turtle"] = true, ["Fractal Frost"] = true,   -- Christmas Village
	["Wicked Tinsel"] = true, ["Tree Spirit"] = true,                                       -- Christmas Egg
}

-- Cuándo se deja de buscar en el ciclo
C.SEARCH_WINDOW = 232          -- si ya salió un raro en este ciclo
C.QUICK_WINDOW = 232           -- si no ha salido ninguno
C.HOP_TIME_DEFAULT = 23        -- lo que tarda este bot en saltar y leer los huevos, mientras no lo ha medido
C.HOP_TIME_MAX = 90            -- más que esto no fue un salto normal: no se apunta
C.HOP_TIME_KEEP = 5            -- cuántos saltos recuerda
C.HOP_TIME_MARGIN = 3          -- decidir, elegir servidor y mandar el aviso

-- Último salto: si avisó algo en su servidor, se va a otro a esperar el reinicio y le deja el lugar al jugador
C.LAST_HOP = true
C.LAST_HOP_ALWAYS = false      -- true = también cuando no avisó nada
C.LAST_HOP_MIN_REMAINING = 30
C.LAST_HOP_ALONE_REMAINING = 40 -- si está solo espera hasta aquí: al irse el último, Roblox cierra el servidor y el link muere
C.LAST_HOP_MARGIN = 12         -- además de lo que tarda en saltar, para llegar antes del reinicio
C.LAST_HOP_ABORT = 12

-- Cuándo salta
C.HOP_WHEN_DRY = true          -- sin raro sigue buscando en otros servidores
C.HOP_DELAY_SECONDS, C.HOP_JITTER = 0.3, 0.5          -- con raro (ya espera a que el aviso esté entregado)
C.DRY_HOP_DELAY, C.DRY_HOP_JITTER = 0.3, 0.5          -- sin raro
C.RARE_SCANS_NEEDED, C.RARE_SCANS_FULL = 2, 1         -- escaneos para confirmar un raro · con FULL_EGGS o más
C.DRY_SCANS_NEEDED, C.DRY_SCANS_FULL = 2, 1           -- lo mismo para confirmar que no hay
C.DRY_MIN_EGGS = 10
C.DRY_LOAD_GRACE = 8           -- espera antes de dar por vacío un servidor que no carga huevos
C.HOLD_IF_ALONE = true         -- con raro y solo en el servidor se queda, para que el link siga vivo
C.MIN_HOP_INTERVAL = 10        -- piso anti-"Flooded" entre un salto y el siguiente
C.MAX_STAY_SECONDS = 480       -- nunca más de esto en el mismo servidor (el Worker lo da por atascado a los 10 min)
C.MAX_STAY_EXTRA = 90          -- lo más que se aplaza lo anterior por estar cerca el reinicio

-- A qué servidores (jugadores que ya hay ANTES de entrar el bot)
C.MIN_PLAYERS = 1              -- 0 = vacío o cerrándose: nunca
C.PREFER_MIN_PLAYERS = 1
C.MAX_PLAYERS_PREF = 3
C.MAX_PLAYERS_HARD = 3         -- tope duro. Si los bots esperan demasiado por falta de servidores, súbelo a 4 o 5
C.MIN_FREE_SLOTS = 2           -- con 2 huecos casi nunca se llena mientras llega
C.PICK_BATCH = 25
C.VISITED_TTL, C.VISITED_MAX = 1800, 150
C.BAD_SERVER_TTL = 900         -- castigo de un servidor que falló
C.BAD_SOFT_TTL = 120           -- mínimo si solo estaba lleno o cerrándose (lo normal es hasta el reinicio: H.softBadTtl)

-- El salto
C.MIN_TELEPORT_GAP = 8
C.FAILED_TELEPORT_GAP = 2.5    -- hueco mínimo cuando el salto anterior falló
C.HOP_RETRY_SECONDS = 6
C.HOP_STUCK_SECONDS = 45       -- si elegir servidor tarda más que esto, se reinicia el salto
C.TELEPORT_WAIT = 45
C.PICK_FAILS_BEFORE_RANDOM = 5
C.FAILS_BEFORE_RANDOM = 3

-- Lista de servidores: la pide el Worker una vez para todos y RESERVA uno para cada bot
C.WORKER_SERVERS = true
C.WORKER_FALLBACK = true       -- si el Worker no puede, preguntar a Roblox directamente
C.WORKER_PICK = 1              -- una reserva fresca en cada salto (0 = elegir siempre aquí)
C.WORKER_EVERY_HOP = true
C.WORKER_MIN_GAP = 1.5
C.PICK_MAX_AGE = 45            -- una reserva más vieja ya no se usa: el servidor pudo llenarse
C.RELEASE_STALE_PICKS = true
C.REPORT_DEAD = true           -- avisa del servidor que falló, para que no se estrellen los demás
C.WAIT_WHEN_ALL_TAKEN = true   -- sin servidores libres espera, en vez de meterse donde ya hay otro bot
C.ALL_TAKEN_WAIT = 6
C.ALL_TAKEN_MAX_WAITS = 30
C.CLAIM_HERE_ON_REST = true    -- aparta el suyo antes del reinicio, para que no manden ahí a otro
C.HOP_PAGES = 2
C.LIST_MAX_AGE = 20            -- contada desde que ROBLOX dio la lista
C.CACHE_SECONDS = 30

-- Ritmo interno
C.TICK_SECONDS = 0.5           -- cada cuánto decide
C.TICK_FAST = 0.25             -- mientras busca
C.REST_SCAN_SECONDS = 20       -- escaneo mientras descansa
C.REST_WAKE_BEFORE = 20        -- vuelve al ritmo normal estos segundos antes del reinicio
C.REST_UI_STEP = 5
C.REST_CLAIM_BEFORE = 26       -- cuándo aparta su propio servidor…
C.REST_PREFETCH_BEFORE = 15    -- …y cuándo pide el siguiente…
C.REST_PREFETCH_SPREAD = 8     -- …repartidos en estos segundos, para no pedir todos a la vez (15 + 8 < 25)

-- Worker
C.RELAY_URL = "https://egg-radar.danielgamas83.workers.dev"
C.RELAY_KEY = ""               -- NO la escribas aquí: este archivo se sube a GitHub. Va en EggHunterHub_key.txt (workspace)
C.KEY_FILE = "EggHunterHub_key.txt"
C.HEARTBEAT = true
C.HEARTBEAT_SECONDS = 150      -- valor inicial: luego lo marca el Worker
C.HEARTBEAT_REST_SECONDS = 180

-- App Auto Reconectar: lee estos archivos y, si reporta por mí, dejo de latirle al Worker. Los nombres son los mismos en la app
C.LOCAL_BRIDGE = true
C.BEAT_FILE = "EggHunterHub_beat.json"
C.BEAT_FILE_BOT = "EggHunterHub_beat_" .. BOT_ID .. ".json"
C.LOCAL_BEAT_SECONDS = 20
C.TRUST_APP = true             -- false = latir siempre al Worker
C.APP_FILE = "EggHunterHub_app.json"
C.APP_FILE_BOT = "EggHunterHub_app_" .. BOT_ID .. ".json"
C.APP_FRESH_SECONDS = 150      -- un aviso de la app más viejo que esto no cuenta
C.APP_CHECK_SECONDS = 20

if canFile then
	pcall(function()
		if isfile(C.KEY_FILE) then
			local k = readfile(C.KEY_FILE):gsub("%s+", "")
			if #k > 0 then C.RELAY_KEY = k end
		end
	end)
end
C.RELAY_KEY_MISSING = C.RELAY_URL ~= "" and C.RELAY_KEY == ""
C.RELAY_CONFIGURED = C.RELAY_URL ~= "" and not C.RELAY_KEY_MISSING

-- Valor del huevo. Son los mismos de pagina/js/calc-data.js: si cambia uno, cambia el otro
C.DEFAULT_PRICE = 10
C.SCALE_THRESHOLD = 5
C.SCALE_BIG_CONSTANT = 19.637875755794113
C.SCALE_SMALL_EXPONENT = 1.85
C.SCALE_BIG_EXPONENT = 1.2
-- Nombre que ven los jugadores, en minúsculas y solo letras (H.mutKey)
C.MUTATION_MULTIPLIERS = {
	silver = 1.2, golden = 2.5, rainbow = 3.5,
	jolly = 4, candy = 3, wanted = 2.9, fractured = 2.75, thunderous = 2.75, enchanted = 2.85,
	abducted = 2.5, darkmatter = 2.5, blacklisted = 2.5, copper = 2.5, aurora = 3.2, frostbite = 3, parasite = 3,
	maple = 2.9, arctic = 2.8, scrambled = 2.75, spectral = 2.75, nitro = 2.75, musical = 2.5, spiritbloom = 2.5, bloom = 1.25,
	firework = 3.8, diamond = 3, emerald = 3.25, galactic = 4, geode = 2,
}
-- El juego las manda con un nombre interno: aquí se cambian por el que se ve
C.MUTATION_LABELS = {
	alien = "Abducted", boss = "Fractured", candycrystal = "Candy", darkmatter = "Dark Matter",
	greatbloom = "Spirit Bloom", monstrous = "Parasite", sakura = "Bloom",
}

-- ===== UTILIDADES DE RED Y ARRANQUE =====

local function runWithTimeout(timeout, fn, onLate)
	local thread = coroutine.running()
	local done, timedOut, okRes, result = false, false, false, nil

	task.spawn(function()
		local o, r = pcall(fn)
		if timedOut then
			if onLate then pcall(onLate) end
			return
		end
		done, okRes, result = true, o, r
		if coroutine.status(thread) == "suspended" then task.spawn(thread) end
	end)

	if not done then
		local timer = task.delay(timeout, function()
			if done or timedOut then return end
			timedOut = true
			if coroutine.status(thread) == "suspended" then task.spawn(thread) end
		end)
		coroutine.yield()
		if done then pcall(task.cancel, timer) end
	end
	return done, okRes, result
end

local function safeRequest(opts, timeout)
	if type(httpRequest) ~= "function" then return nil end
	local done, ok, res = runWithTimeout(timeout or C.HTTP_TIMEOUT, function() return httpRequest(opts) end)
	if done and ok and type(res) == "table" then return res end
	return nil
end

function H.httpGet(url, timeout)
	local done, body = false, nil
	task.spawn(function()
		local ok, res = pcall(function() return game:HttpGet(url) end)
		if ok and type(res) == "string" then body = res end
		done = true
	end)
	local waited = 0
	while not done and waited < timeout do waited += task.wait(0.2) end
	return body
end

function H.verOf(src)
	if type(src) ~= "string" then return 0 end
	local _, b = string.find(src, 'C.VERSION = "', 1, true)
	if not b then return 0 end
	local e = string.find(src, '"', b + 1, true)
	if not e then return 0 end
	local v = string.sub(src, b + 1, e - 1)
	local dot = string.find(v, ".", 1, true)
	local maj = tonumber(dot and string.sub(v, 1, dot - 1) or v) or 0
	local min = tonumber(dot and string.sub(v, dot + 1) or "0") or 0
	return maj * 1000 + min
end

function H.updateDue(file, every)
	every = every or C.UPDATE_CHECK_SECONDS
	if not canFile or every <= 0 then return true end
	local okR, last = pcall(function() return isfile(file) and tonumber(readfile(file)) or 0 end)
	last = (okR and last) or 0
	local now = os.time()
	return last > now or now - last >= every
end
function H.markChecked(file)
	if canFile then pcall(writefile, file, tostring(os.time())) end
end

local function fetchText(url, tries)
	for i = 1, tries or 4 do
		local res = H.httpGet(url, C.HTTP_TIMEOUT)
		if res and #res > 20 then return res end
		task.wait(math.min(i, 3))
	end
	return nil
end

local function loadModule(file, expectType)
	local function tryRun(src)
		if type(loadstring) ~= "function" then return nil end
		local fn = loadstring(src)
		if not fn then return nil end
		local ok, res = pcall(fn)
		if ok and type(res) == expectType then return res end
		return nil
	end

	if canFile and isfile(file) then
		local ok, src = pcall(readfile, file)
		if ok and type(src) == "string" then
			local res = tryRun(src)
			if res then return res, src end
		end
	end

	for attempt = 1, 4 do
		local src = fetchText(C.BASE_URL .. file, 1)
		if src then
			local res = tryRun(src)
			if res then
				if canFile then pcall(writefile, file, src) end
				return res, src
			end
		end
		task.wait(1.5 * attempt)
	end
	return nil
end

-- Código que revive al bot en el siguiente servidor. Pasa por string.format: adentro el símbolo de porcentaje va doble
local QUEUE_CODE = string.format([[
local url = %q
local UPD_EVERY = %d
local VURL = %q
local UPD_FILE = "EggHunterHub_upd.txt"
local CACHE = "EggHunterHub.lua"
local files = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
if not game:IsLoaded() then game.Loaded:Wait() end

local function httpGet(u, timeout)
	local done, body = false, nil
	task.spawn(function()
		local ok, res = pcall(function() return game:HttpGet(u) end)
		if ok and type(res) == "string" then body = res end
		done = true
	end)
	local waited = 0
	while not done and waited < timeout do waited = waited + task.wait(0.2) end
	return body
end

local function compile(src)
	if type(src) ~= "string" or #src < 5000 or type(loadstring) ~= "function" then return nil end
	local ok, fn = pcall(loadstring, src)
	return ok and fn or nil
end

local GOOD = "EggHunterHub.good.lua"

local function readFileFn(name)
	if not files then return nil end
	local okR, src = pcall(function() return isfile(name) and readfile(name) or nil end)
	if not okR then return nil end
	local fn = compile(src)
	if fn then return fn, src end
	return nil
end

local function verOf(src)
	if type(src) ~= "string" then return 0 end
	local _, b = string.find(src, 'C.VERSION = "', 1, true)
	if not b then return 0 end
	local e = string.find(src, '"', b + 1, true)
	if not e then return 0 end
	local v = string.sub(src, b + 1, e - 1)
	local dot = string.find(v, ".", 1, true)
	local maj = tonumber(dot and string.sub(v, 1, dot - 1) or v) or 0
	local min = tonumber(dot and string.sub(v, dot + 1) or "0") or 0
	return maj * 1000 + min
end

local function updateDue()
	if not files or UPD_EVERY <= 0 then return true end
	local okR, last = pcall(function() return isfile(UPD_FILE) and tonumber(readfile(UPD_FILE)) or 0 end)
	last = (okR and last) or 0
	local now = os.time()
	return last > now or now - last >= UPD_EVERY
end

local function checkUpdate(current)
	if _G.EggHunterUpdChecked then return end
	_G.EggHunterUpdChecked = true
	if not updateDue() then return end
	task.spawn(function()

		if VURL ~= "" then
			local vtxt = httpGet(VURL, 8)
			if type(vtxt) == "string" then
				local limpio = vtxt:gsub("%%s", "")
				if #limpio > 0 and #limpio <= 10 and verOf('C.VERSION = "' .. limpio .. '"') <= verOf(current) then
					if files then pcall(writefile, UPD_FILE, tostring(os.time())) end
					return
				end
			end
		end
		for i = 1, 3 do
			local src = httpGet(url, 12)
			if compile(src) then
				if files and src ~= current and verOf(src) >= verOf(current) then pcall(writefile, CACHE, src) end
				if files then pcall(writefile, UPD_FILE, tostring(os.time())) end
				return
			end
			task.wait(i * 2)
		end
	end)
end

_G.EggHunterLocalRun = true

for attempt = 1, 20 do
	if _G.EggHunterInstance ~= nil then break end
	local fn, src, usedGood

	if attempt >= 3 and math.fmod(attempt, 2) == 1 then
		fn, src = readFileFn(GOOD)
		usedGood = fn ~= nil
	end
	if not fn then
		fn, src = readFileFn(CACHE)
		if fn then
			checkUpdate(src)
		else

			local net = httpGet(url, 12)
			fn = compile(net)
			src = net
			if fn and files then pcall(writefile, CACHE, net) end
		end
	end
	if fn then
		local ok, err = pcall(fn)
		if not ok then warn("[EggHunter] el arranque falló: " .. tostring(err)) end
		if _G.EggHunterWrongPlace then break end
		task.wait(20)
		if _G.EggHunterInstance ~= nil then

			if files and src and not usedGood then
				pcall(function()
					if not (isfile(GOOD) and readfile(GOOD) == src) then writefile(GOOD, src) end
				end)
			end
			break
		end
	end
	task.wait(math.min(attempt * 5, 30))
end
]], C.SCRIPT_URL, math.floor(C.UPDATE_CHECK_SECONDS),
	C.VERSION_FILE ~= "" and (C.BASE_URL .. C.VERSION_FILE) or "")

local function ensureQueued()
	if _G.EggHunterQueued or not C.QUEUE_ON_BOOT or C.SCRIPT_URL == "" or type(queueOnTeleport) ~= "function" then return end
	if pcall(queueOnTeleport, QUEUE_CODE) then _G.EggHunterQueued = true end
end

function H.readState()
	if not canFile then return nil end
	local okR, raw = pcall(function() return isfile(C.SAVE_FILE) and readfile(C.SAVE_FILE) or nil end)
	if not (okR and type(raw) == "string" and #raw > 2) then return nil end
	local okJ, d = pcall(function() return HttpService:JSONDecode(raw) end)
	if okJ and type(d) == "table" then return d end
	return {
		hopOff = raw:find('"hopOff"%s*:%s*true') ~= nil,
		hopOrder = raw:match('"hopOrder"%s*:%s*"(%d+)"'),
		hopAt = tonumber(raw:match('"hopAt"%s*:%s*(%d+)')),
		placeId = tonumber(raw:match('"placeId"%s*:%s*(%d+)')),
	}
end

do
	local savedPlace
	if canFile then
		pcall(function()
			H.bootState = H.readState()
			local d = H.bootState
			if type(d) == "table" and type(d.placeId) == "number" then savedPlace = d.placeId end
		end)
	end
	local want = (C.PLACE_ID ~= 0) and C.PLACE_ID or savedPlace
	if want and want ~= game.PlaceId then
		abortBoot("este lugar (" .. tostring(game.PlaceId) .. ") no es el del juego de huevos (" .. tostring(want) .. ")")
		_G.EggHunterWrongPlace = true
		return
	end
end
ensureQueued()

-- ===== CARGA DEL DISEÑO =====
local buildUI
for round = 1, 6 do
	buildUI, H.uiSrc = loadModule(C.UI_FILE, "function")
	if buildUI then break end
	warn(string.format("[EggHunter] No se pudo cargar %s (intento %d/6), reintento en 5s...", C.UI_FILE, round))
	task.wait(5)
end
if not buildUI then
	warn("[EggHunter] No se pudo cargar " .. C.UI_FILE .. " (revisa tu internet o guárdalo en la carpeta workspace).")
	abortBoot("sin diseño (UI)")
	return "retry"
end

__log("diseño cargado, armando la interfaz")

-- Copia del último diseño que funcionó
H.UI_GOOD = "EggHunterHub_UI.good.lua"
if canFile and not _G.EggHunterUiChecked and H.updateDue("EggHunterHub_UI_upd.txt", C.UI_CHECK_SECONDS) then
	_G.EggHunterUiChecked = true
	task.spawn(function()
		pcall(function()
			task.wait(8)
			local src = fetchText(C.BASE_URL .. C.UI_FILE, 3)
			if type(src) ~= "string" or #src < 500 or type(loadstring) ~= "function" then return end
			local fn = loadstring(src)
			if not fn then return end
			local okM, res = pcall(fn)
			if not (okM and type(res) == "function") then return end
			local old = isfile(C.UI_FILE) and readfile(C.UI_FILE) or nil
			if src ~= old then writefile(C.UI_FILE, src) end
			H.markChecked("EggHunterHub_UI_upd.txt")
		end)
	end)
end

function H.checkUpdate()
		if not H.updateDue("EggHunterHub_upd.txt") then return end
		pcall(function()

			if C.VERSION_FILE ~= "" then
				local vtxt = H.httpGet(C.BASE_URL .. C.VERSION_FILE, 8)
				if type(vtxt) == "string" then
					local limpio = vtxt:gsub("%s", "")
					if #limpio > 0 and #limpio <= 10 then
						local remoto = __verOfText(limpio)
						if remoto > 0 and remoto <= __verOfText(C.VERSION) then
							H.markChecked("EggHunterHub_upd.txt")
							return
						end
					end
				end
			end
			local src = fetchText(C.SCRIPT_URL, 3)
			if not (src and #src > 5000 and type(loadstring) == "function" and loadstring(src)) then return end
			local old = isfile("EggHunterHub.lua") and readfile("EggHunterHub.lua") or nil

			if src ~= old and H.verOf(src) >= H.verOf(old) then writefile("EggHunterHub.lua", src) end
			H.markChecked("EggHunterHub_upd.txt")

			if not _G.EggHunterHotLoaded and __verNum(src) > __verOfText(C.VERSION) then
				local fn = loadstring(src)
				if fn then
					_G.EggHunterHotLoaded = true

					while H.phaseNow do
						local ph = H.phaseNow()
						if not ph or (ph >= C.UPDATE_FROM and ph <= C.UPDATE_TO) then break end
						task.wait(1 + math.random())
						if H.instance ~= nil and _G.EggHunterInstance ~= H.instance then return end
					end
					__log(string.format("Versión nueva en GitHub (%d > %d): la arranco ya mismo",
						__verNum(src), __verOfText(C.VERSION)))
					_G.EggHunterLocalRun = true
					_G.EggHunterBootAt = nil
					task.spawn(function()
						local okHot, errHot = pcall(fn)
						if not okHot then warn("[EggHunter] la versión nueva falló al arrancar: " .. tostring(errHot)) end
					end)
				end
			end
		end)
end
if canFile and C.SCRIPT_URL ~= "" then
	task.spawn(function()
		task.wait(6)
		if not _G.EggHunterUpdChecked then
			_G.EggHunterUpdChecked = true
			H.checkUpdate()
		end
		while task.wait(C.UPDATE_LOOP_SECONDS + math.random(60)) and H.instance ~= nil and _G.EggHunterInstance == H.instance do
			H.checkUpdate()
		end
	end)
end

do
	local okUI, uiRes = pcall(buildUI)
	if okUI and not (type(uiRes) == "table" and uiRes.Gui) then
		okUI, uiRes = false, "el diseño no devolvió la interfaz"
	end
	if not okUI and canFile then

		warn("[EggHunter] El diseño falló al armarse (" .. tostring(uiRes) .. "), pruebo el último que funcionó")
		pcall(function()
			if not isfile(H.UI_GOOD) then return end
			local srcG = readfile(H.UI_GOOD)
			local fnG = type(srcG) == "string" and type(loadstring) == "function" and loadstring(srcG)
			if not fnG then return end
			local okM, builder = pcall(fnG)
			if not (okM and type(builder) == "function") then return end
			local okB, resB = pcall(builder)
			if okB and type(resB) == "table" and resB.Gui then
				okUI, uiRes, H.uiSrc = true, resB, srcG
				writefile(C.UI_FILE, srcG)
			end
		end)
	end
	if not okUI then error(uiRes, 0) end
	H.ui = uiRes

	if canFile then
		task.delay(20, function()
			pcall(function()
				local cur = isfile(C.UI_FILE) and readfile(C.UI_FILE) or nil
				if cur and H.uiSrc == cur and (not isfile(H.UI_GOOD) or readfile(H.UI_GOOD) ~= cur) then writefile(H.UI_GOOD, cur) end
			end)
		end)
	end
end
pcall(function() H.ui.Gui.ResetOnSpawn = false end)
H.uiWrapped, H.uiWarned = {}, {}
local UI = setmetatable({}, {
	__index = function(_, k)
		if type(H.ui[k]) ~= "function" then return H.ui[k] end
		local w = H.uiWrapped[k]
		if not w then
			w = function(...)
				local ok, res = pcall(H.ui[k], ...)
				if ok then return res end
				if not H.uiWarned[k] then
					H.uiWarned[k] = true
					warn("[EggHunter] error en la interfaz (" .. tostring(k) .. "):", res)
				end
				if k == "alive" then return true end
				return nil
			end
			H.uiWrapped[k] = w
		end
		return w
	end,
	__newindex = function(_, k, v) H.ui[k] = v end,
})
local THEME, RARITIES, UNKNOWN_RARITY = UI.THEME, UI.RARITIES, UI.UNKNOWN_RARITY
RARITIES.Admin = RARITIES.Admin or { name = "Admin" }

function H.setLink(okLink, text)
	local k = tostring(okLink) .. "|" .. tostring(text)
	if k == H.lastLink then return end
	H.lastLink = k
	if type(H.ui.setLink) == "function" then UI.setLink(okLink, text) end
end

local lastHopText, lastHopColor
local function setHop(text, color)
	if text == lastHopText and color == lastHopColor then return end
	lastHopText, lastHopColor = text, color
	UI.setHop(text, color)
end

if C.RELAY_KEY_MISSING then
	warn("[EggHunter] Falta RELAY_KEY: los avisos al radar están desactivados.")
end

-- ===== PRECIOS =====
local PRICE_LIST
PRICE_LIST, H.pricesSrc = loadModule("precios.lua", "table")
if not PRICE_LIST then
	warn("[EggHunter] No se pudo cargar precios.lua: se usará el precio por defecto.")
	PRICE_LIST = {}
end

local PRICE_TABLE, RARITY_TABLE = {}, {}

function H.buildPriceTables(list)
	if type(list) ~= "table" then return 0 end
	local prices, rarities, n = {}, {}, 0
	for _, entry in ipairs(list) do
		if type(entry) == "table" and entry[2] ~= nil then
			prices[entry[2]] = entry[1]
			rarities[entry[2]] = entry[3]
			n += 1
		end
	end
	if n == 0 then return 0 end
	table.clear(PRICE_TABLE)
	table.clear(RARITY_TABLE)
	for k, v in pairs(prices) do PRICE_TABLE[k] = v end
	for k, v in pairs(rarities) do RARITY_TABLE[k] = v end
	H.eggMemo = nil
	return n
end

H.buildPriceTables(PRICE_LIST)

-- ===== LÓGICA DE HUEVOS =====
local function formatMoney(num)
	if num >= 1e12 then return string.format("%.2fT", num / 1e12) end
	if num >= 1e9 then return string.format("%.2fB", num / 1e9) end
	if num >= 1e6 then return string.format("%.2fM", num / 1e6) end
	if num >= 1e3 then return string.format("%.2fK", num / 1e3) end
	return string.format("%.2f", num)
end

local function serverClock()
	local okT, now = pcall(workspace.GetServerTimeNow, workspace)
	return okT and now or os.time()
end

local function getMutations(egg)
	local muts, seen = {}, {}
	local function add(m, first)
		local label = C.MUTATION_LABELS[H.mutKey(m)] or tostring(m)
		local key = H.mutKey(label)
		if seen[key] then return end
		seen[key] = true
		if first then table.insert(muts, 1, label) else table.insert(muts, label) end
	end
	if type(egg.Mutations) == "table" then
		for _, m in ipairs(egg.Mutations) do add(m) end
	end
	local base = egg.BaseMutation
	if base and base ~= "" and base ~= "None" then add(base, true) end
	return muts
end

function H.mutKey(m) return (string.gsub(string.lower(tostring(m)), "%A", "")) end

local function calculateValue(name, scale, muts)
	if scale ~= scale or scale < 0 then scale = 0 end
	local scaleFactor
	if scale > C.SCALE_THRESHOLD then
		scaleFactor = (scale / C.SCALE_THRESHOLD) ^ C.SCALE_BIG_EXPONENT * C.SCALE_BIG_CONSTANT
	else
		scaleFactor = scale ^ C.SCALE_SMALL_EXPONENT
	end

	local mutMult = 1
	for _, m in ipairs(muts) do
		local mult = C.MUTATION_MULTIPLIERS[H.mutKey(m)]
		if mult then
			mutMult += mult - 1
		end
	end
	local money = (PRICE_TABLE[name] or C.DEFAULT_PRICE) * scaleFactor * mutMult
	if money ~= money or money == math.huge then money = 0 end
	return money
end

local warnedStates = {}
local function evaluateAvailability(stateName, carrier)

	if stateName ~= nil and C.UNAVAILABLE_STATES[stateName] then return "unavailable", "estado: " .. stateName end

	if carrier ~= nil or stateName == "Carried" then
		if C.NOTIFY_CARRIED then return "available", "lo llevan" end
		return "unavailable", "cargado"
	end
	if stateName ~= nil and C.AVAILABLE_STATES[stateName] then return "available", nil end
	if stateName == nil then return "unknown", "sin dato de estado" end
	if not warnedStates[stateName] then
		warnedStates[stateName] = true
		warn("[EggHunter] State desconocido en el snapshot:", stateName)
	end
	return "unknown", "estado desconocido: " .. stateName
end

local function buildEgg(egg)
	local muts = getMutations(egg)
	local name = egg.AssetCategory or egg.Name or egg.name or egg.Type or "Desconocido"
	local scale = tonumber(egg.AssetScale or egg.Scale or egg.Size) or 0
	local money = calculateValue(name, scale, muts)
	local baseMoney = #muts > 0 and calculateValue(name, scale, {}) or money

	local stateName = type(egg.State) == "string" and egg.State or nil
	local dropped = stateName == "Dropped"
	local status, reason = evaluateAvailability(stateName, egg.CarrierUserId)
	local carried = status == "available" and (egg.CarrierUserId ~= nil or stateName == "Carried")
	local area = egg.AreaId or egg.Area or egg.Zone

	local uid = egg.Uid or egg.UID or egg.uid or egg.Id or egg.id
		or string.format("%s|%.4f|%s|%s", name, scale, tostring(area), table.concat(muts, ","))

	return {
		uid = uid,
		key = tostring(uid) .. "|" .. name,
		notifyKey = game.JobId .. "|" .. tostring(uid) .. "|" .. name,
		src = egg,
		name = name,
		area = area or "Zona",
		scale = scale,
		mutList = muts,
		baseMoneyRaw = baseMoney,
		moneyRaw = money,
		priority = money * (dropped and C.DROPPED_PRIORITY_BOOST or 1),
		rarity = RARITIES[RARITY_TABLE[name]] or UNKNOWN_RARITY,
		state = carried and "Carried" or stateName,
		carried = carried,
		version = tonumber(egg.Version) or 0,
		status = status,
		reason = reason,
	}
end

local function notifyKey(e) return e.notifyKey end

H.EGG_FIELDS = { "State", "CarrierUserId", "Version", "AssetCategory", "AssetScale", "AreaId", "BaseMutation",
	"Name", "name", "Type", "Scale", "Size", "Area", "Zone" }
function H.sameEgg(a, b)
	for _, f in ipairs(H.EGG_FIELDS) do
		if a[f] ~= b[f] then return false end
	end
	local ma, mb = a.Mutations, b.Mutations
	if type(ma) ~= "table" or type(mb) ~= "table" then return ma == mb end
	if #ma ~= #mb then return false end
	for i = 1, #ma do
		if ma[i] ~= mb[i] then return false end
	end
	return true
end

local function isNotifiable(e)
	return e.status == "available" or (e.status == "unknown" and C.NOTIFY_UNKNOWN_STATE)
end

local areaOk = {}

function H.logArea(key, msg)
	if not H.zonesText then
		H.zonesText = C.VERSION .. "\n"
		if canFile then
			pcall(function()
				local t = isfile("EggHunterHub_zonas.txt") and readfile("EggHunterHub_zonas.txt") or ""
				if t:sub(1, #H.zonesText) == H.zonesText then H.zonesText = t end
			end)
		end
	end
	if H.zonesText:find("\n" .. key .. "\n", 1, true) then return end
	H.zonesText = H.zonesText .. key .. "\n"
	__log(msg)
	if not canFile or H.zonesPending then return end
	H.zonesPending = true
	task.delay(1, function()
		H.zonesPending = false
		pcall(writefile, "EggHunterHub_zonas.txt", H.zonesText)
	end)
end

function H.worth(e)
	return e.moneyRaw >= C.MIN_NOTIFY_VALUE or C.ALWAYS_NOTIFY_PETS[e.name] == true
end
local function areaAllowed(e)
	if e.rarity and C.ANY_AREA_RARITIES[e.rarity.name] or C.ALWAYS_NOTIFY_PETS[e.name] then return true end
	local area = tostring(e.area or "")

	H.blockedAreaOk = H.blockedAreaOk or {}
	local blocked = H.blockedAreaOk[area]
	if blocked == nil then
		local flatB = area:lower():gsub("[^%a%d]+", "")
		blocked = false
		for _, key in ipairs(C.BLOCK_AREAS) do
			if flatB:find(key, 1, true) then blocked = true break end
		end
		H.blockedAreaOk[area] = blocked
		if blocked then H.logArea("bloqueada|" .. area, string.format("Zona vista: \"%s\" -> NO avisa nada (está en C.BLOCK_AREAS)", area)) end
	end
	if blocked then return false end

	local rnX = e.rarity and e.rarity.name
	H.zoneRule = H.zoneRule or {}
	local zr = H.zoneRule[area]
	if zr == nil then
		local flatZ = area:lower():gsub("[^%a%d]+", "")
		zr = "none"
		for _, key in ipairs(C.FORCE_NOTIFY_AREAS) do
			if flatZ:find(key, 1, true) then zr = "force" break end
		end
		if zr == "none" then
			for _, key in ipairs(C.IGNORE_XMAS_AREAS) do
				if flatZ:find(key, 1, true) then zr = "ignore" break end
			end
		end
		H.zoneRule[area] = zr
		if zr ~= "none" then
			H.logArea(zr .. "|" .. area, string.format("Zona vista: \"%s\" -> %s", area,
				zr == "force" and "AVISA TODO (C.FORCE_NOTIFY_AREAS)" or "NO avisa Secret/Eternal (C.IGNORE_XMAS_AREAS)"))
		end
	end
	if zr == "force" then return true end

	if C.IGNORE_XMAS_RARITIES[rnX] and (zr == "ignore" or C.IGNORE_XMAS_PETS[e.name]) then return false end

	if C.FORCE_NOTIFY_PETS[e.name] then return true end

	if e.rarity and e.rarity.name == "Secret" then
		H.secretAreaOk = H.secretAreaOk or {}
		local sc = H.secretAreaOk[area]
		if sc ~= nil then return sc end
		local flatS = area:lower():gsub("[^%a%d]+", "")
		local okS = false
		for _, key in ipairs(C.SECRET_AREAS) do
			if flatS:find(key, 1, true) then okS = true break end
		end

		H.secretAreaOk[area] = okS
		H.logArea("secretos|" .. area, string.format("Zona vista (secretos): \"%s\" -> %s", area,
			okS and "SÍ avisa" or "NO avisa (no está en C.SECRET_AREAS)"))
		return okS
	end

	if e.rarity and e.rarity.name == "Eternal" and #C.NO_ETERNAL_AREAS > 0 then
		H.eternalAreaNo = H.eternalAreaNo or {}
		local ne = H.eternalAreaNo[area]
		if ne == nil then
			local flatE = area:lower():gsub("[^%a%d]+", "")
			ne = false
			for _, key in ipairs(C.NO_ETERNAL_AREAS) do
				if flatE:find(key, 1, true) then ne = true break end
			end
			H.eternalAreaNo[area] = ne
			if ne then
				H.logArea("eternos|" .. area, string.format("Zona vista (eternos): \"%s\" -> NO avisa eternos (esta en C.NO_ETERNAL_AREAS)", area))
			end
		end
		if ne then return false end
	end
	local cached = areaOk[area]
	if cached ~= nil then return cached end

	local spaced = area:gsub("(%l)(%u)", "%1 %2"):gsub("(%u)(%u%l)", "%1 %2")
	spaced = spaced:lower():gsub("[^%a%d]+", " ")
	local norm = " " .. spaced .. " "
	local flat = norm:gsub("%s+", "")

	local allowed = true
	local forced = false
	for _, key in ipairs(C.ALWAYS_NOTIFY_AREAS) do
		if flat:find(key, 1, true) then forced = true break end
	end
	if not forced then
		for _, key in ipairs(C.NO_NOTIFY_AREAS) do

			if norm:find(" " .. key .. " ", 1, true) or norm:find(" " .. key .. "s ", 1, true) then
				allowed = false
				break
			end
		end
	end

	areaOk[area] = allowed
	H.logArea("zona|" .. area, string.format("Zona vista: \"%s\" -> %s", area,
		allowed and "SÍ avisa" or "NO avisa (está en NO_NOTIFY_AREAS)"))
	return allowed
end

-- ===== ESTADO =====
local eggs = {}
local isLoading, autoRefresh = false, true
_G.EggHunterSent = _G.EggHunterSent or {}
local sentUids, sending = _G.EggHunterSent, false

local INSTANCE_ID = {}
H.instance = INSTANCE_ID
local previousInstance = _G.EggHunterInstance
_G.EggHunterInstance = INSTANCE_ID
if type(previousInstance) == "table" and type(previousInstance.stop) == "function" then
	pcall(previousInstance.stop)
end
INSTANCE_ID.stop = function()
	pcall(function() if UI and UI.Gui then UI.Gui:Destroy() end end)
end

local connections = {}

bootCleanup = function()
	if _G.EggHunterInstance ~= INSTANCE_ID then return end
	_G.EggHunterInstance = nil
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	pcall(function() UI.Gui:Destroy() end)
end

local scannedOnce = false
local state = { autoHop = true, visited = {}, bad = {} }
local saveState, pullEggs, commitEggs, cyclePhase

local lastScan = { at = 0 }
local lastCount, lastGrowAt = 0, 0
local invoking = false
local scanDelay = C.ARRIVAL_SCAN_DELAY
local failStreak = 0
local goodScans = 0

local botMode = "hunting"
local restMode = false

local lastScanMsg = "Preparando..."
local radarStatus, radarStatusUntil = "", 0
local radarBlockedUntil = 0

local rareConfirmCount = 0
local dryCount = 0
local confirmedScanRevision = -1
local scanRevision = 0

local lastSubtitle
local function refreshSubtitle()
	local text = (radarStatus ~= "" and os.clock() < radarStatusUntil) and radarStatus or lastScanMsg
	if text == lastSubtitle then return end
	lastSubtitle = text
	UI.setSubtitle(text)
end

local function setRadarStatus(text, seconds)
	radarStatus = text
	radarStatusUntil = os.clock() + seconds
	refreshSubtitle()
end

if C.RELAY_KEY_MISSING then
	setRadarStatus("Radar apagado: falta RELAY_KEY", 60)
	H.setLink(false, "Falta la clave del Worker")
end

-- ===== BAJO CONSUMO =====
local renderLowered = false

function H.setFps(n)
	if H.fps == n or type(setfpscap) ~= "function" then return end
	H.fps = n
	pcall(setfpscap, n)
end
local function applyLowPower()
	if not C.LOW_POWER_MODE then return end
	renderLowered = true
	pcall(function() RunService:Set3dRenderingEnabled(false) end)
	H.fps = nil
	H.setFps(restMode and C.FPS_REST or C.FPS_CAP)
end

local function restoreRender()
	if not renderLowered then return end
	renderLowered = false
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	H.setFps(60)
end

-- ===== RENDER =====
local function render()
	local best, availableCount = nil, 0
	for _, e in ipairs(eggs) do
		if e.status ~= "unavailable" then
			availableCount += 1
			if not best or e.moneyRaw > best.moneyRaw then best = e end
		end
	end

	UI.setStats(tostring(availableCount), best and ("$" .. formatMoney(best.moneyRaw) .. "/s") or "—")
end

UI.onMinimize = function(minimized)
	if not minimized then render() end
end

-- ===== DATOS DEL SERVIDOR =====
local snapshotRemote
local lastFullSearch = 0

local function rememberRemote(remote)
	snapshotRemote = remote

	if state.placeId ~= game.PlaceId then
		state.placeId = game.PlaceId
		saveState()
	end
	return remote
end

local function getSnapshotRemote()
	if snapshotRemote and snapshotRemote.Parent then return snapshotRemote end
	snapshotRemote = nil

	local okP, direct = pcall(function()
		return ReplicatedStorage.Packages.Networking:FindFirstChild("RF/EggWorld/AskFieldEggSnapshot")
	end)
	if okP and direct and direct:IsA("RemoteFunction") then
		return rememberRemote(direct)
	end

	local target = ReplicatedStorage:FindFirstChild("AskFieldEggSnapshot", true)
	if target and target:IsA("RemoteFunction") then
		return rememberRemote(target)
	end

	if os.clock() - ARRIVED_AT < 10 or os.clock() - lastFullSearch < 20 then return nil end
	lastFullSearch = os.clock()
	for _, obj in ipairs(game:GetDescendants()) do
		if obj:IsA("RemoteFunction") and string.find(string.lower(obj.Name), "eggsnapshot", 1, true) then
			return rememberRemote(obj)
		end
	end
end

local stuckInvokes, lastStuckAt = 0, 0

local function invokeSnapshot(remote, timeout)
	local done, ok, data = runWithTimeout(timeout, function()
		return remote:InvokeServer()
	end, function()

		stuckInvokes = math.max(stuckInvokes - 1, 0)
	end)
	if not done then
		stuckInvokes += 1
		lastStuckAt = os.clock()
	end
	return done, ok, data
end

-- ===== CICLO DE RENOVACIÓN =====
function cyclePhase()
	return (serverClock() - C.CYCLE_OFFSET) % C.CYCLE_SECONDS
end

H.phaseNow = cyclePhase

-- Todo lo que se guarda "de este ciclo" se identifica con la hora en que empezó
function H.cycleStart(phase)
	return math.floor(serverClock() - phase + 0.5)
end

function H.onLastServer()
	local phase = cyclePhase()
	return phase ~= nil and type(state.lastHopCycle) == "number" and state.lastHopFrom ~= game.JobId
		and math.abs(state.lastHopCycle - H.cycleStart(phase)) <= 2
end

local function cycleBlocksNotify()
	local phase = cyclePhase()
	if not phase then return false end
	if H.onLastServer() then return true, "último servidor: espero el reinicio" end
	local remaining = C.CYCLE_SECONDS - phase
	if remaining < C.NOTIFY_MIN_REMAINING then
		return true, "renovación en " .. math.ceil(remaining) .. "s"
	end
	if phase < C.NOTIFY_RENEW_SETTLE and not H.allIn() then
		return true, "renovación en curso"
	end
	return false
end

-- ===== ESCANEO =====
local function buildList(records)
	local fresh, old, memo = {}, H.eggMemo or {}, {}
	for _, egg in pairs(records) do
		if type(egg) == "table" then
			local id = egg.Uid or egg.UID or egg.uid or egg.Id or egg.id
			local prev = id ~= nil and old[id] or nil
			local okEgg, built = true, prev
			if not prev or not H.sameEgg(prev.src, egg) then okEgg, built = pcall(buildEgg, egg) end
			if okEgg then
				fresh[#fresh + 1] = built
				if id ~= nil then memo[id] = built end
			else
				warn("[EggHunter] huevo ignorado:", built)
			end
		end
	end
	H.eggMemo = memo
	return fresh
end

local function pullEggsRaw(timeout)
	local remote = getSnapshotRemote()
	if not remote then return nil, "No se encontró AskFieldEggSnapshot" end

	if stuckInvokes >= 3 and os.clock() - lastStuckAt < 20 then
		return nil, "El servidor no responde al escaneo"
	end

	local done, ok, data = invokeSnapshot(remote, timeout)
	if not done then return nil, "El servidor tardó demasiado" end
	if not ok or type(data) ~= "table" then
		snapshotRemote = nil
		return nil, "Respuesta inválida del servidor"
	end

	return buildList(data.Records or data.records or data)
end

function H.newEggKey(e)
	return e.key .. "|" .. string.format("%.4f", e.scale)
end

function H.checkAllIn(list, r, phase, new, night)
	if new < C.FULL_EGGS then return false end
	local good, freshIds = 0, 0
	for _, e in ipairs(list) do
		if e.scale > 0 and e.name ~= "Desconocido" and not (r.old and r.old[H.newEggKey(e)]) then
			good += 1
			if r.oldIds and not r.oldIds[e.key] then
				freshIds += 1
			elseif r.oldIds and phase < C.NOTIFY_RENEW_SETTLE and C.NOTIFY_RARITIES[e.rarity.name] then
				return false
			end
		end
	end
	if good < C.FULL_EGGS then return false end

	return night or freshIds >= C.FULL_EGGS or (r.oldIds == nil and phase >= C.ARRIVED_NEW_AFTER)
end
function H.checkNewEggs(list)
	local phase = cyclePhase()
	if not phase then return end

	H.empties = #list < C.DRY_MIN_EGGS and (H.empties or 0) + 1 or 0
	if H.empties >= 2 then H.nightAt = serverClock() end
	local night = H.nightAt ~= nil and serverClock() - H.nightAt < 30
	local c = H.cycleStart(phase)
	local r = H.renew
	if not r or math.abs(r.c - c) > 2 then
		r = { c = c, old = H.lastKeys, oldIds = H.lastIds, base = H.lastTotal or C.EXPECTED_EGGS, ok = false, new = 0, same = 0 }
		H.renew = r
	end
	if not r.ok then
		if night then r.old = {} end
		local new = 0
		for _, e in ipairs(list) do
			if not (r.old and r.old[H.newEggKey(e)]) then new += 1 end
		end
		local renewed = #list > 0 and new >= #list * 0.5
		local growing = r.new > 0 and new > r.new
		if renewed and not r.first then r.first = phase end

		if renewed and H.checkAllIn(list, r, phase, new, night) then r.ok, r.full = true, true end
		if new >= C.DRY_MIN_EGGS and renewed and (r.old ~= nil or phase >= C.ARRIVED_NEW_AFTER) then r.seen = true end
		r.same = (new <= r.new and new >= C.DRY_MIN_EGGS) and r.same + 1 or 0
		r.new = new
		local need = new >= r.base and 1 or 2

		r.ok = r.ok or phase >= C.VERIFY_MAX or (phase >= C.FILL_WAIT_MAX and not growing
				and (not r.first or phase >= r.first + C.HATCH_SECONDS or r.old == nil))
			or (r.old ~= nil and renewed and new >= r.base * C.FILL_RATIO and r.same >= need
				and phase >= math.max(r.first + C.HATCH_SECONDS, C.NOTIFY_RENEW_SETTLE))
	end
	if r.ok and #list >= C.DRY_MIN_EGGS then
		local keys, ids = {}, {}
		for _, e in ipairs(list) do keys[H.newEggKey(e)] = true ids[e.key] = true end
		H.lastIds = ids
		H.lastTotal = #list
		H.lastKeys = keys
	end
end
function H.eggsReady()
	local phase = cyclePhase()
	if not phase or phase >= C.VERIFY_MAX then return true end
	local r = H.renew
	return r ~= nil and r.ok and math.abs(r.c - H.cycleStart(phase)) <= 2
end
function H.allIn()
	local phase, r = cyclePhase(), H.renew
	return phase ~= nil and r ~= nil and r.full == true and math.abs(r.c - H.cycleStart(phase)) <= 2
end

function H.eggsSeen()
	local phase, r = cyclePhase(), H.renew
	return H.eggsReady() or (phase ~= nil and r ~= nil and r.seen == true and math.abs(r.c - H.cycleStart(phase)) <= 2)
end

function H.isOldEgg(e)
	local r = H.renew
	if r == nil then return false end
	if H.eggsReady() then return H.allIn() and r.old ~= nil and r.old[H.newEggKey(e)] == true end
	return r.old == nil or r.old[H.newEggKey(e)] == true
end

function pullEggs(timeout)
	local waited = 0
	while invoking and waited < timeout do
		waited += task.wait(0.05)
	end
	if invoking then return nil, "otro escaneo sigue en curso" end

	invoking = true
	local okRun, list, err = pcall(pullEggsRaw, timeout)
	invoking = false

	if not okRun then
		warn("[EggHunter] error al escanear:", list)
		return nil, "Error al escanear (mira la consola)"
	end
	if not list then return nil, err end

	lastScan.at = os.clock()
	scanRevision += 1
	return list
end

function H.noteHopTime(n)
	if not state.hopTo or H.hopSent then return end
	local mine, phase = state.hopTo == game.JobId, cyclePhase()
	if mine and n < C.DRY_MIN_EGGS then return end
	state.hopTo = nil
	local took = os.time() - (state.lastHopAt or 0)
	if phase and phase < took then took = math.floor(took - (os.clock() - ARRIVED_AT)) + 2 end
	if mine and phase and took >= 1 and took <= C.HOP_TIME_MAX then
		state.hopTimes = state.hopTimes or {}
		table.insert(state.hopTimes, 1, took)
		state.hopTimes[C.HOP_TIME_KEEP + 1] = nil
	end
	saveState()
end

function H.hopTime()
	local t = {}
	for _, v in ipairs(state.hopTimes or {}) do t[#t + 1] = v end
	if #t == 0 then return C.HOP_TIME_DEFAULT end
	table.sort(t, function(a, b) return a > b end)
	return #t >= 3 and t[2] or t[1]
end

function H.searchUntil(window)
	return math.min(window, C.CYCLE_SECONDS - C.NOTIFY_MIN_REMAINING - C.HOP_TIME_MARGIN - H.hopTime())
end

function H.lateToSearch()
	local phase = cyclePhase()
	if not phase or not state.autoHop then return false end
	local close = C.CYCLE_SECONDS - C.NOTIFY_MIN_REMAINING
	return phase < close and phase > H.searchUntil(C.SEARCH_WINDOW) + C.HOP_TIME_MARGIN
end

function commitEggs(list)
	pcall(H.noteHopTime, #list)
	pcall(H.checkNewEggs, list)
	for _, e in ipairs(list) do e.scans = (e.scans or 0) + 1 end
	if lastCount > 0 and #list > lastCount then lastGrowAt = os.clock() end
	lastCount = #list
	eggs = list
	scannedOnce = true
	pcall(H.markDone, #list)
	render()
end

function H.markDone(n)
	local phase = cyclePhase()
	if not phase or n < C.DRY_MIN_EGGS or not H.eggsSeen() or game.JobId == "" or H.onLastServer() then return end
	local c = H.cycleStart(phase)
	local d = state.done
	if type(d) ~= "table" or type(d.ids) ~= "table" or math.abs((tonumber(d.c) or 0) - c) > 2 then
		d = { c = c, ids = {} }
		state.done = d
	end
	if d.ids[game.JobId] ~= nil then return end
	d.ids[game.JobId] = false
	H.beatNow = true
	saveState()
end

function H.pendingDone()
	local d, phase = state.done, cyclePhase()
	if type(d) ~= "table" or type(d.ids) ~= "table" or not phase or math.abs((tonumber(d.c) or 0) - H.cycleStart(phase)) > 2 then return nil end
	local out = {}
	for id, ok in pairs(d.ids) do
		if not ok and #out < 60 then out[#out + 1] = id end
	end
	if #out > 0 then return out, d.c end
	return nil
end

function H.doneSent(list, c, workerAt)
	local d, phase = state.done, cyclePhase()
	if not list or type(d) ~= "table" or d.c ~= c then return end
	if phase and phase < 3 and not (tonumber(workerAt) and workerAt / 1000 >= c) then
		task.delay(1, function() H.beatNow = true end)
		return
	end
	for _, id in ipairs(list) do d.ids[id] = true end
	saveState()
end

-- ===== RADAR (AVISOS AL WORKER) =====
local function post(url, payload, timeout)
	local res = safeRequest({
		Url = url,
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode(payload),
	}, timeout)
	if not res then return false, 0, "sin respuesta" end
	local code = res.StatusCode or 0
	local success = res.Success
	if success == nil then success = code ~= 0 and code < 300 end
	return success, code, tostring(res.Body or "")
end

function H.postRetry(route, payload, tries)
	for i = 1, tries or 3 do
		local okP, sent, code = pcall(post, C.RELAY_URL .. route, payload)
		if okP and sent then return true end
		if okP and code ~= 0 and code ~= 429 and code < 500 then return false end
		if i < (tries or 3) then task.wait(i * 1.5 + math.random()) end
	end
	return false
end
H.told = {}
function H.tellWorker(route, serverId, ttl)
	if not C.RELAY_CONFIGURED or not httpRequest then return end
	if type(serverId) ~= "string" or serverId == "" then return end

	local once = route .. "|" .. serverId
	if H.told[once] then return end
	H.told[once] = true
	task.spawn(function()
		H.postRetry(route, { key = C.RELAY_KEY, botId = BOT_ID, serverId = serverId, ttl = ttl }, 2)
	end)
end

function H.claimHere(remain)
	if not C.RELAY_CONFIGURED or not httpRequest then return end
	if H.hereClaimAt and os.clock() - H.hereClaimAt < 120 then return end
	H.hereClaimAt = os.clock()
	local ttl = math.floor((tonumber(remain) or 0) + C.CYCLE_SECONDS + 5)
	task.spawn(function()
		H.postRetry("/api/claim", { key = C.RELAY_KEY, botId = BOT_ID, serverId = game.JobId, ttl = ttl }, 2)
	end)
end

C.COUNT_BOT = false
function H.peopleHere()
	local n = #Players:GetPlayers()
	if C.COUNT_BOT then return n end
	return math.max(0, n - 1)
end
function H.peopleMax()
	return tonumber(Players.MaxPlayers) or 0
end

local function buildJoinLinks()
	local jobId = game.JobId
	if type(jobId) ~= "string" or jobId == "" then return nil, nil end
	local placeId = math.floor(game.PlaceId)
	return
		string.format("https://www.roblox.com/games/start?placeId=%d&gameInstanceId=%s", placeId, jobId),
		string.format("roblox://experiences/start?placeId=%d&gameInstanceId=%s", placeId, jobId)
end

local function buildRelayEgg(e)
	local webLink, deepLink = buildJoinLinks()
	local phase = cyclePhase()
	return {
		uid = tostring(e.uid),
		name = e.name,
		rarity = e.rarity.name,
		value = "$" .. formatMoney(e.moneyRaw) .. "/s",
		valueRaw = e.moneyRaw,
		baseValue = "$" .. formatMoney(e.baseMoneyRaw or e.moneyRaw) .. "/s",
		baseValueRaw = e.baseMoneyRaw or e.moneyRaw,
		scale = string.format("x%.2f", e.scale),
		area = tostring(e.area),
		mutations = table.concat(e.mutList, ", "),
		jobId = game.JobId,
		placeId = tostring(game.PlaceId),
		joinUrl = webLink,
		deepLink = deepLink,
		players = H.peopleHere(),
		maxPlayers = H.peopleMax(),
		cycleEndsAt = phase and math.floor(serverClock() + (C.CYCLE_SECONDS - phase)) or nil,
		state = e.state or "unknown",
		carried = e.carried == true,
		version = e.version,
		validatedAt = serverClock(),
	}
end

local function sendBatch(batch)
	local chunk = {}
	for _, e in ipairs(batch) do table.insert(chunk, buildRelayEgg(e)) end
	return post(C.RELAY_URL, { key = C.RELAY_KEY, botId = BOT_ID, eggs = chunk }, C.NOTIFY_TIMEOUT)
end

H.unsent = {}
function H.stillUseful(egg)
	return type(egg) == "table" and type(egg.jobId) == "string" and type(egg.cycleEndsAt) == "number"
		and egg.cycleEndsAt - serverClock() >= C.NOTIFY_MIN_REMAINING
end
function H.flushOutbox()
	if not C.RELAY_CONFIGURED or not httpRequest or type(state.outbox) ~= "table" then return end
	H.carry = {}
	for _, egg in ipairs(state.outbox) do
		if H.stillUseful(egg) and #H.carry < 10 then H.carry[#H.carry + 1] = egg end
	end
	if #H.carry == 0 then
		H.carry, state.outbox = nil, nil
		saveState()
		return
	end
	task.spawn(function()
		local n = #H.carry
		if H.postRetry("", { key = C.RELAY_KEY, botId = BOT_ID, eggs = H.carry }, 5) then
			H.carry, state.outbox = nil, nil
			saveState()
			__log(string.format("Entregué %d aviso(s) que traía del servidor anterior", n))
		end
	end)
end

local function sendErrorText(code)
	if code == 403 then return "clave incorrecta (403)" end
	if code == 429 then return "límite del Worker (429)" end
	if code == 500 then return "error interno del Worker (500)" end
	if code == 400 then return "petición inválida (400)" end
	if code == 0 then return "sin respuesta del Worker" end
	return "error " .. tostring(code)
end

local function revalidate(candidates)
	if C.REVALIDATE_SETTLE > 0 then task.wait(C.REVALIDATE_SETTLE) end
	local list, err = pullEggs(C.REVALIDATE_TIMEOUT)
	if not list then return nil, err or "sin datos frescos" end
	pcall(commitEggs, list)

	local byUid = {}
	for _, e in ipairs(list) do byUid[tostring(e.uid)] = e end

	local valid = {}
	for _, old in ipairs(candidates) do
		local now = byUid[tostring(old.uid)]

		if now and now.version == old.version and isNotifiable(now) then valid[#valid + 1] = now end
	end
	return valid
end

function H.sureNew(list)
	local r = H.renew
	if r == nil or r.old == nil then return false end
	for _, e in ipairs(list) do
		if (e.scans or 0) < 2 or H.isOldEgg(e) then return false end
	end
	return true
end

local function deliver(pending)
	local sent, discarded = 0, 0
	local i = 1
	while i <= #pending do
		local candidates = {}
		for n = i, math.min(i + 9, #pending) do
			table.insert(candidates, pending[n])
		end
		i += 10

		if _G.EggHunterInstance ~= INSTANCE_ID then
			return sent, false, 0, "", discarded, "otra instancia tomó el control"
		end
		local blocked, why = cycleBlocksNotify()
		if blocked then return sent, false, 0, "", discarded, why end

		local valid, verr
		local phNow = cyclePhase()
		if phNow == nil or (phNow < C.REVALIDATE_UNTIL and not H.eggsReady() and not H.sureNew(candidates)) then
			valid, verr = revalidate(candidates)
			if not valid then return sent, false, 0, "", discarded, verr end
			discarded += #candidates - #valid
		else
			valid = candidates
		end

		local claimed = {}
		for _, e in ipairs(valid) do
			local k = notifyKey(e)
			if not sentUids[k] then
				sentUids[k] = true
				table.insert(claimed, e)
				H.unsent[k] = buildRelayEgg(e)
			end
		end

		if #claimed > 0 then
			local okSend, code, body = sendBatch(claimed)

			local function cerrado()
				local ph = cyclePhase()
				if okSend and ph and ph < 10 and string.find(tostring(body), "Cycle closing", 1, true) then okSend, code = false, 503 end
			end
			cerrado()

			local try = 1
			while not okSend and try < C.SEND_TRIES and code ~= 403 and code ~= 400
				and _G.EggHunterInstance == INSTANCE_ID and not cycleBlocksNotify() do
				task.wait(try + math.random())
				try += 1
				okSend, code, body = sendBatch(claimed)
				cerrado()
			end
			if H.start and H.start.f ~= (not okSend and code or nil) then
				H.start.f = not okSend and code or nil
				saveState()
			end
			if okSend or code == 403 or code == 400 then
				for _, e in ipairs(claimed) do H.unsent[notifyKey(e)] = nil end
			end
			if not okSend then

				for _, e in ipairs(claimed) do sentUids[notifyKey(e)] = nil end
				return sent, true, code, body, discarded
			end
			sent += #claimed
			for _, e in ipairs(claimed) do pcall(H.markReported, e) end
			if i <= #pending then task.wait(1.5) end
		end
	end
	return sent, false, 0, "", discarded
end

-- ===== EVENTOS DEL JUEGO Y ROBOS =====
C.GAME_EVENTS = true

C.SANTA_EVERY, C.SANTA_OFFSET, C.SANTA_LASTS = 1800, 900, 300
C.EGG_STATE_UPDATES = true
H.reported = {}

function H.markReported(e)
	if not C.EGG_STATE_UPDATES or not e or e.uid == nil then return end
	H.reported[tostring(e.uid)] = { name = e.name, state = e.state or "Slot" }
end

local function netRemote(name)
	local okN, net = pcall(function() return ReplicatedStorage.Packages.Networking end)
	if not okN or not net then return nil end
	local r = net:FindFirstChild(name)
	if r and r:IsA("RemoteEvent") then return r end
	return nil
end

function H.sendGameEvent(kind, data)
	if not C.GAME_EVENTS or not C.RELAY_CONFIGURED or not httpRequest then return end
	task.spawn(function()
		H.postRetry("/api/events", {
			key = C.RELAY_KEY, botId = BOT_ID, kind = kind,
			jobId = game.JobId, placeId = tostring(game.PlaceId),
			visitId = data.visitId, leavesAt = data.leavesAt, at = data.at, endsAt = data.endsAt, soldOut = data.soldOut,
		})
	end)
end

H.evMem = { rick = 0, bloom = 0, santa = 0, eclipse = 0, sold = 0 }
if canFile then
	pcall(function()
		if isfile("EggHunterHub_ev.txt") then
			local a, b, c, d, e = string.match(readfile("EggHunterHub_ev.txt"), "^(%d+)|(%d+)|?(%d*)|?(%d*)|?(%d*)")
			H.evMem.rick, H.evMem.bloom, H.evMem.santa = tonumber(a) or 0, tonumber(b) or 0, tonumber(c) or 0
			H.evMem.eclipse, H.evMem.sold = tonumber(d) or 0, tonumber(e) or 0
		end
	end)
end
function H.saveEvMem()
	if canFile then pcall(writefile, "EggHunterHub_ev.txt", string.format("%d|%d|%d|%d|%d", H.evMem.rick, H.evMem.bloom, H.evMem.santa, H.evMem.eclipse, H.evMem.sold)) end
end

function H.checkRick()
	local okV, visitId = pcall(function() return workspace:GetAttribute("BlackMarketVisitId") end)
	local okL, leavesAt = pcall(function() return workspace:GetAttribute("BlackMarketLeavesAt") end)
	visitId = okV and tonumber(visitId) or nil
	leavesAt = okL and tonumber(leavesAt) or nil
	if not visitId or not leavesAt then return end
	local left = leavesAt - serverClock()
	if left <= 0 or left > 600 then return end

	if math.floor(visitId) <= H.evMem.rick then return end
	H.evMem.rick = math.floor(visitId)
	H.saveEvMem()
	H.sendGameEvent("rick", { visitId = visitId, leavesAt = leavesAt })
	__log(string.format("Slick Rick está en el juego: se va en %d s (aviso al radar)", math.floor(left)))
end

function H.bloomNow()
	local okA, active = pcall(function() return workspace:GetAttribute("Event_ButterflyBloom") end)
	if not okA or active ~= true then return false end
	local okE, endsAt = pcall(function() return workspace:GetAttribute("ButterflyBloomEndsAt") end)
	endsAt = okE and tonumber(endsAt) or nil
	if endsAt and endsAt <= serverClock() then return false end
	return true, endsAt
end

function H.checkBloom(isRetry)
	local active, endsAt = H.bloomNow()
	if not active then return end
	local t = serverClock()
	if not endsAt then

		if not isRetry then task.delay(2, function() pcall(H.checkBloom, true) end) return end
		if t - H.evMem.bloom < 1200 then return end
		endsAt = t + 300
	end

	if endsAt <= H.evMem.bloom + 60 or endsAt - t < 15 then return end
	H.evMem.bloom = math.floor(endsAt)
	H.saveEvMem()
	H.sendGameEvent("bloom", { at = math.floor(t), endsAt = math.floor(endsAt) })
	__log(string.format("Mariposas activas en el juego: se acaban en %d s (aviso al radar)", math.floor(endsAt - t)))
end

function H.checkSanta()
	local function dato(a)
		local okA, v = pcall(function() return workspace:GetAttribute(a) end)
		return okA and tonumber(v) or 0
	end
	local t = serverClock()
	local inicio = t - (t - C.SANTA_OFFSET) % C.SANTA_EVERY
	local enHora = t < inicio + C.SANTA_LASTS
	local caido = dato("SantasWorkshopMonstersLeft") > 0
	if not caido then
		if not enHora then return end
		local rep = dato("SantasWorkshopRepairedAt")
		if rep < inicio - C.SANTA_EVERY then return end
		if (rep - C.SANTA_OFFSET) % C.SANTA_EVERY > C.SANTA_LASTS + 60 then return end
	end
	local endsAt = math.floor(enHora and inicio + C.SANTA_LASTS or t + 120)
	if endsAt - t < 20 or endsAt <= H.evMem.santa + 300 then return end
	H.evMem.santa = endsAt
	H.saveEvMem()
	H.sendGameEvent("santa", { at = math.floor(t), endsAt = endsAt })
	__log(string.format("Santa está en el juego: se va en %d s (aviso al radar)", math.floor(endsAt - t)))
end

function H.checkKrampus()
	local okS, stage = pcall(function() return workspace:GetAttribute("KrampusRageStage") end)
	local okE, endsAt = pcall(function() return workspace:GetAttribute("KrampusRageEndsAt") end)
	endsAt = okE and tonumber(endsAt) or nil
	if not okS or stage ~= "Open" or not endsAt then return end
	local t = serverClock()
	if endsAt - t < 20 or endsAt - t > 300 or endsAt == H.krampusSeen then return end
	H.krampusSeen = endsAt
	H.sendGameEvent("krampus", { at = math.floor(t), endsAt = math.floor(endsAt) })
	__log(string.format("Krampus: castillo abierto, cierra en %d s (aviso al radar)", math.floor(endsAt - t)))
end

function H.checkEclipse()
	local function dato(a)
		local okA, v = pcall(function() return workspace:GetAttribute(a) end)
		return okA and tonumber(v) or nil
	end
	local startsAt, endsAt, stock = dato("CosmicEclipseStartsAt"), dato("CosmicEclipseEndsAt"), dato("CosmicEclipseStock")
	if not startsAt or not endsAt then return end
	local t = serverClock()
	if endsAt - t < 20 or endsAt - t > 900 then return end
	if startsAt > t then
		if H.eclipseWait ~= startsAt then
			H.eclipseWait = startsAt
			task.delay(startsAt - t + 0.5 + math.random() * 2, function() pcall(H.checkEclipse) end)
		end
		return
	end
	local id = math.floor(endsAt)
	if stock and stock <= 0 then
		if H.evMem.sold >= id then return end
		H.evMem.sold = id
		H.saveEvMem()
		H.sendGameEvent("eclipse", { soldOut = true })
		__log("Eclipse cósmico: ya no quedan Kraken (aviso al radar)")
		return
	end
	if H.evMem.eclipse >= id or H.evMem.sold >= id then return end
	H.evMem.eclipse = id
	H.saveEvMem()
	H.sendGameEvent("eclipse", { at = math.floor(t), endsAt = id })
	__log(string.format("Eclipse cósmico en el juego: se acaba en %d s (aviso al radar)", math.floor(endsAt - t)))
end

H.stateQueue, H.stateFlushing = {}, false
function H.queueState(uid, st)
	local r = H.reported[uid]
	if not r or r.state == st then return end
	r.state = st
	H.stateQueue[uid] = { uid = uid, name = r.name, state = st }
	if H.stateFlushing then return end
	H.stateFlushing = true
	task.delay(1, function()
		local list = {}
		for _, v in pairs(H.stateQueue) do list[#list + 1] = v end
		table.clear(H.stateQueue)
		H.stateFlushing = false
		if #list > 0 and C.RELAY_CONFIGURED and httpRequest then
			H.postRetry("/api/eggs/state", {
				key = C.RELAY_KEY, botId = BOT_ID, jobId = game.JobId, eggs = list,
			})
		end
	end)
end

function H.startGameWatch()
	if H.gameWatchOn then return end
	H.gameWatchOn = true

	local function on(signal, fn) table.insert(connections, signal:Connect(fn)) end
	if C.GAME_EVENTS then
		pcall(H.checkRick)
		for _, a in ipairs({ "BlackMarketLeavesAt", "BlackMarketVisitId" }) do
			pcall(function()
				on(workspace:GetAttributeChangedSignal(a), function()
					task.defer(function() pcall(H.checkRick) end)
				end)
			end)
		end

		pcall(H.checkBloom)
		for _, a in ipairs({ "Event_ButterflyBloom", "ButterflyBloomEndsAt" }) do
			pcall(function()
				on(workspace:GetAttributeChangedSignal(a), function()
					task.defer(function() pcall(H.checkBloom) end)
				end)
			end)
		end
		pcall(H.checkKrampus)
		for _, a in ipairs({ "KrampusRageStage", "KrampusRageEndsAt" }) do
			pcall(function()
				on(workspace:GetAttributeChangedSignal(a), function()
					task.defer(function() pcall(H.checkKrampus) end)
				end)
			end)
		end
		pcall(H.checkEclipse)
		for _, a in ipairs({ "CosmicEclipseStartsAt", "CosmicEclipseEndsAt", "CosmicEclipseStock" }) do
			pcall(function()
				on(workspace:GetAttributeChangedSignal(a), function()
					task.defer(function() pcall(H.checkEclipse) end)
				end)
			end)
		end
		pcall(H.checkSanta)
		for _, a in ipairs({ "SantasWorkshopMonstersLeft", "SantasWorkshopRepairedAt" }) do
			pcall(function()
				on(workspace:GetAttributeChangedSignal(a), function()
					task.defer(function() pcall(H.checkSanta) end)
				end)
			end)
		end

		pcall(function()
			local falta = C.SANTA_EVERY - (serverClock() - C.SANTA_OFFSET) % C.SANTA_EVERY
			task.delay(falta + 1 + math.random() * 3, function() pcall(H.checkSanta) end)
		end)
	end
	if C.EGG_STATE_UPDATES then
		local shifted = netRemote("RE/EggWorld/FieldEggShifted")
		if shifted then
			on(shifted.OnClientEvent, function(rec)
				if type(rec) ~= "table" or rec.Uid == nil then return end
				local uid = tostring(rec.Uid)
				if not H.reported[uid] then return end
				local st = rec.State
				if rec.CarrierUserId ~= nil then st = "Carried" end
				if st == "Carried" or st == "Dropped" or st == "Slot" then H.queueState(uid, st) end
			end)
		end
		local gone = netRemote("RE/EggWorld/FieldEggGone")
		if gone then
			on(gone.OnClientEvent, function(uid)
				if uid == nil then return end
				uid = tostring(uid)
				local r = H.reported[uid]

				local ph = cyclePhase()
				if ph and C.CYCLE_SECONDS - ph < 15 then return end
				if r and r.state == "Carried" then H.queueState(uid, "Stolen") end
			end)
		end
	end
end
task.spawn(function()
	task.wait(3)
	local ok, err = pcall(H.startGameWatch)
	if not ok then warn("[EggHunter] no pude escuchar los eventos del juego:", err) end
end)

function H.forgetSentOnRenew()
	local phase = cyclePhase()
	if not phase then return end
	local start = H.cycleStart(phase)
	if _G.EggHunterSentCycle == start then return end
	_G.EggHunterSentCycle = start
	table.clear(sentUids)
	table.clear(H.unsent)
	table.clear(H.reported)
	H.skipLogged = nil
end

function H.reportedHere()
	local phase = cyclePhase()
	return phase ~= nil and next(sentUids) ~= nil and type(_G.EggHunterSentCycle) == "number"
		and math.abs(_G.EggHunterSentCycle - H.cycleStart(phase)) <= 2
end

local function isAutoNotifyCandidate(e)
	return C.NOTIFY_RARITIES[e.rarity.name] and H.worth(e)
		and areaAllowed(e) and isNotifiable(e) and not sentUids[notifyKey(e)] and not H.isOldEgg(e)
end

function H.fillOutbox()
	local out, seen = {}, {}
	local function add(k, egg)
		if #out < 10 and not seen[k] and H.stillUseful(egg) then
			seen[k] = true
			out[#out + 1] = egg
		end
	end
	for k, egg in pairs(H.unsent) do add(k, egg) end
	if not H.radarRejected and not cycleBlocksNotify() then
		for _, e in ipairs(eggs) do
			if isAutoNotifyCandidate(e) then add(notifyKey(e), buildRelayEgg(e)) end
		end
	end
	for i, egg in ipairs(H.carry or {}) do add("carry" .. i, egg) end
	state.outbox = #out > 0 and out or nil
end

function H.noteStart(list)
	local phase = cyclePhase()
	if not phase or not H.eggsReady() then return end
	local c = H.cycleStart(phase)
	if H.start and math.abs(H.start.c - c) <= 2 then return end
	local rares, unknown, names = 0, {}, {}
	for _, e in ipairs(list) do
		if C.NOTIFY_RARITIES[e.rarity.name] then
			if H.worth(e) and areaAllowed(e) and isNotifiable(e) then rares += 1 end
		elseif e.rarity == UNKNOWN_RARITY and #unknown < 3 and not names[e.name] then
			names[e.name] = true
			unknown[#unknown + 1] = tostring(e.name)
		end
	end
	H.start = { c = c, s = math.floor(phase), e = #list, r = rares, u = #unknown > 0 and unknown or nil }
	state.start = H.start
	saveState()
end

local warnedUnknownRarity = {}

function H.logSkipped(e)
	if not C.NOTIFY_RARITIES[e.rarity.name] then return end
	if not H.worth(e) then return end
	H.skipLogged = H.skipLogged or {}
	local k = notifyKey(e)
	if H.skipLogged[k] or sentUids[k] then return end
	H.skipLogged[k] = true
	local why
	if not areaAllowed(e) then
		why = "zona apagada: " .. tostring(e.area)
	elseif not isNotifiable(e) then
		why = "no disponible: " .. tostring(e.reason or e.status)
	elseif H.isOldEgg(e) then
		why = "todavía es del ciclo anterior"
	else
		why = "motivo desconocido"
	end
	__log(string.format("NO avisé %s (%s · $%s/s · x%.2f · %s): %s",
		tostring(e.name), tostring(e.rarity.name), formatMoney(e.moneyRaw), e.scale, tostring(e.area), why))
end

local function notifyRadar(list)
	if not C.RELAY_CONFIGURED or not httpRequest or sending then return end
	if _G.EggHunterInstance ~= INSTANCE_ID then return end
	if game.JobId == "" then return end
	if os.clock() < radarBlockedUntil then return end

	local blocked, why = cycleBlocksNotify()
	if blocked then
		setRadarStatus("Radar en pausa: " .. why, 6)
		return
	end

	pcall(H.forgetSentOnRenew)

	local pending, unknownNames = {}, {}
	for _, e in ipairs(list) do
		if isAutoNotifyCandidate(e) then
			table.insert(pending, e)
		else
			if e.rarity == UNKNOWN_RARITY then unknownNames[e.name] = true end

			if C.NOTIFY_RARITIES[e.rarity.name] and H.worth(e) then
				pcall(H.logSkipped, e)
			end
		end
	end

	local unknownList = {}
	for name in pairs(unknownNames) do table.insert(unknownList, name) end
	local unknownNote = ""
	if #unknownList > 0 then
		table.sort(unknownList)
		unknownNote = " • sin rareza: " .. table.concat(unknownList, ", ")
		local newNames = {}
		for _, n in ipairs(unknownList) do
			if not warnedUnknownRarity[n] then
				warnedUnknownRarity[n] = true
				newNames[#newNames + 1] = n
			end
		end
		if #newNames > 0 then
			warn("[EggHunter] huevos sin rareza (faltan en precios.lua):", table.concat(newNames, ", "))
		end
	end

	if #pending == 0 then
		if unknownNote ~= "" then setRadarStatus("Radar: nada nuevo" .. unknownNote, 10) end
		return
	end
	table.sort(pending, function(a, b)
		if a.priority == b.priority then return tostring(a.uid) < tostring(b.uid) end
		return a.priority > b.priority
	end)

	sending = true
	task.spawn(function()
		local okRun, sent, failed, failCode, failBody, discarded, verr = pcall(deliver, pending)
		sending = false

		if not okRun then
			warn("[EggHunter] error en avisos:", sent)
			return
		end

		local discardNote = (discarded or 0) > 0 and string.format(" • %d descartado(s): ya no disponibles", discarded) or ""
		if failed then
			local block = (failCode == 403 or failCode == 400) and 300 or C.SEND_RETRY_BLOCK
			radarBlockedUntil = os.clock() + block
			H.radarRejected = block == 300
			warn("[EggHunter] aviso automático falló:", failCode, failBody)
			setRadarStatus(string.format("Radar falló: %s • reintento en %ds", sendErrorText(failCode), block), block)
		elseif verr then
			setRadarStatus("Radar: no pude validar (" .. tostring(verr) .. "), reintento pronto" .. discardNote, 10)
		else
			setRadarStatus(string.format("Radar: %d aviso(s) enviado(s)", sent) .. discardNote .. unknownNote, 15)
		end
	end)
end

-- ===== ESCANEO AUTOMÁTICO =====
local loadingSince = 0

local function scanOnce(manual)
	local list, err = pullEggs(10)
	local msg

	if list then
		local okC, errC = pcall(commitEggs, list)
		if okC then
			local free = 0
			for _, e in ipairs(list) do
				if e.status ~= "unavailable" then free += 1 end
			end
			msg = manual == true
				and string.format("Actualizado %s  •  %d huevos (%d disp.)", os.date("%H:%M:%S"), #list, free)
				or string.format("En vivo  •  %d huevos (%d disp.)", #list, free)
			failStreak = (#list == 0) and (failStreak + 1) or 0
		else
			warn("[EggHunter] error al mostrar huevos:", errC)
			msg = "Error al escanear (mira la consola)"
			list = nil
			failStreak += 1
		end
	else
		msg = err or "Error al escanear"
		failStreak += 1
	end

	if not list and #eggs > 0 and os.clock() - lastScan.at > C.STALE_CLEAR_SECONDS then
		eggs = {}
		lastCount = 0
		pcall(render)
	end

	if list then goodScans += 1 end
	if failStreak > 0 and failStreak <= 4 then
		scanDelay = C.FAST_RETRY_SECONDS
	elseif goodScans < C.ARRIVAL_FAST_SCANS then
		scanDelay = C.ARRIVAL_SCAN_DELAY
	else
		scanDelay = C.AUTO_REFRESH_SECONDS
	end

	lastScanMsg = msg
	return list
end

local function loadEggs(manual)
	if isLoading and os.clock() - loadingSince < 30 then return end
	isLoading = true
	loadingSince = os.clock()
	if manual == true then
		UI.setRefreshing(true)
		lastScanMsg = "Actualizando..."
		refreshSubtitle()
	end

	task.spawn(function()
		local okRun, list = pcall(scanOnce, manual)

		isLoading = false
		if manual == true then pcall(UI.setRefreshing, false) end

		if not okRun then
			warn("[EggHunter] error en el escaneo:", list)
			lastScanMsg = "Error al escanear (mira la consola)"
			failStreak += 1
			scanDelay = C.FAST_RETRY_SECONDS
			list = nil
		end
		pcall(refreshSubtitle)

		if list then
			pcall(H.noteStart, list)
			local okN, errN = pcall(notifyRadar, list)
			if not okN then warn("[EggHunter] error en avisos:", errN) end
		end
	end)
end

-- ===== SALTO DE SERVIDOR =====
local hopping = false
local hopRetryAt = 0
local badServers = {}
local teleportFails = 0
local lastTeleportAt = 0
local fastRetry = false
local currentTarget = nil
local hopToken = 0
local hopStage, hopStartedAt = "idle", 0

function H.softBadTtl()
	local okP, phase = pcall(cyclePhase)
	if not okP or not phase then return C.BAD_SOFT_TTL end
	return math.clamp(math.ceil(C.CYCLE_SECONDS - phase) + 5, C.BAD_SOFT_TTL, C.BAD_SERVER_TTL)
end

function H.markBad(id, ttl)
	if not id then return end
	local back = (ttl and ttl < C.BAD_SERVER_TTL) and (C.BAD_SERVER_TTL - ttl) or 0
	badServers[id] = os.clock() - back
	state.bad = state.bad or {}
	state.bad[id] = os.time() - back
	saveState()
end

local function isBad(id)
	local t = badServers[id]
	if t and os.clock() - t < C.BAD_SERVER_TTL then return true end
	badServers[id] = nil
	local tb = state.bad and state.bad[id]
	if tb and os.time() - tb < C.BAD_SERVER_TTL then return true end
	return false
end

function H.seenThisCycle(id)
	local t = state.visited[id]
	local phase = cyclePhase()
	if type(t) ~= "number" or not phase or C.CYCLE_SECONDS - phase < C.LAST_HOP_MIN_REMAINING then return false end
	return t - (os.time() - serverClock()) >= H.cycleStart(phase) - 1
end

local saveDirty, saveScheduled = false, false
function saveState(immediate)
	if not canFile then return end
	if immediate == true then
		saveDirty = false
		pcall(function()
			local json = HttpService:JSONEncode(state)
			if json == H.savedJson then return end
			writefile(C.SAVE_FILE, json)
			H.savedJson = json
		end)
		return
	end
	saveDirty = true
	if saveScheduled then return end
	saveScheduled = true
	task.delay(C.SAVE_DEBOUNCE, function()
		saveScheduled = false
		if saveDirty then saveState(true) end
	end)
end

local function loadState()
	if canFile then
		pcall(function()
			do
				local d = previousInstance == nil and H.bootState or H.readState()
				H.bootState = nil
				if type(d) == "table" then

					state.hopOff = d.hopOff == true or nil
					state.autoHop = not state.hopOff
					if type(d.hopOrder) == "string" then state.hopOrder = d.hopOrder end
					if type(d.hopAt) == "number" then state.hopAt = d.hopAt end
					if type(d.visited) == "table" then state.visited = d.visited end
					if type(d.bad) == "table" then
						for id, t in pairs(d.bad) do
							if type(id) == "string" and type(t) == "number" then state.bad[id] = t end
						end
					end
					if type(d.serverList) == "table" and type(d.serverListAt) == "number" then
						state.serverList, state.serverListAt = d.serverList, d.serverListAt
					end
					if type(d.picks) == "table" then state.picks = d.picks end
					if type(d.blockedUntil) == "number" then state.blockedUntil = d.blockedUntil end
					if type(d.lastHopAt) == "number" then state.lastHopAt = d.lastHopAt end
					if type(d.hopTo) == "string" then state.hopTo = d.hopTo end
					if type(d.hopTimes) == "table" then
						state.hopTimes = {}
						for _, v in ipairs(d.hopTimes) do
							if type(v) == "number" and #state.hopTimes < C.HOP_TIME_KEEP then table.insert(state.hopTimes, v) end
						end
					end
					if type(d.placeId) == "number" then state.placeId = d.placeId end
					if type(d.pricesAt) == "number" then state.pricesAt = d.pricesAt end
					if type(d.pricesCheckAt) == "number" then state.pricesCheckAt = d.pricesCheckAt end
					if type(d.rareCycleStart) == "number" then state.rareCycleStart = d.rareCycleStart end
					if type(d.start) == "table" and type(d.start.c) == "number" then
						state.start = d.start

						local ph = cyclePhase()
						if ph and math.abs(d.start.c - H.cycleStart(ph)) <= 2 then H.start = d.start end
					end
					if type(d.outbox) == "table" then state.outbox = d.outbox end
					if type(d.done) == "table" then state.done = d.done end
					if type(d.lastHopCycle) == "number" then state.lastHopCycle = d.lastHopCycle end
					if type(d.lastHopFrom) == "string" then state.lastHopFrom = d.lastHopFrom end
					if type(d.dry) == "table" then state.dry = d.dry end
				end
			end
		end)
	end

	local now = os.time()
	local nVis = 0
	for id, t in pairs(state.visited) do
		if type(t) ~= "number" or now - t > C.VISITED_TTL then state.visited[id] = nil else nVis += 1 end
	end

	if nVis > C.VISITED_MAX then
		local arr = {}
		for id, t in pairs(state.visited) do arr[#arr + 1] = { id = id, t = t } end
		table.sort(arr, function(a, b) return a.t > b.t end)
		for i = C.VISITED_MAX + 1, #arr do state.visited[arr[i].id] = nil end
	end
	for id, t in pairs(state.bad) do
		if type(t) ~= "number" or now - t > C.BAD_SERVER_TTL then state.bad[id] = nil end
	end
	state.visited[game.JobId] = now
	saveState()
end
loadState()
pcall(H.flushOutbox)

function H.refreshPrices()
	local src = fetchText(C.BASE_URL .. "precios.lua", 2)
	if not src then return false end
	local fn = loadstring(src)
	if not fn then return false end
	local okF, newList = pcall(fn)
	if not (okF and type(newList) == "table") then return false end

	state.pricesCheckAt = os.time()

	if src == H.pricesSrc then
		saveState()
		return false
	end

	if H.buildPriceTables(newList) == 0 then
		saveState()
		return false
	end
	H.pricesSrc = src
	local okR, current = pcall(function() return isfile("precios.lua") and readfile("precios.lua") or "" end)
	if not okR or src ~= current then pcall(writefile, "precios.lua", src) end
	state.pricesAt = os.time()
	saveState()
	__log("Lista de precios nueva cargada en caliente")
	pcall(loadEggs)
	return true
end

task.spawn(function()
	if not canFile or type(loadstring) ~= "function" then return end
	task.wait(8)
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		local now = os.time()
		local last = state.pricesCheckAt or 0
		local sleep = C.PRICE_CHECK_SECONDS
		if last <= now and now - last < C.PRICE_CHECK_SECONDS then
			sleep = C.PRICE_CHECK_SECONDS - (now - last)
		else
			local okP, errP = pcall(H.refreshPrices)
			if not okP then warn("[EggHunter] error al revisar precios.lua:", errP) end
		end
		task.wait(math.max(sleep, 5))
	end
end)

local function applyHopState()
	UI.setAutoHop(state.autoHop)
	if not state.autoHop then setHop("Salto automático apagado") end
end

local serverCache, cacheAt = {}, 0
local rateLimitHits = 0
local fetchBlockedUntil = 0
local fetching = false
local pickFails = 0

local function setCache(list)

	local age = math.max(0, tonumber(H.listAge) or 0)

	if C.LIST_MAX_AGE > 5 then age = math.min(age, C.LIST_MAX_AGE - 5) end
	H.listAge = nil
	serverCache, cacheAt = list, os.clock() - age
	state.serverList, state.serverListAt = list, os.time() - age
	saveState()
end

if type(state.serverList) == "table" and type(state.serverListAt) == "number"
	and os.time() - state.serverListAt < C.CACHE_SECONDS then
	serverCache = state.serverList
	cacheAt = os.clock() - (os.time() - state.serverListAt)
else
	state.serverList, state.serverListAt = nil, nil
end
if type(state.blockedUntil) == "number" and state.blockedUntil > os.time() then
	fetchBlockedUntil = os.clock() + (state.blockedUntil - os.time())
end

local function inRange(s)
	local n = s.playing or 0
	return n >= C.MIN_PLAYERS and n <= C.MAX_PLAYERS_PREF
end

local function usable(s)
	local n = s.playing or 0

	return n >= C.MIN_PLAYERS and n <= C.MAX_PLAYERS_HARD and (s.maxPlayers or 0) - n >= C.MIN_FREE_SLOTS
end

local workerListOn = true
local warnedWorkerList = false
local function fetchServersFromWorker()
	H.lastWorkerAsk = os.clock()
	H.allTakenAt = nil

	local visited, bad = {}, {}
	if C.WORKER_PICK > 0 then
		local now = os.time()
		for id, t in pairs(state.visited) do
			if type(t) == "number" then visited[#visited + 1] = { id = id, t = t } end
		end
		table.sort(visited, function(a, b) return a.t > b.t end)
		for i = 1, #visited do visited[i] = visited[i].id end
		for i = #visited, 101, -1 do visited[i] = nil end

		for _, id in ipairs(visited) do
			if #bad < 40 and H.seenThisCycle(id) then bad[#bad + 1] = id end
		end
		for id, t in pairs(state.bad or {}) do
			if #bad < 80 and type(t) == "number" and now - t < C.BAD_SERVER_TTL then bad[#bad + 1] = id end
		end
		for id, t in pairs(badServers) do
			if #bad < 100 and os.clock() - t < C.BAD_SERVER_TTL then bad[#bad + 1] = id end
		end
	end

	local done, doneCycle = H.pendingDone()
	local res = safeRequest({
		Url = C.RELAY_URL .. "/api/servers",
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({
			key = C.RELAY_KEY,
			botId = BOT_ID,
			placeId = tostring(game.PlaceId),
			sort = "Asc",
			maxPlaying = C.MAX_PLAYERS_HARD,
			pick = C.WORKER_PICK,
			jobId = game.JobId,
			start = H.start,
			v2 = true, done = done, dc = doneCycle,
			visited = visited,
			bad = bad,
			prefs = {
				minPlayers = C.MIN_PLAYERS,
				preferMin = C.PREFER_MIN_PLAYERS,
				maxPref = C.MAX_PLAYERS_PREF,
				maxHard = C.MAX_PLAYERS_HARD,
				minFree = C.MIN_FREE_SLOTS,
			},
		}),
	}, 12)
	H.workerDownAt = not res and os.clock() or nil
	if not res then return nil, "sin respuesta del Worker" end

	local code = res.StatusCode or 0
	if code == 404 or code == 405 then
		workerListOn = false
		print("[EggHunter] Worker sin /api/servers → lista directa de Roblox")
		return nil, "off"
	end

	local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
	if not okJ or type(data) ~= "table" then data = {} end

	if code == 503 then

		return nil, "limit", tonumber(data.retryIn) or 3
	end
	if code == 429 then return nil, "limit", 10 end
	if code ~= 200 or type(data.servers) ~= "table" then
		return nil, "Worker respondió " .. tostring(code)
	end

	H.doneSent(done, doneCycle)
	if type(data.ask) == "table" then task.spawn(pcall, H.helpList, data.ask) end
	local list = {}
	for _, s in ipairs(data.servers) do
		if type(s) == "table" and type(s[1]) == "string" then
			local item = { id = s[1], playing = tonumber(s[2]) or 0, maxPlayers = tonumber(s[3]) or 0 }
			if usable(item) then list[#list + 1] = item end
		end
	end

	if type(data.picks) == "table" and #list > 0 then
		local picks = {}
		for _, s in ipairs(data.picks) do
			if type(s) == "table" and type(s[1]) == "string" then
				local item = { id = s[1], playing = tonumber(s[2]) or 0, maxPlayers = tonumber(s[3]) or 0, at = os.time() }
				if usable(item) then picks[#picks + 1] = item end
			end
		end
		state.picks = #picks > 0 and picks or nil

		if C.WORKER_PICK > 0 and #picks == 0 then H.allTakenAt = os.clock() else H.allTakenAt = nil end
	end
	H.takenRetry = tonumber(data.retryIn)

	H.listAge = math.max(0, tonumber(data.age) or 0)

	if C.WORKER_PICK > 0 and #list == 0 then H.allTakenAt = os.clock() end
	if not warnedWorkerList then
		warnedWorkerList = true
		print(string.format("[EggHunter] Lista de servidores vía Worker (%d libres de %s)", #list, tostring(data.total)))
	end
	return list
end

function H.helpList(ask)
	local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100", game.PlaceId)
	if type(ask.c) == "string" and ask.c ~= "" then url = url .. "&cursor=" .. HttpService:UrlEncode(ask.c) end
	local res = safeRequest({ Url = url, Method = "GET" }, 6)
	local status, list, nextC = res and res.StatusCode or 0, nil, nil
	if status == 200 then
		local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if okJ and type(data) == "table" and type(data.data) == "table" then
			list, nextC = {}, data.nextPageCursor
			for _, s in ipairs(data.data) do list[#list + 1] = { s.id, s.playing, s.maxPlayers } end
		else
			status = 0
		end
	end
	post(C.RELAY_URL .. "/api/servers/add", { key = C.RELAY_KEY, botId = BOT_ID, placeId = tostring(game.PlaceId),
		status = status, list = list, next = nextC })
end

local function workerPicksOn()
	return C.WORKER_SERVERS and workerListOn and C.RELAY_CONFIGURED and httpRequest and C.WORKER_PICK > 0
end

local function fetchServers(workerOnly)
	if C.WORKER_SERVERS and workerListOn and C.RELAY_CONFIGURED and httpRequest then
		local wlist, werr, wretry = fetchServersFromWorker()
		if wlist then return wlist end

		if workerOnly or werr == "limit" or (werr ~= "off" and not C.WORKER_FALLBACK) then
			return {}, werr, wretry
		end

	end

	H.listAge = nil
	local list, cursor, good = {}, nil, 0
	for _ = 1, C.HOP_PAGES do
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100",
			game.PlaceId
		)
		if cursor then url = url .. "&cursor=" .. HttpService:UrlEncode(cursor) end

		local res = safeRequest({ Url = url, Method = "GET" })
		if not res then
			return list, "no se pudo consultar la lista"
		end
		if res.StatusCode == 429 then
			local h = res.Headers
			return list, "limit", h and tonumber(h["retry-after"] or h["Retry-After"])
		end

		local okJson, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
		if not okJson or type(data) ~= "table" or type(data.data) ~= "table" then
			return list, "respuesta inválida de Roblox"
		end
		for _, s in ipairs(data.data) do
			if usable(s) then
				table.insert(list, { id = s.id, playing = s.playing, maxPlayers = s.maxPlayers })
				if inRange(s) then good += 1 end
			end
		end
		if good >= 15 then break end

		cursor = data.nextPageCursor
		if not cursor then break end
		task.wait(1.2)
	end
	return list
end

local function refreshList(force)
	if fetching or not httpRequest then return end
	if os.clock() < fetchBlockedUntil then return end

	if force then
		if not workerPicksOn() then
			force = false
		else

			local gap = C.WORKER_MIN_GAP - (os.clock() - (H.lastWorkerAsk or -1e9))
			if gap > 0 then task.wait(gap) end
			if fetching then return end
		end
	end
	if not force and #serverCache > 0 and os.clock() - cacheAt < C.LIST_MAX_AGE then return end

	fetching = true
	local okRun, list, err, retryAfter = pcall(fetchServers, force)
	fetching = false
	if not okRun then
		warn("[EggHunter] error al pedir servidores:", list)
		return
	end

	if force and #list == 0 and err ~= "limit" then return end

	if err == "limit" then
		H.listErr = nil
		rateLimitHits += 1
		local wait = retryAfter and math.clamp(retryAfter + 2, 5, 180) or math.min(20 * rateLimitHits, 180)
		fetchBlockedUntil = os.clock() + wait
		state.blockedUntil = os.time() + wait
		saveState()
		if #list > 0 then setCache(list) end
	elseif #list > 0 then
		H.listErr = nil
		rateLimitHits = 0
		setCache(list)
	elseif err then

		H.listErr = tostring(err)
		fetchBlockedUntil = os.clock() + 5
	end
end

function H.takePick(peek)
	local list = state.picks
	if type(list) ~= "table" then return nil end
	local now = os.time()
	while #list > 0 do
		local p = list[1]
		local fresh = type(p) == "table" and type(p.id) == "string" and p.id ~= game.JobId
		local okP = fresh and now - (tonumber(p.at) or 0) <= C.PICK_MAX_AGE and not isBad(p.id)
		if okP and peek then return p end

		if not okP and fresh and not peek and C.RELEASE_STALE_PICKS then
			H.tellWorker("/api/claim/release", p.id)
		end
		table.remove(list, 1)
		if okP then
			for i, s in ipairs(serverCache) do
				if s.id == p.id then table.remove(serverCache, i) break end
			end
			if #list == 0 then state.picks = nil end
			saveState()
			return { id = p.id, playing = tonumber(p.playing) or 0, maxPlayers = tonumber(p.maxPlayers) or 0, reserved = true }
		end
	end
	state.picks = nil
	saveState()
	return nil
end

function H.dropPicks()
	if type(state.picks) ~= "table" or sending then return end
	for _, p in ipairs(state.picks) do
		if type(p) == "table" then H.tellWorker("/api/claim/release", p.id) end
	end
	state.picks = nil
	saveState()
end

function H.rememberDry()
	local phase = cyclePhase()
	if not phase or H.reportedHere() then return end
	local start, keep = H.cycleStart(phase), {}
	for _, d in ipairs(state.dry or {}) do
		if type(d) == "table" and type(d.cycle) == "number" and math.abs(d.cycle - start) <= 2
			and d.id ~= game.JobId and #keep < 5 then keep[#keep + 1] = d end
	end
	table.insert(keep, 1, { id = game.JobId, playing = math.max(0, #Players:GetPlayers() - 1), maxPlayers = H.peopleMax(), cycle = start })
	state.dry = keep
end
function H.takeDry()
	local phase = cyclePhase()
	while phase and type(state.dry) == "table" and #state.dry > 0 do
		local d = table.remove(state.dry, 1)
		if type(d) == "table" and type(d.id) == "string" and d.id ~= game.JobId and type(d.cycle) == "number"
			and math.abs(d.cycle - H.cycleStart(phase)) <= 2 and not isBad(d.id) and usable(d) then
			return { id = d.id, playing = d.playing, maxPlayers = d.maxPlayers, reserved = true }
		end
	end
	return nil
end

local function prefetchList()
	if fetching then return end
	if #serverCache > 0 and os.clock() - cacheAt < C.LIST_MAX_AGE then return end

	if os.clock() - (H.lastWorkerAsk or -1e9) < C.WORKER_MIN_GAP then return end
	if H.allTakenAt and os.clock() - H.allTakenAt < C.ALL_TAKEN_WAIT then return end

	if H.takePick(true) then return end
	task.spawn(refreshList)
end

local TIERS = {

	function(s) return not state.visited[s.id] and inRange(s) end,
	function(s) return not state.visited[s.id] end,
	function(s) return true end,
}

function H.claimOne(list)
	if not workerPicksOn() or (H.workerDownAt and os.clock() - H.workerDownAt < 60) then return nil end
	local ids, byId = {}, {}
	for i = 1, math.min(#list, 40) do
		ids[i] = list[i].id
		byId[string.lower(list[i].id)] = list[i]
	end
	local left = C.CYCLE_SECONDS - (cyclePhase() or 0)
	local res
	for try = 1, 2 do
		res = safeRequest({
			Url = C.RELAY_URL .. "/api/claim/pick",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = HttpService:JSONEncode({ key = C.RELAY_KEY, botId = BOT_ID, ids = ids,
				ttl = math.floor(left < 30 and left + C.CYCLE_SECONDS or math.max(left, 30)) + 2 }),
		}, 6)
		if not res or (res.StatusCode or 0) < 500 or try == 2 then break end
		task.wait(1)
	end
	if not res then
		H.workerDownAt = os.clock()
		return nil
	end
	if res.StatusCode == 409 then return nil, "taken" end
	local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
	return okJ and type(data) == "table" and data.ok == true and byId[string.lower(tostring(data.serverId))] or nil
end

local function pickServer()
	local waited = 0
	while fetching and waited < 15 do waited += task.wait(0.2) end

	local reserved = H.takePick()
	if reserved then return reserved end

	refreshList(C.WORKER_EVERY_HOP)
	reserved = H.takePick()
	if reserved then return reserved end

	if H.goingLast or H.reportedHere() then
		reserved = H.takeDry()
		if reserved then return reserved end
	end

	if C.WAIT_WHEN_ALL_TAKEN and not H.goingLast and workerPicksOn() and H.allTakenAt and os.clock() - H.allTakenAt < 15
		and (H.takenWaits or 0) < C.ALL_TAKEN_MAX_WAITS then
		H.takenWaits = (H.takenWaits or 0) + 1
		return nil, string.format("Sin servidores libres de %d-%d jugadores", C.MIN_PLAYERS, C.MAX_PLAYERS_HARD), "wait"
	end

	if #serverCache == 0 then
		if os.clock() < fetchBlockedUntil then
			local secs = math.ceil(fetchBlockedUntil - os.clock())
			if H.listErr then return nil, string.format("No pude pedir servidores (%s) • %ds", H.listErr, secs) end
			return nil, string.format("Roblox limitó las consultas (%ds)", secs)
		end

		if workerPicksOn() then
			return nil, string.format("Sin servidores libres de %d-%d jugadores", C.MIN_PLAYERS, C.MAX_PLAYERS_HARD)
		end
		return nil, "Roblox no devolvió servidores"
	end

	local ordered, seen = {}, {}
	for _, accept in ipairs(TIERS) do
		local pool = {}
		for _, s in ipairs(serverCache) do
			if not seen[s.id] and s.id ~= game.JobId and not isBad(s.id) and not H.seenThisCycle(s.id)
				and usable(s) and accept(s) then
				pool[#pool + 1] = s
			end
		end
		for i = #pool, 2, -1 do
			local j = math.random(i)
			pool[i], pool[j] = pool[j], pool[i]
		end
		for _, s in ipairs(pool) do
			seen[s.id] = true
			ordered[#ordered + 1] = s
		end
		if #ordered >= C.PICK_BATCH then break end
	end

	if #ordered == 0 then
		serverCache = {}
		state.serverList = nil

		return nil, "Sin servidores de " .. C.MIN_PLAYERS .. "-" .. C.MAX_PLAYERS_HARD .. " jugadores, pido otra lista"
	end

	local server, taken = H.claimOne(ordered)
	if taken and not H.goingLast and (H.takenWaits or 0) < C.ALL_TAKEN_MAX_WAITS then
		H.takenWaits = (H.takenWaits or 0) + 1
		H.takenRetry = nil
		return nil, string.format("Sin servidores libres de %d-%d jugadores", C.MIN_PLAYERS, C.MAX_PLAYERS_HARD), "wait"
	end
	server = server or ordered[1]

	for i, s in ipairs(serverCache) do
		if s.id == server.id then
			table.remove(serverCache, i)
			break
		end
	end
	return server
end

local function doHop(myToken)
	local useRandom = false
	local server

	do
		setHop("Buscando servidor...", THEME.Cyan)
		local err, kind
		server, err, kind = pickServer()

		if hopToken ~= myToken then return end

		if H.goingLast and C.CYCLE_SECONDS - (cyclePhase() or 0) < math.max(C.LAST_HOP_ABORT, H.hopTime()) then
			hopping = false
			return
		end

		if not H.goingLast and H.lateToSearch() then
			hopping = false
			return
		end

		if server and teleportFails >= C.FAILS_BEFORE_RANDOM then

			server = nil
			useRandom = true
			setHop("Varios errores de teleport: salto aleatorio", THEME.Warn)
		elseif server then
			pickFails = 0
			H.takenWaits = 0
			state.visited[server.id] = os.time()
			saveState()
		elseif kind == "wait" then

			local secs = math.clamp(H.takenRetry or C.ALL_TAKEN_WAIT, 3, 10) + math.random() * 1.5
			setHop(string.format("%s • espero %ds", tostring(err), math.ceil(secs)), THEME.Muted)
			hopRetryAt = os.clock() + secs
			hopping = false
			return
		else
			pickFails += 1
			if pickFails >= C.PICK_FAILS_BEFORE_RANDOM or teleportFails >= C.FAILS_BEFORE_RANDOM then
				useRandom = true
				setHop("Sin lista (" .. tostring(err) .. "): salto aleatorio", THEME.Warn)
			else
				setHop(tostring(err) .. (state.autoHop and " • reintento en 3s" or " • toca SALTAR otra vez"), THEME.Warn)
				hopRetryAt = os.clock() + 3
				hopping = false
				return
			end
		end
	end

	ensureQueued()

	lastTeleportAt = os.clock()
	fastRetry = false
	currentTarget = server and server.id or nil
	hopStage = "teleport"
	state.lastHopAt = os.time()
	state.hopTo, H.hopSent = server and server.id or nil, true
	state.visited[game.JobId] = os.time()
	if H.goingLast then
		state.lastHopCycle, state.lastHopFrom = H.cycleStart(cyclePhase() or 0), game.JobId
	end
	pcall(H.fillOutbox)
	__flushLog()
	saveState(true)

	local ok, perr
	if useRandom then
		pickFails = 0
		teleportFails = 0
		setHop("Saltando a un servidor aleatorio...", THEME.Green)
		ok, perr = pcall(function()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	else
		setHop(string.format("Saltando (%d/%d jugadores%s)...", server.playing or 0, server.maxPlayers or 0,
			server.reserved and ", reservado" or ""), THEME.Green)
		ok, perr = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
		end)
	end

	if not ok then
		warn("[EggHunter] el teleport no pudo iniciar:", perr)
		if server then H.markBad(server.id) end
		teleportFails += 1
		fastRetry = true
		setHop(state.autoHop and "Falló el teleport, probando otro servidor..." or "Falló el teleport: toca SALTAR otra vez", THEME.Warn)
		hopRetryAt = os.clock() + 2
		hopping = false
		return
	end

	task.delay(C.TELEPORT_WAIT, function()
		if UI.alive() and hopping and hopToken == myToken then
			hopping = false

			if currentTarget then
				H.markBad(currentTarget)
				if C.REPORT_DEAD then H.tellWorker("/api/servers/failed", currentTarget) end
			end
			hopRetryAt = os.clock() + C.HOP_RETRY_SECONDS
			if not state.autoHop then setHop("El servidor no respondió: toca SALTAR otra vez", THEME.Warn) end
		end
	end)
end

local function hopServer(last)
	if hopping then return end
	if not httpRequest then
		setHop("Tu ejecutor no tiene request()", THEME.Warn)
		return
	end

	local minGap = fastRetry and C.FAILED_TELEPORT_GAP or C.MIN_TELEPORT_GAP
	local gap = minGap - (os.clock() - lastTeleportAt)
	if gap > 0 then
		hopRetryAt = os.clock() + gap
		return
	end

	hopping = true
	H.goingLast = last == true
	hopToken += 1
	hopStage = "pick"
	hopStartedAt = os.clock()
	local myToken = hopToken

	task.spawn(function()
		local okRun, err = pcall(doHop, myToken)
		if not okRun then
			warn("[EggHunter] error al saltar:", err)
			if hopToken == myToken then
				hopping = false
				hopRetryAt = os.clock() + 3
			end
		end
	end)
end

local lastInitFailAt = 0

local SOFT_FAILS = {
	[Enum.TeleportResult.GameFull] = true,
	[Enum.TeleportResult.GameEnded] = true,
	[Enum.TeleportResult.GameNotFound] = true,
	[Enum.TeleportResult.Unauthorized] = true,
}

table.insert(connections, TeleportService.TeleportInitFailed:Connect(function(player, result, message)
	if player ~= LocalPlayer then return end
	local resultName = result and result.Name or "?"
	warn("[EggHunter] TeleportInitFailed:", resultName, message)

	if os.clock() - (H.guiFailAt or -99) < 3 then
		lastInitFailAt = os.clock()
		return
	end
	lastInitFailAt = os.clock()

	if result == Enum.TeleportResult.IsTeleporting then
		setHop("Ya hay un teleport en curso, espero...", THEME.Warn)
		return
	end

	if currentTarget and result ~= Enum.TeleportResult.Flooded then
		H.markBad(currentTarget, SOFT_FAILS[result] and H.softBadTtl() or nil)

		if C.REPORT_DEAD then H.tellWorker("/api/servers/failed", currentTarget) end
	end

	local wait
	if result == Enum.TeleportResult.Flooded then
		wait = 20
	elseif SOFT_FAILS[result] then
		wait = 1
		fastRetry = true
	else
		teleportFails += 1
		fastRetry = true
		wait = math.min(1 + 2 * teleportFails, 15)
	end

	setHop(state.autoHop and string.format("Teleport falló (%s), reintento en %ds", resultName, wait)
		or string.format("Teleport falló (%s): toca SALTAR otra vez", resultName), THEME.Warn)
	hopRetryAt = os.clock() + wait
	hopping = false
	pcall(function() GuiService:ClearError() end)
end))

table.insert(connections, GuiService.ErrorMessageChanged:Connect(function()
	local okC, code = pcall(function() return GuiService:GetErrorCode().Value end)
	if not okC or code < 768 or code > 775 then return end
	warn("[EggHunter] Error de teleport en pantalla:", code)

	if os.clock() - lastInitFailAt < 3 then return end

	if not hopping and os.clock() - lastTeleportAt > C.TELEPORT_WAIT then return end

	if code == 775 then return end
	H.guiFailAt = os.clock()

	local soft = code == 770 or code == 771 or code == 772 or code == 773
	local wait
	if code == 774 then

		wait = 20
	else
		if currentTarget then
			H.markBad(currentTarget, soft and H.softBadTtl() or nil)
			if C.REPORT_DEAD then H.tellWorker("/api/servers/failed", currentTarget) end
		end
		fastRetry = true
		if soft then
			wait = 1
		else
			teleportFails += 1
			wait = math.min(1 + 2 * teleportFails, 15)
		end
	end
	setHop(state.autoHop and string.format("Error de teleport (%d), reintento en %ds", code, wait)
		or string.format("Error de teleport (%d): toca SALTAR otra vez", code), THEME.Warn)
	hopRetryAt = os.clock() + wait
	hopping = false
	pcall(function() GuiService:ClearError() end)
end))

-- ===== AYUDAS DE LA CACERÍA =====
local function hasRareHere()
	if H.rareList == eggs then return H.rareHere end
	local found = false
	for _, e in ipairs(eggs) do
		if C.NOTIFY_RARITIES[e.rarity.name] and H.worth(e) and areaAllowed(e) and isNotifiable(e) then
			found = true
			break
		end
	end
	H.rareList, H.rareHere = eggs, found
	return found
end

local function hasPendingNotify()
	if not C.RELAY_CONFIGURED or not httpRequest then return false end
	if H.radarRejected and os.clock() < radarBlockedUntil then return false end
	if cycleBlocksNotify() then return false end
	for _, e in ipairs(eggs) do
		if isAutoNotifyCandidate(e) then return true end
	end
	return false
end

function H.lastHopCheck(remain)
	if not C.LAST_HOP or remain < C.LAST_HOP_MIN_REMAINING or H.onLastServer() then return nil end
	local reported = H.reportedHere()
	if not reported and not C.LAST_HOP_ALWAYS then return nil end
	if sending or hasPendingNotify() then return "send" end
	if remain < H.hopTime() + C.LAST_HOP_MARGIN then return nil end
	if reported and C.HOLD_IF_ALONE and #Players:GetPlayers() <= 1 and remain > C.LAST_HOP_ALONE_REMAINING then
		return "alone"
	end
	local sinceHop = os.time() - (state.lastHopAt or 0)
	if sinceHop >= 0 and sinceHop < C.MIN_HOP_INTERVAL then return "send" end
	return "go"
end

function H.nearRenew()
	local phase = cyclePhase()
	return phase ~= nil and (phase < C.VERIFY_MAX or C.CYCLE_SECONDS - phase < H.hopTime() + C.LAST_HOP_MARGIN)
end

local function fillStatus()
	if C.EXPECTED_EGGS <= 0 or not scannedOnce then return false end
	local n = #eggs
	local phase = cyclePhase()

	if n >= math.ceil(C.EXPECTED_EGGS * C.FILL_RATIO) then return false end
	if phase and phase < C.FILL_WAIT_MAX and H.eggsReady() then return false end
	if phase ~= nil and phase < C.FILL_STABLE_SECONDS then return true, n end
	if phase then

		return phase < C.FILL_WAIT_MAX, n
	end
	if lastGrowAt > 0 and os.clock() - lastGrowAt < C.FILL_STABLE_SECONDS then return true, n end
	return false
end

local function rareThisCycle(phase)
	if not phase or type(state.rareCycleStart) ~= "number" then return false end
	return math.abs(state.rareCycleStart - math.floor(serverClock() - phase + 0.5)) <= 2
end

-- ===== BUCLE DE CAZA =====
local huntStartedAt = os.clock()
local hopAt, hopCap

local function huntTick()

	if hopping and ((hopStage == "pick" and os.clock() - hopStartedAt > C.HOP_STUCK_SECONDS)
		or (hopStage == "teleport" and os.clock() - lastTeleportAt > C.TELEPORT_WAIT + 15)) then
		hopToken += 1
		hopping = false
		hopRetryAt = os.clock() + 2
		warn("[EggHunter] el salto se atascó (" .. hopStage .. "): lo reinicio")
	end

	if not state.autoHop then
		botMode, restMode = "idle", false
		hopAt, hopCap = nil, nil
		return
	end
	if hopping or os.clock() < hopRetryAt then
		botMode, restMode = "hopping", false
		hopAt, hopCap = nil, nil
		return
	end
	botMode, restMode = "hunting", false

	local knowsGame = snapshotRemote ~= nil or state.placeId == game.PlaceId or C.PLACE_ID == game.PlaceId
	if not knowsGame then return end

	local over = os.clock() - huntStartedAt - C.MAX_STAY_SECONDS
	if over > C.MAX_STAY_EXTRA or (over > 0 and not H.nearRenew()) then
		hopAt, hopCap = nil, nil
		setHop("Mucho rato en este servidor • saltando", THEME.Warn)
		hopServer()
		return
	end

	local ready = scannedOnce or (os.clock() - huntStartedAt) > C.SCAN_TIMEOUT
	local phase = cyclePhase()

	local foundCycle = rareThisCycle(phase)
	local windowLen = H.searchUntil(foundCycle and C.SEARCH_WINDOW or C.QUICK_WINDOW)
	local stale = phase ~= nil and phase >= windowLen

	if autoRefresh and os.clock() - math.max(lastScan.at, huntStartedAt, H.resumedAt or 0) > C.STUCK_HOP_SECONDS then
		hopAt, hopCap = nil, nil
		setHop("Servidor sin respuesta • saltando", THEME.Warn)
		print("[EggHunter] Salto: sin escaneos buenos en " .. C.STUCK_HOP_SECONDS .. "s")
		hopServer()
		return
	end

	local rareHere = hasRareHere()

	local verifying = phase ~= nil and (not H.eggsReady() or phase < os.clock() - lastScan.at)
	if verifying then rareConfirmCount, dryCount = 0, 0 end
	if scanRevision ~= confirmedScanRevision then
		confirmedScanRevision = scanRevision
		local fresh = scannedOnce and (os.clock() - lastScan.at) < 25
		if verifying then
			fresh = false
		elseif fresh and rareHere then
			rareConfirmCount += 1
			dryCount = 0
		else
			rareConfirmCount = 0
			if fresh then

				local loaded = #eggs >= C.DRY_MIN_EGGS or (os.clock() - ARRIVED_AT) >= C.DRY_LOAD_GRACE
				if loaded then dryCount += 1 end
			end
		end
	end
	local full = #eggs >= C.FULL_EGGS
	local rareConfirmed = rareConfirmCount >= (full and C.RARE_SCANS_FULL or C.RARE_SCANS_NEEDED) and scannedOnce
		and (os.clock() - lastScan.at) < 25 and rareHere

	local dryNeeded = full and C.DRY_SCANS_FULL or C.DRY_SCANS_NEEDED
	local dryConfirmed = C.HOP_WHEN_DRY and not rareConfirmed
		and dryCount >= dryNeeded and scannedOnce

	if rareConfirmed and phase and not foundCycle then
		state.rareCycleStart = H.cycleStart(phase)
		saveState()
		foundCycle = true
		windowLen = H.searchUntil(C.SEARCH_WINDOW)
		stale = phase >= windowLen
	end

	if not ready then
		hopAt, hopCap = nil, nil
		setHop("Escaneando este servidor...", THEME.Cyan)

	elseif stale then
		hopAt, hopCap = nil, nil
		dryCount = 0
		local remain = math.max(0, math.ceil(C.CYCLE_SECONDS - phase))

		local last = H.lastHopCheck(remain)
		if last == "go" then
			setHop("Último salto: dejo libre este servidor", THEME.Gold)
			print("[EggHunter] Último salto del ciclo: dejo libre el servidor que avisé")
			hopServer(true)
			return
		elseif last then
			botMode = last == "alone" and "holding" or "hunting"
			setHop(last == "alone" and "Avisé aquí y estoy solo: aguanto un poco antes del último salto"
				or "Termino el aviso y hago el último salto", THEME.Gold)
			return
		end
		botMode = "resting"

		restMode = remain > C.REST_WAKE_BEFORE

		if remain <= C.REST_PREFETCH_BEFORE + (LocalPlayer.UserId % 97) / 97 * C.REST_PREFETCH_SPREAD then prefetchList() end

		if C.CLAIM_HERE_ON_REST and remain <= C.REST_CLAIM_BEFORE + (LocalPlayer.UserId % 97) / 97 * C.REST_PREFETCH_SPREAD then H.claimHere(remain) end

		local shown = math.ceil(remain / C.REST_UI_STEP) * C.REST_UI_STEP
		setHop(string.format(foundCycle and "Descansando: nuevos huevos en %ds"
			or "Sin raros este ciclo: espero el reinicio en %ds", shown), THEME.Gold)

	elseif verifying then
		hopAt, hopCap = nil, nil
		setHop(string.format("Verificando huevos nuevos: %d/%d", H.renew and H.renew.new or 0, C.EXPECTED_EGGS), THEME.Cyan)

	elseif rareConfirmed or dryConfirmed then
		local filling, fillN = fillStatus()

		if filling then
			hopAt = nil
			dryCount = 0
			setHop(string.format("Esperando huevos nuevos: %d/%d", fillN or 0, C.EXPECTED_EGGS), THEME.Cyan)
		elseif rareConfirmed and C.HOLD_IF_ALONE and #Players:GetPlayers() <= 1 then
			hopAt, hopCap = nil, nil
			botMode = "holding"
			setHop("¡Raro aquí! Estoy solo: me quedo para que el link siga vivo", THEME.Gold)
			H.dropPicks()
		elseif rareConfirmed and phase and phase < C.NOTIFY_RENEW_SETTLE and not H.allIn() then

			hopAt, hopCap = nil, nil
			setHop("¡Raro aquí! Aviso en un momento y salto", THEME.Gold)
		else
			if not hopAt then
				local base = fastRetry and 1 or (rareConfirmed and C.HOP_DELAY_SECONDS or C.DRY_HOP_DELAY)
				local jitter = math.random() * ((rareConfirmed and C.HOP_JITTER or C.DRY_HOP_JITTER) or 0)
				hopAt = os.clock() + base + jitter

				local sinceHop = os.time() - (state.lastHopAt or 0)
				if sinceHop >= 0 and sinceHop < C.MIN_HOP_INTERVAL then
					hopAt = math.max(hopAt, os.clock() + (C.MIN_HOP_INTERVAL - sinceHop))
				end
				hopCap = hopAt + C.NOTIFY_HOP_GRACE
			end
			hopCap = hopCap or (hopAt + C.NOTIFY_HOP_GRACE)

			if rareConfirmed and (sending or hasPendingNotify()) then
				hopAt = math.min(math.max(hopAt, os.clock() + 0.25), hopCap)
			end

			local left = math.ceil(hopAt - os.clock())
			if left > 0 and left <= 4 then prefetchList() end

			if left > 0 then
				local windowLeft = phase and math.max(0, math.ceil(windowLen - phase)) or nil
				setHop(
					string.format(rareConfirmed and "¡Raro aquí! Saltando en %ds%s" or "Sin raro aquí • saltando en %ds%s",
						left, windowLeft and (" • ventana: " .. windowLeft .. "s") or ""),
					rareConfirmed and THEME.Gold or THEME.Cyan
				)
			else
				hopAt, hopCap = nil, nil
				dryCount = 0
				if not rareConfirmed then H.rememberDry() end
				print(rareConfirmed and "[EggHunter] Salto: raro confirmado en esta sala"
					or "[EggHunter] Salto: sala sin raros, sigo buscando")
				hopServer()
			end
		end

	else
		hopAt, hopCap = nil, nil
		if C.HOP_WHEN_DRY then
			setHop(string.format("Revisando este servidor (%d/%d)...", math.min(dryCount, C.DRY_SCANS_NEEDED), C.DRY_SCANS_NEEDED), THEME.Muted)
		elseif phase then
			setHop(string.format("Sin raro aquí • no salta • reinicio en %ds", math.ceil(C.CYCLE_SECONDS - phase)), THEME.Muted)
		else
			setHop("Sin raro aquí • esperando (no salta)", THEME.Muted)
		end
	end
end

task.spawn(function()
	local lastErrAt, errCount = 0, 0
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		task.wait(((botMode == "hunting" and goodScans < 20) or (cyclePhase() or C.CYCLE_SECONDS) < C.VERIFY_MAX) and C.TICK_FAST or C.TICK_SECONDS)
		local ok, err = pcall(huntTick)
		if renderLowered then H.setFps(restMode and C.FPS_REST or C.FPS_CAP) end
		if not ok then
			errCount += 1

			if os.clock() - lastErrAt > 10 then
				lastErrAt = os.clock()
				warn("[EggHunter] error en la cacería (sigo funcionando):", err, "(x" .. errCount .. ")")
			end
		end
	end
end)

-- ===== EVENTOS Y ARRANQUE =====
UI.onRefresh = function() loadEggs(true) end
UI.onHopNow = function()
	hopRetryAt = 0
	hopServer()
end
UI.onAuto = function()
	autoRefresh = not autoRefresh
	if autoRefresh then H.resumedAt = os.clock() end
	UI.setAuto(autoRefresh)
end

function H.switchHop(on)
	state.autoHop = on
	state.hopOff = not on or nil
	saveState(true)
	if on then
		huntStartedAt = os.clock()
	elseif hopping and hopStage == "pick" then
		hopToken += 1
		hopping = false
	end
	applyHopState()
	if on then
		setHop(C.HOP_WHEN_DRY and "Salto automático activado: busca servidores con raros"
			or "Salto automático activado: solo salta si hay raro aquí", THEME.Green)
	end
end
UI.onAutoHop = function()
	state.hopAt = math.floor(serverClock())
	H.switchHop(not state.autoHop)
	H.beatNow = true
end

function H.takeHopOrder(o)
	local id = type(o) == "table" and type(o.on) == "boolean" and tonumber(o.id)
	if not id or id <= (tonumber(state.hopOrder) or 0) then return end
	state.hopOrder = tostring(o.id)
	if id / 2000 < (state.hopAt or 0) or state.autoHop == o.on then
		saveState(true)
	else
		__log("Orden de la página: salto automático " .. (o.on and "encendido" or "apagado"))
		H.switchHop(o.on)
	end
	H.beatNow = true
end

task.spawn(function()
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		local wait = scanDelay

		if restMode and failStreak == 0 and wait < C.REST_SCAN_SECONDS then wait = C.REST_SCAN_SECONDS end

		local okPh, ph = pcall(cyclePhase)
		if okPh and ph then

			local toStart = C.CYCLE_SECONDS - ph + 0.1
			if toStart < wait then wait = toStart + math.random() * 0.2 end
			local toOpen = (C.NOTIFY_RENEW_SETTLE - ph) % C.CYCLE_SECONDS

			if ph < C.VERIFY_MAX and not H.eggsReady() then wait = math.min(wait, C.VERIFY_SCAN_SECONDS) end
			if toOpen < wait then wait = math.max(0.3, toOpen + 0.1 + math.random() * 0.4) end
		end
		task.wait(wait)
		if autoRefresh then
			local ok, err = pcall(loadEggs)
			if not ok then warn("[EggHunter] error al lanzar el escaneo:", err) end
		end
	end
end)

-- ===== AVISO DE LA APP =====
H.appSeen = false
H.relay = false

function H.appSays(file)
	local okA, data = pcall(function()
		if not isfile(file) then return nil end
		return HttpService:JSONDecode(readfile(file))
	end)
	if not okA or type(data) ~= "table" then return false end
	H.appSeen = true
	local t = tonumber(data.t) or 0
	local age = os.time() - t

	if age > C.APP_FRESH_SECONDS or age < -120 then return false end
	if tostring(data.botId or "") ~= BOT_ID then return false end
	return data.relay == true
end

function H.appRelaying()
	if not C.TRUST_APP or not C.LOCAL_BRIDGE or not canFile then return false end
	return H.appSays(C.APP_FILE_BOT) or H.appSays(C.APP_FILE)
end

function H.disconnectCode()
	local okC, code = pcall(function() return GuiService:GetErrorCode().Value end)
	if okC and type(code) == "number" and code >= 256 and code < 768 then return code end
	return 0
end

-- ===== LATIDO AL WORKER (panel de bots y alertas del administrador) =====
local heartbeatOn = C.HEARTBEAT and C.RELAY_CONFIGURED and httpRequest ~= nil
local warnedHeartbeat403 = false

local function sendHeartbeat()
	H.beatNow = false
	local done, doneCycle = H.pendingDone()
	local res = safeRequest({
		Url = C.RELAY_URL .. "/api/bot/heartbeat",
		Method = "POST",
		Headers = { ["Content-Type"] = "application/json" },
		Body = HttpService:JSONEncode({
			key = C.RELAY_KEY,
			botId = BOT_ID,
			name = LocalPlayer.Name,
			jobId = game.JobId,
			placeId = tostring(game.PlaceId),
			players = H.peopleHere(),
			maxPlayers = H.peopleMax(),
			mode = botMode,
			label = lastHopText or "",
			autoHop = state.autoHop == true,
			eggs = #eggs,
			version = C.VERSION,
			start = H.start,
			done = done, dc = doneCycle,
			hopAck = state.hopOrder,
		}),
	}, 10)
	if not res then return false, 0 end
	local code = res.StatusCode or 0
	if code ~= 200 then return false, code end
	local okJ, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
	H.doneSent(done, doneCycle, okJ and type(data) == "table" and data.serverTime or nil)
	if okJ and type(data) == "table" and data.hop then pcall(H.takeHopOrder, data.hop) end
	return true, code, okJ and type(data) == "table" and tonumber(data.next) or nil
end

if heartbeatOn then
	task.spawn(function()

		local since = os.clock()
		while not H.beatNow and os.clock() - since < 6 do task.wait(0.2) end

		while H.onLastServer() and (cyclePhase() or C.CYCLE_SECONDS) < C.CYCLE_SECONDS - C.CLOSE_REMAINING + 1 do task.wait(0.5) end
		local fails = 0
		while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do

			local okRel, rel = pcall(H.appRelaying)
			local wasRelay = H.relay
			H.relay = okRel and rel == true
			if H.relay ~= wasRelay then
				__log(H.relay and "La app Auto Reconectar reporta por mí: dejo de latirle al Worker"
					or "La app ya no reporta por mí: vuelvo a latirle al Worker")
			end

			if H.relay and state.autoHop and not H.beatNow and not H.pendingDone() then
				H.setLink(true, "La app avisa al Worker por mí")
				local t0 = os.clock()
				while not H.beatNow and os.clock() - t0 < C.APP_CHECK_SECONDS do task.wait(0.25) end
				continue
			end

			local okRun, ok, code, nextSec = pcall(sendHeartbeat)
			local delay = C.HEARTBEAT_SECONDS

			if okRun and ok then
				fails = 0
				H.setLink(true, "Worker conectado")
				if nextSec then delay = math.clamp(nextSec, 30, 180) end
			elseif okRun and (code == 404 or code == 405) then
				print("[EggHunter] Worker sin /api/bot/heartbeat → latido desactivado")
				H.setLink(false, "El Worker no tiene /api/bot/heartbeat")
				break
			elseif okRun and code == 403 then
				if not warnedHeartbeat403 then
					warnedHeartbeat403 = true
					warn("[EggHunter] Latido rechazado (403): revisa que la clave esté en ALLOWED_KEYS del Worker")
				end
				H.setLink(false, "Clave rechazada por el Worker (403)")
				delay = 300
			elseif okRun and code == 429 then
				delay = 20
			else
				fails += 1
				H.setLink(false, "Sin respuesta del Worker")
				delay = math.min((H.pendingDone() and fails <= 3 and 3 or 15) * fails, 120)
			end

			if botMode == "resting" and delay < C.HEARTBEAT_REST_SECONDS then delay = C.HEARTBEAT_REST_SECONDS end

			local t0, lastApp = os.clock(), os.clock()
			while os.clock() - t0 < delay and UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
				task.wait(0.25)
				if H.beatNow and os.clock() - t0 >= math.min(delay, fails * 3) then break end
				if os.clock() - lastApp >= C.APP_CHECK_SECONDS then
					lastApp = os.clock()
					local okP, relP = pcall(H.appRelaying)
					if okP and relP and state.autoHop then break end
				end
			end
		end
	end)
end

-- ===== LATIDO LOCAL =====

if C.LOCAL_BRIDGE and canFile then
	task.spawn(function()
		task.wait(3)
		local seq = 0
		while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
			seq += 1
			if not H.appSeen then pcall(H.appRelaying) end
			pcall(function()
				local beat = HttpService:JSONEncode({
					t = os.time(),
					seq = seq,
					key = C.RELAY_KEY,
					botId = BOT_ID,
					name = LocalPlayer.Name,
					jobId = game.JobId,
					placeId = tostring(game.PlaceId),
					players = H.peopleHere(),
					maxPlayers = H.peopleMax(),
					mode = botMode,
					label = lastHopText or "",
					autoHop = state.autoHop == true,
					eggs = #eggs,
					version = C.VERSION,
					appSeen = H.appSeen,
					relay = H.relay,
					err = H.disconnectCode(),
				})
				pcall(writefile, C.BEAT_FILE_BOT, beat)
				writefile(C.BEAT_FILE, beat)
			end)
			task.wait(C.LOCAL_BEAT_SECONDS)
		end
	end)
end

UI.Gui.Destroying:Connect(function()
	if _G.EggHunterInstance == INSTANCE_ID then
		__log("La ventana se cerró o fue destruida: el script se detiene")
	end
	for _, c in ipairs(connections) do c:Disconnect() end

	hopToken += 1
	hopping = false

	if _G.EggHunterInstance == INSTANCE_ID then restoreRender() end
end)

UI.setAuto(autoRefresh)
applyHopState()
if UI.alive() then applyLowPower() end

task.spawn(function()
	while task.wait(60) and UI.alive() and _G.EggHunterInstance == INSTANCE_ID do applyLowPower() end
end)

if state.autoHop then
	setHop(C.HOP_WHEN_DRY and "Salto automático activado: busca servidores con raros"
		or "Salto automático activado: solo salta si hay raro aquí", THEME.Green)
end

task.spawn(function()
	local t0 = os.clock()
	while os.clock() - t0 < 6 do
		task.wait(0.2)
		if scannedOnce then return end
		local okR, r = pcall(function()
			return ReplicatedStorage.Packages.Networking:FindFirstChild("RF/EggWorld/AskFieldEggSnapshot")
		end)
		if okR and r then break end
	end
	loadEggs()
end)

if state.autoHop and state.placeId == game.PlaceId and (cyclePhase() or 0) < C.SEARCH_WINDOW then task.delay(0.3, prefetchList) end

if SELF_VERSION ~= C.VERSION then
	__log("AVISO: SELF_VERSION (" .. tostring(SELF_VERSION) .. ") no coincide con C.VERSION ("
		.. tostring(C.VERSION) .. "). Ponlos iguales o el lanzador no reconocerá esta versión.")
end

__log(string.format("v%s LISTO • esperé al juego %.1f s • autoHop=%s • bajo consumo=%s • lista vía Worker=%s • latido=%s • placeId=%s",
	C.VERSION, bootWait, tostring(state.autoHop), tostring(C.LOW_POWER_MODE),
	tostring(C.WORKER_SERVERS and C.RELAY_CONFIGURED), tostring(heartbeatOn), tostring(game.PlaceId)))

end

local function __run(try)
	local ok, res = xpcall(__main, function(e) return debug.traceback(tostring(e), 2) end)
	if ok and res ~= "retry" then return end
	if not ok then
		__log("ERROR FATAL: el script se cayó:\n" .. tostring(res))
		__flushLog()
		if bootCleanup then pcall(bootCleanup) end
	end
	bootCleanup = nil
	_G.EggHunterBootAt = nil
	if try >= 40 then
		__log("Sin éxito tras " .. try .. " intentos de arranque: me rindo")
		return
	end
	local wait = math.min(10 * try, 60)
	__log("Reintento de arranque " .. (try + 1) .. " en " .. wait .. "s")
	task.delay(wait, function()
		if _G.EggHunterInstance ~= nil then return end
		__run(try + 1)
	end)
end

-- Enciende todo
__run(1)
