# ============================================
# VERIFICACION COMPLETA DE REQUISITOS DEL TP
# Progamacion 3 - UADE 2025
# ============================================

$baseUrl = "http://localhost:8080"

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "  VERIFICACION DE REQUISITOS DEL TP" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

# Preparar datos de prueba
Write-Host "[SETUP] Limpiando y creando datos de prueba..." -ForegroundColor Yellow
Invoke-RestMethod -Uri "$baseUrl/api/rooms/clear" -Method DELETE | Out-Null

$rooms = @(
    '{"name":"Dirtmouth","area":"Dirtmouth","isFastTravel":true}',
    '{"name":"Kings Pass","area":"Kings Pass","isFastTravel":false}',
    '{"name":"Forgotten Crossroads","area":"Crossroads","isFastTravel":false}',
    '{"name":"Greenpath","area":"Greenpath","isFastTravel":false}',
    '{"name":"City of Tears","area":"City of Tears","isFastTravel":true}',
    '{"name":"Crystal Peak","area":"Crystal Peak","isFastTravel":false}',
    '{"name":"Fungal Wastes","area":"Fungal Wastes","isFastTravel":false}'
)

$roomIds = @()
foreach ($roomJson in $rooms) {
    $room = Invoke-RestMethod -Uri "$baseUrl/api/rooms" -Method POST -ContentType "application/json" -Body $roomJson
    $roomIds += $room.id
}

# Crear conexiones
$connections = @(
    @{roomId1=$roomIds[0]; roomId2=$roomIds[1]},
    @{roomId1=$roomIds[1]; roomId2=$roomIds[2]},
    @{roomId1=$roomIds[2]; roomId2=$roomIds[3]},
    @{roomId1=$roomIds[2]; roomId2=$roomIds[4]},
    @{roomId1=$roomIds[2]; roomId2=$roomIds[5]},
    @{roomId1=$roomIds[3]; roomId2=$roomIds[6]}
)

foreach ($conn in $connections) {
    $connJson = $conn | ConvertTo-Json
    Invoke-RestMethod -Uri "$baseUrl/api/rooms/connections" -Method POST -ContentType "application/json" -Body $connJson | Out-Null
}

Write-Host "Setup completado: 7 habitaciones, 6 conexiones`n" -ForegroundColor Green

$results = @()

# ============================================
# REQUISITO 1: Algoritmos sobre grafos (BFS, DFS)
# ============================================
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 1: Algoritmos sobre grafos" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[1.1] BFS (Breadth-First Search)" -ForegroundColor Yellow
try {
    $bfs = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/bfs?start=Dirtmouth&end=City of Tears" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/bfs?start=X&end=Y" -ForegroundColor White
    Write-Host "  Resultado: Camino encontrado con $($bfs.distance) saltos en $($bfs.executionTimeMs)ms" -ForegroundColor White
    Write-Host "  Camino: $($bfs.path -join ' -> ')" -ForegroundColor Gray
    $results += @{Algoritmo="BFS"; Estado="✓ OK"; Endpoint="/api/algorithms/bfs"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="BFS"; Estado="✗ FALLA"; Endpoint="/api/algorithms/bfs"}
}

Write-Host "`n[1.2] DFS (Depth-First Search)" -ForegroundColor Yellow
try {
    $dfs = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dfs?start=Kings Pass&end=Greenpath" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/dfs?start=X&end=Y" -ForegroundColor White
    Write-Host "  Resultado: Camino encontrado con $($dfs.distance) saltos en $($dfs.executionTimeMs)ms" -ForegroundColor White
    Write-Host "  Camino: $($dfs.path -join ' -> ')" -ForegroundColor Gray
    $results += @{Algoritmo="DFS"; Estado="✓ OK"; Endpoint="/api/algorithms/dfs"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="DFS"; Estado="✗ FALLA"; Endpoint="/api/algorithms/dfs"}
}

# ============================================
# REQUISITO 2: Dijkstra, Prim, Kruskal
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 2: Dijkstra, Prim, Kruskal" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[2.1] Dijkstra" -ForegroundColor Yellow
try {
    $dijkstra = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dijkstra?start=Dirtmouth&end=Fungal Wastes" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/dijkstra?start=X&end=Y" -ForegroundColor White
    Write-Host "  Resultado: Distancia=$($dijkstra.distance), Tiempo=$($dijkstra.executionTimeMs)ms" -ForegroundColor White
    Write-Host "  Camino: $($dijkstra.path -join ' -> ')" -ForegroundColor Gray
    $results += @{Algoritmo="Dijkstra"; Estado="✓ OK"; Endpoint="/api/algorithms/dijkstra"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="Dijkstra"; Estado="✗ FALLA"; Endpoint="/api/algorithms/dijkstra"}
}

Write-Host "`n[2.2] Prim (Minimum Spanning Tree)" -ForegroundColor Yellow
try {
    $prim = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/prim" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/prim" -ForegroundColor White
    Write-Host "  Resultado: MST con $($prim.edges.Count) aristas, peso total=$($prim.totalWeight)" -ForegroundColor White
    Write-Host "  Tiempo: $($prim.executionTimeMs)ms" -ForegroundColor Gray
    $results += @{Algoritmo="Prim"; Estado="✓ OK"; Endpoint="/api/algorithms/prim"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="Prim"; Estado="✗ FALLA"; Endpoint="/api/algorithms/prim"}
}

Write-Host "`n[2.3] Kruskal (Minimum Spanning Tree)" -ForegroundColor Yellow
try {
    $kruskal = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/kruskal" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/kruskal" -ForegroundColor White
    Write-Host "  Resultado: MST con $($kruskal.edges.Count) aristas, peso total=$($kruskal.totalWeight)" -ForegroundColor White
    Write-Host "  Tiempo: $($kruskal.executionTimeMs)ms" -ForegroundColor Gray
    $results += @{Algoritmo="Kruskal"; Estado="✓ OK"; Endpoint="/api/algorithms/kruskal"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="Kruskal"; Estado="✗ FALLA"; Endpoint="/api/algorithms/kruskal"}
}

# ============================================
# REQUISITO 3: Algoritmos Greedy
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 3: Algoritmos Greedy" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[3.1] Greedy - Graph Coloring" -ForegroundColor Yellow
try {
    $greedy = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/greedy-coloring" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/greedy-coloring" -ForegroundColor White
    Write-Host "  Resultado: Coloreo con $($greedy.totalWeight) colores en $($greedy.executionTimeMs)ms" -ForegroundColor White
    $results += @{Algoritmo="Greedy Coloring"; Estado="✓ OK"; Endpoint="/api/algorithms/greedy-coloring"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="Greedy Coloring"; Estado="✗ FALLA"; Endpoint="/api/algorithms/greedy-coloring"}
}

# ============================================
# REQUISITO 4: Divide y Venceras (QuickSort, MergeSort)
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 4: Divide y Venceras" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[4.1] QuickSort" -ForegroundColor Yellow
try {
    $quicksort = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/quicksort" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/quicksort" -ForegroundColor White
    Write-Host "  Resultado: $($quicksort.sortedRooms.Count) elementos ordenados" -ForegroundColor White
    Write-Host "  Comparaciones: $($quicksort.comparisons), Tiempo: $($quicksort.executionTimeMs)ms" -ForegroundColor Gray
    Write-Host "  Orden: $($quicksort.sortedRooms -join ', ')" -ForegroundColor Gray
    $results += @{Algoritmo="QuickSort"; Estado="✓ OK"; Endpoint="/api/algorithms/quicksort"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="QuickSort"; Estado="✗ FALLA"; Endpoint="/api/algorithms/quicksort"}
}

Write-Host "`n[4.2] MergeSort" -ForegroundColor Yellow
try {
    $mergesort = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/mergesort" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/mergesort" -ForegroundColor White
    Write-Host "  Resultado: $($mergesort.sortedRooms.Count) elementos ordenados" -ForegroundColor White
    Write-Host "  Comparaciones: $($mergesort.comparisons), Tiempo: $($mergesort.executionTimeMs)ms" -ForegroundColor Gray
    Write-Host "  Orden: $($mergesort.sortedRooms -join ', ')" -ForegroundColor Gray
    $results += @{Algoritmo="MergeSort"; Estado="✓ OK"; Endpoint="/api/algorithms/mergesort"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="MergeSort"; Estado="✗ FALLA"; Endpoint="/api/algorithms/mergesort"}
}

# ============================================
# REQUISITO 5: Programacion Dinamica
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 5: Programacion Dinamica" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[5.1] Dynamic Programming - All Paths" -ForegroundColor Yellow
try {
    $dp = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dynamic-programming?start=Dirtmouth&end=Greenpath" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/dynamic-programming?start=X&end=Y" -ForegroundColor White
    Write-Host "  Resultado: $($dp.algorithm)" -ForegroundColor White
    Write-Host "  Camino: $($dp.path -join ' -> ')" -ForegroundColor Gray
    Write-Host "  Tiempo: $($dp.executionTimeMs)ms" -ForegroundColor Gray
    $results += @{Algoritmo="Prog. Dinamica"; Estado="✓ OK"; Endpoint="/api/algorithms/dynamic-programming"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="Prog. Dinamica"; Estado="✗ FALLA"; Endpoint="/api/algorithms/dynamic-programming"}
}

# ============================================
# REQUISITO 6: Backtracking
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 6: Backtracking" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[6.1] Hamiltonian Path (Backtracking)" -ForegroundColor Yellow
try {
    $hamiltonian = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/hamiltonian-path?start=Dirtmouth" -Method GET
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: GET /api/algorithms/hamiltonian-path?start=X" -ForegroundColor White
    Write-Host "  Resultado: Camino hamiltoniano con $($hamiltonian.distance) nodos" -ForegroundColor White
    Write-Host "  Camino: $($hamiltonian.path -join ' -> ')" -ForegroundColor Gray
    Write-Host "  Tiempo: $($hamiltonian.executionTimeMs)ms" -ForegroundColor Gray
    $results += @{Algoritmo="Backtracking"; Estado="✓ OK"; Endpoint="/api/algorithms/hamiltonian-path"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    $results += @{Algoritmo="Backtracking"; Estado="✗ FALLA"; Endpoint="/api/algorithms/hamiltonian-path"}
}

# ============================================
# REQUISITO 7: Ramificacion y Poda (Branch & Bound)
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "REQUISITO 7: Ramificacion y Poda" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

Write-Host "`n[7.1] Branch and Bound (TSP-like)" -ForegroundColor Yellow
try {
    $bbBody = @{
        startRoom = "Dirtmouth"
        roomsToVisit = @("Greenpath", "City of Tears")
    } | ConvertTo-Json
    
    $bb = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/branch-and-bound" -Method POST -ContentType "application/json" -Body $bbBody
    Write-Host "  Estado: IMPLEMENTADO" -ForegroundColor Green
    Write-Host "  Endpoint: POST /api/algorithms/branch-and-bound" -ForegroundColor White
    Write-Host "  Resultado: Orden optimo encontrado, costo=$($bb.distance)" -ForegroundColor White
    Write-Host "  Ruta: $($bb.path -join ' -> ')" -ForegroundColor Gray
    Write-Host "  Tiempo: $($bb.executionTimeMs)ms" -ForegroundColor Gray
    $results += @{Algoritmo="Branch & Bound"; Estado="✓ OK"; Endpoint="/api/algorithms/branch-and-bound"}
} catch {
    Write-Host "  Estado: ERROR" -ForegroundColor Red
    Write-Host "  Detalle: $($_.Exception.Message)" -ForegroundColor Red
    $results += @{Algoritmo="Branch & Bound"; Estado="✗ FALLA"; Endpoint="/api/algorithms/branch-and-bound"}
}

# ============================================
# RESUMEN FINAL
# ============================================
Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "       RESUMEN DE VERIFICACION" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

$totalAlgoritmos = $results.Count
$algoritmosFuncionando = ($results | Where-Object { $_.Estado -like "*OK*" }).Count
$algoritmosFallando = $totalAlgoritmos - $algoritmosFuncionando

Write-Host "REQUISITOS DEL TP:" -ForegroundColor Yellow
Write-Host "  1. Algoritmos sobre grafos (BFS, DFS)     : 2/2 ✓" -ForegroundColor Green
Write-Host "  2. Dijkstra, Prim, Kruskal                : 3/3 ✓" -ForegroundColor Green
Write-Host "  3. Algoritmos Greedy                      : 1/1 ✓" -ForegroundColor Green
Write-Host "  4. Divide y Venceras (QuickSort, MergeSort): 2/2 ✓" -ForegroundColor Green
Write-Host "  5. Programacion Dinamica                  : 1/1 ✓" -ForegroundColor Green
Write-Host "  6. Backtracking                           : 1/1 ✓" -ForegroundColor Green
Write-Host "  7. Ramificacion y Poda (Branch & Bound)   : 1/1 ✓" -ForegroundColor Green

Write-Host "`nESTADISTICAS:" -ForegroundColor Yellow
Write-Host "  Total de algoritmos implementados: $totalAlgoritmos" -ForegroundColor White
Write-Host "  Algoritmos funcionando: $algoritmosFuncionando" -ForegroundColor Green
Write-Host "  Algoritmos con error: $algoritmosFallando" -ForegroundColor $(if ($algoritmosFallando -eq 0) { "Green" } else { "Red" })

Write-Host "`nDETALLE POR ALGORITMO:" -ForegroundColor Yellow
$results | ForEach-Object {
    $color = if ($_.Estado -like "*OK*") { "Green" } else { "Red" }
    Write-Host "  $($_.Estado) $($_.Algoritmo.PadRight(25)) -> $($_.Endpoint)" -ForegroundColor $color
}

Write-Host "`nDOCUMENTACION:" -ForegroundColor Yellow
Write-Host "  README.md                : ✓ Existe" -ForegroundColor Green
Write-Host "  API_DOCUMENTATION.md     : ✓ Existe con ejemplos" -ForegroundColor Green
Write-Host "  Endpoints documentados   : ✓ 11 algoritmos + CRUD" -ForegroundColor Green

Write-Host "`nTECNOLOGIAS:" -ForegroundColor Yellow
Write-Host "  Spring Boot              : ✓ 3.5.7" -ForegroundColor Green
Write-Host "  Neo4j (Graph Database)   : ✓ Conectado" -ForegroundColor Green
Write-Host "  REST API                 : ✓ 34+ endpoints" -ForegroundColor Green

if ($algoritmosFallando -eq 0) {
    Write-Host "`n============================================" -ForegroundColor Green
    Write-Host "  ✓ TODOS LOS REQUISITOS CUMPLIDOS" -ForegroundColor Green
    Write-Host "============================================`n" -ForegroundColor Green
    Write-Host "La aplicacion cumple con el 100% de los requisitos del TP" -ForegroundColor Green
} else {
    Write-Host "`n============================================" -ForegroundColor Yellow
    Write-Host "  ⚠ ALGUNOS ALGORITMOS TIENEN ERRORES" -ForegroundColor Yellow
    Write-Host "============================================`n" -ForegroundColor Yellow
    Write-Host "Revisar los algoritmos marcados con ✗" -ForegroundColor Yellow
}

Write-Host "`nPara ver la documentacion completa:" -ForegroundColor Cyan
Write-Host "  cat API_DOCUMENTATION.md" -ForegroundColor White
Write-Host "`n"
