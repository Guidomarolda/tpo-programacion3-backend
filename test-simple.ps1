# Test simple de Hollow Knight Map API
# Asegurate de que la aplicacion este corriendo primero

$baseUrl = "http://localhost:8080"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  HOLLOW KNIGHT MAP - TEST SIMPLE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Health Check
Write-Host "`n[1] Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/api/health/neo4j" -Method GET
    Write-Host "Neo4j Status: $($health.status)" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Aplicacion no esta corriendo o Neo4j desconectado" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# 2. Limpiar DB
Write-Host "`n[2] Limpiando base de datos..." -ForegroundColor Yellow
try {
    $clear = Invoke-RestMethod -Uri "$baseUrl/api/rooms/clear" -Method DELETE
    Write-Host "Resultado: $clear" -ForegroundColor Green
} catch {
    Write-Host "ERROR al limpiar DB" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}

# 3. Crear habitaciones
Write-Host "`n[3] Creando habitaciones..." -ForegroundColor Yellow

$rooms = @(
    '{"name":"Dirtmouth","area":"Dirtmouth","isFastTravel":true}',
    '{"name":"Kings Pass","area":"Kings Pass","isFastTravel":false}',
    '{"name":"Forgotten Crossroads","area":"Crossroads","isFastTravel":false}',
    '{"name":"Greenpath","area":"Greenpath","isFastTravel":false}',
    '{"name":"City of Tears","area":"City of Tears","isFastTravel":true}',
    '{"name":"Crystal Peak","area":"Crystal Peak","isFastTravel":false}'
)

$roomIds = @()
foreach ($roomJson in $rooms) {
    try {
        $room = Invoke-RestMethod -Uri "$baseUrl/api/rooms" -Method POST -ContentType "application/json" -Body $roomJson
        $roomIds += $room.id
        Write-Host "  Creada: $($room.name) (ID: $($room.id))" -ForegroundColor Cyan
    } catch {
        Write-Host "  ERROR creando habitacion" -ForegroundColor Red
        Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
    }
}

# 4. Crear conexiones usando los IDs reales capturados
Write-Host "`n[4] Creando conexiones..." -ForegroundColor Yellow

if ($roomIds.Count -ge 6) {
    $connections = @(
        @{roomId1=$roomIds[0]; roomId2=$roomIds[1]},  # Dirtmouth -> Kings Pass
        @{roomId1=$roomIds[1]; roomId2=$roomIds[2]},  # Kings Pass -> Forgotten Crossroads
        @{roomId1=$roomIds[2]; roomId2=$roomIds[3]},  # Forgotten Crossroads -> Greenpath
        @{roomId1=$roomIds[2]; roomId2=$roomIds[4]},  # Forgotten Crossroads -> City of Tears
        @{roomId1=$roomIds[2]; roomId2=$roomIds[5]}   # Forgotten Crossroads -> Crystal Peak
    )

    foreach ($conn in $connections) {
        try {
            $connJson = $conn | ConvertTo-Json
            Invoke-RestMethod -Uri "$baseUrl/api/rooms/connections" -Method POST -ContentType "application/json" -Body $connJson | Out-Null
            Write-Host "  Conexion creada: Room $($conn.roomId1) <-> Room $($conn.roomId2)" -ForegroundColor Cyan
        } catch {
            Write-Host "  ERROR creando conexion: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
} else {
    Write-Host "  ERROR: No se crearon suficientes habitaciones para crear conexiones" -ForegroundColor Red
}

# 5. Listar habitaciones
Write-Host "`n[5] Listando todas las habitaciones..." -ForegroundColor Yellow
try {
    $allRooms = Invoke-RestMethod -Uri "$baseUrl/api/rooms" -Method GET
    $allRooms | Format-Table -AutoSize
} catch {
    Write-Host "ERROR listando habitaciones" -ForegroundColor Red
}

# 6. Contar
Write-Host "`n[6] Estadisticas..." -ForegroundColor Yellow
try {
    $count = Invoke-RestMethod -Uri "$baseUrl/api/rooms/count" -Method GET
    $connCount = Invoke-RestMethod -Uri "$baseUrl/api/rooms/connections/count" -Method GET
    Write-Host "  Total habitaciones: $count" -ForegroundColor Cyan
    Write-Host "  Total conexiones: $connCount" -ForegroundColor Cyan
} catch {
    Write-Host "ERROR obteniendo estadisticas" -ForegroundColor Red
}

# 7. Probar algoritmos
Write-Host "`n[7] Probando BFS (Kings Pass -> City of Tears)..." -ForegroundColor Yellow
try {
    $bfs = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/bfs?start=Kings Pass&end=City of Tears" -Method GET
    Write-Host "  Camino: $($bfs.path -join ' -> ')" -ForegroundColor Green
    Write-Host "  Distancia: $($bfs.distance)" -ForegroundColor Green
    Write-Host "  Tiempo: $($bfs.executionTimeMs) ms" -ForegroundColor Green
} catch {
    Write-Host "  ERROR en BFS" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n[8] Probando Dijkstra (Dirtmouth -> Greenpath)..." -ForegroundColor Yellow
try {
    $dijkstra = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dijkstra?start=Dirtmouth&end=Greenpath" -Method GET
    Write-Host "  Camino: $($dijkstra.path -join ' -> ')" -ForegroundColor Green
    Write-Host "  Distancia: $($dijkstra.distance)" -ForegroundColor Green
    Write-Host "  Tiempo: $($dijkstra.executionTimeMs) ms" -ForegroundColor Green
} catch {
    Write-Host "  ERROR en Dijkstra" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n[9] Probando Prim (MST)..." -ForegroundColor Yellow
try {
    $prim = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/prim" -Method GET
    Write-Host "  Total aristas: $($prim.edges.Count)" -ForegroundColor Green
    Write-Host "  Peso total: $($prim.totalWeight)" -ForegroundColor Green
    Write-Host "  Tiempo: $($prim.executionTimeMs) ms" -ForegroundColor Green
} catch {
    Write-Host "  ERROR en Prim" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n[10] Probando QuickSort..." -ForegroundColor Yellow
try {
    $quicksort = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/quicksort" -Method GET
    Write-Host "  Habitaciones ordenadas: $($quicksort.sortedRooms -join ', ')" -ForegroundColor Green
    Write-Host "  Comparaciones: $($quicksort.comparisons)" -ForegroundColor Green
    Write-Host "  Tiempo: $($quicksort.executionTimeMs) ms" -ForegroundColor Green
} catch {
    Write-Host "  ERROR en QuickSort" -ForegroundColor Red
    Write-Host "  $($_.Exception.Message)" -ForegroundColor Red
}

# Resumen
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "         PRUEBAS COMPLETADAS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "`nTodos los tests basicos ejecutados!" -ForegroundColor Green
Write-Host "Para mas pruebas, consulta API_DOCUMENTATION.md`n" -ForegroundColor White
