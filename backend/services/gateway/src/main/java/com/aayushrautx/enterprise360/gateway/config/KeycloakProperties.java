package com.aayushrautx.enterprise360.gateway.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.keycloak")
public record KeycloakProperties(
        String issuerUri,
        String clientId,
        String clientSecret
) {}
