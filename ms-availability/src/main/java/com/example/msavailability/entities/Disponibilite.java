package com.example.msavailability.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import java.time.LocalDate;

@Entity
@Table(name = "disponibilite",
        uniqueConstraints = {
                @UniqueConstraint(columnNames = {"plat_id", "date"})
        })
@Getter
@Setter
@NoArgsConstructor
public class Disponibilite {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "plat_id", nullable = false)
    private Long platId;

    @Column(nullable = false)
    private LocalDate date;

    @Column(nullable = false)
    private Integer quantitePrevue;

    @Column(nullable = false)
    private Integer quantiteReservee = 0;

    @Column(nullable = false)
    private Integer quantiteValidee;

    @Column(nullable = false)
    private Integer quantiteRecommandee = 0;
}