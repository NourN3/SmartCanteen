package com.example.msavailability.controllers;

import com.example.msavailability.entities.EvenementCommande;
import com.example.msavailability.repositories.EvenementCommandeRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/evenements-commandes")
@RequiredArgsConstructor
public class EvenementCommandeController {

    private final EvenementCommandeRepository evenementCommandeRepository;

    // Consulter tous les événements de commandes reçus via RabbitMQ.
    @GetMapping
    public List<EvenementCommande> getAllEvenements() {
        return evenementCommandeRepository.findAll();
    }

    // Consulter les événements liés à une commande précise.
    @GetMapping("/commande/{commandeId}")
    public List<EvenementCommande> getByCommandeId(
            @PathVariable Long commandeId) {
        return evenementCommandeRepository.findByCommandeId(commandeId);
    }
}