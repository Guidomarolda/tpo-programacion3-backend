package com.uade.tpo.tpo_programacion3.controller;

import com.uade.tpo.tpo_programacion3.dto.*;
import com.uade.tpo.tpo_programacion3.service.GraphAlgorithmService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Controller para ejecutar algoritmos sobre el grafo del mapa de Hollow Knight
 */
@RestController
@RequestMapping("/api/algorithms")
@CrossOrigin(origins = "*")
public class AlgorithmController {
    
    @Autowired
    private GraphAlgorithmService algorithmService;
    
    /**
     * GET /api/algorithms/bfs?start=X&end=Y - Breadth First Search
     * Encuentra el camino más corto en grafos no ponderados
     */
    @GetMapping("/bfs")
    public ResponseEntity<PathResult> bfs(
            @RequestParam String start,
            @RequestParam String end) {
        PathResult result = algorithmService.bfs(start, end);
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/dfs?start=X&end=Y - Depth First Search
     * Explora el grafo en profundidad
     */
    @GetMapping("/dfs")
    public ResponseEntity<PathResult> dfs(
            @RequestParam String start,
            @RequestParam String end) {
        PathResult result = algorithmService.dfs(start, end);
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/dijkstra?start=X&end=Y - Dijkstra's Algorithm
     * Encuentra el camino más corto en grafos ponderados
     */
    @GetMapping("/dijkstra")
    public ResponseEntity<PathResult> dijkstra(
            @RequestParam String start,
            @RequestParam String end) {
        PathResult result = algorithmService.dijkstra(start, end);
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/prim - Prim's Algorithm
     * Encuentra el árbol de expansión mínima (MST)
     */
    @GetMapping("/prim")
    public ResponseEntity<GraphResult> prim() {
        GraphResult result = algorithmService.prim();
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/kruskal - Kruskal's Algorithm
     * Encuentra el árbol de expansión mínima (MST)
     */
    @GetMapping("/kruskal")
    public ResponseEntity<GraphResult> kruskal() {
        GraphResult result = algorithmService.kruskal();
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/greedy-coloring - Greedy Graph Coloring
     * Asigna colores a nodos usando algoritmo greedy
     */
    @GetMapping("/greedy-coloring")
    public ResponseEntity<GraphResult> greedyColoring() {
        GraphResult result = algorithmService.greedyColoring();
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/dynamic-programming?start=X&end=Y - Dynamic Programming
     * Encuentra todos los caminos usando programación dinámica con memoization
     */
    @GetMapping("/dynamic-programming")
    public ResponseEntity<PathResult> dynamicProgramming(
            @RequestParam String start,
            @RequestParam String end) {
        PathResult result = algorithmService.dynamicProgrammingPaths(start, end);
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/hamiltonian-path?start=X - Hamiltonian Path (Backtracking)
     * Encuentra un camino que visita todos los nodos exactamente una vez
     */
    @GetMapping("/hamiltonian-path")
    public ResponseEntity<PathResult> hamiltonianPath(@RequestParam String start) {
        PathResult result = algorithmService.hamiltonianPath(start);
        return ResponseEntity.ok(result);
    }
    
    /**
     * POST /api/algorithms/branch-and-bound - Branch and Bound
     * Encuentra el orden óptimo para visitar un conjunto de habitaciones
     * Body: { "startRoom": "X", "roomsToVisit": ["Y", "Z", ...] }
     */
    @PostMapping("/branch-and-bound")
    public ResponseEntity<PathResult> branchAndBound(@RequestBody BranchAndBoundRequest request) {
        PathResult result = algorithmService.branchAndBound(
                request.getStartRoom(), 
                request.getRoomsToVisit()
        );
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/quicksort - QuickSort
     * Ordena las habitaciones por nombre usando QuickSort
     */
    @GetMapping("/quicksort")
    public ResponseEntity<SortResult> quickSort() {
        SortResult result = algorithmService.quickSort();
        return ResponseEntity.ok(result);
    }
    
    /**
     * GET /api/algorithms/mergesort - MergeSort
     * Ordena las habitaciones por nombre usando MergeSort
     */
    @GetMapping("/mergesort")
    public ResponseEntity<SortResult> mergeSort() {
        SortResult result = algorithmService.mergeSort();
        return ResponseEntity.ok(result);
    }
}
