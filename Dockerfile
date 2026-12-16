# Etapa 1: Build com Java 25 + Geracao obrigatoria do banco SQLite (Flyway)
FROM eclipse-temurin:25-jdk AS builder
WORKDIR /app

COPY . .
RUN apt-get update && apt-get install -y maven && \
    mkdir -p ./calculadora/db && \
    mvn flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --batch-mode --errors && \
    mvn clean package -DskipTests --batch-mode

# Etapa 2: Imagem leve de execucao para o Google Cloud Run
FROM eclipse-temurin:25-jre
WORKDIR /app

COPY --from=builder /app/calculadora/db ./calculadora/db
COPY --from=builder /app/target/*.jar app.jar

ENV PORT=8080
EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java -Dserver.port=${PORT:-8080} -Dspring.profiles.active=offline -jar app.jar"]
