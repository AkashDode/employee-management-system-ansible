pipeline {
    agent any

    tools {
        maven 'Maven'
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
                sh 'mvn clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn test'
            }
        }

        stage('Package') {
            steps {
                sh 'mvn clean package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('Sonarqube') {
                    sh 'mvn sonar:sonar'
                }
            }
        }

        stage('Archive WAR') {
            steps {
                archiveArtifacts artifacts: 'target/*.war', fingerprint: true
            }
        }

        stage('Deploy to Tomcat') {
            steps {
                sshagent(credentials: ['app-server-ssh']) {
                    sh '''
                    scp -o StrictHostKeyChecking=no \
                    target/*.war \
                    ec2-user@3.238.158.31:/tmp/employee-management-system.war

                    ssh -o StrictHostKeyChecking=no \
                    ec2-user@3.238.158.31 << 'EOF'

                    sudo systemctl stop tomcat

                    sudo rm -f /opt/tomcat/webapps/*.war
                    sudo rm -rf /opt/tomcat/webapps/employee-management-system*

                    sudo cp /tmp/employee-management-system.war \
                    /opt/tomcat/webapps/

                    sudo systemctl start tomcat

                    EOF
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline execution completed successfully.'
        }

        failure {
            echo 'Pipeline execution failed!'
        }
    }
}