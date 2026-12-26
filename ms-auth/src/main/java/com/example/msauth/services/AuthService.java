package com.example.msauth.services;

import com.example.msauth.dto.AuthResponseDTO;
import com.example.msauth.dto.LoginRequestDTO;
import com.example.msauth.dto.RegisterRequestDTO;

public interface AuthService {

    // Inscription d'un nouveau client.
    AuthResponseDTO register(RegisterRequestDTO request);

    // Connexion d'un ADMIN ou d'un CLIENT.
    AuthResponseDTO login(LoginRequestDTO request);

    // Renouvellement des tokens.
    AuthResponseDTO refresh(String refreshToken);

    // Déconnexion et révocation du Refresh Token.
    void logout(String refreshToken);
}