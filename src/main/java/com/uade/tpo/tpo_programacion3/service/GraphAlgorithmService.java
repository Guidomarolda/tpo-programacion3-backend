package com.uade.tpo.tpo_programacion3.service;

import com.uade.tpo.tpo_programacion3.dto.*;

import java.util.List;

public interface GraphAlgorithmService {
    
    // Graph Traversal Algorithms
    PathResult bfs(String startRoomName, String endRoomName);
    PathResult dfs(String startRoomName, String endRoomName);
    
    // Shortest Path Algorithm
    PathResult dijkstra(String startRoomName, String endRoomName);
    
    // Minimum Spanning Tree Algorithms
    GraphResult prim();
    GraphResult kruskal();
    
    // Greedy Algorithm Example (coloring problem)
    GraphResult greedyColoring();
    
    // Dynamic Programming (find all paths with memoization)
    PathResult dynamicProgrammingPaths(String startRoomName, String endRoomName);
    
    // Backtracking (find hamiltonian path)
    PathResult hamiltonianPath(String startRoomName);
    
    // Branch and Bound (optimal room visit order)
    PathResult branchAndBound(String startRoomName, List<String> roomsToVisit);
    
    // Sorting Algorithms (sort rooms by name)
    SortResult quickSort();
    SortResult mergeSort();
}
