pipeline {
    agent any

    triggers {
        // Check the repo for new commits every minute
        pollSCM('H/1 * * * *')
    }

    stages {
        stage('Docker Image Build and Push') {
            steps {
                // Jenkins credential "dockerhub": Username with password
                // (Docker Hub username + personal access token with Read & Write).
                // The image name uses that username: docker.io/<docker-id>/cs406-app:<build-number>
                withCredentials([usernamePassword(credentialsId: 'dockerhub',
                                                  usernameVariable: 'HUB_USER',
                                                  passwordVariable: 'HUB_TOKEN')]) {
                    sh '''
                        set +x
                        IMAGE="docker.io/$HUB_USER/cs406-app:$BUILD_NUMBER"
                        echo "$IMAGE" > image.txt
                        docker build . --tag "$IMAGE"
                        printf '%s' "$HUB_TOKEN" | docker login --username "$HUB_USER" --password-stdin
                        docker push "$IMAGE"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to docker VM') {
            steps {
                // Jenkins credential "target-ssh" is created by the lab (user laborant).
                // Host key checking stays on.
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    sh '''
                        IMAGE=$(cat image.txt)
                        ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
                            -i "$SSH_KEY" "$SSH_USER@docker" \
                            "set -e; docker pull $IMAGE; docker rm -f myapp 2>/dev/null || true; docker run --detach --name myapp --restart unless-stopped -p 4444:4444 $IMAGE"
                    '''
                }
            }
        }

        stage('Verify') {
            steps {
                withCredentials([sshUserPrivateKey(credentialsId: 'target-ssh',
                                                   keyFileVariable: 'SSH_KEY',
                                                   usernameVariable: 'SSH_USER')]) {
                    // Same rule as the challenge check: the reply must contain "Name":"Hello"
                    sh '''
                        for i in 1 2 3 4 5 6 7 8 9 10; do
                            ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
                                -i "$SSH_KEY" "$SSH_USER@docker" 'curl -fsS localhost:4444/' \
                                | grep -F '"Name":"Hello"' && exit 0
                            sleep 2
                        done
                        ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
                            -i "$SSH_KEY" "$SSH_USER@docker" 'docker logs myapp'
                        exit 1
                    '''
                }
            }
        }
    }
}
