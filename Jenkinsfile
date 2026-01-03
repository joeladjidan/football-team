
pipeline {
  agent any
  environment {
    REGISTRY = credentials('docker-registry-url')
    REGISTRY_CRED = credentials('docker-registry-cred')
    IMAGE_BACKEND = 'football/backend'
    IMAGE_FRONTEND = 'football/frontend'
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }
    stage('Backend Build & Test') {
      steps {
        dir('backend') {
          sh 'chmod +x mvnw || true'
          sh './mvnw -q -DskipTests=false clean test package'
        }
      }
      post {
        always { junit 'backend/target/surefire-reports/*.xml' }
      }
    }
    stage('Frontend Build') {
      steps {
        dir('frontend') {
          sh 'npm ci || npm install'
          sh 'npm run build'
        }
      }
    }
    stage('Docker Build') {
      steps {
        sh 'docker build -t $IMAGE_BACKEND:latest backend'
        sh 'docker build -t $IMAGE_FRONTEND:latest frontend'
      }
    }
    stage('Docker Login & Push') {
      steps {
        sh 'echo $REGISTRY_CRED_PSW | docker login $REGISTRY --username $REGISTRY_CRED_USR --password-stdin'
        sh 'docker tag $IMAGE_BACKEND:latest $REGISTRY/$IMAGE_BACKEND:latest'
        sh 'docker tag $IMAGE_FRONTEND:latest $REGISTRY/$IMAGE_FRONTEND:latest'
        sh 'docker push $REGISTRY/$IMAGE_BACKEND:latest'
        sh 'docker push $REGISTRY/$IMAGE_FRONTEND:latest'
      }
    }
    stage('Deploy (Compose)') {
      steps {
        sh 'docker compose pull || true'
        sh 'docker compose up -d --build'
      }
    }
  }
}
