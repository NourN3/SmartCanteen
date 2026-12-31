package com.example.mscmd.services;


import com.example.mscmd.dto.CommandeRequestDTO;
import com.example.mscmd.dto.CommandeResponseDTO;

import java.util.List;

public interface CommandeService {

    CommandeResponseDTO creerCommande(Long clientId, CommandeRequestDTO request);

    // Récupérer une commande en vérifiant les droits d'accès
    CommandeResponseDTO getCommandeById(Long id, Long userId, String role);
    // Récupérer les commandes d'un client en vérifiant ses droits
    List<CommandeResponseDTO> getCommandesByClient(Long clientId, Long userId, String role);
    List<CommandeResponseDTO> getAllCommandes();

    // Annuler une commande en vérifiant les droits de l'utilisateur
    CommandeResponseDTO annulerCommande(Long id, Long userId, String role);

    boolean estCommandable(Long menuId);

    List<Long> annulerCommandesParMenu(Long menuId);
}