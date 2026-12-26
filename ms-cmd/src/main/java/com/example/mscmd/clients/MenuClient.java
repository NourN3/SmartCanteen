
package com.example.mscmd.clients;

import com.example.mscmd.clients.dto.MenuClientDTO;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

@Component
@RequiredArgsConstructor
public class MenuClient {

    private final RestClient.Builder builder;
    private final HttpServletRequest httpServletRequest;

    @Value("${services.menu.url}")
    private String baseUrl;

    public MenuClientDTO getMenuById(Long id) {

        String authorization = httpServletRequest.getHeader("Authorization");

        return builder
                .baseUrl(baseUrl)
                .build()
                .get()
                .uri("/api/menus/{id}", id)
                .header("Authorization", authorization)
                .retrieve()
                .body(MenuClientDTO.class);
    }
}
