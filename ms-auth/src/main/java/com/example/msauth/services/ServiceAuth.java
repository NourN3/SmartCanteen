package com.example.msauth.services;

import com.example.msauth.repositories.UtilisateurRepository;
import com.example.msauth.repositories.RefreshTokenRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import com.example.msauth.dto.AuthResponseDTO;
import com.example.msauth.dto.LoginRequestDTO;
import com.example.msauth.dto.RegisterRequestDTO;
import com.example.msauth.entities.RefreshToken;
import com.example.msauth.entities.Role;
import com.example.msauth.entities.Utilisateur;
import org.springframework.security.crypto.password.PasswordEncoder;

import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class ServiceAuth implements AuthService {

    private final UtilisateurRepository utilisateurRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final RefreshTokenService refreshTokenService;
    // Inscription d'un nouveau client.
    @Override
    @Transactional
    public AuthResponseDTO register(RegisterRequestDTO request) {

        if (utilisateurRepository.existsByEmail(request.getEmail())) {
            throw new RuntimeException("Cet email est déjà utilisé.");
        }

        Utilisateur utilisateur = Utilisateur.builder()
                .nom(request.getNom())
                .email(request.getEmail())
                .motDePasse(passwordEncoder.encode(request.getMotDePasse()))
                .role(Role.CLIENT)
                .actif(true)
                .build();

        utilisateur = utilisateurRepository.save(utilisateur);

        return genererAuthResponse(utilisateur);
    }

    // Connexion d'un ADMIN ou d'un CLIENT.
    @Override
    @Transactional
    public AuthResponseDTO login(LoginRequestDTO request) {

        Utilisateur utilisateur = utilisateurRepository
                .findByEmail(request.getEmail())
                .orElseThrow(() ->
                        new RuntimeException("Email ou mot de passe incorrect."));

        if (!passwordEncoder.matches(
                request.getMotDePasse(), utilisateur.getMotDePasse())) {
            throw new RuntimeException("Email ou mot de passe incorrect.");
        }

        if (!Boolean.TRUE.equals(utilisateur.getActif())) {
            throw new RuntimeException("Ce compte est désactivé.");
        }

        return genererAuthResponse(utilisateur);
    }

    // Renouvellement des tokens avec rotation du Refresh Token.
    @Override
    @Transactional
    public AuthResponseDTO refresh(String refreshToken) {

        RefreshToken token = refreshTokenService.verifyRefreshToken(refreshToken);

        Utilisateur utilisateur = token.getUtilisateur();

        if (!Boolean.TRUE.equals(utilisateur.getActif())) {
            throw new RuntimeException("Ce compte est désactivé.");
        }

        // Génération d'un nouvel Access Token.
        String nouveauToken = jwtService.generateToken(utilisateur);

        // Rotation du Refresh Token et renouvellement de sa durée de vie.
        RefreshToken nouveauRefreshToken =
                refreshTokenService.createRefreshToken(utilisateur);

        return construireResponse(utilisateur,
                nouveauToken, nouveauRefreshToken.getToken());
    }

    // Déconnexion : révocation du Refresh Token.
    @Override
    @Transactional
    public void logout(String refreshToken) {

        RefreshToken token =
                refreshTokenService.verifyRefreshToken(refreshToken);

        token.setRevoked(true);
        refreshTokenRepository.save(token);
    }

    // Création initiale des deux tokens après inscription ou connexion.
    private AuthResponseDTO genererAuthResponse(Utilisateur utilisateur) {

        String accessToken = jwtService.generateToken(utilisateur);

        RefreshToken refreshToken =
                refreshTokenService.createRefreshToken(utilisateur);

        return construireResponse(
                utilisateur, accessToken, refreshToken.getToken());
    }

    // Construction de la réponse envoyée au frontend.
    private AuthResponseDTO construireResponse(
            Utilisateur utilisateur,
            String accessToken,
            String refreshToken) {

        return AuthResponseDTO.builder()
                .token(accessToken)
                .refreshToken(refreshToken)
                .type("Bearer")
                .userId(utilisateur.getId())
                .nom(utilisateur.getNom())
                .email(utilisateur.getEmail())
                .role(utilisateur.getRole().name())
                .build();
    }
}