# Etapa 1: Build com Java 25 + Geracao obrigatoria do banco SQLite (Flyway)
FROM eclipse-temurin:25-jdk AS builder
WORKDIR /app

COPY . .
RUN chmod +x mvnw && \
    mkdir -p ./calculadora/db && \
    ./mvnw flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --batch-mode --errors && \
    ./mvnw clean package -DskipTests --batch-mode

# Etapa 2: Imagem leve de execucao para o Google Cloud Run
FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=builder /app/calculadora/db ./calculadora/db
COPY --from=builder /app/target/*.jar app.jar

ENV PORT=8080
EXPOSE 8080

ENTRYPOINT ["java", "-Dserver.port=${PORT}", "-Dspring.profiles.active=offline", "-jar", "app.jar"]
