--[[
  EGG HUNTER HUB v7.59 - lógica (el diseño va en EggHunterHub_UI.lua)

  Escanea el servidor, avisa al radar los huevos Secret, Eternal, Divine y Admin de $500M/s o más
  (en las zonas permitidas) y salta de servidor. Si un teleport falla, reintenta.

  INSTALACIÓN:
    1) EggHunterHub_UI.lua -> carpeta workspace del ejecutor (el diseño)
    2) EggHunterHub.lua  -> carpetas autoexec y workspace
    3) Sube este mismo archivo a GitHub (C.SCRIPT_URL) para que los saltos usen la versión nueva.

  NOVEDADES v7.59 (pedido de Daniel: nada de avisos sin tiempo de llegar y todos listos al reiniciar; va con el mismo Worker):
    · Los avisos se cierran cuando faltan 50 s (antes 42): contando lo que tarda el envío, ya no salen tarjetas nuevas con menos de 40.
      La búsqueda termina antes en la misma medida, así nadie salta para encontrar algo que ya no se puede avisar.
    · El último salto deja 12 s de margen (antes 5) y, si no alcanza, el bot se queda y avisa ahí mismo al reiniciar.
    · Una versión nueva ya no se arranca cerca del reinicio (solo del segundo 30 al 200), y el salto por «mucho rato aquí» tampoco cae
      ahí: los dos podían dejar al bot cargando justo cuando salen los huevos.

  NOVEDADES v7.58 (pedido de Daniel; va con el mismo Worker):
    · Gráficos de Roblox siempre en manual y al mínimo. Se ponen solos al entrar a cada servidor y, si Roblox los regresa a automático,
      los vuelve a bajar en máximo 20 s (C.LOW_GRAPHICS). También repasa que el render siga apagado y el límite de FPS puesto.

  NOVEDADES v7.57 (pedido de Daniel; va con el Worker v13.50, con uno más viejo funciona igual que la v7.56):
    · El salto automático también se enciende y se apaga desde la pestaña Bots de la página. Cuenta como tocar el botón del bot: queda
      guardado y sigue así en el próximo servidor o si Roblox se cierra. Manda lo último que se haya tocado, el botón o la página.
    · Con el salto apagado el bot le pregunta al Worker cada 45 s, para que encenderlo no tarde.

  NOVEDADES v7.56 (que todos avisen a la vez al reiniciar; va con el mismo Worker):
    · Último salto: solo lo hace el bot que, por lo que tarda, llega antes del reinicio. El que no, se queda donde está y avisa a tiempo
      ahí. Medido en vivo con 270 bots: los lentos (45 a 60 s por salto) llegaban al otro servidor con el ciclo ya empezado.
    · El bot que llega recién empezado el ciclo avisa desde el segundo 5 (antes esperaba al 8).
    · Lo que tarda en saltar también se mide cuando el reinicio lo agarra en camino. Antes esos saltos, los más lentos, no contaban.

  NOVEDADES v7.55 (pedidos de Daniel; va con el mismo Worker):
    · Último salto de búsqueda: cada bot mide lo que tarda en llegar a otro servidor y leer sus huevos. Si por lo que tarda ya no
      alcanza a avisar antes del cierre (faltan 42 s), no lo intenta y pasa a prepararse para el reinicio. Los rápidos siguen
      buscando hasta el mismo segundo que antes (C.SEARCH_WINDOW).
    · Avisa y salta desde 10 huevos nuevos (antes más de 10), y ya no se queda aunque sigan saliendo más.

  NOVEDADES v7.54 (pedido de Daniel; va con el mismo Worker):
    · Ya no espera a ver 100 huevos: los jugadores se los llevan y muchos servidores nunca llegan. Con más de 10 huevos nuevos a la
      vista avisa lo que haya y salta (C.FULL_EGGS). Los que quedan del ciclo pasado no cuentan ni se avisan.

  NOVEDADES v7.53 (sin ninguna espera al reiniciar, pedido de Daniel; va con el mismo Worker e incluye la v7.52):
    · En cuanto un escaneo trae los 100 huevos nuevos, avisa y salta, aunque sea el segundo 1. Ya no espera los 5 s desde que
      empiezan a salir, ni al segundo 5, ni a un segundo escaneo. Si faltan huevos sigue mirando cada 0.4 s hasta que estén todos.
    · Si un servidor nunca llega a 100, siguen los topes de antes (C.HATCH_SECONDS, C.FILL_WAIT_MAX y C.VERIFY_MAX).
    · Si el reloj del Worker va un poco atrás y todavía tiene cerrado el ciclo, el aviso y el contador se vuelven a mandar.

  NOVEDADES v7.52 (todos a la vez al reiniciar, pedido de Daniel; va con el mismo Worker):
    · Contador: el servidor se reporta en cuanto se ven sus huevos nuevos. Antes esperaba a verificar que ya estuvieran todos, unos
      5 s más, y cada bot terminaba a distinta hora. La verificación sigue igual para decidir si se va.
    · Avisos: un raro nuevo que ya salió igual en dos escaneos se manda sin otra espera ni otro escaneo (unos 1.5 s antes).

  NOVEDADES v7.51 (pedido de Daniel; va con el mismo Worker):
    · General Nutcracker ya no avisa nunca, como antes de la v7.50. Lo demás sigue igual.

  NOVEDADES v7.50 (pedido de Daniel; va con el mismo Worker v13.37):
    · General Nutcracker (Eternal de Nutcracker Kingdom, $300M/s) avisa siempre, aunque valga menos de $500M/s. Lo demás de esa
      zona sigue callado. Para agregar otra criatura: C.ALWAYS_NOTIFY_PETS.

  NOVEDADES v7.49 (con el Worker v13.37; incluye la v7.48):
    · Avisa el eclipse cósmico (Nebuloth Kraken) con la hora de fin del juego, y avisa también cuando ya no queda ninguno.

  NOVEDADES v7.48 (con el Worker v13.36; uno más viejo solo ignora los avisos nuevos):
    · Mutaciones que el juego manda con otro nombre (Alien = Abducted, Boss = Fractured, CandyCrystal = Candy, GreatBloom = Spirit Bloom,
      Monstrous = Parasite, Sakura = Bloom): antes no se reconocían y el huevo salía sin ese valor. Enchanted ×2.85 (antes 2.75).
    · Avisa cuando llega Santa. Las visitas van con el reloj del juego (a los :15 y :45, 5 min) y el bot solo avisa si el propio juego
      confirma en ese servidor que Santa sigue viniendo a esa hora. Si lo quitan o le cambian la hora, deja de avisar.
    · Avisa cuando se abre el castillo de Krampus en un servidor, con el tiempo que queda para entrar.

  NOVEDADES v7.47 (mismos valores que la calculadora de la página; comprobados con la ventana de vender huevos del juego):
    · Silver ×1.2 (antes 1.25), Golden ×2.5 (antes 2) y Rainbow ×3.5 (antes 2.5): los huevos mutados salían con otro valor.
    · Están todas las mutaciones, también Jolly (×4). Con varias se suman, como en el juego: 1 + (cada una − 1).

  NOVEDADES v7.46 (rareza nueva; va con el Worker v13.35 y con el precios.lua del 25 de diciembre de 2026):
    · Rareza Admin (Brockkodile, $1T/s): se avisa salga en la zona que salga, también en las que están calladas.

  NOVEDADES v7.45 (saltos más rápidos; medido con 230 bots simulados contra el Worker v13.34):
    · Con un raro el bot tardaba 4.4 s en irse después de verlo: cada escaneo en curso le aplazaba el salto otro segundo, aunque el
      aviso ya estuviera entregado. Ahora solo espera a que el aviso salga: 1 s.
    · Al llegar escanea en cuanto el juego está listo, y decide cada 0.25 s mientras busca (antes 0.5).
    · Un aviso sin respuesta se reintenta a los 6 s (antes 12).
    · El registro (EggHunterHub_boot.log) agrega líneas en vez de volver a escribir el archivo entero, y ya no anota como «NO avisé»
      los raros que sí avisó.
    · Si autoexec y workspace tienen la misma versión, el script se carga una sola vez.
    · Varias cuentas en un aparato: los precios nuevos se aplican en todas, no solo en la que los bajó.

  NOVEDADES v7.44 (mariposas falsas, reporte de Daniel):
    · Solo se avisan las mariposas si el propio juego dice que el evento está activo en este servidor (Event_ButterflyBloom) y
      no se ha acabado (ButterflyBloomEndsAt). Antes bastaba con que algo las nombrara, aunque fuera un horario o una lista.
    · La cuenta regresiva usa la hora de fin del juego. Al entrar con las mariposas ya fuera, antes se ponían 5 min de más.

  NOVEDADES v7.43 (un salto de búsqueda más, pedido de Daniel; va con el Worker v13.20):
    · El último salto de búsqueda sale en el segundo 232 (antes 212) y lo que encuentre se avisa y se cuenta hasta que faltan
      unos 40 s. Después, el último salto de siempre: sin avisar ni sumar nada, a esperar el reinicio.

  NOVEDADES v7.42 (salto siempre encendido, pedido de Daniel):
    · El salto automático viene encendido. Los bots que lo tenían apagado lo encienden solos al tomar esta versión.
    · Un error, un archivo de estado dañado o una cuenta nueva ya no lo dejan apagado. Solo se apaga con el botón, y así se
      queda en los saltos y reinicios siguientes hasta que se vuelva a encender con el botón.

  NOVEDADES v7.41:
    · El último salto (el que deja libre el servidor avisado) nunca sube el contador: ese servidor no se reporta como escaneado
      y el bot no late desde ahí hasta que el Worker ya cerró el ciclo. Al reiniciar los huevos cuenta y avisa como siempre.

  NOVEDADES v7.40 (nada nuevo en el último minuto, pedido de Daniel):
    · El último salto de búsqueda sale en el segundo 212 (antes 235). Entre un salto y el siguiente pasan unos 24 s: los que salían
      en el 235 escaneaban y reportaban ya dentro del último minuto.
    · Los avisos se cierran 63 s antes del reinicio (antes 60): así la tarjeta ya se ve antes de que empiece el último minuto.

  NOVEDADES v7.39 (para 230 bots a la vez, con el Worker v13.16):
    · Contador: cada servidor se le reporta al Worker en cuanto se escanea, tenga raros o no (H.markDone). Si el reporte falla
      viaja con el bot y sale con la siguiente petición. Antes el Worker se enteraba hasta el salto siguiente, o nunca.
    · Roblox da 3 listas de servidores por minuto a cada conexión: cuando al Worker no le alcanzan, un bot le trae una (H.helpList).
    · Si hay que saltar con un aviso sin entregar, se lleva escrito y se manda al llegar al otro servidor (H.fillOutbox).
    · Ningún salto a un servidor sin reservar: también el respaldo local pide su reserva (H.claimOne).
    · Al Worker sí le llega qué vio el bot al reiniciar: antes ese dato se perdía al cambiar de servidor.
    · Los bots piden su siguiente servidor repartidos en 8 s antes del reinicio, no todos en el mismo instante.
    · Los que tienen el salto apagado también se actualizan solos (revisan cada 10 min).
    · Decide y salta unos 2 s antes en cada servidor. Los avisos cortos (robos, eventos, servidor lleno) se reintentan.

  NOVEDADES v7.38 (que un aviso fallido no se pierda):
    · Si el Worker no respondía en los 3 intentos, el bot daba el raro por perdido y saltaba. Ahora vuelve a intentarlo a los
      3 s antes de saltar. El tope de espera es el mismo de siempre (C.NOTIFY_HOP_GRACE, 10 s).
    · Mariposas: se lee completa la lista de eventos que corren (antes se tiraba la segunda parte de la respuesta).

  NOVEDADES v7.37 (noche + 5 segundos, dato de Daniel):
    · En el cambio hay unos 8 s de noche (sin huevos) y luego los nuevos terminan de salir en unos 5 s. El bot detecta cuándo
      empiezan a salir los nuevos y no se va hasta 5 s después (C.HATCH_SECONDS). Si le faltan huevos, espera al segundo 13.
    · Los raros nuevos se avisan en cuanto aparecen, sin esperar a los demás.
    · Al Worker le cuenta solo el primer escaneo del ciclo (antes lo pisaba el de cada servidor siguiente).

  NOVEDADES v7.36 (verificar rápido y saltar, pedido de Daniel):
    · Al reiniciar escanea cada 0.6 s y, en cuanto ve que ya están todos los huevos nuevos, decide. Ya no espera al
      segundo 6: si no hay raros salta a los 2-4 s. Tope: 10 s (antes 18), salvo que todavía estén entrando huevos.
    · Los avisos salen desde el segundo 5 (antes 6 y con otra espera de 1.2 s) y el salto sale 1-2 s después.
    · Sin servidores libres vuelve a preguntar a los 6 s (antes 10).

  PRECIOS EN CALIENTE (v6.2): sube precios.lua a GitHub y en máximo ~15 min (C.PRICE_CHECK_SECONDS) todos los bots
  lo aplican sin reiniciar ni esperar a saltar de servidor.
]]

-- OJO: este número tiene que ser EL MISMO que C.VERSION de más abajo. Si cambias uno, cambia el otro
-- (si no coinciden, el arranque lo avisa en la consola y en EggHunterHub_boot.log).
local SELF_VERSION = "7.59"

-- Lee el número de versión ("7.2" -> 7002).
-- El texto que se busca se arma en dos trozos A PROPÓSITO: si apareciera entero aquí arriba, el buscador
-- de versiones lo encontraría ANTES que la declaración de verdad y leería basura (rompería la actualización).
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

-- LANZADOR: el autoexec nunca se queda viejo. Si ya hay una copia local en workspace
-- (EggHunterHub.lua, la que se actualiza sola desde GitHub) se corre esa y esta copia se retira.
-- Si no hay copia local (primera vez) o está dañada, sigue con este mismo archivo.
-- Cuando el script lo arranca el código encolado (queue_on_teleport), este paso se salta (_G.EggHunterLocalRun).
if not _G.EggHunterLocalRun
	and type(isfile) == "function" and type(readfile) == "function" and type(loadstring) == "function" then
	local okL, fnL = pcall(function()
		if not isfile("EggHunterHub.lua") then return nil end
		local srcL = readfile("EggHunterHub.lua")
		if type(srcL) ~= "string" or #srcL < 5000 then return nil end
		-- v7.2: solo se le cede el paso a la copia de workspace si es MÁS NUEVA que esta.
		-- Antes se le cedía siempre: poner el archivo nuevo en autoexec no servía de nada mientras en
		-- workspace quedara el viejo (arrancaba el viejo y parecía que el cambio no se había aplicado).
		-- v7.45: si es la misma versión corre esta, que ya está cargada.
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

-- Registro de arranque: consola (F9) + archivo workspace/EggHunterHub_boot.log
-- v7.45: solo la primera vez en cada servidor se lee el archivo para recortarlo; después se agregan líneas al final.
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

-- v7.33: las líneas se juntan y se escriben de una sola vez (1 s después). Antes cada línea leía y volvía a
-- escribir el archivo entero, y al llegar a un servidor salían muchas seguidas justo durante el escaneo.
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

-- Limpia un arranque que falló a medias (lo llena __main al tomar el control)
local bootCleanup

local function __main()

local H = {}   -- ayudas (una sola variable local para no pasar el límite de 200 del bloque)

-- Espera a que el juego cargue (importante cuando corre desde autoexec)
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
	task.wait(0.2)
	LocalPlayer = Players.LocalPlayer
end

-- Evita doble arranque (autoexec + queue_on_teleport casi a la vez)
do
	local prev = _G.EggHunterBootAt
	if type(prev) == "number" and os.clock() - prev >= 0 and os.clock() - prev < 8 then
		-- Otra copia (autoexec / queue_on_teleport) está arrancando: espero a ver si le sale bien.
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

-- Si el arranque falla, libera la guardia para que otra copia (o un reintento) pueda arrancar
local function abortBoot(reason)
	_G.EggHunterBootAt = nil
	__log("No arranca: " .. tostring(reason))
end

-- En autoexec temprano PlayerGui puede no existir todavía
pcall(function() LocalPlayer:WaitForChild("PlayerGui", 30) end)

-- Identidad estable del bot
local BOT_ID = tostring(LocalPlayer.UserId)
local canFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
local ARRIVED_AT = os.clock() -- momento en que este script arrancó en este servidor

local httpRequest = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
local queueOnTeleport = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)

-- Semilla única por instancia para que varios bots no elijan el mismo servidor
pcall(function()
	local seed = math.floor(tick() * 100000) % 2147483647
	if game.JobId and #game.JobId >= 1 then
		seed = seed + game.JobId:byte(1) * 7919
	end
	seed = seed + (LocalPlayer.UserId % 100003)
	math.randomseed(seed)
end)

--==================================================
-- CONFIG
--==================================================
local C = {}
C.BASE_URL = "https://raw.githubusercontent.com/X-Force-Egg/EggScaner/main/"
C.UI_FILE = "EggHunterHub_UI.lua"
C.AUTO_REFRESH_SECONDS = 4
C.FAST_RETRY_SECONDS = 0.6     -- v7.45: 0.8 -> 0.6 · v7.39: 1.5 -> 0.8 · el juego recién cargado aún no contesta: se insiste antes

-- Arranque / robustez
C.PLACE_ID = 0                 -- 0 = aprende solo el PlaceId del juego de huevos; o pon el número exacto
C.QUEUE_ON_BOOT = true         -- se encola para el siguiente teleport apenas arranca
C.HTTP_TIMEOUT = 12            -- tiempo límite de cualquier petición HTTP
C.NOTIFY_TIMEOUT = 6           -- v7.45: el de los avisos. El Worker contesta en menos de 1 s: si no, se reintenta (él ignora los repetidos)
C.HOP_STUCK_SECONDS = 45       -- si buscar servidor tarda más que esto, se reinicia el salto
C.STUCK_HOP_SECONDS = 75       -- sin ningún escaneo bueno en este tiempo = salta de servidor
C.SAVE_DEBOUNCE = 0.7          -- agrupa escrituras del archivo de estado
C.PRICE_CHECK_SECONDS = 900    -- cada cuánto revisa GitHub si hay un precios.lua nuevo (se aplica al instante, sin saltar)
C.KEY_FILE = "EggHunterHub_key.txt"
C.VERSION_FILE = "version.txt" -- v7.5: archivo diminuto en GitHub con solo el número (ej. 7.5). Se mira primero
                               -- y el script entero (99 KB) solo se baja si de verdad hay algo nuevo.
                               -- Si no existe o está raro, se hace como antes: bajar y comparar.
C.UPDATE_CHECK_SECONDS = 600   -- v7.39: 120 -> 600 (230 bots por la misma conexión: GitHub también limita) · v7.33: 0 -> 120. Con 0 cada bot preguntaba a GitHub en cada salto. GitHub guarda
                               -- sus archivos unos 5 min, así que preguntar tan seguido no la traía antes.
                               -- 0 = revisar en cada salto, como de la v7.2 a la v7.32.
C.UI_CHECK_SECONDS = 900       -- v7.33: el diseño casi nunca cambia: se revisa cada 15 min, no en cada salto

-- Bajo consumo (recomendado para bots 24/7). La UI del hub sigue visible.
C.LOW_POWER_MODE = true        -- apaga el render 3D (pantalla del juego en negro); pon false si quieres verlo
C.FPS_CAP = 20                 -- límite de FPS en bajo consumo (si tu ejecutor tiene setfpscap)
C.LOW_GRAPHICS = true          -- v7.58: calidad gráfica en manual y nivel 1; pon false para no tocar los gráficos de Roblox
C.GRAPHICS_CHECK_SECONDS = 20  -- v7.58: cada cuánto revisa que no hayan vuelto a automático

-- Frescura / disponibilidad
C.AVAILABLE_STATES = { Slot = true, Dropped = true }
C.NOTIFY_CARRIED = true   -- v7.30: true = los que lo llevan SI se avisan (state "Carried", el Worker v11.33+ lo muestra en la tarjeta). Claimed (ya en su base) NUNCA se avisa
C.UNAVAILABLE_STATES = { Claimed = true }   -- v7.27: "Claimed" (visto en el juego) = alguien ya lo reclamo: no se avisa
C.NOTIFY_UNKNOWN_STATE = true
C.STALE_CLEAR_SECONDS = 12
C.ARRIVED_NEW_AFTER = 5        -- v7.56: el que llega ya empezado el ciclo toma como nuevos los huevos que ve desde este segundo (antes 8)
C.REVALIDATE_UNTIL = 8         -- v7.13: 10 -> 8 (los avisos abren en el segundo 6: la ventana de
                               -- revalidado baja de 4 s a 2 s). v7.7: 45 -> 10. Todos salen de golpe al reinicio, así que pasados
                               -- 10 s del ciclo ya no hay nada que revalidar: se manda lo que se acaba de ver,
                               -- sin esperar 1.2 s ni repetir el escaneo. Como los avisos no se abren hasta el
                               -- segundo 6, en la práctica solo se revalida entre el 6 y el 10.
                               -- Ponlo en 300 si alguna vez quieres volver a revalidar siempre.
C.REVALIDATE_SETTLE = 1.2
C.REVALIDATE_TIMEOUT = 6
C.NOTIFY_MIN_REMAINING = 50    -- v7.59: 42 -> 50 (pedido de Daniel) · v7.43: 63 -> 42. Con menos que esto para la renovación NO se avisa nada.
                               -- El Worker cierra a los 38 s (CIERRE_MS): lo de más es para que el aviso llegue con 40 s o más por delante.
C.CLOSE_REMAINING = 38         -- v7.43: igual que CIERRE_MS del Worker: desde aquí ya no cuenta servidores
C.NOTIFY_RENEW_SETTLE = 5   -- v7.36: 6 -> 5. No bajarlo de 5: el Worker toma como repetido lo que llegue antes del segundo 4
C.FULL_EGGS = 10   -- v7.55: 11 -> 10 · v7.54: 100 -> 11 (pedido de Daniel). Con estos huevos nuevos a la vista avisa y salta
C.VERIFY_SCAN_SECONDS = 0.4   -- v7.53: 0.6 -> 0.4 · v7.36: 1 -> 0.6 · v7.35: ritmo de escaneo mientras verifica que ya cargaron los huevos nuevos
C.HATCH_SECONDS = 5   -- v7.37: lo que tardan en terminar de salir los huevos desde que aparecen los primeros nuevos
C.VERIFY_MAX = 18   -- v7.36: tope absoluto de la verificación
C.SEND_TRIES = 3               -- v7.35: intentos por aviso si el Worker está saturado o no responde
C.SEND_RETRY_BLOCK = 3         -- v7.38: 10 -> 3 (tiene que caber en NOTIFY_HOP_GRACE) · v7.35: si aun así falla, espera esto antes de volver a avisar
-- (v7.33) ÚLTIMO SALTO (pedido de Daniel). El bot deja de buscar en el segundo C.SEARCH_WINDOW (232, o sea 68 s
-- antes del reinicio). Si se quedaba en un servidor que ACABABA DE AVISAR, le ocupaba un lugar al jugador que
-- llegaba por el aviso. Ahora, si avisó algo en su servidor, hace un último salto a otro y se queda ahí callado:
-- no avisa nada de lo que vea. Cuando renuevan los huevos avisa lo nuevo y sigue saltando como siempre.
C.LAST_HOP = true              -- false = quedarse donde esté, como antes
C.LAST_HOP_MIN_REMAINING = 30  -- el último salto se intenta hasta que falten estos segundos para el reinicio
C.LAST_HOP_ALONE_REMAINING = 40 -- si está solo, espera hasta aquí: al irse el último, Roblox cierra el servidor y
                               -- el link del aviso deja de servir
C.LAST_HOP_MARGIN = 12           -- v7.59: 5 -> 12 · v7.56: además de lo que tarda este bot en saltar (H.hopTime), para llegar antes del reinicio
C.LAST_HOP_ABORT = 12          -- si buscar servidor tardó tanto que falta menos que esto, ya no salta
C.LAST_HOP_ALWAYS = false      -- true = último salto SIEMPRE, también cuando en su servidor no avisó nada
C.DROPPED_PRIORITY_BOOST = 2
C.NOTIFY_HOP_GRACE = 10        -- v7.33: 6 -> 10 · lo máximo que espera a que salga el aviso antes de saltar

-- Espera a que el servidor se llene tras una renovación
C.EXPECTED_EGGS = 70
C.FILL_RATIO = 0.85
C.FILL_WAIT_MAX = 13   -- v7.37: 10 -> 13 (8 s de noche + 5 s que tardan en salir) · v7.36: 18 -> 10 · v7.13: 30 -> 18 · debe ser bastante menor que SEARCH_WINDOW
C.FILL_STABLE_SECONDS = 4  -- v7.13: 8 -> 4 · gracia tras la renovacion ANTES de dar por llena la sala

-- Salto de servidor (Optimizado Multi-Bot)
C.SCRIPT_URL = "https://raw.githubusercontent.com/X-Force-Egg/EggScaner/main/EggHunterHub.lua"
C.HOP_DELAY_SECONDS = 0.3 -- v7.45: 1 -> 0.3 (el salto ya espera a que el aviso esté entregado) · v7.36: 2 -> 1 · v7.6: 4 -> 2 (el aviso ya sale al momento, no hay que esperarle)
C.HOP_JITTER = 0.5 -- v7.45: 1 -> 0.5 · v7.36: 1.5 -> 1
C.SCAN_TIMEOUT = 25
-- (v7.13) PRIORIDAD 1-3 JUGADORES. Antes era 2-5 preferido y hasta 7 aceptado.
-- Menos gente = menos competencia por los huevos raros y menos carga del servidor al escanear.
-- (v7.21) VUELVE A 1-3 JUGADORES (pedido de Daniel): con 2-3 fallaba mucho. Mismo conteo: personas que ya
-- hay ANTES de entrar el bot. Primero se prueban los de 1-2 y luego los de 3.
-- (v7.19) SOLO 2-3 JUGADORES (pedido de Daniel): los de 1 daban problemas. Los numeros son los jugadores que
-- ya hay ANTES de entrar el bot (como los da la lista de Roblox): en el radar se ven como 3-4, porque cuenta al bot.
C.MIN_PLAYERS = 1              -- v7.21: 2 -> 1 · v7.19: 1 -> 2 · mínimo real: nunca se salta a un servidor con menos jugadores que esto (0 = vacío/muriendo)
C.PREFER_MIN_PLAYERS = 1       -- v7.21: 2 -> 1 · v7.19: 1 -> 2 · primero se intentan servidores con al menos tantos jugadores
C.MAX_PLAYERS_PREF = 3         -- v7.13: 5 -> 3 · la banda buena es 1-3 (es lo que de verdad manda: los
                               -- NIVELES de pickServer prueban primero 1-2, luego 1-3, y solo despues el resto)
C.MAX_PLAYERS_HARD = 3         -- v7.21: sigue en 3 (rango 1-3) · v7.19: 7 -> 3 · solo 2-3, sin servidores mas llenos de respaldo. Si no quedan
                               -- libres, el bot espera (C.WAIT_WHEN_ALL_TAKEN) en vez de meterse en uno ocupado.
                               -- Si espera demasiado, sube esto a 4 o 5 (solo se usan cuando no hay de 2-3).
                               -- Nota vieja: v7.15: vuelve a 7. En la v7.13 lo baje a 4 y fue un error mio: el tope duro
                               -- no "prioriza", RECORTA la lista entera. Con decenas de bots pidiendo a la vez,
                               -- el monton de candidatos se quedaba en nada, varios bots elegian el mismo
                               -- servidor chico y el segundo en llegar se comia un "Error 772: servidor lleno".
                               -- La prioridad 1-3 la dan MAX_PLAYERS_PREF y los niveles; esto solo es el limite
                               -- de lo que se acepta cuando no queda nada mejor.
C.HOP_PAGES = 2
C.LIST_MAX_AGE = 20            -- (v7.14) se cuenta desde que ROBLOX dio la lista, no desde que me llego
C.CACHE_SECONDS = 30            -- una lista vieja trae servidores ya muertos
C.PICK_FAILS_BEFORE_RANDOM = 5
C.MIN_FREE_SLOTS = 2           -- v7.15: 1 -> 2 · un hueco solo se lo puede llevar otro bot (o un jugador) en
                               -- el segundo que tardo en teletransportarme: con 2 de margen gano casi siempre
C.VISITED_TTL = 1800
C.VISITED_MAX = 150            -- v7.13: tope de servidores recordados. El estado se graba como JSON en cada
                               -- salto; sin tope la lista crecia a cientos y cada guardado costaba cada vez mas.
C.HOP_RETRY_SECONDS = 6
C.MIN_TELEPORT_GAP = 8
-- (v7.14) ARREGLO GORDO: MIN_TELEPORT_GAP tambien frenaba los REINTENTOS. Si el servidor elegido ya no
-- existia (GameNotFound / GameEnded / GameFull), el manejador decia "reintento en 1s"... y hopServer
-- se comia 7 s mas del hueco anti-Flooded, porque lastTeleportAt se marca ANTES de teletransportar.
-- Un teleport que nunca llego a empezar casi no cuenta para el "Flooded", asi que basta un hueco corto.
C.FAILED_TELEPORT_GAP = 2.5    -- hueco minimo cuando el teleport anterior FALLO (0 = sin hueco)
C.TELEPORT_WAIT = 45
C.BAD_SERVER_TTL = 900
-- (v7.14) Un "GameFull" o "GameEnded" es de ESE momento, no para siempre. Castigarlo 15 min vaciaba
-- la lista buena (mas aun ahora que la banda es 1-4 jugadores) y obligaba a saltos al azar.
C.BAD_SOFT_TTL = 120           -- v7.17: SUELO del castigo para fallos pasajeros (lleno, cerrandose, no
                               -- encontrado). Lo normal es que dure hasta la renovacion: ver H.softBadTtl().
-- (v7.16, Worker v11.23) Avisar al Worker de un servidor que fallo: lo esconde de TODOS los bots un rato
-- y suelta su reserva. Asi el "error 772" lo paga uno solo y no los cincuenta en fila.
C.REPORT_DEAD = true
C.RELEASE_STALE_PICKS = true   -- devolver al Worker las reservas que se me pasaron de viejas
C.HOP_MODE = "list"
C.FAILS_BEFORE_RANDOM = 3
C.SAVE_FILE = "EggHunterHub_state_" .. BOT_ID .. ".json"       -- un archivo por cuenta
C.MAX_STAY_SECONDS = 480       -- red de seguridad: nunca más de esto en el mismo servidor (el Worker lo da por atascado a los 10 min: el bot se arregla solo antes)
C.CALIBRATION_MAX_STAY = 420   -- calibrando: máximo en un servidor; luego sigue en otro (las muestras se guardan)

-- Salto cuando NO hay raro (true = sigue buscando en otros servidores durante la ventana)
C.HOP_WHEN_DRY = true
C.DRY_HOP_DELAY = 0.3          -- v7.39: 1 -> 0.3 · v7.6: 2 -> 1 ·
C.DRY_HOP_JITTER = 0.5         -- v7.39: 0.8 -> 0.5 · variación al azar del salto sin raro
C.DRY_SCANS_NEEDED = 2
C.DRY_SCANS_FULL = 1           -- con más de 10 huevos (C.FULL_EGGS) basta 1 escaneo sin raro
C.MIN_HOP_INTERVAL = 10        -- piso anti-"Flooded": segundos mínimos entre un salto normal y el siguiente
C.RARE_SCANS_NEEDED = 2
C.RARE_SCANS_FULL = 1          -- v7.33: con el servidor lleno basta 1 escaneo con raro (el aviso ya salió con ese)
C.DRY_MIN_EGGS = 10
C.DRY_LOAD_GRACE = 8           -- v7.5: 12 -> 8. Es la espera antes de dar por vacío un servidor que no carga
                               -- huevos; bajarla hace que se salga antes de los servidores muertos.
C.ARRIVAL_FAST_SCANS = 4
C.ARRIVAL_SCAN_DELAY = 1       -- v7.39: 1.5 -> 1 · v7.13: 2 -> 1.5 · se decide antes si la sala sirve o no

-- Worker compartido
C.VERSION = "7.59"
C.WORKER_SERVERS = true        -- la lista de servidores la pide el Worker una sola vez para todos los bots
C.WORKER_FALLBACK = true       -- si el Worker no puede darla, preguntar a Roblox directamente
-- (v6.3, Worker v11.3) El Worker elige y RESERVA servidores para mí hasta el fin del ciclo: ningún otro bot
-- revisa el mismo servidor. Uso una elección ahora y guardo la otra para el siguiente salto (1 consulta cada 2 saltos).
C.WORKER_PICK = 1              -- v7.23: 2 -> 1 · una elección fresca en cada salto (la guardada para el salto
                               -- siguiente ya traía un conteo viejo y era la que más "servidor lleno" daba).
                               -- 0 = elegir siempre aquí, como antes
C.PICK_MAX_AGE = 45            -- v7.20: 35 -> 45 (la reserva pedida antes de la renovacion se usa ~25-40 s despues) · v7.18: 60 -> 35 · una elección guardada más vieja que esto ya no se usa (el servidor
                               -- pudo llenarse: su número de jugadores ya venía de una lista de hasta 20 s)
-- (v7.18) CADA SALTO CON RESERVA. Antes, mientras la lista local estaba fresca (20 s), el bot elegía solo de su
-- copia SIN reservar: otro bot podía recibir ese mismo servidor y llegaban dos (más gente y "error 772").
-- Ahora, si no me queda una elección reservada, le pido otra al Worker (no le cuesta consulta a Roblox).
C.WORKER_EVERY_HOP = true
C.WORKER_MIN_GAP = 1.5         -- v7.39: 3 -> 1.5 · segundos mínimos entre dos de esas consultas extra
-- (v7.18) Si el Worker ya no tiene NINGÚN servidor libre (todos reservados por otros bots este ciclo), antes
-- el bot saltaba igual a uno ya reservado: servidor ya revisado, con otro bot dentro, más lleno y con
-- "error 772". Ahora se queda quieto y vuelve a preguntar en unos segundos (las listas nuevas traen libres).
C.WAIT_WHEN_ALL_TAKEN = true
C.ALL_TAKEN_WAIT = 6   -- v7.36: 10 -> 6 · segundos entre preguntas mientras no hay libres
C.ALL_TAKEN_MAX_WAITS = 30     -- v7.33: 12 -> 30 · tope de esperas (~un ciclo). Con 12, si ya estaba todo revisado, el
                               -- bot acababa saltando a un servidor donde ya había otro bot.
-- (v7.18) Al descansar el bot se queda en su servidor y lo vuelve a revisar cuando renuevan los huevos.
-- Antes ese servidor salía en la lista como "1-2 jugadores" (el bot cuenta) y el Worker mandaba ahí a otro
-- bot. Ahora el bot lo reserva para el ciclo que viene justo antes de la renovación.
C.CLAIM_HERE_ON_REST = true
C.HEARTBEAT = true             -- avisar al Worker "sigo vivo" (panel de bots + alertas)
C.HEARTBEAT_SECONDS = 150      -- el Worker puede cambiarlo; esto es solo el valor inicial (v6.8: 60 -> 150, el Worker da por caído a los 10 min)

-- Latido LOCAL (v6.0): deja un archivo en la carpeta de Delta que la app "Auto Reconectar" lee.
-- Roblox no puede hablar con la app por 127.0.0.1 (ConnectFail), así que se usa un archivo:
-- no usa internet ni gasta peticiones del Worker.
C.LOCAL_BRIDGE = true
C.BEAT_FILE = "EggHunterHub_beat.json" -- debe ser el mismo nombre que LocalBridge.BEAT_FILE en la app
C.BEAT_FILE_BOT = "EggHunterHub_beat_" .. BOT_ID .. ".json"  -- v7.34: uno por cuenta (dos Roblox a la vez)
C.LOCAL_BEAT_SECONDS = 20
-- Fase B (v6.1): la app escribe EggHunterHub_app.json. Mientras diga relay = true, traiga MI botId
-- y sea reciente, la app le reporta mi estado al Worker y yo NO gasto latidos.
-- Si el aviso falta, es de otro bot o se pone viejo (app detenida, sin internet), vuelvo a latir solo.
C.APP_FILE = "EggHunterHub_app.json"   -- debe ser el mismo nombre que LocalBridge.APP_FILE en la app
C.APP_FILE_BOT = "EggHunterHub_app_" .. BOT_ID .. ".json"   -- v7.34: aviso solo para esta cuenta
C.APP_FRESH_SECONDS = 150              -- la app lo reescribe cada ~45 s; más viejo que esto = no cuenta
C.APP_CHECK_SECONDS = 20               -- mientras la app reporta por mí, reviso el aviso cada tanto
C.TRUST_APP = true                     -- false = ignorar a la app y latir siempre al Worker (como v6.0)

-- Descanso ligero: cuando ya no hay nada que buscar hasta la próxima renovación
C.TICK_SECONDS = 0.5           -- v7.33: 1 -> 0.5 · cada cuánto decide si salta (reacciona antes)
C.TICK_FAST = 0.25             -- v7.45: lo mismo, mientras busca (al descansar o quieto no hace falta)
C.REST_SCAN_SECONDS = 20       -- v7.33: 12 -> 20 · escaneo más lento mientras descansa
C.REST_WAKE_BEFORE = 20        -- vuelve al ritmo normal estos segundos antes de la renovación
C.REST_UI_STEP = 5             -- el contador del descanso se actualiza cada tantos segundos
C.REST_PREFETCH_BEFORE = 15    -- pide su próximo servidor estos segundos antes del reinicio
C.REST_CLAIM_BEFORE = 26       -- v7.45: antes del reinicio aparta su propio servidor a estos segundos, más el mismo reparto de 0 a 8 s
C.REST_PREFETCH_SPREAD = 8     -- v7.39: …más de 0 a 8 s según el bot, para no pedir todos en el mismo instante (15 + 8 < 25)
C.UPDATE_FROM, C.UPDATE_TO = 30, 200   -- v7.59: entre qué segundos del ciclo se puede arrancar una versión nueva
C.MAX_STAY_EXTRA = 90          -- v7.59: lo más que se aplaza el salto de C.MAX_STAY_SECONDS por estar cerca el reinicio
C.UPDATE_LOOP_SECONDS = 600    -- v7.39: el que no salta también revisa si hay versión nueva
C.HEARTBEAT_REST_SECONDS = 180 -- latido más espaciado mientras descansa (v6.8: 90 -> 180)

C.PICK_BATCH = 25        -- cuántos candidatos se arman al elegir servidor
C.HOLD_IF_ALONE = true

-- Ciclo
C.CYCLE_MODE = "reloj"   -- horario fijo del juego: renueva cada 5 min en punto (ej. 7:20, 7:25...). Sin calibrar. ("auto" = calibrar solo)
C.CYCLE_SECONDS = 300
-- SEGUNDO (dentro de los 300 s) EN QUE SALEN DE VERDAD LOS HUEVOS NUEVOS.
-- DEBE QUEDARSE EN 0: el juego renueva cada 5 minutos EN PUNTO (:00, :05, :10...). Confirmado por Daniel.
--
-- v7.8 lo puso en 185 por un error mio. Lei el texto "oleada anterior 190-247 s" del panel y creí que los huevos
-- salian 3 minutos tarde. Era al reves: el que estaba corrido ~2 minutos era el contador DE LA PAGINA, no el
-- juego. Si la pagina tiene el ciclo desplazado S segundos, una tarjeta que llega en el segundo t real se lee
-- como 300 + t - S; con 190-247 sale S = 116 s y una oleada real de t = 6 a 63 s, que es exactamente lo correcto.
-- v7.9 lo devuelve a 0. NO LO SUBAS mirando el texto "oleada" si el contador de la pagina no esta en +0.0 s.
C.CYCLE_OFFSET = 0
C.SEARCH_WINDOW = 232   -- v7.43: 212 -> 232 (un salto más: llega y avisa antes de que falten 40 s) · v7.40: 235 -> 212 (lo que tarda un salto cabe antes del último minuto) · v7.4: vuelve a 235. Subirlo a 265 fue un error mio: los bots seguian saltando y
                        -- avisaban criaturas que morian en 35 s. Con 235 dejan de buscar a los 3:55 y les
                        -- sobra tiempo para estar quietos y listos cuando el juego renueva los huevos.
C.QUICK_WINDOW = 232    -- v7.43: 212 -> 232 · v7.40: 235 -> 212 · v7.5: 60 -> 235 (igual que SEARCH_WINDOW). Antes, el bot que no veía un raro en el
                        -- primer minuto se quedaba PARADO los 4 minutos restantes. Los huevos no cambian hasta
                        -- la renovación, pero los OTROS servidores tienen huevos distintos: seguir saltando sí
                        -- encuentra. Si gastan mucha batería o salen errores de teleport, bájalo otra vez.
-- (v7.55) Lo que tarda ESTE bot en un salto: desde que manda el teleport hasta que lee los huevos del otro servidor
C.HOP_TIME_DEFAULT = 23   -- mientras no hay ninguno medido: con esto busca hasta C.SEARCH_WINDOW, como antes
C.HOP_TIME_MAX = 90       -- más que esto no fue un salto normal (Roblox se cerró o se reinició): no se apunta
C.HOP_TIME_KEEP = 5       -- cuántos saltos recuerda
C.HOP_TIME_MARGIN = 3     -- decidir, elegir servidor y mandar el aviso
C.CALIBRATION_TIMEOUT = 1500
C.MIN_NEW_FOR_SAMPLE = 10
C.CYCLE_RESET = false

-- Radar (Worker)
C.RELAY_URL = "https://egg-radar.danielgamas83.workers.dev"
C.RELAY_KEY = ""               -- NO la escribas aquí: este archivo se sube a GitHub. Va en EggHunterHub_key.txt (workspace)
C.NOTIFY_RARITIES = { Secret = true, Eternal = true, Divine = true, Admin = true }
C.ANY_AREA_RARITIES = { Admin = true }   -- (v7.46) estas avisan en cualquier zona, aunque esté en las listas de abajo
C.MIN_NOTIFY_VALUE = 500e6
C.ALWAYS_NOTIFY_PETS = {}   -- (v7.51) vacía; ejemplo: { ["Nombre"] = true } · (v7.50) avisan siempre: sin mínimo de valor y en cualquier zona

-- Zonas VIEJAS que NO avisan. Todo lo demás avisa: Cosmic, Cherry Blossom, Tundra, Alien
-- y cualquier zona nueva que agreguen.
-- (v6.4) Se compara PALABRA COMPLETA, no trozo de texto. Antes "snow" callaba también a
-- "Snowy Village": una zona nueva se quedaba muda sin que nadie se enterara. Ahora "Snow" se
-- bloquea y "Snowy Village" no. Puedes poner el nombre completo de una zona ("snowy peaks").
C.NO_NOTIFY_AREAS = { "forest", "lake", "desert", "jungle", "snow", "volcano", "abyss", "prehistoric", "storm" }
-- Excepciones: zonas que SIEMPRE avisan aunque su nombre lleve una palabra de la lista de arriba
-- (ej. "Enchanted Forest" lleva "forest", pero SÍ debe avisar). Aquí sí es por trozo de texto,
-- y SIN espacios: escribe "northpole", no "north pole".
C.ALWAYS_NOTIFY_AREAS = {
	"enchanted", "christmas", "xmas", "navidad", "santa", "holiday", "winterfest",
	"gingerbread", "candy", "candycane", "nutcracker", "krampus", "elf", "northpole", "reindeer",
}
-- (v6.8) SECRETOS: solo avisan los de estas zonas (por trozo de texto, SIN espacios).
-- (v7.12) Las zonas de Navidad YA NO avisan secretos (Eternal y Divine de Navidad siguen igual). Cualquier otra zona (Titan, Templo,
-- Cosmic, Cherry Blossom, zonas nuevas...) NO avisa secretos. Eternal y Divine siguen con las
-- reglas de arriba. Para agregar una zona, pon aquí una palabra de su nombre.
C.SECRET_AREAS = { "enchanted", "alien", "tundra", "christmas", "xmas", "navidad" }  -- v7.26: Christmas Village / Christmas Egg vuelven a avisar secretos
-- (v6.9) Zonas que NUNCA avisan nada, de ninguna rareza (por trozo de texto, SIN espacios).
-- "torment" atrapa "Storm Torment", "StormTorment", "Stormtorment_02", etc. Gana sobre todas las listas de arriba.
C.BLOCK_AREAS = { "torment", "stormlands" }   -- v7.10: Stormlands fuera; no sale nada de esa zona
-- (v7.11) Zonas donde los ETERNAL ya no avisan (por trozo de texto, SIN espacios). Las demas rarezas de
-- esas zonas siguen saliendo igual; para callar la zona entera usa C.BLOCK_AREAS.
-- "blossom" atrapa "Cherry Blossom", "CherryBlossom", "Blossom Garden"...
C.NO_ETERNAL_AREAS = { "cosmic", "blossom" }

-- (v7.26) NAVIDAD 2026. Nutcracker Kingdom y Candycane Forest (las 2 primeras zonas): sus SECRET y ETERNAL NO avisan.
-- Va por zona (trozo de texto, sin espacios) Y por nombre de mascota, asi funciona aunque no sepamos el AreaId exacto.
C.IGNORE_XMAS_AREAS = { "nutcrackerkingdom", "candycaneforest" }   -- AreaId exactos: "Nutcracker Kingdom" y "Candycane Forest"
C.IGNORE_XMAS_RARITIES = { Secret = true, Eternal = true }
C.IGNORE_XMAS_PETS = {
	["Nutcracker Conductor"] = true, ["General Nutcracker"] = true,   -- Nutcracker Kingdom
	["Canefang"] = true, ["Frosthorn Beast"] = true,                  -- Candycane Forest
}
-- Christmas Village / Christmas Egg: avisan TODO (Secret, Eternal, Divine), pase lo que pase con las listas de zonas.
C.FORCE_NOTIFY_PETS = {
	["Borealis Jellyfish"] = true, ["Pinecrest Turtle"] = true, ["Fractal Frost"] = true,   -- Christmas Village
	["Wicked Tinsel"] = true, ["Tree Spirit"] = true,                                       -- Christmas Egg
}
-- Krampus Castle (4a zona de Navidad): avisa TODO lo que cumpla rareza y valor, sin filtros de zona.
C.FORCE_NOTIFY_AREAS = { "krampuscastle" }   -- AreaId exacto: "Krampus Castle"

-- La clave puede vivir en un archivo local (así no queda escrita en el código de GitHub)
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

C.DEFAULT_PRICE = 10
C.SCALE_THRESHOLD = 5
C.SCALE_BIG_CONSTANT = 19.637875755794113
C.SCALE_SMALL_EXPONENT = 1.85
C.SCALE_BIG_EXPONENT = 1.2
-- (v7.48) Del catálogo del propio juego (25 dic 2026) y los mismos de pagina/js/calc-data.js: si cambia uno, cambia el otro.
-- Nombre que ven los jugadores, en minúsculas y solo letras (H.mutKey)
C.MUTATION_MULTIPLIERS = {
	silver = 1.2, golden = 2.5, rainbow = 3.5,
	jolly = 4, candy = 3, wanted = 2.9, fractured = 2.75, thunderous = 2.75, enchanted = 2.85,
	abducted = 2.5, darkmatter = 2.5, blacklisted = 2.5, copper = 2.5, aurora = 3.2, frostbite = 3, parasite = 3,
	maple = 2.9, arctic = 2.8, scrambled = 2.75, spectral = 2.75, nitro = 2.75, musical = 2.5, spiritbloom = 2.5, bloom = 1.25,
}
-- (v7.48) El juego manda estas mutaciones con un nombre interno distinto del que se ve: aquí se cambian por el que se ve
C.MUTATION_LABELS = {
	alien = "Abducted", boss = "Fractured", candycrystal = "Candy", darkmatter = "Dark Matter",
	greatbloom = "Spirit Bloom", monstrous = "Parasite", sakura = "Bloom",
}

-- Ajustes automáticos para móvil
local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
if IS_MOBILE then
	-- v7.6: más vivo que antes (4 / 1.5 / 1.5). Con el render 3D apagado el escaneo es una sola llamada al
	-- servidor, así que el teléfono lo aguanta. Si notas que se calientan, súbelos otra vez.
	C.AUTO_REFRESH_SECONDS = 4
	C.ARRIVAL_SCAN_DELAY = 1
end

--==================================================
-- UTILIDADES DE RED Y ARRANQUE
--==================================================

-- Ejecuta fn con tiempo límite. Devuelve: terminó(bool), ok(bool), resultado.
-- Seguro aunque fn falle al instante.
-- Úsalo solo dentro de hilos creados con task.spawn / task.delay.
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

-- Petición HTTP con tiempo límite. Devuelve la tabla de respuesta o nil.
local function safeRequest(opts, timeout)
	if type(httpRequest) ~= "function" then return nil end
	local done, ok, res = runWithTimeout(timeout or C.HTTP_TIMEOUT, function() return httpRequest(opts) end)
	if done and ok and type(res) == "table" then return res end
	return nil
end

-- game:HttpGet no tiene tiempo límite: una conexión colgada dejaba el arranque congelado para siempre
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

-- Número de versión que trae un script (C.VERSION = "4.6" -> 4006); 0 si no se puede leer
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

-- ¿toca revisar GitHub? Solo cada "every" segundos (por defecto, C.UPDATE_CHECK_SECONDS).
-- Si la revisión falla no se marca, así el siguiente salto vuelve a intentarlo.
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

-- Descarga de texto con reintentos
local function fetchText(url, tries)
	for i = 1, tries or 4 do
		local res = H.httpGet(url, C.HTTP_TIMEOUT)
		if res and #res > 20 then return res end
		task.wait(math.min(i, 3))
	end
	return nil
end

-- Carga un módulo (UI / precios): primero el caché local; si está dañado lo vuelve a bajar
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
			if res then return res end
		end
	end

	for attempt = 1, 4 do
		local src = fetchText(C.BASE_URL .. file, 1)
		if src then
			local res = tryRun(src)
			if res then
				if canFile then pcall(writefile, file, src) end
				return res
			end
		end
		task.wait(1.5 * attempt)
	end
	return nil
end

-- Cola el script para el próximo teletransporte (kick, reinicio, salto...). Idempotente.
-- Es lo que revive al bot en cada servidor nuevo, así que no puede rendirse: descarga con tiempo límite,
-- solo acepta un script que compile, cae al respaldo local y sigue reintentando varios minutos.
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

local GOOD = "EggHunterHub.good.lua" -- la última versión que llegó a arrancar bien

local function readFileFn(name)
	if not files then return nil end
	local okR, src = pcall(function() return isfile(name) and readfile(name) or nil end)
	if not okR then return nil end
	local fn = compile(src)
	if fn then return fn, src end
	return nil
end

-- Número de versión de un script (C.VERSION = "4.6" -> 4006); 0 si no se puede leer.
-- OJO: este texto pasa por string.format, así que aquí dentro no puede haber el símbolo de porcentaje.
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

-- Solo revisa GitHub cada UPD_EVERY segundos (así no hay una descarga y una compilación de más
-- justo cuando el bot está escaneando). Si la revisión falla no se marca, y el siguiente salto reintenta.
local function updateDue()
	if not files or UPD_EVERY <= 0 then return true end
	local okR, last = pcall(function() return isfile(UPD_FILE) and tonumber(readfile(UPD_FILE)) or 0 end)
	last = (okR and last) or 0
	local now = os.time()
	return last > now or now - last >= UPD_EVERY
end

-- Revisa GitHub sin frenar el arranque: si hay una versión igual o más nueva que compile, la guarda para el próximo salto
-- (una versión más vieja en GitHub nunca pisa a la local)
local function checkUpdate(current)
	if _G.EggHunterUpdChecked then return end
	_G.EggHunterUpdChecked = true
	if not updateDue() then return end
	task.spawn(function()
		-- Primero el archivito de versión: si no hay nada más nuevo, no se baja el script entero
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

-- Ya viene del código encolado: el lanzador del autoexec no vuelve a buscar la copia local
_G.EggHunterLocalRun = true

for attempt = 1, 20 do
	if _G.EggHunterInstance ~= nil then break end
	local fn, src, usedGood
	-- si la copia local ya falló un par de veces, alterna con la última que funcionó
	if attempt >= 3 and math.fmod(attempt, 2) == 1 then
		fn, src = readFileFn(GOOD)
		usedGood = fn ~= nil
	end
	if not fn then
		fn, src = readFileFn(CACHE)
		if fn then
			checkUpdate(src)
		else
			-- todavía no hay copia local (o está dañada): se descarga una vez y se guarda
			local net = httpGet(url, 12)
			fn = compile(net)
			src = net
			if fn and files then pcall(writefile, CACHE, net) end
		end
	end
	if fn then
		local ok, err = pcall(fn)
		if not ok then warn("[EggHunter] el arranque falló: " .. tostring(err)) end
		if _G.EggHunterWrongPlace then break end -- otro juego: no se reintenta
		task.wait(20)
		if _G.EggHunterInstance ~= nil then
			-- arrancó bien: esta versión pasa a ser la "última buena"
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

-- Lee el estado de esta cuenta. Si el JSON está dañado (corte al teletransportar) rescata lo básico
-- (solo "hopOff" apaga el salto automático: ver loadState).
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

-- No correr en otros juegos (si el autoexec está activo en todos): usa PLACE_ID o el PlaceId aprendido
do
	local savedPlace
	if canFile then
		pcall(function()
			local d = H.readState()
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
ensureQueued() -- solo en el juego de huevos

--==================================================
-- CARGA DEL DISEÑO
--==================================================
local buildUI
for round = 1, 6 do
	buildUI = loadModule(C.UI_FILE, "function")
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

-- Revisa si hay un diseño (UI) nuevo en GitHub, igual que con el script: cada C.UI_CHECK_SECONDS, en segundo plano.
-- Solo se guarda si compila y devuelve la función del diseño; se usa desde el próximo salto.
H.UI_GOOD = "EggHunterHub_UI.good.lua" -- el último diseño que se armó bien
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

-- Revisa si hay una versión nueva en GitHub (cada C.UPDATE_CHECK_SECONDS, en segundo plano). Si la hay, la guarda en
-- workspace para el próximo salto; este sigue con lo que ya está corriendo.
-- (v7.39) También cada C.UPDATE_LOOP_SECONDS mientras siga en el mismo servidor: el que tiene el salto apagado nunca
-- volvía a revisar y se quedaba con la versión vieja.
function H.checkUpdate()
		if not H.updateDue("EggHunterHub_upd.txt") then return end
		pcall(function()
			-- v7.5: primero el archivito de versión. Si GitHub no trae nada más nuevo, no se baja el script.
			if C.VERSION_FILE ~= "" then
				local vtxt = H.httpGet(C.BASE_URL .. C.VERSION_FILE, 8)
				if type(vtxt) == "string" then
					local limpio = vtxt:gsub("%s", "")
					if #limpio > 0 and #limpio <= 10 then
						local remoto = __verOfText(limpio)
						if remoto > 0 and remoto <= __verOfText(C.VERSION) then
							H.markChecked("EggHunterHub_upd.txt")
							return   -- al día: ni un byte de más
						end
					end
				end
			end
			local src = fetchText(C.SCRIPT_URL, 3)
			if not (src and #src > 5000 and type(loadstring) == "function" and loadstring(src)) then return end
			local old = isfile("EggHunterHub.lua") and readfile("EggHunterHub.lua") or nil
			-- solo reemplaza si GitHub trae la misma versión o una más nueva (nunca baja de versión)
			if src ~= old and H.verOf(src) >= H.verOf(old) then writefile("EggHunterHub.lua", src) end
			H.markChecked("EggHunterHub_upd.txt")

			-- v7.3: si GitHub trae una versión MÁS NUEVA que la que está corriendo, se arranca AL MOMENTO,
			-- sin esperar al siguiente salto. Así no hay que tocar la copia de autoexec nunca: basta con
			-- subir el archivo a GitHub. Solo una vez por servidor, y solo si es estrictamente más nueva.
			if not _G.EggHunterHotLoaded and __verNum(src) > __verOfText(C.VERSION) then
				local fn = loadstring(src)
				if fn then
					_G.EggHunterHotLoaded = true
				-- v7.59: cerca del reinicio se espera. Si salta antes, el siguiente servidor ya carga la nueva
				while H.phaseNow do
					local ph = H.phaseNow()
					if not ph or (ph >= C.UPDATE_FROM and ph <= C.UPDATE_TO) then break end
					task.wait(1 + math.random())
					if H.instance ~= nil and _G.EggHunterInstance ~= H.instance then return end
				end
					__log(string.format("Versión nueva en GitHub (%d > %d): la arranco ya mismo",
						__verNum(src), __verOfText(C.VERSION)))
					_G.EggHunterLocalRun = true   -- la copia nueva no debe volver a pasar por el lanzador
					_G.EggHunterBootAt = nil      -- esta recarga es a propósito, no es un doble arranque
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
		if not _G.EggHunterUpdChecked then   -- si el arranque ya preguntó, no se repite
			_G.EggHunterUpdChecked = true
			H.checkUpdate()
		end
		while task.wait(C.UPDATE_LOOP_SECONDS + math.random(60)) and H.instance ~= nil and _G.EggHunterInstance == H.instance do
			H.checkUpdate()
		end
	end)
end

-- La interfaz va envuelta: si un método de la UI falla, la lógica (escaneo, avisos, saltos) sigue en vez de caerse con ella.
do
	local okUI, uiRes = pcall(buildUI)
	if okUI and not (type(uiRes) == "table" and uiRes.Gui) then
		okUI, uiRes = false, "el diseño no devolvió la interfaz"
	end
	if not okUI and canFile then
		-- El diseño (a lo mejor recién actualizado) truena al armarse: vuelve al último que funcionó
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
				okUI, uiRes = true, resB
				writefile(C.UI_FILE, srcG) -- el bueno vuelve a ser el principal
			end
		end)
	end
	if not okUI then error(uiRes, 0) end -- lo atrapa __run y reintenta
	H.ui = uiRes
	-- este diseño funcionó: queda como "último bueno"
	if canFile then
		pcall(function()
			local cur = isfile(C.UI_FILE) and readfile(C.UI_FILE) or nil
			if cur and (not isfile(H.UI_GOOD) or readfile(H.UI_GOOD) ~= cur) then writefile(H.UI_GOOD, cur) end
		end)
	end
end
pcall(function() H.ui.Gui.ResetOnSpawn = false end) -- que reaparecer el personaje no destruya la ventana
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
				if k == "alive" then return true end -- si no se puede saber, se sigue trabajando
				return nil
			end
			H.uiWrapped[k] = w
		end
		return w
	end,
	__newindex = function(_, k, v) H.ui[k] = v end,
})
local THEME, RARITIES, UNKNOWN_RARITY = UI.THEME, UI.RARITIES, UI.UNKNOWN_RARITY
RARITIES.Admin = RARITIES.Admin or { name = "Admin" }   -- (v7.46) el diseño v5.5 no la trae

-- Punto de enlace con el Worker (verde = conectado, rojo = problema). Si el diseño es viejo y no lo trae, no pasa nada.
function H.setLink(okLink, text)
	local k = tostring(okLink) .. "|" .. tostring(text)
	if k == H.lastLink then return end
	H.lastLink = k
	if type(H.ui.setLink) == "function" then UI.setLink(okLink, text) end
end

-- Solo toca la UI cuando el texto cambia de verdad (menos trabajo por segundo)
local lastHopText, lastHopColor
local function setHop(text, color)
	if text == lastHopText and color == lastHopColor then return end
	lastHopText, lastHopColor = text, color
	UI.setHop(text, color)
end

if C.RELAY_KEY_MISSING then
	warn("[EggHunter] Falta RELAY_KEY: los avisos al radar están desactivados.")
end

--==================================================
-- PRECIOS
--==================================================
local PRICE_LIST = loadModule("precios.lua", "table")
if not PRICE_LIST then
	warn("[EggHunter] No se pudo cargar precios.lua: se usará el precio por defecto.")
	PRICE_LIST = {}
elseif canFile then
	pcall(function() H.pricesSrc = readfile("precios.lua") end)   -- v7.45: lo que está cargado, para saber si GitHub trae algo distinto
end

local PRICE_TABLE, RARITY_TABLE = {}, {}

-- Llena las tablas de precios/rarezas EN SITIO (el resto del script las usa tal cual, así que no hay que
-- reiniciar nada). Si la lista no trae ni una entrada válida no toca nada y devuelve 0.
-- Va dentro de H (no como local) para no acercarse al límite de 200 variables del bloque principal.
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
	H.eggMemo = nil   -- precios nuevos: hay que recalcular todos los huevos
	return n
end

H.buildPriceTables(PRICE_LIST)

--==================================================
-- LÓGICA DE HUEVOS
--==================================================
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
		if seen[key] then return end   -- el juego tampoco cuenta dos veces la misma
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

function H.mutKey(m) return (string.gsub(string.lower(tostring(m)), "%A", "")) end   -- "Dark Matter" y "DarkMatter" son la misma

local function calculateValue(name, scale, muts)
	if scale ~= scale or scale < 0 then scale = 0 end
	local scaleFactor
	if scale > C.SCALE_THRESHOLD then
		scaleFactor = (scale / C.SCALE_THRESHOLD) ^ C.SCALE_BIG_EXPONENT * C.SCALE_BIG_CONSTANT
	else
		scaleFactor = scale ^ C.SCALE_SMALL_EXPONENT
	end

	local mutMult, unknown = 1, {}
	for _, m in ipairs(muts) do
		local mult = C.MUTATION_MULTIPLIERS[H.mutKey(m)]
		if mult then
			mutMult += mult - 1   -- (v7.47) se suman, no se multiplican
		else
			table.insert(unknown, m)
		end
	end
	local money = (PRICE_TABLE[name] or C.DEFAULT_PRICE) * scaleFactor * mutMult
	if money ~= money or money == math.huge then money = 0 end
	return money, unknown
end

local warnedStates = {}
local function evaluateAvailability(stateName, carrier)
	-- Claimed = ya se lo llevaron a su base: nunca se avisa
	if stateName ~= nil and C.UNAVAILABLE_STATES[stateName] then return "unavailable", "estado: " .. stateName end
	-- Carried / con portador = lo estan llevando ahora mismo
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
	local money, unknownMuts = calculateValue(name, scale, muts)
	local baseMoney = #muts > 0 and calculateValue(name, scale, {}) or money   -- (v7.12) valor sin mutaciones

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
		src = egg,   -- el dato crudo del juego, para saber si cambió (H.sameEgg)
		name = name,
		area = area or "Zona",
		scale = scale,
		mutList = muts,
		unknownMuts = unknownMuts,
		baseMoneyRaw = baseMoney,
		moneyRaw = money,
		priority = money * (dropped and C.DROPPED_PRIORITY_BOOST or 1),
		rarity = RARITIES[RARITY_TABLE[name]] or UNKNOWN_RARITY,
		knownPrice = PRICE_TABLE[name] ~= nil,
		state = carried and "Carried" or stateName,
		carried = carried,
		version = tonumber(egg.Version) or 0,
		status = status,
		reason = reason,
	}
end

local function eggKey(e) return e.key end
local function notifyKey(e) return e.notifyKey end

-- (v7.33) ¿El huevo llegó igual que en el escaneo anterior? Entonces se reutiliza lo ya calculado. Casi ninguno
-- cambia entre un escaneo y el siguiente, y antes se recalculaban los ~70 cada vez.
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

-- ¿Esta zona entra en los avisos? Solo se bloquean las zonas viejas de C.NO_NOTIFY_AREAS.
-- (v6.4) El nombre se parte en palabras ("SnowyVillage_02" -> " snowy village 02 ") y la lista de
-- bloqueo se compara palabra por palabra. La lista de excepciones sigue siendo por trozo de texto,
-- sobre el nombre pegado ("snowyvillage02"), igual que antes.
-- Cada zona nueva queda anotada en el registro con lo que se decidió: así se ve el nombre EXACTO
-- que usa el juego y ya no hay que adivinar por qué una zona no avisó.
local areaOk = {}
-- (v7.33) Cada zona se anota UNA vez por versión del script, no en cada servidor: así el registro no se llena de
-- lo mismo y se ven los avisos que importan. Lo ya anotado vive en EggHunterHub_zonas.txt.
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
-- (v7.50) ¿Su valor alcanza para avisar? Las de C.ALWAYS_NOTIFY_PETS no tienen mínimo.
function H.worth(e)
	return e.moneyRaw >= C.MIN_NOTIFY_VALUE or C.ALWAYS_NOTIFY_PETS[e.name] == true
end
local function areaAllowed(e)
	if e.rarity and C.ANY_AREA_RARITIES[e.rarity.name] or C.ALWAYS_NOTIFY_PETS[e.name] then return true end
	local area = tostring(e.area or "")
	-- (v6.9) Zonas bloqueadas del todo: nada sale de ahí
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

	-- (v7.26) Krampus Castle: todo avisa, sin filtros de zona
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
	-- Nutcracker Kingdom / Candycane Forest: sin Secret ni Eternal (por zona o por nombre)
	if C.IGNORE_XMAS_RARITIES[rnX] and (zr == "ignore" or C.IGNORE_XMAS_PETS[e.name]) then return false end
	-- Christmas Village / Christmas Egg: sus mascotas avisan siempre
	if C.FORCE_NOTIFY_PETS[e.name] then return true end

	-- (v6.8/v7.12) Secretos: solo Bosque Encantado, Alien y Tundra (Navidad ya no)
	if e.rarity and e.rarity.name == "Secret" then
		H.secretAreaOk = H.secretAreaOk or {}   -- en H: no suma variables locales (límite de 200)
		local sc = H.secretAreaOk[area]
		if sc ~= nil then return sc end
		local flatS = area:lower():gsub("[^%a%d]+", "")
		local okS = false
		for _, key in ipairs(C.SECRET_AREAS) do
			if flatS:find(key, 1, true) then okS = true break end
		end
		-- (v7.12) Ya no se revisan las palabras de Navidad: sus secretos no avisan.
		H.secretAreaOk[area] = okS
		H.logArea("secretos|" .. area, string.format("Zona vista (secretos): \"%s\" -> %s", area,
			okS and "SÍ avisa" or "NO avisa (no está en C.SECRET_AREAS)"))
		return okS
	end
	-- (v7.11) Eternal: zonas donde ya no se quieren. No toca las otras rarezas de esa zona.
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
	local norm = " " .. spaced .. " "          -- " snowy village 02 "
	local flat = norm:gsub("%s+", "")          -- "snowyvillage02"

	local allowed = true
	local forced = false
	for _, key in ipairs(C.ALWAYS_NOTIFY_AREAS) do
		if flat:find(key, 1, true) then forced = true break end
	end
	if not forced then
		for _, key in ipairs(C.NO_NOTIFY_AREAS) do
			-- palabra completa o su plural: "snow" y "snows" sí; "snowy" NO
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

--==================================================
-- ESTADO
--==================================================
local eggs = {}
local isLoading, autoRefresh = false, true
_G.EggHunterSent = _G.EggHunterSent or {}
local sentUids, sending = _G.EggHunterSent, false

-- Esta instancia toma el control y detiene a la anterior (en este orden, para el restore del render)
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
local cycleSamples = {}
local saveState, pullEggs, commitEggs, cyclePhase

local lastScan = { at = 0 }
local lastCount, lastGrowAt = 0, 0
local invoking = false
local scanDelay = C.ARRIVAL_SCAN_DELAY
local failStreak = 0
local goodScans = 0 -- escaneos buenos desde que entré a este servidor

-- Modo actual del bot (para el latido y para el descanso ligero)
local botMode = "hunting"  -- idle | hopping | hunting | calibrating | resting | holding
local restMode = false     -- true = descansando y todavía falta para la renovación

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

--==================================================
-- BAJO CONSUMO
--==================================================
local renderLowered = false

-- v7.58: calidad gráfica en manual y al mínimo. Solo escribe si está distinta. Cada ajuste va en su pcall:
-- si el ejecutor no deja tocar uno, se queda como estaba y el bot sigue igual.
function H.lowGraphics()
	if not C.LOW_GRAPHICS then return end
	-- El ajuste guardado: el mismo del menú de Roblox (Gráficos: Manual, 1)
	local okSaved = pcall(function()
		local gs = UserSettings():GetService("UserGameSettings")
		local low = Enum.SavedQualitySetting.QualityLevel1
		if gs.SavedQualityLevel ~= low then gs.SavedQualityLevel = low end
	end)
	-- El que se está usando ahora mismo
	local okNow = pcall(function()
		local rs = settings().Rendering
		local low = Enum.QualityLevel.Level01
		if rs.QualityLevel ~= low then rs.QualityLevel = low end
	end)
	return okSaved, okNow
end

local function applyLowPower()
	if not C.LOW_POWER_MODE then return end
	renderLowered = true
	pcall(function() RunService:Set3dRenderingEnabled(false) end)
	if type(setfpscap) == "function" then pcall(setfpscap, C.FPS_CAP) end
end

local function restoreRender()
	if not renderLowered then return end
	renderLowered = false
	pcall(function() RunService:Set3dRenderingEnabled(true) end)
	if type(setfpscap) == "function" then pcall(setfpscap, 60) end
end

--==================================================
-- RENDER
--==================================================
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

--==================================================
-- DATOS DEL SERVIDOR
--==================================================
local snapshotRemote
local lastFullSearch = 0

local function rememberRemote(remote)
	snapshotRemote = remote
	-- Aprende en qué PlaceId está el juego de huevos (para no correr en otros juegos)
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

	-- v7.33: recorrer TODO el juego es lo más pesado del script; recién llegado casi siempre es solo que
	-- ReplicatedStorage no terminó de cargar, así que primero se le dan 10 s.
	if os.clock() - ARRIVED_AT < 10 or os.clock() - lastFullSearch < 20 then return nil end
	lastFullSearch = os.clock()
	for _, obj in ipairs(game:GetDescendants()) do
		if obj:IsA("RemoteFunction") and string.find(string.lower(obj.Name), "eggsnapshot", 1, true) then
			return rememberRemote(obj)
		end
	end
end

local stuckInvokes, lastStuckAt = 0, 0 -- llamadas al servidor que nunca respondieron

local function invokeSnapshot(remote, timeout)
	local done, ok, data = runWithTimeout(timeout, function()
		return remote:InvokeServer()
	end, function()
		-- la respuesta llegó tarde: ya no está "atascada"
		stuckInvokes = math.max(stuckInvokes - 1, 0)
	end)
	if not done then
		stuckInvokes += 1
		lastStuckAt = os.clock()
	end
	return done, ok, data
end

--==================================================
-- CICLO DE RENOVACIÓN
--==================================================
function cyclePhase()
	local offset
	if C.CYCLE_MODE == "auto" then
		offset = state.cycleOffset
	elseif C.CYCLE_MODE == "reloj" then
		offset = C.CYCLE_OFFSET
	end
	if not offset then return nil end
	return (serverClock() - offset) % C.CYCLE_SECONDS
end

H.phaseNow = cyclePhase   -- v7.59: para lo que está más arriba en el archivo (H.checkUpdate)

-- Hora (en segundos) a la que empezó el ciclo actual: sirve para saber si algo guardado es de ESTE ciclo
function H.cycleStart(phase)
	return math.floor(serverClock() - phase + 0.5)
end

-- (v7.33) ¿Llegué aquí con el último salto de este ciclo? Entonces no se avisa nada ni se vuelve a saltar
-- hasta que renueven los huevos. Va en el archivo de estado porque el script arranca de cero en cada salto.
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

local lastEggKeys
local function trackChanges(list)
	-- Ya calibrado (o con horario fijo): no hace falta comparar listas en cada escaneo
	if state.cycleOffset ~= nil or C.CYCLE_MODE ~= "auto" then
		lastEggKeys = nil
		return
	end
	local current, newCount = {}, 0
	for _, e in ipairs(list) do
		local k = eggKey(e)
		current[k] = true
		if lastEggKeys and not lastEggKeys[k] then newCount += 1 end
	end

	if lastEggKeys and newCount > 0 then
		local phase = serverClock() % C.CYCLE_SECONDS

		if C.CYCLE_MODE == "auto" and state.cycleOffset == nil and newCount >= C.MIN_NEW_FOR_SAMPLE then
			table.insert(cycleSamples, phase)
			if #cycleSamples > 20 then table.remove(cycleSamples, 1) end
			saveState()

			for _, anchor in ipairs(cycleSamples) do
				local n, earliest = 0, anchor
				for _, other in ipairs(cycleSamples) do
					if (other - anchor) % C.CYCLE_SECONDS <= 20 then n += 1 end
					if (anchor - other) % C.CYCLE_SECONDS <= 20 then earliest = other end
				end
				if n >= 3 then
					state.cycleOffset = math.floor((earliest - 5) % C.CYCLE_SECONDS)
					table.clear(cycleSamples)
					saveState()
					print("[EggHunter] Ciclo calibrado: huevos nuevos en el segundo " .. state.cycleOffset .. " de cada " .. C.CYCLE_SECONDS .. "s")
					break
				end
			end
		end
	end
	lastEggKeys = current
end

--==================================================
-- ESCANEO
--==================================================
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

	pcall(H.lookSnapshot, data)
	return buildList(data.Records or data.records or data)
end

-- (v7.39) DIAGNÓSTICO, solo mira. Todos los bots ven exactamente 100 huevos: puede que el juego tenga más y mande solo 100.
-- Se anota qué más trae la respuesta y qué avisos de huevos existen; va al panel con el dato del reinicio (H.noteStart).
function H.lookSnapshot(data)
	if H.snapInfo then return end
	local parts = {}
	if data.Records or data.records then
		for k, v in pairs(data) do
			local n = 0
			if type(v) == "table" then for _ in pairs(v) do n += 1 end end
			parts[#parts + 1] = tostring(k) .. "=" .. (type(v) == "table" and "{" .. n .. "}" or string.sub(tostring(v), 1, 24))
		end
	else
		local n = 0
		for _ in pairs(data) do n += 1 end
		parts[1] = "lista{" .. n .. "}"
	end
	table.sort(parts)
	local net = {}
	for _, r in ipairs(ReplicatedStorage.Packages.Networking:GetChildren()) do
		if string.find(r.Name, "EggWorld", 1, true) then net[#net + 1] = (string.gsub(r.Name, "/EggWorld/", ":")) end
	end
	table.sort(net)
	H.snapInfo = string.sub(table.concat(parts, " ") .. " | " .. table.concat(net, " "), 1, 400)
end
-- El juego habló de un huevo que no está en la lista que nos manda: si pasa, la lista viene cortada.
H.outside = 0
function H.checkOutside(uid)
	if not H.eggMemo or next(H.eggMemo) == nil or H.eggMemo[uid] then return end
	local ph = cyclePhase()
	if not ph or ph < 25 or C.CYCLE_SECONDS - ph < 25 then return end   -- en el cambio de huevos no prueba nada
	H.pendingOut = H.pendingOut or {}
	if H.pendingOut[uid] then return end
	H.pendingOut[uid] = true
	task.delay(6, function()   -- con otro escaneo de por medio: que no sea uno que acaba de salir
		if H.pendingOut[uid] and H.eggMemo and next(H.eggMemo) ~= nil and not H.eggMemo[uid] then
			H.outside += 1
			if H.start then
				H.start.o = H.outside
				saveState()
			end
		end
	end)
end

-- (v7.35) VERIFICACIÓN AL REINICIAR: ¿ya están aquí TODOS los huevos nuevos?
-- Se da por buena cuando la mayoría ya no son los del ciclo anterior, pasaron HATCH_SECONDS desde que empezaron a salir
-- y dejaron de aparecer más (dos escaneos iguales; tres si hay menos que en el ciclo pasado). Si son muchos menos
-- (FILL_RATIO), espera a FILL_WAIT_MAX. Tope absoluto: VERIFY_MAX. Nunca se queda atorado.
function H.newEggKey(e)
	return e.key .. "|" .. string.format("%.4f", e.scale)   -- con el tamaño: por si el juego repite los identificadores
end
-- (v7.54) ¿Ya hay huevos nuevos suficientes para avisar y saltar? No se esperan los 100: los jugadores se los llevan.
function H.checkAllIn(list, r, phase, new, night)
	if new < C.FULL_EGGS then return false end
	local good, freshIds = 0, 0
	for _, e in ipairs(list) do
		if e.scale > 0 and e.name ~= "Desconocido" and not (r.old and r.old[H.newEggKey(e)]) then
			good += 1
			if r.oldIds and not r.oldIds[e.key] then
				freshIds += 1
			elseif r.oldIds and phase < C.NOTIFY_RENEW_SETTLE and C.NOTIFY_RARITIES[e.rarity.name] then
				return false   -- el juego repitió el identificador de un raro: el Worker lo tomaría como el del ciclo pasado
			end
		end
	end
	if good < C.FULL_EGGS then return false end   -- todavía les faltan datos
	-- son nuevos: vi la noche antes, no estaban en el ciclo pasado, o acabo de llegar y los viejos ya no pueden seguir aquí
	return night or freshIds >= C.FULL_EGGS or (r.oldIds == nil and phase >= C.ARRIVED_NEW_AFTER)
end
function H.checkNewEggs(list)
	local phase = cyclePhase()
	if not phase then return end
	-- (v7.53) La noche: dos escaneos seguidos sin huevos (uno solo puede ser una respuesta fallida). El juego ya quitó los viejos:
	-- todo lo que salga después es nuevo, aunque se parezca a lo de antes.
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
		-- (v7.52) ¿Ya se ven los huevos de este ciclo? Con eso basta para contar el servidor. Sin los de antes para comparar, valen
		-- si ya pasó el momento en que todavía se ven los viejos.
		if renewed and H.checkAllIn(list, r, phase, new, night) then r.ok, r.full = true, true end
		if new >= C.DRY_MIN_EGGS and renewed and (r.old ~= nil or phase >= C.ARRIVED_NEW_AFTER) then r.seen = true end
		r.same = (new <= r.new and new >= C.DRY_MIN_EGGS) and r.same + 1 or 0
		r.new = new
		local need = new >= r.base and 1 or 2
		-- si no vi los huevos de antes (acabo de llegar) no puedo saber si son nuevos: también espero a FILL_WAIT_MAX
		r.ok = r.ok or phase >= C.VERIFY_MAX or (phase >= C.FILL_WAIT_MAX and not growing
				and (not r.first or phase >= r.first + C.HATCH_SECONDS or r.old == nil))
			or (r.old ~= nil and renewed and new >= r.base * C.FILL_RATIO and r.same >= need
				and phase >= math.max(r.first + C.HATCH_SECONDS, C.NOTIFY_RENEW_SETTLE))
	end
	if r.ok and #list >= C.DRY_MIN_EGGS then   -- en la noche el juego quita los huevos: esa lista vacía no sirve para comparar
		local keys, ids = {}, {}
		for _, e in ipairs(list) do keys[H.newEggKey(e)] = true ids[e.key] = true end
		H.lastIds = ids
		H.lastTotal = #list
		H.lastKeys = keys   -- los de este ciclo: en el próximo reinicio serán "los viejos"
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
-- (v7.52) ¿Ya leí huevos de este ciclo aquí, aunque sigan saliendo más?
function H.eggsSeen()
	local phase, r = cyclePhase(), H.renew
	return H.eggsReady() or (phase ~= nil and r ~= nil and r.seen == true and math.abs(r.c - H.cycleStart(phase)) <= 2)
end
-- ¿Este huevo es del ciclo anterior? (solo se pregunta mientras se verifica)
function H.isOldEgg(e)
	local r = H.renew
	if r == nil then return false end
	if H.eggsReady() then return H.allIn() and r.old ~= nil and r.old[H.newEggKey(e)] == true end   -- v7.54: los que quedaron del pasado
	return r.old == nil or r.old[H.newEggKey(e)] == true   -- sin con qué comparar no se avisa hasta verificar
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

-- (v7.55) Primer escaneo bueno en el servidor al que salté: se apunta cuánto tardó. Va en el archivo de estado porque el script
-- arranca de cero en cada servidor. Si el reinicio lo agarró en camino, cuenta hasta que arrancó aquí: lo demás es el juego sacando
-- los huevos (v7.56).
function H.noteHopTime(n)
	if not state.hopTo or H.hopSent then return end   -- hopSent: el teleport ya salió y este escaneo todavía es del servidor viejo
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
-- Con cuánto cuenta para el siguiente: el segundo más lento de los últimos, para que uno malo de casualidad no decida
function H.hopTime()
	local t = {}
	for _, v in ipairs(state.hopTimes or {}) do t[#t + 1] = v end
	if #t == 0 then return C.HOP_TIME_DEFAULT end
	table.sort(t, function(a, b) return a > b end)
	return #t >= 3 and t[2] or t[1]
end
-- Hasta qué segundo del ciclo le conviene saltar para seguir buscando: que llegue, lea y avise antes del cierre
function H.searchUntil(window)
	return math.min(window, C.CYCLE_SECONDS - C.NOTIFY_MIN_REMAINING - C.HOP_TIME_MARGIN - H.hopTime())
end

-- ¿El salto de búsqueda que está por salir llegaría tarde? (el margen ya se gastó en elegir servidor). Pasado el cierre no aplica:
-- esos saltos son por otra cosa (servidor sin respuesta).
function H.lateToSearch()
	local phase = cyclePhase()
	if not phase or not state.autoHop then return false end
	local close = C.CYCLE_SECONDS - C.NOTIFY_MIN_REMAINING
	return phase < close and phase > H.searchUntil(C.SEARCH_WINDOW) + C.HOP_TIME_MARGIN
end

function commitEggs(list)
	pcall(H.noteHopTime, #list)
	pcall(trackChanges, list)
	pcall(H.checkNewEggs, list)
	for _, e in ipairs(list) do e.scans = (e.scans or 0) + 1 end   -- v7.52: si el huevo no cambió, es la misma ficha del escaneo anterior
	if lastCount > 0 and #list > lastCount then lastGrowAt = os.clock() end
	lastCount = #list
	eggs = list
	scannedOnce = true
	pcall(H.markDone, #list)
	render()
end

-- (v7.39) SERVIDORES ESCANEADOS (el contador del radar). Cada servidor se apunta una vez por ciclo en cuanto se leen sus
-- huevos, haya raros o no, y el latido sale en ese momento. Lo que el Worker no haya confirmado se queda en el archivo de
-- estado y se manda desde el siguiente servidor. state.done = { c = ciclo, ids = { [servidor] = true si ya lo confirmó } }
function H.markDone(n)
	local phase = cyclePhase()
	if not phase or n < C.DRY_MIN_EGGS or not H.eggsSeen() or game.JobId == "" or H.onLastServer() then return end   -- v7.41: el último salto no cuenta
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
-- Los que faltan por confirmar en este ciclo (nil si ninguno) y de qué ciclo son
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
-- workerAt = hora del Worker (ms) en su respuesta. (v7.53) Recién reiniciado su reloj puede ir un poco atrás: si para él todavía
-- era el ciclo anterior, no los contó y hay que volver a mandarlos.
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

--==================================================
-- RADAR (AVISOS AL WORKER)
--==================================================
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

-- (v7.16) Avisos cortos al Worker sobre servidores: se mandan en segundo plano y si fallan da igual
-- (son una ayuda para los demas bots, no algo que este bot necesite para seguir).
--   H.tellWorker("/api/servers/failed", id) -> "este servidor no sirve para nadie" (lleno, cerrado...)
--   H.tellWorker("/api/claim/release", id)  -> "ya no quiero mi reserva, que la use otro"
-- (v7.39) Para los avisos cortos que no conviene perder: reintenta si el Worker no contestó o estaba ocupado.
function H.postRetry(route, payload, tries)
	for i = 1, tries or 3 do
		local okP, sent, code = pcall(post, C.RELAY_URL .. route, payload)
		if okP and sent then return true end
		if okP and code ~= 0 and code ~= 429 and code < 500 then return false end   -- lo rechazó: insistir no sirve
		if i < (tries or 3) then task.wait(i * 1.5 + math.random()) end
	end
	return false
end
H.told = {}
function H.tellWorker(route, serverId, ttl)
	if not C.RELAY_CONFIGURED or not httpRequest then return end
	if type(serverId) ~= "string" or serverId == "" then return end
	-- un aviso por servidor y por ruta: si el mismo salto falla dos veces no se avisa dos veces
	local once = route .. "|" .. serverId
	if H.told[once] then return end
	H.told[once] = true
	task.spawn(function()
		H.postRetry(route, { key = C.RELAY_KEY, botId = BOT_ID, serverId = serverId, ttl = ttl }, 2)
	end)
end

-- (v7.18) Reserva el servidor donde estoy hasta el fin del ciclo que viene (una vez por descanso).
function H.claimHere(remain)
	if not C.RELAY_CONFIGURED or not httpRequest then return end
	if H.hereClaimAt and os.clock() - H.hereClaimAt < 120 then return end
	H.hereClaimAt = os.clock()
	local ttl = math.floor((tonumber(remain) or 0) + C.CYCLE_SECONDS + 5)
	task.spawn(function()
		H.postRetry("/api/claim", { key = C.RELAY_KEY, botId = BOT_ID, serverId = game.JobId, ttl = ttl }, 2)
	end)
end

-- (v7.20) Lo que se manda al radar, al Worker y a la app ya NO cuenta al bot: "2/7" quiere decir 2 personas
-- (sin el bot) en un servidor de 7. (v7.24) El tope ya no se toca: sale el maximo real del servidor (7), no 6.
-- Para volver a contarlo, pon C.COUNT_BOT = true.
C.COUNT_BOT = false
function H.peopleHere()
	local n = #Players:GetPlayers()
	if C.COUNT_BOT then return n end
	return math.max(0, n - 1)
end
function H.peopleMax()
	return tonumber(Players.MaxPlayers) or 0   -- (v7.24) el maximo real, sin restar al bot
end

-- Links para entrar a ESTE servidor exacto.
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
		baseValue = "$" .. formatMoney(e.baseMoneyRaw or e.moneyRaw) .. "/s",   -- (v7.12) valor base, sin mutaciones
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

-- (v7.39) AVISOS QUE VIAJAN CON EL BOT. Lo que se intentó avisar y no se entregó se guarda en el archivo de estado justo
-- antes de saltar y se manda al llegar. Si el Worker ya lo tenía, lo ignora: no se repite la tarjeta.
H.unsent = {}   -- clave del huevo -> lo que se manda, mientras el Worker no confirme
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

local function revalidate(candidates, skipSettle)
	if not skipSettle and C.REVALIDATE_SETTLE > 0 then task.wait(C.REVALIDATE_SETTLE) end
	local list, err = pullEggs(C.REVALIDATE_TIMEOUT)
	if not list then return nil, err or "sin datos frescos" end
	pcall(commitEggs, list)

	local byUid = {}
	for _, e in ipairs(list) do byUid[tostring(e.uid)] = e end

	local valid = {}
	for _, old in ipairs(candidates) do
		local now = byUid[tostring(old.uid)]
		-- sigue valiendo solo si está, no cambió de versión y sigue disponible
		if now and now.version == old.version and isNotifiable(now) then valid[#valid + 1] = now end
	end
	return valid
end

-- (v7.52) ¿Se sabe que son nuevos y ya salieron iguales en dos escaneos? Entonces no hace falta volver a comprobarlos.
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

		-- v7.6: la revalidación (esperar + volver a escanear) solo hace falta justo tras la renovación.
		-- Fuera de esa ventana se manda lo que se acaba de ver, que tiene segundos de antigüedad.
		local valid, verr
		local phNow = cyclePhase()
		if phNow == nil or (phNow < C.REVALIDATE_UNTIL and not H.eggsReady() and not H.sureNew(candidates)) then   -- v7.36: ya verificado = sin otra espera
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
			-- (v7.53) "Cycle closing" recién reiniciado: el reloj del Worker va un poco atrás y no lo guardó. Se manda otra vez.
			local function cerrado()
				local ph = cyclePhase()
				if okSend and ph and ph < 10 and string.find(tostring(body), "Cycle closing", 1, true) then okSend, code = false, 503 end
			end
			cerrado()
			-- (v7.35) Todos avisan en el mismo segundo del reinicio: si el Worker está ocupado se reintenta aquí mismo.
			-- Clave mala o petición inválida (403/400) no se arreglan insistiendo.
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
				-- Si falló (incluso sin respuesta) se libera para reintentar; el Worker deduplica
				for _, e in ipairs(claimed) do sentUids[notifyKey(e)] = nil end
				return sent, true, code, body, discarded
			end
			sent += #claimed
			for _, e in ipairs(claimed) do pcall(H.markReported, e) end   -- v7.31: seguirlo por si lo roban
			if i <= #pending then task.wait(1.5) end
		end
	end
	return sent, false, 0, "", discarded
end

--==================================================
-- v7.31 EVENTOS DEL JUEGO Y ROBOS (pedido de Daniel, 21 dic 2026)
--  Todo esto SOLO escucha o lee lo que el juego ya le manda a cualquier jugador: no pregunta nada extra al
--  servidor del juego ni toca nada.
--  · Slick Rick: el juego pone en Workspace "BlackMarketVisitId" (inicio de su bloque de 3 h) y
--    "BlackMarketLeavesAt" (cuándo se va). Se leen al entrar al servidor y cuando cambian (sin bucles), y se
--    avisa al Worker UNA vez por visita. Si varios bots lo ven, el Worker igual guarda un solo aviso.
--  · Mariposas (v7.44): el juego pone en Workspace "Event_ButterflyBloom" (true mientras dura) y
--    "ButterflyBloomEndsAt" (cuándo se acaba). Se leen igual que los de Rick. Un aviso por ola.
--  · Krampus (v7.48): el juego pone en Workspace "KrampusRageStage" ("Charging", "Open", "Fight") y "KrampusRageEndsAt". Con
--    "Open" el castillo de ESE servidor está abierto y se puede entrar hasta EndsAt (unos 90 s). Un aviso por apertura.
--  · Santa (v7.48): el juego no pone un "ya llegó", pero sí deja dos datos en Workspace: "SantasWorkshopMonstersLeft" (mientras el
--    trineo está caído, a media visita) y "SantasWorkshopRepairedAt" (cuándo lo repararon la última vez). H.checkSanta los usa
--    para confirmar la visita. Un aviso por visita.
--  · Eclipse cósmico (v7.49): el juego pone en Workspace "CosmicEclipseStartsAt", "CosmicEclipseEndsAt" y "CosmicEclipseStock" (los
--    Kraken que quedan entre TODOS los servidores). Un aviso por eclipse y otro si se acaban antes de tiempo.
--  · Robos: los huevos que ESTE bot ya avisó se siguen mientras el bot siga en este servidor
--    (RE/EggWorld/FieldEggShifted y FieldEggGone). Si lo cargan, lo tiran, vuelve a su nido o lo llevan a una
--    base, se manda el cambio y el radar lo marca en la tarjeta. Al saltar de servidor se deja de seguir.
--  Para apagarlo: C.GAME_EVENTS = false (Rick y mariposas) o C.EGG_STATE_UPDATES = false (robos).
--==================================================
C.GAME_EVENTS = true
-- Visitas de Santa, como las trae configuradas el juego (SantasWorkshopFlags, 25 dic 2026): cada 30 min con 15 de desfase, 5 min
C.SANTA_EVERY, C.SANTA_OFFSET, C.SANTA_LASTS = 1800, 900, 300
C.EGG_STATE_UPDATES = true
H.reported = {}   -- uid -> { name, state } de lo que este bot ya avisó en este servidor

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

-- Lo ya avisado se guarda también en un archivo (workspace/EggHunterHub_ev.txt): al saltar de servidor el
-- script arranca de cero y, sin esto, volvería a avisar la MISMA visita de Rick o la MISMA ola de mariposas.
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
	if left <= 0 or left > 600 then return end   -- ya se fue (o un dato raro)
	-- Rick viene UNA vez por bloque de 3 h: visitId es ese bloque. Ya avisado (por este bot, aquí o en el
	-- servidor anterior) = no se manda nada. Si otro bot ya lo avisó, el Worker lo ignora sin escribir.
	if math.floor(visitId) <= H.evMem.rick then return end
	H.evMem.rick = math.floor(visitId)
	H.saveEvMem()
	H.sendGameEvent("rick", { visitId = visitId, leavesAt = leavesAt })
	__log(string.format("Slick Rick está en el juego: se va en %d s (aviso al radar)", math.floor(left)))
end

-- (v7.44) ¿Hay mariposas AHORA en este servidor? Lo dice el juego, no se adivina. Devuelve: activo, cuándo se acaba (o nil).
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
		-- la hora de fin puede llegar un instante después: se espera un poco antes de darla por perdida
		if not isRetry then task.delay(2, function() pcall(H.checkBloom, true) end) return end
		if t - H.evMem.bloom < 1200 then return end   -- sin hora de fin no se distingue una ola de otra: una cada 20 min
		endsAt = t + 300
	end
	-- misma ola ya avisada por este bot (aquí o en el servidor anterior), o ya no da tiempo de llegar
	if endsAt <= H.evMem.bloom + 60 or endsAt - t < 15 then return end
	H.evMem.bloom = math.floor(endsAt)
	H.saveEvMem()
	H.sendGameEvent("bloom", { at = math.floor(t), endsAt = math.floor(endsAt) })
	__log(string.format("Mariposas activas en el juego: se acaban en %d s (aviso al radar)", math.floor(endsAt - t)))
end

-- (v7.48) ¿Está Santa ahora? Se avisa en dos casos, y en los dos lo confirma el juego en este servidor:
--   1) es hora de visita y la visita anterior (o esta) sí ocurrió a su hora aquí: el juego anotó cuándo repararon el trineo;
--   2) el trineo está caído en este momento, sea la hora que sea.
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
		if rep < inicio - C.SANTA_EVERY then return end                                        -- la visita anterior no ocurrió aquí
		if (rep - C.SANTA_OFFSET) % C.SANTA_EVERY > C.SANTA_LASTS + 60 then return end        -- ocurrió, pero a otra hora
	end
	local endsAt = math.floor(enHora and inicio + C.SANTA_LASTS or t + 120)
	if endsAt - t < 20 or endsAt <= H.evMem.santa + 300 then return end   -- ya no da tiempo, o es la visita que ya avisó
	H.evMem.santa = endsAt
	H.saveEvMem()
	H.sendGameEvent("santa", { at = math.floor(t), endsAt = endsAt })
	__log(string.format("Santa está en el juego: se va en %d s (aviso al radar)", math.floor(endsAt - t)))
end

-- (v7.48) ¿Está abierto el castillo de Krampus en este servidor? Solo si el juego lo dice y todavía da tiempo de llegar.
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

-- (v7.49) ¿Hay eclipse cósmico ahora? La hora de inicio y de fin y los Kraken que quedan los pone el juego; no se calcula nada.
function H.checkEclipse()
	local function dato(a)
		local okA, v = pcall(function() return workspace:GetAttribute(a) end)
		return okA and tonumber(v) or nil
	end
	local startsAt, endsAt, stock = dato("CosmicEclipseStartsAt"), dato("CosmicEclipseEndsAt"), dato("CosmicEclipseStock")
	if not startsAt or not endsAt then return end
	local t = serverClock()
	if endsAt - t < 20 or endsAt - t > 900 then return end   -- ya no da tiempo (o un dato raro)
	if startsAt > t then   -- el juego lo anunció antes de que empiece: se vuelve a mirar cuando toque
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

-- v7.44: lo demás que nombra a las mariposas (RE/Butterflies/*, RE/LiveEvents/*) solo se anota en EggHunterHub_boot.log
-- como "[EVENTO]", junto con lo que dice el juego en ese momento. Nunca manda un aviso por sí solo.
local function mentionsBloom(v, depth)
	depth = depth or 0
	if depth > 4 then return false end
	if type(v) == "string" then
		local low = string.lower(v)
		return string.find(low, "butterfl", 1, true) ~= nil
	elseif type(v) == "table" then
		for k, x in pairs(v) do
			if mentionsBloom(k, depth + 1) or mentionsBloom(x, depth + 1) then return true end
		end
	end
	return false
end
local function shortDump(v, depth)
	depth = depth or 0
	if type(v) ~= "table" then return tostring(v) end
	if depth > 2 then return "{...}" end
	local parts, n = {}, 0
	for k, x in pairs(v) do
		n = n + 1
		if n > 12 then parts[#parts + 1] = "..." break end
		parts[#parts + 1] = tostring(k) .. "=" .. shortDump(x, depth + 1)
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end
H.evLogged = 0
function H.evLog(label, payload)
	if H.evLogged >= 30 then return end
	H.evLogged += 1
	local txt = shortDump(payload)
	if #txt > 400 then txt = string.sub(txt, 1, 400) .. "..." end
	__log("[EVENTO] " .. label .. " -> " .. txt)
end
H.stateQueue, H.stateFlushing = {}, false
function H.queueState(uid, st)
	local r = H.reported[uid]
	if not r or r.state == st then return end
	r.state = st
	H.stateQueue[uid] = { uid = uid, name = r.name, state = st }
	if H.stateFlushing then return end
	H.stateFlushing = true
	task.delay(1, function()   -- se juntan los cambios de 1 s en un solo envío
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
	-- v7.33: se guardan en "connections" para soltarlas si otra copia toma el control (si no, avisaban las dos)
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
		-- v7.44: al entrar (por si ya estaban fuera) y cada vez que el juego cambia el estado del evento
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
		-- si el bot sigue aquí cuando empiece la próxima visita, se revisa en ese momento (unos segundos repartidos entre los bots)
		pcall(function()
			local falta = C.SANTA_EVERY - (serverClock() - C.SANTA_OFFSET) % C.SANTA_EVERY
			task.delay(falta + 1 + math.random() * 3, function() pcall(H.checkSanta) end)
		end)
		for _, n in ipairs({ "RE/Butterflies/Announce", "RE/Butterflies/Spawned", "RE/LiveEvents/Began", "RE/LiveEvents/Ended" }) do
			local r = netRemote(n)
			if r then
				on(r.OnClientEvent, function(...)
					local args = { ... }
					if string.find(n, "LiveEvents", 1, true) and not mentionsBloom(args) then return end
					H.evLog(n .. (H.bloomNow() and " (activas)" or " (el juego dice que no hay)"), args)
				end)
			end
		end
	end
	if C.EGG_STATE_UPDATES then
		local shifted = netRemote("RE/EggWorld/FieldEggShifted")
		if shifted then
			on(shifted.OnClientEvent, function(rec)
				if type(rec) ~= "table" or rec.Uid == nil then return end
				pcall(H.checkOutside, rec.Uid)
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
				if H.pendingOut then H.pendingOut[uid] = nil end
				uid = tostring(uid)
				local r = H.reported[uid]
				-- Solo cuenta como robo si lo estaban cargando. Al final del ciclo el juego quita TODOS los
				-- huevos (unos 10 s antes del reinicio): eso no es un robo.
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

-- v7.1 ARREGLO: al renovarse los huevos hay criaturas NUEVAS, aunque repitan el mismo uid. Antes, un bot que
-- se quedaba en el mismo servidor seguía recordando "ya avisé esto" del ciclo anterior (sentUids nunca se
-- borraba) y se quedaba mudo: solo avisaban los bots que habían saltado, porque el JobId les cambiaba la clave.
-- El ciclo en curso se guarda en _G para que un reinicio del script DENTRO del mismo ciclo no avise dos veces.
function H.forgetSentOnRenew()
	local phase = cyclePhase()
	if not phase then return end
	local start = H.cycleStart(phase)
	if _G.EggHunterSentCycle == start then return end
	_G.EggHunterSentCycle = start
	table.clear(sentUids)
	table.clear(H.unsent)
	table.clear(H.reported)   -- v7.33: los huevos del ciclo anterior ya no existen, no hay robos que seguir
	H.skipLogged = nil
end

-- (v7.33) ¿Este bot avisó algo de ESTE servidor en ESTE ciclo? (o sea: puede venir gente por el aviso)
function H.reportedHere()
	local phase = cyclePhase()
	return phase ~= nil and next(sentUids) ~= nil and type(_G.EggHunterSentCycle) == "number"
		and math.abs(_G.EggHunterSentCycle - H.cycleStart(phase)) <= 2
end

local function isAutoNotifyCandidate(e)
	return C.NOTIFY_RARITIES[e.rarity.name] and H.worth(e)
		and areaAllowed(e) and isNotifiable(e) and not sentUids[notifyKey(e)] and not H.isOldEgg(e)
end

-- (v7.39) Todo lo que hay que avisar y no se ha entregado, listo para llevárselo al siguiente servidor.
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

-- (v7.35) Lo que vio este bot en su primer escaneo del ciclo con los huevos ya renovados. Lo muestra el panel.
--   c = inicio del ciclo · s = segundo del escaneo · e = huevos · r = raros que se avisan · f = código si falló el envío
--   (v7.39) u = criaturas que no están en precios.lua · x = qué trae la lista del juego · o = huevos de los que habló el
--   juego y no venían en ella
-- Se guarda en el estado: el script arranca de cero en cada servidor y antes se perdía sin llegar al Worker.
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
	H.start = { c = c, s = math.floor(phase), e = #list, r = rares, u = #unknown > 0 and unknown or nil,
		x = H.snapInfo }
	state.start = H.start
	saveState()
end

local warnedUnknownRarity = {}

-- (v6.4) Un huevo que SÍ cumple rareza y valor pero no se mandó: deja dicho por qué, una sola vez.
-- Se ve en la consola (F9) y en workspace/EggHunterHub_boot.log.
function H.logSkipped(e)
	if not C.NOTIFY_RARITIES[e.rarity.name] then return end
	if not H.worth(e) then return end
	H.skipLogged = H.skipLogged or {}
	local k = notifyKey(e)
	if H.skipLogged[k] or sentUids[k] then return end   -- v7.45: ya avisado no es un fallo, no se anota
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
	if game.JobId == "" then return end -- sin JobId no hay link válido
	if os.clock() < radarBlockedUntil then return end

	local blocked, why = cycleBlocksNotify()
	if blocked then
		setRadarStatus("Radar en pausa: " .. why, 6)
		return
	end

	pcall(H.forgetSentOnRenew)   -- v7.1: huevos nuevos = se puede volver a avisar todo

	local pending, unknownNames = {}, {}
	for _, e in ipairs(list) do
		if isAutoNotifyCandidate(e) then
			table.insert(pending, e)
		else
			if e.rarity == UNKNOWN_RARITY then unknownNames[e.name] = true end
			-- (v7.13) El filtro barato va AQUI: antes se hacia un pcall por cada uno de los ~70 huevos
			-- en cada escaneo (cada 4 s, las 24 h) solo para que logSkipped saliera por la puerta.
			if C.NOTIFY_RARITIES[e.rarity.name] and H.worth(e) then
				pcall(H.logSkipped, e)   -- (v6.4) deja anotado por qué este no se mandó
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
			H.radarRejected = block == 300   -- v7.38: clave o petición mala: insistir no sirve, no se espera por el aviso
			warn("[EggHunter] aviso automático falló:", failCode, failBody)
			setRadarStatus(string.format("Radar falló: %s • reintento en %ds", sendErrorText(failCode), block), block)
		elseif verr then
			setRadarStatus("Radar: no pude validar (" .. tostring(verr) .. "), reintento pronto" .. discardNote, 10)
		else
			setRadarStatus(string.format("Radar: %d aviso(s) enviado(s)", sent) .. discardNote .. unknownNote, 15)
		end
	end)
end

--==================================================
-- ESCANEO AUTOMÁTICO
--==================================================
local loadingSince = 0

-- Un escaneo completo. Devuelve la lista (o nil). Puede lanzar error: loadEggs lo atrapa.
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

	-- Ritmo del siguiente escaneo: reintento rápido si falló, rápido justo después de llegar, normal después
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
		-- Pase lo que pase, se libera el candado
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

--==================================================
-- SALTO DE SERVIDOR
--==================================================
local hopping = false
local hopRetryAt = 0
local badServers = {}
local teleportFails = 0
local lastTeleportAt = 0
local fastRetry = false
local currentTarget = nil
local hopToken = 0
local hopStage, hopStartedAt = "idle", 0 -- "pick" = buscando servidor, "teleport" = ya mandé el teleport

-- Marca un servidor como malo y lo recuerda en el archivo de estado: el script se reinicia en cada
-- salto y sin esto olvidaría los servidores que ya fallaron.
-- (v7.17) Cuanto debe durar el castigo de un servidor "lleno" o "muerto": HASTA QUE RENUEVEN LOS HUEVOS.
-- Antes eran 120 s fijos y el servidor volvia a la lista a media ventana para que otro bot (o yo mismo)
-- se estrellara otra vez. Durante el ciclo no tiene ningun sentido volver: sus huevos no cambian hasta la
-- renovacion, y si estaba lleno es porque ya hay otro bot dentro mirandolos. En el ciclo siguiente vuelve solo.
function H.softBadTtl()
	local okP, phase = pcall(cyclePhase)
	if not okP or not phase then return C.BAD_SOFT_TTL end   -- sin reloj del ciclo: el suelo de siempre
	return math.clamp(math.ceil(C.CYCLE_SECONDS - phase) + 5, C.BAD_SOFT_TTL, C.BAD_SERVER_TTL)
end

-- ttl = cuantos segundos debe durar el castigo (por defecto, C.BAD_SERVER_TTL).
-- Truco a proposito: en vez de guardar el ttl aparte, se guarda la marca de tiempo ENVEJECIDA, asi
-- isBad() y los archivos de estado viejos siguen funcionando igual sin cambiar el formato.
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

-- (v7.33) ¿Ya revisé ese servidor en ESTE ciclo? Sus huevos no cambian hasta la renovación, así que volver es
-- perder el salto (y si lo avisé, es estorbar). Antes, al final del ciclo, los bots regresaban a los suyos.
-- Cuando ya casi renuevan no aplica: lo que se pide ahí se usa en el ciclo que viene.
function H.seenThisCycle(id)
	local t = state.visited[id]
	local phase = cyclePhase()
	if type(t) ~= "number" or not phase or C.CYCLE_SECONDS - phase < C.LAST_HOP_MIN_REMAINING then return false end
	return t - (os.time() - serverClock()) >= H.cycleStart(phase) - 1   -- v7.45: t es del reloj del teléfono, que puede ir mal
end

-- Guardado con "debounce": agrupa escrituras. saveState(true) escribe de inmediato.
local saveDirty, saveScheduled = false, false
function saveState(immediate)
	if not canFile then return end
	if immediate == true then
		saveDirty = false
		pcall(function()
			local json = HttpService:JSONEncode(state)
			if json == H.savedJson then return end   -- v7.33: nada cambió, no se toca el disco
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
				local d = H.readState()
				if type(d) == "table" then
					-- (v7.42) Solo lo apaga el botón, que deja "hopOff". El "autoHop" de versiones anteriores no cuenta:
					-- ahí un archivo dañado o perdido también quedaba guardado como apagado.
					state.hopOff = d.hopOff == true or nil
					state.autoHop = not state.hopOff
					if type(d.hopOrder) == "string" then state.hopOrder = d.hopOrder end   -- v7.57: última orden de la página ya cumplida
					if type(d.hopAt) == "number" then state.hopAt = d.hopAt end            -- v7.57: cuándo se tocó el botón
					local sameCycle = d.cycleSeconds == C.CYCLE_SECONDS and not C.CYCLE_RESET
					if type(d.cycleOffset) == "number" and sameCycle then
						state.cycleOffset = d.cycleOffset
					end
					if type(d.samples) == "table" and sameCycle then
						for _, v in ipairs(d.samples) do
							if type(v) == "number" then table.insert(cycleSamples, v) end
						end
					end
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
						-- solo si es de este mismo ciclo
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

	state.samples = cycleSamples
	state.cycleSeconds = C.CYCLE_SECONDS
	local now = os.time()
	local nVis = 0
	for id, t in pairs(state.visited) do
		if type(t) ~= "number" or now - t > C.VISITED_TTL then state.visited[id] = nil else nVis += 1 end
	end
	-- (v7.13) Si quedan mas de VISITED_MAX, se tiran los mas viejos: el JSON del estado se escribe en cada
	-- salto y una lista enorme hacia que cada guardado costara mas (y el telefono se calentara de gratis).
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

-- Revisa precios.lua en GitHub y, si cambió, lo aplica AL INSTANTE (sin esperar al próximo salto).
-- Devuelve true solo si había precios nuevos y se aplicaron. Es directo a GitHub: no gasta peticiones del Worker.
function H.refreshPrices()
	local src = fetchText(C.BASE_URL .. "precios.lua", 2)
	if not src then return false end -- sin red: no se marca la revisión, así se reintenta pronto
	local fn = loadstring(src)
	if not fn then return false end -- archivo roto en GitHub: se ignora, se sigue con lo que ya hay
	local okF, newList = pcall(fn)
	if not (okF and type(newList) == "table") then return false end

	state.pricesCheckAt = os.time()
	-- v7.45: se compara con lo que ESTE bot tiene cargado. Con el archivo no bastaba: si otra cuenta del mismo aparato ya lo
	-- había bajado, esta creía estar al día y seguía con los precios viejos.
	if src == H.pricesSrc then -- sin cambios
		saveState()
		return false
	end

	if H.buildPriceTables(newList) == 0 then -- lista vacía: no pisa los precios buenos
		saveState()
		return false
	end
	H.pricesSrc = src
	local okR, current = pcall(function() return isfile("precios.lua") and readfile("precios.lua") or "" end)
	if not okR or src ~= current then pcall(writefile, "precios.lua", src) end
	state.pricesAt = os.time()
	saveState()
	__log("Lista de precios nueva cargada en caliente")
	pcall(loadEggs) -- repinta ya con los precios nuevos (silencioso, sin el aviso de "Actualizando...")
	return true
end

-- El script se reinicia en cada salto, así que la última revisión se guarda en el archivo de estado:
-- sin eso cada servidor nuevo volvería a pedirle a GitHub. Resultado: ~1 revisión cada C.PRICE_CHECK_SECONDS en total.
task.spawn(function()
	if not canFile or type(loadstring) ~= "function" then return end
	task.wait(8) -- deja que el juego y el primer escaneo carguen bien
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		local now = os.time()
		local last = state.pricesCheckAt or 0
		local sleep = C.PRICE_CHECK_SECONDS
		if last <= now and now - last < C.PRICE_CHECK_SECONDS then
			sleep = C.PRICE_CHECK_SECONDS - (now - last) -- se revisó hace poco (en otro servidor): espero lo que falta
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
	-- (v7.14) la lista nace con la edad que ya traia del Worker: si llega con 25 s encima y LIST_MAX_AGE
	-- es 20, se da por vieja enseguida y se pide otra, en vez de usarla 20 s mas.
	local age = math.max(0, tonumber(H.listAge) or 0)
	-- Suelo: a la lista siempre le quedan al menos 5 s de vida. Si no, una lista del Worker que llega
	-- con 25 s encima nacia vencida y el bot pediria otra en cada salto (gasto de mas, sin ganar nada).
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
	-- un servidor con 0 jugadores casi siempre está cerrándose y no contesta (error 279): nunca
	return n >= C.MIN_PLAYERS and n <= C.MAX_PLAYERS_HARD and (s.maxPlayers or 0) - n >= C.MIN_FREE_SLOTS
end

-- Pide la lista al Worker (una sola consulta a Roblox para todos los bots).
-- Devuelve: lista | nil, error, reintentarEn
local workerListOn = true
local warnedWorkerList = false
local function fetchServersFromWorker()
	H.lastWorkerAsk = os.clock()
	H.allTakenAt = nil
	-- (v6.3) Para que el Worker elija como yo: mis visitados más recientes y los que me dieron error
	local visited, bad = {}, {}
	if C.WORKER_PICK > 0 then
		local now = os.time()
		for id, t in pairs(state.visited) do
			if type(t) == "number" then visited[#visited + 1] = { id = id, t = t } end
		end
		table.sort(visited, function(a, b) return a.t > b.t end)
		for i = 1, #visited do visited[i] = visited[i].id end
		for i = #visited, 101, -1 do visited[i] = nil end
		-- los de este ciclo van como "no me sirven": el Worker me los volvía a dar porque la reserva es mía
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
			sort = "Asc",   -- (v7.18) siempre de menos a más jugadores
			maxPlaying = C.MAX_PLAYERS_HARD,
			pick = C.WORKER_PICK,
			jobId = game.JobId,
			start = H.start,   -- v7.35
			v2 = true, done = done, dc = doneCycle,   -- v7.39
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
		-- Roblox limitó al Worker y no hay lista guardada reciente
		return nil, "limit", tonumber(data.retryIn) or 3   -- v7.39: sin dato eran 20 s o más parado por un tropiezo de un segundo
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
	-- (v6.3) Elecciones reservadas para mí (un Worker viejo no las manda: entonces elijo yo, como antes)
	if type(data.picks) == "table" and #list > 0 then
		local picks = {}
		for _, s in ipairs(data.picks) do
			if type(s) == "table" and type(s[1]) == "string" then
				local item = { id = s[1], playing = tonumber(s[2]) or 0, maxPlayers = tonumber(s[3]) or 0, at = os.time() }
				if usable(item) then picks[#picks + 1] = item end
			end
		end
		state.picks = #picks > 0 and picks or nil
		-- (v7.18) pedí elecciones y no me dio ninguna: ya no queda servidor libre para mí este ciclo
		if C.WORKER_PICK > 0 and #picks == 0 then H.allTakenAt = os.clock() else H.allTakenAt = nil end
	end
	H.takenRetry = tonumber(data.retryIn)   -- (v7.39) en cuánto habrá una lista nueva
	-- (v7.14) ARREGLO: el Worker reparte una lista GUARDADA y dice en "age" cuantos segundos lleva pedida.
	-- Antes se ignoraba: una lista de 28 s se trataba como recien hecha y valia otros 20 s, asi que el bot
	-- saltaba a servidores de una foto de casi un minuto atras. De ahi los "ese servidor ya no esta".
	H.listAge = math.max(0, tonumber(data.age) or 0)
	-- (v7.19) el Worker contestó bien pero no queda NINGÚN servidor de mi rango: también es "espera"
	if C.WORKER_PICK > 0 and #list == 0 then H.allTakenAt = os.clock() end
	if not warnedWorkerList then
		warnedWorkerList = true
		print(string.format("[EggHunter] Lista de servidores vía Worker (%d libres de %s)", #list, tostring(data.total)))
	end
	return list
end

-- (v7.39) Al Worker se le acabó el cupo de Roblox y me encargó la página que sigue: se la traigo por mi conexión.
-- No frena el salto. Si no se puede, se lo digo y se lo pide a otro.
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

-- workerOnly = true (v7.18): consulta extra solo para pedir reserva; si el Worker falla NO se va a Roblox
-- directo (eso sí gasta del límite de Roblox) y se sigue con la lista que ya había.
local function fetchServers(workerOnly)
	if C.WORKER_SERVERS and workerListOn and C.RELAY_CONFIGURED and httpRequest then
		local wlist, werr, wretry = fetchServersFromWorker()
		if wlist then return wlist end
		-- (v7.22) si el Worker dice que ROBLOX lo limitó, no pregunto yo directo: todos los bots salen por la
		-- misma conexión y Roblox también me limitaría (antes eso multiplicaba los "limitó" y "no devolvió").
		if workerOnly or werr == "limit" or (werr ~= "off" and not C.WORKER_FALLBACK) then
			return {}, werr, wretry
		end
		-- el Worker no pudo: se intenta directo con Roblox (otra IP, otro límite)
	end

	H.listAge = nil   -- (v7.14) lista directa de Roblox: recien hecha, edad 0
	local list, cursor, good = {}, nil, 0
	for _ = 1, C.HOP_PAGES do
		local url = string.format(
			"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100",
			game.PlaceId, "Asc"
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
	-- (v7.18) force = pedir reserva al Worker aunque la lista siga fresca
	if force then
		if not workerPicksOn() then
			force = false
		else
			-- (v7.39) acabo de preguntar: espero lo que falta. Antes seguía sin reserva y caía donde ya había otro bot.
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
	-- una consulta extra que falló no toca la lista ni frena nada: sigo con la que tenía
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
		-- falló por otra cosa (sin internet, Worker y Roblox caídos...): espera un momento en vez de insistir cada 3 s
		H.listErr = tostring(err)
		fetchBlockedUntil = os.clock() + 5
	end
end

-- (v6.3) Saca la siguiente elección reservada por el Worker que todavía sirva (o nil).
-- peek = true: solo mira si hay una, sin sacarla.
function H.takePick(peek)
	local list = state.picks
	if type(list) ~= "table" then return nil end
	local now = os.time()
	while #list > 0 do
		local p = list[1]
		local fresh = type(p) == "table" and type(p.id) == "string" and p.id ~= game.JobId
		local okP = fresh and now - (tonumber(p.at) or 0) <= C.PICK_MAX_AGE and not isBad(p.id)
		if okP and peek then return p end
		-- (v7.16) una reserva que se me paso de vieja la tenia apartada para nadie hasta el fin del ciclo:
		-- se la devuelvo al Worker para que otro bot pueda usar ese servidor.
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

-- (v7.39) Me quedo aquí un buen rato: devuelvo lo que tenía apartado para que lo use otro bot.
function H.dropPicks()
	if type(state.picks) ~= "table" or sending then return end
	for _, p in ipairs(state.picks) do
		if type(p) == "table" then H.tellWorker("/api/claim/release", p.id) end
	end
	state.picks = nil
	saveState()
end

-- (v7.33) Servidores que este bot revisó en este ciclo y NO tenían nada que avisar: nadie va a llegar a ellos por
-- un aviso y siguen reservados a mi nombre. Son el respaldo del último salto cuando el Worker ya no tiene libres.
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
	-- v7.33: acabo de preguntar, o el Worker acaba de decir que no quedan libres: no insisto
	if os.clock() - (H.lastWorkerAsk or -1e9) < C.WORKER_MIN_GAP then return end
	if H.allTakenAt and os.clock() - H.allTakenAt < C.ALL_TAKEN_WAIT then return end
	-- Ya tengo una elección reservada para el próximo salto: no gasto otra consulta
	if H.takePick(true) then return end
	task.spawn(refreshList)
end

local TIERS = {
	-- (v7.23) ya no hay nivel "solo 1-2": se mezclan al azar los de 1, 2 y 3 (pedido de Daniel). Ir siempre
	-- a los de 1 era chocar con todos los demás que también buscan los más vacíos.
	function(s) return not state.visited[s.id] and inRange(s) end,
	function(s) return not state.visited[s.id] end,
	function(s) return true end, -- (todos pasan por usable(): ninguno está vacío)
}

-- (v7.39) Reserva en el Worker uno de estos servidores (los que elegí yo porque él no pudo elegir).
-- Devuelve el elegido · nil, "taken" = todos son de otros bots · nil = el Worker no contesta, se sigue sin reserva.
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

	-- (v6.3) Primero una elección reservada por el Worker (nadie más va a ese servidor este ciclo)
	local reserved = H.takePick()
	if reserved then return reserved end

	refreshList(C.WORKER_EVERY_HOP)
	reserved = H.takePick()
	if reserved then return reserved end

	-- (v7.33) sin libres y con un aviso mío aquí (o es el último salto): en vez de quedarme estorbando, vuelvo a
	-- uno que ya revisé y no tenía nada.
	if H.goingLast or H.reportedHere() then
		reserved = H.takeDry()
		if reserved then return reserved end
	end

	-- (v7.18) el Worker dice que no queda ningún servidor libre: espero en vez de meterme en uno ya
	-- reservado por otro bot (ya revisado este ciclo, con otro bot dentro y con riesgo de "lleno")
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
		-- (v7.22) mensaje más claro: casi siempre es que no queda ningún servidor libre del rango
		if workerPicksOn() then
			return nil, string.format("Sin servidores libres de %d-%d jugadores", C.MIN_PLAYERS, C.MAX_PLAYERS_HARD)
		end
		return nil, "Roblox no devolvió servidores"
	end

	-- Lista ordenada por preferencia: cada nivel mezclado al azar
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
		-- (v7.18) ya no se cambia a orden "Desc": eso trae los servidores MAS llenos, justo lo contrario de
		-- lo que se busca. Se pide otra lista en el mismo orden (de menos a más jugadores).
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

-- Cuerpo del salto (corre protegido con pcall dentro de hopServer)
local function doHop(myToken)
	local useRandom = C.HOP_MODE == "random"
	local server

	if not useRandom then
		setHop("Buscando servidor...", THEME.Cyan)
		local err, kind
		server, err, kind = pickServer()

		-- Si el vigilante reinició este salto mientras esperaba, salgo
		if hopToken ~= myToken then return end

		-- (v7.33) el último salto ya no alcanza a llegar antes del reinicio: me quedo
		if H.goingLast and C.CYCLE_SECONDS - (cyclePhase() or 0) < math.max(C.LAST_HOP_ABORT, H.hopTime()) then
			hopping = false
			return
		end

		-- (v7.55) elegir servidor tardó y ya no alcanza a avisar allá: me quedo (lo que sigue es prepararse para el reinicio)
		if not H.goingLast and H.lateToSearch() then
			hopping = false
			return
		end

		if server and teleportFails >= C.FAILS_BEFORE_RANDOM then
			-- Varios teleports seguidos fallaron: pruebo uno aleatorio
			server = nil
			useRandom = true
			setHop("Varios errores de teleport: salto aleatorio", THEME.Warn)
		elseif server then
			pickFails = 0
			H.takenWaits = 0
			state.visited[server.id] = os.time()
			saveState()
		elseif kind == "wait" then
			-- (v7.18) no es un fallo: no cuenta para el salto aleatorio
			local secs = math.clamp(H.takenRetry or C.ALL_TAKEN_WAIT, 3, 10) + math.random() * 1.5   -- v7.39: no todos a la vez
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

	ensureQueued() -- por si no se pudo al arrancar

	lastTeleportAt = os.clock()
	fastRetry = false
	currentTarget = server and server.id or nil
	hopStage = "teleport"
	state.lastHopAt = os.time()
	state.hopTo, H.hopSent = server and server.id or nil, true
	state.visited[game.JobId] = os.time()   -- v7.33: si llegué en el ciclo anterior, también lo revisé en este
	if H.goingLast then
		state.lastHopCycle, state.lastHopFrom = H.cycleStart(cyclePhase() or 0), game.JobId
	end
	pcall(H.fillOutbox)
	__flushLog()
	saveState(true) -- vacío el estado a disco antes de salir (si no, se perdería al cambiar de servidor)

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
			-- 45 s y no entró: ese servidor no responde, se marca malo
			if currentTarget then
				H.markBad(currentTarget)
				if C.REPORT_DEAD then H.tellWorker("/api/servers/failed", currentTarget) end
			end
			hopRetryAt = os.clock() + C.HOP_RETRY_SECONDS
			if not state.autoHop then setHop("El servidor no respondió: toca SALTAR otra vez", THEME.Warn) end
		end
	end)
end

-- last = true: es el último salto del ciclo (ver C.LAST_HOP)
local function hopServer(last)
	if hopping then return end
	if C.HOP_MODE ~= "random" and not httpRequest then
		setHop("Tu ejecutor no tiene request()", THEME.Warn)
		return
	end

	-- (v7.14) tras un fallo basta el hueco corto: el servidor muerto se cambia por el de repuesto al momento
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
	-- (v7.23) si el cartel de error ya lo manejó (a veces llega ANTES que este aviso), no lo repito:
	-- antes se manejaba dos veces y el segundo podía cortar el salto nuevo que ya estaba en marcha
	if os.clock() - (H.guiFailAt or -99) < 3 then
		lastInitFailAt = os.clock()
		return
	end
	lastInitFailAt = os.clock()

	if result == Enum.TeleportResult.IsTeleporting then
		setHop("Ya hay un teleport en curso, espero...", THEME.Warn)
		return
	end

	-- Flooded no es culpa del servidor (fui yo saltando muy rápido): ese no se marca como malo
	-- (v7.14) lleno / cerrandose / no encontrado = castigo corto; un error raro de verdad = castigo largo
	if currentTarget and result ~= Enum.TeleportResult.Flooded then
		H.markBad(currentTarget, SOFT_FAILS[result] and H.softBadTtl() or nil)
		-- (v7.16) que los demas bots no se estrellen contra el mismo
		-- (v7.17) sin ttl: el Worker lo esconde hasta la renovacion, que es quien lleva bien ese reloj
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
	pcall(function() GuiService:ClearError() end)   -- (v7.23) quita el cartel de error de la pantalla
end))

-- Respaldo: a veces el error (768-775, p. ej. 769) llega solo como cartel, sin TeleportInitFailed
table.insert(connections, GuiService.ErrorMessageChanged:Connect(function()
	local okC, code = pcall(function() return GuiService:GetErrorCode().Value end)
	if not okC or code < 768 or code > 775 then return end
	warn("[EggHunter] Error de teleport en pantalla:", code)

	-- Si TeleportInitFailed ya lo manejó, no cuento el fallo dos veces
	if os.clock() - lastInitFailAt < 3 then return end
	-- Si no estaba saltando yo, no es asunto mío
	if not hopping and os.clock() - lastTeleportAt > C.TELEPORT_WAIT then return end

	-- (v7.23) 775 = ya hay un teleport en curso: no es un fallo
	if code == 775 then return end
	H.guiFailAt = os.clock()

	-- (v7.23) cada código se trata como su igual de TeleportInitFailed. Antes TODOS sumaban fallos: tres
	-- "servidor lleno" (772) seguidos esperaban 3, 5 y 7 s y luego mandaban un salto AL AZAR (a un servidor
	-- lleno de gente). Ahora lleno / no encontrado / cerrándose / sin permiso = siguiente servidor en 1 s.
	local soft = code == 770 or code == 771 or code == 772 or code == 773
	local wait
	if code == 774 then
		-- Flooded: fui yo saltando muy rápido, el servidor no tiene la culpa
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
	pcall(function() GuiService:ClearError() end)   -- (v7.23) quita el cartel de error de la pantalla
end))

--==================================================
-- AYUDAS DE LA CACERÍA
--==================================================
local function hasRareHere()
	if H.rareList == eggs then return H.rareHere end   -- v7.33: se calcula una vez por escaneo, no en cada tick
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
	if H.radarRejected and os.clock() < radarBlockedUntil then return false end   -- v7.38: tras un fallo pasajero el aviso sigue pendiente
	if cycleBlocksNotify() then return false end
	for _, e in ipairs(eggs) do
		if isAutoNotifyCandidate(e) then return true end
	end
	return false
end

-- (v7.33) ¿Toca el último salto? Devuelve nil = no, me quedo aquí · "go" = salta ya · "send" = todavía no
-- (sale un aviso o acabo de llegar) · "alone" = estoy solo, aguanto un poco para que el link siga vivo.
function H.lastHopCheck(remain)
	if not C.LAST_HOP or remain < C.LAST_HOP_MIN_REMAINING or H.onLastServer() then return nil end
	local reported = H.reportedHere()
	if not reported and not C.LAST_HOP_ALWAYS then return nil end
	if sending or hasPendingNotify() then return "send" end
	if remain < H.hopTime() + C.LAST_HOP_MARGIN then return nil end   -- v7.56: llegaría con el ciclo empezado: me quedo y aviso aquí
	if reported and C.HOLD_IF_ALONE and #Players:GetPlayers() <= 1 and remain > C.LAST_HOP_ALONE_REMAINING then
		return "alone"
	end
	local sinceHop = os.time() - (state.lastHopAt or 0)
	if sinceHop >= 0 and sinceHop < C.MIN_HOP_INTERVAL then return "send" end
	return "go"
end

-- (v7.59) ¿Está tan cerca el reinicio que un salto llegaría tarde, o acaba de pasar y todavía se verifican los huevos?
function H.nearRenew()
	local phase = cyclePhase()
	return phase ~= nil and (phase < C.VERIFY_MAX or C.CYCLE_SECONDS - phase < H.hopTime() + C.LAST_HOP_MARGIN)
end

-- ¿Se están llenando todavía los huevos?
local function fillStatus()
	if C.EXPECTED_EGGS <= 0 or not scannedOnce then return false end
	local n = #eggs
	local phase = cyclePhase()
	-- (v7.13) ARREGLO: el "ya estan todos" se mira PRIMERO. Antes la gracia de los primeros segundos
	-- del ciclo ganaba siempre, asi que aunque la sala ya tuviera los 70 huevos el bot se quedaba
	-- quieto "Esperando huevos nuevos" y perdia los primeros segundos buenos de cada ciclo.
	if n >= math.ceil(C.EXPECTED_EGGS * C.FILL_RATIO) then return false end
	if phase and phase < C.FILL_WAIT_MAX and H.eggsReady() then return false end   -- v7.36: ya se verificó
	if phase ~= nil and phase < C.FILL_STABLE_SECONDS then return true, n end
	if phase then
		-- Después de la renovación espera más tiempo
		return phase < C.FILL_WAIT_MAX, n
	end
	if lastGrowAt > 0 and os.clock() - lastGrowAt < C.FILL_STABLE_SECONDS then return true, n end
	return false
end

-- ¿Ya se vio un raro en el ciclo actual? (se guarda en el archivo, así sobrevive a los saltos)
local function rareThisCycle(phase)
	if not phase or type(state.rareCycleStart) ~= "number" then return false end
	return math.abs(state.rareCycleStart - math.floor(serverClock() - phase + 0.5)) <= 2
end

--==================================================
-- BUCLE DE CAZA
--==================================================
local huntStartedAt = os.clock()
local hopAt, hopCap

-- Un "tick" de la cacería (cada C.TICK_SECONDS). Corre dentro de pcall: un error ya no mata el bucle.
local function huntTick()
	-- Vigilante: si el salto se quedó pegado (buscando servidor o ya mandado), lo reinicio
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

	-- (v7.42) Como el salto viene encendido, una cuenta nueva no salta hasta comprobar que está en el juego de huevos
	local knowsGame = snapshotRemote ~= nil or state.placeId == game.PlaceId or C.PLACE_ID == game.PlaceId
	if not knowsGame then return end

	-- Red de seguridad: nunca se queda más de MAX_STAY_SECONDS en el mismo servidor, pase lo que pase
	-- (v7.59) Si el reinicio está cerca se aplaza un poco: saltando ahora llegaría tarde a los huevos nuevos
	local over = os.clock() - huntStartedAt - C.MAX_STAY_SECONDS
	if over > C.MAX_STAY_EXTRA or (over > 0 and not H.nearRenew()) then
		hopAt, hopCap = nil, nil
		setHop("Mucho rato en este servidor • saltando", THEME.Warn)
		hopServer()
		return
	end

	local ready = scannedOnce or (os.clock() - huntStartedAt) > C.SCAN_TIMEOUT
	local phase = cyclePhase()
	-- Ventana larga si ya salió un raro este ciclo; corta si no ha salido nada
	local foundCycle = rareThisCycle(phase)
	local windowLen = H.searchUntil(foundCycle and C.SEARCH_WINDOW or C.QUICK_WINDOW)
	local stale = phase ~= nil and phase >= windowLen
	-- Sin soporte de archivos la calibración no se puede guardar: mejor no quedarse esperando
	local calibrating = C.CYCLE_MODE == "auto" and state.cycleOffset == nil and canFile
		and (os.clock() - huntStartedAt) < math.min(C.CALIBRATION_TIMEOUT, C.CALIBRATION_MAX_STAY)

	-- Vigilante: servidor sin respuesta (no escanea nada bien en mucho rato) = salto
	if autoRefresh and os.clock() - math.max(lastScan.at, huntStartedAt, H.resumedAt or 0) > C.STUCK_HOP_SECONDS then
		hopAt, hopCap = nil, nil
		setHop("Servidor sin respuesta • saltando", THEME.Warn)
		print("[EggHunter] Salto: sin escaneos buenos en " .. C.STUCK_HOP_SECONDS .. "s")
		hopServer()
		return
	end

	local rareHere = hasRareHere()
	-- (v7.35) Recién reiniciado: hasta verificar que ya cargaron todos los huevos nuevos no se decide nada. Antes un
	-- escaneo del segundo 0 a 5 todavía traía los del ciclo anterior y el bot se iba sin mirar los nuevos.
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
				-- Solo cuenta como "sin raro" si el servidor ya cargó los huevos (o si ya pasó el tiempo de gracia)
				local loaded = #eggs >= C.DRY_MIN_EGGS or (os.clock() - ARRIVED_AT) >= C.DRY_LOAD_GRACE
				if loaded then dryCount += 1 end
			end
		end
	end
	local full = #eggs >= C.FULL_EGGS   -- v7.54: antes el 85 % de los esperados
	local rareConfirmed = rareConfirmCount >= (full and C.RARE_SCANS_FULL or C.RARE_SCANS_NEEDED) and scannedOnce
		and (os.clock() - lastScan.at) < 25 and rareHere
	-- servidor ya lleno de huevos: con 1 escaneo sin raro alcanza; si no, se piden los de siempre
	local dryNeeded = full and C.DRY_SCANS_FULL or C.DRY_SCANS_NEEDED
	local dryConfirmed = C.HOP_WHEN_DRY and not rareConfirmed
		and dryCount >= dryNeeded and scannedOnce

	-- Salió un raro: este ciclo se busca con la ventana larga (aunque ya estuviera descansando)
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

	elseif calibrating then
		hopAt, hopCap = nil, nil
		botMode = "calibrating"
		setHop(string.format("Calibrando ciclo: %d/3 renovaciones vistas", math.min(#cycleSamples, 3)), THEME.Cyan)

	elseif stale then
		hopAt, hopCap = nil, nil
		dryCount = 0
		local remain = math.max(0, math.ceil(C.CYCLE_SECONDS - phase))
		-- (v7.33) si avisé algo aquí, me voy a otro servidor para dejarle el lugar al jugador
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
		-- Descanso ligero: escanea lento hasta poco antes de la renovación
		restMode = remain > C.REST_WAKE_BEFORE
		-- Justo antes de despertar pide la lista (el Worker la reparte desde su caché compartida)
		if remain <= C.REST_PREFETCH_BEFORE + (LocalPlayer.UserId % 97) / 97 * C.REST_PREFETCH_SPREAD then prefetchList() end
		-- (v7.18) me quedo aquí para la renovación: lo reservo para que el Worker no mande a otro bot
		-- (v7.45) repartido en 8 s y siempre antes de que nadie pida para el ciclo que viene: eran los 230 en el mismo segundo
		if C.CLAIM_HERE_ON_REST and remain <= C.REST_CLAIM_BEFORE + (LocalPlayer.UserId % 97) / 97 * C.REST_PREFETCH_SPREAD then H.claimHere(remain) end
		-- El contador solo cambia cada REST_UI_STEP segundos: menos trabajo para la UI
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
			-- (v7.33) recién renovado: los avisos abren en el segundo NOTIFY_RENEW_SETTLE. Primero avisa, luego salta.
			hopAt, hopCap = nil, nil
			setHop("¡Raro aquí! Aviso en un momento y salto", THEME.Gold)
		else
			if not hopAt then
				local base = fastRetry and 1 or (rareConfirmed and C.HOP_DELAY_SECONDS or C.DRY_HOP_DELAY)
				local jitter = math.random() * ((rareConfirmed and C.HOP_JITTER or C.DRY_HOP_JITTER) or 0)
				hopAt = os.clock() + base + jitter
				-- piso anti-"Flooded": no menos de MIN_HOP_INTERVAL s desde el salto anterior (aunque fuera en otro servidor)
				local sinceHop = os.time() - (state.lastHopAt or 0)
				if sinceHop >= 0 and sinceHop < C.MIN_HOP_INTERVAL then
					hopAt = math.max(hopAt, os.clock() + (C.MIN_HOP_INTERVAL - sinceHop))
				end
				hopCap = hopAt + C.NOTIFY_HOP_GRACE
			end
			hopCap = hopCap or (hopAt + C.NOTIFY_HOP_GRACE)
			-- v7.45: sin "isLoading". Los huevos ya están todos: el escaneo que estuviera en curso no trae nada nuevo y aplazaba el
			-- salto un segundo cada vez.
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
		if not ok then
			errCount += 1
			-- no inundo la consola si el mismo error se repite cada segundo
			if os.clock() - lastErrAt > 10 then
				lastErrAt = os.clock()
				warn("[EggHunter] error en la cacería (sigo funcionando):", err, "(x" .. errCount .. ")")
			end
		end
	end
end)

--==================================================
-- EVENTOS Y ARRANQUE
--==================================================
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
-- v7.57: lo usan el botón y la orden de la página. "hopOff" es lo único que deja el salto apagado (ver loadState)
function H.switchHop(on)
	state.autoHop = on
	state.hopOff = not on or nil
	saveState(true)   -- v7.42: de inmediato, para que no se pierda si el bot se cierra enseguida
	if on then
		huntStartedAt = os.clock() -- si llevaba rato aquí, no salta de golpe
	elseif hopping and hopStage == "pick" then
		hopToken += 1 -- cancela la búsqueda en curso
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
	H.beatNow = true   -- v7.57: que la página lo vea ya
end

-- v7.57: orden de la página, llega en la respuesta del latido: { id = "<ms × 2 + (1 si es encender)>", on = true/false }.
-- El Worker la repite hasta que el bot contesta que la recibió; cada una se cumple una sola vez.
function H.takeHopOrder(o)
	local id = type(o) == "table" and type(o.on) == "boolean" and tonumber(o.id)
	if not id or id <= (tonumber(state.hopOrder) or 0) then return end
	state.hopOrder = tostring(o.id)
	if id / 2000 < (state.hopAt or 0) or state.autoHop == o.on then   -- el botón se tocó después, o ya estaba así
		saveState(true)
	else
		__log("Orden de la página: salto automático " .. (o.on and "encendido" or "apagado"))
		H.switchHop(o.on)
	end
	H.beatNow = true   -- la confirma enseguida
end

task.spawn(function()
	while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		local wait = scanDelay
		-- Descansando: no hay nada que buscar hasta la renovación, se escanea más espaciado
		if restMode and failStreak == 0 and wait < C.REST_SCAN_SECONDS then wait = C.REST_SCAN_SECONDS end
		-- v7.1: no dormirse pasado el instante en que se abren los avisos. Antes cada bot escaneaba cuando le
		-- tocaba su propio temporizador (hasta 5.5 s de diferencia entre unos y otros); ahora todos miran casi
		-- a la vez. El pellizco al azar evita que los 50 golpeen al Worker en el mismo milisegundo.
		local okPh, ph = pcall(cyclePhase)
		if okPh and ph then
			-- (v7.36) y tampoco pasado el reinicio: ahí empieza la verificación
			local toStart = C.CYCLE_SECONDS - ph + 0.1   -- v7.53: 0.3 -> 0.1
			if toStart < wait then wait = toStart + math.random() * 0.2 end
			local toOpen = (C.NOTIFY_RENEW_SETTLE - ph) % C.CYCLE_SECONDS
			-- (v7.35) mientras verifica los huevos nuevos escanea más seguido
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

--==================================================
-- AVISO DE LA APP (fase B): ¿la app Auto Reconectar está reportando por mí ante el Worker?
--==================================================
H.appSeen = false   -- ¿pude leer el aviso alguna vez? (si no, Delta no ve archivos de otra app)
H.relay = false     -- ¿la app reporta por mí ahora mismo?

-- v7.34: ¿ese archivo de aviso dice que la app reporta por mí?
function H.appSays(file)
	local okA, data = pcall(function()
		if not isfile(file) then return nil end
		return HttpService:JSONDecode(readfile(file))
	end)
	if not okA or type(data) ~= "table" then return false end
	H.appSeen = true
	local t = tonumber(data.t) or 0
	local age = os.time() - t
	-- Viejo, o con hora rara (más de 2 min en el futuro): no se le cree
	if age > C.APP_FRESH_SECONDS or age < -120 then return false end
	if tostring(data.botId or "") ~= BOT_ID then return false end
	return data.relay == true
end

function H.appRelaying()
	if not C.TRUST_APP or not C.LOCAL_BRIDGE or not canFile then return false end
	return H.appSays(C.APP_FILE_BOT) or H.appSays(C.APP_FILE)
end

-- v7.34: código del cartel de desconexión (279, 277, 267...); 0 si no hay.
-- Los de teleport (768-775) no cuentan: de esos se recupera el bot solo.
function H.disconnectCode()
	local okC, code = pcall(function() return GuiService:GetErrorCode().Value end)
	if okC and type(code) == "number" and code >= 256 and code < 768 then return code end
	return 0
end

--==================================================
-- LATIDO AL WORKER (panel de bots y alertas del administrador)
--==================================================
local heartbeatOn = C.HEARTBEAT and C.RELAY_CONFIGURED and httpRequest ~= nil
local warnedHeartbeat403 = false

-- Devuelve: ok, código, segundos hasta el próximo latido (según el Worker)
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
			start = H.start,   -- v7.35
			done = done, dc = doneCycle,   -- v7.39
			hopAck = state.hopOrder,   -- v7.57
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
		-- (v7.39) el primer latido sale en cuanto se escanea este servidor (así el contador sube al momento); si tarda, a los 6 s
		local since = os.clock()
		while not H.beatNow and os.clock() - since < 6 do task.wait(0.2) end
		-- (v7.41) en el servidor del último salto, callado hasta que el Worker cierra el ciclo: un latido antes lo sumaría al contador
		while H.onLastServer() and (cyclePhase() or C.CYCLE_SECONDS) < C.CYCLE_SECONDS - C.CLOSE_REMAINING + 1 do task.wait(0.5) end
		local fails = 0
		while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
			-- Fase B: si la app ya le reporta mi estado al Worker, no gasto un latido
			local okRel, rel = pcall(H.appRelaying)
			local wasRelay = H.relay
			H.relay = okRel and rel == true
			if H.relay ~= wasRelay then
				__log(H.relay and "La app Auto Reconectar reporta por mí: dejo de latirle al Worker"
					or "La app ya no reporta por mí: vuelvo a latirle al Worker")
			end
			-- (v7.57) con el salto apagado sí pregunta él: la app no le pasa las órdenes de la página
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
				delay = 20 -- "Slow down": solo era el ritmo, el Worker sí está ahí
			else
				fails += 1
				H.setLink(false, "Sin respuesta del Worker")
				delay = math.min((H.pendingDone() and fails <= 3 and 3 or 15) * fails, 120)   -- v7.39: con un servidor sin reportar insiste antes
			end

			-- Descansando no hace falta avisar tan seguido
			if botMode == "resting" and delay < C.HEARTBEAT_REST_SECONDS then delay = C.HEARTBEAT_REST_SECONDS end
			-- Espera en pasos: si mientras tanto la app empieza a reportar por mí, corto la espera
			-- (v7.39) o si acabo de escanear los huevos de un ciclo nuevo: eso se reporta ya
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

--==================================================
-- LATIDO LOCAL (archivo que lee la app Auto Reconectar del mismo teléfono)
--==================================================
-- Todo va dentro de la función del hilo: no agrega variables locales al bloque principal (límite de 200).
if C.LOCAL_BRIDGE and canFile then
	task.spawn(function()
		task.wait(3) -- que ya lleve el estado real de este servidor
		local seq = 0
		while UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
			seq += 1
			if not H.appSeen then pcall(H.appRelaying) end -- solo para saber si veo el aviso de la app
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
					appSeen = H.appSeen,  -- ¿el bot puede leer el aviso de la app?
					relay = H.relay,      -- ¿el bot dejó de latirle al Worker porque la app lo hace?
					err = H.disconnectCode(), -- v7.34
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
	-- Cancela el salto que estuviera en curso
	hopToken += 1
	hopping = false
	-- Solo devuelvo el render 3D si no hay otra instancia nueva tomando el control
	if _G.EggHunterInstance == INSTANCE_ID then restoreRender() end
end)

UI.setAuto(autoRefresh)
applyHopState()
if UI.alive() then applyLowPower() end
-- v7.58: gráficos al mínimo ahora, y un repaso por si Roblox los regresa a automático
task.spawn(function()
	local okSaved, okNow = H.lowGraphics()
	if C.LOW_GRAPHICS then
		__log("Gráficos al mínimo: ajuste guardado " .. (okSaved and "sí" or "no se pudo")
			.. ", ajuste en uso " .. (okNow and "sí" or "no se pudo"))
	end
	while task.wait(C.GRAPHICS_CHECK_SECONDS) and UI.alive() and _G.EggHunterInstance == INSTANCE_ID do
		H.lowGraphics()
		applyLowPower()
	end
end)

if state.autoHop then
	setHop(C.HOP_WHEN_DRY and "Salto automático activado: busca servidores con raros"
		or "Salto automático activado: solo salta si hay raro aquí", THEME.Green)
end

-- v7.13: se escanea apenas llega · v7.45: y en cuanto el juego termina de cargar su lista de huevos (mirarlo no cuesta nada)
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
-- Pide la lista de servidores apenas llego (si ya hay una fresca en caché no hace nada),
-- así el primer salto no tiene que esperar a Roblox.
-- v7.33: 1.5 -> 0.3 s, y solo si todavía se va a saltar en este ciclo (al llegar a descansar, esa reserva
-- caducaba sin usarse y le quitaba un servidor libre a otro bot).
if state.autoHop and state.placeId == game.PlaceId and (cyclePhase() or 0) < C.SEARCH_WINDOW then task.delay(0.3, prefetchList) end

if SELF_VERSION ~= C.VERSION then
	__log("AVISO: SELF_VERSION (" .. tostring(SELF_VERSION) .. ") no coincide con C.VERSION ("
		.. tostring(C.VERSION) .. "). Ponlos iguales o el lanzador no reconocerá esta versión.")
end

__log(string.format("v%s LISTO • autoHop=%s • bajo consumo=%s • lista vía Worker=%s • latido=%s • placeId=%s",
	C.VERSION, tostring(state.autoHop), tostring(C.LOW_POWER_MODE),
	tostring(C.WORKER_SERVERS and C.RELAY_CONFIGURED), tostring(heartbeatOn), tostring(game.PlaceId)))

end

-- Si el arranque falla (red, GitHub, diseño...) se reintenta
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

-- Arranque (esta línea es la que enciende todo: sin ella el script carga pero no hace nada)
__run(1)