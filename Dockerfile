FROM eclipse-temurin:21-jre

WORKDIR /app

RUN groupadd --system appgroup && \
    useradd --system \
    --gid appgroup \
    --no-create-home appuser

COPY --chown=appuser:appgroup \
    target/enterprise-app.jar app.jar

USER appuser

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
