pipeline {
    agent any

    stages {
        stage('Test') {
            steps {
                sh '/usr/local/go/bin/go test ./...'
            }
        }

        stage('Build') {
            steps {
                sh 'CGO_ENABLED=0 /usr/local/go/bin/go build -o main main.go'
                archiveArtifacts artifacts: 'main', fingerprint: true
            }
        }
    }
}
