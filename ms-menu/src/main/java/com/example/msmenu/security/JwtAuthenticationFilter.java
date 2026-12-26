package com.example.msmenu.security;

import io.jsonwebtoken.Claims;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;

@Component
@RequiredArgsConstructor
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {

        String authHeader = request.getHeader("Authorization");
        System.out.println("========== JWT FILTER ==========");
        System.out.println("Request URI: " + request.getRequestURI());
        System.out.println("Authorization header present: " + (authHeader != null));
        System.out.println("Authorization starts with Bearer: "
                + (authHeader != null && authHeader.startsWith("Bearer ")));
        SecurityContextHolder.clearContext();

        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        String token = authHeader.substring(7);

        try {
            Claims claims = jwtService.extractClaims(token);
            System.out.println("JWT claims extracted successfully");
            System.out.println("Role: " + claims.get("role", String.class));
            System.out.println("UserId: " + claims.get("userId"));
            String role = claims.get("role", String.class);
            Long userId = claims.get("userId", Long.class);

            if (role == null || userId == null
                    || (!role.equals("ADMIN") && !role.equals("CLIENT"))) {

                response.sendError(
                        HttpServletResponse.SC_UNAUTHORIZED,
                        "Token invalide"
                );
                return;
            }

            UsernamePasswordAuthenticationToken authentication =
                    new UsernamePasswordAuthenticationToken(
                            userId,
                            null,
                            List.of(new SimpleGrantedAuthority("ROLE_" + role))
                    );

            SecurityContextHolder.getContext()
                    .setAuthentication(authentication);
            System.out.println("Authenticated: "
                    + SecurityContextHolder.getContext().getAuthentication().isAuthenticated());
            System.out.println("Authorities: "
                    + SecurityContextHolder.getContext().getAuthentication().getAuthorities());
        } catch (Exception e) {
            SecurityContextHolder.clearContext();
            e.printStackTrace();
            response.sendError(
                    HttpServletResponse.SC_UNAUTHORIZED,
                    "Token invalide ou expiré"
            );
            return;
        }

        filterChain.doFilter(request, response);
    }
}