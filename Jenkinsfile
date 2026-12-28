pipeline {
    agent any
    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timestamps()
        timeout(time: 35, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }
    triggers { pollSCM('H/15 * * * *') }
    stages {
        stage('Código de GitHub') {
            steps {
                deleteDir()
                checkout scm
                sh 'git rev-parse HEAD'
            }
        }
        stage('Imagen y servicios') {
            steps { sh 'sh ci/integrar.sh preparar' }
        }
        stage('HTTP y Redis') {
            steps { sh 'sh ci/integrar.sh pruebas' }
        }
        stage('Paso local de CodeShip') {
            steps { sh 'sh ci/integrar.sh compatibilidad' }
        }
        stage('Caída y persistencia') {
            steps { sh 'sh ci/integrar.sh recuperacion' }
        }
    }
    post {
        always {
            sh 'sh ci/integrar.sh cerrar'
            archiveArtifacts artifacts: 'reportes/**', allowEmptyArchive: true
        }
        success {
            junit testResults: 'reportes/junit*.xml', allowEmptyResults: false
        }
        unsuccessful {
            junit testResults: 'reportes/junit*.xml', allowEmptyResults: true
        }
    }
}
