# ---------- Étape 1 : compilation ----------
FROM maven:3.10.0-eclipse-temurin-27-alpine AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q package -DskipTests

# ---------- Étape 2 : image finale (légère, sans Maven ni code source) ----------
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Mise à jour des paquets du système (corrige les CVE connues de l'image de base)
RUN apk upgrade --no-cache \
    && addgroup -S app && adduser -S app -G app

COPY --from=build --chown=app:app /app/target/democyber-1.0.0.jar app.jar

# L'application ne tourne PAS en root
USER app

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD wget -qO- http://localhost:8081/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
