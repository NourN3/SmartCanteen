package com.example.gatewayserver.security;

import com.example.gatewayserver.security.JwtService;
import io.jsonwebtoken.Claims;
import lombok.RequiredArgsConstructor;
import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

@Component
@RequiredArgsConstructor
public class JwtAuthenticationGlobalFilter implements GlobalFilter, Ordered {

    private final JwtService jwtService;

    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {

        String path = exchange.getRequest().getURI().getPath();
        String method = exchange.getRequest().getMethod().name();

        // 1. Autoriser Swagger sans authentification
        if (path.matches("/ms-[^/]+/swagger-ui(/.*)?")
                || path.matches("/ms-[^/]+/v3/api-docs(/.*)?")) {
            return chain.filter(exchange);
        }

        // 2. Autoriser les endpoints d'authentification
        if (path.startsWith("/ms-auth/api/auth/")) {
            return chain.filter(exchange);
        }

        // 3. Récupérer le token JWT
        String authHeader = exchange.getRequest()
                .getHeaders()
                .getFirst(HttpHeaders.AUTHORIZATION);

        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            exchange.getResponse().setStatusCode(HttpStatus.UNAUTHORIZED);
            return exchange.getResponse().setComplete();
        }

        String token = authHeader.substring(7);

        Claims claims;

        try {
            if (!jwtService.isTokenValid(token)) {
                exchange.getResponse().setStatusCode(HttpStatus.UNAUTHORIZED);
                return exchange.getResponse().setComplete();
            }

            claims = jwtService.extractClaims(token);

        } catch (Exception e) {
            exchange.getResponse().setStatusCode(HttpStatus.UNAUTHORIZED);
            return exchange.getResponse().setComplete();
        }

        // 4. Extraire les informations du JWT
        String role = claims.get("role", String.class);
        Long userId = claims.get("userId", Long.class);

        if (role == null || userId == null) {
            exchange.getResponse().setStatusCode(HttpStatus.UNAUTHORIZED);
            return exchange.getResponse().setComplete();
        }

        // 5. Vérifier les autorisations selon le rôle
        // CLIENT peut uniquement consulter les menus et les plats (GET)
        if (path.startsWith("/ms-menu/api/")
                && !method.equals("GET")
                && !"ADMIN".equals(role)) {

            exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
            return exchange.getResponse().setComplete();
        }
        // Seul ADMIN peut consulter toutes les commandes
        if (path.matches("/ms-cmd/api/commandes")
                && method.equals("GET")
                && !"ADMIN".equals(role)) {

            exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
            return exchange.getResponse().setComplete();
        }

        // Seul CLIENT peut créer une commande
        if (path.matches("/ms-cmd/api/commandes")
                && method.equals("POST")
                && !"CLIENT".equals(role)) {

            exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
            return exchange.getResponse().setComplete();
        }

        // Un client ne peut créer une commande que pour son propre compte
        if (path.matches("/ms-cmd/api/commandes")
                && method.equals("POST")
                && "CLIENT".equals(role)) {

            String clientIdParam = exchange.getRequest()
                    .getQueryParams()
                    .getFirst("clientId");

            if (clientIdParam == null
                    || !clientIdParam.equals(String.valueOf(userId))) {

                exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
                return exchange.getResponse().setComplete();
            }
        }

        // Un client peut consulter uniquement ses propres commandes
        if (path.matches("/ms-cmd/api/commandes/client/\\d+")
                && method.equals("GET")) {

            String clientIdParam = path.substring(
                    path.lastIndexOf("/") + 1
            );

            if (!"CLIENT".equals(role)
                    || !clientIdParam.equals(String.valueOf(userId))) {

                exchange.getResponse().setStatusCode(HttpStatus.FORBIDDEN);
                return exchange.getResponse().setComplete();
            }
        }

        // 6. Supprimer les éventuels headers envoyés par le client
        // puis transmettre les informations vérifiées du JWT
        ServerWebExchange modifiedExchange = exchange.mutate()
                .request(request -> request.headers(headers -> {
                    headers.remove("X-Auth-User-Id");
                    headers.remove("X-Auth-Role");

                    headers.set("X-Auth-User-Id", String.valueOf(userId));
                    headers.set("X-Auth-Role", role);
                }))
                .build();

        return chain.filter(modifiedExchange);
    }

    @Override
    public int getOrder() {
        return -1;
    }
}
