# 🎮 Hollow Knight Map - Graph Algorithms API

API REST basada en el mapa de Hollow Knight que implementa algoritmos de teoría de grafos, programación dinámica, divide y vencerás, backtracking y branch & bound sobre una base de datos Neo4j.

## 📚 Documentación Completa
Ver **[API_DOCUMENTATION.md](./API_DOCUMENTATION.md)** para la documentación completa con todos los endpoints, ejemplos y uso detallado.

## 🚀 Quick Start

### Iniciar Neo4j Desktop
1. Abrir Neo4j Desktop
2. Start instance "HollowKnightDB" (password: `12345678`)

### Iniciar la aplicación
```powershell
.\mvnw.cmd spring-boot:run
```

### Probar la API
```powershell
# Health check
Invoke-RestMethod -Uri http://localhost:8080/api/health/neo4j -Method GET

# Crear una habitación
Invoke-RestMethod -Uri http://localhost:8080/api/rooms -Method POST -ContentType "application/json" -Body '{"name":"Dirtmouth","area":"Dirtmouth","isFastTravel":true}'
```

## 🧮 Algoritmos Implementados
- ✅ BFS (Breadth-First Search)
- ✅ DFS (Depth-First Search)  
- ✅ Dijkstra (Camino más corto)
- ✅ Prim (Minimum Spanning Tree)
- ✅ Kruskal (Minimum Spanning Tree)
- ✅ Greedy (Graph Coloring)
- ✅ Dynamic Programming (All Paths)
- ✅ Backtracking (Hamiltonian Path)
- ✅ Branch and Bound (TSP-like)
- ✅ QuickSort (Divide y Vencerás)
- ✅ MergeSort (Divide y Vencerás)

## 🛠️ Stack Tecnológico
- Java 17
- Spring Boot 3.5.7
- Neo4j (Graph Database)
- Maven 3.9.11
- Lombok

## 📡 Endpoints Principales
- `/api/health` - Health checks
- `/api/rooms` - CRUD de habitaciones
- `/api/rooms/connections` - Gestión de conexiones
- `/api/algorithms/*` - 11 algoritmos implementados

---
**UADE - Programación III - 2025**