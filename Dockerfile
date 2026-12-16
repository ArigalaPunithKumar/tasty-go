# Stage 1: Build the WAR package with Maven + JDK 21
FROM maven:3-eclipse-temurin-21-noble AS build

WORKDIR /app

# Copy Maven descriptor first and cache dependencies
COPY TastyGo/pom.xml .
RUN mvn dependency:go-offline -B

# Copy Java sources and web resources, then build target/TastyGo.war
COPY TastyGo/src ./src
RUN mvn clean package -DskipTests


# Stage 2: Run the WAR on Apache Tomcat 10.1 (JDK 21)
FROM tomcat:10.1-jdk21-temurin-noble

# Remove default sample Tomcat webapps cleanly
RUN rm -rf /usr/local/tomcat/webapps/*

# Deploy TastyGo at the root context (/)
COPY --from=build /app/target/TastyGo.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

# Disable shutdown port (8005) and bind HTTP connector to Render's $PORT (defaults to 8080)
CMD ["sh", "-c", "sed -i 's/port=\"8005\"/port=\"-1\"/' /usr/local/tomcat/conf/server.xml && sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/\" /usr/local/tomcat/conf/server.xml && exec catalina.sh run"]
