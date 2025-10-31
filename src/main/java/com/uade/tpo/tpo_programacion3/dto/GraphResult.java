package com.uade.tpo.tpo_programacion3.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class GraphResult {
    private List<EdgeDTO> edges;
    private Integer totalWeight;
    private String algorithm;
    private Long executionTimeMs;
}
