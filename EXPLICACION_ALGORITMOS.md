# Explicación de Algoritmos Implementados

Este documento explica qué hace cada algoritmo implementado en el proyecto y cómo funciona en el contexto del mapa de Hollow Knight.

---

## 📊 Índice
1. [Algoritmos de Recorrido](#algoritmos-de-recorrido)
2. [Algoritmos de Camino Mínimo](#algoritmos-de-camino-mínimo)
3. [Algoritmos de Árbol de Expansión Mínima](#algoritmos-de-árbol-de-expansión-mínima)
4. [Algoritmos Greedy](#algoritmos-greedy)
5. [Programación Dinámica](#programación-dinámica)
6. [Backtracking](#backtracking)
7. [Branch and Bound](#branch-and-bound)
8. [Algoritmos de Ordenamiento](#algoritmos-de-ordenamiento)

---

## Algoritmos de Recorrido

### 1. BFS (Breadth-First Search) - Búsqueda en Amplitud

**¿Qué hace?**
Explora el grafo "por niveles", visitando primero todos los nodos vecinos directos, luego los vecinos de los vecinos, y así sucesivamente.

**¿Cómo funciona en el código?**
```java
public PathResult bfs(String startRoomName)
```

1. Usa una **Cola (Queue)** para mantener el orden de visita
2. Marca cada sala como visitada para no repetirla
3. Visita primero las salas más cercanas al inicio

**Ejemplo con Hollow Knight:**
- Inicio: `Dirtmouth`
- Nivel 1: `King's Pass`, `Howling Cliffs` (vecinos directos)
- Nivel 2: `Forgotten Crossroads` (vecinos de King's Pass)
- Nivel 3: `Greenpath`, `City of Tears`, `Crystal Peak`, etc.

**¿Para qué sirve?**
- Encontrar el camino más corto en grafos no ponderados
- Explorar todas las áreas alcanzables desde un punto de partida
- Ver "qué tan lejos" está cada sala del inicio

**Complejidad:** O(V + E) donde V = nodos, E = conexiones

---

### 2. DFS (Depth-First Search) - Búsqueda en Profundidad

**¿Qué hace?**
Explora el grafo "en profundidad", siguiendo un camino lo más lejos posible antes de retroceder.

**¿Cómo funciona en el código?**
```java
public PathResult dfs(String startRoomName)
private void dfsHelper(Room current, Set<Room> visited, List<Room> path)
```

1. Usa **recursión** (o una pila implícita)
2. Explora completamente una rama antes de pasar a la siguiente
3. Retrocede (backtrack) cuando llega a un callejón sin salida

**Ejemplo con Hollow Knight:**
- Inicio: `Dirtmouth`
- Va a `King's Pass`
- Va a `Forgotten Crossroads`
- Va a `Greenpath`
- Va a `Fog Canyon`
- Va a `Queen's Gardens`
- Retrocede y explora otras ramas

**¿Para qué sirve?**
- Detectar ciclos en el grafo
- Generar todas las rutas posibles
- Explorar laberintos o mapas complejos

**Complejidad:** O(V + E)

---

## Algoritmos de Camino Mínimo

### 3. Dijkstra - Camino más corto con pesos

**¿Qué hace?**
Encuentra el camino más corto entre dos puntos, considerando el "peso" o "costo" de cada conexión.

**¿Cómo funciona en el código?**
```java
public PathResult dijkstra(String startRoomName, String endRoomName)
```

1. Usa una **Cola de Prioridad** para elegir siempre el nodo con menor distancia
2. Mantiene un mapa de distancias desde el origen
3. Actualiza distancias cuando encuentra un camino mejor
4. Guarda el nodo "padre" de cada sala para reconstruir el camino

**Ejemplo con Hollow Knight:**
Encontrar el camino de `Dirtmouth` a `The Abyss`:
- Distancia inicial: Dirtmouth = 0, todos los demás = ∞
- Explora: King's Pass (dist=1), Forgotten Crossroads (dist=2)
- Continúa: City of Tears (dist=3), Royal Waterways (dist=4)
- Llega: Ancient Basin (dist=5), The Abyss (dist=6)

**Resultado:** `Dirtmouth → King's Pass → Forgotten Crossroads → City of Tears → Royal Waterways → Ancient Basin → The Abyss`

**¿Para qué sirve?**
- GPS / Navegación (encontrar ruta más corta)
- Planificación de rutas en juegos
- Redes de telecomunicaciones

**Complejidad:** O((V + E) log V) con Priority Queue

**Nota:** En este proyecto, todas las conexiones tienen peso = 1, por lo que es equivalente a BFS.

---

## Algoritmos de Árbol de Expansión Mínima

### 4. Prim - Árbol de Expansión Mínima

**¿Qué hace?**
Crea un "árbol" que conecta todos los nodos con el mínimo costo total, sin formar ciclos.

**¿Cómo funciona en el código?**
```java
public GraphResult prim()
```

1. Empieza desde un nodo arbitrario (el primero)
2. Usa una **Cola de Prioridad** para elegir la conexión más barata
3. Va agregando nodos uno por uno al árbol
4. Evita crear ciclos

**Ejemplo con Hollow Knight:**
Si quisieras construir un sistema de túneles que conecte todas las áreas con el mínimo de excavación:
- Inicio: `Fungal Wastes`
- Agrega: conexión a `Deepnest` (costo 1)
- Agrega: conexión a `Queen's Gardens` (costo 1)
- Continúa hasta conectar las 18 áreas con solo 17 conexiones

**Resultado:** Un grafo sin ciclos que conecta todo con costo mínimo.

**¿Para qué sirve?**
- Diseño de redes (electricidad, internet, carreteras)
- Minimizar costos de conexión
- Clustering y análisis de datos

**Complejidad:** O((V + E) log V)

---

### 5. Kruskal - Árbol de Expansión Mínima (alternativo)

**¿Qué hace?**
Lo mismo que Prim, pero con un enfoque diferente: ordena todas las conexiones y las agrega de menor a mayor.

**¿Cómo funciona en el código?**
```java
public GraphResult kruskal()
private class UnionFind // Estructura auxiliar
```

1. Ordena **todas las conexiones** por peso (de menor a mayor)
2. Usa **Union-Find** para detectar si agregar una conexión crea un ciclo
3. Va agregando conexiones que no formen ciclos

**Diferencia con Prim:**
- Prim crece desde un nodo
- Kruskal puede tener múltiples "islas" que luego conecta

**Union-Find (estructura auxiliar):**
- Agrupa nodos en "conjuntos" o "componentes"
- Operaciones: `find()` (¿a qué conjunto pertenece?) y `union()` (unir dos conjuntos)

**¿Para qué sirve?**
- Igual que Prim, pero más eficiente para grafos densos
- Detectar componentes conexas
- Análisis de redes sociales

**Complejidad:** O(E log E) por el ordenamiento

---

## Algoritmos Greedy

### 6. Greedy Coloring - Coloración de Grafos

**¿Qué hace?**
Asigna "colores" a cada nodo de forma que nodos conectados tengan colores diferentes, usando el mínimo número de colores posible.

**¿Cómo funciona en el código?**
```java
public GraphResult greedyColoring()
```

1. Recorre los nodos uno por uno
2. Para cada nodo, busca el color más bajo que no usen sus vecinos
3. Asigna ese color

**Ejemplo con Hollow Knight:**
Imagina que querés asignar "zonas de patrulla" a diferentes enemigos:
- `Dirtmouth`: Color 0 (Rojo)
- `King's Pass`: Color 1 (Azul) - porque está conectado a Dirtmouth
- `Forgotten Crossroads`: Color 0 (Rojo) - puede reusar el color porque no está directamente conectado a Dirtmouth
- etc.

**¿Para qué sirve?**
- Asignación de frecuencias en redes (WiFi, radio)
- Planificación de horarios (clases, exámenes)
- Mapas geográficos (países vecinos con colores distintos)
- Asignación de registros en compiladores

**Complejidad:** O(V + E)

**Nota:** Este algoritmo es "greedy" (voraz) porque elige la mejor opción en cada momento sin mirar hacia adelante, NO garantiza el mínimo absoluto de colores.

---

## Programación Dinámica

### 7. Dynamic Programming Paths - Contar todos los caminos

**¿Qué hace?**
Cuenta **todos los caminos posibles** entre dos puntos, usando memoización para no recalcular.

**¿Cómo funciona en el código?**
```java
public PathResult dynamicProgrammingPaths(String startRoomName, String endRoomName)
private int dpFindAllPaths(Room current, Room target, Set<Room> visited, Map<String, Integer> memo)
```

1. Usa **memoización** (guardar resultados previos)
2. Para cada nodo, suma los caminos de todos sus vecinos
3. Evita ciclos con un conjunto de visitados
4. Guarda resultados en un mapa para no recalcular

**Ejemplo con Hollow Knight:**
¿Cuántas rutas diferentes hay de `Dirtmouth` a `City of Tears`?
- Ruta 1: Dirtmouth → King's Pass → Forgotten Crossroads → City of Tears
- Ruta 2: Dirtmouth → Viaje Rápido → City of Tears
- Ruta 3: Dirtmouth → King's Pass → Forgotten Crossroads → Resting Grounds → City of Tears
- etc.

**Resultado:** Total de caminos posibles

**¿Para qué sirve?**
- Contar posibilidades en problemas combinatorios
- Análisis de redundancia en redes
- Optimización de decisiones secuenciales

**Complejidad:** O(V + E) con memoización (sin memoización sería exponencial)

---

## Backtracking

### 8. Hamiltonian Path - Camino que visita todos los nodos

**¿Qué hace?**
Busca un camino que visite **todos los nodos exactamente una vez**, sin repetir ninguno.

**¿Cómo funciona en el código?**
```java
public PathResult hamiltonianPath(String startRoomName)
private boolean hamiltonianPathHelper(Room current, Set<Room> visited, List<Room> path, int totalRooms)
```

1. Intenta construir un camino visitando cada nodo
2. Si llega a un punto sin salida, **retrocede** (backtrack)
3. Prueba otras alternativas hasta encontrar una solución o agotar opciones

**Ejemplo con Hollow Knight:**
¿Podés hacer un recorrido que visite todas las 18 áreas exactamente una vez?
- Inicio: `Dirtmouth`
- Intenta: `Dirtmouth → King's Pass → Forgotten Crossroads → Greenpath...`
- Si no funciona, retrocede e intenta otra ruta

**¿Para qué sirve?**
- Problema del viajante (TSP simplificado)
- Planificación de rutas de entrega
- Puzzles y juegos

**Complejidad:** O(V!) en el peor caso (factorial, muy costoso)

**Nota:** Este es un problema NP-completo, puede no encontrar solución si el grafo no tiene un camino hamiltoniano.

---

## Branch and Bound

### 9. Branch and Bound - Optimización con poda

**¿Qué hace?**
Encuentra el camino óptimo explorando posibilidades de forma inteligente, "podando" (descartando) ramas que no pueden mejorar la mejor solución actual.

**¿Cómo funciona en el código?**
```java
public PathResult branchAndBound(BranchAndBoundRequest request)
```

1. Explora el árbol de posibilidades (como backtracking)
2. Mantiene un registro del **mejor costo encontrado hasta ahora**
3. **Poda** ramas cuando el costo parcial ya supera el mejor costo
4. Actualiza la mejor solución cuando encuentra una mejor

**Ejemplo con Hollow Knight:**
Encontrar el camino óptimo visitando múltiples áreas objetivo:
- Inicio: `Dirtmouth`
- Objetivos: `City of Tears`, `The Abyss`, `Queen's Gardens`
- Explora: Dirtmouth → King's Pass → ... (costo parcial = 3)
- Si ya encontró una ruta con costo 10, y esta rama ya va en 11, **descarta esta rama**
- Continúa buscando en otras ramas prometedoras

**¿Para qué sirve?**
- Optimización combinatoria
- Problema del viajante (TSP)
- Planificación de rutas con múltiples paradas
- Problemas de scheduling

**Complejidad:** Variable, pero mejor que fuerza bruta gracias a la poda

---

## Algoritmos de Ordenamiento

### 10. QuickSort - Ordenamiento rápido

**¿Qué hace?**
Ordena una lista usando el paradigma **Divide y Vencerás**.

**¿Cómo funciona en el código?**
```java
public SortResult quickSort()
private void quickSortHelper(List<String> list, int low, int high, AtomicInteger comparisons)
```

1. Elige un **pivote** (elemento de referencia)
2. **Particiona** la lista: elementos menores a la izquierda, mayores a la derecha
3. **Recursivamente** ordena cada mitad
4. Cuenta las comparaciones realizadas

**Ejemplo con Hollow Knight:**
Lista de áreas: `[Greenpath, Dirtmouth, City of Tears, Ancient Basin]`
1. Pivote: `Dirtmouth`
2. Partición: `[City of Tears, Ancient Basin]` | `Dirtmouth` | `[Greenpath]`
3. Ordena cada sublista recursivamente
4. Resultado: `[Ancient Basin, City of Tears, Dirtmouth, Greenpath]`

**¿Para qué sirve?**
- Ordenar nombres alfabéticamente
- Organizar datos antes de búsquedas
- Base de muchos algoritmos

**Complejidad:** 
- Promedio: O(n log n)
- Peor caso: O(n²) (raro con buen pivote)

---

### 11. MergeSort - Ordenamiento por mezcla

**¿Qué hace?**
Ordena una lista dividiendo en mitades, ordenando cada mitad, y mezclándolas.

**¿Cómo funciona en el código?**
```java
public SortResult mergeSort()
private void mergeSortHelper(List<String> list, int left, int right, AtomicInteger comparisons)
private void merge(List<String> list, int left, int mid, int right, AtomicInteger comparisons)
```

1. **Divide** la lista en dos mitades
2. **Ordena** cada mitad recursivamente
3. **Mezcla** las dos mitades ordenadas
4. Cuenta las comparaciones

**Ejemplo con Hollow Knight:**
Lista: `[Greenpath, Dirtmouth, City of Tears, Ancient Basin]`
1. Divide: `[Greenpath, Dirtmouth]` y `[City of Tears, Ancient Basin]`
2. Divide más: `[Greenpath]` `[Dirtmouth]` `[City of Tears]` `[Ancient Basin]`
3. Mezcla: `[Dirtmouth, Greenpath]` y `[Ancient Basin, City of Tears]`
4. Mezcla final: `[Ancient Basin, City of Tears, Dirtmouth, Greenpath]`

**Diferencia con QuickSort:**
- MergeSort es **estable** (mantiene el orden relativo de elementos iguales)
- MergeSort tiene **O(n log n) garantizado** (QuickSort puede ser O(n²))
- MergeSort usa más memoria (necesita arrays auxiliares)

**¿Para qué sirve?**
- Igual que QuickSort, pero con garantía de rendimiento
- Ordenamiento externo (archivos grandes en disco)
- Cuando el orden estable es importante

**Complejidad:** O(n log n) siempre

---

## 📚 Resumen Comparativo

| Algoritmo | Tipo | Complejidad | Uso Principal |
|-----------|------|-------------|---------------|
| BFS | Recorrido | O(V+E) | Camino más corto (sin pesos) |
| DFS | Recorrido | O(V+E) | Exploración profunda, ciclos |
| Dijkstra | Camino Mínimo | O((V+E)logV) | Camino más corto (con pesos) |
| Prim | MST | O((V+E)logV) | Árbol expansión mínima |
| Kruskal | MST | O(ElogE) | Árbol expansión mínima |
| Greedy Coloring | Greedy | O(V+E) | Coloración de grafos |
| Dynamic Programming | DP | O(V+E) | Contar caminos |
| Hamiltonian Path | Backtracking | O(V!) | Visitar todos los nodos |
| Branch and Bound | Optimización | Variable | Camino óptimo con objetivos |
| QuickSort | Divide y Vencerás | O(nlogn) | Ordenamiento rápido |
| MergeSort | Divide y Vencerás | O(nlogn) | Ordenamiento estable |

---

## 🎮 Probá los Algoritmos

Ejemplos de uso con PowerShell:

```powershell
# BFS desde Dirtmouth
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/bfs?start=Dirtmouth"

# Dijkstra de Dirtmouth a The Abyss
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/dijkstra?from=Dirtmouth&to=The%20Abyss"

# Prim (árbol de expansión mínima)
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/prim"

# QuickSort (ordenar áreas alfabéticamente)
Invoke-RestMethod -Uri "http://localhost:8080/api/algorithms/quicksort"
```

---

## 📝 Notas Técnicas

### Estructura de Datos Usadas:
- **Queue** (Cola): BFS
- **Stack** (Pila implícita con recursión): DFS
- **Priority Queue** (Cola de Prioridad): Dijkstra, Prim
- **HashMap** (Mapa): Almacenar distancias, padres, memoización
- **HashSet** (Conjunto): Nodos visitados
- **UnionFind**: Kruskal

### Paradigmas de Programación:
- **Divide y Vencerás**: QuickSort, MergeSort
- **Greedy (Voraz)**: Prim, Kruskal, Greedy Coloring
- **Programación Dinámica**: Dynamic Programming Paths
- **Backtracking**: Hamiltonian Path
- **Branch and Bound**: Optimización con poda

---

## 💡 ¿Cómo Elegir el Algoritmo Correcto?

- **¿Necesitás el camino más corto?** → Dijkstra (o BFS si no hay pesos)
- **¿Querés explorar todas las posibilidades?** → DFS
- **¿Necesitás conectar todo con mínimo costo?** → Prim o Kruskal
- **¿Querés asignar recursos sin conflictos?** → Greedy Coloring
- **¿Necesitás contar todas las opciones?** → Dynamic Programming
- **¿Querés visitar todo exactamente una vez?** → Hamiltonian Path
- **¿Necesitás optimizar con múltiples objetivos?** → Branch and Bound
- **¿Necesitás ordenar datos?** → QuickSort o MergeSort

---

📅 **Última actualización:** Octubre 2025
🎮 **Proyecto:** TPO Programación 3 - Hollow Knight Graph Algorithms
