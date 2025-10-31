# 🎮 Hollow Knight Map - Graph Algorithms API

## 📋 Descripción
Sistema de grafos basado en el mapa de Hollow Knight que implementa algoritmos clásicos de teoría de grafos, programación dinámica, divide y vencerás, backtracking y branch & bound.

**Trabajo Práctico Obligatorio - Programación III - UADE 2025**

## 🛠️ Tecnologías
- **Java 17**
- **Spring Boot 3.5.7**
- **Neo4j** (Base de datos de grafos)
- **Maven 3.9.11**
- **Lombok**

## 🗺️ Modelo de Datos

### Room (Habitación)
Nodo del grafo que representa una habitación del mapa de Hollow Knight.

**Propiedades:**
- `id`: Long (generado automáticamente)
- `name`: String (nombre de la habitación)
- `area`: String (área del mapa donde se encuentra)
- `isFastTravel`: Boolean (indica si es un punto de viaje rápido)

**Relaciones:**
- `CONNECTS_TO`: Relación no dirigida entre habitaciones conectadas
- Los puntos de viaje rápido se conectan automáticamente entre sí

## 🚀 Instalación y Configuración

### 1. Requisitos Previos
- Java JDK 17+
- Neo4j Desktop instalado y configurado
- Maven (incluido con wrapper)

### 2. Configurar Neo4j
1. Abrir Neo4j Desktop
2. Crear una instance local
3. Configurar password: `12345678`
4. Iniciar la instance (debe estar RUNNING)

### 3. Iniciar la Aplicación
```powershell
.\mvnw.cmd spring-boot:run
```

La API estará disponible en: `http://localhost:8080`

## 📡 Endpoints de la API

### 🏠 Health Check

#### Verificar estado de la aplicación
```
GET /api/health
```

#### Verificar conexión con Neo4j
```
GET /api/health/neo4j
```

---

### 🏰 Gestión de Habitaciones (CRUD)

#### Listar todas las habitaciones
```
GET /api/rooms
```

#### Obtener habitación por ID
```
GET /api/rooms/{id}
```

#### Obtener habitación por nombre
```
GET /api/rooms/name/{name}
```

#### Obtener habitaciones por área
```
GET /api/rooms/area/{area}
```

#### Obtener puntos de viaje rápido
```
GET /api/rooms/fast-travel
```

#### Crear habitación
```
POST /api/rooms
Content-Type: application/json

{
  "name": "Forgotten Crossroads",
  "area": "Crossroads",
  "isFastTravel": false
}
```

#### Actualizar habitación
```
PUT /api/rooms/{id}
Content-Type: application/json

{
  "name": "Dirtmouth",
  "area": "Dirtmouth",
  "isFastTravel": true
}
```

#### Eliminar habitación
```
DELETE /api/rooms/{id}
```

#### Contar habitaciones
```
GET /api/rooms/count
```

---

### 🔗 Gestión de Conexiones

#### Crear conexión entre habitaciones
```
POST /api/rooms/connections
Content-Type: application/json

{
  "roomId1": 0,
  "roomId2": 1
}
```

#### Eliminar conexión
```
DELETE /api/rooms/connections
Content-Type: application/json

{
  "roomId1": 0,
  "roomId2": 1
}
```

#### Conectar todos los puntos de viaje rápido
```
POST /api/rooms/fast-travel/connect-all
```

#### Contar conexiones totales
```
GET /api/rooms/connections/count
```

---

### 🧹 Administración

#### Limpiar toda la base de datos
```
DELETE /api/rooms/clear
```

---

### 🧮 Algoritmos de Grafos

#### 1. BFS (Breadth-First Search)
Búsqueda en anchura - Encuentra el camino más corto en grafos no ponderados.

```
GET /api/algorithms/bfs?start=Dirtmouth&end=City of Tears
```

**Respuesta:**
```json
{
  "path": ["Dirtmouth", "Forgotten Crossroads", "City of Tears"],
  "distance": 2,
  "algorithm": "BFS",
  "executionTimeMs": 5
}
```

---

#### 2. DFS (Depth-First Search)
Búsqueda en profundidad - Explora el grafo hasta el final antes de retroceder.

```
GET /api/algorithms/dfs?start=Dirtmouth&end=Greenpath
```

**Respuesta:**
```json
{
  "path": ["Dirtmouth", "Forgotten Crossroads", "Greenpath"],
  "distance": 2,
  "algorithm": "DFS",
  "executionTimeMs": 3
}
```

---

#### 3. Dijkstra
Encuentra el camino más corto en grafos ponderados (en nuestro caso, todas las aristas tienen peso 1).

```
GET /api/algorithms/dijkstra?start=Dirtmouth&end=Crystal Peak
```

**Respuesta:**
```json
{
  "path": ["Dirtmouth", "Forgotten Crossroads", "Crystal Peak"],
  "distance": 2,
  "algorithm": "Dijkstra",
  "executionTimeMs": 4
}
```

---

#### 4. Prim - Minimum Spanning Tree
Encuentra el árbol de expansión mínima usando el algoritmo de Prim.

```
GET /api/algorithms/prim
```

**Respuesta:**
```json
{
  "edges": [
    {"from": "Dirtmouth", "to": "Forgotten Crossroads", "weight": 1},
    {"from": "Forgotten Crossroads", "to": "Greenpath", "weight": 1}
  ],
  "totalWeight": 2,
  "algorithm": "Prim",
  "executionTimeMs": 8
}
```

---

#### 5. Kruskal - Minimum Spanning Tree
Encuentra el árbol de expansión mínima usando el algoritmo de Kruskal.

```
GET /api/algorithms/kruskal
```

**Respuesta:**
```json
{
  "edges": [
    {"from": "Dirtmouth", "to": "Forgotten Crossroads", "weight": 1},
    {"from": "Forgotten Crossroads", "to": "City of Tears", "weight": 1}
  ],
  "totalWeight": 2,
  "algorithm": "Kruskal",
  "executionTimeMs": 7
}
```

---

#### 6. Greedy - Graph Coloring
Colorea el grafo usando un algoritmo greedy (asigna el menor color disponible).

```
GET /api/algorithms/greedy-coloring
```

**Respuesta:**
```json
{
  "edges": [
    {"from": "Dirtmouth", "to": "Color", "weight": 0},
    {"from": "Forgotten Crossroads", "to": "Color", "weight": 1},
    {"from": "Greenpath", "to": "Color", "weight": 0}
  ],
  "totalWeight": 3,
  "algorithm": "Greedy Coloring",
  "executionTimeMs": 6
}
```

---

#### 7. Dynamic Programming - All Paths
Encuentra todos los caminos posibles usando programación dinámica con memoization.

```
GET /api/algorithms/dynamic-programming?start=Dirtmouth&end=Greenpath
```

**Respuesta:**
```json
{
  "path": ["Dirtmouth", "Forgotten Crossroads", "Greenpath"],
  "distance": 2,
  "algorithm": "Dynamic Programming (found 3 paths)",
  "executionTimeMs": 12
}
```

---

#### 8. Backtracking - Hamiltonian Path
Encuentra un camino hamiltoniano (visita todos los nodos exactamente una vez).

```
GET /api/algorithms/hamiltonian-path?start=Dirtmouth
```

**Respuesta:**
```json
{
  "path": ["Dirtmouth", "Forgotten Crossroads", "Greenpath", "City of Tears"],
  "distance": 3,
  "algorithm": "Hamiltonian Path (Backtracking)",
  "executionTimeMs": 25
}
```

---

#### 9. Branch and Bound - Optimal Visit Order
Encuentra el orden óptimo para visitar un conjunto de habitaciones (problema del viajante).

```
POST /api/algorithms/branch-and-bound
Content-Type: application/json

{
  "startRoom": "Dirtmouth",
  "roomsToVisit": ["Greenpath", "City of Tears", "Crystal Peak"]
}
```

**Respuesta:**
```json
{
  "path": ["Dirtmouth", "Forgotten Crossroads", "Greenpath", "City of Tears", "Crystal Peak"],
  "distance": 6,
  "algorithm": "Branch and Bound",
  "executionTimeMs": 45
}
```

---

#### 10. QuickSort - Ordenar Habitaciones
Ordena las habitaciones por nombre alfabéticamente usando QuickSort.

```
GET /api/algorithms/quicksort
```

**Respuesta:**
```json
{
  "sortedRooms": ["City of Tears", "Crystal Peak", "Dirtmouth", "Forgotten Crossroads", "Greenpath"],
  "algorithm": "QuickSort",
  "executionTimeMs": 2,
  "comparisons": 8
}
```

---

#### 11. MergeSort - Ordenar Habitaciones
Ordena las habitaciones por nombre alfabéticamente usando MergeSort.

```
GET /api/algorithms/mergesort
```

**Respuesta:**
```json
{
  "sortedRooms": ["City of Tears", "Crystal Peak", "Dirtmouth", "Forgotten Crossroads", "Greenpath"],
  "algorithm": "MergeSort",
  "executionTimeMs": 3,
  "comparisons": 7
}
```

---

## 📝 Ejemplos de Uso Completo

### Ejemplo 1: Crear el mapa básico de Hollow Knight

```powershell
# Limpiar base de datos
Invoke-RestMethod -Uri http://localhost:8080/api/rooms/clear -Method DELETE

# Crear habitaciones
$dirtmouth = Invoke-RestMethod -Uri http://localhost:8080/api/rooms -Method POST -ContentType "application/json" -Body '{"name":"Dirtmouth","area":"Dirtmouth","isFastTravel":true}'

$crossroads = Invoke-RestMethod -Uri http://localhost:8080/api/rooms -Method POST -ContentType "application/json" -Body '{"name":"Forgotten Crossroads","area":"Crossroads","isFastTravel":false}'

$greenpath = Invoke-RestMethod -Uri http://localhost:8080/api/rooms -Method POST -ContentType "application/json" -Body '{"name":"Greenpath","area":"Greenpath","isFastTravel":false}'

$cityOfTears = Invoke-RestMethod -Uri http://localhost:8080/api/rooms -Method POST -ContentType "application/json" -Body '{"name":"City of Tears","area":"City of Tears","isFastTravel":true}'

# Crear conexiones
Invoke-RestMethod -Uri http://localhost:8080/api/rooms/connections -Method POST -ContentType "application/json" -Body '{"roomId1":0,"roomId2":1}'

Invoke-RestMethod -Uri http://localhost:8080/api/rooms/connections -Method POST -ContentType "application/json" -Body '{"roomId1":1,"roomId2":2}'

Invoke-RestMethod -Uri http://localhost:8080/api/rooms/connections -Method POST -ContentType "application/json" -Body '{"roomId1":1,"roomId2":3}'

# Ejecutar BFS
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/bfs?start=Dirtmouth&end=City of Tears" -Method GET
```

### Ejemplo 2: Probar todos los algoritmos

```powershell
# BFS
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/bfs?start=Dirtmouth&end=Greenpath" -Method GET

# DFS
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/dfs?start=Dirtmouth&end=City of Tears" -Method GET

# Dijkstra
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/dijkstra?start=Dirtmouth&end=Greenpath" -Method GET

# Prim
Invoke-RestMethod -Uri http://localhost:8080/api/algorithms/prim -Method GET

# Kruskal
Invoke-RestMethod -Uri http://localhost:8080/api/algorithms/kruskal -Method GET

# Greedy Coloring
Invoke-RestMethod -Uri http://localhost:8080/api/algorithms/greedy-coloring -Method GET

# QuickSort
Invoke-RestMethod -Uri http://localhost:8080/api/algorithms/quicksort -Method GET

# MergeSort
Invoke-RestMethod -Uri http://localhost:8080/api/algorithms/mergesort -Method GET
```

---

## 🎯 Algoritmos Implementados

| Categoría | Algoritmo | Complejidad | Endpoint |
|-----------|-----------|-------------|----------|
| **Recorrido** | BFS | O(V + E) | `/api/algorithms/bfs` |
| **Recorrido** | DFS | O(V + E) | `/api/algorithms/dfs` |
| **Camino más corto** | Dijkstra | O((V + E) log V) | `/api/algorithms/dijkstra` |
| **MST** | Prim | O(E log V) | `/api/algorithms/prim` |
| **MST** | Kruskal | O(E log E) | `/api/algorithms/kruskal` |
| **Greedy** | Graph Coloring | O(V + E) | `/api/algorithms/greedy-coloring` |
| **Prog. Dinámica** | All Paths | O(V! * V) | `/api/algorithms/dynamic-programming` |
| **Backtracking** | Hamiltonian Path | O(V!) | `/api/algorithms/hamiltonian-path` |
| **Branch & Bound** | TSP-like | O(V!) | `/api/algorithms/branch-and-bound` |
| **Divide y Vencerás** | QuickSort | O(n log n) avg | `/api/algorithms/quicksort` |
| **Divide y Vencerás** | MergeSort | O(n log n) | `/api/algorithms/mergesort` |

---

## 🏗️ Arquitectura del Proyecto

```
src/main/java/com/uade/tpo/tpo_programacion3/
├── controller/
│   ├── AlgorithmController.java    → Endpoints de algoritmos
│   ├── RoomController.java         → CRUD de habitaciones
│   └── HealthController.java       → Health checks
├── service/
│   ├── RoomService.java            → Interface de gestión
│   ├── GraphAlgorithmService.java  → Interface de algoritmos
│   └── impl/
│       ├── RoomServiceImpl.java    → Implementación de gestión
│       └── GraphAlgorithmServiceImpl.java → Todos los algoritmos
├── repository/
│   └── RoomRepository.java         → Acceso a Neo4j
├── entity/
│   └── Room.java                   → Nodo del grafo
├── dto/
│   ├── RoomDTO.java
│   ├── CreateRoomRequest.java
│   ├── ConnectionRequest.java
│   ├── PathResult.java
│   ├── GraphResult.java
│   ├── SortResult.java
│   ├── EdgeDTO.java
│   └── BranchAndBoundRequest.java
└── exception/
    ├── ResourceNotFoundException.java
    └── GlobalExceptionHandler.java
```

---

## 🧪 Visualización en Neo4j Browser

1. Abrir Neo4j Browser: `http://localhost:7474`
2. Conectar con password: `12345678`
3. Ejecutar queries Cypher:

```cypher
// Ver todas las habitaciones
MATCH (r:Room) RETURN r

// Ver el grafo completo con conexiones
MATCH (r1:Room)-[:CONNECTS_TO]-(r2:Room)
RETURN r1, r2

// Ver puntos de viaje rápido
MATCH (r:Room {isFastTravel: true})
RETURN r
```

---

## 🐛 Troubleshooting

### Error: Connection refused
- **Solución**: Verificar que Neo4j Desktop esté corriendo (punto verde)

### Error: Authentication failed
- **Solución**: Verificar password en `application.properties`

### Error: Port 8080 already in use
- **Solución**: Cambiar puerto en `application.properties`:
  ```properties
  server.port=8081
  ```

---

## 👥 Autor
**UADE - Programación III - 2025**

## 📄 Licencia
Trabajo Práctico Académico
