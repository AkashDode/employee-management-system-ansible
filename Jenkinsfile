
pipeline {
    agent any

    tools {
        maven 'Maven'
    }

    environment {
        APP_SERVER_IP = '10.0.1.15'
        APP_SERVER_USER = 'ec2-user'
        TOMCAT_HOME = '/opt/tomcat'
        TOMCAT_SERVICE = 'tomcat'
        APP_NAME = 'employee-management-system'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {

        stage('Verify Java') {
            steps {
                sh 'java -version'
            }
        }

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('Sonarqube') {
                    sh 'mvn -B sonar:sonar'
                }
            }
        }

        stage('Archive WAR') {
            steps {
                archiveArtifacts(
                    artifacts: 'target/*.war',
                    fingerprint: true
                )
            }
        }

        // NEW STAGE: Test Jenkins to Application EC2 SSH
        stage('Test Application Server SSH') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {
                    sh '''
                        set -e

                        echo "Testing SSH connection to Application EC2..."

                        ssh -o StrictHostKeyChecking=accept-new \
                            -o ConnectTimeout=15 \
                            ${APP_SERVER_USER}@${APP_SERVER_IP} \
                            "hostname"

                        echo "SSH connection successful!"
                    '''
                }
            }
        }

        stage('Deploy to Tomcat 10') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {
                    sh '''
                        set -e

                        WAR_FILE=$(find target -maxdepth 1 \
                            -type f -name "*.war" -print -quit)

                        if [ -z "$WAR_FILE" ]; then
                            echo "ERROR: WAR file not found!"
                            exit 1
                        fi

                        echo "WAR file found: $WAR_FILE"

                        echo "Copying WAR to Application EC2..."

                        scp -o StrictHostKeyChecking=accept-new \
                            "$WAR_FILE" \
                            ${APP_SERVER_USER}@${APP_SERVER_IP}:/tmp/${APP_NAME}.war

                        echo "Deploying WAR to Tomcat..."

                        ssh -o StrictHostKeyChecking=accept-new \
                            ${APP_SERVER_USER}@${APP_SERVER_IP} \
                            'sudo bash -s' <<'REMOTE'

                        set -e

                        TOMCAT_HOME="/opt/tomcat"
                        TOMCAT_SERVICE="tomcat"
                        APP_NAME="employee-management-system"

                        echo "Stopping Tomcat..."

                        systemctl stop "$TOMCAT_SERVICE"

                        echo "Removing previous application..."

                        rm -rf "$TOMCAT_HOME/webapps/$APP_NAME"
                        rm -f "$TOMCAT_HOME/webapps/$APP_NAME.war"

                        echo "Copying new WAR file..."

                        cp "/tmp/$APP_NAME.war" \
                           "$TOMCAT_HOME/webapps/$APP_NAME.war"

                        chown tomcat:tomcat \
                           "$TOMCAT_HOME/webapps/$APP_NAME.war"

                        echo "Starting Tomcat..."

                        systemctl start "$TOMCAT_SERVICE"

                        sleep 10

                        if ! systemctl is-active --quiet "$TOMCAT_SERVICE"; then
                            echo "ERROR: Tomcat failed to start!"
                            systemctl status "$TOMCAT_SERVICE" --no-pager
                            exit 1
                        fi

                        echo "Tomcat started successfully!"

                        REMOTE

                        echo "Deployment completed successfully!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Jenkins CI/CD pipeline completed!'
        }

        failure {
            echo 'FAILURE: Jenkins pipeline execution failed!'
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
