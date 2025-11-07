# Dockerfile para Spring Boot CRUD Application
# Multi-stage build para otimizar o tamanho da imagem

# Stage 1: Build (opcional - caso queira buildar no Docker)
FROM maven:3.9-eclipse-temurin-17-alpine AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Runtime
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# Criar usuário não-root para segurança
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

# Copiar JAR da stage de build (ou do diretório target se buildar fora do Docker)
# Se usar build no Docker:
COPY --from=build /app/target/*.jar app.jar

# Se o JAR já foi buildado pelo Azure Pipeline, use:
# COPY target/*.jar app.jar

# Expor porta da aplicação
EXPOSE 8080

# Variáveis de ambiente (serão sobrescritas pelo App Service)
ENV SPRING_PROFILES_ACTIVE=prod
ENV JAVA_OPTS="-Xmx512m -Xms256m"

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/api/products || exit 1

# Executar aplicação
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
