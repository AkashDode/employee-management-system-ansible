
pipeline {
    agent any

    environment {
        ADMIN_RESET_PASSWORD = credentials('ADMIN_RESET_PASSWORD')
    }

    tools {
        maven 'MAVEN'
    }

    environment {
        APP_SERVER_IP   = '10.0.1.15'
        APP_SERVER_USER = 'ec2-user'
        TOMCAT_HOME     = '/opt/tomcat'
        TOMCAT_SERVICE  = 'tomcat'
        APP_NAME        = 'employee-management-system'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {

        stage('Verify Java') {
            steps {
                sh '''
                    echo "Checking Java version..."
                    java -version
                    echo "Checking Maven version..."
                    mvn -version
                '''
            }
        }

        stage('Checkout') {
            steps {
                echo 'Checking out source code from GitHub...'
                checkout scm
            }
        }

        stage('Build') {
            steps {
                echo 'Compiling application...'
                sh 'mvn -B clean compile'
            }
        }
        stage('Verify Secret') {
            steps {
                sh 'echo ADMIN_RESET_PASSWORD is configured'
            }
        }

        stage('Test') {
            steps {
                echo 'Running unit tests...'
                sh 'mvn -B test'
            }
        }

        stage('Package') {
            steps {
                echo 'Packaging Spring Boot WAR...'
                sh 'mvn -B package -DskipTests'

                sh '''
                    if [ ! -f target/${APP_NAME}.war ]; then
                        echo "ERROR: WAR file not found!"
                        exit 1
                    fi

                    echo "WAR file created successfully:"
                    ls -lh target/${APP_NAME}.war
                '''
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'Running SonarQube analysis...'

                withSonarQubeEnv('SonarQube') {
                    sh 'mvn -B sonar:sonar'
                }
            }
        }

        stage('Archive WAR') {
            steps {
                echo 'Archiving WAR artifact...'

                archiveArtifacts(
                    artifacts: 'target/*.war',
                    fingerprint: true
                )
            }
        }

        stage('Test Application Server SSH') {
            steps {
                echo 'Testing SSH connection to Application EC2...'

                sshagent(credentials: ['app-server-ssh']) {
                    sh '''
                        set -e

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
                echo 'Deploying Employee Management System...'

                sshagent(credentials: ['app-server-ssh']) {
                    sh '''
                        set -e

                        WAR_FILE="target/${APP_NAME}.war"

                        if [ ! -f "$WAR_FILE" ]; then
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
                            "sudo bash -c 'set -e;
                            systemctl stop ${TOMCAT_SERVICE};
                            rm -rf ${TOMCAT_HOME}/webapps/${APP_NAME};
                            rm -f ${TOMCAT_HOME}/webapps/${APP_NAME}.war;
                            cp /tmp/${APP_NAME}.war ${TOMCAT_HOME}/webapps/${APP_NAME}.war;
                            chown tomcat:tomcat ${TOMCAT_HOME}/webapps/${APP_NAME}.war;
                            systemctl start ${TOMCAT_SERVICE};
                            sleep 10;
                            systemctl is-active --quiet ${TOMCAT_SERVICE};
                            echo Tomcat started successfully!'"

                        echo "Deployment completed successfully!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo '''
                SUCCESS: Jenkins pipeline completed successfully!
                Employee Management System WAR deployed to Tomcat.
            '''
        }

        failure {
            echo '''
                FAILURE: Jenkins pipeline execution failed.
                Please check the failed stage console output.
            '''
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
