pipeline {
    agent any

    tools {
        // Must match the Go installation name in Manage Jenkins > Tools
        go '1.27.3'
    }

    triggers {
        // Check the repo for new commits every minute
        pollSCM('H/1 * * * *')
    }

    environment {
        // Public IP of the EC2 instance (change it if the instance is replaced)
        EC2_HOST = '32.237.90.67'
    }

    stages {
        stage('Version') {
            steps {
                sh 'go version'
            }
        }

        stage('Unit testing') {
            steps {
                sh 'go test ./...'
            }
        }

        stage('Build') {
            steps {
                // Static Linux binary, so it runs on any EC2 Linux AMI
                sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o main main.go'
            }
        }

        stage('Deploy to EC2') {
            steps {
                // Jenkins credential "ec2-ssh": SSH Username with private key
                // (username ubuntu or ec2-user, private key = the key pair .pem).
                withCredentials([sshUserPrivateKey(credentialsId: 'ec2-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        set -e
                        SSH_OPTS="-o BatchMode=yes -o StrictHostKeyChecking=accept-new -o IdentitiesOnly=yes -i $SSH_KEY"
                        scp $SSH_OPTS main app.service "$SSH_USER@$EC2_HOST:/tmp/"
                        ssh $SSH_OPTS "$SSH_USER@$EC2_HOST" "
                            set -e
                            sudo mkdir -p /opt/myapp
                            sudo install -m 0755 /tmp/main /opt/myapp/main
                            sed 's/__USER__/$SSH_USER/' /tmp/app.service | sudo tee /etc/systemd/system/app.service > /dev/null
                            sudo systemctl daemon-reload
                            sudo systemctl enable app.service
                            sudo systemctl restart app.service
                        "
                    '''
                }
            }
        }

        stage('Verify') {
            steps {
                // Same as the challenge check: curl the public IP from outside AWS
                sh '''
                    for i in 1 2 3 4 5 6 7 8 9 10; do
                        curl -fsS "http://$EC2_HOST:4444/" | grep -F '"Name":"Hello"' && exit 0
                        sleep 3
                    done
                    exit 1
                '''
            }
        }
    }
}
