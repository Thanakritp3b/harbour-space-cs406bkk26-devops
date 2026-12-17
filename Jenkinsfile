pipeline {
    agent any

    environment {
        TARGET = 'target'
        APP_URL = 'http://target:4444/'
    }

    stages {
        stage('Build') {
            steps {
                sh 'CGO_ENABLED=0 GOOS=linux GOARCH=amd64 /usr/local/go/bin/go build -o main main.go'
                archiveArtifacts artifacts: 'main', fingerprint: true
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'target-ssh',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    sh '''
                        set -eu
                        SSH_OPTS="-o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes -i $SSH_KEY"

                        # Copy to temp names first so a half-copied file never replaces the running binary
                        scp $SSH_OPTS main "$SSH_USER@$TARGET:/tmp/myapp.new"
                        scp $SSH_OPTS deploy/myapp.service "$SSH_USER@$TARGET:/tmp/myapp.service"

                        # Safe to re-run: user is created only once, install replaces files atomically,
                        # restart stops the old process before the new one binds :4444
                        ssh $SSH_OPTS "$SSH_USER@$TARGET" '
                            set -eu
                            id -u myapp >/dev/null 2>&1 || sudo useradd --system --no-create-home --shell /usr/sbin/nologin myapp
                            sudo install -m 0755 /tmp/myapp.new /usr/local/bin/myapp
                            sudo install -m 0644 /tmp/myapp.service /etc/systemd/system/myapp.service
                            sudo systemctl daemon-reload
                            sudo systemctl enable myapp
                            sudo systemctl restart myapp
                        '
                    '''
                }
            }
        }

        stage('Health check') {
            steps {
                sh '''
                    for i in $(seq 1 10); do
                        if curl -fsS "$APP_URL" | grep -q '"Name":"Hello"'; then
                            echo "App is serving traffic"
                            exit 0
                        fi
                        echo "Waiting for app ($i/10)"
                        sleep 3
                    done
                    echo "App did not answer on $APP_URL"
                    exit 1
                '''
            }
        }
    }
}
