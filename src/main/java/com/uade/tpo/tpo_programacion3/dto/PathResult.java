package com.uade.tpo.tpo_programacion3.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class PathResult {
    private List<String> path;
    private Integer distance;
    private String algorithm;
    private Long executionTimeMs;
}
