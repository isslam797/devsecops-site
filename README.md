# Projet DevSecOps – Site statique sécurisé

Site d'une seule page (Spring Boot) livré par un pipeline CI/CD sécurisé :
**Git → Maven → Gitleaks → SonarCloud → Docker → Trivy → Docker Hub**, supervisé par **Prometheus & Grafana**.

## Structure

```
.github/workflows/ci.yml        Pipeline CI/CD (GitHub Actions)
.github/dependabot.yml          Mises à jour automatiques des dépendances
src/main/resources/static/      La page web (index.html + style.css)
src/main/java/.../SecurityHeadersFilter.java   En-têtes de sécurité HTTP
Dockerfile                      Image multi-étapes, utilisateur non-root
monitoring/                     Prometheus + Grafana (docker compose)
```

## Lancer en local

```bash
mvn clean package
java -jar target/democyber-1.0.0.jar      # http://localhost:8080
```

Avec Docker :

```bash
docker build -t democyber:latest .
docker run -p 8080:8080 democyber:latest
```

## Supervision

```bash
cd monitoring
cp .env.example .env          # puis mettre un mot de passe dans .env
docker compose up -d --build
```

- Site : http://localhost:8080
- Prometheus : http://localhost:9090 (Status → Targets : `democyber` doit être UP)
- Grafana : http://localhost:3000 → Dashboards → Import → ID **11378**

## Secrets GitHub à créer

Settings → Secrets and variables → Actions :

| Secret | Valeur |
|---|---|
| `DOCKERHUB_USERNAME` | nom d'utilisateur Docker Hub |
| `DOCKERHUB_TOKEN` | jeton d'accès Docker Hub |
| `SONAR_TOKEN` | jeton SonarCloud |
| `SONAR_ORGANIZATION` | clé de l'organisation SonarCloud |
| `SONAR_PROJECT_KEY` | clé du projet SonarCloud |

## Mesures de sécurité appliquées

| Problème dans les TP | Correction dans ce projet |
|---|---|
| Secret écrit en dur dans le code (test Gitleaks) | Aucun secret dans le code, tout est dans les secrets GitHub |
| `management.endpoints.web.exposure.include=*` | Seulement `health` et `prometheus`, sur un port interne (8081) |
| Grafana `admin/admin` | Mot de passe dans un fichier `.env` non versionné |
| `trivy-action@0.20.0` (tag compromis en mars 2026) | `trivy-action@v0.36.0` (release immuable) |
| `sonarcloud-github-action@master` (obsolète) + `-Dsonar.login` | `sonarqube-scan-action@v5` + `SONAR_TOKEN` en variable d'environnement |
| Image scannée ≠ image poussée | La même image est construite, testée, scannée puis poussée |
| `curl ... \|\| echo` (le test ne fait jamais échouer) | Le test échoue vraiment si le site ne répond pas |
| Image exécutée en root | Utilisateur `app` non-root, image JRE Alpine minimale |
| — | En-têtes HTTP : CSP, X-Frame-Options, nosniff, Referrer-Policy… |
| — | Permissions du pipeline en lecture seule, push uniquement sur `main` |
| — | Quality Gate SonarCloud bloquant (`sonar.qualitygate.wait=true`) |
