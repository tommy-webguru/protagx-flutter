node {
    def image

    stage('Checkout') {
        checkout scm
    }

    stage('Build') {
        echo 'Building Docker image...'
        image = docker.build('webapp:latest')
    }

    stage('Deploy') {
        echo 'Deploying container...'
        sh 'docker rm -f webapp || true'
        image.run('-d --name webapp -p 3000:3000 --restart always')
    }

    stage('Prune') {
        echo 'Cleaning up unused Docker resources...'
        sh 'docker image prune -f || true'
    }
}
