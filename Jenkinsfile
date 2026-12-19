pipeline {

    agent any

    tools {
        jdk "JDK17"
        maven "MAVEN3.9"
    }

    environment {
        registry = "aswink3661/vproappdock"
        registryCredentials = "dockerhub"
    }

    stages {

        stage('BUILD') {
            steps {
                sh 'mvn clean install -DskipTests'
            }
            post {
                success {
                    echo 'Now Archiving...'
                    archiveArtifacts artifacts: '**/target/*.war'
                }
            }
        }

        stage('UNIT TEST') {
            steps {
                sh 'mvn test'
            }
        }

        stage('INTEGRATION TEST') {
            steps {
                sh 'mvn verify -DskipUnitTests'
            }
        }

        stage('CODE ANALYSIS WITH CHECKSTYLE') {
            steps {
                sh 'mvn checkstyle:checkstyle'
            }
            post {
                success {
                    echo 'Generated Analysis Result'
                }
            }
        }

        stage('CODE ANALYSIS with SONARQUBE') {

            environment {
                scannerHome = tool 'sonarscanner'
            }

            steps {
                withSonarQubeEnv('sonar-pro') {
                    sh '''${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=vprofile \
                   -Dsonar.projectName=vprofile-repo \
                   -Dsonar.projectVersion=1.0 \
                   -Dsonar.sources=src/ \
                   -Dsonar.java.binaries=target/test-classes/com/visualpathit/account/controllerTest/ \
                   -Dsonar.junit.reportsPath=target/surefire-reports/ \
                   -Dsonar.jacoco.reportsPath=target/jacoco.exec \
                   -Dsonar.java.checkstyle.reportPaths=target/checkstyle-result.xml'''
                }

                timeout(time: 10, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('BUILD DOCKER IMAGE') {
            steps {
                script {
                    // Builds ./Dockerfile, which copies target/vprofile-v2.war from the BUILD stage
                    dockerImage = docker.build("${registry}:${BUILD_NUMBER}")
                }
            }
        }

        stage('PUSH DOCKER IMAGE') {
            steps {
                script {
                    // '' = Docker Hub; logs in with the Jenkins credential "dockerhub"
                    docker.withRegistry('', registryCredentials) {
                        dockerImage.push("${BUILD_NUMBER}")
                        dockerImage.push('latest')
                    }
                }
            }
        }

        stage('REMOVE DOCKER IMAGE') {
            steps {
                // Delete both local tags so the image no longer takes disk space on the Jenkins server
                sh "docker rmi ${registry}:${BUILD_NUMBER} ${registry}:latest"
            }
        }

        stage('KUBERNETES DEPLOY') {
            // Runs on the Kops box (Jenkins agent labelled KOPS), which checks out this repo for the Helm chart
            agent { label 'KOPS' }
            steps {
                sh "helm upgrade --install vprofile-stack helm/vprofilecharts --namespace prod --create-namespace --set appimage=${registry}:${BUILD_NUMBER}"
            }
        }

    }

}
