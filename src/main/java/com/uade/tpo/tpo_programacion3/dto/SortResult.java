package com.uade.tpo.tpo_programacion3.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class SortResult {
    private List<String> sortedRooms;
    private String algorithm;
    private Long executionTimeMs;
    private Integer comparisons;
}
