package com.example.mscmd.clients.dto;


import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDate;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class DisponibiliteClientDTO {

    private Long id;
    private Long platId;
    private LocalDate date;
    private Integer quantitePrevue;
    private Integer quantiteReservee;
    private Integer quantiteRecommandee;
    private Integer quantiteValidee;
}
