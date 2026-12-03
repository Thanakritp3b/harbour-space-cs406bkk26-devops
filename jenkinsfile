pipeline {
    agent any

    stages {
        stage('Build') {
            steps {
                sh '/usr/local/go/bin/go build -o main main.go'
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
                        mkdir -p ~/.ssh
                        ssh-keyscan -H target >> ~/.ssh/known_hosts
                        scp -i $SSH_KEY main $SSH_USER@target:~/main.new
                        ssh -i $SSH_KEY $SSH_USER@target 'mv ~/main.new ~/main && sudo systemctl restart main.service'
                    '''
                }
            }
        }
    }
}
