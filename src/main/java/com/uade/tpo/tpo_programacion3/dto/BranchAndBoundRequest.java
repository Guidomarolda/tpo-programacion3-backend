package com.uade.tpo.tpo_programacion3.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class BranchAndBoundRequest {
    private String startRoom;
    private List<String> roomsToVisit;
}
