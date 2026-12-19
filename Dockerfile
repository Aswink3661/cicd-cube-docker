FROM tomcat:9-jre11
LABEL "Project"="Vprofile"
LABEL "Author"="Aswin Kommineni"

RUN rm -rf /usr/local/tomcat/webapps/*

# WAR built by the Jenkins BUILD stage (mvn clean install)
COPY target/vprofile-v2.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
