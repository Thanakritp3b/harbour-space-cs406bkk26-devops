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
        // ttl.sh is an anonymous, temporary registry (images expire after 24h by default).
        // Keep the name unique so nobody else overwrites your image.
        IMAGE_REPO = 'ttl.sh/cs406bkk26-myapp-8c97102c'
        IMAGE      = "${IMAGE_REPO}:${BUILD_NUMBER}"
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
                // Static Linux binary, so it runs in any base image
                sh 'CGO_ENABLED=0 GOOS=linux go build -o main main.go'
            }
        }

        stage('Docker Image Build and Push') {
            steps {
                sh 'docker build . --tag $IMAGE'
                sh 'docker push $IMAGE'
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                withKubeConfig([credentialsId: 'kubernetes-token', serverUrl: 'https://kubernetes:6443']) {
                    // Most Pod fields cannot change in place, so replace the old Pod
                    sh 'kubectl delete pod myapp --ignore-not-found --wait=true'
                    // Put this build's image tag into the manifest, then apply it
                    sh 'sed "s|IMAGE_PLACEHOLDER|$IMAGE|" k8s/pod.yaml | kubectl apply -f -'
                    sh 'kubectl apply -f k8s/service.yaml'
                    // Fail the build if the Pod does not become Ready
                    sh 'kubectl wait --for=condition=Ready pod/myapp --timeout=120s'
                }
            }
        }

        stage('Verify') {
            steps {
                withKubeConfig([credentialsId: 'kubernetes-token', serverUrl: 'https://kubernetes:6443']) {
                    sh 'kubectl get pod,service -l app=myapp -o wide'
                }
            }
        }
    }
}
