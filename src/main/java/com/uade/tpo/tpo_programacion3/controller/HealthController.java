package com.uade.tpo.tpo_programacion3.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.neo4j.driver.Driver;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/health")
public class HealthController {
    
    @Autowired
    private Driver neo4jDriver;
    
    @GetMapping
    public ResponseEntity<Map<String, Object>> healthCheck() {
        Map<String, Object> health = new HashMap<>();
        health.put("status", "UP");
        health.put("application", "Hollow Knight Map Graph API");
        health.put("description", "Graph algorithms implementation for Hollow Knight map");
        
        return ResponseEntity.ok(health);
    }
    
    @GetMapping("/neo4j")
    public ResponseEntity<Map<String, Object>> neo4jConnection() {
        Map<String, Object> response = new HashMap<>();
        
        try {
            neo4jDriver.verifyConnectivity();
            response.put("status", "CONNECTED");
            response.put("message", "Neo4j connection is healthy");
            response.put("database", "neo4j");
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            response.put("status", "DISCONNECTED");
            response.put("message", "Failed to connect to Neo4j");
            response.put("error", e.getMessage());
            return ResponseEntity.status(503).body(response);
        }
    }
}
