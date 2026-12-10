FROM maven:3.9-eclipse-temurin-25 AS dados

WORKDIR /dados
ADD https://codeload.github.com/ReceitaFederal/calculadora-rtc-regime-regular/tar.gz/0d4b073da96db8d015e50736d1552bbc7623224e /tmp/regime-regular.tar.gz
RUN tar -xzf /tmp/regime-regular.tar.gz --strip-components=1 -C /dados \
    && mkdir -p calculadora/db \
    && mvn flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --batch-mode --errors

FROM maven:3.9-eclipse-temurin-25 AS build

WORKDIR /app
COPY . .
COPY --from=dados /dados/calculadora/db /app/calculadora/db
RUN mvn clean package -DskipTests --batch-mode

FROM eclipse-temurin:25-jre

WORKDIR /app
COPY --from=build /app/target/api-simples-nacional.jar /app/app.jar
COPY --from=dados /dados/calculadora/db /app/calculadora/db
ENV SPRING_PROFILES_ACTIVE=offline
ENV JAVA_TOOL_OPTIONS="-XX:MaxRAMPercentage=65.0"

CMD ["sh", "-c", "exec java -jar /app/app.jar --server.port=${PORT:-10000}"]
