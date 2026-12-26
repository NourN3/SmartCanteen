package com.example.mscmd.clients;

import com.example.mscmd.clients.dto.DisponibiliteClientDTO;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import java.time.LocalDate;

@Component
public class AvailabilityClient {

    @Value("${services.internal.secret}")
    private String internalSecret;

    private String getInternalSecret() {
        return internalSecret;
    }
    private final RestClient restClient;

    public AvailabilityClient(
            RestClient.Builder builder,
            @Value("${services.availability.url}") String baseUrl) {

        this.restClient = builder
                .baseUrl(baseUrl)
                .build();
    }

    // Récupérer le JWT de la requête actuelle
    private String getAuthorizationHeader() {

        ServletRequestAttributes attributes =
                (ServletRequestAttributes) RequestContextHolder.getRequestAttributes();

        if (attributes == null) {
            throw new IllegalStateException(
                    "Aucune requête HTTP disponible."
            );
        }

        HttpServletRequest request = attributes.getRequest();

        String authorization = request.getHeader("Authorization");

        if (authorization == null || !authorization.startsWith("Bearer ")) {
            throw new IllegalStateException(
                    "Token JWT manquant ou invalide."
            );
        }

        return authorization;
    }

    // Consulter une disponibilité
    public DisponibiliteClientDTO getDisponibilite(
            Long platId, LocalDate date) {

        return restClient.get()
                .uri(
                        "/api/availabilities/plat/{platId}/date/{date}",
                        platId, date
                )
                .header("Authorization", getAuthorizationHeader())
                .retrieve()
                .body(DisponibiliteClientDTO.class);
    }

    // Réserver une quantité
    public DisponibiliteClientDTO reserver(Long platId, LocalDate date, Integer quantite) {

        return restClient.post()
                .uri(uriBuilder -> uriBuilder
                        .path("/api/availabilities/reserve")
                        .queryParam("platId", platId)
                        .queryParam("date", date)
                        .queryParam("quantite", quantite)
                        .build())
                .header("X-Internal-Service-Secret", getInternalSecret())
                .retrieve()
                .body(DisponibiliteClientDTO.class);
    }

    // Annuler une réservation
    public void annulerReservation(
            Long platId, LocalDate date, Integer quantite) {

        restClient.put()
                .uri(uriBuilder -> uriBuilder
                        .path("/api/availabilities/cancel-reservation")
                        .queryParam("platId", platId)
                        .queryParam("date", date)
                        .queryParam("quantite", quantite)
                        .build())
                .header("X-Internal-Service-Secret", getInternalSecret())
                .retrieve()
                .toBodilessEntity();
    }
}
