# Dockerfile — place in the root of the spring-petclinic repo.
# Expects the jar to already be built by `./mvnw package` (target/*.jar).

FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Run as a non-root user
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

COPY target/*.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
