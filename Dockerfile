FROM eclipse-temurin:17-jdk

COPY target/employee-management-system.war app.war

EXPOSE 8080

ENTRYPOINT ["java","-jar","/app.war"]