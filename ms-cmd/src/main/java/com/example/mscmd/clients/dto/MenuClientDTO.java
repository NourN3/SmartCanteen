package com.example.mscmd.clients.dto;


import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDate;
import java.util.List;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class MenuClientDTO {

    private Long id;
    private LocalDate date;
    private String titre;
    private String statut;
    private List<PlatClientDTO> plats;
}
