# Script de prueba completo para Hollow Knight Map API
# Asegúrate de que la aplicación esté corriendo: .\mvnw.cmd spring-boot:run

$baseUrl = "http://localhost:8080"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  HOLLOW KNIGHT MAP - TEST COMPLETO" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Función para mostrar respuestas formateadas
function Show-Response {
    param($title, $response)
    Write-Host "`n--- $title ---" -ForegroundColor Green
    $response | ConvertTo-Json -Depth 10
}

# ============================================
# 1. HEALTH CHECKS
# ============================================
Write-Host "`n[1/14] Health Check - Aplicación" -ForegroundColor Yellow
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/api/health" -Method GET
    Show-Response "Health Status" $health
} catch {
    Write-Host "ERROR: Aplicación no está corriendo" -ForegroundColor Red
    exit 1
}

Write-Host "`n[2/14] Health Check - Neo4j" -ForegroundColor Yellow
$neo4jHealth = Invoke-RestMethod -Uri "$baseUrl/api/health/neo4j" -Method GET
Show-Response "Neo4j Connection" $neo4jHealth

# ============================================
# 2. LIMPIAR BASE DE DATOS
# ============================================
Write-Host "`n[3/14] Limpiando base de datos..." -ForegroundColor Yellow
Invoke-RestMethod -Uri "$baseUrl/api/rooms/clear" -Method DELETE
Write-Host "Base de datos limpia!" -ForegroundColor Green

# ============================================
# 3. CREAR HABITACIONES DEL MAPA
# ============================================
Write-Host "`n[4/14] Creando habitaciones del mapa de Hollow Knight..." -ForegroundColor Yellow

$rooms = @(
    @{name="Dirtmouth"; area="Dirtmouth"; isFastTravel=$true},
    @{name="Kings Pass"; area="Kings Pass"; isFastTravel=$false},
    @{name="Forgotten Crossroads"; area="Crossroads"; isFastTravel=$false},
    @{name="Greenpath"; area="Greenpath"; isFastTravel=$false},
    @{name="City of Tears"; area="City of Tears"; isFastTravel=$true},
    @{name="Crystal Peak"; area="Crystal Peak"; isFastTravel=$false},
    @{name="Fungal Wastes"; area="Fungal Wastes"; isFastTravel=$false}
)

$createdRooms = @()
foreach ($room in $rooms) {
    $body = $room | ConvertTo-Json
    $created = Invoke-RestMethod -Uri "$baseUrl/api/rooms" -Method POST -ContentType "application/json" -Body $body
    $createdRooms += $created
    Write-Host "  ✓ Creada: $($created.name) (ID: $($created.id))" -ForegroundColor Cyan
}

# ============================================
# 4. CREAR CONEXIONES
# ============================================
Write-Host "`n[5/14] Creando conexiones entre habitaciones..." -ForegroundColor Yellow

$connections = @(
    @{roomId1=0; roomId2=1},  # Dirtmouth -> Kings Pass
    @{roomId1=1; roomId2=2},  # Kings Pass -> Forgotten Crossroads
    @{roomId1=2; roomId2=3},  # Forgotten Crossroads -> Greenpath
    @{roomId1=2; roomId2=4},  # Forgotten Crossroads -> City of Tears
    @{roomId1=2; roomId2=5},  # Forgotten Crossroads -> Crystal Peak
    @{roomId1=2; roomId2=6},  # Forgotten Crossroads -> Fungal Wastes
    @{roomId1=3; roomId2=6}   # Greenpath -> Fungal Wastes
)

foreach ($conn in $connections) {
    $body = $conn | ConvertTo-Json
    Invoke-RestMethod -Uri "$baseUrl/api/rooms/connections" -Method POST -ContentType "application/json" -Body $body
    Write-Host "  ✓ Conectadas: Room $($conn.roomId1) <-> Room $($conn.roomId2)" -ForegroundColor Cyan
}

# ============================================
# 5. CONSULTAS BÁSICAS
# ============================================
Write-Host "`n[6/14] Consultando habitaciones..." -ForegroundColor Yellow

$allRooms = Invoke-RestMethod -Uri "$baseUrl/api/rooms" -Method GET
Show-Response "Todas las habitaciones ($($allRooms.Count))" $allRooms

$fastTravel = Invoke-RestMethod -Uri "$baseUrl/api/rooms/fast-travel" -Method GET
Show-Response "Puntos de viaje rápido ($($fastTravel.Count))" $fastTravel

$roomCount = Invoke-RestMethod -Uri "$baseUrl/api/rooms/count" -Method GET
Write-Host "`n  Total de habitaciones: $roomCount" -ForegroundColor Cyan

$connectionCount = Invoke-RestMethod -Uri "$baseUrl/api/rooms/connections/count" -Method GET
Write-Host "  Total de conexiones: $connectionCount" -ForegroundColor Cyan

# ============================================
# 6. ALGORITMOS DE RECORRIDO
# ============================================
Write-Host "`n[7/14] BFS - Camino más corto (Kings Pass -> City of Tears)" -ForegroundColor Yellow
$bfs = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/bfs?start=Kings Pass&end=City of Tears" -Method GET
Show-Response "BFS Result" $bfs

Write-Host "`n[8/14] DFS - Búsqueda en profundidad (Dirtmouth -> Greenpath)" -ForegroundColor Yellow
$dfs = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dfs?start=Dirtmouth&end=Greenpath" -Method GET
Show-Response "DFS Result" $dfs

Write-Host "`n[9/14] Dijkstra - Camino óptimo (Dirtmouth -> Crystal Peak)" -ForegroundColor Yellow
$dijkstra = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dijkstra?start=Dirtmouth&end=Crystal Peak" -Method GET
Show-Response "Dijkstra Result" $dijkstra

# ============================================
# 7. ALGORITMOS MST
# ============================================
Write-Host "`n[10/14] Prim - Árbol de expansión mínima" -ForegroundColor Yellow
$prim = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/prim" -Method GET
Show-Response "Prim MST" $prim

Write-Host "`n[11/14] Kruskal - Árbol de expansión mínima" -ForegroundColor Yellow
$kruskal = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/kruskal" -Method GET
Show-Response "Kruskal MST" $kruskal

# ============================================
# 8. ALGORITMOS AVANZADOS
# ============================================
Write-Host "`n[12/14] Greedy - Coloreo de grafo" -ForegroundColor Yellow
$greedy = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/greedy-coloring" -Method GET
Show-Response "Greedy Coloring" $greedy

Write-Host "`n[13/14] Dynamic Programming - Todos los caminos (Dirtmouth -> City of Tears)" -ForegroundColor Yellow
$dp = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/dynamic-programming?start=Dirtmouth&end=City of Tears" -Method GET
Show-Response "DP All Paths" $dp

Write-Host "`n[14/14] Hamiltonian Path - Camino que visita todos los nodos (desde Dirtmouth)" -ForegroundColor Yellow
$hamiltonian = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/hamiltonian-path?start=Dirtmouth" -Method GET
Show-Response "Hamiltonian Path" $hamiltonian

# ============================================
# 9. ALGORITMOS DE ORDENAMIENTO
# ============================================
Write-Host "`n[EXTRA 1] QuickSort - Ordenar habitaciones" -ForegroundColor Yellow
$quicksort = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/quicksort" -Method GET
Show-Response "QuickSort Result" $quicksort

Write-Host "`n[EXTRA 2] MergeSort - Ordenar habitaciones" -ForegroundColor Yellow
$mergesort = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/mergesort" -Method GET
Show-Response "MergeSort Result" $mergesort

# ============================================
# 10. BRANCH AND BOUND
# ============================================
Write-Host "`n[EXTRA 3] Branch and Bound - Orden óptimo de visita" -ForegroundColor Yellow
$branchBoundBody = @{
    startRoom = "Dirtmouth"
    roomsToVisit = @("Greenpath", "City of Tears", "Crystal Peak")
} | ConvertTo-Json

$branchBound = Invoke-RestMethod -Uri "$baseUrl/api/algorithms/branch-and-bound" -Method POST -ContentType "application/json" -Body $branchBoundBody
Show-Response "Branch and Bound Result" $branchBound

# ============================================
# RESUMEN FINAL
# ============================================
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "         PRUEBAS COMPLETADAS ✓" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Estadísticas:" -ForegroundColor Yellow
Write-Host "  • Habitaciones creadas: $roomCount" -ForegroundColor White
Write-Host "  • Conexiones creadas: $connectionCount" -ForegroundColor White
Write-Host "  • Puntos de viaje rápido: $($fastTravel.Count)" -ForegroundColor White
Write-Host "  • Algoritmos probados: 11" -ForegroundColor White

Write-Host "`nPróximos pasos:" -ForegroundColor Yellow
Write-Host "  1. Visualiza el grafo en Neo4j Browser: http://localhost:7474" -ForegroundColor White
Write-Host "  2. Ejecuta: MATCH (r:Room)-[c:CONNECTS_TO]-(r2:Room) RETURN r, c, r2" -ForegroundColor White
Write-Host "  3. Revisa API_DOCUMENTATION.md para más endpoints" -ForegroundColor White

Write-Host "`n¡Todos los tests ejecutados correctamente! 🎮🗺️`n" -ForegroundColor Green
