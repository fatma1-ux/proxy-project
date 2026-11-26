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
      steps {
        sh '''
          minikube image rm proxy-filter:1.0 || true
          minikube image load proxy-filter:1.0
        '''
      }
    }
  stage('Deploy') {
      steps {
        sh '''
          kubectl apply -f k8s/
          kubectl rollout restart deployment/proxy-filter
          kubectl rollout status deployment/proxy-filter --timeout=120s
          sleep 15
        '''
      }
    }
    stage('Test') {
      steps {
        sh '''
          IP=$(minikube ip)
          OK=$(curl -s -o /dev/null -w "%{http_code}" -x http://$IP:30080 http://example.com)
          BODY=$(curl -s -x http://$IP:30080 http://facebook.com)
          echo "Site autorise: $OK"
          [ "$OK" = "200" ]
          if echo "$BODY" | grep -q "Access Denied"; then
            echo "Site bloque: OK"
          else
            echo "Site bloque: ECHEC"; exit 1
          fi
        '''
      }
    }
  }
}
