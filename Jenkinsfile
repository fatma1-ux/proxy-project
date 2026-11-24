pipeline {
  agent any
  stages {
    stage('Checkout') {
      steps { checkout scm }
    }
    stage('Build image') {
      steps { sh 'docker build -t proxy-filter:1.0 .' }
    }
    stage('Load dans Minikube') {
      steps { sh 'minikube image load proxy-filter:1.0' }
    }
    stage('Deploy') {
      steps {
        sh '''
          kubectl apply -f k8s/
          kubectl rollout restart deployment/proxy-filter
          kubectl rollout status deployment/proxy-filter --timeout=120s
        '''
      }
    }
    stage('Test') {
      steps {
        sh '''
          IP=$(minikube ip)
          OK=$(curl -s -o /dev/null -w "%{http_code}" -x http://$IP:30080 http://example.com)
          KO=$(curl -s -o /dev/null -w "%{http_code}" -x http://$IP:30080 http://facebook.com)
          echo "Site autorisé: $OK | Site bloqué: $KO"
          [ "$OK" = "200" ] && [ "$KO" != "200" ]
        '''
      }
    }
  }
}
