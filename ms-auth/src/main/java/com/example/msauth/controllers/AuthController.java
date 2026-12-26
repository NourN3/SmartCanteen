
package com.example.msauth.controllers;

import com.example.msauth.dto.AuthResponseDTO;
import com.example.msauth.dto.LoginRequestDTO;
import com.example.msauth.dto.RefreshTokenRequestDTO;
import com.example.msauth.dto.RegisterRequestDTO;
import com.example.msauth.services.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    // Inscription d'un nouveau client.
    @PostMapping("/register")
    public ResponseEntity<AuthResponseDTO> register(
            @Valid @RequestBody RegisterRequestDTO request) {

        return ResponseEntity.ok(authService.register(request));
    }

    // Connexion d'un ADMIN ou d'un CLIENT.
    @PostMapping("/login")
    public ResponseEntity<AuthResponseDTO> login(
            @Valid @RequestBody LoginRequestDTO request) {

        return ResponseEntity.ok(authService.login(request));
    }

    // Renouvellement des tokens.
    @PostMapping("/refresh")
    public ResponseEntity<AuthResponseDTO> refresh(
            @RequestBody RefreshTokenRequestDTO request) {

        return ResponseEntity.ok(
                authService.refresh(request.getRefreshToken()));
    }

    // Déconnexion.
    @PostMapping("/logout")
    public ResponseEntity<Void> logout(
            @RequestBody RefreshTokenRequestDTO request) {

        authService.logout(request.getRefreshToken());
        return ResponseEntity.noContent().build();
    }
}
