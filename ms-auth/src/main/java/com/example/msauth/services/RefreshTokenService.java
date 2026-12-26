package com.example.msauth.services;

import com.example.msauth.entities.RefreshToken;
import com.example.msauth.entities.Utilisateur;
import com.example.msauth.repositories.RefreshTokenRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Base64;

@Service
@RequiredArgsConstructor
public class RefreshTokenService {

    private final RefreshTokenRepository refreshTokenRepository;

    @Value("${jwt.refresh-expiration}")
    private long refreshExpiration;

    // Génère un token aléatoire sécurisé.
    private String generateRandomToken() {
        byte[] randomBytes = new byte[64];
        new SecureRandom().nextBytes(randomBytes);

        return Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(randomBytes);
    }

    // Crée un Refresh Token ou renouvelle celui de l'utilisateur.
    public RefreshToken createRefreshToken(Utilisateur utilisateur) {

        RefreshToken refreshToken = refreshTokenRepository
                .findByUtilisateur_Id(utilisateur.getId())
                .orElse(new RefreshToken());

        refreshToken.setUtilisateur(utilisateur);
        refreshToken.setToken(generateRandomToken());
        refreshToken.setDateExpiration(
                LocalDateTime.now().plusSeconds(refreshExpiration / 1000)
        );
        refreshToken.setRevoked(false);

        return refreshTokenRepository.save(refreshToken);
    }

    // Vérifie que le Refresh Token existe et n'est pas expiré ou révoqué.
    public RefreshToken verifyRefreshToken(String token) {

        RefreshToken refreshToken = refreshTokenRepository
                .findByToken(token)
                .orElseThrow(() -> new RuntimeException("Refresh Token invalide"));

        if (refreshToken.isRevoked()) {
            throw new RuntimeException("Refresh Token révoqué");
        }

        if (refreshToken.getDateExpiration().isBefore(LocalDateTime.now())) {
            refreshTokenRepository.delete(refreshToken);
            throw new RuntimeException("Refresh Token expiré");
        }

        return refreshToken;
    }
}