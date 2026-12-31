package com.example.mscmd.controllers;

import com.example.mscmd.dto.CommandeRequestDTO;
import com.example.mscmd.dto.CommandeResponseDTO;
import com.example.mscmd.services.CommandeService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import io.swagger.v3.oas.annotations.Parameter;

import java.util.List;

@RestController
@RequestMapping("/api/commandes")
@RequiredArgsConstructor
public class CommandeController {

    private final CommandeService commandeService;

    // Créer une commande
    @PostMapping
    public CommandeResponseDTO creerCommande(
            @RequestParam Long clientId,
            @Valid @RequestBody CommandeRequestDTO request) {

        return commandeService.creerCommande(clientId, request);
    }

    // Consulter une commande par son ID
    @GetMapping("/{id}")
    public CommandeResponseDTO getCommandeById(
            @PathVariable Long id,

            @Parameter(hidden = true)
            @RequestHeader("X-Auth-User-Id") Long userId,

            @Parameter(hidden = true)
            @RequestHeader("X-Auth-Role") String role) {

        return commandeService.getCommandeById(id, userId, role);
    }
    // Consulter les commandes d'un client
    @GetMapping("/client/{clientId}")
    public List<CommandeResponseDTO> getCommandesByClient(
            @PathVariable Long clientId,

            @Parameter(hidden = true)
            @RequestHeader("X-Auth-User-Id") Long userId,

            @Parameter(hidden = true)
            @RequestHeader("X-Auth-Role") String role) {

        return commandeService.getCommandesByClient(
                clientId, userId, role
        );
    }

    // Consulter toutes les commandes (ADMIN)
    @GetMapping
    public List<CommandeResponseDTO> getAllCommandes() {

        return commandeService.getAllCommandes();
    }

    // Annuler une commande
    @PutMapping("/{id}/annuler")
    public CommandeResponseDTO annulerCommande(
            @PathVariable Long id,
            @Parameter(hidden = true)
            @RequestHeader("X-Auth-User-Id") Long userId,

            @Parameter(hidden = true)
            @RequestHeader("X-Auth-Role") String role) {

        return commandeService.annulerCommande(id, userId, role);
    }

    // Vérifier si un menu est encore commandable
    @GetMapping("/menu/{menuId}/commandable")
    public boolean estCommandable(@PathVariable Long menuId) {
        return commandeService.estCommandable(menuId);
    }
}
