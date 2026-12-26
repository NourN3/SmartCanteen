package com.example.msavailability.entities;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "evenement_commande")
@Getter
@Setter
@NoArgsConstructor
public class EvenementCommande {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Identifiant de la commande provenant de commande-service.
    // Il s'agit d'un identifiant logique, pas d'une clé étrangère.
    @Column(name = "commande_id", nullable = false)
    private Long commandeId;

    // Identifiant du client ayant passé la commande.
    @Column(name = "client_id", nullable = false)
    private Long clientId;

    // Date à laquelle le client doit retirer sa commande.
    @Column(name = "date_retrait", nullable = false)
    private LocalDate dateRetrait;

    // Date et heure auxquelles ms-availability a reçu l'événement.
    @Column(name = "date_reception", nullable = false)
    private LocalDateTime dateReception;
}